`timescale 1ns / 1ps

module lpriscv_tb;

    // Testbench-driven signals
    reg clk;
    reg rst;

    // DUT outputs
    wire [31:0] pc_out;
    wire [31:0] ins_out;
    wire [31:0] alu_result_out;

    // Previous PC for low-power detection
    reg [31:0] prev_pc;

    // Instantiate DUT (LOW POWER TOP)
    riscv_top_lp dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .ins_out(ins_out),
        .alu_result_out(alu_result_out)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Cycle counter
    reg [31:0] cycle;

    initial begin
        cycle   = 0;
        clk     = 0;
        rst     = 1;
        prev_pc = 32'hFFFFFFFF;

        #10 rst = 0;     // release reset
        #200 $finish;
    end

    // ---------------- PIPELINE + LOW POWER LOGGER ----------------
    always @(posedge clk) begin
        cycle <= cycle + 1;

        $display("Cycle=%0d Time=%0t", cycle, $time);

        // -------- LOW POWER MONITOR --------
        if (pc_out == prev_pc)
            $display("  LP-MON: PC HOLD (Low Power) | PC=%h", pc_out);
        else
            $display("  LP-MON: PC TOGGLE           | PC=%h", pc_out);

        prev_pc <= pc_out;

        // IF/ID stage
        $display("  IF/ID : PC=%h | INS=%h",
                 dut.pipeline_IF_ID[63:32],
                 dut.pipeline_IF_ID[31:0]);

        // ID/EX stage
        $display("  ID/EX : OP1=%h | OP2=%h | RD=%0d | ALU_CTRL=%0d | WE=%b",
                 dut.pipeline_ID_EX[73:42],
                 dut.pipeline_ID_EX[41:10],
                 dut.pipeline_ID_EX[9:5],
                 dut.pipeline_ID_EX[4:1],
                 dut.pipeline_ID_EX[0]);

        // EX/MEM stage
        $display("  EX/MEM: ALU_OUT=%h | RD=%0d | WE=%b",
                 dut.pipeline_EX_MEM[37:6],
                 dut.pipeline_EX_MEM[5:1],
                 dut.pipeline_EX_MEM[0]);

        // MEM/WB stage
        $display("  MEM/WB: WB_DATA=%h | RD=%0d | WE=%b",
                 dut.pipeline_MEM_WB[37:6],
                 dut.pipeline_MEM_WB[5:1],
                 dut.pipeline_MEM_WB[0]);

        // Outputs
        $display("  OUTS  : PC=%h | INS=%h | ALU_RES=%h",
                 pc_out, ins_out, alu_result_out);

        // Writeback info (derived from pipeline register)
        if (dut.pipeline_MEM_WB[0])
            $display("  WB    : Write x%0d <= %h",
                     dut.pipeline_MEM_WB[5:1],
                     dut.pipeline_MEM_WB[37:6]);

        $display("---------------------------------------------------");
    end

endmodule






