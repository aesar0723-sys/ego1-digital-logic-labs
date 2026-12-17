//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Tue Dec 15 13:13:36 2026
//Host        : DESKTOP-HLU1FB7 running 64-bit major release  (build 9200)
//Command     : generate_target nand_adder_wrapper.bd
//Design      : nand_adder_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module nand_adder_wrapper
   (a,
    b,
    cin,
    cout,
    s);
  input a;
  input b;
  input cin;
  output cout;
  output s;

  wire a;
  wire b;
  wire cin;
  wire cout;
  wire s;

  nand_adder nand_adder_i
       (.a(a),
        .b(b),
        .cin(cin),
        .cout(cout),
        .s(s));
endmodule
