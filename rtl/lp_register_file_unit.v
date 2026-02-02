`timescale 1ns / 1ps
module register_file_unit_lp(
    input clk,
    input rst,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] write_data,
    input reg_write_enable,

    output [31:0] data_rs1,
    output [31:0] data_rs2
);

    reg [31:0] registers [0:31];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;   // RISC-V compliant
        end else if (reg_write_enable && rd != 0) begin
            registers[rd] <= write_data; // write only when needed
        end
        // else: no switching ? low power
    end

    assign data_rs1 = (rs1 == 0) ? 32'b0 : registers[rs1];
    assign data_rs2 = (rs2 == 0) ? 32'b0 : registers[rs2];

endmodule




