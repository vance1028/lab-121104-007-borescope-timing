`timescale 1ns/1ps
module bench_source(
    input wire clk, input wire reset, input wire [6:0] drive,
    input wire [23:0] data,
    output wire [7:0] flags, output wire [15:0] reading
);

    reg [3:0] line,phase;
    reg [7:0] pixel;
    reg was_dark;
    assign flags={line,drive[3],was_dark,drive[1:0]};
    assign reading={4'b0,phase,pixel};
    always @(posedge clk) begin
        if(reset) begin line<=0; phase<=0; pixel<=0; was_dark<=0; end
        else begin
            if(drive[0]) begin
                phase<=0;
                line<=data[11:8];
                was_dark<=drive[1];
            end else if(phase!=15) phase<=phase+1'b1;
            if(drive[2]) pixel<=(was_dark ? data[7:0] >> 2 : data[7:0]) + {4'b0,phase};
        end
    end

endmodule
