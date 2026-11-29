`timescale 1ns/1ps

// Directed A2 check at the top-level memory interface (sv2v-flattened ports:
// channel k occupies [k*8 +: 8]).
// Run with +threads=1,3,5,7 and +delay=1,2,4,8.
module tb_a2;
    reg clk = 0;
    reg reset = 1;
    reg start = 0;
    wire done;
    reg device_control_write_enable = 0;
    reg [7:0] device_control_data = 0;

    wire [0:0] program_mem_read_valid;
    wire [7:0] program_mem_read_address;
    reg [0:0] program_mem_read_ready = 0;
    reg [15:0] program_mem_read_data = 0;
    wire [3:0] data_mem_read_valid;
    wire [31:0] data_mem_read_address;
    reg [3:0] data_mem_read_ready = 0;
    reg [31:0] data_mem_read_data;
    wire [3:0] data_mem_write_valid;
    wire [31:0] data_mem_write_address;
    wire [31:0] data_mem_write_data;
    reg [3:0] data_mem_write_ready = 0;

    gpu dut (
        .clk(clk), .reset(reset), .start(start), .done(done),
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

    always #1.45 clk = ~clk;

    reg [15:0] program_memory [0:255];
    reg [7:0] data_memory [0:255];
    reg mem_enable = 0;
    integer delay_cycles;
    integer program_wait = 0;
    reg program_inflight = 0;
    reg [7:0] program_address_hold;
    integer read_wait [0:3];
    integer write_wait [0:3];
    reg [3:0] read_inflight = 0;
    reg [3:0] write_inflight = 0;
    reg [7:0] read_address_hold [0:3];
    reg [7:0] write_address_hold [0:3];
    reg [7:0] write_data_hold [0:3];
    integer channel;
    always @(posedge clk) begin
        if (mem_enable) begin
            if (program_mem_read_valid[0]) begin
                if (!program_inflight) begin
                    program_inflight <= 1;
                    program_address_hold <= program_mem_read_address;
                end else if (program_mem_read_address !== program_address_hold)
                    $fatal(1, "program request address changed");
                if (program_wait < delay_cycles) begin
                    program_wait <= program_wait + 1;
                    if (program_wait + 1 == delay_cycles) begin
                        program_mem_read_ready[0] <= 1;
                        program_mem_read_data <= program_memory[program_mem_read_address];
                    end
                end
            end else begin
                program_inflight <= 0;
                program_wait <= 0;
                program_mem_read_ready[0] <= 0;
            end
            for (channel = 0; channel < 4; channel = channel + 1) begin
                if (data_mem_read_valid[channel]) begin
                    if (!read_inflight[channel]) begin
                        read_inflight[channel] <= 1;
                        read_address_hold[channel] <= data_mem_read_address[channel*8 +: 8];
                    end else if (data_mem_read_address[channel*8 +: 8] !== read_address_hold[channel])
                        $fatal(1, "data read address changed");
                    if (read_wait[channel] < delay_cycles) begin
                        read_wait[channel] <= read_wait[channel] + 1;
                        if (read_wait[channel] + 1 == delay_cycles) begin
                            data_mem_read_ready[channel] <= 1;
                            data_mem_read_data[channel*8 +: 8] <=
                                data_memory[data_mem_read_address[channel*8 +: 8]];
                        end
                    end
                end else begin
                    read_inflight[channel] <= 0;
                    read_wait[channel] <= 0;
                    data_mem_read_ready[channel] <= 0;
                end
                if (data_mem_write_valid[channel]) begin
                    if (!write_inflight[channel]) begin
                        write_inflight[channel] <= 1;
                        write_address_hold[channel] <= data_mem_write_address[channel*8 +: 8];
                        write_data_hold[channel] <= data_mem_write_data[channel*8 +: 8];
                    end else if (data_mem_write_address[channel*8 +: 8] !== write_address_hold[channel] ||
                                 data_mem_write_data[channel*8 +: 8] !== write_data_hold[channel])
                        $fatal(1, "data write payload changed");
                    if (write_wait[channel] < delay_cycles) begin
                        write_wait[channel] <= write_wait[channel] + 1;
                        if (write_wait[channel] + 1 == delay_cycles) begin
                            data_mem_write_ready[channel] <= 1;
                            data_memory[data_mem_write_address[channel*8 +: 8]] <=
                                data_mem_write_data[channel*8 +: 8];
                        end
                    end
                end else begin
                    write_inflight[channel] <= 0;
                    write_wait[channel] <= 0;
                    data_mem_write_ready[channel] <= 0;
                end
            end
        end
    end

    reg [2:0] previous_core_state = 0;
    always @(posedge clk) begin
        if (!reset && start) begin
            if (dut.cores[0].core_instance.core_state == 3'b011)
                $fatal(1, "obsolete REQUEST state reached");
            if (previous_core_state == 3'b010 &&
                dut.cores[0].core_instance.core_state != 3'b100)
                $fatal(1, "DECODE did not advance to WAIT");
        end
        previous_core_state <= dut.cores[0].core_instance.core_state;
    end

    integer i, threads, cycles;
    initial begin
        program_mem_read_data = 0;
        threads = 7;
        if ($value$plusargs("threads=%d", threads)) begin end
        delay_cycles = 1;
        if ($value$plusargs("delay=%d", delay_cycles)) begin end
        if (threads < 1 || threads > 7) $fatal(1, "invalid thread count");
        if (delay_cycles < 1 || delay_cycles > 8) $fatal(1, "invalid delay");
        for (i = 0; i < 256; i = i + 1) begin
            program_memory[i] = 0;
            data_memory[i] = 8'hAA;
        end
        for (i = 0; i < 4; i = i + 1) begin
            read_wait[i] = 0;
            write_wait[i] = 0;
            data_mem_read_data[i*8 +: 8] = 0;
        end

        program_memory[0]  = {4'h5, 4'd0, 4'd13, 4'd14}; // R0 = block * 4
        program_memory[1]  = {4'h3, 4'd0, 4'd0, 4'd15};  // R0 += lane
        program_memory[2]  = {4'h9, 4'd1, 8'd5};
        program_memory[3]  = {4'h9, 4'd2, 8'd7};
        program_memory[4]  = {4'h3, 4'd3, 4'd1, 4'd2};   // R3 = 12
        program_memory[5]  = {4'h9, 4'd4, 8'd32};
        program_memory[6]  = {4'h3, 4'd4, 4'd4, 4'd0};   // per-thread address
        program_memory[7]  = {4'h8, 4'd0, 4'd4, 4'd3};   // STR [R4], R3
        program_memory[8]  = {4'h7, 4'd5, 4'd4, 4'd0};   // LDR R5, [R4]
        program_memory[9]  = {4'h2, 4'd0, 4'd1, 4'd2};   // negative
        program_memory[10] = {4'h1, 3'b100, 1'b0, 8'd12};
        program_memory[11] = 16'hF000;                  // wrong branch: early RET
        program_memory[12] = {4'h2, 4'd0, 4'd2, 4'd1};   // positive
        program_memory[13] = {4'h1, 3'b001, 1'b0, 8'd15};
        program_memory[14] = 16'hF000;
        program_memory[15] = {4'h2, 4'd0, 4'd5, 4'd3};   // zero
        program_memory[16] = {4'h1, 3'b010, 1'b0, 8'd18};
        program_memory[17] = 16'hF000;
        program_memory[18] = {4'h9, 4'd6, 8'd1};
        program_memory[19] = {4'h3, 4'd7, 4'd5, 4'd6};   // R7 = 13
        program_memory[20] = {4'h9, 4'd8, 8'd40};
        program_memory[21] = {4'h3, 4'd8, 4'd8, 4'd0};
        program_memory[22] = {4'h8, 4'd0, 4'd8, 4'd7};
        program_memory[23] = 16'hF000;

        repeat (4) @(posedge clk);
        #0.725 reset = 0;
        device_control_write_enable = 1;
        device_control_data = threads;
        @(posedge clk);
        #0.725 device_control_write_enable = 0;
        start = 1;
        mem_enable = 1;
        cycles = 0;
        while (done !== 1'b1) begin
            @(posedge clk);
            cycles = cycles + 1;
            if (cycles > 10000) $fatal(1, "timeout");
        end
        #0.725;
        for (i = 0; i < 8; i = i + 1) begin
            if (data_memory[32+i] !== (i < threads ? 8'd12 : 8'hAA))
                $fatal(1, "scratch[%0d]=%0d", i, data_memory[32+i]);
            if (data_memory[40+i] !== (i < threads ? 8'd13 : 8'hAA))
                $fatal(1, "result[%0d]=%0d", i, data_memory[40+i]);
        end
        $display("PASS A2 threads=%0d delay=%0d cycles=%0d", threads, delay_cycles, cycles);
        $finish;
    end
endmodule
