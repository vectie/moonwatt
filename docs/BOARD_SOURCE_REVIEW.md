# PRX100-D 与 S3-N16R8 实物走线复核

两板均只有一张可匹配的正面照。**尚无可对应实物版本的制板工程或 Gerber 与钻孔组合。** 本次能核实的是部分外观、原理图端点和历史 FPGA 配置。实际铜长、阻抗、钻孔、层间连接、地平面、背面及内层仍未知。不要将这些 SVG 交给工厂制板。

## 在 MoonWatt 中复核

1. 打开 [S3](http://127.0.0.1:4327/?view=layout&source=s3&traces=1) 或 [PRX100-D](http://127.0.0.1:4327/?view=layout&source=prx100&traces=1)。也可在 **Net map** 或 **PCB layout** 中打开 **Photo traces**。在 **Copper** 和 **Circuit** 的证据面板也可进入照片视图。
2. 在 **Original front photo** 选择原始 JPEG，点击 **Match original JPEG**。两张照片都是 1279 × 1706。应用检查完整文件的 SHA-256，PRX 自动逆时针转 90°。图像只在当前会话中显示。导出的 SVG 包含像素标记、来源摘要和可见证据类别，不嵌入照片。
3. **Verified** 表示照片可见的器件位置、可读丝印或相应图纸中的引脚分配，范围见选中项说明。**Inferred** 控制类比引脚、轮廓和手工描出的可疑线段。**Unknown** 标出中断处及可能的过孔。相邻平行线用走向示意，不能由此推算线数、线宽或网络。精确配准只针对原始照片的像素坐标，器件边框和排针中心有选点误差。
4. 点击一个端点，然后切换视图。**Isolate net** 隐去未分配的照片线段。关闭 **Photo traces** 返回完整逻辑模型。原理图连线、比较板和照片片段均不进入铜层求解器。

## Artix-7 PRX100-D

正面中央可读作 `PRX100-DDR_V1.2`。DDR3 位置、HDMI、两个 USB-B、四个 USB-A、六位数码管、双排扩展口与 [FII 的 DDR 板](https://fraserinnovations.com/product/risc-v-board-artix-100t-xc7a100t-fii-prx100-d-xilinx-risc-v-fpga-board-riscv-sopc-ai-xilinx-artix-7/)及 [V1.2 指南](https://ica123.com/wp-content/uploads/2021/02/v1.2_PRX100-D%E5%BC%80%E5%8F%91%E6%9D%BF%E7%A1%AC%E4%BB%B6%E5%8F%82%E8%80%83%E6%8C%87%E5%8D%97_2021.pdf)一致。已排除 SRAM 版。板上丝印、手册版本、图框版本及 PDF 文件名分别记录。

本机 2021-07-05 原理图为主图。[公开的 2020-05-15 PDF](https://github.com/wheregoforyou/fii-prx100t/blob/9b8eeac90abe18bd5615ab0b31dc1b1ece72f3b5/docs/schematic/FII_PRX100T_DDR_V1.1_SCH_2020_0515.pdf) 文件名含 V1.1，两份图框均标 DDRV1.0。逐项比较 Altium 书签，两份各有 3,424 个端点，3,415 个端点同名同网。该计数不代表 99.7% 的物理走线已验证。

| 端点 | 2020 图 | 2021 图 | 需要核对的实物差异 |
|---|---|---|---|
| U9:1、C33:2 | AVCC3V3 | NetC33_2 | 与 FB1:1 的连接未知，保留独立节点 |
| Q19:2 | NetQ19_2 | VCC3V3 | 核对封装方向和 3V3 所在脚 |
| Q19:3 | VCC3V3 | NetQ19_3 | 与上项一起核对 |
| R15:1 | NetQ19_2 | NetQ19_3 | 追到 Q19 的脚号有变 |
| U7:T20、U3:K1、R20:2、R149:2 | PL_DDR_DOT0 | PL_DDR_ODT0 | 四个端点相同，仅网名变化 |

在集群主机的 PRX100 工作目录找到原有 MIG 工程、XDC 和历史测试收据。MIG 的 47 个 DDR3 信号和 2021 图 U7 球位逐项相符，均能落到 U3 唯一对应球位。历史 DDR 测试有三次校准及全存储器测试记录，UART/BRAM 有 29 次事务。记录支持相应功能，无法证明每条铜线的形状、这次照片对应的序列号或当前实物状态。本轮未编程、未接入串口、未实测。

- 查 `U7:Y25` 与 `U3:E3` 的 DQ0，或 `U7:T20` 与 `U3:K1` 的 ODT。U7 和 U3 分别有 676 和 96 个逻辑球位，图中矩阵方向仅供查表。
- `U2:26 → U7:L17` 是 FPGA 接收，`U7:L18 → U2:25` 是 FPGA 发送。时钟经 R114，MENU 对应 M4。
- 指南的 36 个 J7 信号、28 个 U8 信号、8 个开关和 8 个 LED 已与原理图核对。选 `U8:6` 可经 `R197:2`、`R197:1` 查到 `U7:B24`。电阻两端保持不同网络，阻值与实装另行确认。
- 照片层记录 27 段可疑走向和 10 个可能的孔位。U7 下方、U3 下方及板背面没有可见证据。

## ESP32-S3

照片显示 S3-N16R8、WiFi+BT、板载天线与射频座、双 USB-C、两列各 22 针、RST 和 BOOT。无法由此确定 PCB 厂牌、版本、模组内部或 USB 桥型号。

- [Espressif DevKitC-1 v1.1](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s3/esp32-s3-devkitc-1/user_guide_v1.1.html) 的 [原理图](https://dl.espressif.com/dl/schematics/SCH_ESP32-S3-DevKitC-1_V1.1_20221130.pdf) 与 [PCB 图](https://dl.espressif.com/dl/schematics/PCB_ESP32-S3-DevKitC-1_V1.1_20220429.pdf) 使用 Micro-USB。只用于排针对照。
- [YD-ESP32-S3 资料目录](https://github.com/vcc-gnd/YD-ESP32-S3/tree/b4ac4d60d1845a554bbbc7c97806ccb97cf08941/5-public-YD-ESP32-S3-Hardware%20info) 中的尺寸 PcbDoc 由 MoonBit Altium 解析器核查，只有 5 个封装、0 个命名网络、0 个过孔。该目录的 V1.4 图使用 CH343P 和 GPIO48。Espressif v1.1 使用 GPIO38 驱动 RGB。实物的两种可能均未证实。
- J1、J3 是本地编号。反光遮挡左上角，TX/RX 丝印也不能单独证明 GPIO 编号。按保守标准只把 J1:15–22、J3:1、J3:11–22 共 21 项记作可读标签，其余 23 项标为推测。尤其要核对 J1:1、J1:2、J1:3 的 3V3、3V3、EN。标签不能证明导通。
- [WROOM-1 数据手册](https://documentation.espressif.com/esp32-s3-wroom-1_wroom-1u_datasheet_en.pdf)只用于候选映射。40 个边缘焊盘按照片位置以琥珀色方块显示，两个 GND 候选共享一个逻辑端点。背面的 EP 41 不投影。39 个逻辑端口均为推测。J1:21 的 5V 留在载板端，不直接连接模组。
- 点击 J3:19 和 J3:20 查看 GPIO20 / D+ 和 GPIO19 / D− 候选。两个 USB-C 的实际分工未知。GPIO35–37 可能已供八线 PSRAM 使用。照片保留 19 段走向、11 个可能的孔位，均不分配网络。

## 来源与复算

查找范围包含集群 Linux 主机的工作区、下载目录、PRX100 工作目录和挂载归档，集群 Mac 的 Vectie 卷、工作区及下载目录，以及公开的 FII、Espressif、GitHub 和立创开源项目。ECB 的 RK3588 文件、CogletESP、其他开发板的扩展底板和 FPGA 芯片内部布线结果均从本板证据中排除。要升级为可求解的铜层，需要能对应版本的原始 PCB 或逐层 Gerber、钻孔、板框及可核对的网表。两板目前均不满足此条件。

| 输入 | SHA-256 |
|---|---|
| PRX 正面 | `bc30f7a57ad667f37f3936aa235e5b9faf33b35d3211265a72aaca5591def203` |
| S3 正面 | `5f88c162bafa662c4ac4eb13b4465219ef99eaa3b155cc8149a0032d91f9cc40` |
| PRX 2021 主图 | `191f46fe65da1cb8788dd6393da1b03bed132c5dbe4d14a84dccebebe0959842` |
| PRX 2020 比对图 | `31a6f61347fbeb47c7053813420035791af91b13a06cb2036f768dc4a2b655ac` |
| MIG 项目 | `eecc151edb90937e862ced5be26868b224a350fff4c732157d9d692b7cb570c1` |
| YD 尺寸文件 | `6321af6036af76eb165f7acfc644aaf71ab4db7ee75831715062d98ad3066c35` |
| YD V1.4 比对图 | `ec1844f0e7d736b7ccca556e6cec6f1876f5ee7d661b249d0f780e4124790609` |

沿用项目的 qpdf 书签解包步骤。MoonBit 比较器读取两份 PDF 目录和 MIG 的引脚记录，校验主图与应用目录、差异清单和内存球位。将 `REVIEW` 指向本地资料目录，在仓库根目录运行以下命令。

```sh
qpdf --json --json-key=outlines "$REVIEW/PRX100-DDR-2021.pdf" > /tmp/prx-primary.json
qpdf --json --json-key=outlines "$REVIEW/references/PRX100-DDR-2020.pdf" > /tmp/prx-other.json
moon run scripts/check-prx-revisions.mbtx -- /tmp/prx-primary.json /tmp/prx-other.json "$REVIEW/mig-project.prj"
MOONWATT_YD_SIZE="$REVIEW/references/YD-size-only.PcbDoc" moon test --target js
```
