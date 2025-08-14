`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/31 16:45:28
// Design Name: 
// Module Name: controller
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


module button_cntr (
    input clk, reset_p,
    input btn,
    output btn_pedge, btn_nedge);
    
    reg [16:0] clk_div; // 1_000_00(10)  (1ms = 1000_000 ns = 100_000 * 10ns)카운트 하기 위해 필요한 bit width
    
    // 대강만든 카운터 보드의 power-on reset 사용. simulation시에는 안됨
    always @(posedge clk) clk_div = clk_div + 1;  
    
    wire clk_div_16_pedge;
    // 간이 clock divider: 약 1ms 마다 1clk 동안의 clk_div_16_pedge 신호pulse발생
    edge_detector_p edp(.clk (clk), .reset_p (reset_p), .cp(clk_div[16]), .p_edge (clk_div_16_pedge));
    
    reg debounced_btn;
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) debounced_btn = 0;
        //pulse동안의 btn 신호 입력 => debounced_btn 신호
        else if (clk_div_16_pedge) debounced_btn = btn;
    end
    
    // edge detector...
    edge_detector_p ed_btn(.clk (clk), .reset_p (reset_p), .cp(debounced_btn), .p_edge (btn_pedge), .n_edge(btn_nedge));
    
endmodule

module edge_detector_p(
    input   clk, reset_p,
    input   cp,
    output  p_edge, n_edge);
    
    reg ff_cur, ff_old; // 2개의 D-FF
    
    always @(posedge clk, posedge reset_p) begin 
        if(reset_p) begin
            ff_cur = 0;
            ff_old = 0;
        end
        else begin
            ff_cur <= cp;
            ff_old <= ff_cur;
        end
    end
    
    assign p_edge = ({ff_cur, ff_old} == 2'b10) ? 1 : 0;
    assign n_edge = ({ff_cur, ff_old} == 2'b01) ? 1 : 0;
endmodule

module fnd_4digit_cntr(
    input clk, reset_p,
    input [15:0] value,
    output [7:0] seg_7,
    output [3:0] com);
    
    reg [3:0] hex_value;
    
    ring_counter ring_com(.clk(clk), .reset_p (reset_p), .q (com));
    
    always @(posedge clk) begin
        case(com)
            4'b1110: hex_value = value[3:0];
            4'b1101: hex_value = value[7:4];
            4'b1011: hex_value = value[11:8];
            4'b0111: hex_value = value[15:12];
        endcase
    end
    
    decoder_7seg dec(.hex_value (hex_value), .seg_7 (seg_7));

endmodule

module ring_counter(
    input clk, reset_p,
    output  reg [3:0] q);
    
    reg [16:0] clk_div; // 1_0000_0000_0000_0000(2진수) = 65536(10진수)
    always @(posedge clk) clk_div = clk_div + 1;  
    
    wire clk_div_16_pedge;
    edge_detector_p edp(.clk (clk), .reset_p (reset_p), .cp(clk_div[16]), .p_edge (clk_div_16_pedge));
    // 1 clk이 10ns주기이므로 clk_div_16_pedge는 655360 ns(0.65536 ms)마다 (1.526 kHz 주파수로) pulse발생

    always @(posedge clk, posedge reset_p) begin
        if (reset_p) q = 4'b0111;
        else if(clk_div_16_pedge)  begin 
            q = { q[0], q[3:1] };
        end
    end
endmodule

module decoder_7seg(
    input [3:0] hex_value,
    output reg [7:0] seg_7);

    always @(hex_value) begin
        case(hex_value)
                                 // abcd_efgp in FND
            4'b0000: seg_7 = 8'b0000_0011;  // 0   // same as 8'd3  (d means decimal)
            4'b0001: seg_7 = 8'b1001_1111;  // 1
            4'b0010: seg_7 = 8'b0010_0101;  // 2
            4'b0011: seg_7 = 8'b0000_1101;  // 3
            4'b0100: seg_7 = 8'b1001_1001;  // 4
            4'b0101: seg_7 = 8'b0100_1001;  // 5
            4'b0110: seg_7 = 8'b0100_0001;  // 6
            4'b0111: seg_7 = 8'b0001_1111;  // 7
            4'b1000: seg_7 = 8'b0000_0001;  // 8
            4'b1001: seg_7 = 8'b0000_1001;  // 9
            4'b1010: seg_7 = 8'b0001_0001;  // A
            4'b1011: seg_7 = 8'b1100_0001;  // b
            4'b1100: seg_7 = 8'b0110_0011;  // C
            4'b1101: seg_7 = 8'b1000_0101;  // d
            4'b1110: seg_7 = 8'b0110_0001;  // E
            4'b1111: seg_7 = 8'b0111_0001;  // F
            
        endcase
    end

endmodule

module bin_to_dec(
    input [11:0] bin,
    output reg [15:0] bcd
    );

    reg [3:0] i;

    always @(bin) begin
        bcd = 0;
        for (i = 0;i < 12;i = i + 1) begin
            bcd = {bcd[14:0], bin[11-i]};
            if(i < 11 && bcd[3:0] > 4) bcd[3:0] = bcd[3:0] + 3;
            if(i < 11 && bcd[7:4] > 4) bcd[7:4] = bcd[7:4] + 3;
            if(i < 11 && bcd[11:8] > 4) bcd[11:8] = bcd[11:8] + 3;
            if(i < 11 && bcd[15:12] > 4) bcd[15:12] = bcd[15:12] + 3;
        end
    end
endmodule

module speaker_cntr #(
    // for 100/125 MHz, MAX 27bits are required
    parameter MAX_BIT_WIDTH = 32    // 32bits just for enough
    )(
    input clk, reset_p, // from Basys 3
    // from/to embedded C code (through higher module)
    input data_valid,
    input [MAX_BIT_WIDTH-1:0] data_cnt,
    input [MAX_BIT_WIDTH-1:0] data_duration,
    output busy,
    // from/to speaker_drv module
    output [MAX_BIT_WIDTH-1:0] cnt,
    output spk_enable,
    // debug output
    output [15:0] debug_led_spk_cntr
);

    localparam  S_IDLE  =   4'b0001,
                S_RECV  =   4'b0010,
                S_SPK   =   4'b0100,
                S_STBY  =   4'b1000;
    
    reg r_busy;
    assign busy = r_busy;

    reg [MAX_BIT_WIDTH-1:0] r_data_cnt, r_data_duration;
    assign cnt = r_data_cnt;
    reg [MAX_BIT_WIDTH-1:0] timer_cnt;

    reg r_spk_enable;
    assign spk_enable = r_spk_enable;
            
    // FSM
    // State Transition
    reg [3:0] state, next_state;
    always @(posedge clk, posedge reset_p) begin
        if (reset_p) state <= S_IDLE;
        else state <= next_state;
    end
    assign debug_led_spk_cntr[3:0] = state;
    
    // Next State Logic
    always @(*) begin
        next_state = state;
        case(state)
            S_IDLE: if (data_valid) next_state = S_RECV;
            S_RECV: if (r_busy) next_state = S_SPK;
            S_SPK : if (timer_cnt >= r_data_duration) next_state = S_STBY;
            S_STBY: begin
                if (data_valid) next_state = S_RECV;
                else next_state = S_IDLE;
            end
            default: next_state = S_IDLE;
        endcase
    end

    // Output & Internal Logic
    always @(posedge clk, posedge reset_p) begin
        if (reset_p) begin
            r_busy <= 0;
            r_spk_enable <= 0;
            r_data_cnt <= 0;
            r_data_duration <= 0;
            timer_cnt <= 0;
        end else begin
            case(state)
                S_IDLE: begin
                    r_busy <= 0;
                    r_spk_enable <= 0;
                    r_data_cnt <= 0;
                    r_data_duration <= 0;
                    timer_cnt <= 0;
                end
                S_RECV: begin
                    r_busy <= 1;
                    r_spk_enable <= 1; // enable speaker
                    r_data_cnt <= data_cnt;
                    r_data_duration <= data_duration;
                    timer_cnt <= 0; // clear timer for new data
                end
                S_SPK: begin
                    timer_cnt <= timer_cnt + 1; // increment timer
                end
                S_STBY: begin
                    r_busy <= 0; // clear busy state
                    r_spk_enable <= 0;
                    timer_cnt <= 0; // reset timer for next cycle
                end
            endcase
        end
    end
                 
endmodule
