# DFX Platform Upgrade & BRAM Expansion Plan

**Date**: 2026-04-16
**Objective**: Transition the Dynamic Function eXchange (DFX) Reconfigurable Module (RM) to a Block Design flow, integrate an AXI BRAM controller, and resolve core architectural issues involving static addressing and physical resource isolation.

---

## 阶段一：模块块级设计化 (RM to Block Design)
- **重构 Tcl 脚本**：修改 `synth_rm_mode_bd.tcl` 脚本，让它通过命令全自动搭建一个全新的 Block Design。
- **引入 AXI 核心外设**：
  - 添加 `axi_interconnect` (1进2出) 作为数据分发中枢。
  - 将 `rm_led_v2_0` (原有代码) 映射为设备节点 1，基地址 `0x0000`。
  - 添加 `axi_bram_ctrl` 及 `blk_mem_gen`，构建 4KB 的内存 IP，映射至基地址 `0x2000`。
- **边界包装**：利用 `make_bd_intf_pins_external` 强制暴露整个 AXI-Lite 拓扑边界。

## 阶段二：解决“12-bit”静态天顶盖瓶颈
- **问题定位**：发现 `top.v` 中对 RM 块黑盒例化时硬编码了 `s_axi_rp_araddr[11:0]`，极大限制了寻址空间（仅有 4KB），阻断了 BRAM 工作。
- **架构扩宽**：
  - 将 `top.v` 在 Static 部分交界处的地址限制解除，替换为完整的 `[31:0]`。
  - 同步将 `rm_led_v1.v` 及 `rm_led_v2.v` 的总线接收端放大至支持 `32-bit`。

## 阶段三：攻克 AXI4-Lite 握手协议时序合规
- **定位隐患**：发现 `assign s_axi_bvalid = s_axi_awvalid && s_axi_wvalid` 构成了违反 AXI 规则的组合逻辑环。
- **改造升级**：移除伪组合逻辑，使用完整的时序有限状态机。添加锁存标志位，确保 valid/ready 握手严格符合标准，极大提升了 PCIe 总线在高频并发下的稳定性。

## 阶段四：物理围栏资源的精确圈定 (Pblock Resize)
- **深度分析**：原先的 `SLICE` 约束仅限制了逻辑阵列片，导致 BRAM IP 无法在重构区放置。
- **重构约束**：
  - 开发了探测脚本 `query_bram_sites.tcl` 抓取时钟域内的物理资源。
  - 在 `build_dfx.tcl` 中显式加入了 BRAM 和 DSP 的物理位置授权：`RAMB36_X8Y0:RAMB36_X11Y21` 等。

## 阶段五：全工作流验证
- **宿主重生**：通过 JTAG 重新编程 `config1_full.bit` 刷新修复后的 32 位底座。
- **热插拔切换**：使用 `xvsecctl` 完成 DFX PCIe 局部更新。
- **全功能验证**：成功在偏移 `+0x2000` 处读写 4KB BRAM 数据。

---

