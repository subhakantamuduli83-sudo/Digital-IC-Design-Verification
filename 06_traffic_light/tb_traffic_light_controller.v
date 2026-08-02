`timescale 1ns / 1ps

module tb_traffic_light_controller;

    reg        clk;
    reg        rst_n;
    reg        pedestrian_req;
    reg        emergency_mode;

    wire [2:0] main_light;
    wire [2:0] side_light;
    wire [1:0] ped_light;

    traffic_light_controller uut (
        .clk(clk),
        .rst_n(rst_n),
        .pedestrian_req(pedestrian_req),
        .emergency_mode(emergency_mode),
        .main_light(main_light),
        .side_light(side_light),
        .ped_light(ped_light)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light_controller);

        clk            = 0;
        rst_n          = 0;
        pedestrian_req = 0;
        emergency_mode = 0;

        $display("========================================");
        $display("   Starting Traffic Light Controller    ");
        $display("========================================");

        #20;
        rst_n = 1;
        #20;

        // Observe main street cycle
        $display("[TIME %0t] Main Street GREEN", $time);
        #120;
        $display("[TIME %0t] Main Street YELLOW -> Side Street GREEN", $time);
        #100;

        // Trigger Pedestrian Request
        $display("[TIME %0t] Triggering Pedestrian Request...", $time);
        pedestrian_req = 1;
        #150;
        pedestrian_req = 0;

        // Trigger Emergency Mode
        #50;
        $display("[TIME %0t] Triggering Emergency Vehicle Override!", $time);
        emergency_mode = 1;
        #60;
        $display("[TIME %0t] Clearing Emergency Override...", $time);
        emergency_mode = 0;

        #100;
        $display("========================================");
        $display("   Traffic Light Simulation Completed   ");
        $display("========================================");
        $finish;
    end

endmodule
