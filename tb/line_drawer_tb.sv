// The following is the testbench for our line_drawer module, it tests the 8 cases required by Task 2:
// left-up, right-up, left-down, and right-down for both steep and gradual slopes.

module line_drawer_tb();
	logic reset, clk ;
	logic [10:0]	x0, y0, x1, y1;
	logic done;
	logic [10:0]	x, y;

	// call module to test
	line_drawer dut (.*);

	// create a fake clock
	parameter CLOCK_PERIOD = 20;
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end

	// start test
	initial begin
		reset <= 1'b1; @(posedge clk); // reset

		// tests gradual, left-up slope
		// x0 = 230, y0 = 230, xf = 245, yf = 220
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd245; y1 <= 11'd220; @(posedge clk);
		// the while loop is to output the x and y coordinates for every clock cycle while this test is still running
		while (!done) begin
		@(posedge clk);
		$strobe("Left up (not steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for steep, left-up coordinates
		// x0 = 230, y0 = 230, xf = 245, yf = 200
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd245; y1 <= 11'd200; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Left up (steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for gradual, left-down coordinates
		// x0 = 230, y0 = 230, xf = 240, yf = 240
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd240; y1 <= 11'd240; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Left down (not steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for steep, left-down coordinates
		// x0 = 230, y0 = 230, xf = 240, yf = 250
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd240; y1 <= 11'd250; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Left down (steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for gradual, right-up coordinates
		// x0 = 230, y0 = 230, xf = 200, yf = 220
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd200; y1 <= 11'd220; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Right up (not steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for steep, right-up coordinates
		// x0 = 230, y0 = 230, xf = 200, yf = 190
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd200; y1 <= 11'd190; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("right up (steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for gradual, right-down coordinates
		// x0 = 300, y0 = 230, xf = 280, yf = 240
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd300; y0 <= 11'd230; x1 <= 11'd280; y1 <= 11'd240; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Right down (not steep) x coordinate : %d, y coordinate: %d", x, y);
		end

		// resets coordinates first, and then test for steep, right-down coordinates
		// x0 = 230, y0 = 230, xf = 245, yf = 200
		reset <= 1'b1; @(posedge clk);
		reset <= 1'b0; x0 <= 11'd230; y0 <= 11'd230; x1 <= 11'd220; y1 <= 11'd250; @(posedge clk);
		while (!done) begin
		@(posedge clk);
		$strobe("Right down (steep) x coordinate : %d, y coordinate: %d", x, y);
		end


		$stop;
	end
endmodule
