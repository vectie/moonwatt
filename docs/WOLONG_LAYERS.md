# T2 改版附加核对 · HOLD

[主审查](WOLONG_BOARD_REVIEW.md) · [504 条通道](WOLONG_ROUTES.md) · [复算脚本](../scripts/wolong-layers.mbtx)

在 MoonWatt 根目录运行 `moon run scripts/wolong-layers.mbtx`。各版本分别使用自己的布局和端点数据。

按 compare.json 中 42 组端点路径统计，逐个核对过孔坐标是否见于布局。按路径顺序压缩相邻重复的铜层名。层序包含跨串联件的各段，不推断相邻两个层名之间一定存在过孔。孔数差是通道统计，含共享通道，不能当作可删除的物理过孔数。

## t1-u/T1-U

42 组通道中，21 组过孔数不同，孔数差绝对值之和为 43。另有 4 组过孔数相同但铜层顺序不同。合计 25 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|
| HDMI_TX_D0 + HDMI_TX0 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D3 + HDMI_TX3 | 4/4 | F.Cu → In3.Cu → B.Cu → In2.Cu → B.Cu | F.Cu → In3.Cu → B.Cu → In3.Cu → B.Cu |
| PCIE20_1_RX + S_PCIE_RX | 2/2 | F.Cu → In3.Cu → B.Cu | F.Cu → In2.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_D1 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 4.6122 mm。
- 焊盘外包框内，CAM1_MCLK 过孔 (10.48, 82.8) 与 D1_N 过孔 (11.28, 82.88) 中心距 0.804 mm。
- 时钟过孔铜环外缘至背面 D1_P 走线铜边的最小标称间距为 0.1325 mm，不含制造公差。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 7.3918 mm，跨 2 个过孔。

## t2-d/T2

42 组通道中，21 组过孔数不同，孔数差绝对值之和为 43。另有 4 组过孔数相同但铜层顺序不同。合计 25 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|
| HDMI_TX_D0 + HDMI_TX0 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D3 + HDMI_TX3 | 4/4 | F.Cu → In3.Cu → B.Cu → In2.Cu → B.Cu | F.Cu → In3.Cu → B.Cu → In3.Cu → B.Cu |
| PCIE20_1_RX + S_PCIE_RX | 2/2 | F.Cu → In3.Cu → B.Cu | F.Cu → In2.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_D1 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 4.6122 mm。
- 焊盘外包框内，CAM1_MCLK 过孔 (10.48, 82.8) 与 D1_N 过孔 (11.28, 82.88) 中心距 0.804 mm。
- 时钟过孔铜环外缘至背面 D1_P 走线铜边的最小标称间距为 0.1325 mm，不含制造公差。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 7.1897 mm，跨 2 个过孔。

## t2-e/T2

42 组通道中，20 组过孔数不同，孔数差绝对值之和为 42。另有 4 组过孔数相同但铜层顺序不同。合计 24 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|
| HDMI_TX_D0 + HDMI_TX0 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D3 + HDMI_TX3 | 4/4 | F.Cu → In3.Cu → B.Cu → In2.Cu → B.Cu | F.Cu → In3.Cu → B.Cu → In3.Cu → B.Cu |
| PCIE20_1_RX + S_PCIE_RX | 2/2 | F.Cu → In3.Cu → B.Cu | F.Cu → In2.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_D1 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-f/T2

42 组通道中，18 组过孔数不同，孔数差绝对值之和为 39。另有 4 组过孔数相同但铜层顺序不同。合计 22 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|
| HDMI_TX_D0 + HDMI_TX0 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D3 + HDMI_TX3 | 4/4 | F.Cu → In3.Cu → B.Cu → In2.Cu → B.Cu | F.Cu → In3.Cu → B.Cu → In3.Cu → B.Cu |
| PCIE20_1_RX + S_PCIE_RX | 2/2 | F.Cu → In3.Cu → B.Cu | F.Cu → In2.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_D1 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-g/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 13 组过孔数相同但铜层顺序不同。合计 13 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|
| HOST0 | 5/5 | F.Cu → B.Cu → In3.Cu → B.Cu → F.Cu → B.Cu | F.Cu → In2.Cu → F.Cu → B.Cu → F.Cu → B.Cu |
| DP_TX_AUX + TYPEC0_AUX | 4/4 | F.Cu → In2.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → In2.Cu → F.Cu → B.Cu |
| ETH1_TRX2 | 5/5 | F.Cu → B.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D0 + HDMI_TX0 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D1 + HDMI_TX1 | 5/5 | F.Cu → B.Cu → F.Cu → In2.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D2 + HDMI_TX2 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| HDMI_TX_D3 + HDMI_TX3 | 5/5 | F.Cu → B.Cu → In3.Cu → B.Cu → In3.Cu → B.Cu | F.Cu → In2.Cu → F.Cu → B.Cu → In3.Cu → B.Cu |
| USB2_OTG0_D + TYPEC0_OTG · A | 6/6 | F.Cu → B.Cu → F.Cu → In2.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu → In3.Cu → B.Cu → F.Cu → B.Cu |
| USB2_OTG0_D + TYPEC0_OTG · B | 6/6 | F.Cu → B.Cu → F.Cu → In2.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu → In3.Cu → B.Cu → F.Cu → B.Cu |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | 4/4 | F.Cu → In2.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu → F.Cu → B.Cu |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | 4/4 | F.Cu → B.Cu → F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu → F.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_D1 | 3/3 | F.Cu → B.Cu → F.Cu → B.Cu | F.Cu → B.Cu → In3.Cu → B.Cu |
| MIPI_DPHY_CSI2_RX_CLK | 3/3 | F.Cu → B.Cu → In3.Cu → B.Cu | F.Cu → B.Cu → F.Cu → B.Cu |

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-h/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-i/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-j/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-k/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-l/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-m/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## t2-n/T2

42 组通道中，0 组过孔数不同，孔数差绝对值之和为 0。另有 0 组过孔数相同但铜层顺序不同。合计 0 组应先复核换层。

| 同孔数但层序不同 | 孔数 A/B | A 腿铜层 | B 腿铜层 |
|---|---:|---|---|

- X202 1 脚没有分配网络，4 脚与 C256 的供电脚中心相距 1.6 mm。
- X202 焊盘外包框内有 0 个 MIPI 过孔，0 个时钟过孔。
- 按已归档的 VCC1V8_CAM 连续走线记录，从 X202:4 盘内起点至 C256:2 盘内终点，平面线段累计 1.6 mm，跨 0 个过孔。

## 下一版的验证顺序

1. 按 1.8 V 电源域筛选 24 MHz 有源时钟，先核对 1 脚定义，再核对封装、高度和 J37 接收端时序。例如 [SiT8008B 第 2 页](https://www.sitime.com/datasheet/sit8008#page=2) 对 1 脚悬空要求选择 NC 选项，并要求至少 0.1 µF 旁路。该系列仅供选型参考，尚未确认订货号和焊盘兼容性。
2. 将 X202、旁路电容及接地回路作为一个局部布局对象，优先比较同面就近旁路和 DSI D1 避让。对照 CAM1_MCLK 总长、换层、参考面与串扰，保留 D 版作基线。
3. 对过孔数不等的通道先尝试减少多孔侧绕行。对同孔数但层序不同的通道，按实际叠层逐段核对电气长度、参考面和残桩，不能为了对称增加过孔。

## 解释边界

焊盘外包框不代表封装本体或厂商禁布区。旁路走线长度不计孔深、铜面分流和地回路。孔数和层序一致也不能证明传播延迟、回流或阻抗合格。本脚本只读取归档数据，未做实测或场求解。
