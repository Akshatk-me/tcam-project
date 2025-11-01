// rtl/tcam16x32.v
module tcam16x32 #(
    parameter NROWS = 16,
    parameter AW = 4,
    parameter DW = 32
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire [AW-1:0]        write_addr,
    input  wire [DW-1:0]        write_data,
    input  wire [DW-1:0]        write_mask,
    input  wire                 we_data,
    input  wire                 we_mask,
    input  wire [DW-1:0]        search_key,
    input  wire                 search_req,
    output reg  [NROWS-1:0]     match_vector,
    output reg                  match_found,
    output reg  [AW-1:0]        match_index,
    output reg                  valid
);

    reg [DW-1:0] data_mem [0:NROWS-1];
    reg [DW-1:0] mask_mem [0:NROWS-1];

    integer i;

    // synchronous writes / reset init
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < NROWS; i = i + 1) begin
                data_mem[i] <= {DW{1'b0}};
                mask_mem[i] <= {DW{1'b1}}; // default: masked
            end
            match_vector <= {NROWS{1'b0}};
            match_found  <= 1'b0;
            match_index  <= {AW{1'b0}};
            valid        <= 1'b0;
        end else begin
            if (we_data) data_mem[write_addr] <= write_data;
            if (we_mask) mask_mem[write_addr] <= write_mask;
        end
    end

    // combinational match
    wire [NROWS-1:0] row_match_comb;
    genvar r;
    generate
        for (r = 0; r < NROWS; r = r + 1) begin : per_row_match
            wire [DW-1:0] bitmatch;
            assign bitmatch = mask_mem[r] | ~(data_mem[r] ^ search_key);
            assign row_match_comb[r] = &bitmatch;
        end
    endgenerate

    // priority encoder comb
    reg [NROWS-1:0] row_onehot_comb;
    reg [AW-1:0]   row_index_comb;
    reg            row_any_comb;
    always @(*) begin
        row_onehot_comb = {NROWS{1'b0}};
        row_index_comb  = {AW{1'b0}};
        row_any_comb    = 1'b0;
        for (i = 0; i < NROWS; i = i + 1) begin
            if (row_match_comb[i] && !row_any_comb) begin
                row_onehot_comb = {NROWS{1'b0}};
                row_onehot_comb[i] = 1'b1;
                row_index_comb = i[AW-1:0];
                row_any_comb = 1'b1;
            end
        end
    end

    // register outputs when search_req asserted
    always @(posedge clk) begin
        if (!rst_n) begin
            match_vector <= {NROWS{1'b0}};
            match_found  <= 1'b0;
            match_index  <= {AW{1'b0}};
            valid        <= 1'b0;
        end else begin
            if (search_req) begin
                match_vector <= row_onehot_comb;
                match_found  <= row_any_comb;
                match_index  <= row_index_comb;
                valid        <= 1'b1;
            end else begin
                valid <= 1'b0;
            end
        end
    end

endmodule

