# DFX Platform Upgrade & BRAM Expansion Plan

**Date**: 2026-04-16
**Objective**: Transition the Dynamic Function eXchange (DFX) Reconfigurable Module (RM) to a Block Design flow, integrate an AXI BRAM controller, and resolve core architectural issues involving static addressing and physical resource isolation.

---

## 阶段一：模块块级设计化 (RM to Block Design)
**目标:** 改变原本纯 RTL 代码控制的 RM 架构，使其支持 Vivado IP Integrator 连线，为接纳复杂的第三方 IP（如 BRAM、DSP 等）做准备。
* [x] **重构 Tcl 脚本**：修改 `synth_rm_mode_bd.tcl` 脚本，让它通过命令全自动搭建一个全新的 Block Design。
* [x] **引入 AXI 核心外设**：
  * 添加 `axi_interconnect` (1进2出) 作为数据分发中枢。
  * 将 `rm_led_v2_0` (原有代码) 映射为设备节点 1，基地址 `0x0000`。
  * 添加 `axi_bram_ctrl` 及 `blk_mem_gen`，构建 4KB 的内存 IP，映射至基地址 `0x2000`。
* [x] **边界包装**：利用 `make_bd_intf_pins_external` 强制暴露整个 AXI-Lite 拓扑边界，使其与顶层 Static Shell 缝合。

## 阶段二：解决“12-bit”静态天顶盖瓶颈
**目标:** 修复在主机上读写内存高地址（如 `.0x2000`）时引发的内核崩塌和寻址失败问题。
* [x] **问题定位**：发现 `top.v` 中对 RM 块黑盒例化时硬编码了 `.s_axi_araddr(s_axi_rp_araddr[11:0])`，极大限制了寻址空间（满打满算仅有 4KB），阻断了 BRAM 工作。
* [x] **架构扩宽**：
  * 将 `top.v` 在 Static 部分交界处的 `[11:0]` 限制解除，替换为完整的 `[31:0]` 透传。
  * 同步将 `rm_led_v1.v` 及 `rm_led_v2.v` 两个自定义子节点的总线接收端放大至支持 `32-bit`。

## 阶段三：攻克 AXI4-Lite 握手协议时序合规 (AXI Protocol Fix)
**目标:** 从根本上消除由于使用组合逻辑引发的时钟毛刺或总线挂起隐患。
* [x] **定位隐患**：在检查代码结构时发现 `assign s_axi_bvalid = s_axi_awvalid && s_axi_wvalid`，构成了违反 AXI 规则的 Combinational Loop。
* [x] **改造升级**：
  * 移除伪组合逻辑，使用完整的时序有限状态机。
  * 添加 `aw_en` 和 `w_en` 锁存标志位。只有数据与地址全收集，等待下一个时钟 `edge` 再稳定抛出 `bvalid` 并追踪 `bready` 响应。读通道 `arready` 和 `rvalid` 同理完成改造。

## 阶段四：物理围栏资源的“滴水不漏” (Physical Pblock Expansion)
**目标:** 避免编译过程中因包含新增 BRAM 组件，而导致的 `place_design` DRC 找不到资源的崩溃错误。
* [x] **深度分析**：原先的 `SLICE` 约束（如 `X50Y50`）仅限制了逻辑阵列片，而无法主动涵括相邻栅格上的独立资源（BRAM/DSP）。
* [x] **重构 Tcl 全自动提取**：
  * 通过提取与计算，利用底层时钟域物理边界提取的方式，找齐了对应的 `RAMB36` 和 `RAMB18`。
  * 将 `RAMB36_X8Y0:RAMB36_X11Y21` 等参数强制写进 `build_dfx.tcl` 当中并授权，彻底打破 Pblock 孤立现象。

## 阶段五：跨平台重新点亮 (JTAG & XVSEC Lifecycle)
**目标:** 完整部署修改后的底层架构（Full Config 1）及局部扩展架构（Partial Config 2）。
* [x] **宿主重生**：因为顶层地基重构，通过 Tcl 后台脚本调用 Vivado 彻底重新烧录 `config1_full.bit` (JTAG 直接通信 FPGA )。
* [x] **热插拔切换**：使用 `ubuntu target` 主机，`scp` 拿到最新的 `.bin` 后，通过 `xvsecctl` 完成 DFX PCIe 局部更新加载。
* [x] **全功能验证**：
  * 测试：`devmem2 0x80800000 w` $\rightarrow$ 成功读出 RM 自定义数据
  * 测试：`devmem2 0x80802000 w 0x12345678` $\rightarrow$ 成功执行 32 位扩容下的 BRAM 寻址与擦写。

---

**Next Steps / 进阶方向**:
1. 本套实施方案已将底层扩展能力填满，如果您有复杂的网络数据队列（FIFO），即可完全套用这套 BRAM 拓展方案直接拉进你的 DFX IP中。
2. 已经将 `build_dfx.tcl` 和其他自动化脚本彻底梳理成无报错一环套一环的后台全自动化流水线，后续可结合 GitLab CI 或其他工具实现每日一版自动化集成。
