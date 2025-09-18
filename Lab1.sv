`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/08/2025 12:25:12 AM
// Design Name: 
// Module Name: Lab1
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

// fix - Once counter hits max and min value, it cannot start. If max=10, min=5, once it reaches 10 while incrementing, it needs to go back to 5. 


module Lab1(

    input CLK100,           // 100 MHz clock input
    output [9:0] LED,       // RGB1, RGB0, LED 9..0 placed from left to right
    output [2:0] RGB0,      
    output [2:0] RGB1,
    output [3:0] SS_ANODE,   // Anodes 3..0 placed from left to right
    output [7:0] SS_CATHODE, // Bit order: DP, G, F, E, D, C, B, A
    
    input [11:0] SW,         // SWs 11..0 placed from left to right
    input [3:0] PB,          // PBs 3..0 placed from left to right
    inout [23:0] GPIO,       // PMODA-C 1P, 1N, ... 3P, 3N order
    output [3:0] SERVO,      // Servo outputs
    output PDM_SPEAKER,      // PDM signals for mic and speaker
    input PDM_MIC_DATA,      
    output PDM_MIC_CLK,
    output ESP32_UART1_TXD,  // WiFi/Bluetooth serial interface 1
    input ESP32_UART1_RXD,
    output IMU_SCLK,         // IMU spi clk
    output IMU_SDI,          // IMU spi data input
    input IMU_SDO_AG,        // IMU spi data output (accel/gyro)
    input IMU_SDO_M,         // IMU spi data output (mag)
    output IMU_CS_AG,        // IMU cs (accel/gyro) 
    output IMU_CS_M,         // IMU cs (mag)
    input IMU_DRDY_M,        // IMU data ready (mag)
    input IMU_INT1_AG,       // IMU interrupt (accel/gyro)
    input IMU_INT_M,         // IMU interrupt (mag)
    output IMU_DEN_AG    // IMU data enable (accel/gyro)
    
    
    );
    
    reg reset;
    reg pre_reset;
    
    reg pre_minimum;
    reg check_minimum;
    
    reg pre_maximum;
    reg check_maximum;
    
    reg pre_match;
    reg check_match;
    
    reg pre_SW11;
    reg check_SW11;
    
    reg clk_desired = 1'b0;
    
    
   
    // Terminate all of the unused outputs or i/o's
    // assign LED = 10'b0000000000;
    assign RGB0 = 3'b000;
    assign RGB1 = 3'b000;
    // assign SS_ANODE = 4'b0000;
    // assign SS_CATHODE = 8'b11111111;
    // assign GPIO = 24'bzzzzzzzzzzzzzzzzzzzzzzzz;
    assign GPIO[15:0] = 16'bzzzzzzzzzzzzzzzz;
    assign GPIO[23:20] = 4'bzzzz;
    assign GPIO[18] = 1'bz;
    assign SERVO = 4'b0000;
 
    assign PDM_SPEAKER = 1'b0;
    assign PDM_MIC_CLK = 1'b0;
    assign ESP32_UART1_TXD = 1'b0;
    assign IMU_SCLK = 1'b0;
    assign IMU_SDI = 1'b0;
    assign IMU_CS_AG = 1'b1;
    assign IMU_CS_M = 1'b1;
    assign IMU_DEN_AG = 1'b0;


    wire [3:0] BIN1, BIN2, BIN3, BIN4;
    wire [7:0] HEX0, HEX1, HEX2, HEX3;
    reg [15:0] counter = 16'b0; //This counter will hold the value we want to show on the displays 
    wire count;
    
    // Original clock = 100 Mz, Period = 1/ (100 x 10^6) = 0.00000001s 
    // Desired clock = 250 ms = 250 x 10^[-3 = 0.25s 
    // Divider ratio = 25000000
    
    reg [24:0] clock_counter;
    parameter clockDivider = 25000000;
    
    reg [10:0] pre_DELTA;
    logic [10:0] use_DELTA;
    
    
    //assign LED = SW[9:0];
    reg led_toggle;
    assign LED[0] = led_toggle;
    
    reg [15:0] minimum = 16'b0;
    reg [15:0] maximum = 16'b0;
    reg [15:0] match = 16'b0;
    
    reg [15:0] range = 16'b0;
    
    
    // Metastability always block
    always_ff @(posedge CLK100) 
    begin
      pre_reset <= PB[0];
      reset <= pre_reset;
      
      pre_minimum <= PB[1];
      check_minimum <= pre_minimum;
      
      pre_maximum <= PB[2];
      check_maximum <= pre_maximum;
      
      pre_match <= PB[3];
      check_match <= pre_match;
      
      pre_SW11 <= SW[11];
      check_SW11 <= pre_SW11;
      
      pre_DELTA <= SW[10:0];
      use_DELTA <= pre_DELTA;
    end 
    
    
   always_ff @(posedge CLK100) begin 
//     if (reset) begin 
     
     if (reset) begin
       clock_counter <= 1'b0;
       clk_desired <= 1'b0;
       minimum <= 16'h0000; //Ox0000
       maximum <= 16'hFFFF; //0xFFFF
       counter <= 16'h0000;
     end else begin 
       if (clock_counter == clockDivider) begin 
         clock_counter <= 1'b0;
                 
         
         // If PB[1] is pressed, current value of counter will be set as minimum
         if (check_minimum) begin
           minimum <= counter;
         end 
         
         // If PB[2] is pressed, current value of counter will be set as maximum
         if (check_maximum) begin
           maximum <= counter;
         end 
         
         range <= maximum - minimum + 1;
         
         //Sw11 - used to only increment and decrement the counter 
         // If any of the switches are on (DELTA has a non-zero value), then we will first compute the final result after adding the 
         // value to delta and check if that final value is greater than the maximum value. If it is then, we will update counter with the new max value. 
         // Otherwise we will just add DELTA to it.
         // Same logic used for minimum 
         
         // Apply a wrap around logic where for example, min = 5, max = 10, after max == 10, go back to min and after min == 5, go back to max

         if (check_SW11) 
         begin
           if (use_DELTA > 11'b0) 
           begin
               if (counter + use_DELTA > maximum) 
               begin
                 //counter <= maximum;
                 counter <= minimum + ((counter + use_DELTA - minimum) % range);
               end 
               else 
               begin
                 counter <= counter + use_DELTA;
               end
           end
           else 
           begin
             if (use_DELTA == 11'b0)
             begin 
               counter <= counter;
             end 
           end 
         end 
         else 
         begin  //counter = 5, minimum = 0 + 2= 2, 5>= 2, counter = 3,   3 > 2, counter = 1, 1>0+2
           if (use_DELTA > 11'b0) 
           begin
             //if (counter >= minimum + use_DELTA) 
             if (counter - use_DELTA >= minimum)
             begin
               counter <= counter - use_DELTA;
             end 
             else 
             begin 
               //counter <= minimum;
               //counter <= maximum - ((minimum + use_DELTA - counter) % range);
               counter <= maximum - ((minimum - (counter - use_DELTA) - 1) % range);
             end  
           end
           
           else 
           begin 
             if ((use_DELTA == 11'b0) & ((check_SW11) | (!check_SW11)))
             begin
               counter <= counter;
             end
           end
        end 
        
        if (check_match) begin 
          match <= counter;
        end
        
        if (match == counter) begin 
          led_toggle <= ~led_toggle;
        end 
         
       end else begin 
         clock_counter <= clock_counter + 1;
       end 
     end 
   end
   
    assign BIN1 = counter[3:0];
    assign BIN2 = counter[7:4];
    assign BIN3 = counter[11:8];
    assign BIN4 = counter[15:12];
    

    hex_to_ss hex_to_ss_inst
    (
        .BIN(BIN1),
        .SEV(HEX0)
    );
    
    hex_to_ss hex_to_ss_inst1
    (
        .BIN(BIN2),
        .SEV(HEX1)
    );
    
    hex_to_ss hex_to_ss_inst2
    (
        .BIN(BIN3),
        .SEV(HEX2)
    );
    
    hex_to_ss hex_to_ss_inst3
    (
        .BIN(BIN4),
        .SEV(HEX3)
    );
    
    seven_seg seven_seg_inst(
      .clock(CLK100),
      .for_display1(HEX0),
      .for_display2(HEX1),
      .for_display3(HEX2),
      .for_display4(HEX3),
      .anode(SS_ANODE),
      .cathode_output(SS_CATHODE)
    );
    
    
    
endmodule
