# T1 Compute Rev N · FPGA 核心电源低频阻尼

[对比 B–N](http://127.0.0.1:4327/?source=t1&view=compare&rev=N) · [虚拟示波器](http://127.0.0.1:4327/?source=t1&view=scope&rev=N) · [背面阻尼支路](http://127.0.0.1:4327/?source=t1&view=layout&rev=N&ref=RDM0&net=DAMP0) · [KiCad 评审包](../public/t1-n/T1-N.review.zip) · [候选 BOM](../public/t1-n/T1-N.bom.csv) · [42 组搜索](../public/t1-n/T1-N.search.json) · [重铺后的复核与敏感性数据](../public/t1-n/T1-N.compare.json)

**工程评审候选，HOLD。** 在 U22 焊球板侧，默认 FP10 模型的 100–500 kHz 峰值降至 18.766 mΩ。仍有 282 kHz 局部峰，比两端较高值高 3.070 mΩ。32 个开关相位的最大跌落为 19.080 mV。以上为 MoonBit 仿真，实际元件、负载和反馈环路尚未测量。[Rev M](T1_REV_M.md) 保留独立的文件和模型。

## 电压与阻抗

沿用 M 的工作点。输入 5 V，连续 PWM 1.5 MHz，U22 的 1 V VCCINT / VCCBRAM 共轨承受 0.4 → 1.4 → 0.4 A，边沿 50 ns。1.4 A 是压力测试，未更改 1 A 设计预算或其他电源的额定值。预运行 30 µs，2–6 µs 取轻载均值，6 µs 加载，24 µs 卸载，36 µs 结束。跌落和上冲相对各自的轻载均值，纹波为 20–24 µs 峰峰值。

| 同步对照，初始相位 0° | M | N |
|---|---:|---:|
| 轻载均值 | 993.021 mV | 993.021 mV |
| 负载区间最低值 | 971.755 mV | 974.196 mV |
| 加载跌落 | 21.266 mV | 18.825 mV |
| 卸载上冲 | 4.587 mV | 1.729 mV |
| 重载纹波 | 1.333 mV | 1.077 mV |
| 源峰值电流 | 1.751 A | 1.708 A |
| 270 kHz | 21.691 mΩ | 18.730 mΩ |
| 100–500 kHz 最大值，1 kHz 步进 | 21.714 mΩ @ 279 kHz | 18.766 mΩ @ 282 kHz |
| 1–5 MHz 最大值，5 kHz 步进 | 7.962 mΩ | 6.719 mΩ |
| 2.37 MHz | 2.312 mΩ | 2.432 mΩ |
| 平均模型交越频率 / 相位裕量 | 294.4 kHz / 61.65° | 293.3 kHz / 64.91° |

**两个预算要分开看。** 20 mV 瞬态预算针对 1 A 阶跃，因此交流目标为 20 mΩ。若用绝对 1.000 V 作基准，N 的最低值低 25.804 mV，尚未满足 0.980 V 下限。阻抗预算不能代替瞬态测试。100 MHz 对数图用于全局定位，精读低频峰应使用线性细扫。高频曲线未包含封装和芯片内部的网络。

## 硬件改动

- 保留 122 × 113 × 1.6 mm 六层 JLC06161H-3313、FET3588-C、双 G474、ESP32-S3、Artix-7、接口和 497 个 0.20 / 0.45 mm 通孔的位置。信号换层仍为 38，U23 散热孔 9 个，U22 盘中孔 0。所有数字信号、434.132 mm CAN、FB0、SW0 和 FP10 供电走线按 M 的原始线段复用。
- 背面 CFB0 移到 (75.70, 26.45) mm，供电端仍落在原铜线上。回流经 CFB0.2 → DAMP0 → RDM0.2 → RDM0.1 → 原地孔 (75.60, 27.00) mm。RDM0 位于 (75.30, 27.60) mm，仅串在这颗电容的回路中，FPGA 直流负载不经过它。新增 DAMP0 0.30 mm，原接地短线缩短 0.08 mm。按含焊盘内端点的线段计，总长 2807.19 → 2807.41 mm，电源分类 200.83 → 201.13 mm。原参考面覆盖筛查仍有 60.18 mm 待复核。
- 保留 U30 TLV62569PDDCR、LP0 1 µH 和 RP00 / RP01 20 kΩ / 30 kΩ。跨 RP00 的 CFF0 由 47 改为 100 pF。归一化反馈增益为 (1+s·20 kΩ·CFF0)/(1+s·12 kΩ·CFF0)，零极点约 79.58 / 132.63 kHz。交流、BDF2 瞬态使用同一组元件和源模型，参考 M 始终用 47 pF。沿用 M 的 12 mΩ、800 ns 源响应及电感电流斜率限制。转换器内部补偿、采样延时、轻载切换和限流仍未辨识。
- 253 个封装。KiCad 10 按工程当前规则检查，ERC、DRC、未连和原理图一致性问题均为零。忽略项见 erc.json、drc.json。MoonBit 读回重铺后的 123 个连通网络、712 条路径、11 个填充区，以及 U23 的 16 个阻焊和 16 个钢网开窗。评审包内含重铺后的 PCB，单独生成的 PCB 需重铺。连接器、阻抗和制程待验项继续保留。

## 元件取值与不确定性

| 位置 | 候选器件 | 单件标称值 | 默认有效值 | Reduced C | 偏压参考工况 |
|---|---|---:|---:|---:|---:|
| CP01、CFB0 | [CL21A106KAYNNNE](https://media.digikey.com/pdf/Data%20Sheets/Samsung%20PDFs/CL21A106KAYNNNE_Char.pdf) | 10 µF | 8.5 | 7.5 | 9.5 |
| CF00–04 | [CL05A475KP5NRNC](https://media.digikey.com/pdf/Data%20Sheets/Samsung%20PDFs/CL05A475KP5NRNC_Char.pdf) | 4.7 µF | 3.6 | 3.2 | 4.0 |
| CF05 | [CL05A225KP5NSNC](https://media.digikey.com/pdf/Data%20Sheets/Samsung%20PDFs/CL05A225KP5NSNC_Char.pdf) | 2.2 µF | 1.7 | 1.5 | 1.9 |
| CF06 | [CL05A105KA5NNNC](https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL05A105KA5NNNC/10478942) | 1 µF | 0.8 | 0.65 | 0.9 |
| 合计，µF | 9 颗 | 46.7 | 37.5 | 33.15 | 41.8 |

前三个型号的特性曲线分别给出直流偏压、交流幅度的影响。1 kHz 测试电平与实际微小纹波不同，缺少偏压、频率、温度和幅度联合数据。表中三组有效值均为估计，CF06 仅按标称规格估算。按表中顺序假设 MLCC 的 ESR 为 4 / 7 / 14 / 20 mΩ，ESL 为 0.7 / 0.4 / 0.4 / 0.4 nH。各支路另计平面、过孔和引线。[TI 数据手册 §8.2.2](https://www.ti.com/lit/ds/symlink/tlv62569.pdf) 在 1 V 档列出 1 µH、2 × 22 µF 的方案。本板的电容分散在平面两端，CP01 仅 10 µF，稳定性需另验。

[CFF0](https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H101JA01D/3693829) 使用 C0G 100 pF。[RDM0](https://www.digikey.co.uk/en/products/detail/vishay-dale/WFCP0402R0330FE66/15908497) 候选为 0402、33 mΩ、1%。模型中固定电阻与假设的 0.35 nH 独立于电容 ESR、ESL 倍率。默认 36 µs 窗内支路电流峰值 152.23 mA、有效值 30.14 mA，电阻平均损耗约 0.030 mW。这个窗口无法评估上电浪涌或长期温升。

## 筛选和复核

用 M 的平面模型、N 的实际支路几何，遍历 0 / 10 / 22 / 33 / 47 / 68 mΩ 与 47 / 56 / 68 / 82 / 100 / 120 / 150 pF。每组在默认和低有效电容下各算 8 个开关相位，合计 672 次瞬态。两工况均需单交越、模型裕量至少 60°、1–5 MHz 最大值不超过 8 mΩ，最差跌落低于 20 mV、上冲和纹波不超过 4.587 / 1.333 mV。默认工况还要求 5 kHz–10 MHz 每 5 kHz 采样均不超过 20 mΩ。6 组入围，按较低容量的全频段最大阻抗取最小，选出 33 mΩ 与 100 pF。只对入选版重铺并复核。

| 重铺后，每列各取 32 个均匀相位的最大值 | 跌落 | 跌落相位 | 上冲 | 纹波 |
|---|---:|---:|---:|---:|
| M | 21.797 mV | 135° | 5.315 mV | 1.333 mV |
| N | 19.080 mV | 90° | 2.267 mV | 1.078 mV |
| N · Reduced C | 19.866 mV | 135° | 3.761 mV | 1.177 mV |

- Reduced C 在 270 kHz 为 19.988 mΩ，307 kHz 仍达 20.359 mΩ。只看 270 kHz 会漏掉超标点。32 个相位也不能证明相位连续变化时的全局上界。
- 0° 时短接 RDM0 但保留封装寄生，峰值回升至 19.494 mΩ，跌落 19.380 mV，纹波反而降至 0.981 mV。M 单改 100 pF 的峰值达到 22.409 mΩ。N 换回 47 pF 可压平局部峰，但默认跌落升至 19.918 mV，低容量下相位扫描超限。两版有效容量和损耗假设不同，不能将全部改善归因于 RDM0。
- legacy-caps 试验保留 N 的焊盘、走线、标称容量、RDM0 和 CFF0，按旧模型对相同标称值套用有效容量和 ESR。有效容量变为 31.25 µF，跌落 19.177 mV、上冲 3.829 mV、纹波 1.445 mV，峰值 21.117 mΩ。选料与实测容值直接影响结论，尤其是纹波能否优于 M。
- 将 N 有效容量乘 0.75，跌落达到 20.226 mV。Combined stress 还叠加 20 ns、180°、1600 ns 源响应、0.5 倍 ESR 和 1.5 倍 ESL、孔电感、平面 R/L，跌落 28.373 mV、上冲 9.353 mV。该组合用于暴露敏感项。默认步长约 1.667 ns，步长减半、减为四分之一后跌落变化均小于 0.002 mV。

## 操作与实测

1. 进入 Scope，实线 N、虚线 M。1.4 A step 和 release 在同一激励下分别定位 6 µs 和 24 µs。Reduced C、RDM0 short、Combined stress 会重置编辑。展开参数可换 CFF0、RDM0 和各支路有效电容，点 Run M + N。负载、开关相位和公共寄生倍率对两版同时生效。
2. Impedance 默认 100–500 kHz，滑块每格 1 kHz，可跳到 270 kHz 和两版峰值。Full spectrum 切回 1 kHz–100 MHz 对数图。Waveforms 中可选 CFB0 current 与 RDM0 drop。后者为电阻性压降，M 直连地，曲线为零。Waveform CSV 导出同一时轴的两版仿真。
3. 样板先核实分压精度、CP01 环路、实际有效容量、阻尼电阻焊接及 LP0 饱和和温升。用短回路差分测量比较 CP01 和 U22 附近 CF04 两端，记录负载电流、真实 PWM 相位、轻载均值、绝对最低电压和纹波。测 CFB0 时其负端是 DAMP0，不能用接地夹把 RDM0 短掉。分别测量 100–500 kHz、1–5 MHz 阻抗与转换器环路响应，复核不同温度和工作模式。测得数据后重新拟合再判定放行。

```sh
mkdir -p public/t1-n
moon run cmd/t1_export --target native -- --rev-n public/t1-n
moon run cmd/t1_export --target native --release -- --search-n public/t1-n
moon run scripts/review-t1.mbtx -- --rev-n
```
