// Traffic Light Controller FSM
// Controls Main Street and Side Street traffic signals with pedestrian and emergency override support

module traffic_light_controller (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       pedestrian_req, // Pedestrian crossing request
    input  wire       emergency_mode, // Emergency vehicle override signal
    // Main Street Lights (3-bit: [2]=Red, [1]=Yellow, [0]=Green)
    output reg  [2:0] main_light,
    // Side Street Lights (3-bit: [2]=Red, [1]=Yellow, [0]=Green)
    output reg  [2:0] side_light,
    // Pedestrian Signal (2-bit: [1]=DontWalk/Red, [0]=Walk/Green)
    output reg  [1:0] ped_light
);

    // Light encoding
    localparam RED    = 3'b100;
    localparam YELLOW = 3'b010;
    localparam GREEN  = 3'b001;

    localparam DONT_WALK = 2'b10;
    localparam WALK      = 2'b01;

    // FSM States
    localparam MAIN_GREEN  = 3'b000;
    localparam MAIN_YELLOW = 3'b001;
    localparam SIDE_GREEN  = 3'b010;
    localparam SIDE_YELLOW = 3'b011;
    localparam PED_WALK    = 3'b100;
    localparam EMERGENCY   = 3'b101;

    reg [2:0] state, next_state;
    reg [3:0] timer;

    // State Timing Constants (Clock cycles)
    localparam TIME_MAIN_GREEN  = 4'd10;
    localparam TIME_MAIN_YELLOW = 4'd3;
    localparam TIME_SIDE_GREEN  = 4'd6;
    localparam TIME_SIDE_YELLOW = 4'd3;
    localparam TIME_PED_WALK    = 4'd5;

    // Sequential Timer & State update
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= MAIN_GREEN;
            timer <= 0;
        end else if (emergency_mode) begin
            state <= EMERGENCY;
            timer <= 0;
        end else begin
            case (state)
                MAIN_GREEN: begin
                    if (timer >= TIME_MAIN_GREEN) begin
                        state <= MAIN_YELLOW;
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                MAIN_YELLOW: begin
                    if (timer >= TIME_MAIN_YELLOW) begin
                        if (pedestrian_req) begin
                            state <= PED_WALK;
                        end else begin
                            state <= SIDE_GREEN;
                        end
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                SIDE_GREEN: begin
                    if (timer >= TIME_SIDE_GREEN) begin
                        state <= SIDE_YELLOW;
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                SIDE_YELLOW: begin
                    if (timer >= TIME_SIDE_YELLOW) begin
                        state <= MAIN_GREEN;
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                PED_WALK: begin
                    if (timer >= TIME_PED_WALK) begin
                        state <= SIDE_GREEN;
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                EMERGENCY: begin
                    if (!emergency_mode) begin
                        state <= MAIN_GREEN;
                        timer <= 0;
                    end
                end

                default: state <= MAIN_GREEN;
            endcase
        end
    end

    // Output Decode Logic
    always @(*) begin
        case (state)
            MAIN_GREEN: begin
                main_light = GREEN;
                side_light = RED;
                ped_light  = DONT_WALK;
            end
            MAIN_YELLOW: begin
                main_light = YELLOW;
                side_light = RED;
                ped_light  = DONT_WALK;
            end
            SIDE_GREEN: begin
                main_light = RED;
                side_light = GREEN;
                ped_light  = DONT_WALK;
            end
            SIDE_YELLOW: begin
                main_light = RED;
                side_light = YELLOW;
                ped_light  = DONT_WALK;
            end
            PED_WALK: begin
                main_light = RED;
                side_light = RED;
                ped_light  = WALK;
            end
            EMERGENCY: begin
                main_light = RED; // All red during emergency
                side_light = RED;
                ped_light  = DONT_WALK;
            end
            default: begin
                main_light = RED;
                side_light = RED;
                ped_light  = DONT_WALK;
            end
        endcase
    end

endmodule
