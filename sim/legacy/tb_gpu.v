`timescale 1ns/1ps

// Plain Verilog testbench for tiny-gpu (replacement for the cocotb tests)
// > Runs against build/gpu.v (sv2v output) or a post-synthesis netlist
// > Kernel select:   +define+MATADD  (default is matmul)
// > Clock period:    +define+CLK_PERIOD=<ns> (default 10, keep equal to the SDC period for power)
// > Waveform dump:   +vcd plusarg writes build/gpu.vcd (+vcdfile=<path> to rename)
// > Repeated launches for average power: +launches=<N> (default 1 = original behavior).
//   Each launch resets the GPU, reloads the data memory and runs the kernel again.
//   Launch 0 uses the original inputs; later launches use seeded pseudo-random bytes
//   (+data_seed=<n>, default 1) so the datapath sees varied, workload-like activity.
//   Every launch's outputs are checked. The testbench prints
//   "KERNEL_WINDOWS_NS s0 e0 s1 e1 ..." (start asserted .. done seen, per launch) for
//   PrimeTime's read_vcd -time, which then averages power over kernel execution only.
`ifndef CLK_PERIOD
`define CLK_PERIOD 10
`endif

module tb_gpu;
    localparam DATA_MEM_ADDR_BITS = 8;
    localparam DATA_MEM_DATA_BITS = 8;
    localparam DATA_MEM_NUM_CHANNELS = 4;
    localparam PROGRAM_MEM_ADDR_BITS = 8;
    localparam PROGRAM_MEM_DATA_BITS = 16;
    localparam PROGRAM_MEM_NUM_CHANNELS = 1;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;
    wire done;
    reg device_control_write_enable = 0;
    reg [7:0] device_control_data = 0;

    // Ports are flattened by sv2v: channel k occupies [k*W +: W]
    wire [PROGRAM_MEM_NUM_CHANNELS-1:0] program_mem_read_valid;
    wire [PROGRAM_MEM_NUM_CHANNELS*PROGRAM_MEM_ADDR_BITS-1:0] program_mem_read_address;
    reg [PROGRAM_MEM_NUM_CHANNELS-1:0] program_mem_read_ready = 0;
    reg [PROGRAM_MEM_NUM_CHANNELS*PROGRAM_MEM_DATA_BITS-1:0] program_mem_read_data = 0;

    wire [DATA_MEM_NUM_CHANNELS-1:0] data_mem_read_valid;
    wire [DATA_MEM_NUM_CHANNELS*DATA_MEM_ADDR_BITS-1:0] data_mem_read_address;
    reg [DATA_MEM_NUM_CHANNELS-1:0] data_mem_read_ready = 0;
    reg [DATA_MEM_NUM_CHANNELS*DATA_MEM_DATA_BITS-1:0] data_mem_read_data = 0;
    wire [DATA_MEM_NUM_CHANNELS-1:0] data_mem_write_valid;
    wire [DATA_MEM_NUM_CHANNELS*DATA_MEM_ADDR_BITS-1:0] data_mem_write_address;
    wire [DATA_MEM_NUM_CHANNELS*DATA_MEM_DATA_BITS-1:0] data_mem_write_data;
    reg [DATA_MEM_NUM_CHANNELS-1:0] data_mem_write_ready = 0;

    gpu dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .done(done),
        .device_control_write_enable(device_control_write_enable),
        .device_control_data(device_control_data),
        .program_mem_read_valid(program_mem_read_valid),
        .program_mem_read_address(program_mem_read_address),
        .program_mem_read_ready(program_mem_read_ready),
        .program_mem_read_data(program_mem_read_data),
        .data_mem_read_valid(data_mem_read_valid),
        .data_mem_read_address(data_mem_read_address),
        .data_mem_read_ready(data_mem_read_ready),
        .data_mem_read_data(data_mem_read_data),
        .data_mem_write_valid(data_mem_write_valid),
        .data_mem_write_address(data_mem_write_address),
        .data_mem_write_data(data_mem_write_data),
        .data_mem_write_ready(data_mem_write_ready)
    );

    always #(`CLK_PERIOD / 2.0) clk = ~clk;

    // External memories. Default (no plusargs): ideal synchronous memory, a request seen at
    // a clock edge is answered on the following edge and every channel has its own port,
    // matching the cocotb Memory model (sim/legacy/helpers/memory.py).
    //
    // SRAM-like model (all optional, defaults reproduce the ideal memory exactly):
    //   +mem_wait=<W>    extra clock cycles before a response (access time). Default 0.
    //   +mem_cycle=<C>   minimum clock cycles between two access starts on one macro port
    //                    (cycle time / busy time). Default 1 = back-to-back accesses.
    //   +data_banks=<B>  0 (default): one data port per channel, no contention.
    //                    1, 2 or 4: data memory is B single-port macros, bank = address % B
    //                    (interleaved), so channels wait for a busy bank.
    // The program memory is one single-port macro and uses mem_wait and mem_cycle.
    // Mapping from a macro datasheet at clock period P: W = ceil(t_access / P) - 1,
    // C = ceil(t_cycle / P). Wrapper and wire delays are not modelled.
    reg [PROGRAM_MEM_DATA_BITS-1:0] program_memory [0:(1<<PROGRAM_MEM_ADDR_BITS)-1];
    reg [DATA_MEM_DATA_BITS-1:0] data_memory [0:(1<<DATA_MEM_ADDR_BITS)-1];
    reg mem_enable = 0;
    integer mem_wait = 0, mem_cycle = 1, data_banks = 0;

    // Per-channel bookkeeping: act = access started, done = answered and waiting for valid
    // to drop, cnt = remaining wait cycles. busy = cycles until a port may start again.
    reg p_act = 0, p_done = 0;
    integer p_cnt = 0, p_busy = 0;
    reg [DATA_MEM_NUM_CHANNELS-1:0] d_act = 0, d_done = 0;
    integer d_cnt [0:DATA_MEM_NUM_CHANNELS-1];
    integer bank_busy [0:DATA_MEM_NUM_CHANNELS-1];
    integer rr = 0;              // rotating priority so a shared port is served fairly
    integer k, n, bank, rr0;
    reg [DATA_MEM_ADDR_BITS-1:0] d_addr;
    reg [PROGRAM_MEM_ADDR_BITS-1:0] p_addr;

    always @(posedge clk) begin
        if (!mem_enable) begin
            p_act = 0; p_cnt = 0; p_busy = 0;
            d_act = 0;
            for (k = 0; k < DATA_MEM_NUM_CHANNELS; k = k + 1) begin
                d_cnt[k] = 0;
                bank_busy[k] = 0;
            end
        end else begin
            // Program memory (single channel)
            if (p_busy > 0) p_busy = p_busy - 1;
            p_addr = program_mem_read_address[0 +: PROGRAM_MEM_ADDR_BITS];
            if (!program_mem_read_valid[0]) begin
                p_act = 0; p_done = 0;
                program_mem_read_ready[0] <= 0;
                program_mem_read_data[0 +: PROGRAM_MEM_DATA_BITS] <= 0;
            end else begin
                if (!p_act && !p_done && p_busy == 0) begin
                    p_act = 1; p_cnt = mem_wait; p_busy = mem_cycle;
                end
                if (p_act && p_cnt > 0) p_cnt = p_cnt - 1;
                else if (p_act) begin
                    p_act = 0; p_done = 1;
                end
                if (p_done) begin
                    program_mem_read_ready[0] <= 1;
                    program_mem_read_data[0 +: PROGRAM_MEM_DATA_BITS] <= program_memory[p_addr];
                end
            end

            // Data memory. A controller channel carries one read or one write at a time.
            for (k = 0; k < DATA_MEM_NUM_CHANNELS; k = k + 1)
                if (bank_busy[k] > 0) bank_busy[k] = bank_busy[k] - 1;
            rr0 = rr;
            for (n = 0; n < DATA_MEM_NUM_CHANNELS; n = n + 1) begin
                k = (rr0 + n) % DATA_MEM_NUM_CHANNELS;
                d_addr = data_mem_write_valid[k] ? data_mem_write_address[k*DATA_MEM_ADDR_BITS +: DATA_MEM_ADDR_BITS]
                                                 : data_mem_read_address[k*DATA_MEM_ADDR_BITS +: DATA_MEM_ADDR_BITS];
                bank = (data_banks == 0) ? k : d_addr % data_banks;
                if (!data_mem_read_valid[k] && !data_mem_write_valid[k]) begin
                    d_act[k] = 0; d_done[k] = 0;
                end else begin
                    if (!d_act[k] && !d_done[k] && bank_busy[bank] == 0) begin
                        d_act[k] = 1; d_cnt[k] = mem_wait; bank_busy[bank] = mem_cycle;
                        rr = (k + 1) % DATA_MEM_NUM_CHANNELS;
                    end
                    if (d_act[k] && d_cnt[k] > 0) d_cnt[k] = d_cnt[k] - 1;
                    else if (d_act[k]) begin
                        d_act[k] = 0; d_done[k] = 1;
                        if (data_mem_write_valid[k])
                            data_memory[d_addr] <= data_mem_write_data[k*DATA_MEM_DATA_BITS +: DATA_MEM_DATA_BITS];
                    end
                end
                data_mem_read_ready[k] <= d_done[k] && data_mem_read_valid[k];
                data_mem_read_data[k*DATA_MEM_DATA_BITS +: DATA_MEM_DATA_BITS] <=
                    (d_done[k] && data_mem_read_valid[k]) ? data_memory[d_addr] : 0;
                data_mem_write_ready[k] <= d_done[k] && data_mem_write_valid[k];
            end
        end
    end

    // Kernels (same programs and data as sim/legacy/test_matadd.py and test_matmul.py)
    integer i, threads, errors, cycles;
    integer launch, launches, total_cycles, total_errors;
    reg [31:0] data_seed;
    reg [7:0] expected;
    reg [8*256-1:0] vcdfile;
    reg [64*1024-1:0] windows;   // accumulated "start end " pairs, printed at the end
    real t_start, t_end;

    // Deterministic 32-bit LCG for launch data (Numerical Recipes constants)
    function [7:0] next_byte;
        input dummy;
        begin
            data_seed = data_seed * 32'd1664525 + 32'd1013904223;
            next_byte = data_seed[31:24];
        end
    endfunction

    task load_kernel;
        begin
            for (i = 0; i < (1<<PROGRAM_MEM_ADDR_BITS); i = i + 1) program_memory[i] = 0;
            for (i = 0; i < (1<<DATA_MEM_ADDR_BITS); i = i + 1) data_memory[i] = 0;
`ifdef MATADD
            program_memory[0]  = 16'b0101000011011110; // MUL R0, %blockIdx, %blockDim
            program_memory[1]  = 16'b0011000000001111; // ADD R0, R0, %threadIdx         ; i = blockIdx * blockDim + threadIdx
            program_memory[2]  = 16'b1001000100000000; // CONST R1, #0                   ; baseA
            program_memory[3]  = 16'b1001001000001000; // CONST R2, #8                   ; baseB
            program_memory[4]  = 16'b1001001100010000; // CONST R3, #16                  ; baseC
            program_memory[5]  = 16'b0011010000010000; // ADD R4, R1, R0                 ; addr(A[i])
            program_memory[6]  = 16'b0111010001000000; // LDR R4, R4
            program_memory[7]  = 16'b0011010100100000; // ADD R5, R2, R0                 ; addr(B[i])
            program_memory[8]  = 16'b0111010101010000; // LDR R5, R5
            program_memory[9]  = 16'b0011011001000101; // ADD R6, R4, R5                 ; C[i] = A[i] + B[i]
            program_memory[10] = 16'b0011011100110000; // ADD R7, R3, R0                 ; addr(C[i])
            program_memory[11] = 16'b1000000001110110; // STR R7, R6
            program_memory[12] = 16'b1111000000000000; // RET
            threads = 8;
`else
            program_memory[0]  = 16'b0101000011011110; // MUL R0, %blockIdx, %blockDim
            program_memory[1]  = 16'b0011000000001111; // ADD R0, R0, %threadIdx         ; i = blockIdx * blockDim + threadIdx
            program_memory[2]  = 16'b1001000100000001; // CONST R1, #1                   ; increment
            program_memory[3]  = 16'b1001001000000010; // CONST R2, #2                   ; N
            program_memory[4]  = 16'b1001001100000000; // CONST R3, #0                   ; baseA
            program_memory[5]  = 16'b1001010000000100; // CONST R4, #4                   ; baseB
            program_memory[6]  = 16'b1001010100001000; // CONST R5, #8                   ; baseC
            program_memory[7]  = 16'b0110011000000010; // DIV R6, R0, R2                 ; row = i // N
            program_memory[8]  = 16'b0101011101100010; // MUL R7, R6, R2
            program_memory[9]  = 16'b0100011100000111; // SUB R7, R0, R7                 ; col = i % N
            program_memory[10] = 16'b1001100000000000; // CONST R8, #0                   ; acc = 0
            program_memory[11] = 16'b1001100100000000; // CONST R9, #0                   ; k = 0
            program_memory[12] = 16'b0101101001100010; // LOOP: MUL R10, R6, R2
            program_memory[13] = 16'b0011101010101001; //   ADD R10, R10, R9
            program_memory[14] = 16'b0011101010100011; //   ADD R10, R10, R3             ; addr(A[i])
            program_memory[15] = 16'b0111101010100000; //   LDR R10, R10
            program_memory[16] = 16'b0101101110010010; //   MUL R11, R9, R2
            program_memory[17] = 16'b0011101110110111; //   ADD R11, R11, R7
            program_memory[18] = 16'b0011101110110100; //   ADD R11, R11, R4             ; addr(B[i])
            program_memory[19] = 16'b0111101110110000; //   LDR R11, R11
            program_memory[20] = 16'b0101110010101011; //   MUL R12, R10, R11
            program_memory[21] = 16'b0011100010001100; //   ADD R8, R8, R12              ; acc += A * B
            program_memory[22] = 16'b0011100110010001; //   ADD R9, R9, R1               ; k++
            program_memory[23] = 16'b0010000010010010; //   CMP R9, R2
            program_memory[24] = 16'b0001100000001100; //   BRn LOOP
            program_memory[25] = 16'b0011100101010000; // ADD R9, R5, R0                 ; addr(C[i])
            program_memory[26] = 16'b1000000010011000; // STR R9, R8
            program_memory[27] = 16'b1111000000000000; // RET
            threads = 4;
`endif
        end
    endtask

    // Inputs for one launch: launch 0 = the original kernel data, later launches random
    task load_data;
        input integer n;
        begin
            for (i = 0; i < (1<<DATA_MEM_ADDR_BITS); i = i + 1) data_memory[i] = 0;
`ifdef MATADD
            for (i = 0; i < 8; i = i + 1) begin
                data_memory[i]     = (n == 0) ? i : next_byte(0);  // Matrix A (1 x 8)
                data_memory[i + 8] = (n == 0) ? i : next_byte(0);  // Matrix B (1 x 8)
            end
`else
            for (i = 0; i < 4; i = i + 1) begin
                data_memory[i]     = (n == 0) ? i + 1 : next_byte(0);  // Matrix A (2 x 2)
                data_memory[i + 4] = (n == 0) ? i + 1 : next_byte(0);  // Matrix B (2 x 2)
            end
`endif
        end
    endtask

    task check_results;
        begin
            errors = 0;
`ifdef MATADD
            for (i = 0; i < 8; i = i + 1) begin
                expected = data_memory[i] + data_memory[i + 8];
                if (data_memory[i + 16] !== expected) begin
                    $display("Mismatch launch %0d C[%0d]: expected %0d, got %0d", launch, i, expected, data_memory[i + 16]);
                    errors = errors + 1;
                end
            end
`else
            for (i = 0; i < 4; i = i + 1) begin
                expected = data_memory[(i/2)*2] * data_memory[4 + (i%2)] + data_memory[(i/2)*2 + 1] * data_memory[6 + (i%2)];
                if (data_memory[i + 8] !== expected) begin
                    $display("Mismatch launch %0d C[%0d]: expected %0d, got %0d", launch, i, expected, data_memory[i + 8]);
                    errors = errors + 1;
                end
            end
`endif
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin
            if (!$value$plusargs("vcdfile=%s", vcdfile)) vcdfile = "build/gpu.vcd";
            $dumpfile(vcdfile);
            $dumpvars(0, dut);
        end
        if (!$value$plusargs("launches=%d", launches)) launches = 1;
        if ($value$plusargs("mem_wait=%d", mem_wait)) begin end
        if ($value$plusargs("mem_cycle=%d", mem_cycle)) begin end
        if ($value$plusargs("data_banks=%d", data_banks)) begin end
        if (mem_wait < 0 || mem_cycle < 1 ||
            !(data_banks == 0 || data_banks == 1 || data_banks == 2 || data_banks == 4)) begin
            $display("FAIL: need +mem_wait >= 0, +mem_cycle >= 1, +data_banks in 0,1,2,4");
            $finish;
        end
        if (mem_wait != 0 || mem_cycle != 1 || data_banks != 0)
            $display("MEM_MODEL wait=%0d cycle=%0d data_banks=%0d", mem_wait, mem_cycle, data_banks);
        if (!$value$plusargs("data_seed=%d", data_seed)) data_seed = 1;
        if (launches < 1) begin
            $display("FAIL: +launches must be >= 1");
            $finish;
        end

        load_kernel;
        windows = "";
        total_cycles = 0;
        total_errors = 0;

        for (launch = 0; launch < launches; launch = launch + 1) begin
            load_data(launch);

            // Reset: several edges, since cores are reset through dispatch's registered core_reset;
            // with one edge the memory controllers leave reset while core fetchers are still X,
            // which a gate-level sim latches forever. Repeated for every launch, because the
            // dispatcher only starts a new kernel from reset.
            reset = 1;
            start = 0;
            mem_enable = 0;
            repeat (4) @(posedge clk);
            #(`CLK_PERIOD / 4.0) reset = 0;

            // Device Control Register
            device_control_write_enable = 1;
            device_control_data = threads;
            @(posedge clk);
            #(`CLK_PERIOD / 4.0) device_control_write_enable = 0;

            // Start
            start = 1;
            mem_enable = 1;
            t_start = $realtime;
            cycles = 0;
            while (done !== 1'b1) begin
                @(posedge clk);
                cycles = cycles + 1;
                if (cycles > 100000) begin
                    $display("FAIL: timeout after %0d cycles (launch %0d)", cycles, launch);
                    $finish;
                end
            end
            t_end = $realtime;
            $sformat(windows, "%0s%0.3f %0.3f ", windows, t_start, t_end);
            #(`CLK_PERIOD / 4.0);

            check_results;
            total_errors = total_errors + errors;
            total_cycles = total_cycles + cycles;
            if (launches > 1)
                $display("Launch %0d: %0d cycles, %0d errors", launch, cycles, errors);
        end

        if (launches == 1)
            $display("Completed in %0d cycles (%0.2f ns at %0.2f ns clock)", cycles, cycles * `CLK_PERIOD * 1.0, `CLK_PERIOD * 1.0);
        else
            $display("Completed %0d launches in %0d kernel cycles (%0.2f ns at %0.2f ns clock)",
                     launches, total_cycles, total_cycles * `CLK_PERIOD * 1.0, `CLK_PERIOD * 1.0);
        $display("KERNEL_WINDOWS_NS %0s", windows);
        if (total_errors == 0) $display("PASS");
        else $display("FAIL: %0d errors", total_errors);
        $finish;
    end
endmodule
