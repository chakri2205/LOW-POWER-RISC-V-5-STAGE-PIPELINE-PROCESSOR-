`timescale 1ns / 1ps
module instruction_fetch_unit_lp(
// LOW-POWER IFU WITH CLOCK ENABLE
    input  clk,
    input  rst,
    input  pc_en,           // clock enable for PC
    output reg [31:0] pc
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 32'b0;          // reset PC
        end else if (pc_en) begin
            pc <= pc + 4;         // update PC only when enabled
        end
        // else: PC holds value (no toggling ? low power)
    end

endmodule
