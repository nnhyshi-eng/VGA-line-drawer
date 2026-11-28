# VGA-line-drawer

A hardware graphics accelerator and real-time animation engine implemented in SystemVerilog for the **Intel DE1-SoC (Cyclone V)** FPGA. The system implements Bresenham's Line-Drawing Algorithm using a partitioned FSM controller and datapath, driving a 640x480 VGA framebuffer to render an expanding 12-ray firework animation.

## Key Features
* **Bresenham Line-Drawing Accelerator (`line_drawer`, `line_drawer_control`, `line_drawer_datapath`):** Handles all 8 octants (steep and gradual slopes in all directions) by swapping coordinates for steep slopes (`is_steep`) and right-to-left lines (`x0_gt_x1`), then stepping through a 2-cycle `s_pixel`/`s_error` loop using integer arithmetic (`-(deltax/2)` initial error).
* **Firework Animation FSM (`animation`):** Clears the 640x480 VGA framebuffer on reset, then renders 9 expanding 12-line frames (drawing in white, pausing 10,000,000 cycles / ~0.2 s at 50 MHz, and erasing in black) before drawing a final static star burst and asserting `LEDR[9]` (`done`).
* **Input Latching & Handshaking:** Latches line endpoints on start so mid-draw input changes do not corrupt the active line, and uses `start_line`/`line_done` handshaking between the animation FSM and line drawer.

## VGA Output Demo

![Firework Animation Frames and Final Star Display](docs/animation_demo.png)

## System Architecture

![Top-Level Block Diagram](docs/block_diagram.png)

### Bresenham Line-Drawer ASMD Chart
![Line Drawer ASMD Chart](docs/asmd_line_drawer.png)

### Hardware I/O Mapping (`DE1-SoC`)
| Signal | Pin / Resource | Direction | Description |
| :--- | :--- | :--- | :--- |
| `clk` | `CLOCK_50` | Input | 50 MHz system clock |
| `reset` | `KEY[0]` | Input | Synchronous reset (clears 640x480 VGA screen and restarts animation) |
| `done` | `LEDR[9]` | Output | Asserted when the animation finishes and holds the final star frame |
| `VGA_*` | VGA Framebuffer | Output | 640x480 monochrome pixel output (`x`, `y`, `pixel_color`, `pixel_write`) |

## Verification (ModelSim)

The `line_drawer` module was verified in ModelSim across all **8 directional and slope cases** (left-up, left-down, right-up, and right-down for both steep and gradual slopes), confirming accurate coordinate swapping, error accumulation, and `done` assertion:

* **Steep, Left-Up Line `(230, 230) → (245, 200)`:** Verified `is_steep` and `swap_s` assertion, secondary coordinate swap (`x0_gt_x1`), alternating `s_pixel`/`s_error` loop, and `s_done` hold behavior.
  ![Steep Left-Up Line Waveform](docs/line_drawer_waveform.png)

## Synthesis Results (Quartus Prime)
| Resource | Usage |
| :--- | :--- |
| **Target Device** | Cyclone V (`5CSEMA5F31C6`) |
| **Logic Utilization (ALMs)** | 1 % |
| **Total Registers** | 261 |
| **Total Block Memory Bits** | 307,200 / 4,065,280 (8 %) |
| **Total DSP Blocks** | 4 / 87 (5 %) |
| **Total Pins** | 96 / 457 (21 %) |

## Repository Structure
```text
├── rtl/    # Synthesizable SystemVerilog modules (DE1_SoC, animation, line_drawer*, VGA_framebuffer)
├── tb/     # ModelSim testbenches and .do simulation scripts
└── docs/   # VGA output screenshots, block diagram, ASMD chart, and ModelSim waveform
