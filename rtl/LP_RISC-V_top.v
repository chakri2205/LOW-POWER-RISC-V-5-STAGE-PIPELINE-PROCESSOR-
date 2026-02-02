`timescale 1ns / 1ps

module riscv_top_lp(
    input clk,
    input rst,
    output [31:0] pc_out,
    output [31:0] ins_out,
    output [31:0] alu_result_out
);

    // ----------------- Internal Wires -----------------
    wire [31:0] pc;
    wire [31:0] ins_code;
    wire [31:0] data_rs1, data_rs2;
    wire [3:0]  alu_control;
    wire        reg_write_enable;
    wire [31:0] alu_out;

    // ----------------- LOW POWER ENABLES -----------------
    wire pc_en, if_id_en, id_ex_en, ex_mem_en, mem_wb_en;
    wire instr_valid;   // instruction validity (power control)

    // ----------------- Pipeline Registers -----------------
    reg  [63:0] pipeline_IF_ID;    // { pc, instruction }
    reg  [73:0] pipeline_ID_EX;    // { op1, op2, rd, alu_ctrl, we }
    reg  [37:0] pipeline_EX_MEM;   // { alu_out, rd, we }
    reg  [37:0] pipeline_MEM_WB;   // { wb_data, rd, we }

    // ----------------- IF/ID Unpack -----------------
    wire [31:0] IF_ID_ins = pipeline_IF_ID[31:0];

    // ----------------- Instruction Decode -----------------
    wire [6:0] opcode = IF_ID_ins[6:0];
    wire [4:0] rd     = IF_ID_ins[11:7];
    wire [2:0] funct3 = IF_ID_ins[14:12];
    wire [4:0] rs1    = IF_ID_ins[19:15];
    wire [4:0] rs2    = IF_ID_ins[24:20];
    wire [6:0] funct7 = IF_ID_ins[31:25];

    wire [31:0] imm_i = {{20{IF_ID_ins[31]}}, IF_ID_ins[31:20]};

    // ----------------- ID/EX Unpack -----------------
    wire [31:0] ID_EX_op1  = pipeline_ID_EX[73:42];
    wire [31:0] ID_EX_op2  = pipeline_ID_EX[41:10];
    wire [4:0]  ID_EX_rd   = pipeline_ID_EX[9:5];
    wire [3:0]  ID_EX_ctrl = pipeline_ID_EX[4:1];
    wire        ID_EX_we   = pipeline_ID_EX[0];

    // ----------------- EX/MEM Unpack -----------------
    wire [31:0] EX_MEM_alu_out = pipeline_EX_MEM[37:6];
    wire [4:0]  EX_MEM_rd      = pipeline_EX_MEM[5:1];
    wire        EX_MEM_we      = pipeline_EX_MEM[0];

    // ----------------- MEM/WB Unpack -----------------
    wire [31:0] MEM_WB_wb_data = pipeline_MEM_WB[37:6];
    wire [4:0]  MEM_WB_rd      = pipeline_MEM_WB[5:1];
    wire        MEM_WB_we      = pipeline_MEM_WB[0];

    // ----------------- IFU (LOW POWER) -----------------
    instruction_fetch_unit_lp ifu_lp (
        .clk   (clk),
        .rst   (rst),
        .pc_en (pc_en),
        .pc    (pc)
    );

    // ----------------- IMU -----------------
    instruction_memory_unit imu (
        .pc       (pc),
        .ins_code (ins_code)
    );

    // ----------------- RFU (LOW POWER) -----------------
    register_file_unit_lp rfu_lp (
        .clk              (clk),
        .rst              (rst),
        .rs1              (rs1),
        .rs2              (rs2),
        .rd               (MEM_WB_rd),
        .write_data       (MEM_WB_wb_data),
        .reg_write_enable (MEM_WB_we),
        .data_rs1         (data_rs1),
        .data_rs2         (data_rs2)
    );

    // ----------------- CONTROL UNIT -----------------
    control_unit_lp cu_lp (
        .opcode           (opcode),
        .funct3           (funct3),
        .funct7           (funct7),
        .alu_control      (alu_control),
        .reg_write_enable (reg_write_enable)
    );

    // ----------------- ALU -----------------
    arithmetic_logic_unit alu (
        .operand1    (ID_EX_op1),
        .operand2    (ID_EX_op2),
        .alu_control (ID_EX_ctrl),
        .alu_result  (alu_out),
        .zero_flag   ()
    );

    // ----------------- INSTRUCTION VALID (POWER LOGIC) -----------------
    // When instruction memory returns X → program finished
    assign instr_valid = (ins_code !== 32'hxxxxxxxx);

    // ----------------- CLOCK ENABLE CONTROL -----------------
    assign pc_en     = instr_valid;
    assign if_id_en  = instr_valid;
    assign id_ex_en  = instr_valid;
    assign ex_mem_en = instr_valid;
    assign mem_wb_en = instr_valid;

    // ----------------- PIPELINE REGISTERS -----------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pipeline_IF_ID  <= 64'd0;
            pipeline_ID_EX  <= 74'd0;
            pipeline_EX_MEM <= 38'd0;
            pipeline_MEM_WB <= 38'd0;
        end else begin
            if (if_id_en)
                pipeline_IF_ID <= { pc, ins_code };

            if (id_ex_en)
                pipeline_ID_EX <= { data_rs1,
                                    (opcode == 7'b0010011) ? imm_i : data_rs2,
                                    rd,
                                    alu_control,
                                    reg_write_enable };

            if (ex_mem_en)
                pipeline_EX_MEM <= { alu_out, ID_EX_rd, ID_EX_we };

            if (mem_wb_en)
                pipeline_MEM_WB <= { EX_MEM_alu_out, EX_MEM_rd, EX_MEM_we };
        end
    end

    // ----------------- Outputs -----------------
    assign pc_out         = pc;
    assign ins_out        = ins_code;
    assign alu_result_out = alu_out;

endmodule
