`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/08/2025 12:22:09 AM
// Design Name: 
// Module Name: seven_seg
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

//This module will only select the anodes and then light up the cathodes for that specific anode 

module seven_seg(

    input logic clock,
    input logic [7:0] for_display1, 
    input logic [7:0] for_display2, 
    input logic [7:0] for_display3, 
    input logic [7:0] for_display4,
    output logic [3:0] anode,
    output logic [7:0] cathode_output
);

//reg [15:0] anode_counter;
reg [1:0] refresh_counter;


// 16 bit counter will increment giving 000000000000000, 0000000000000001, 0000000000000010, 0000000000000011
//always @(posedge clock) begin 
//   anode_counter<= anode_counter+ 1;
//end 

// Create another counter that will cycle through the anode every 20ms 


// Original Clock = 100 MHz, Period = 1/(100 x 10^6) = 0.00000001s
// Clock needed = 20 ms = 20 x 10^-3 = 0.02s 
// Ratio = 2000000

wire reset = 1'b0;
reg [24:0] new_clock_counter;
// 1ms
parameter ratio = 100000;

always_ff @(posedge clock) begin 
  if (reset) begin
    new_clock_counter <=0;
    refresh_counter <= 2'b00;
  end else begin 
    if (new_clock_counter == ratio-1) begin
      new_clock_counter <= 0;
//      refresh_counter <= refresh_counter + 1;
      refresh_counter <= refresh_counter + 1;
    end else begin
      new_clock_counter <= new_clock_counter + 1;
    end 
  end 
end 
    


//Bit 0 changes 1s
//Bit 1 changes every 2s
//Bit 2 changes every 4s 
//Bit 3 changes every 8s
//Bit 14 changes every 2^14s
//Bit 15 changes every 2^15s
//Thus all bits of that anode_counter changes, just at different rates. At one point youll reach a point when the 14 and 15 bit will change 
//as well. We will just wait for that point to occur. 
//assign refresh_counter = anode_counter[15:14]; 

// Fix - always blocks should be always_ff 

always_ff @(posedge clock) begin 
  
  case(refresh_counter)
    //At 00 = Position 0 = First display
    2'b00: begin 
      anode <= 4'b1110;
      cathode_output <= for_display1;
    end 
    
    2'b01: begin 
      anode <= 4'b1101;
      cathode_output <= for_display2;
    end
    
    2'b10: begin 
      anode <= 4'b1011;
      cathode_output <= for_display3;
    end 
    
    2'b11: begin 
      anode <= 4'b0111;
      cathode_output <= for_display4;
    end 
   
  endcase
  
//  refresh_counter <= refresh_counter + 1;
  
end
    
endmodule

