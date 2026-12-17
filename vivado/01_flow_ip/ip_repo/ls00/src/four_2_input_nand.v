`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 74LS00: four independent 2-input NAND gates
//
// DIP-14 pin mapping:
//   gate 1: pin 1,2  -> pin 3
//   gate 2: pin 4,5  -> pin 6
//   gate 3: pin 9,10 -> pin 8
//   gate 4: pin 12,13-> pin 11
//   VCC = pin 14, GND = pin 7
//
// One instance of this module models ONE physical 74LS00 chip.
// It is packaged as IP four_2_input_nand (XUP_74xx) in the lab.
//////////////////////////////////////////////////////////////////////////////////
module four_2_input_nand(
    input  a1,
    input  b1,
    output y1,
    input  a2,
    input  b2,
    output y2,
    input  a3,
    input  b3,
    output y3,
    input  a4,
    input  b4,
    output y4
);

    assign y1 = ~(a1 & b1);
    assign y2 = ~(a2 & b2);
    assign y3 = ~(a3 & b3);
    assign y4 = ~(a4 & b4);

endmodule
