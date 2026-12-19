# T1 Compute Rev B · 第一版计算控制载板

**当前可交嘉立创做可制造性审查和询价。未放行下单、上电或运动。** 已有可编辑工程、六层布线、生产文件和 Cortex-M7 通信内核。没有 T1 实物验证或可刷写的整机固件。J1、J2 只接受来自独立配电板的受保护 12 V 支路。原始 ELF、PRX100-D 和 ESP32-S3 开发板保持各自的身份。[Rev A 存档](https://github.com/vectie/moonwatt/tree/18fdd9a/public/t1)与 B 版不得混用。

[完整审查包](https://github.com/vectie/moonwatt/raw/refs/heads/main/public/t1/T1-B.review.zip) · [原理图 PDF](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-B.pdf) · [候选 BOM](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-B.bom.csv) · [逐脚表](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-B.pins.csv) · [布局坐标](https://github.com/vectie/moonwatt/blob/main/public/t1/T1-B.placement.csv)

## 提交嘉立创前的文件选择

| 文件 | 用途与约束 |
|---|---|
| T1-B.Gerber.zip | 只含 11 张 Gerber X2 与两份公制 Excellon。六层铜、双面阻焊、顶面丝印及钢网、板框、分开的 PTH 和 NPTH。板边 172 × 126 mm，1.6 mm，FR-4，建议沉金，双面盖油过孔。先按下文阻抗条件询价 |
| T1-B.JLC-BOM.csv 和 T1-B.JLC-CPL.csv | 顶面 78 个拟装贴片位号，按 MPN 合并 BOM。CPL 原点同 Gerber，左上为零，Y 向上，板内 Y 为负，单位 mm，正角逆时针。按[嘉立创贴装说明](https://jlcpcb.com/help/article/pick-place-file-for-pcb-assembly)核对平台选料、零度和极性，尤其 U3–6、U10–15、D1–2 和 D10–15。尚未取得平台匹配结果 |
| T1-B.bom.csv | 总物料与线束表。P1–P4、J3 待确认，通孔件和模块另装，R32/R35 不装且不出钢网。P1–P4 保留钢网开窗，若先贴其余器件须与板厂约定屏蔽这四座开窗或备齐原厂配对座一同回流。不可擅自按相同间距替代 |
| T1-B.fit.svg | 1:1 顶视装配图。按原尺寸打印并先量 100 mm 基准，核对四座朝向、插头伸出、风道、固定及壳体。实际器件样品和原厂公差图仍是配合依据 |
| T1-B.review.zip | 完整评审资料，含已铺铜的 KiCad 文件、符号、封装、PDF、上述制造文件及检查报告。仅将 Gerber 子包交给 PCB 上传入口 |

## 先在 MoonWatt 里验证一个问题

在板卡库选择 **T1 Compute · Rev B**。点击下边缘的 U12，选择第 6 脚 CAN2_L，切到 Copper 和 Circuit。J12 和 J22 同时出现在这一条网上。它们分别通往左右脚踝。R32 两端有铜，但电阻不装。改选 CAN0_L，对比 R30 和仅有一个线束口的 J10。

- **3D Board** 显示从元件坐标和高度假设生成的轴测装配图。Lift SOM 露出 P1–P4。顶部芯片外形是辨识标记，内部走线和芯片位置不作为生产依据。
- **Copper** 显示实际走线、过孔及 KiCad 重铺铜后由 MoonBit 回读的六个区域。内层按需加载，方向始终从正面看。高亮线条为便于查看可能加粗。长度是整网平面走线之和，未计过孔垂直段、铺铜、器件内部和连接器延时。
- **Circuit** 从网络追到每个器件和焊盘，再选其他引脚继续追踪。完整原理图按功能分八栏，同名全局网络相连，叉号表示有意悬空或 DNP。PCB 里自动命名的 unconnected 焊盘不构成可用信号。
- **Power** 改每颗实时模块的分配电流至 800 mA，RT5 将为 2300 mA，超过预算 300 mA。恢复默认后再试改无线或相机口电流。这里只算稳态分配。
- **Pilot** 修改 UART 速率，注入 CRC、回放、丢回复、失步或复位故障。可粘贴台架时间戳并在首个失败行停下。热阻与阻抗参数只改变估算。主机实跑、加速仿真和外部采集分开显示。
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
| J2.1 → CTRL_IN → U6 → CTRL12 | P3.87 使能，R13 100 kΩ 下拉 | C23–25 输入各 10 µF，C22 控制斜率，TP7 看使能，TP5 看开关输出 |
| CTRL12 → U1 → AUX5 | 500 mA 无线 + 550 mA FPGA + 500 mA USB = 1.55 A | C3、C5、TP1。D1/D2 的第 1 脚为阴极。R8 是 FPGA 供电断点。F1 后有 C7 与 C21 |
| CTRL12 → U2 → RT5 | 2 × 350 mA 实时模块 + 6 × 100 mA 收发器 + 100 mA IMU 与接口 = 1.40 A | C4、C6、TP2。各模块 C16/17。U10–15 每个 VCC、VIO 分别就近接 100 nF |
| M1、M2 各自产生 3.3 V | A33 和 B33 保持分开。3.3 V 外部负载包含在前述等效 5 V 分配中 | J5.1 取自 A33，C18 就地去耦。U5 从 RT5 产生 HOST33，C14/15 各 1 µF |

J1.2、J2.2 均为 GND。TP5 对 TP6 观察 CTRL12，TP1、TP2 可对 TP6 做直流检查，高频纹波须取相应电容的本地地端。In1.Cu、In4.Cu 是整板 GND，In2.Cu 分 SOM12 和 CTRL12，In3.Cu 分 AUX5 和 RT5，外层布信号。所有支路共地，不提供电隔离。回流分布和压降尚未测量，机内功率回路不得通过 CAN 参考线或 USB 屏蔽层。

两个 [TRACO TSR 2-2450](https://www.tracopower.com/products/tsr2.pdf) 各 5 V / 2 A。按 88% 效率假设，降压器输入需求为 14.75 / 0.88 = 16.76 W。[U6 TPS22810DBVR](https://www.ti.com/lit/ds/symlink/tps22810.pdf) 按 115 mΩ 计算，解 I(12 − 0.115I) = 16.76 的较小根，J2 约 1.416 A，开关约 0.231 W。加上 J1，主板分配为 **52.99 W，4.42 A**。未计外部风扇、集线器、电池到 12 V 的损耗及执行器。J1 3 A 为预算，不能据此断言核心板消耗 36 W 或接口可长期供给 3 A。

飞凌给出 CARRIER_BOARD_EN 为 3.3 V、10 kΩ 上拉。R13 在模块拔出时保持关断。R14 47 kΩ 将 U5 的 enable 与 U6 的使能隔开，避免 U5 尚无 RT5 时过重加载。即使 IO_EN 按短到地估算，TP7 约 2.51 V，高于 U6 1.3 V 的最高开启阈值。仍须用实际板复核弱上拉、电源斜率及掉电顺序。U6 的 QOD 悬空，没有快速放电保证。数据表 12 V、10 nF 的典型 10–90% 上升时间 2.085 ms，C3/C4 合计标称 20 µF 对应约 92 mA 理想斜坡充电分量。实机还有降压器启动、C21、直流偏压与输入接入浪涌。外部 12 V 必须独立限流、熔断、过压及反接保护。F1 仅为 USB 支路 PTC。U6 不能替代电机停机或上游保护。

### 结构与散热试验

[飞凌机械图与硬件手册](https://docs.forlinx.net/rockchip/ok3588-c/OK3588-C_User_Hardware_Manual.html)给出 68 × 50 mm、四角 M2、孔距 64 × 46 mm。[产品规格](https://www.forlinx.com/product/157.html)给出 4 × 100 针、0.4 mm、配合高 1.5 mm。H5–H8 的 X 为 13.5 / 59.5，Y 为 31 / 95 mm。C1/C2 和 C30 已移出模块投影。请飞凌确认 ELF 的 SOCKET_100PIN_0.4MM_F 对应的制造商料号、原配公母座、单针降额和实际堆叠。J3 沿用 ELF P8 的孔中心与 9.39 mm 板边基准，候选 [Amphenol GSB311131HR](https://www.amphenol-cs.com/product/gsb311131hr.html) 须对照[插座图纸](https://cdn.amphenol-cs.com/media/wysiwyg/files/drawing/gsb3111xxxhr.pdf)确认屏蔽脚、插合面和板边伸出。

散热拟用飞凌参考 38 × 38 × 23 mm 散热器、绝缘导热垫及独立框架承力，配 [NF-A4x10 FLX](https://www.noctua.at/en/products/nf-a4x10-flx/specifications) 外供 12 V 风扇。尚未核实压缩量、支架和风阻。以 40 °C 环境、80 °C 内部设计目标估算，10 W 热源所需总热阻 ≤4 K/W，若为 36 W 则 ≤1.11 K/W。不能按风扇自由风量宣称达标。按 U6 参考板 182 K/W 得 82 °C 估算结温。样机应在封闭舱内记录进风、SOM、U1/U2、U6 和连接器温升与 CPU 降频，覆盖冷启动、持续负载和失风。外壳温度和结温须分别记录。

## 主机与外设

- **串口**。飞凌 P4.21/23 为 GPIO3_D5/D4、UART9_M2、3.3 V。1.8 V UART6_M1 在 P2.69/73。P4.21 → U3 → M1 D7，M1 D8 → U4 → P4.23。U3/U4 用 [SN74LVC1T45](https://www.ti.com/lit/ds/symlink/sn74lvc1t45.pdf)。R3 已删除，R4 接 [U5 的受控 3.3 V](https://www.ti.com/lit/ds/symlink/tlv755p.pdf)，R5 下拉。核对原 ELF P26.8/10、实际核心板版本、设备树和 TP11 后才能判断电气兼容。J4 是四针 XH，分别为 P2.7 TX、P2.9 RX、空位、GND。调试接收器必须兼容 3.3 V。
- **启动**。飞凌手册第 6 节指出原厂镜像可能等待 PCIe3 外部参考时钟。本板没有该时钟。用原 ELF 备份和准备已禁用相关 PCIe3 控制器的系统，核查 UART9_M2 与 USB30_2 复用，保留 UART2 调试记录。没有实机启动记录，不能假定现有镜像直接可用。
- **实时链路**。按 [PJRC 串口映射](https://www.pjrc.com/teensy/td_uart.html)，A.D17 → B.D7，B.D8 → A.D16。A.D5 发同步，B.D5 采样，双方 D6 发观察脉冲。[通信内核与验证](T1_REALTIME.md)覆盖 CRC、序号、已知会话、回复掩码、超时和锁存。M7 模拟器完成 400 周期，主机加速仿真完成 144 万周期。主机按实际节拍跑的 4000 周期出现 17 次超时。三者均未验证实物通信。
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

每个电机口均为 1 L、2 H、3 信号参考，没有电机供电。J4 改为四针以区别三针 CAN。远端终端、共模与线束回路待实测。1 Mbit/s 经典帧，最大 5 个节点 × 2 帧 × 180 位预算 × 400 Hz = 72%，不包含额外诊断、重试和仲裁延迟。400 Hz 是目标。

## 询价叠层与检查结果

指定[嘉立创 JLC06161H-3313](https://jlcpcb.com/impedance)，外层 1 oz，内层 0.5 oz。外层至地参考名义 99.4 µm，两个芯板各 550 µm，中央 108.8 µm。按 [TI 微带初估公式](https://www.ti.com.cn/content/dam/videos/external-videos/en-us/4/3816841626001/6087491555001.mp4/subassets/usb_layout_basics.pdf)取 Dk 4.2、铜 35 µm、线宽 160 µm、间距 240 µm 得 90.56 Ω。Dk 为假设，弯折补偿、连接器、过孔与扇出段并非恒定间距。请厂商给出成品介质、阻焊及蚀刻补偿后的 **90 Ω ±10%** 差分计算与阻抗条 TDR 报告。任何改宽、改距或换叠层均须重查 0.4 mm 连接器逃线、铜间距、回流和等长。

cam.json 已核对 11 张图层功能、毫米制式、结束标记和 467 个孔的坐标、孔径及电镀类别。Gerber 包内包含 F.Paste 和顶层丝印，没有底面贴装。检查不覆盖光绘图像逐像素等价、焊接能力或板厂 DFM。

## 可复核范围与复现

- 来源为 [ELF 硬件记录](https://github.com/vectie/moonwatt/blob/main/docs/ELF_HARDWARE_REBUILD.md) 的载板。P1–P4 对应原座中心整体平移 X −110.001105、Y −45.503600 mm。保留原旋转、400 个触点与 16 个机械固定焊盘。P8 孔位用于 J3，原 2.3 × 2.4 mm 长圆孔改为 2.4 mm 圆孔，待确认实际卡脚。其余布线由本项目生成。闭源模块只在板端验证。
- 123 个封装，867 个焊盘或孔位，457 个已接焊盘，81 个网络，810 段走线，244 个过孔。设计检查采用 0.15 mm 最小间距和线宽、0.5 / 0.25 mm 过孔。KiCad 10.0.9 对工作副本重铺铜，ERC、DRC、未连接与原理图一致性均为零报告项。报告保留工具默认忽略项。符号按无源端口建模，检查不覆盖实际输出冲突、模块朝向、材料或外部信号电压。
- MoonBit 重新读取保存的 PCB。每个有效网从首个焊盘逐个走到其他焊盘，共 376 条连接检查。每个网一个连通分量，未检出跨网短接。下载包和铜层记录绑定同一份已重铺铜的文件。仓库原始 PCB 保存区界，直接在编辑器打开时先重铺铜。
- 仓库根目录运行下列命令。第一个命令生成原始设计。第二个命令使用 PATH 内的 KiCad 10 和 zip，只对新建的工作副本做独立检查、重铺铜和出图，再回读和打包。常规浏览只需已提交数据。

```sh
moon run cmd/t1_export --target native -- public/t1
moon run scripts/review-t1.mbtx
moon test t1 t1/rt cmd/t1_export --target native
moon test --target js
npm run build
```

**打样前**取得 P1–P4 配对料和 J3 尺寸签核，复查散热固定和叠层，核对阻抗、贴片方向、钢网及电源保护。**首件验收**先在无驱动器的限流台架留存 TP3、TP7、TP5、TP1、TP2、TP11 的同步启动和关断记录，检查失电反灌、满载温升、主机启动、误码和失联。重新评估整机质量、线束和续航之后再进入动力系统集成。
