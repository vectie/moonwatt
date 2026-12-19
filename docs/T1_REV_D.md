# T1 Compute Rev D · 双面载板评审

**122 × 113 mm，8 层，251 个封装位置，背面 84 个。工程评审版，暂缓投板。** [在 MoonWatt 比较 B、C、D](http://127.0.0.1:4327/?source=t1&view=compare&rev=D)。选 RX0 看最长的一组跨区连接，选 TICK 看双控制器和观察器。3D Board 可翻面，Net map 可逐层查焊盘和重铺铜，Power 可编辑负载、检查使能链和逐脚定位旁路。B 和 C 的工程、固件和原始评审数据分别留在 public/t1 和 public/t1-c。

## 怎样缩小

[ELF 实物资料的布局观察](https://github.com/vectie/moonwatt/blob/main/docs/T1_REV_C.md)给出两个有用的约束。先固定配对座、孔位、插头方向，再围绕芯片引脚布置电源和保护。ELF 的 U3 附近有背面 C8、C16、C19，说明可以利用投影重叠缩短局部连接。T1 只借鉴布局思路，保留自己的端口、网表和两路输入。

P1–P4、416 个焊盘、H5–H8、外层 USB 线对中心线及 50 × 68 mm 的 SOM 正面空间沿用原有基准。保留独立 5 V 变换器 U1/U2。六组收发器、旁路、终端和保护器件放背面，八个 CAN 插座朝正面。切换到背面装配视图时左右翻转，铜图、坐标表仍从正面看。机壳、底侧高度、J25 和 H4 之间的插拔空间必须重新核对。

在固定的 122 × 113 mm 外框、配对座和线束出口下，MoonBit 对 16 组控制器位置做双面包络检查和 A* 布线。4 组包络冲突，3 组未布通，9 组布通。沿用 C 的平衡打分，选中编号 6，A 中心 (76.50, 55.55)，B 中心 (101.00, 60.55) mm。仅该方案通过独立全板复查。未证明全局最小。新外框由 J1、J25、H4、侧边测试点及其留量约束。尝试继续缩小时，应一起评估线束、散热器和背板。

| 同一统计口径 | B | C | D |
|---|---:|---:|---:|
| 外框 mm | 172 × 126 | 164 × 113 | 122 × 113 |
| 面积 mm² | 21672 | 18532 | 13786 |
| 外层线段中心线 mm | 4030.40 | 2994.63 | 3050.40 |
| CAN 逻辑侧 TX/RX/STB mm | 1691.56 | 733.57 | 986.05 |
| 供电走线 mm | 606.53 | 566.55 | 114.03 |
| 12 组收发器旁路投影合计 mm | 34.69 | 23.11 | 23.11 |
| 过孔 / 信号过孔 | 244 / 32 | 233 / 18 | 619 / 75 |
| 最近接地贯通孔的最大距离 mm | 24.26 | 2.00 | 2.34 |
| 超过 2.5 mm 的信号孔 | 26 | 0 | 0 |
| 相邻地铜缺口 mm | 99.44 | 88.67 | 80.01 |
| 占被采样信号线比例 | 3.07% | 3.97% | 2.86% |

D 较 C 面积小 25.61%，较 B 小 36.39%。D 多出板载电源、时钟、启动与调试连接。底边集中出线也拉长了 CAN 逻辑线。统计不包含旧模块内部铜线、平面扩散距离或孔深。D 有 324 个 GND 孔，采用更多直落平面的盘中孔。供电走线下降不能直接换算成压降、寄生电感或可靠性改善。

## 电路与电源

- U20 / U21 各用一颗 [STM32G474RET6](https://www.st.com/resource/en/datasheet/stm32g474re.pdf)。每颗的 PA11/12、PB12/13、PB3/4 分别接 FDCAN1/2/3 的 RX/TX，复用号 9、9、11。PC6–8 控制待机，PA9/10 为同伴 UART。A 的 PA2/3 到 U4/U3，PA4–7 接 IMU，PC10 发送诊断。PA13/14 与 NRST 预留 SWD。外部 16 MHz 有源时钟要求 HSE bypass。见 [ST AN5093](https://www.st.com/resource/en/application_note/an5093-getting-started-with-stm32g4-series-hardware-development-stmicroelectronics.pdf)。B/C 的 M7 二进制和 400 Hz 测试结果不适用于 G474。需重新移植、验证失效状态和独立停机。
- U23 为 [ESP32-S3FN8](https://documentation.espressif.com/esp32-s3_datasheet_en.pdf)，封装内 8 MB Flash，GPIO17 接诊断，保留 UART0、GPIO0 与 CHIP_PU 探点。VDD_SPI 仅本地旁路。40 MHz 与匹配网络按[原理图检查表](https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32s3/schematic-checklist.html)复核。CM1、LM1、CM2 空贴，串联 LM1 开路，J6 尚未接通射频。待确定晶体负载、同轴座、50 Ω 叠层并调谐后才可发射。
- U22 为 XC7A35T-1FTG256C，17 mm 方形，1 mm 间距。按 [AMD FTG256 引脚表](https://www.xilinx.com/content/dam/xilinx/support/packagefiles/a7packages/xc7a35tftg256pkg.txt)标注 256 个位置、电源、配置和已用信号，未用通用球位统一标 IO。T7–T10 接四路串阻观察点，N14 接 50 MHz。M[2:0] = 101，样机只用 JTAG，掉电需重载。查 [UG470](https://docs.amd.com/api/khub/documents/FOs3lXmlcWxBhTIFxVKyGA/content) 和 [DS181](https://docs.amd.com/api/khub/documents/iAkxxTOk96ANLJqYf2hgrQ/content)。需核实 XADC 接法、配置电阻、时钟及实际位流功耗。
- J1 的 SOM12 与 J2 经 U6 的 CTRL12 分开，均假定上游提供受保护的 12 V。禁止直接接牵引电池。P3.87 控制使能。U1 输出 AUX5 供 USB 和 FPGA，U2 输出 RT5 供六路 CAN、U5 和控制域。四组 [TLV62569PDDCR](https://www.ti.com/lit/ds/symlink/tlv62569.pdf) 使用 0.6 V 反馈基准、30 kΩ 下臂，20/60/135/135 kΩ 上臂为目标阻值。U30 的 PG0 使能 U31，PG1 使能 U32，依次提供 FP10 内核和 BRAM、FP18 辅助与 ADC、FP33 各 I/O bank。U33 独立产生 LOGIC33，供 G474、ESP32、IMU 和接口逻辑。四个开关节点均约 1.88 mm，无换层。输出电感各有三个并联孔。上电时序、掉电放电、失电域倒灌、负载阶跃和射频突发造成的控制电源扰动仍待验证。
- Power 默认各级效率 88%，SOM 3 A，两颗 MCU 各 160 mA，S3 500 mA，其余逻辑 180 mA，PHY 每颗 100 mA，U5 输入 50 mA，USB 500 mA，FP10/18/33 分配 1000/250/200 mA。估算 AUX5 0.980 A，RT5 1.400 A，U6 1.127 A，总输入 49.52 W。仅为可编辑 DC 算例。没有计入启动尖峰、静态损耗、温升降额、牵引或整机续航。

## 地与去耦

F.Cu 与 B.Cu 仅相邻 In1 和 In6 两层整面地。In2 划分 SOM12、CTRL12 和 FP33，In3 划分 AUX5 与 RT5，In4 为局部 FP10，In5 划分 FP18 与 LOGIC33。两颗 MCU 的电源脚下方放置 100 nF 阵列及 10 µF 储能，FPGA 背面设置 22 个本地旁路和三组储能，S3 裸露焊盘接九个地孔。最近旁路以同网电源焊盘的 XY 中心距计算，多个脚可指向同一电容。容量需结合直流偏压、ESR、ESL 和芯片负载重新校核。

MoonBit 按不超过 0.2 mm 的步长采样相邻地层的实际填充，包含反焊盘。信号中心线 2796.27 mm 中约 80.01 mm 不在地铜上。优先复查 CAN5_H、CAN5_L 和 IMU_CS。2.5 mm 为对比阈值，几何检查不能给出回流电流分布、阻抗或 EMI。两层参考地的厚度、板厂叠层、USB 差分阻抗和 BGA 下平面狭颈仍需复核。

## 复现及放行边界

```sh
moon run cmd/t1_export --target native -- --search-d public/t1-d
moon run cmd/t1_export --target native -- --rev-d public/t1-d
moon run scripts/review-t1.mbtx -- --rev-d
moon test --target native
moon test --target js
```

生成器、搜索、路由、回读、统计和 UI 为 MoonBit。独立验证使用 KiCad CLI 10，亦可在评审命令后追加 `--container 容器名`，挂载 _build 至 /review。发布的 .kicad_pcb 为可复现的源板，评审包内是独立重铺后的板，铜图记录重铺版的 SHA-256。两者的字节会不同。

KiCad ERC、DRC、未连接项和图板差异均为零。符号按被动端点检查，无法判断真实引脚方向、芯片能力或电压兼容性。MoonBit 对重铺板回读 122 个网络、709 条焊盘连接和 10 个铜区域。该检查覆盖设计网表中的连接，NC、空贴件跨接、器件内部和外部线束均不在范围内。

共 195 个 FIT、5 个 HOLD、5 个 DNP、46 个裸板特征，其中 104 个位置的候选料号仍为 TBD（含射频空贴位）。P1–P4 配对座、J3、无源件额定值、晶振、封装焊盘、模板开口与散热结构尚未冻结。采用 0.12 mm 细线、0.10 mm 净距和 0.35/0.15 mm 贯通孔，存在盘中孔。须与工厂确认 1.6 mm 八层板的孔径比、树脂塞孔、填平盖铜和双面装配能力。未生成 D 版生产 CAM 或贴片下单表。不得套用 B/C 的六层生产文件。
