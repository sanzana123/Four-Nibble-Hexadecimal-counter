`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/05/2025 03:49:43 PM
// Design Name: 
// Module Name: hex_to_ss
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

module hex_to_ss
(
    input [3:0] BIN,           // 4-bit input vector
    output reg [7:0] SEV       // 7-bit output vector (a-g)
);

always @ (BIN) begin
    case (BIN)
        4'b0000: SEV = 8'b11000000; // 0
        4'b0001: SEV = 8'b11111001; // 1
        4'b0010: SEV = 8'b10100100; // 2
        4'b0011: SEV = 8'b10110000; // 3
        4'b0100: SEV = 8'b10011001; // 4
        4'b0101: SEV = 8'b10010010; // 5
        4'b0110: SEV = 8'b10000010; // 6
        4'b0111: SEV = 8'b11111000; // 7
        4'b1000: SEV = 8'b10000000; // 8
        4'b1001: SEV = 8'b10011000; // 9
        4'b1010: SEV = 8'b10001000; // A
        4'b1011: SEV = 8'b10000011; // b
        4'b1100: SEV = 8'b11000110; // C
        4'b1101: SEV = 8'b10100001; // d
        4'b1110: SEV = 8'b10000110; // E
        4'b1111: SEV = 8'b10001110; // F
        default: SEV = 8'b11111111; // Blank for undefined inputs
    endcase
end

endmodule



