module mips_cpu (
    input clk, reset,
    output [31:0] pc
);
    // Internal signals
    wire [31:0] instr, alu_out, rd_data1, rd_data2, write_data;
    wire reg_write, alu_src, mem_write, mem_to_reg, branch;
    wire [2:0] alu_ctrl;
    
    // Instruction Fetch
    assign instr = instruction_memory[pc[7:2]]; 
    
    // Datapath
    reg_file rf(clk, reg_write, instr[25:21], instr[20:16], instr[15:11], write_data, rd_data1, rd_data2);
    control_unit cu(instr[31:26], instr[5:0], reg_write, alu_src, mem_write, mem_to_reg, branch, alu_ctrl);
    alu alu1(rd_data1, alu_src ? {{16{instr[15]}}, instr[15:0]} : rd_data2, alu_ctrl, alu_out);
    data_memory dm(clk, mem_write, alu_out, rd_data2, read_data);
    
    // Writeback
    assign write_data = mem_to_reg ? read_data : alu_out;
    
    // PC Update
    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 0;
        else pc <= pc + 4; // Simplified (ignoring branches for brevity)
    end
endmodule
