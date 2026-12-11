`timescale 1ns/1ps
module bench;
    reg clk=0;
    always #5 clk=~clk;
    reg [22:0] row;
    wire orient,settled,valid,dark,clipped,record,sample_side,origin;
    wire [3:0] line,age;
    wire [9:0] data;
    reg [1023:0] vectors,wave;
    integer fd,status,cycle;
    bench_source source(clk,row[22],row[21],row[20],row[19],row[18],row[17],row[16],row[15],row[14],
        row[13:10],row[9:0],orient,settled,valid,line,data,dark,clipped,age,sample_side,origin,record);
    initial begin
        if (!$value$plusargs("vectors=%s",vectors) || !$value$plusargs("wave=%s",wave)) $finish_and_return(2);
        fd=$fopen(vectors,"r");
        if (fd==0) $finish_and_return(2);
        $dumpfile(wave); $dumpvars(0,bench);
        cycle=0; status=$fscanf(fd,"%h",row);
        while(status==1) begin
            @(posedge clk); #1;
            $display("t=%0d plug=%b stable=%b pixel_ready=%b line=%0d value=%0d dark=%b clip=%b age=%0d record=%b side=%b origin=%b",
                     cycle,orient,settled,valid,line,data,dark,clipped,age,record,sample_side,origin);
            cycle=cycle+1;
            @(negedge clk); status=$fscanf(fd,"%h",row);
        end
        if (!$feof(fd) || cycle<5) $finish_and_return(3);
        $fclose(fd); $finish;
    end
endmodule
