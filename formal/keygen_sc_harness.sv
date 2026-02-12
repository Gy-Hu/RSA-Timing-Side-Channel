module keygen_sc_harness #(parameter WIDTH = 4) (input clk);
  reg rst_n;
  reg start;

  (* anyconst *) reg [WIDTH-1:0] p_1;
  (* anyconst *) reg [WIDTH-1:0] q_1;
  (* anyconst *) reg [WIDTH-1:0] p_2;
  (* anyconst *) reg [WIDTH-1:0] q_2;

  wire [WIDTH-1:0] e_1;
  wire [WIDTH-1:0] e_2;
  wire [2*WIDTH-1:0] d_1;
  wire [2*WIDTH-1:0] d_2;
  wire [2*WIDTH-1:0] n_1;
  wire [2*WIDTH-1:0] n_2;
  wire finish_1;
  wire finish_2;

  KeyGen #(.WIDTH(WIDTH)) keygen1 (
      .clk(clk),
      .rst_n(rst_n),
      .start(start),
      .p(p_1),
      .q(q_1),
      .e(e_1),
      .d(d_1),
      .n(n_1),
      .finish(finish_1)
  );

  KeyGen #(.WIDTH(WIDTH)) keygen2 (
      .clk(clk),
      .rst_n(rst_n),
      .start(start),
      .p(p_2),
      .q(q_2),
      .e(e_2),
      .d(d_2),
      .n(n_2),
      .finish(finish_2)
  );

  function automatic is_prime(input [WIDTH-1:0] x);
    begin
      is_prime = (x == 4'd2) || (x == 4'd3) || (x == 4'd5) || (x == 4'd7) ||
                 (x == 4'd11) || (x == 4'd13);
    end
  endfunction

  always @(*) begin
    assume(is_prime(p_1));
    assume(is_prime(q_1));
    assume(is_prime(p_2));
    assume(is_prime(q_2));
    assume(p_1 != q_1);
    assume(p_2 != q_2);
  end

  reg f_past_valid;
  initial begin
    f_past_valid = 1'b0;
    rst_n = 1'b0;
    start = 1'b0;
  end

  always @(posedge clk) begin
    f_past_valid <= 1'b1;
    if (!f_past_valid) begin
      rst_n <= 1'b0;
      start <= 1'b0;
    end else if (!$past(rst_n)) begin
      rst_n <= 1'b1;
      start <= 1'b1;
    end else begin
      rst_n <= 1'b1;
      start <= 1'b0;
    end
  end

  always @(*) begin
    if (rst_n) begin
      assert(finish_1 == finish_2);
    end
  end
endmodule
