/*
module for line_drawer datapath to create a line from one start point to an end point
inputs are one bit clock(clk), 11 bit starting coordinates (x0,y0) and end coordinates (x1,y1)
one bit input controls signals which are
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
one bit output status signals used are
is_steep which check if slope is steep
x0_gt_x1 which checks if x0 is greater than x1
err_gteq_0 which checks if the error the greater than or equal to 0
y1_gt_y0 which checks if y1 is greater than y0
x_eq_x1more which checks if x is equal to x0+1
other outputs are 11 bit x and y coordinates that are used to make the line
*/
module line_drawer_datapath(clk,x0, y0, x1, y1,swap_s, swap_ns, swap, load, drawyx, drawxy, load_err1, incr_x, incr_y, decr_y, load_err2,
									is_steep, x0_gt_x1, err_gteq_0, y1_gt_y0, x_eq_x1more, x, y, load_error);

	input logic clk;
   input logic [10:0] x0, y0, x1, y1;
   input logic swap_s, swap_ns, swap, load, drawyx, drawxy;
   input logic load_err1, incr_x, incr_y, decr_y, load_err2, load_error;
   output logic is_steep, x0_gt_x1, err_gteq_0, y1_gt_y0, x_eq_x1more;
   output logic [10:0] x, y;
	
	// creates signed logic for the start and end coordinates
	// delta x and y, error, initial delta x and y 
	// for easier calcualtions
	logic signed [11:0] curr_x0, curr_y0, curr_x1, curr_y1;
   logic signed [11:0] curr_x, curr_y;
   logic signed [11:0] deltax, deltay, error;
	logic signed [11:0] init_dx, init_dy;
	assign init_dx = $signed({1'b0, x1}) - $signed({1'b0, x0});
	assign init_dy = $signed({1'b0, y1}) - $signed({1'b0, y0});
	
	
	// uses the control signals that are given to implement data path
	always_ff @(posedge clk) begin
		// when swaping steep stuff change the x and y coordinates and initalize them
		if(swap_s) begin
			curr_x0 <= y0;
			curr_y0 <= x0;
			curr_x1 <= y1;
			curr_y1 <= x1;
		end
		// if we don't swap just initalize the current start and end points as is 
		else if (swap_ns) begin
			curr_x0 <= x0;
			curr_y0 <= y0;
			curr_x1 <= x1;
			curr_y1 <= y1;
		end
		
		// if x0>x1
		// swap the starting and ending points 
		// this can also happen along with one of the prev swap 
		if(swap) begin
			curr_x0 <= curr_x1;
			curr_x1 <= curr_x0;
			curr_y0 <= curr_y1;
			curr_y1 <= curr_y0;
		end
		
		// load in the values that are used in calculation of a point
		// starting points finalized after swaping so set them equal to current x and y 
		if(load) begin
			deltax <= curr_x1 - curr_x0;
			deltay <= ((curr_y1 - curr_y0 < 0) ? -(curr_y1 - curr_y0) : curr_y1 - curr_y0);
			curr_y <= curr_y0;
			curr_x <= curr_x0;
		end
		
		// initalize error with deltax 
		if(load_error) error <= -(deltax/2);
		
		// change the error with deltay
		if(load_err1) error <= error + deltay;
		
		// if we swapped the x and y coordinates
		// when drawing them swap them back
		if(drawyx) begin
			x <= curr_y;
			y <= curr_x;
		end
		// if we didn't draw them normally
		else if(drawxy) begin
			x <= curr_x;
			y <= curr_y;
		end
		
		// increment x when incr_x is true
		if(incr_x) curr_x <= curr_x + 1;
		
		// load new error with delta x with load_err2 true
		if(load_err2) error <= error -  deltax;
		
		// increment y when incr_y true
		if(incr_y) curr_y <= curr_y + 1;
		
		// decrement y when decr_y true
		else if(decr_y) curr_y <= curr_y - 1;
		

	end 
	
	// assign the status signals
	assign is_steep = ((init_dy < 0 ? -init_dy : init_dy) > (init_dx < 0 ? -init_dx : init_dx)); // checks if increase in y is greater than increase in x
   assign err_gteq_0 = (error >= 0); // checks if error is greater than or equal to 0
   assign y1_gt_y0 = (curr_y1 > curr_y0); // checks if y1 is greater than y0
   assign x_eq_x1more = (curr_x == curr_x1+1); // checks if current x is greater than current x1 +1 
	assign x0_gt_x1 = (curr_x0 > curr_x1); // checks if current x0 is greater than current x1
	
	
endmodule 