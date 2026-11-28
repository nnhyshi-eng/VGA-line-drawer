/*
line_drawer_control is a fsm module to create a line between two points
inputs used are one bit clock (clk) and one bit reset
one bit output controls signals which are
swap_ns which signals no swap of coordiates, swap_s which swaps the x and y coordinates
swap which signals a swap in starting and ending coordinates
load which signals the load in current x and y after swaping and delta x and y 
drawxy which signals to draw x and y 
drawyx which singals to draw y and x in that order
load_err1 which singals to calculate first error with delta y
incr_x which signals to increment x
incr_y which signals to incremtn y
decr_y which isingals to decrement y
load_err2 which signals to calculate second error with delta x
load_error which singals to initialize the error with deltax
one bit input status signals used are
is_steep which check if slope is steep
x0_gt_x1 which checks if x0 is greater than x1
err_gteq_0 which checks if the error the greater than or equal to 0
y1_gt_y0 which checks if y1 is greater than y0
x_eq_x1more which checks if x is equal to x0+1
additonal output is one bit done
*/
module line_drawer_control (reset, clk, is_steep, x0_gt_x1, err_gteq_0, y1_gt_y0, x_eq_x1more, swap_s, swap_ns, swap, load, 
	drawyx, drawxy, load_err1, incr_x, incr_y, decr_y, load_err2, done, load_error);
	
	input logic clk, reset;
   input logic is_steep, x0_gt_x1, err_gteq_0, y1_gt_y0, x_eq_x1more;
    
   output logic swap_s, swap_ns, swap, load, drawyx, drawxy;
   output logic load_err1, incr_x, incr_y, decr_y, load_err2, done, load_error;
   
	// create states to use in fsm 
	// ps -> present state, ns -> next state
   enum logic [2:0] {s_idle, s_swap, s_load, s_load_error, s_pixel, s_error, s_done} ps, ns;
    
	// shows transition between states
	// s_idle, s_swap, s_load, s_load_error are all used to setup the calculation
	// s_idle is to swap if slope is steep
	// s_swap is to swap if x0>x1
	// s_load is to load the different values used in calculation of coordinates
	// s_load_error is to initialize the error value
	// s_pixel is to draw the pixel in the correct way and re calculate error 
	// s_error is to recalculate the erorr
	//// s_done is to signal a done signal 
   always_comb begin
		ns = ps; 
      case(ps)
			s_idle:  ns = s_swap; // if in idle go to swap 
         s_swap:  ns = s_load; // if in swap go to load
         s_load:  ns = s_load_error; // if in load go to load error
			s_load_error: ns = s_pixel; // if in load_error go to pixel
         s_pixel: ns = x_eq_x1more ? s_done : s_error; // if x equal the final coordinate go to done if not go find error
         s_error: ns = s_pixel; // go back to pixel since didn't reach final x coordinate yet
         s_done:  ns = s_done; // stay at done when finished
      endcase
	end
   
	// synchronus reset
   always_ff @(posedge clk) begin 
		if(reset) ps <= s_idle;
      else ps <= ns;
   end
    
	// assign control signals based on ASMD chart
	// state and status signals
   assign swap_s = (ps == s_idle) & is_steep;
   assign swap_ns = (ps == s_idle) & ~is_steep;
   assign swap = (ps == s_swap) & x0_gt_x1;
   assign load = (ps == s_load);
   assign load_error = (ps == s_load_error);
   assign drawyx = (ps == s_pixel) & ~x_eq_x1more & is_steep;
   assign drawxy = (ps == s_pixel) & ~x_eq_x1more & ~is_steep;
   assign load_err1 = (ps == s_pixel) & ~x_eq_x1more;
   assign incr_x = (ps == s_error);
   assign incr_y = (ps == s_error) & err_gteq_0 & y1_gt_y0;
   assign decr_y = (ps == s_error) & err_gteq_0 & ~y1_gt_y0; 
   assign load_err2 = (ps == s_error) & err_gteq_0;
   assign done = (ps == s_done); 
    
endmodule 