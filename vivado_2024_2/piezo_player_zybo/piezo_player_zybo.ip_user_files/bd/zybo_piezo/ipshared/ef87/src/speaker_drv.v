`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Somin Lee 
// 
// Create Date: 2025/08/01 10:39:06
// Design Name: 
// Module Name: speaker_drv
// Project Name: 
// Target Devices: Basys3
// Tool Versions: Vavido 2024.2.0
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module speaker_drv #(
    // for 100/125 MHz, MAX 27bits are required
    parameter MAX_BIT_WIDTH = 32    // 32bits just for enough
    )
    (
    input clk, reset_p, // from Basys 3
    input enable,
    input [MAX_BIT_WIDTH-1:0] note_freq_half_cnt,
    output speaker_out      // PMOD JB[0]
    );
   
    reg r;
    reg [MAX_BIT_WIDTH-1:0] r_counter;
    
    always @(posedge clk, posedge reset_p) begin
        if (reset_p) begin
            r <= 0;
            r_counter <= 0;
        end
        else begin
            if (enable) begin
                if (r_counter >= note_freq_half_cnt) begin
                    r_counter <= 0;
                    r <= ~r;
                end
                else r_counter <= r_counter + 1;
            end else begin
                r <= 0;
                r_counter <= 0;
            end
        end
    end

    assign speaker_out = r;     
    
endmodule
