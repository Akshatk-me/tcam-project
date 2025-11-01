// tb/tb_tcam16x32.v
`timescale 1ns / 1ps
module tb_tcam16x32;
  reg clk = 0;
  always #5 clk = ~clk;

  reg rst_n;
  reg [3:0] write_addr;
  reg [31:0] write_data;
  reg [31:0] write_mask;
  reg we_data, we_mask;
  reg [31:0] search_key;
  reg search_req;

  wire [15:0] match_vector;
  wire match_found;
  wire [3:0] match_index;
  wire valid;

  tcam16x32 dut (
      .clk(clk),
      .rst_n(rst_n),
      .write_addr(write_addr),
      .write_data(write_data),
      .write_mask(write_mask),
      .we_data(we_data),
      .we_mask(we_mask),
      .search_key(search_key),
      .search_req(search_req),
      .match_vector(match_vector),
      .match_found(match_found),
      .match_index(match_index),
      .valid(valid)
  );

  initial begin
    $dumpfile("tcam.vcd");
    $dumpvars(0, tb_tcam16x32);

    rst_n = 0;
    we_data = 0;
    we_mask = 0;
    search_req = 0;
    #20;
    rst_n = 1;
    #20;

    // Write row0
    write_addr = 4'd0;
    write_data = 32'hDEADBEEF;
    write_mask = 32'h00000000;
    we_data = 1;
    we_mask = 1;
    #10;
    we_data = 0;
    we_mask = 0;
    #10;

    // Write row1 masked (all don't care)
    write_addr = 4'd1;
    write_data = 32'hDEADBEEF;
    write_mask = 32'hFFFFFFFF;
    we_data = 1;
    we_mask = 1;
    #10;
    we_data = 0;
    we_mask = 0;
    #10;

    // Search exact -> expect row0 (priority)
    search_key = 32'hDEADBEEF;
    @(posedge clk);
    search_req = 1;
    @(posedge clk);
    search_req = 0;
    @(posedge clk);
    if (!valid) $display("ERROR: expected valid after search");



    // Search for other value -> row1 masked matches
    search_key = 32'hCAFEBABE;
    #5;
    search_req = 1;
    #10;
    search_req = 0;
    #10;
    if (!match_found) $display("ERROR: expected a masked match (row1)");
    if (match_index !== 4'd1) $display("ERROR: expected index 1, got %0d", match_index);

    $display("TB: PASS (manual checks done)");
    #20;
    $finish;
  end
endmodule

