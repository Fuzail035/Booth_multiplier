`timescale 1ns / 1ps
                                      //dff

module dff(
    input clk, clrff, en, q0,
    output reg qm1
);
always @(posedge clk) begin
    if(clrff)
        qm1 <= 1'b0;
    else if(en)
        qm1 <= q0;
end
endmodule
                                       //piso
module piso #(parameter W=32)(input clk,rst,clr,sft,ld,u, input[W-1:0]x, output [W-1:0]y);

reg[W-1:0]temp;
always@(posedge clk)begin
if(rst||clr)temp<=0;
else if(ld) temp<=x;
else if(sft)
temp<={u,temp[W-1:1]};
end
assign y=temp;
endmodule


                                      //pipo
 module pipo #(parameter W=32)(input clk, ld,input[W-1:0]x,output reg[W-1:0] y);
 always@(posedge clk)begin
 if(ld)y<=x;
 end
 endmodule
 
                                    //ALU
 module ALU #(parameter W=32)(input signed[W-1:0]x,y, input add_sub,output reg signed[W-1:0]z);
 always@(*)begin
 if(add_sub)z=x-y;
 else z=x+y;
 end
 endmodule

                              //counter for control path
 module down_counter(input clk,rst,ldcnt,decr,output  reg[5:0]q);
 always @(posedge clk) begin
        if(rst)q<=0;
        else if (ldcnt)
             q <= 6'd32;
         else if (decr && q != 6'd0)
             q <= q - 6'd1;
     end
 endmodule
 
           //control path fsm
 
 module control_FSM(input clk,rst,q0,qm1,start,eqz, output reg ldA,ldQ,ldM,ldcnt,decr,sftA,sftQ,clrff,clrA,add_sub,done);
 //7states=3bit
 reg[2:0]ns,ps;
parameter s0=3'b000, s1=3'b001, s2=3'b010, s3=3'b011, s4=3'b100,s5=3'b101, s6=3'b110,s7=3'b111;

always@(posedge clk) begin
if(rst)ps<=s0;
else ps<=ns;
end

always@(*)begin

case(ps)
s0: begin if(start)ns=s1; else ns=s0; end
s1: ns=s2;
s2: ns=s3;
s3:begin  if(eqz) ns=s7;
             else if({q0,qm1}==2'b01)ns=s4;
             else if({q0,qm1}==2'b10)ns=s5;
             else ns=s6;
           end
s4:  ns=s6; 
s5: ns=s6;
s6: ns=s3;
s7:  ns=s0;

default:ns=s0;
endcase
end

always@(*)begin
         ldA = 1'b0;
        ldQ = 1'b0;
        ldM = 1'b0;
        ldcnt = 1'b0;
        decr = 1'b0;
        sftA = 1'b0;
        sftQ = 1'b0;
        clrA=1'b0;
        clrff = 1'b0;
        add_sub = 1'b0;
        done = 1'b0;
case(ps)
s0: ;
s1: begin clrA=1'b1; clrff=1'b1; ldcnt=1'b1;ldM=1'b1 ;end
s2:  ldQ=1'b1;
s3: ;
s4: begin ldA=1'b1; add_sub=1'b0; end
s5: begin ldA=1'b1; add_sub=1'b1; end
s6: begin sftA=1'b1; sftQ=1'b1; decr=1'b1; end
s7:  done=1'b1;
default: ;
endcase
end
 endmodule



module booth(
input rst,start, clk, input signed [31:0] multiplier, multiplicand, output qm1,eqz,done,output signed[63:0] prod
    );
wire ldA,ldQ,ldM,clrff,clrA,sftA,sftQ,add_sub;
wire signed[32:0]A,M,Z;
wire signed[31:0]Q;
wire[5:0]count;
wire ldcnt,decr;
assign eqz=(count==6'd0);
assign prod = {A[31:0], Q};

piso #(33) AR(clk,rst,clrA,sftA,ldA,A[32],Z,A);
piso QR(clk,rst,1'b0,sftQ,ldQ,A[0],multiplier,Q);
dff QM1(clk,clrff,sftQ,Q[0],qm1);
pipo #(33) MR(clk,ldM,{multiplicand[31],multiplicand},M);
ALU #(33) AS(A,M,add_sub,Z);
down_counter CN(clk,rst,ldcnt,decr,count);

control_FSM CU(
        .clk(clk), .rst(rst), .q0(Q[0]), .qm1(qm1), .start(start), .eqz(eqz),
        .ldA(ldA), .ldQ(ldQ), .ldM(ldM), .ldcnt(ldcnt), .decr(decr),
        .sftA(sftA), .sftQ(sftQ), .clrff(clrff), .add_sub(add_sub), .done(done), .clrA(clrA)
    );


endmodule
