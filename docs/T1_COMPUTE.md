# T1 Compute Rev A · 第一版计算控制载板

**用途为工程审查。禁止按此包直接下单、接电池或驱动关节。** 本版给出可编辑的电路、六层布线和候选物料，尚无样机、实测波形、实时固件或停机验证。J1、J2 只接受来自独立配电板的受保护 12 V 支路。原始 ELF、PRX100-D 和 ESP32-S3 开发板保持各自的身份。

[完整审查包](https://github.com/vectie/moonwatt/raw/refs/heads/main/public/t1/T1-A.review.zip) · [原理图 PDF](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-A.pdf) · [候选 BOM](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-A.bom.csv) · [逐脚表](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-A.pins.csv) · [布局坐标](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-A.placement.csv)

## 先在 MoonWatt 里验证一个问题

在板卡库选择 **T1 Compute · Rev A**。点击下边缘的 U12，选择第 6 脚 CAN2_L，切到 Copper 和 Circuit。J12 和 J22 同时出现在这一条网上。它们分别通往左右脚踝。R32 两端有铜，但电阻不装。改选 CAN0_L，对比 R30 和仅有一个线束口的 J10。

- **3D Board** 显示从元件坐标和高度假设生成的轴测装配图。Lift SOM 露出 P1–P4。顶部芯片外形是辨识标记，内部走线和芯片位置不作为生产依据。
- **Copper** 显示实际走线、过孔及 KiCad 重铺铜后由 MoonBit 回读的六个区域。内层按需加载，方向始终从正面看。高亮线条为便于查看可能加粗。长度是整网平面走线之和，未计过孔垂直段、铺铜、器件内部和连接器延时。
- **Circuit** 从网络追到每个器件和焊盘，再选其他引脚继续追踪。完整原理图按功能分八栏，同名全局网络相连，叉号表示有意悬空或 DNP。PCB 里自动命名的 unconnected 焊盘不构成可用信号。
- **Power** 改每颗实时模块的分配电流至 800 mA，RT5 将为 2300 mA，超过预算 300 mA。恢复默认后再试改无线或相机口电流。这里只算稳态分配。
- **BOM** 点位号返回装配定位。下载表含模块、插座、线束侧连接器与端子。FIT 是设计拟装，HOLD 要核实，DNP 不装，REUSE 复用，MATE 在线束侧。PCB 测试盘和孔另见位置表。位置表以左上为原点，X 向右，Y 向下，各封装以图中方向定义，不可直接当贴片机文件。

## 功能怎样合并

依据 MoonLink 修订 a3cef47 的 [R03 接口](https://github.com/vectie/moonlink/blob/a3cef47/engineering/r03/INTERFACES.md)、[线束](https://github.com/vectie/moonlink/blob/a3cef47/engineering/r03/HARNESS.md) 和 [持续行走要求](https://github.com/vectie/moonlink/blob/a3cef47/engineering/continuous-duty/README.md)。本提案在 MoonWatt 单独评审，未替换 MoonLink 的整机物料、质量或续航结论。

| 物理位置 | 分工 | 依据和取舍 |
|---|---|---|
| P1–P4 | 从 ELF 复用 FET3588-C，Linux、视觉、规划和记录 | [飞凌规格](https://www.forlinx.com/activity/FET3588-C_FET3588J-C_Product_spec.pdf)和 ELF 载板。保留原模块内 DDR、eMMC 和 PMIC。省去桌面显示、音频、网口和 SD，依赖已写入的系统及串口调试 |
| M1、M2 | 两块 [Teensy 4.1](https://www.pjrc.com/store/teensy41.html)，各三路 CAN。A 负责主机通信、IMU 和腿，B 负责双臂 | [NXP MR-CANHUBK344](https://www.nxp.com/assets/block-diagram/en/MR-CANHUBK344.pdf) 仍为六通道对照。首版采用两颗模块，降低裸 MCU 启动和扇出工作量。代价是双时钟、同步和两个独立复位域。与 R03 原选型的以太网桥、接口插头和固件均不兼容 |
| M3 | [XIAO ESP32-S3](https://wiki.seeedstudio.com/xiao_esp32s3_getting_started/) 接收 M1 D20 的遥测，经 R7 至 D7。D6 悬空 | 仅行使开发辅助功能。CPU、射频及天线连接保留在小模块上。机身屏蔽、天线净空和共存性待测 |
| M4 | [Cmod A7-35T](https://digilent.com/shop/cmod-a7-35t-breadboardable-artix-7-fpga-module/) 记录同步和处理延迟 | [模块手册](https://digilent.com/reference/_media/reference/programmable-logic/cmod-a7/cmod_a7_rm.pdf)的 DIP 26–29 对应 TICK、A_EVENT、B_EVENT、IMU_CS，各串 1 kΩ。按输入配置，未装时基本通信路径仍完整。可对照 PRX100-D 上的时序实验，禁止照搬其 FPGA 管脚或电源 |

M1/M2 用原始无排针版本，M3 用非 Sense 版，M4 采用原带的 DIP 脚。插座只定义 2.54 mm 行内节距和 15.24 mm 排距。需核查实际插入长度、壳体、USB 插头、风道和总堆高。无线及 FPGA 的观察方向是设计意图，串联电阻没有硬件单向隔离能力。

## 供电、去耦与回流

| 入口及路径 | 默认分配 | 电容与观察点 |
|---|---:|---|
| J1.1 → SOM12 → P3.91/93/95/97/98/99/100 | 12 V × 3 A = 36 W | C1、C2 各 10 µF / 25 V。TP3 对 TP4。7 个焊盘均单独引至电源面，不能假定均流 |
| J2.1 → CTRL12 → U1 → AUX5 | 500 mA 无线 + 550 mA FPGA + 500 mA USB = 1.55 A | C3、C5、TP1。D1/D2 的第 1 脚为阴极。R8 是 FPGA 供电断点。F1 后有 C7 与 C21 |
| J2.1 → CTRL12 → U2 → RT5 | 2 × 350 mA 实时模块 + 6 × 100 mA 收发器 + 100 mA IMU 与接口 = 1.40 A | C4、C6、TP2。各模块 C16/17。U10–15 每个 VCC、VIO 分别就近接 100 nF |
| M1、M2 各自产生 3.3 V | A33 和 B33 保持分开。3.3 V 外部负载包含在前述等效 5 V 分配中 | J5.1 取自 A33，C18 就地去耦。U5 从 A33 产生 V18，C14/15 各 1 µF |

J1.2、J2.2 均为 GND。TP5 对 TP6 观察 CTRL12，TP1、TP2 可对 TP6 做直流检查，高频纹波须取相应电容的本地地端。In1.Cu、In4.Cu 是整板 GND，In2.Cu 分 SOM12 和 CTRL12，In3.Cu 分 AUX5 和 RT5，外层布信号。所有支路共地，不提供电隔离。回流分布和压降尚未测量，机内功率回路不得通过 CAN 参考线或 USB 屏蔽层。

两个 [TRACO TSR 2-2450](https://www.tracopower.com/products/tsr2.pdf) 各 5 V / 2 A。先用 88% 假定效率，J2 需求为 14.75 / 0.88 = 16.76 W，即 1.40 A。主板合计 **52.76 W，4.40 A**，含约 2.01 W 的两级并列转换损耗。60 分钟恒定该负载约消耗 52.76 Wh，尚未包含 36 V 到 12 V 的损耗、外供集线器、传感器和执行器。无线、FPGA 和主机的数值为分配上限假设。J1 的 3 A 取原有适配器基线，尚未确认持续可用电流。

待核实外部各支路的限流、过压、反接、熔断分断能力、热降额和输入瞬态。载板未安装电池接口或独立输入保护。两路转换器共用 J2，上游保护需覆盖单个转换器故障。机械开关切换输入时须复核转换器手册建议的输入储能。F1 是 USB 支路自恢复保险，无法保证限流曲线或反灌阻断。未将 CARRIER_EN 或 RESET_L 用作配电许可，故 CTRL12 可独立带电，跨域掉电必须单独验证。

## 主机与外设

- **串口**。P4.21 → U3 → M1 D7，M1 D8 → U4 → P4.23。U3/U4 用 [SN74LVC1T45](https://www.ti.com/lit/ds/symlink/sn74lvc1t45.pdf)。A 侧 VIO 从 R3 接 A33 或从 R4 接 [U5 的 1.8 V](https://www.ti.com/lit/ds/symlink/tlv755p.pdf)。**R3 和 R4 默认都不装，主机链路默认断开。不得同时装。** R5 下拉。先在原 ELF 上测 P26.8、P26.10 的空闲电压、幅度、引脚复用和上电时序，再决定供电和掉电隔离。TP11 检查 VIO。J4 按 TX、RX、GND 引出 P2.7、P2.9 的原始调试电平。
- **实时链路**。按 [PJRC 串口映射](https://www.pjrc.com/teensy/td_uart.html)，A.D17 → B.D7，B.D8 → A.D16。A.D5 发同步，B.D5 采样，双方 D6 发观察脉冲。若每方向每周期 28 × 8 + 16 = 240 字节，400 Hz、8N1 需要 960 kbit/s。3 Mbaud 情景占 32%，单帧约 800 µs。第二跳、排队、Linux 调度、错误与重新同步另计。CRC、序号、过期拒绝、失联处理及两端复位测试尚未实现。
- **J5 SPI**。1 至 6 为 A33、SCK、MISO、MOSI、CS、GND。M1 依次使用 D13、D12、D11、D10，R6 拉高 CS。候选为原 R03 的 Adafruit 4502，VIN 接 3.3 V，3Vo 悬空。先评估短线和信号完整性。新主板位置可能使原 100 mm 线长失效。
- **J3 主机口**。USB3 从 P2.89/91 经 C9/C8 到 9/8，从 6/5 经 R2/R1 回到 P2.95/97。USB2 直接从 P1.92/94 到 3/2，省去 ELF U20 集线器。配合独立供电、防反灌的外部 USB3 hub 才能接 R03 的多相机、足底采集和 U2D2。USB2 与 SuperSpeed 的配对、设备树和 SDK 并发吞吐必须实测。三对线中心线几何偏差均小于 0.001 mm，未计连接器和器件延迟。0.16 mm 线宽、典型平行段 0.24 mm 边缘间距均为试排。须根据板厂介质和铜厚重算 90 Ω 差分阻抗，核查串扰、换层、ESD、眼图和端口浪涌。
- **供电冲突**。按 [Teensy VIN/VUSB 说明](https://www.pjrc.com/store/teensy41.html) 管理调试供电。Cmod 的 VU 可由 USB 驱动，外部供电与 USB 下载需分开。外接调试前拆出模块独立编程，避免双路供电及 I/O 反灌。D1、D2 不能消除所有掉电风险。

## 六路经典 CAN

[Teensy 引脚卡](https://www.pjrc.com/teensy/card11a_rev3_web.pdf)和[控制器引脚对照](https://github.com/simplefoc/SimpleCANio)给出每颗的三对 TX/RX。使用 [TCAN1042HGVDR](https://www.ti.com/lit/ds/symlink/tcan1042h.pdf) 和 [PESD2CAN](https://assets.nexperia.com/documents/data-sheet/PESD2CAN.pdf)。收发器第 8 脚 STB 各经 10 kΩ 上拉至所在 MCU 的 VIO，复位默认请求待机。待机和总线超时都无法独立保证扭矩切断。

| 网段 | 控制器 TX/RX，STB | 接口 | 从主板向外的关节 ID | 板端 120 Ω |
|---|---|---|---|---|
| CAN0 | A 22/23，2 | J10 | 13 → 0 → 1 → 2 → 3 | R30 |
| CAN1 | A 1/0，3 | J11 | 6 → 7 → 8 → 9 → 10 | R31 |
| CAN2 | A 31/30，4 | J12、J22 | 4 → 5 和 11 → 12 | R32 不装 |
| CAN3 | B 22/23，2 | J13 | 14 → 15 → 16 → 17 → 18 | R33 |
| CAN4 | B 1/0，3 | J14 | 21 → 22 → 23 → 24 → 25 | R34 |
| CAN5 | B 31/30，4 | J15、J25 | 19 → 20 和 26 → 27 | R35 不装 |

每个电机口均为 1 L、2 H、3 信号参考，没有电机供电。J4 调试口与 CAN 使用相同外壳，首版必须隔离标识并在生产前做机械防误插。远端终端、共模与线束回路待实测。1 Mbit/s 经典帧，最大 5 个节点 × 2 帧 × 180 位预算 × 400 Hz = 72%，不包含额外诊断、重试和仲裁延迟。400 Hz 是目标。

## 可复核范围与复现

- 来源为 [ELF 硬件记录](https://github.com/vectie/moonwatt/blob/main/docs/ELF_HARDWARE_REBUILD.md) 的载板。P1–P4 对应原座中心整体平移 X −110.001105、Y −45.503600 mm。保留原旋转、400 个触点与 16 个机械固定焊盘。P8 孔位用于 J3，原 2.3 × 2.4 mm 长圆孔改为 2.4 mm 圆孔，待确认实际卡脚。其余布线由本项目生成。闭源模块只在板端验证。
- 113 个封装，846 个焊盘或孔位，442 个已接焊盘，78 个网络，812 段走线，242 个过孔。设计检查采用 0.15 mm 最小间距和线宽、0.5 / 0.25 mm 过孔。KiCad 10.0.9 对工作副本重铺铜，ERC、DRC、未连接与原理图一致性均为零报告项。报告保留工具默认忽略项。符号按无源端口建模，检查不覆盖实际输出冲突、模块朝向、材料或外部信号电压。
- MoonBit 重新读取保存的 PCB。每个有效网从首个焊盘逐个走到其他焊盘，共 364 条连接检查。每个网一个连通分量，未检出跨网短接。下载包和铜层记录绑定同一份已重铺铜的文件。仓库原始 PCB 保存区界，直接在编辑器打开时先重铺铜。
- 仓库根目录运行下列命令。第一个命令生成原始设计。第二个命令使用 PATH 内的 KiCad 10 和 zip，只对新建的工作副本做独立检查、重铺铜和出图，再回读和打包。常规浏览只需已提交数据。

```sh
moon run cmd/t1_export --target native -- public/t1
moon run scripts/review-t1.mbtx
moon test t1 cmd/t1_export --target native
moon test --target js
npm run build
```

**打样前的优先顺序**。先确认 P1–P4 配对座型号、堆叠高度和固定散热，J3 的料号、开口及焊盘。再用原 ELF 验证串口电平、启动条带和独立 USB 拓扑。完成 12 V 窗口、保护和掉电审查，取得六层阻抗叠层并复查封装、公差、接插件可达性。首件仅做不接驱动器的台架验证，记录浪涌、满载温升、误码和失联波形。重新评估整机质量、线束和续航之后再进入动力系统集成。
