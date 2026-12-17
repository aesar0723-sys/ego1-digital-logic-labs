# 数字逻辑电路实验 · EGO1 与实验箱

这里按 2026 年秋季实验课顺序列出一节预备课和 13 项实验。六套 Vivado 工程包含源码、引脚约束、自检仿真和可直接下载到 EGO1 的 `.bit` 配置文件。七份实验箱指南包含芯片脚号、接线表、测试输入和预期现象。

## 实验清单

| 周次 | 实验 | 工程或指南 | 配置文件 |
| --- | --- | --- | --- |
| 2 | 预备课 · EGO1 开发板简介 | [开发板入门](#ego1-开发板入门) | |
| 4 | 实验箱 1 · 熟悉基本门电路的逻辑功能 | [基本门电路](guides/01_基本门电路.md) | |
| 5 | 实验箱 2 · 用小规模电路实现组合逻辑电路 | [小规模组合逻辑](guides/02_小规模组合逻辑.md) | |
| 6 | 实验箱 3 · 用中规模数字集成电路设计组合逻辑电路 | [中规模组合逻辑](guides/03_中规模组合逻辑.md) | |
| 7 | Vivado · 设计流程和 IP 核封装 | [flow_ip.xpr](vivado/01_flow_ip/flow_ip.xpr) | [flow_top.bit](vivado/01_flow_ip/flow_top.bit) |
| 8 | Vivado · 74LS253 多路选择器实现全加器 | [mux.xpr](vivado/02_mux/mux.xpr) | [mux_adder_wrapper.bit](vivado/02_mux/mux_adder_wrapper.bit) |
| 9 | Vivado · 74LS138 译码器实现全加器 | [decoder.xpr](vivado/03_decoder/decoder.xpr) | [decoder_adder_wrapper.bit](vivado/03_decoder/decoder_adder_wrapper.bit) |
| 10 | 实验箱 4 · D 触发器的逻辑功能及简单应用 | [D 触发器](guides/04_D触发器.md) | |
| 11 | 实验箱 5 · 计数、译码和显示 | [计数与显示](guides/05_计数译码与显示.md) | |
| 12 | Vivado · 74LS161 六进制计数器 | [counter.xpr](vivado/04_counter/counter.xpr) | [counter_top.bit](vivado/04_counter/counter_top.bit) |
| 13 | 实验箱 6 · 同步时序电路逻辑设计（`1001` 序列检测） | [同步时序电路](guides/06_同步时序序列检测.md) | |
| 14 | 实验箱 7 · 任意进制分频器 | [12 分频与 33 分频](guides/07_任意进制分频.md) | |
| 15 | Vivado · 有限状态机设计（`1101` 序列检测） | [fsm.xpr](vivado/05_fsm/fsm.xpr) | [fsm_top.bit](vivado/05_fsm/fsm_top.bit) |
| 16 | Vivado · 综合设计（数字钟） | [clock.xpr](vivado/06_clock/clock.xpr) | [clock_top.bit](vivado/06_clock/clock_top.bit) |

周次依据《计算机专业的实验进度 2026》。数字钟取自《数字逻辑电路教学大纲》的综合设计题，具体验收要求以所在班级发布的题目为准。

## EGO1 开发板入门

工程使用 Vivado 2018.3，目标器件为 Artix-7 `xc7a35tcsg324-1`。EGO1 的 100 MHz 系统时钟接 `P17`，通用按键按下为 1，指示灯输出 1 时点亮，数码管位选和段选均高有效。用板上的 USB-JTAG 接口和数据线连接电脑。板卡修订版的丝印可能不同，按 FPGA 引脚号核对接口。 [EGO1 厂商手册](https://e-elements.readthedocs.io/zh/ego1_v2.2/EGo1.html)

## 打开、覆写和下载

1. 在仓库首页选 **Code → Download ZIP**，解压到较短的英文路径。也可以克隆仓库。用 Vivado 的 **File → Open Project** 打开对应的 `.xpr`，保留该项目整个目录。
2. 在 **Sources → Design Sources** 编辑 `src` 里的 Verilog 源码。要覆写文件，可以关闭工程后在原路径换入同名文件。模块端口有变化时，同步更新调用处、方框图、仿真和 `ego1.xdc`。前三个工程的方框图从 **Open Block Design** 打开。第 7 周要改封装核时，用 IP Packager 修改后重新封装，再在主工程刷新 IP Catalog 和方框图输出。
3. 在 **Run Simulation → Run Behavioral Simulation** 自检，Tcl Console 出现 `PASS:` 表示本项目的自检通过。改完后点 **Generate Bitstream**，新生成的 `.bit` 位于该工程的 `<工程名>.runs/impl_1/`。首次打开时，Vivado 会在本机生成方框图所需的 IP 输出。
4. 在 **Hardware Manager → Open Target → Auto Connect** 连接 EGO1，选择 `xc7a35t` 后点 **Program Device**。可选清单所列的 `.bit` 直接下载，改过设计则选择第 3 步新生成的 `.bit`。配置成功后板上 `D24` 点亮，断电后可再次下载。 [EGO1 配置说明](https://e-elements.readthedocs.io/zh/ego1_v2.2/EGo1.html#id3)

## 上板验收

**第 7–9 周 · 全加器。** 拨码输入 `a`、`b`、`cin` 分别对应 `P5`、`P4`、`P3`，`F6` 所接指示灯显示本位和 `S`，`G4` 所接指示灯显示进位 `Cout`。

| `a b cin` | `000` | `001` | `010` | `011` | `100` | `101` | `110` | `111` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `S Cout` | `00` | `10` | `10` | `01` | `10` | `01` | `01` | `11` |

- 第 7 周在 `G3、J4、H4、J3、J2` 所接的灯额外显示与、或、对 `a` 取反、异或、同或。全加器的三个 74LS00 来自工程自带的门电路 IP。 [门电路顶层](vivado/01_flow_ip/src/flow_top.v) · [74LS00 源码](vivado/01_flow_ip/ip_repo/ls00/src/four_2_input_nand.v)
- 第 8 周用 `a、b` 给 74LS253 寻址，两个通道各选一路得到 `S` 和 `Cout`。仿真也检验了关断通道的高阻输出。 [74LS253 与数据端逻辑](vivado/02_mux/src/ls253.v)
- 第 9 周的 74LS138 为低有效译码。四输入与非门分别合并 `1、2、4、7` 和 `3、5、6、7` 对应的译码输出。 [74LS138 与合并逻辑](vivado/03_decoder/src/ls138.v)

**第 12 周 · 六进制计数器。** `S4/U4` 清零，`P5` 对应的拨码置 1 开始走，拨回 0 暂停。数码管每秒走一格 `0→1→2→3→4→5→0`，四个指示灯同步显示二进制。达到 5 后，下一个计数点由 `/LOAD` 同步装入 0。 [计数器顶层](vivado/04_counter/src/counter_top.v)

**第 15 周 · `1101` 序列检测。** `S4/U4` 清零，按下再松开 `S0/R11` 输入 0，`S1/R17` 输入 1。输入 `1101101` 时，`F6` 所接灯在第 4、7 次按键后亮，检测结果保持到下一个输入。另两盏灯显示当前匹配到的前缀为空、`1`、`11` 或 `110`。 [状态机](vivado/05_fsm/src/seqdet_1101.v) · [按键接口](vivado/05_fsm/src/fsm_top.v)

**第 16 周 · 数字钟。** 六位数码管以 `HH.MM.SS` 显示。`S0/R11` 加小时，`S1/R17` 加分钟，`S4/U4` 清零。自然计时从 `23:59:59` 回到 `00:00:00`。 [数字钟计时](vivado/06_clock/src/timekeeper.v) · [数码管扫描](vivado/06_clock/src/clock_display.v)

工程已在 Vivado 2018.3 通过行为仿真、综合、布局布线和配置文件生成。上板现象与实验箱接线结果待实物验收。
