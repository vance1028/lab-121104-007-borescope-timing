`timescale 1ns/1ps
module bench_source(input wire clk, cold, start, dark, read_pixel, plug_change,
    input wire plug_direction, clip, output_take, output_offer, input wire [3:0] requested_line,
    input wire [9:0] stimulus, output reg orient, output reg settled,
    output reg data_valid, output reg [3:0] line_id, output reg [9:0] data,
    output reg was_dark, output reg was_clip, output reg [3:0] exposure_age,
    output reg sample_side, output reg sample_origin_known,
    output reg record_valid);
    reg [2:0] wall;
    reg [3:0] active_line;
    reg exposure_dark, exposure_side, exposure_known;
    always @(posedge clk) begin
        if(cold) begin
            orient<=0; settled<=1; wall<=0; active_line<=0; exposure_dark<=0; exposure_side<=0; exposure_known<=0;
            data_valid<=0; line_id<=0; data<=0; was_dark<=0; was_clip<=0; exposure_age<=0; record_valid<=0;
            sample_side<=0; sample_origin_known<=0;
        end else begin
            if(plug_change) begin orient<=plug_direction; settled<=0; wall<=3; end
            else if(wall>1) wall<=wall-1'b1;
            else begin settled<=1; wall<=0; end
            if(start) begin
                active_line<=requested_line; exposure_dark<=dark; exposure_age<=0;
                exposure_side<=plug_change ? plug_direction : orient;
                exposure_known<=settled && !plug_change;
            end
            else if(exposure_age!=15) exposure_age<=exposure_age+1'b1;
            data_valid<=read_pixel;
            if(read_pixel) begin
                line_id<=active_line;
                data<=(exposure_dark ? stimulus>>2 : stimulus)+{6'b0,exposure_age};
                was_dark<=exposure_dark;
                was_clip<=clip;
                sample_side<=exposure_side;
                sample_origin_known<=exposure_known;
            end
            if(output_offer) record_valid<=1;
            else if(output_take) record_valid<=0;
        end
    end
endmodule
