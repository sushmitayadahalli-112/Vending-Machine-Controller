//==============================================================================
// Module      : vending_machine
// Description : Synthesizable Moore FSM-based Vending Machine Controller.
//               - Product Price : Rs. 20
//               - Accepted Coins: Rs. 5 (2'b01) and Rs. 10 (2'b10)
//               - Handles exact payment (Rs. 20) and extra payment (Rs. 25,
//                 returning Rs. 5 change).
//               - Registered/Moore glitch-free outputs with synchronous reset.
//==============================================================================

`timescale 1ns / 1ps

module vending_machine (
    input  wire       clk,       // System clock (rising-edge triggered)
    input  wire       rst,       // Active-high synchronous reset
    input  wire [1:0] coin_in,   // 2'b00: None, 2'b01: Rs.5, 2'b10: Rs.10, 2'b11: Invalid
    output reg        dispense,  // High for 1 clock cycle when product is dispensed
    output reg        change_5,  // High for 1 clock cycle when Rs.5 change is returned
    output reg  [4:0] balance    // Current accumulated amount in Rs. (0 to 25)
);

    // -------------------------------------------------------------------------
    // Coin Encoding Parameters
    // -------------------------------------------------------------------------
    localparam [1:0] COIN_NONE    = 2'b00;
    localparam [1:0] COIN_5       = 2'b01;
    localparam [1:0] COIN_10      = 2'b10;
    localparam [1:0] COIN_INVALID = 2'b11;

    // -------------------------------------------------------------------------
    // FSM State Encoding (Moore Machine)
    // -------------------------------------------------------------------------
    localparam [2:0] S_0       = 3'd0; // Rs. 0  inserted (Idle)
    localparam [2:0] S_5       = 3'd1; // Rs. 5  inserted
    localparam [2:0] S_10      = 3'd2; // Rs. 10 inserted
    localparam [2:0] S_15      = 3'd3; // Rs. 15 inserted
    localparam [2:0] S_DISP_20 = 3'd4; // Rs. 20 reached -> Dispense, Rs.0 change
    localparam [2:0] S_DISP_25 = 3'd5; // Rs. 25 reached -> Dispense, Rs.5 change

    reg [2:0] current_state;
    reg [2:0] next_state;

    // -------------------------------------------------------------------------
    // 1. State Register (Sequential Logic with Synchronous Active-High Reset)
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            current_state <= S_0;
        end else begin
            current_state <= next_state;
        end
    end

    // -------------------------------------------------------------------------
    // 2. Next-State Logic (Combinational Logic)
    // -------------------------------------------------------------------------
    always @(*) begin
        // Default assignment prevents latch inference
        next_state = current_state;

        case (current_state)
            S_0: begin
                case (coin_in)
                    COIN_5:  next_state = S_5;
                    COIN_10: next_state = S_10;
                    default: next_state = S_0; // Ignore COIN_NONE and COIN_INVALID
                endcase
            end

            S_5: begin
                case (coin_in)
                    COIN_5:  next_state = S_10;
                    COIN_10: next_state = S_15;
                    default: next_state = S_5;
                endcase
            end

            S_10: begin
                case (coin_in)
                    COIN_5:  next_state = S_15;
                    COIN_10: next_state = S_DISP_20; // 10 + 10 = 20 (exact)
                    default: next_state = S_10;
                endcase
            end

            S_15: begin
                case (coin_in)
                    COIN_5:  next_state = S_DISP_20; // 15 + 5  = 20 (exact)
                    COIN_10: next_state = S_DISP_25; // 15 + 10 = 25 (Rs.5 change)
                    default: next_state = S_15;
                endcase
            end

            S_DISP_20: begin
                // Single-cycle dispense pulse; return to idle for next transaction
                next_state = S_0;
            end

            S_DISP_25: begin
                // Single-cycle dispense + Rs.5 change pulse; return to idle
                next_state = S_0;
            end

            default: begin
                // Safe recovery from any unmapped state
                next_state = S_0;
            end
        endcase
    end

    // -------------------------------------------------------------------------
    // 3. Moore Output Logic (Depends Strictly on current_state)
    // -------------------------------------------------------------------------
    always @(*) begin
        // Default safe values
        dispense = 1'b0;
        change_5 = 1'b0;
        balance  = 5'd0;

        case (current_state)
            S_0: begin
                dispense = 1'b0;
                change_5 = 1'b0;
                balance  = 5'd0;
            end

            S_5: begin
                dispense = 1'b0;
                change_5 = 1'b0;
                balance  = 5'd5;
            end

            S_10: begin
                dispense = 1'b0;
                change_5 = 1'b0;
                balance  = 5'd10;
            end

            S_15: begin
                dispense = 1'b0;
                change_5 = 1'b0;
                balance  = 5'd15;
            end

            S_DISP_20: begin
                dispense = 1'b1;
                change_5 = 1'b0;
                balance  = 5'd20;
            end

            S_DISP_25: begin
                dispense = 1'b1;
                change_5 = 1'b1;
                balance  = 5'd25;
            end

            default: begin
                dispense = 1'b0;
                change_5 = 1'b0;
                balance  = 5'd0;
            end
        endcase
    end

endmodule
