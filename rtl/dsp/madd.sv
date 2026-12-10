/**
 * @file madd.sv
 * @author Geeoon Chung
 * @brief multiply then add
 * @note you may want to register your outputs in addition to setting \p IREG to 1
 *      to break up routing
 * @note \p en is only for keeping track of "valid"
 * @param IREG          1 to register the inputs
 * @param MREG          1 to register the intermediate multiply result
 * @param PREG          1 to register the entire output
 * @param A_BITS        bit width of first operand \p A
 * @param B_BITS        bit width of second operand \p B
 * @param C_BITS        bit widht of third operand \p C 
 * @param RES_BITS      bit width of the result \p res
 * @param[in] clk       the clock driving the register flip flops
 * @param[in] rst       active high reset for the valid registers
 * @param[in] A         the first operand of the MUL
 * @param[in] B         the second operand of the MUL
 * @param[in] C         the post-add operand
 * @param[in] sub       1 to subtract \p C
 * @param[in] en        the enable signal
 * @param[out] res      the result of the multiply-add
 * @param[out] valid    1 if the output is valid
 */
module dsp_madd #(
    parameter bit IREG=0,
    parameter bit MREG=0,
    parameter bit PREG=0,
    parameter int A_BITS=25,
    parameter int B_BITS=18,
    parameter int C_BITS=48,
    parameter int RES_BITS=C_BITS
) (
    input logic clk,
    input logic rst,
    input logic signed [A_BITS-1:0] a,
    input logic signed [B_BITS-1:0] b,
    input logic signed [C_BITS-1:0] c,
    input logic sub,
    input logic en,

    output logic signed [RES_BITS-1:0] res,
    output logic valid
);
    if (A_BITS < 0) $error("A_BITS must be greater than 0");
    if (B_BITS < 0) $error("B_BITS must be greater than 0");
    if (C_BITS < 0) $error("C_BITS must be greater than 0");
    if ((RES_BITS < (A_BITS + B_BITS)) | (RES_BITS < C_BITS)) $error("RES_BITS must be greater than or equal to A_BITS + B_BITS and C_BITS");

    logic signed [A_BITS-1:0] mul_a_in_ireg;
    logic signed [B_BITS-1:0] mul_b_in_ireg;
    logic signed [C_BITS-1:0] add_c_in_ireg;
    logic valid_ireg, sub_ireg;
    logic signed [RES_BITS-1:0] mul_res_mreg;
    logic signed [C_BITS-1:0] add_c_in_mreg;
    logic valid_mreg, sub_mreg;
    logic signed [RES_BITS-1:0] add_res_preg;
    logic valid_preg, sub_preg;

    // inputs and outputs for math modules
    logic signed [A_BITS-1:0] mul_a_in;
    logic signed [B_BITS-1:0] mul_b_in;
    logic signed [RES_BITS-1:0] mul_res;
    logic signed [RES_BITS-1:0] add_mul_in;
    logic signed [C_BITS-1:0] add_c_in;
    logic signed [RES_BITS-1:0] add_res;

    if (IREG) begin
        always_ff @(posedge clk) begin
            mul_a_in_ireg <= a;
            mul_b_in_ireg <= b;
            add_c_in_ireg <= c;
            valid_ireg <= en & ~rst;
            sub_ireg <= sub;
        end  // always_ff
    end else begin
       always_comb begin
            mul_a_in_ireg = a;
            mul_b_in_ireg = b;
            add_c_in_ireg = c;
            valid_ireg = en;
            sub_ireg = sub;
        end  // always_comb 
    end // IREG

    if (MREG) begin
        always_ff @(posedge clk) begin
            mul_res_mreg <= mul_res;
            add_c_in_mreg <= add_c_in_ireg;
            valid_mreg <= valid_ireg & ~rst;
            sub_mreg <= sub_ireg;
        end  // always_ff
    end else begin 
        always_comb begin
            mul_res_mreg = mul_res;
            add_c_in_mreg = add_c_in_ireg;
            valid_mreg = valid_ireg;
            sub_mreg = sub_ireg;
        end  // always_comb
    end  // MREG

    if (PREG) begin
        always_ff @(posedge clk) begin
            res <= add_res;
            valid_preg <= valid_mreg & ~rst;
            sub_preg <= sub_mreg;
        end  // always_ff
    end else begin
        always_comb begin
            res = add_res;
            valid_preg = valid_mreg;
            sub_preg = sub_mreg;
        end  // always_comb
    end  // PREG

    always_comb begin
        // MULTIPLY
        mul_a_in = mul_a_in_ireg;
        mul_b_in = mul_b_in_ireg;
        mul_res = mul_a_in * mul_b_in;

        // ADD/SUB
        add_mul_in = mul_res_mreg;
        add_c_in = add_c_in_mreg;
        if (sub_mreg) begin
            add_res = add_mul_in - add_c_in;
        end else begin
            add_res = add_mul_in + add_c_in;
        end

        valid = valid_preg;
    end  // always_comb
endmodule  // dsp_madd
