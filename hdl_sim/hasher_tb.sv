`timescale 1ns / 1ps

//import axi_vip_pkg::*;
//import Axi_video_proc_axi_vip_0_0_pkg::*;

module hasher_tb(
);

//internal signals declaration
reg reset;
reg clk100;

reg valid_in;

wire [23:0] data_out0;
wire vsync_out0, hsync_out0, vblank_out0, hblank_out0, active_v_out0;

wire [23:0] data_out1;
wire vsync_out1, hsync_out1, vblank_out1, hblank_out1, active_v_out1;


//clk100MHz
initial begin
   clk100 = 0; 
   
   forever  
   #5 clk100 =  !clk100; 
end

//Reset generation
initial begin
//reset = 0;
//#3us
reset = 1;
#0.25us
reset = 0;
end

initial begin
valid_in = 0;
#0.3us
valid_in = 1;
#10ns
valid_in = 0;
end

////xil_axi_ulong 	addr1=32'hC0000000, addr2 = 32'hC0000004;
//xil_axi_prot_t  prot = 0;
//bit [31:0] 	data_wr1=32'h01234567,data_wr2=32'h89ABCDEF;
//bit [31:0] 	data_rd1,data_rd2;
//xil_axi_resp_t 	resp;


//parameter integer   version      =     32'h3fffe000,
//                    prevHash     =     256'h00000000000000000007f5af1aeb1312627d2bbd6d8cc27c5e525f303b23b73c,
//                    mrklHash     =     256'h09ba9ac5c070283330e41f639d98f076389921600dbebe4a38197c739d992470,
//                    timestamp    =     32'h60844B2A,
//                    bits         =     32'h170bef93,
//                    nonce        =     32'hae732311;

wire [31:0]  version      =     32'h20000000;
wire [255:0]  prevHash    =     256'h00000000000000000003ecd827f336c6971f6f77a0b9fba362398dd867975645;
wire [255:0]  mrklHash    =     256'h66b7c4a1926b41ceb2e617ddae0067e7bfea42db502017fde5b695a50384ed26;
wire [31:0]  timestamp    =     32'h5DAA5305;
wire [31:0]  bits         =     32'h1715a35c;
wire [31:0]  nonce        =     32'h3f93ada7;


//////////////////////////////////////////////////////////////////////////////////

   miner_top miner_top_i
       (.aresetn(~reset),
		.clk(clk100),
		.valid_i(valid_in),
		.ready_o(),
		.version_i(version),
		.prevHash_i(prevHash),
		.mrklHash_i(mrklHash),
		.timestamp_i(timestamp),
		.bits_i(bits),
		.nonce_i(nonce),
		.data_o()
	);
    
//// Declare agent
//Axi_video_proc_axi_vip_0_0_mst_t      master_agent;

//initial begin
//    //Create an agent
//    master_agent = new("master vip agent",Axi_video_proc_i.axi_vip_0.inst.IF);
 
//    // set tag for agents for easy debug
//    master_agent.set_agent_tag("Master VIP");
 
//    // set print out verbosity level.
//    master_agent.set_verbosity(400);
 
//    //Start the agent
//    master_agent.start_master();
    
//    //wait for reset
//    #10us
	
	
//	//Configure VTC
//	master_agent.AXI4LITE_WRITE_BURST(vtc_base_add + VTC_CONFIG_REG         					,prot,     32'h01680000 ,resp);
//    #70ns  

    
//    //Readback
//	//master_agent.AXI4LITE_READ_BURST(TPG0_CONTROL_REG,prot, data_rd1,resp);
    
//end

////////////////////////////////////////////////////////////////////////////////        

//integer video_output_0;
//integer video_output_1;
//initial 
//begin
//    video_output_0 = $fopen("video_output_0.txt","w");
//	video_output_1 = $fopen("video_output_1.txt","w");
//end


//integer line_count_0 = 0;
//integer line_count_1 = 0;

//integer output_value_R_0;
//integer output_value_G_0;
//integer output_value_B_0;

//// LINE COUNTER

//always @(posedge hsync_out0)
//begin
//    line_count_0 = line_count_0 + 1;
//end

//always @(posedge hsync_out1)
//begin
//    line_count_1 = line_count_1 + 1;
//end

//always @ (posedge clk100)
//begin
//    if (active_v_out0 == 1) begin
//        output_value_R_0 = data_out0[23:16];
//        output_value_G_0 = data_out0[15:8];
//        output_value_B_0 = data_out0[7:0];
//        $fwrite(video_output_0,"%d", output_value_R_0);
//        $fwrite(video_output_0,"%d", output_value_G_0);
//        $fwrite(video_output_0,"%d\n", output_value_B_0);
//    end
//    // else if (frame_count_out > 1) begin
//        // $fclose(scaler_input);  // la chiusura del file la sincronizziamo sull'uscita
//        // $fclose(scaler_output);
//        // $finish;
//    // end
//end   


endmodule
   
