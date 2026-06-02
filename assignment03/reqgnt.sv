module reqgnt(
    input logic clk,
    input logic rst,
    input logic req,
    input logic gnt
);

// Instructions:
// 1. Implement "property P;" below.
// 2. Use auxiliary code.
// 3. Do not change the name of the property (keep it "P").
// 4. Do not change the label of the assert (keep it "A").

// IMPLEMENT THE AUXILIARY CODE HERE

logic past_req;

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        past_req <= 0;
    else
        past_req <= req;
end

property P;
    @(posedge clk) disable iff (rst)
    req |-> ##[2:8] gnt; // IMPLEMENT THE PROPERTY HERE
endproperty

A: assert property (P);

endmodule
