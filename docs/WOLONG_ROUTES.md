# 卧龙会案例复查 · 通道和回流明细

以 compare.json 的端点路径顺序列出 A、B 两腿。长度包含换层深度，过孔按路径中的 via 条目计数。阻抗记录取分段 Pairs 表，分段长度差与端点路径长度差口径不同。控制信号按 T2 首版信号表和六组 CAN 控制线筛查，计入接地通孔焊盘。T1-U、T2-D、T2-E、T2-F、T2-G、T2-H、T2-I、T2-J、T2-K、T2-L、T2-M、T2-N、T2-O、T2-P、T2-Q、T2-R、T2-S 与 T2-T 的时钟筛查只看七个位号的布局矩形与 42 组通道中心线的平面投影，含换层点。所有坐标单位为 mm。

## ELF · X2

X2 物料说明含 3.3 V，4 脚接 U12:5 的 VCC1V8_CAM。以 X2 中心 (139.407785, 131.4658) 和同源 X202 的 3.35 × 4.10 mm 焊盘外包框检查 DSI 走线及孔。

检查了 422 条 DSI 线段及过孔记录。投影相交的网络和层组合有 0 个。

## t1-u/T1-U

### 控制信号过孔到最近接地通孔超过 1.5 mm

- ESP_TX (105.2, 29.375) → GND (104.4, 27.8)，1.767 mm
- ESP_TX (109.2, 18.875) → GND (109, 20.4)，1.538 mm
- DEBUG_TX (41.44, 26.16) → GND (40.35, 24.9)，1.666 mm

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0288 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0824 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/0 | 2 | 0.0469 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 2/7 | 5 | 0.0441 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.001 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.1472 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/2 | 2 | 0.0373 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 1/0 | 1 | 0.0033 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 3/2 | 1 | 0.0171 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 4/2 | 2 | 0.0445 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0071 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 3/1 | 2 | 0.0008 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 0/4 | 4 | 0.0049 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/3 | 2 | 0.0445 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.0171 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0098 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/5 | 2 | 0.0057 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 5/3 | 2 | 0.0043 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 4/4 | 0 | 0.1176 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 2/3 | 1 | 0.0065 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 2/2 | 0 | 0.1576 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0057 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 4/6 | 2 | 0.0096 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 4/6 | 2 | 0.1424 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0388 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 5/5 | 0 | 0.0606 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 3/6 | 3 | 0.0673 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 3/4 | 1 | 0.0767 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 6/2 | 4 | 0.0047 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/3 | 2 | 0.0265 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/2 | 1 | 0.0171 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0057 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/2 | 1 | 0.0275 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0371 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.1075 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 2/3 | 1 | 0.0024 |

两腿过孔数不同的通道有 21 组。

### 与晶振或振荡器矩形投影相交的路径

- X202 · F.Cu · MIPI_DPHY_DSI_TX_D0 · P3:59 → J36:23
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D0 · P3:57 → J36:24
- X202 · B.Cu · MIPI_DPHY_DSI_TX_D1 · P3:65 → J36:20
- X202 · B.Cu · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · via · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D2 · P3:77 → J36:14
- X202 · F.Cu · MIPI_DPHY_DSI_TX_CLK · P3:71 → J36:17
- X202 · F.Cu · MIPI_DPHY_DSI_TX_CLK · P3:69 → J36:18

### 分段阻抗估算偏差超过 10% 的筛查记录

- D · P1:92 · 90 Ω · 51.67 / 51.64 mm · Δ 0.03 mm · 2 vias · GND ≤0.54 mm · stub 0 mm · parallel risk 7.97 mm · coupled 42.01 mm · inner 0 mm · max ΔZ ~12.1 Ω · Check 3W spacing, ΔZ >10%
- RX · P2:95 · 90 Ω · 46.46 / 46.38 mm · Δ 0.08 mm · 4 vias · GND ≤0.97 mm · stub 0 mm · parallel risk 2.58 mm · coupled 26.04 mm · inner 0 mm · max ΔZ ~11.76 Ω · Check 3W spacing, ΔZ >10%
- TX · P2:89 · 90 Ω · 44.8 / 46.02 mm · Δ 1.22 mm · 2 vias · GND ≤0.8 mm · stub 0 mm · parallel risk 39.2 mm · coupled 70.59 mm · inner 0 mm · max ΔZ ~20.12 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- HOST0 · P1:86 · 90 Ω · 85.33 / 77.28 mm · Δ 8.04 mm · 9 vias · GND ≤1.04 mm · stub 0 mm · parallel risk 25.99 mm · coupled 68.31 mm · inner 0 mm · max ΔZ ~19.46 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- SERVICE · P3:6 · 90 Ω · 25.61 / 26.54 mm · Δ 0.93 mm · 2 vias · GND ≤1.4 mm · stub 0 mm · parallel risk 15.49 mm · coupled 37.49 mm · inner 0 mm · max ΔZ ~12.3 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- DP_TX_AUX · P3:22 · 100 Ω · 24.46 / 17.97 mm · Δ 6.49 mm · 4 vias · GND ≤1.38 mm · stub 0.87 mm · parallel risk 6.55 mm · coupled 7.12 mm · inner 8.16 mm · max ΔZ ~11.49 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- S_PCIE_RX · J39:43 · 85 Ω · 4.48 / 5.44 mm · Δ 0.96 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 1.02 mm · coupled 2.92 mm · inner 0 mm · max ΔZ ~12.67 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- S_PCIE_TX · J39:49 · 85 Ω · 3.47 / 4.67 mm · Δ 1.2 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 0 mm · coupled 6.03 mm · inner 0 mm · max ΔZ ~25.46 Ω · Check skew >0.25 mm, ΔZ >10%
- TYPEC0_OTG · J33:A6 · 90 Ω · 18.18 / 18.17 mm · Δ 0.01 mm · 9 vias · GND ≤1.4 mm · stub 0.73 mm · parallel risk 5.8 mm · coupled 8.7 mm · inner 4.53 mm · max ΔZ ~17.94 Ω · Check 3W spacing, stub >0.5 mm, ΔZ >10%
- TYPEC0_TX1 · J33:A2 · 90 Ω · 12.58 / 10.88 mm · Δ 1.71 mm · 4 vias · GND ≤1.38 mm · stub 0 mm · parallel risk 2.43 mm · coupled 11.83 mm · inner 0 mm · max ΔZ ~20.2 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- TYPEC0_TX2 · J33:B2 · 90 Ω · 20.63 / 23.54 mm · Δ 2.91 mm · 7 vias · GND ≤1.47 mm · stub 0 mm · parallel risk 5.64 mm · coupled 11.08 mm · inner 0 mm · max ΔZ ~19.57 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- PCIE20_1_TX · P2:78 · 85 Ω · 7.69 / 6.5 mm · Δ 1.19 mm · 2 vias · GND ≤1.37 mm · stub 0 mm · parallel risk 0 mm · coupled 7.07 mm · inner 0 mm · max ΔZ ~23.94 Ω · Check skew >0.25 mm, ΔZ >10%
- USB3_OTG0_SSRX1 · P3:5 · 90 Ω · 12.81 / 8.87 mm · Δ 3.94 mm · 4 vias · GND ≤0.8 mm · stub 0.87 mm · parallel risk 1.47 mm · coupled 1.8 mm · inner 14.09 mm · max ΔZ ~17.94 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- USB3_OTG0_SSRX2 · P3:17 · 90 Ω · 16.49 / 21.7 mm · Δ 5.21 mm · 5 vias · GND ≤1.12 mm · stub 0.87 mm · parallel risk 1.92 mm · coupled 1.49 mm · inner 27.1 mm · max ΔZ ~9.53 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- MIPI_DPHY_CSI2_RX_D1 · P4:91 · 100 Ω · 14.45 / 16.23 mm · Δ 1.78 mm · 6 vias · GND ≤1.02 mm · stub 0.87 mm · parallel risk 2.85 mm · coupled 12.81 mm · inner 6.95 mm · max ΔZ ~10.21 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%

缺少外层平行采样，阻抗仍未知的区段为 SSRX、SSTX、HDMI_TX2、USB2_OTG0_D。

## t2-d/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0288 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0824 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/0 | 2 | 0.0469 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 2/7 | 5 | 0.0441 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.001 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.1472 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/2 | 2 | 0.0373 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 1/0 | 1 | 0.0033 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 3/2 | 1 | 0.0171 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 4/2 | 2 | 0.0445 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0071 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 3/1 | 2 | 0.0008 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 0/4 | 4 | 0.0049 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/3 | 2 | 0.0445 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.0171 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0098 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/5 | 2 | 0.0057 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 5/3 | 2 | 0.0043 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 4/4 | 0 | 0.1176 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 2/3 | 1 | 0.0065 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 2/2 | 0 | 0.1576 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0057 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 4/6 | 2 | 0.0096 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 4/6 | 2 | 0.1424 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0388 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 5/5 | 0 | 0.0606 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 3/6 | 3 | 0.0673 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 3/4 | 1 | 0.0767 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 6/2 | 4 | 0.0047 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/3 | 2 | 0.0265 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/2 | 1 | 0.0171 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0057 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/2 | 1 | 0.0275 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0371 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.1075 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 2/3 | 1 | 0.0024 |

两腿过孔数不同的通道有 21 组。

### 与晶振或振荡器矩形投影相交的路径

- X202 · F.Cu · MIPI_DPHY_DSI_TX_D0 · P3:59 → J36:23
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D0 · P3:57 → J36:24
- X202 · B.Cu · MIPI_DPHY_DSI_TX_D1 · P3:65 → J36:20
- X202 · B.Cu · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · via · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D1 · P3:63 → J36:21
- X202 · F.Cu · MIPI_DPHY_DSI_TX_D2 · P3:77 → J36:14
- X202 · F.Cu · MIPI_DPHY_DSI_TX_CLK · P3:71 → J36:17
- X202 · F.Cu · MIPI_DPHY_DSI_TX_CLK · P3:69 → J36:18

### 分段阻抗估算偏差超过 10% 的筛查记录

- D · P1:92 · 90 Ω · 51.67 / 51.64 mm · Δ 0.03 mm · 2 vias · GND ≤0.54 mm · stub 0 mm · parallel risk 7.97 mm · coupled 42.01 mm · inner 0 mm · max ΔZ ~12.1 Ω · Check 3W spacing, ΔZ >10%
- RX · P2:95 · 90 Ω · 46.46 / 46.38 mm · Δ 0.08 mm · 4 vias · GND ≤0.97 mm · stub 0 mm · parallel risk 2.34 mm · coupled 26.04 mm · inner 0 mm · max ΔZ ~11.76 Ω · Check 3W spacing, ΔZ >10%
- TX · P2:89 · 90 Ω · 44.8 / 46.02 mm · Δ 1.22 mm · 2 vias · GND ≤0.8 mm · stub 0 mm · parallel risk 38.52 mm · coupled 70.59 mm · inner 0 mm · max ΔZ ~20.12 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- HOST0 · P1:86 · 90 Ω · 85.33 / 77.28 mm · Δ 8.04 mm · 9 vias · GND ≤1.04 mm · stub 0 mm · parallel risk 26.58 mm · coupled 68.31 mm · inner 0 mm · max ΔZ ~19.46 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- SERVICE · P3:6 · 90 Ω · 25.61 / 26.54 mm · Δ 0.93 mm · 2 vias · GND ≤1.4 mm · stub 0 mm · parallel risk 15.49 mm · coupled 37.49 mm · inner 0 mm · max ΔZ ~12.3 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- DP_TX_AUX · P3:22 · 100 Ω · 24.46 / 17.97 mm · Δ 6.49 mm · 4 vias · GND ≤1.38 mm · stub 0.87 mm · parallel risk 6.55 mm · coupled 7.12 mm · inner 8.16 mm · max ΔZ ~11.49 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- S_PCIE_RX · J39:43 · 85 Ω · 4.48 / 5.44 mm · Δ 0.96 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 1.02 mm · coupled 2.92 mm · inner 0 mm · max ΔZ ~12.67 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- S_PCIE_TX · J39:49 · 85 Ω · 3.47 / 4.67 mm · Δ 1.2 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 0 mm · coupled 6.03 mm · inner 0 mm · max ΔZ ~25.46 Ω · Check skew >0.25 mm, ΔZ >10%
- TYPEC0_OTG · J33:A6 · 90 Ω · 18.18 / 18.17 mm · Δ 0.01 mm · 9 vias · GND ≤1.4 mm · stub 0.73 mm · parallel risk 5.16 mm · coupled 8.7 mm · inner 4.53 mm · max ΔZ ~17.94 Ω · Check 3W spacing, stub >0.5 mm, ΔZ >10%
- TYPEC0_TX1 · J33:A2 · 90 Ω · 12.58 / 10.88 mm · Δ 1.71 mm · 4 vias · GND ≤1.38 mm · stub 0 mm · parallel risk 2.43 mm · coupled 11.83 mm · inner 0 mm · max ΔZ ~20.2 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- TYPEC0_TX2 · J33:B2 · 90 Ω · 20.63 / 23.54 mm · Δ 2.91 mm · 7 vias · GND ≤1.47 mm · stub 0 mm · parallel risk 5.64 mm · coupled 11.08 mm · inner 0 mm · max ΔZ ~19.57 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- PCIE20_1_TX · P2:78 · 85 Ω · 7.69 / 6.5 mm · Δ 1.19 mm · 2 vias · GND ≤1.37 mm · stub 0 mm · parallel risk 0 mm · coupled 7.07 mm · inner 0 mm · max ΔZ ~23.94 Ω · Check skew >0.25 mm, ΔZ >10%
- USB3_OTG0_SSRX1 · P3:5 · 90 Ω · 12.81 / 8.87 mm · Δ 3.94 mm · 4 vias · GND ≤0.8 mm · stub 0.87 mm · parallel risk 1.47 mm · coupled 1.8 mm · inner 14.09 mm · max ΔZ ~17.94 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- USB3_OTG0_SSRX2 · P3:17 · 90 Ω · 47.06 / 39.54 mm · Δ 7.53 mm · 9 vias · GND ≤1.4 mm · stub 0.87 mm · parallel risk 9.78 mm · coupled 4.15 mm · inner 27.1 mm · max ΔZ ~9.53 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- MIPI_DPHY_CSI2_RX_D1 · P4:91 · 100 Ω · 14.45 / 16.23 mm · Δ 1.78 mm · 6 vias · GND ≤1.02 mm · stub 0.87 mm · parallel risk 2.85 mm · coupled 12.81 mm · inner 6.95 mm · max ΔZ ~10.21 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%

缺少外层平行采样，阻抗仍未知的区段为 SSRX、SSTX、HDMI_TX2、USB2_OTG0_D。

## t2-e/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0288 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0824 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/0 | 2 | 0.0469 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 2/7 | 5 | 0.2315 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.001 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.1472 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/2 | 2 | 0.0373 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 1/0 | 1 | 0.0033 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 3/2 | 1 | 0.2045 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 4/2 | 2 | 0.232 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0071 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 3/1 | 2 | 0.1318 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 0/4 | 4 | 0.1923 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/3 | 2 | 0.1771 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.248 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0098 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/5 | 2 | 0.1818 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 5/3 | 2 | 0.0043 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 4/4 | 0 | 0.0698 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 2/2 | 0 | 0.1496 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 2/2 | 0 | 0.2045 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0057 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 4/6 | 2 | 0.0096 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 4/6 | 2 | 0.1424 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0388 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 5/5 | 0 | 0.2045 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 3/6 | 3 | 0.1978 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 3/4 | 1 | 0.0767 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 6/2 | 4 | 0.1827 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/3 | 2 | 0.0265 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/2 | 1 | 0.0171 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0057 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/2 | 1 | 0.0275 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0955 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.1075 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 2/3 | 1 | 0.1349 |

两腿过孔数不同的通道有 20 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

- D · P1:92 · 90 Ω · 51.67 / 51.64 mm · Δ 0.03 mm · 2 vias · GND ≤0.54 mm · stub 0 mm · parallel risk 7.97 mm · coupled 42.01 mm · inner 0 mm · max ΔZ ~11.99 Ω · Check 3W spacing, ΔZ >10%
- RX · P2:95 · 90 Ω · 46.46 / 46.38 mm · Δ 0.08 mm · 4 vias · GND ≤0.97 mm · stub 0 mm · parallel risk 2.34 mm · coupled 26.04 mm · inner 0 mm · max ΔZ ~11.58 Ω · Check 3W spacing, ΔZ >10%
- TX · P2:89 · 90 Ω · 44.8 / 46.02 mm · Δ 1.22 mm · 2 vias · GND ≤0.8 mm · stub 0 mm · parallel risk 39 mm · coupled 70.59 mm · inner 0 mm · max ΔZ ~18.52 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- HOST0 · P1:86 · 90 Ω · 85.51 / 77.28 mm · Δ 8.23 mm · 9 vias · GND ≤1.04 mm · stub 0 mm · parallel risk 25.82 mm · coupled 68.31 mm · inner 0 mm · max ΔZ ~19.19 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- SERVICE · P3:6 · 90 Ω · 25.61 / 26.54 mm · Δ 0.93 mm · 2 vias · GND ≤1.4 mm · stub 0 mm · parallel risk 15.49 mm · coupled 37.49 mm · inner 0 mm · max ΔZ ~12.3 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- DP_TX_AUX · P3:22 · 100 Ω · 24.46 / 17.97 mm · Δ 6.49 mm · 4 vias · GND ≤1.38 mm · stub 0.87 mm · parallel risk 6.55 mm · coupled 7.12 mm · inner 8.16 mm · max ΔZ ~11.49 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- S_PCIE_TX · J39:49 · 85 Ω · 3.47 / 4.67 mm · Δ 1.2 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 0 mm · coupled 6.03 mm · inner 0 mm · max ΔZ ~25.01 Ω · Check skew >0.25 mm, ΔZ >10%
- TYPEC0_OTG · J33:A6 · 90 Ω · 18.18 / 18.17 mm · Δ 0.01 mm · 9 vias · GND ≤1.4 mm · stub 0.73 mm · parallel risk 5.16 mm · coupled 8.7 mm · inner 4.53 mm · max ΔZ ~17.19 Ω · Check 3W spacing, stub >0.5 mm, ΔZ >10%
- TYPEC0_TX1 · J33:A2 · 90 Ω · 12.58 / 10.88 mm · Δ 1.71 mm · 4 vias · GND ≤1.38 mm · stub 0 mm · parallel risk 2.54 mm · coupled 11.83 mm · inner 0 mm · max ΔZ ~18.18 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- TYPEC0_TX2 · J33:B2 · 90 Ω · 20.63 / 23.73 mm · Δ 3.1 mm · 7 vias · GND ≤1.47 mm · stub 0 mm · parallel risk 5.56 mm · coupled 11.2 mm · inner 0 mm · max ΔZ ~19.37 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- PCIE20_1_TX · P2:78 · 85 Ω · 7.69 / 6.5 mm · Δ 1.19 mm · 2 vias · GND ≤1.37 mm · stub 0 mm · parallel risk 0 mm · coupled 7.07 mm · inner 0 mm · max ΔZ ~23.36 Ω · Check skew >0.25 mm, ΔZ >10%
- USB3_OTG0_SSRX1 · P3:5 · 90 Ω · 12.81 / 8.87 mm · Δ 3.94 mm · 4 vias · GND ≤0.8 mm · stub 0.87 mm · parallel risk 1.47 mm · coupled 1.8 mm · inner 14.09 mm · max ΔZ ~17.06 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- MIPI_DPHY_CSI2_RX_D1 · P4:91 · 100 Ω · 14.59 / 16.23 mm · Δ 1.64 mm · 6 vias · GND ≤1.02 mm · stub 0.87 mm · parallel risk 3.49 mm · coupled 13.05 mm · inner 6.95 mm · max ΔZ ~10.02 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%

缺少外层平行采样，阻抗仍未知的区段为 SSRX、SSTX、HDMI_TX2、USB2_OTG0_D。

## t2-f/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0261 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.1051 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/0 | 2 | 0.0469 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 2/7 | 5 | 0.2315 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.001 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.1472 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/2 | 2 | 0.0453 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 1/0 | 1 | 0.0582 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 3/2 | 1 | 0.2045 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 4/2 | 2 | 0.232 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0071 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 3/1 | 2 | 0.1318 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 0/4 | 4 | 0.1923 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/3 | 2 | 0.1771 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.248 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.1892 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/5 | 2 | 0.1155 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 5/3 | 2 | 0.1557 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 4/4 | 0 | 0.1053 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 2/2 | 0 | 0.1496 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 2/2 | 0 | 0.2045 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0606 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 4/6 | 2 | 0.1971 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 4/6 | 2 | 0.0451 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 5/5 | 0 | 0.1382 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 3/6 | 3 | 0.1978 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 3/4 | 1 | 0.0767 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 6/2 | 4 | 0.1827 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0057 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/2 | 1 | 0.0275 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.0024 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0955 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.1075 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 2/3 | 1 | 0.1349 |

两腿过孔数不同的通道有 18 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

- D · P1:92 · 90 Ω · 51.61 / 51.64 mm · Δ 0.03 mm · 2 vias · GND ≤0.62 mm · stub 0 mm · parallel risk 7.59 mm · coupled 54.43 mm · inner 0 mm · max ΔZ ~10.1 Ω · Check 3W spacing, ΔZ >10%
- TX · P2:89 · 90 Ω · 44.8 / 46.02 mm · Δ 1.22 mm · 2 vias · GND ≤0.8 mm · stub 0 mm · parallel risk 39 mm · coupled 70.59 mm · inner 0 mm · max ΔZ ~18.52 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- HOST0 · P1:86 · 90 Ω · 85.51 / 77.28 mm · Δ 8.23 mm · 9 vias · GND ≤1.04 mm · stub 0 mm · parallel risk 25.94 mm · coupled 68.31 mm · inner 0 mm · max ΔZ ~19.19 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- SERVICE · P3:6 · 90 Ω · 25.61 / 26.54 mm · Δ 0.93 mm · 2 vias · GND ≤1.4 mm · stub 0 mm · parallel risk 15.49 mm · coupled 37.49 mm · inner 0 mm · max ΔZ ~12.3 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- DP_TX_AUX · P3:22 · 100 Ω · 24.65 / 17.97 mm · Δ 6.68 mm · 4 vias · GND ≤1.38 mm · stub 0.87 mm · parallel risk 6.95 mm · coupled 7.12 mm · inner 8.16 mm · max ΔZ ~11.49 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%
- S_PCIE_TX · J39:49 · 85 Ω · 3.47 / 4.67 mm · Δ 1.2 mm · 0 vias · no layer transfer · stub 0 mm · parallel risk 0 mm · coupled 5.12 mm · inner 0 mm · max ΔZ ~21.93 Ω · Check skew >0.25 mm, ΔZ >10%
- TYPEC0_TX1 · J33:A2 · 90 Ω · 12.58 / 10.96 mm · Δ 1.63 mm · 4 vias · GND ≤1.38 mm · stub 0 mm · parallel risk 2.8 mm · coupled 12.07 mm · inner 0 mm · max ΔZ ~9.67 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- TYPEC0_TX2 · J33:B2 · 90 Ω · 20.63 / 23.73 mm · Δ 3.1 mm · 7 vias · GND ≤1.47 mm · stub 0 mm · parallel risk 5.56 mm · coupled 11.2 mm · inner 0 mm · max ΔZ ~19.37 Ω · Check skew >0.25 mm, 3W spacing, ΔZ >10%
- PCIE20_1_TX · P2:78 · 85 Ω · 7.76 / 6.5 mm · Δ 1.26 mm · 2 vias · GND ≤1.4 mm · stub 0 mm · parallel risk 0 mm · coupled 6.19 mm · inner 0 mm · max ΔZ ~19.99 Ω · Check skew >0.25 mm, ΔZ >10%
- MIPI_DPHY_CSI2_RX_D1 · P4:91 · 100 Ω · 14.59 / 16.23 mm · Δ 1.64 mm · 6 vias · GND ≤1.02 mm · stub 0.87 mm · parallel risk 3.49 mm · coupled 13.05 mm · inner 6.95 mm · max ΔZ ~10.02 Ω · Check skew >0.25 mm, 3W spacing, stub >0.5 mm, ΔZ >10%

缺少外层平行采样，阻抗仍未知的区段为 SSRX、SSTX、HDMI_TX2、USB2_OTG0_D。

## t2-g/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.1051 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.0582 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 5/5 | 0 | 0.0496 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.2333 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 2/2 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.068 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.0606 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.1892 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 5/5 | 0 | 0.0004 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 3/3 | 0 | 0.0631 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 5/5 | 0 | 0.2263 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 3/3 | 0 | 0.23 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 3/3 | 0 | 0.0218 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.1576 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.1624 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.0057 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 2/2 | 0 | 0.0753 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 4/4 | 0 | 0.0453 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0155 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.1002 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0226 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

缺少外层平行采样，阻抗仍未知的区段为 SSRX、SSTX、USB2_OTG0_D。

## t2-h/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 5/5 | 0 | 0.053 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0847 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 2/2 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.0606 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.2272 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 5/5 | 0 | 0.1723 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 3/3 | 0 | 0.2286 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 5/5 | 0 | 0.2263 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 3/3 | 0 | 0.23 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 3/3 | 0 | 0.0218 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.1657 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.1543 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.0057 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 2/2 | 0 | 0.0753 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 4/4 | 0 | 0.1908 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0355 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-i/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 5/5 | 0 | 0.0047 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0847 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 2/2 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 5/5 | 0 | 0.0331 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.2272 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 5/5 | 0 | 0.1723 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0057 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 5/5 | 0 | 0.2263 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 3/3 | 0 | 0.0218 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.1657 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.1543 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.0057 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 2/2 | 0 | 0.0753 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0341 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0355 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-j/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0494 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0847 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 6/6 | 0 | 0.0232 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.2272 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 5/5 | 0 | 0.1723 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0057 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 3/3 | 0 | 0.1841 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 3/3 | 0 | 0.0218 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.0994 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.2206 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.1188 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 2/2 | 0 | 0.0753 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0128 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0355 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-k/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.009 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.2272 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 5/5 | 0 | 0.1723 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0057 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.0994 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.2206 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.1188 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 2/2 | 0 | 0.0753 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0128 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0355 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-l/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.009 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.0994 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.2206 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 6/6 | 0 | 0.1188 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0128 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0019 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-m/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0047 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 4/4 | 0 | 0.0019 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-n/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.0024 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-o/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-p/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-q/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-r/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-s/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。

## t2-t/T2

### 控制信号过孔到最近接地通孔超过 1.5 mm

未发现。

### 端点路径

| 通道 | A 腿 | B 腿 | 过孔 A/B | 孔数差 | 长度差 mm |
|---|---|---|---:|---:|---:|
| D | P1:92 → J3:3 | P1:94 → J3:2 | 1/1 | 0 | 0.0033 |
| RX + SSRX | P2:95 → J3:6 | P2:97 → J3:5 | 2/2 | 0 | 0.0388 |
| TX + SSTX | P2:89 → J3:9 | P2:91 → J3:8 | 2/2 | 0 | 0.008 |
| HOST0 | P1:86 → J32:3 | P1:88 → J32:2 | 4/4 | 0 | 0.0025 |
| SERVICE · A | P3:6 → J34:A6 | P3:4 → J34:A7 | 0/0 | 0 | 0.0653 |
| SERVICE · B | P3:6 → J34:B6 | P3:4 → J34:B7 | 0/0 | 0 | 0.081 |
| DP_TX_AUX + TYPEC0_AUX | P3:22 → J33:A8 | P3:24 → J33:B8 | 4/4 | 0 | 0.0024 |
| ETH0_TRX0 | J30:7 → U207:2 | J30:8 → U207:3 | 0/0 | 0 | 0.0549 |
| ETH0_TRX1 | J30:9 → U207:5 | J30:10 → U207:6 | 1/1 | 0 | 0.0525 |
| ETH0_TRX2 | J30:3 → U207:7 | J30:4 → U207:8 | 0/0 | 0 | 0.0024 |
| ETH0_TRX3 | J30:5 → U207:10 | J30:6 → U207:11 | 2/2 | 0 | 0.0171 |
| ETH1_TRX0 | J31:7 → U407:2 | J31:8 → U407:3 | 2/2 | 0 | 0.0232 |
| ETH1_TRX1 | J31:9 → U407:5 | J31:10 → U407:6 | 4/4 | 0 | 0.0037 |
| ETH1_TRX2 | J31:3 → U407:7 | J31:4 → U407:8 | 5/5 | 0 | 0.0024 |
| ETH1_TRX3 | J31:5 → U407:10 | J31:6 → U407:11 | 3/3 | 0 | 0.0043 |
| HDMI_TX_D0 + HDMI_TX0 | P1:31 → J35:7 | P1:29 → J35:9 | 3/3 | 0 | 0.0024 |
| HDMI_TX_D1 + HDMI_TX1 | P1:37 → J35:4 | P1:35 → J35:6 | 3/3 | 0 | 0.0071 |
| HDMI_TX_D2 + HDMI_TX2 | P1:43 → J35:1 | P1:41 → J35:3 | 1/1 | 0 | 0.0024 |
| HDMI_TX_D3 + HDMI_TX3 | P1:25 → J35:10 | P1:23 → J35:12 | 1/1 | 0 | 0.0024 |
| HDMI_TX_SBD | P1:19 → C272:1 | P1:17 → C273:1 | 1/1 | 0 | 0.0284 |
| PCIE20_1_RX + S_PCIE_RX | P2:72 → J39:43 | P2:70 → J39:41 | 1/1 | 0 | 0.0024 |
| PCIE20_1_TX + S_PCIE_TX | P2:78 → J39:49 | P2:76 → J39:47 | 1/1 | 0 | 0.0478 |
| USB2_OTG0_D + TYPEC0_OTG · A | P3:20 → J33:A6 | P3:18 → J33:A7 | 6/6 | 0 | 0.009 |
| USB2_OTG0_D + TYPEC0_OTG · B | P3:20 → J33:B6 | P3:18 → J33:B7 | 6/6 | 0 | 0.0184 |
| PCIE20_1_REFCLK + S_PCIE_CLK | P2:66 → J39:55 | P2:64 → J39:53 | 1/1 | 0 | 0.0194 |
| USB3_OTG0_SSRX1 + TYPEC0_RX1 | P3:5 → J33:B11 | P3:3 → J33:B10 | 4/4 | 0 | 0.001 |
| USB3_OTG0_SSRX2 + TYPEC0_RX2 | P3:17 → J33:A11 | P3:15 → J33:A10 | 0/0 | 0 | 0.0137 |
| USB3_OTG0_SSTX1 + TYPEC0_TX1 | P3:9 → J33:A2 | P3:11 → J33:A3 | 2/2 | 0 | 0.0033 |
| USB3_OTG0_SSTX2 + TYPEC0_TX2 | P3:21 → J33:B2 | P3:23 → J33:B3 | 2/2 | 0 | 0.001 |
| MIPI_DPHY_DSI_TX_D0 | P3:59 → J36:23 | P3:57 → J36:24 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D1 | P3:65 → J36:20 | P3:63 → J36:21 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_DSI_TX_D2 | P3:77 → J36:14 | P3:75 → J36:15 | 1/1 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_D3 | P3:83 → J36:11 | P3:81 → J36:12 | 1/1 | 0 | 0.0331 |
| MIPI_DPHY_CSI0_RX_D0 | P3:58 → J37:5 | P3:60 → J37:6 | 1/1 | 0 | 0.0606 |
| MIPI_DPHY_CSI0_RX_D1 | P3:64 → J37:8 | P3:66 → J37:9 | 1/1 | 0 | 0.0492 |
| MIPI_DPHY_CSI0_RX_D2 | P3:76 → J37:11 | P3:78 → J37:12 | 1/1 | 0 | 0.0194 |
| MIPI_DPHY_CSI0_RX_D3 | P3:82 → J37:14 | P3:84 → J37:15 | 1/1 | 0 | 0.072 |
| MIPI_DPHY_CSI2_RX_D0 | P4:85 → J38:13 | P4:83 → J38:14 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_CSI2_RX_D1 | P4:91 → J38:10 | P4:89 → J38:11 | 3/3 | 0 | 0.0137 |
| MIPI_DPHY_DSI_TX_CLK | P3:71 → J36:17 | P3:69 → J36:18 | 1/1 | 0 | 0.0663 |
| MIPI_DPHY_CSI0_RX_CLK | P3:70 → J37:2 | P3:72 → J37:3 | 1/1 | 0 | 0.0412 |
| MIPI_DPHY_CSI2_RX_CLK | P4:97 → J38:7 | P4:95 → J38:8 | 3/3 | 0 | 0.0123 |

两腿过孔数不同的通道有 0 组。

### 与晶振或振荡器矩形投影相交的路径

未发现。

### 分段阻抗估算偏差超过 10% 的筛查记录

没有超限记录。
