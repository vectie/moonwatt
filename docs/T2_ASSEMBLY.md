# T2 Rev D 装配与选型

**HOLD。** 本次沿用原有六层 CAD、贴片坐标、物料清单和装配标记。候选清单只能用于询证与复核。库存、价格、贴装厂料号和实物性能均未确认。

在 [装配评审](../public/review.html#assembly) 中点击位号可定位到板上元件。MoonWatt 的 Parts & placement 可按位号、网络、原料号或候选料号搜索。例如选择 Fit checks 后输入 `SOM12`，只显示 C209。点 Locate LM1 会选中 LM1 的 1 号焊盘。

## 607 个位号如何核对

| 原始状态 | 位号数 | 本轮处理 |
|---|---:|---|
| FIT | 174 | 其中 82 处原料号为 TBD，均有待审候选 |
| HOLD | 382 | 其中 270 处只有阻容规格或复核描述，均有待审候选。其余 112 处沿用原条目 |
| DNP | 5 | 排除 R32、R35、CM1、LM1、CM2，后三个带有 TBD |
| BARE | 46 | PCB 特征，不生成采购行 |

[逐位号 CSV](../public/t2-d/T2.sourcing.csv) 保留全部位置和原始信息。[按料号归并的 CSV](../public/t2-d/T2.candidates.csv) 只含上述 352 个位号，共 56 种候选，每行有来源和对应位号。数量按单板计算，未加损耗。没有候选的原始条目不能自动判为合格。

[选型逻辑](../compiler/assembly.mbt) 按原值、焊盘尺寸、间距、封装、网络和装配状态筛选[候选目录](../compiler/sourcing_catalog.mbt)。只覆盖当前设计采用的封装与别名。原封装名称中的 R_ 前缀不代表电阻。以下器件需优先复核。

## 射频开路

| 网络 | 焊盘和中心坐标，单位 mm |
|---|---|
| RF_IN | U23:1 LNA_IN (106.70, 19.80) → CM1:1 (105.40, 18.20) 所在网络 → LM1:1 (103.30, 18.00) |
| RF_OUT | LM1:2 (104.30, 18.00) → CM2:2 (102.20, 17.80) 所在网络 → J6:1 (102.20, 14.05) |

CM1、CM2 是并到地的预留电容，LM1 串联在两段网络之间。三者当前都标 DNP。即使两段铜线各自连通，也没有设计中的串联通路。LE1 从 LOGIC33 接到 RF33，属于电源支路。检查器针对该拓扑做静态装配审查，缺少关键焊盘或网络时返回未知，装齐器件仍需确认阻抗和辐射表现。

先核对 J6 与 U.FL-R-SMT-1(10) 的推荐焊盘、插拔空间、参考地和叠层，再按[乐鑫 ESP32-S3 设计指南](https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32s3/schematic-checklist.html)验证匹配网络和天线。保留 LM1 待调谐，未擅自指定短接或电感值。U23 的 40 MHz 晶体 Y3 候选标称负载 10 pF。CX1、CX2 各 12 pF，串联等效 6 pF，约需 4 pF 杂散电容。实际杂散、频偏和起振裕量待测。YA、YB、YF 的有源时钟还需核对使能、输出电平和时序。

## 电源与装配空间

- LE1 仍需复核来源。[村田电感表第 3 页](https://www.murata.com/-/media/webrenewal/tool/library/common-pdf/static-model/component-list-ind-s-2506.ashx?cvid=20250805040459000000&la=en-gb#page=3) 给 LQG15HS2N0S02 的直流电阻上限为 90 mΩ，[DigiKey 的 LQG15HS2N0S02D 条目](https://www.digikey.com/en/products/detail/murata-electronics/LQG15HS2N0S02D/1795312) 列出 100 mΩ。候选表保留所链接经销商的较高值，定料前按完整订货型号和当前规格书确认，不能据此证明供电裕量。
- C209 跨 SOM12 和 GND。25 V、22 µF 的 [GRM21BR61E226ME44L](https://www.digikey.com/en/products/detail/murata-electronics/GRM21BR61E226ME44L/4905535) 最大厚度 1.45 mm，相对背面预留 0.95 mm 超出 0.50 mm。应复核机械空间或换封装。不得与 10 V 的同容量候选合并。
- 另有 9 个 22 µF 和 4 个 47 µF 的低高度 0805 候选。[CL21A226KPCLRNC](https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL21A226KPCLRNC/5961270) 和 [CL21A476MQCLRNC](https://media.digikey.com/pdf/Data%20Sheets/Samsung%20PDFs/CL21A476MQCLRNC_Spec.pdf) 厚度上限达到 0.95 mm。没有预留贴装余量。高度筛查仅覆盖目录中明确列出的四个大容量 0805 型号，实际偏压容量、温度、纹波和间隙仍待核实。
- R356 和 R358 分别位于 PCIe 发送差分对两侧，设计值为 100 nF，原焊盘库名为 0402R。保留电容候选，核对焊盘与链路参数。

## 三路反馈必须成对复核

| 电源 | 上臂 / 下臂 | 原值 kΩ | 候选 kΩ | 标称 V | 静态计算 V |
|---|---|---:|---:|---:|---:|
| FP18 | RP10 / RP11 | 60 / 30 | 36 / 18 | 1.8 | 1.7617–1.8385 |
| FP33 | RP20 / RP21 | 135 / 30 | 162 / 36 | 3.3 | 3.2287–3.3715 |
| LOGIC33 | RP30 / RP31 | 135 / 30 | 162 / 36 | 3.3 | 3.2287–3.3715 |

依据 [TI TLV62569P 数据手册 §6.5、§8.2.2.2](https://www.ti.com/lit/ds/symlink/tlv62569.pdf)，按 VOUT = VFB × (1 + R上 / R下) 和 0.588–0.612 V 的反馈范围，两个 0.1% 电阻取反向公差极值。检查器校验 U31–33 的反馈引脚、上臂到电源、下臂到地、原阻值与两端封装，按整数交叉乘积匹配原比例。任一条件不满足就不推荐这组替换。

改变绝对阻值会改变反馈电流和节点阻抗。计算没有计入偏置电流、负载阶跃、纹波、布局噪声和环路响应。FP10 沿用原设计，U30、RP02 的时序 HOLD 仍待处理。

复算步骤见[多目标评审](MULTI_OBJECTIVE.md)。只有在核对厂家焊盘和规格、评审变更、重新检查几何与电气并取得样机证据后，才能另行决定是否更新原始 BOM。
