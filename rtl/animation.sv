module animation(clk, reset, x, y, color, write, done);
    input logic clk, reset;
    output logic [10:0] x, y; // where to write
    output logic color, write, done; // color to write it with, write enable, done signal

    logic [10:0] draw_x, draw_y; // where to write white line
    logic line_done, start_line; // line done is from line drawer done signal, start_line used to reset the line_drawer to read new inputs
    logic curr_color, curr_write, curr_done; // current color, write enable signal, and done signal


   // create new states
	 // s_reset         = clears the screen to black
	 // s_draw          = resets system to take in new inputs and sets color to white
	 // s_wait_draw     = waits for the done signal from the line drawer
	 // s_nest_draw     = checks for completion of all 12 lines
	 // s_pause         = pauses animation to display to user
	 // s_erase         = resets system to take in new inputs and sets color to black
	 // s_wait_erase    = waits for the line_drawer to output done signal
	 // s_next_erase    = check if we erased all 12 lines
	 // s_next          = checks if we finished all 9 different frames, otherwise goes back to the drawing stage.
	 // s_final         = resets the system to take in new inputs and sets color to white
	 // s_final_wait    = waits for the done signal from the line_drawer
	 // s_final_next    = makes sure that it drew all 12 lines and if not goes back to s_final
	 // s_done          = end of the animation -> stays at the final picture until reset is pressed
	 // present and next state to keep track of states

    enum logic [3:0] {s_reset, s_draw, s_wait_draw, s_next_draw, s_pause,
							 s_erase, s_wait_erase, s_next_erase, s_next, s_final, s_final_wait, s_final_next, s_done} ps, ns;

    logic [9:0] clear_x; // where to write black pixel
    logic [8:0] clear_y; // where to write black pixel
    logic [3:0] line_idx; // stores the 12 different "lines" their step sizes/slope
    logic [3:0] frame;

    logic [31:0] delay_cnt; // counter for delay between animations

    logic signed [11:0] step_x, step_y;             // step sizes for x and y
    logic signed [11:0] start_x, start_y;           // starting coordinate for x and y
    logic signed [11:0] end_x, end_y;               // ending coordinate for x and y
    logic signed [11:0] signed_growth, signed_tail; // signed growth used for the head of the line so the one going outside
                                                    // signed tail used for erasure or the center point -> for final picture
																	 
	 logic is_final; // see if animation is in final stage
    assign is_final = (ps == s_final || ps == s_final_wait || ps == s_final_next || ps == s_done);

    assign signed_growth = $signed({8'b0, frame}); // create logic to use for signed calculations
    assign signed_tail = (is_final || frame <= 1) ? 12'sd0 : (signed_growth - 12'sd1); // calculate the "tail" or the point that is closer to the center

    assign start_x = 12'sd320 + (step_x * signed_tail); // the center point times the slope
    assign start_y = 12'sd240 + (step_y * signed_tail); // calculate the x and y coordinates of the end of the line

    assign end_x = 12'sd320 + (step_x * signed_growth);
    assign end_y = 12'sd240 + (step_y * signed_growth); // calculate the x and y coordinates of the beginning of line

	 // create the different slopes of the 12 different lines used int he animation
    always_comb begin
        case(line_idx)
            4'd0:  begin step_x =  12; step_y =   0; end // horz to the right
            4'd1:  begin step_x =  10; step_y =   5; end // gradual positive
            4'd2:  begin step_x =   5; step_y =  10; end // steep positive
            4'd3:  begin step_x =   0; step_y =  12; end // down
            4'd4:  begin step_x =  -5; step_y =  10; end // steep negative
            4'd5:  begin step_x = -10; step_y =   5; end // gradual negative
            4'd6:  begin step_x = -12; step_y =   0; end // horiz to the left
            4'd7:  begin step_x = -10; step_y =  -5; end // gradual positive
            4'd8:  begin step_x =  -5; step_y = -10; end // steep positive
            4'd9:  begin step_x =   0; step_y = -12; end // up
            4'd10: begin step_x =   5; step_y = -10; end // steep negative
            4'd11: begin step_x =  10; step_y =  -5; end // gradual negative
            default: begin step_x = 0; step_y = 0; end
        endcase
    end

	 // reset ff block
    always_ff @(posedge clk) begin
        // if reset id pressed clear the screen
        if(reset) begin
						// set the pixels that we want to clear back to beginning, counter to 0
            ps <= s_reset;
            clear_x <= 0;
            clear_y <= 0;
            line_idx <= 0; // current line counter to 0
            frame <= 1; // set the frame back to 1
            delay_cnt <= 0; // set delay counter to 0 for the pause
        end else begin
            ps <= ns; // if it isn't reset set present state equal to next state

            if(ps == s_reset) begin // if its in the clear the whole board state
                if (clear_x == 639) begin // check to see if its do at the right side
                    clear_x <= 0; // then set it back to left side
                    if (clear_y != 479) clear_y <= clear_y + 1; // if its not already at the bottom increase y
                end else clear_x <= clear_x + 1; // if its not at right side yet increase x
            end

				// if we are delaying in between frames increase count by 1
            if (ps == s_pause) delay_cnt <= delay_cnt + 1;
				else delay_cnt <= 0; // if not set it back to 0

				// if we are waiting or pausing for something that means we are done with all the lines
				// so change the line index back to 0
            if (ps == s_next || ps == s_pause) begin
                line_idx <= 0;
            end
				// and if we are in the drawing phase where we might need to draw a new line
				// increase the index of the line
            else if (ps == s_next_draw || ps == s_next_erase || ps == s_final_next) begin
                line_idx <= line_idx + 1;
            end

				// if we are done with a frame increase the frame number so that we can go to "next frame"
            if (ps == s_next) begin
                frame <= frame + 1;
            end
        end
    end

	 // Movement of fsm:
	 // - if we are in reset state to clear the screen, we need to wait until the clear coordinates are at the (639,479) to move on
	 // - Start drawing (by reseting line_drawer) and immediately transition to wait stage to wait for done singal
	 // - We check if we wrote all 12 lines if not we loop back to draw stage
	 // - if completed, pause animation for viewer interaction
	 // - Start to erase what we wrote (rewrite over drawing in black)
	 // - if in erase state, transition to wait erase stage to wait for done signal
	 // - check if we wrote all 12 lines -> if not loop back to erase state, otherwise transition to ns
	 // - ns is the next frame of the animation check to see if we have completed all frames
	 // - if notcompleted, go back to draw stage. Otherwise go to very last still frame
	 // - s_final immediately trantsitons to final_wait which waits for done signal
	 // - final_next checks to see if all lines are written
	 // - if they completed, system goes to done and stays in done if not goes back to final state

    always_comb begin
        case(ps)
            s_reset: ns <= (clear_x == 639 && clear_y == 479) ? s_draw : s_reset; // checks if the clear coordinates finished with everythign

            s_draw: ns <= s_wait_draw;
            s_wait_draw: ns <= line_done ? s_next_draw : s_wait_draw; // if line is done transition
            s_next_draw: ns <= (line_idx == 4'd11) ? s_pause : s_draw; // if all lines are done transition

            s_pause: ns <= (delay_cnt == 32'd10000000) ? s_erase : s_pause; // wait between drawing and erasing for animation effect

            s_erase: ns <= s_wait_erase;
            s_wait_erase: ns <= line_done ? s_next_erase : s_wait_erase; // wait until limne is done
            s_next_erase: ns <= (line_idx == 4'd11) ? s_next : s_erase; // if all lines are done erasing or writing in black transition

            s_next:  ns <= (frame == 4'd10) ? s_final : s_draw; // if we done wqith all 9 frames of animation transition
				s_final: ns <= s_final_wait;
				s_final_wait: ns <= line_done ? s_final_next : s_final_wait; // wait until line is done
            s_final_next: ns <= (line_idx == 4'd11) ? s_done: s_final; // if all lines are drawn transition
            s_done: ns <= s_done; // final frame of animation is alway displayed
        endcase
    end

	 // set logic in terms of state
    always_comb begin

        // default variables
        start_line = 1'b0;  // Not reset line_drawer
        curr_write = 1'b0;  // Not write
        curr_color = 1'b1;  // White
        curr_done  = 1'b0;  // Not done

        case (ps)
				// if variables are omited they are taken from default
            s_reset: begin
                curr_write = 1'b1; // write enable should be true to draw screen all black
                curr_color = 1'b0; // pick black
            end
            s_draw, s_final: begin // if going to write
                start_line = 1'b1; // reset the line_drawer to take in new input
                curr_color = 1'b1; // set color to white
            end
            s_wait_draw, s_final_wait: begin  // if waiting for done singal and writing keep
															                // same color, and keep writing but turn of the reset signal for line_drawer
                curr_write = 1'b1;
                curr_color = 1'b1;
            end
            s_erase: begin // if erasing, set color to black and start line to true (reset line_drawer)
                start_line = 1'b1;
                curr_color = 1'b0;
            end
            s_wait_erase: begin // if waiting for done signal and erasing, keep same color and writing, but turn off reset signal for line_drawer
                curr_write = 1'b1;
                curr_color = 1'b0;
            end
            s_done: begin // if we are in done signal then set the done sigal to done
                curr_done = 1'b1;
            end

				//for other cases of states follow the default -> don't care
        endcase
    end

	 // set the outputs of the module
    assign x = (ps == s_reset) ? clear_x : draw_x; // if we are reseting, then output x coordinate the clearing corrdinate if not then use current x
    assign y = (ps == s_reset) ? clear_y : draw_y; // same goes for y coordinate
    assign color = curr_color; // color to vga is the same as the current color
    assign write = curr_write; // write signal is same as current signal
    assign done  = curr_done; // done signal is same as current signal

	 // Call line_drawer
	 // when reseting use start line too since it takes in new coordinates then
	 // use the number bits from the signed numbers
	 // line done is used to signal when single line is done
    line_drawer lines (.clk(clk), .reset(reset || start_line),.x0(start_x[10:0]), .y0(start_y[10:0]), .x1(end_x[10:0]),.y1(end_y[10:0]),.x(draw_x),.y(draw_y),.done(line_done));

endmodule