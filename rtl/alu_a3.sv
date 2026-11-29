// A3 variant of rtl/alu.sv (EXECUTE fused into UPDATE). Selected with VARIANT=a3; see Makefile.
`default_nettype none
`timescale 1ns/1ns

// ARITHMETIC-LOGIC UNIT
// > Executes computations on register values
// > In this minimal implementation, the ALU supports the 4 basic arithmetic operations
// > Each thread in each core has it's own ALU
// > ADD, SUB, MUL, DIV instructions are all executed here
module alu (
    input wire clk,
    input wire reset,
    input wire enable, // If current block has less threads then block size, some ALUs will be inactive

    input reg [2:0] core_state,

    input reg [1:0] decoded_alu_arithmetic_mux,
    input reg decoded_alu_output_mux,

    input reg [7:0] rs,
    input reg [7:0] rt,
    output wire [7:0] alu_out
);
    localparam ADD = 2'b00,
        SUB = 2'b01,
        MUL = 2'b10,
        DIV = 2'b11;

    // A3: no output register. rs/rt are stable from REQUEST, so the result is valid
    // when the register file and NZP capture it in UPDATE.
    reg [7:0] alu_out_reg;
    assign alu_out = alu_out_reg;

    always @* begin
        if (decoded_alu_output_mux == 1) begin
            // N/Z/P = less-than/equal/greater-than, compared directly (see alu.sv)
            alu_out_reg = {5'b0, (rs < rt), (rs == rt), (rs > rt)};
        end else begin
            case (decoded_alu_arithmetic_mux)
                ADD: alu_out_reg = rs + rt;
                SUB: alu_out_reg = rs - rt;
                MUL: alu_out_reg = rs * rt;
                DIV: alu_out_reg = rs / rt;
            endcase
        end
    end
endmodule
