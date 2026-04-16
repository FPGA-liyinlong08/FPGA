# XVSEC Dynamic Function eXchange (DFX) Manual

This guide describes how to use the XVSEC driver and tools to perform partial reconfiguration via PCIe on the Kintex UltraScale (KU060) FPGA.

## 📦 Project Structure & Artifacts
- **Source Paths**: All RTL in `hdl/`, Tcl in `tcl/`.
- **Bitstream Artifacts**: Located in `bitstreams/` after a successful build.
- **Target Deployment**: Files should be copied to the remote target host (`192.168.11.104`) at `/home/user/XVSEC/`.

## 🛠 Setup Procedure (On Target Host)

1. **Host Environment**:
   Ensure the `xvsec` module is loaded.
   ```bash
   sudo modprobe xvsec
   ```

2. **Verify PCIe Link**:
   ```bash
   lspci -d 10ee:  # Verify XDMA presence
   ls /dev/xvsec*  # Verify control device presence
   ```

## 🚀 Programming Commands

To switch between different Reconfigurable Modules (RM), use the `xvsecctl` tool.

### 🔄 Load RM 1 (Sequential Version)
Config 1 provides a basic version code and running light logic.
```bash
sudo ./xvsecctl -b 1 -F 0 -c 1 -p config1_partial.bin
```

### 🔄 Load RM 2 (BD-based BRAM Version)
Config 2 expands the RM with an AXI Interconnect and 4KB BRAM.
```bash
sudo ./xvsecctl -b 1 -F 0 -c 1 -p config2_partial.bin
```

## ✅ Hardware Verification

**Note**: The base address (e.g., `0x80800000`) is assigned by the OS and will vary between different machines or PCIe slots.

### 0. Locate your Base Address
Find the physical address allocated to the XDMA AXI-Lite BAR:
```bash
# Look for the memory region assigned to the XDMA/XVSEC device
lspci -vv -d 10ee: | grep "Region 0"
# Example output: Region 0: Memory at 80800000 (32-bit, non-prefetchable) [size=64K]
```
*In the examples below, replace `<BAR_BASE>` with the address found above.*

### 1. Check Module ID
- **Offset `0x0`**:
  - Value `0x1`: Sequential Logic (RM1)
  - Value `0x2`: BD + BRAM Architecture (RM2)
```bash
sudo devmem2 <BAR_BASE> w
```

### 2. Verify AXI BRAM Access (RM2 Only)
RM2 has a 4KB BRAM mapped at offset `0x2000`.
- **Target Address**: `<BAR_BASE> + 0x2000`
```bash
# Write test pattern
sudo devmem2 <BAR_BASE+0x2000> w 0xDEADBEEF
```

## ⚠️ Important Notes
- **Addressing**: The platform now supports full **32-bit** AXI-Lite addressing within the RM boundary.
- **File Format**: The `xvsecctl` tool consumes bitstreams header-stripped via `-bin_file` (output as `.bin`).
- **Pblock Constraints**: Partial bitstreams are specifically constrained to `SLICE_X50Y50:SLICE_X90Y150` and accompanying BRAM resources.
- **Stability**: Performing a `sudo reboot` on the target host is recommended if the PCIe BAR becomes inaccessible after a failed PR attempt.

---
