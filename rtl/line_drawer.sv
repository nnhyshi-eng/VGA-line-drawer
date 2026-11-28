/* Given two points on the screen this module draws a line between
 * those two points by coloring necessary pixels
 *
 * Inputs:
 *   clk    - should be connected to a 50 MHz clock
 *   reset  - resets the module and starts over the drawing process
 *	 x0 	- x coordinate of the first end point
 *   y0 	- y coordinate of the first end point
 *   x1 	- x coordinate of the second end point
 *   y1 	- y coordinate of the second end point
 *
 * Outputs:
 *   x 		- x coordinate of the pixel to color
 *   y 		- y coordinate of the pixel to color
 *   done	- flag that line has finished drawing
 *
 */
module line_drawer(clk, reset, x0, y0, x1, y1, x, y, done);
	input logic clk, reset;
	input logic [10:0]	x0, y0, x1, y1;
	output logic done;
	output logic [10:0]	x, y;
	
	logic is_steep, x0_gt_x1, err_gteq_0, y1_gt_y0, x_eq_x1more, load_error;
    
   logic swap_s, swap_ns, swap, load, drawyx, drawxy, reg_x;
   logic load_err1, incr_x, incr_y, decr_y, load_err2;
	
	line_drawer_control ldc (.*);
	line_drawer_datapath ldd (.*);
	
endmodule  // line_drawer