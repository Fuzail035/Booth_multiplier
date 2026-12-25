`timescale 1ns / 1ps

module booth_tb;
    reg rst, start, clk;
    reg signed [31:0] multiplier, multiplicand;
    wire qm1, eqz, done;
    wire signed [63:0] prod;

    integer pass_cnt, fail_cnt;
    integer cyc;

    booth dut (
        .rst(rst),
        .start(start),
        .clk(clk),
        .multiplier(multiplier),
        .multiplicand(multiplicand),
        .qm1(qm1),
        .eqz(eqz),
        .done(done),
        .prod(prod)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task check_mult;
        input signed [31:0] multiplier_ref;
        input signed [31:0] multiplicand_ref;
        reg signed [63:0] expected_prod;
        reg got_done;
        begin
            expected_prod = multiplier_ref * multiplicand_ref;
            got_done      = 1'b0;

            @(negedge clk);
            start        = 1'b1;
            multiplier   = multiplier_ref;
            multiplicand = multiplicand_ref;

            @(negedge clk);
            start = 1'b0;
            
            cyc = 0;
            while (cyc < 300 && !got_done) begin
                @(posedge clk);
                cyc = cyc + 1;
                if (done === 1'b1)
                    got_done = 1'b1;
            end

            if (!got_done) begin
                $display("FAIL (TIMEOUT) at t=%0t | mult=%0d mcand=%0d",
                         $time, multiplier_ref, multiplicand_ref);
                fail_cnt = fail_cnt + 1;
            end else begin
                #1;
                if (expected_prod !== prod) begin
                    $display("FAIL at t=%0t | mult=%0d mcand=%0d | expected=%0d got=%0d",
                             $time, multiplier_ref, multiplicand_ref, expected_prod, prod);
                    fail_cnt = fail_cnt + 1;
                end else begin
                    $display("PASS | mult=%0d mcand=%0d | product=%0d",
                             multiplier_ref, multiplicand_ref, prod);
                    pass_cnt = pass_cnt + 1;
                end
            end
        end
    endtask

    initial begin
        rst          = 1'b1;
        start        = 1'b0;
        multiplier   = 32'sd0;
        multiplicand = 32'sd0;
        pass_cnt     = 0;
        fail_cnt     = 0;

        repeat (3) @(negedge clk);
        rst = 1'b0;
        repeat (2) @(negedge clk);

        check_mult(32'sd24,  32'sd12);
        check_mult(32'sd4,32'sd13);
        check_mult(32'sd37,32'sd2);
        check_mult(32'sd87,32'sd12);
        check_mult(-32'sd24,32'sd12);
        check_mult(32'sd24,-32'sd12);
        check_mult(-32'sd87,-32'sd12);
        check_mult(32'sh7FFFFFFF, 32'sd1);
        check_mult(32'sh80000000, 32'sd1);
        check_mult(32'sh80000000, -32'sd1);
        check_mult(32'sd0,-32'sd100);

        repeat (2) @(posedge clk);
        $display("DONE | PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $finish;
    end
endmodule