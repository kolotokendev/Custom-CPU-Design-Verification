module cpu #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input [DATA_WIDTH - 1:0] mem,
    input [DATA_WIDTH - 1:0] in,
    input control,
    output status,
    output we,
    output [ADDR_WIDTH - 1:0] addr,
    output [DATA_WIDTH - 1:0] data,
    output [DATA_WIDTH - 1:0] out,
    output [ADDR_WIDTH - 1:0] pc,
    output [ADDR_WIDTH - 1:0] sp
);

    reg [DATA_WIDTH - 1:0] out_reg, out_reg_next;
    assign out = out_reg;

    reg we_reg, we_reg_next;
    assign we = we_reg;

    reg status_reg, status_reg_next;
    assign status = status_reg;

    // PC Register
    localparam PC_START_ADDR = 8;
    reg pc_cl, pc_ld, pc_inc, pc_dec, pc_sr, pc_ir, pc_sl, pc_il;
    reg [ADDR_WIDTH - 1:0] pc_in;

    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) pc_reg(
        .clk(clk),
        .rst_n(rst_n),
        .cl(pc_cl),
        .ld(pc_ld),
        .in(pc_in),
        .inc(pc_inc),
        .dec(pc_dec),
        .sr(pc_sr),
        .ir(pc_ir),
        .sl(pc_sl),
        .il(pc_il),
        .out(pc)
    );

    // SP register.
    reg sp_cl, sp_ld, sp_inc, sp_dec, sp_sr, sp_ir, sp_sl, sp_il;
    reg [ADDR_WIDTH - 1:0] sp_in;

    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) sp_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(sp_cl),
        .ld(sp_ld),
        .in(sp_in),
        .inc(sp_inc),
        .dec(sp_dec),
        .sr(sp_sr),
        .ir(sp_ir),
        .sl(sp_sl),
        .il(sp_il),
        .out(sp)
    );

    // IR register.
    localparam IR_WIDTH = 32;
    reg ir_cl, ir_ld, ir_inc, ir_dec, ir_sr, ir_ir, ir_sl, ir_il;
    reg [IR_WIDTH - 1:0] ir_in;
    wire [IR_WIDTH - 1:0] ir_out;

    register #(
        .DATA_WIDTH(IR_WIDTH)
    ) ir_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(ir_cl),
        .ld(ir_ld),
        .in(ir_in),
        .inc(ir_inc),
        .dec(ir_dec),
        .sr(ir_sr),
        .ir(ir_ir),
        .sl(ir_sl),
        .il(ir_il),
        .out(ir_out)
    );

    // MAR register.
    reg mar_cl, mar_ld, mar_inc, mar_dec, mar_sr, mar_ir, mar_sl, mar_il;
    reg [ADDR_WIDTH - 1:0] mar_in;
    wire [ADDR_WIDTH - 1:0] mar_out;
    assign addr = mar_out;
    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) mar_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(mar_cl),
        .ld(mar_ld),
        .in(mar_in),
        .inc(mar_inc),
        .dec(mar_dec),
        .sr(mar_sr),
        .ir(mar_ir),
        .sl(mar_sl),
        .il(mar_il),
        .out(mar_out)
    );

    // MDR register.
    reg mdr_cl, mdr_ld, mdr_inc, mdr_dec, mdr_sr, mdr_ir, mdr_sl, mdr_il;
    reg [DATA_WIDTH - 1:0] mdr_in;
    wire [DATA_WIDTH - 1:0] mdr_out;
    assign data = mdr_out;
    register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) mdr_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(mdr_cl),
        .ld(mdr_ld),
        .in(mdr_in),
        .inc(mdr_inc),
        .dec(mdr_dec),
        .sr(mdr_sr),
        .ir(mdr_ir),
        .sl(mdr_sl),
        .il(mdr_il),
        .out(mdr_out)
    );

    // A register.
    reg a_cl, a_ld, a_inc, a_dec, a_sr, a_ir, a_sl, a_il;
    reg [DATA_WIDTH - 1:0] a_in;
    wire [DATA_WIDTH - 1:0] a_out;

    register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) a_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(a_cl),
        .ld(a_ld),
        .in(a_in),
        .inc(a_inc),
        .dec(a_dec),
        .sr(a_sr),
        .ir(a_ir),
        .sl(a_sl),
        .il(a_il),
        .out(a_out)
    );

    reg [2:0] alu_oc;
    reg [DATA_WIDTH - 1:0] alu_a;
    reg [DATA_WIDTH - 1:0] alu_b;
    wire [DATA_WIDTH - 1:0] alu_f;

    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alu_inst (
        .oc(alu_oc),
        .a(alu_a),
        .b(alu_b),
        .f(alu_f)
    );

    // ------------------------------------------------------
    localparam DIRECT_ADDRESING = 1'b0;
    localparam INDIRECT_ADDRESING = 1'b1;

    localparam FIRST_OPPERAND_ADDRESSING_OFFSET = 11;
    localparam FIRST_OPERAND_OFFSET_START = 8;
    localparam FIRST_OPERAND_OFFSET_END = 10;

    localparam SECOND_OPPERAND_ADDRESSING_OFFSET = 7;
    localparam SECOND_OPERAND_OFFSET_START = 4;
    localparam SECOND_OPERAND_OFFSET_END = 6;

    localparam THIRD_OPPERAND_ADDRESSING_OFFSET = 3;
    localparam THIRD_OPERAND_OFFSET_START = 0;
    localparam THIRD_OPERAND_OFFSET_END = 2;

    localparam OPERATION_CODE_OFFSET_START = 12;
    localparam OPERATION_CODE_OFFSET_END = 15;
	 
    // ------------------------------------------------------
    localparam MOV_OP_CODE = 4'b0000;
    localparam ADD_OP_CODE = 4'b0001;
    localparam SUB_OP_CODE = 4'b0010;
    localparam MUL_OP_CODE = 4'b0011;
    localparam DIV_OP_CODE = 4'b0100;
    localparam IN_OP_CODE  = 4'b0111;
    localparam OUT_OP_CODE = 4'b1000;
    localparam STOP_OP_CODE = 4'b1111;
    // ------------------------------------------------------
	 
    // ALU op codes
    localparam ADD_ALU_OP_CODE = 3'b000;
    localparam SUB_ALU_OP_CODE = 3'b001;
    localparam MUL_ALU_OP_CODE = 3'b010;
    localparam DIV_ALU_OP_CODE = 3'b011;
    localparam NOT_ALU_OP_CODE = 3'b100;
    localparam XOR_ALU_OP_CODE = 3'b101;
    localparam OR_ALU_OP_CODE = 3'b110;
    localparam AND_ALU_OP_CODE  = 3'b111;

    // reset

    localparam INIT = 0;
	 localparam FETCH_1 = 1;
	 localparam FETCH_2 = 2;
	 localparam FETCH_3 = 3;
	 localparam DECODE = 4;
	 localparam EXECUTE_1 = 5;
	 localparam EXECUTE_2 = 6;
	 localparam EXECUTE_3 = 7;
	 localparam HALT = 8;

    localparam FETCH_INST = 0;
    localparam FETCH_X = 1;
    localparam FETCH_Y = 2;
    localparam FETCH_Z = 3;
    localparam FETCH_IND_X = 4;
	 localparam FETCH_IND_Y = 5;
	 localparam FETCH_IND_Z = 6;

	 
    reg [4:0] state_reg, state_next;
	 reg [4:0] substate_reg, substate_next;

    // ------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_reg <= INIT;
            out_reg <= {DATA_WIDTH{1'b0}};
            we_reg <= 1'b0;
            status_reg <= 1'b0;
        end
        else begin
            state_reg <= state_next;
				substate_reg <= substate_next;
            out_reg <= out_reg_next;
            we_reg <= we_reg_next;
            status_reg <= status_reg_next;
        end
    end

    always @(*) begin 
        // Default control signals values.
        pc_in = pc; pc_cl = 1'b0; pc_ld = 1'b0; pc_inc = 1'b0; pc_dec = 1'b0; pc_sr = 1'b0; pc_ir = 1'b0; pc_sl = 1'b0; pc_il = 1'b0;
        sp_in = sp; sp_cl = 1'b0; sp_ld = 1'b0; sp_inc = 1'b0; sp_dec = 1'b0; sp_sr = 1'b0; sp_ir = 1'b0; sp_sl = 1'b0; sp_il = 1'b0;
        ir_in = ir_out; ir_cl = 1'b0; ir_ld = 1'b0; ir_inc = 1'b0; ir_dec = 1'b0; ir_sr = 1'b0; ir_ir = 1'b0; ir_sl = 1'b0; ir_il = 1'b0;
        mar_in = mar_out; mar_cl = 1'b0; mar_ld = 1'b0; mar_inc = 1'b0; mar_dec = 1'b0; mar_sr = 1'b0; mar_ir = 1'b0; mar_sl = 1'b0; mar_il = 1'b0;
        mdr_in = mem; mdr_cl = 1'b0; mdr_ld = 1'b0; mdr_inc = 1'b0; mdr_dec = 1'b0; mdr_sr = 1'b0; mdr_ir = 1'b0; mdr_sl = 1'b0; mdr_il = 1'b0;
        a_in = a_out; a_cl = 1'b0; a_ld = 1'b0; a_inc = 1'b0; a_dec = 1'b0; a_sr = 1'b0; a_ir = 1'b0; a_sl = 1'b0; a_il = 1'b0;
        alu_oc = 3'b000; alu_a = {DATA_WIDTH{1'b0}}; alu_b = {DATA_WIDTH{1'b0}}; 
        state_next = state_reg;
		  substate_next = substate_reg;
        out_reg_next = out_reg;
        we_reg_next = 1'b0;
        status_reg_next = 1'b0;

        case (state_reg)
            INIT: begin
                pc_in = {ADDR_WIDTH{1'b0}} + PC_START_ADDR;
                pc_ld = 1'b1;
                sp_in = {ADDR_WIDTH{1'b1}};
                sp_ld = 1'b1;
                state_next = FETCH_1;
					 substate_next = FETCH_INST;
            end
            FETCH_1: begin
					case(substate_reg)
					   FETCH_INST: begin
						   mar_in = pc;
							mar_ld = 1'b1;
							pc_inc = 1'b1;
						end
						FETCH_X: begin
						   mar_in = {{3{1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                     mar_ld = 1'b1;
						end
						FETCH_Y: begin
						   mar_in = {{3{1'b0}}, ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START]};
                     mar_ld = 1'b1;
						end
						FETCH_Z: begin
						   mar_in = {{3{1'b0}}, ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START]};
                     mar_ld = 1'b1;
						end
						FETCH_IND_X,
						FETCH_IND_Y,
						FETCH_IND_Z: begin
						   mar_in = mdr_out[ADDR_WIDTH-1:0];
                     mar_ld = 1'b1;
						end
					endcase
					state_next = FETCH_2;
					end
					
				FETCH_2: begin
					 we_reg_next = 1'b0;
                state_next = FETCH_3;
					 end
					 
				FETCH_3: begin
                mdr_ld = 1'b1;
                state_next = DECODE;
					 end
					 
				DECODE: begin
					case(substate_reg)
					
					   FETCH_INST: begin
						   ir_in[15:0] = mdr_out;
                     ir_ld = 1'b1;
							//out_reg_next = mdr_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START];
   						case (mdr_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
								  MOV_OP_CODE,
								  ADD_OP_CODE,
								  SUB_OP_CODE,
								  MUL_OP_CODE: begin
										// check first operand addressing mode.
										if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
											 substate_next = FETCH_X;
											 state_next = FETCH_1;
											 end
										else begin
											 substate_next = FETCH_Y;
											 state_next = FETCH_1;
											 end
								  end
								  IN_OP_CODE: begin
										// check first operand addressing mode.
										if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
											 substate_next = FETCH_X;
											 state_next = FETCH_1;
											 end
										else 
											 state_next = EXECUTE_1;
								  end
								  DIV_OP_CODE: begin
										// DIV doesn't work.
										state_next = INIT;
								  end
								  OUT_OP_CODE,
								  STOP_OP_CODE: begin
										substate_next = FETCH_X;
										state_next = FETCH_1;
								  end
                     endcase;
							
						end
						
						FETCH_X: begin
							case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
								  MOV_OP_CODE,
								  ADD_OP_CODE,
								  SUB_OP_CODE,
								  MUL_OP_CODE : begin
										ir_in = {mdr_out, ir_out[15:0]};
                              ir_ld = 1'b1;
										substate_next = FETCH_Y;
										state_next = FETCH_1;
								  end
                          IN_OP_CODE: begin
										ir_in = {mdr_out, ir_out[15:0]};
                              ir_ld = 1'b1;
										state_next = EXECUTE_1;
								  end							  
								  OUT_OP_CODE : begin
								       if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
										 		substate_next = FETCH_IND_X;
										      state_next = FETCH_1;
										      end
                               else begin
												ir_in = {mdr_out, ir_out[15:0]};
												ir_ld = 1'b1;
						   					state_next = EXECUTE_1;
												end
								  end
								  STOP_OP_CODE: begin
								       if((ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) && (ir_out[FIRST_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000)) begin
										 		substate_next = FETCH_IND_X;
										      state_next = FETCH_1;
										      end
                               else if((ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) && (ir_out[FIRST_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000)) begin
												ir_in = {mdr_out, ir_out[15:0]};
												ir_ld = 1'b1;
										 		substate_next = FETCH_Y;
										      state_next = FETCH_1;
										      end
	   						  end
						   endcase;
						end
						
						FETCH_IND_X: begin
							case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
    							  OUT_OP_CODE : begin
												ir_in = {mdr_out, ir_out[15:0]};
												ir_ld = 1'b1;
						   					state_next = EXECUTE_1;
												end
								  STOP_OP_CODE: begin
												ir_in = {mdr_out, ir_out[15:0]};
												ir_ld = 1'b1;
						   					state_next = FETCH_1;	
                                    substate_next = FETCH_Y;												
	   						  end
						   endcase;
						end
						
						FETCH_Y: begin
							case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
								  MOV_OP_CODE : begin
										if(ir_out[SECOND_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
										 		substate_next = FETCH_IND_Y;
										      state_next = FETCH_1;
										      end
                               else begin
												a_in = mdr_out;
												a_ld = 1'b1;
						   					state_next = EXECUTE_1;
												end
								  end
								  ADD_OP_CODE,
								  SUB_OP_CODE,
								  MUL_OP_CODE : begin
										if(ir_out[SECOND_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
										 		substate_next = FETCH_IND_Y;
										      state_next = FETCH_1;
										      end
                               else begin
												a_in = mdr_out;
												a_ld = 1'b1;
						   					state_next = FETCH_1;
												substate_next = FETCH_Z;
												end
								  end
								  STOP_OP_CODE: begin
								       if((ir_out[SECOND_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) && (ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START] != 3'b000)) begin
										 		substate_next = FETCH_IND_Y;
										      state_next = FETCH_1;
										      end
                               else if((ir_out[SECOND_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) && (ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START] != 3'b000)) begin
												a_in = mdr_out;
												a_ld = 1'b1;
						   					state_next = FETCH_1;
												substate_next = FETCH_Z;
										      end
	   						  end
						   endcase;
						end
						
						FETCH_IND_Y: begin
								a_in = mdr_out;
								a_ld = 1'b1;
						   	state_next = FETCH_1;
								substate_next = FETCH_Z;
						end
						
						FETCH_Z: begin
							case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
								  MOV_OP_CODE,
								  ADD_OP_CODE,
								  SUB_OP_CODE,
								  MUL_OP_CODE : begin
										if(ir_out[THIRD_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) begin
										 		substate_next = FETCH_IND_Z;
										      state_next = FETCH_1;
										      end
                               else begin
						   					state_next = EXECUTE_1;
												end
								  end
								  STOP_OP_CODE: begin
								       if((ir_out[THIRD_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) && (ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000)) begin
										 		substate_next = FETCH_IND_Z;
										      state_next = FETCH_1;
										      end
                               else if((ir_out[THIRD_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) && (ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000)) begin
										      state_next = EXECUTE_1;
										      end
	   						  end
						   endcase;
						end
						
						FETCH_IND_Z: begin
							case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
								  MOV_OP_CODE,
								  ADD_OP_CODE,
								  SUB_OP_CODE,
								  MUL_OP_CODE : begin
						   					state_next = EXECUTE_1;
								  end
								  STOP_OP_CODE: begin
										      state_next = EXECUTE_1;
	   						  end
						   endcase;
						end
						
					endcase;
	         end
				
				EXECUTE_1: begin
                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE: begin
                        // MOV X, Y
                        // Y => X
                        // Y
                        mdr_in = a_out;
                        mdr_ld = 1'b1;
                        // X
                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ir_out[(IR_WIDTH-1):16];
									 
                            mar_ld = 1'b1;
                            state_next = EXECUTE_2;
									 
                    end
                    ADD_OP_CODE: begin
                        // X <= Y + Z
                        alu_oc = ADD_ALU_OP_CODE; // ADD
                        alu_a = a_out; // Y
                        alu_b = mdr_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ir_out[(IR_WIDTH-1):16];
									 
                            mar_ld = 1'b1;
                            state_next = EXECUTE_2;
									
                    end
                    SUB_OP_CODE: begin
                        // X <= Y - Z
                        alu_oc = SUB_ALU_OP_CODE; // SUB
                        alu_a = a_out; // Y
                        alu_b = mdr_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ir_out[(IR_WIDTH-1):16];
									 
                            mar_ld = 1'b1;
                            state_next = EXECUTE_2;
									 
                    end
                    MUL_OP_CODE: begin
                        // X <= Y * Z
                        alu_oc = MUL_ALU_OP_CODE; // MUL
                        alu_a = a_out; // Y
                        alu_b = mdr_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ir_out[(IR_WIDTH-1):16];
									 
                            mar_ld = 1'b1;
                            state_next = EXECUTE_2;
									 
                    end 
                    IN_OP_CODE: begin
                        // IN X
                        status_reg_next = 1'b1;
                        if(control == 1'b1) begin
                            // input ready.
                            mdr_in = in;
                            mdr_ld = 1'b1; 
                            if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING)
                                mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                            else 
                                mar_in = ir_out[(IR_WIDTH-1):16];
										  
                            mar_ld = 1'b1;
									 state_next = EXECUTE_2;
                        end
                        else begin
                            // wait for input.
                            state_next = EXECUTE_1;
                        end
                    end
                    OUT_OP_CODE: begin
                        // OUT X
                        out_reg_next = ir_out[(IR_WIDTH-1):16];
                        substate_next = FETCH_INST;
								state_next = FETCH_1;
                    end
                    STOP_OP_CODE: begin
                        if(ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START] != 3'b000) begin
                            // STOP X
                            out_reg_next = ir_out[(IR_WIDTH-1):16];
									 end
                            state_next = EXECUTE_2;
									 
                    end
                endcase;
            end
            EXECUTE_2: begin

                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE,
                    ADD_OP_CODE,
                    SUB_OP_CODE,
                    MUL_OP_CODE,
                    IN_OP_CODE: begin
                        // write to memory
                        we_reg_next = 1'b1;
                        substate_next = FETCH_INST;
								state_next = FETCH_1;   

                    end
                    STOP_OP_CODE: begin
                        if(ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START] != 3'b000) begin
                            // STOP Y
                            out_reg_next = a_out;
                        end 
                        state_next = EXECUTE_3;
                    end
                endcase;
            end
            EXECUTE_3: begin
                if(ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000) begin
                    // STOP Z
                    out_reg_next = mdr_out;
                end 
                // spin.
                state_next = EXECUTE_3;
            end
        endcase;
    end
endmodule