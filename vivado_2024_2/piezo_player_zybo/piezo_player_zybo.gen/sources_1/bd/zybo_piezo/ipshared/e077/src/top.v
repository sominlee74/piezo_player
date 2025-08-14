`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/01 14:25:28
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module piezo_player_top #(
    parameter MAX_BIT_WIDTH = 32
    )(
    input clk, reset_p, // from Basys 3
    input data_valid,
    input [MAX_BIT_WIDTH-1:0] data_cnt,
    input [MAX_BIT_WIDTH-1:0] data_duration,
    output busy,
    output speaker_out,
    output [15:0] debug_led
);
     
    wire spk_enable;
    wire [MAX_BIT_WIDTH-1:0] cnt;
    wire [15:0] debug_led_spk_cntr;
    speaker_cntr spk_cntr0 (.clk (clk), .reset_p (reset_p),
        .data_valid(data_valid),
        .data_cnt (data_cnt),
        .data_duration (data_duration),
        .busy (busy),
        .cnt (cnt),
        .spk_enable (spk_enable),
        .debug_led_spk_cntr(debug_led_spk_cntr)
    );
    
    speaker_drv spk_drv0 (.clk (clk), .reset_p (reset_p),
        .enable (spk_enable),
        .note_freq_half_cnt (cnt),
        .speaker_out (speaker_out)
    );
    
    assign debug_led[3:0] = debug_led_spk_cntr;
    assign debug_led[15] = data_valid;
    assign debug_led[14] = busy;
    assign debug_led[12] = speaker_out;

endmodule
