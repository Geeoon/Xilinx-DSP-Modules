/**
 * @file dsp_madd_tb.sv
 * @author Geeoon Chung
 * @brief testbench for the dsp_madd module
 */
module dsp_madd_tb #(
    parameter int CLOCK_PERIOD=100,
    parameter bit IREG=0,
    parameter bit MREG=0,
    parameter bit PREG=0,
    parameter int A_BITS=25,
    parameter int B_BITS=18,
    parameter int C_BITS=48,
    parameter int RES_BITS=C_BITS,
    parameter int STAGES = $countones({ IREG, MREG, PREG })
) ();
    // inputs
    logic clk;
    logic rst;
    logic signed [A_BITS-1:0] a;
    logic signed [B_BITS-1:0] b;
    logic signed [C_BITS-1:0] c;
    logic sub;
    logic en;

    // outputs
    logic signed [RES_BITS-1:0] res;
    logic valid;

    dsp_madd #(
        .IREG(IREG),
        .MREG(MREG),
        .PREG(PREG),
        .A_BITS(A_BITS),
        .B_BITS(B_BITS),
        .C_BITS(C_BITS),
        .RES_BITS(RES_BITS)
    ) dut (
        .clk, .rst, .a, .b, .c, .sub, .en,  // inputs
        .res, .valid  // outputs
    );

    logic signed [RES_BITS-1:0] simulated_pipeline [0:STAGES];
    logic simulated_valids [0:STAGES];
    assign simulated_pipeline[STAGES] = (sub) ? (a * b - c) : (a * b + c);
    assign simulated_valids[STAGES] = en;

    initial begin
        clk = 0;
        forever begin
            #(CLOCK_PERIOD/2) clk = ~clk;
        end  // forever
    end  // initial

    initial begin
        forever begin
            @(posedge clk); #5;
            for (int i = 0; i < STAGES; i++) begin
                simulated_pipeline[i] = simulated_pipeline[i+1];
                simulated_valids[i] = simulated_valids[i+1] & ~rst;
            end
        end  // forever
    end  // initial

    initial begin
        $urandom('hCAFEBABE);
        $dumpfile("waveforms/dsp_madd_tb.vcd");
        $dumpvars;

        $display(" -- Starting dsp_madd test -- ");
        // reset
        rst = 1;
        #5;
        @(posedge clk); #5;
        rst = 0;

        // all zeros, and test valid pipeline
        a = '0;
        b = '0;
        c = '0;
        sub = 0;
        en = 1;
        repeat(STAGES) begin
            assert(valid == simulated_valids[0]);
            @(posedge clk); #5;
        end
        assert(valid == simulated_valids[0]);
        assert(res == simulated_pipeline[0]);

        // testing MUL only
        repeat(100) begin
            a = (A_BITS)'($urandom());
            b = (B_BITS)'($urandom());
            c = '0;
            @(posedge clk); #5;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end
        repeat(100) begin
            a = (A_BITS)'($urandom());
            b = (B_BITS)'($urandom());
            c = '0;
            sub = 1;
            @(posedge clk); #5;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end

        // testing ADD only
        repeat(100) begin
            a = '0;
            b = '0;
            c = (C_BITS)'($urandom());
            sub = 0;
            @(posedge clk); #5;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end
        repeat(100) begin
            a = '0;
            b = '0;
            c = (C_BITS)'($urandom());
            sub = 1;
            @(posedge clk); #5;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end

        // testing MUL and ADD
        repeat(100) begin
            a = (A_BITS)'($urandom());
            b = (B_BITS)'($urandom());
            c = (C_BITS)'($urandom());
            sub = 0;
            @(posedge clk); #5;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end
        repeat(100) begin
            a = (A_BITS)'($urandom());
            b = (B_BITS)'($urandom());
            c = (C_BITS)'($urandom());
            @(posedge clk); #5;
            sub = 1;
            assert(valid == simulated_valids[0]);
            // $display("Simulated: %d\nActual: %d", simulated_pipeline[0], res);
            assert(res == simulated_pipeline[0]);
        end
        $display(" -- FINISHED TESTS -- ");
        $finish;
    end
endmodule  // dsp_madd_tb
