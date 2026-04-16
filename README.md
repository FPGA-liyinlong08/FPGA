# Kintex UltraScale DFX & PCIe MCAP Project

This project implements a **Dynamic Function eXchange (DFX)** workflow on a Kintex UltraScale (KU060) FPGA using PCIe MCAP for partial reconfiguration.

## 📁 Directory Structure

- **`hdl/`**: Verilog source files (Static Top, RM1, RM2 logic).
- **`tcl/`**: Automation scripts for synthesis, implementation, and bitstream generation.
- **`xdc/`**: Physical constraints and pin assignments.
- **`bitstreams/`**: Final `.bit` and `.bin` files ready for deployment.
- **`checkpoints/`**: Processed Design Checkpoints (`.dcp`) for all stages.
- **`docs/`**: Detailed usage guides and project documentation.
- **`work/`**: Temporary Vivado project directories (Git-ignored).

## 🚀 Quick Start (Build Flow)

To rebuild the entire project from scratch, execute the following scripts in order within the root directory:

1. **Synthesize RM1 (RTL)**:
   ```bash
   vivado -mode batch -source tcl/synth_rm_ooc.tcl
   ```
2. **Synthesize RM2 (Block Design)**:
   ```bash
   vivado -mode batch -source tcl/synth_rm_mode_bd.tcl
   ```
3. **Execute DFX Implementation Pipeline**:
   ```bash
   vivado -mode batch -source tcl/build_dfx.tcl
   ```

## 🛠 Features

- **32-bit AXI-Lite Addressing**: Break the 4KB boundary; the RP boundary is now fully mapped up to a 64KB aperture.
- **BD-based Partial Region**: RM2 is built using Xilinx IP Integrator, featuring a 4KB AXI BRAM and Interconnect.
- **Precise Pblock Isolation**: Dynamically calculated physical constraints encompassing SLICE, BRAM, and DSP resources.
- **Automated Deployment**: Includes scripts for JTAG programming and PCIe MCAP bin generation.

## 📖 Documentation

For detailed instructions on driver loading, device enumeration, and `xvsecctl` usage, please refer to:
👉 [XVSEC Usage Guide](docs/XVSEC_Usage_Guide.md)
👉 [Implementation Progress & Plan](docs/Implementation_Plan.md)

---
*Maintained by wx-linux team*
