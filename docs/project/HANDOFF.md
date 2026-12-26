# MoonWatt handoff

## T2 Rev T

- [J33 触点与 U215 双角色复核](../T2_REV_T.md)从归档 S 重放。用 `moon run scripts/compile-t2.mbtx -- --rev-t`。只有 R301.1 从 IO33 转到 GND。原位旋转会碰过孔，须同时移动、修补 IO33 支路并重新回填。独立核对 24 针、外壳、孔位和 B12 焊盘。
- B9 电流下降量和四针极差可以朝不同方向变化。两档网格都要跑。单独比较接触电阻上限不能得出八触点配对精度。手填阻值为等温试算，不能计入实测证据。
- SGM2594B 和 BD 的关断行为不同。满温漂下 40 kΩ 与 60 kΩ 的组合在 3 µA 注入时放电超时。T 采用 36 kΩ 与 54 kΩ，同时检查外部漏电预算、关断时间和 VBUSDET 负载。不要把 VIN 为零时的漏电指标用作 VIN 有电时的保证。
- 给机壳的导热路径须在封装热标定后再引入。保留未加导热路径的高温结果，并分别检查结温、外壳和八个触点。实机端口能力保持 HOLD。

## T2 Rev S

- [开关、分流和 USB-C 关断复核](../T2_REV_S.md)从 R 重放，运行 `moon run scripts/compile-t2.mbtx -- --rev-s`。U215 改用 DBV 示例焊盘后需沿 Y 平移 0.10 mm。原中心会让 3 脚与 VBUS 斜线的净距降到 0.0455 mm。即使引脚顺序一致也要重新回填检查。
- B9 入口的斜线穿过 (4.72, 67.44) mm 的第二个 VBUS 孔，局部网格应在该孔切开。任何改动都应复算完整供电网、两档地网和单针接触电阻。S 采用 105 mΩ 跨温度上限，不再叠加温度系数。保留 R 的 150 mΩ 冷态假设用于历史比较。
- 关断反灌、放电下拉及上电使能分别检查。TPS2069E 的放电支路、R301 上拉和 J33 原有的 44.1 µF 都需要按实际 CC 状态复核。禁止从热仿真推出 USB 角色合规或额定能力。

## T2 Rev R

- [J33 电热与装配复核](../T2_REV_R.md)从 Q 重放。运行 `moon run scripts/compile-t2.mbtx -- --rev-r`。仅做电气净距检查会漏掉 J33 的 NP1 定位孔。用 0.203 mm 孔壁余量选宽后仍要独立回填、复查 DRC 和读取铜面。
- `review.sharing` 保留 Q 的正向固定电阻口径。`review.electrothermal` 按供电 A4/A9/B4/B9、地 A1/A12/B1/B12 排序。用回填地面和局部热模型，U215.2 近旁地孔是计算边界。B9 单独加阻可能使分流退步。叠加热角点越过器件范围时不作额定值结论。
- 物料 FIT 只表示试制选型，U30/RP02 只有静态复核。更改分压需成对更新设计值和料号。保留 `T2.selection.csv` 的 Q→R 来源，`T2.evidence.csv` 必须和未知指标逐项一致。留意 P4.4 与 J33 供电使能的关系。

## T2 Rev Q

- [R309 和 J33](../T2_REV_Q.md)从 P 重放。运行 `moon run scripts/compile-t2.mbtx -- --rev-q`。端点图使用 80 µm 单元编号，细调拐点需保留实际位置和轴向余量。不同坐标落在同一格时不能直接接通。查看 `review.fanout.rx_samples` 的 O、P、Q 三列，分别比较最近地孔、10 和 20 µm 采样与裁剪，采样下降不代表连续缺口缩短。
- `review.sharing` 是 40 µm、25 µm、25 µm 加倍 A9 接触电阻的 P/Q 结果。电流顺序为 A4、A9、B4、B9。重叠段只盖一次铜，U215.1 是源端，U216.2 是监测端。不要把整网分段电阻相加作为压降。温升仅含固定边界下的 VBUS 铜损，端口仍需实测。

## T2 Rev P

- [J33 联合优化](../T2_REV_P.md)从 O 重放。运行 `moon run scripts/compile-t2.mbtx -- --rev-p`。保留 N 的七个 VBUS 坐标和地层缺口基准。按物理位置配对过孔，剖面链接使用当前版走线索引。
- `VBUS_TYPEC0` 不在原有处理器电源轨总长里，需要同时看 `joint.socket`、`review.fanout.rx_clipped_mm` 和双间距采样。插座过孔与参考地孔的距离和沿线未覆盖长度可以朝不同方向变化。GND 在 DT218 有重复线段，删重只改变记录统计。
- 复核编译重放时先比对未回填的工程，再从同一份回填副本读回。内存只有 2 GB 的 Docker 实例上，将 KiCad 任务串行运行，避免回填中断。

## T2 Rev O

- [拐点与过孔综合](../T2_REV_O.md)从 N 重放。运行 `moon run scripts/compile-t2.mbtx -- --rev-o`。输入的 `steps` 为空，布线窗口依赖 J33 和 DT218 的端子拓扑。在 80 µm 网格上按直段和斜段的整数长度联立求解 R309/R310 两侧的补偿。逐段四舍五入会丢掉可达的解。
- 先看 `review.fanout.recovery` 对 K/L 的八条原始目标。相邻版本的 `local_growth` 只统计两种采样都明显增加的网络，空表不代表所有投影都缩短。再看 `polygon_growth` 和地孔距离。移动 J33 的 B12 地孔会影响附近两个 VBUS 过孔，供电铜线完全相同也要复查。
- 比较两次独立回填要分开查板源、逐网轮廓和指标。O 两次的 FP33、IO33 部分轮廓不同，GND、连通性和评审指标一致。存档用同一次回填的铜面、摘要、报告和压缩包。
- 继续追加版本时用 `review_successors` 按顺序校验板和覆铜来源。把每一版都写成嵌套的 JSON 解构会使原生编译生成的条件超过 Clang 的嵌套上限。

## T2 Rev N

- [SSRX1 与参考地复核](../T2_REV_N.md)从 M 重放。用 `moon run scripts/compile-t2.mbtx -- --rev-n` 独立回填。M 的零盲孔是保持项，原先逐版减少孔数的验收不适用于零到零。供电路径须与 M 逐段一致。
- 中点附近的两个端点不一定存在并行走廊。对两腿在同层的实际重叠区间取并集，再用两种线宽分别估算偏差。近邻暴露必须同时复查串联器件两侧。调整一腿时，等长补偿可能把另一腿的转折推到插座焊盘的避空区内，检查 J32 的 HOST0_P。
- 旧四网以 K 为基准，新四网以 L 为基准。两次采样都要保留。直接裁切地平面轮廓时，水平边会被射线索引略过，必须按顶点高度再分段。结果限于归档铜面的 1 µm 坐标精度，不能当作实测回流电流。

## T2 Rev M

- [USB-C 与回流](../T2_REV_M.md)基于 L 的焊盘、分叉与回填结果。用 `moon run scripts/compile-t2.mbtx -- --rev-m` 复核。用 `moon run scripts/search-t2-m.mbtx -- edge`、`branch` 或 `host` 分别重演连接器与保护、共享支路或主机扇出试验。候选阶段只检查局部可行性。
- 地孔预留必须同时进入求解障碍和导出孔表。虚拟转折点的两条路径会提前相交，留下悬空线尾。按实际交点裁剪并复算端点，最后独立回填和 DRC。调整线宽时，其他网络的 3W 结果也会改变。
- L 的四条细采样退步在 `review.fanout.local_growth`，不要误读 200 µm 粗采样的 `returns` 或上一轮 `nets`。M 另列 K 原始基准，量产与物料决策仍为 HOLD。

## T2 Rev L

- [接口区从空白重布](../T2_REV_L.md)从 K 归档和端子树重建。用 `moon run scripts/compile-t2.mbtx -- --rev-l` 复核。用 `moon run scripts/search-t2-l.mbtx -- usb` 重放试验。局部 OK 只表示找到路径。四孔候选的换层回流和零孔候选的 TX1 时序均未通过整板门槛。
- 不能只释放 D1。相邻 D2 走线会占用地孔空间，调宽也可能在 C268 处吃掉焊盘间距。先重建完整分支和地端，再做最终间距、整板阻抗、重铺铜及钻孔回读检查。L 仍有 4 条网络在两种细采样下局部退步，优先看 TYPEC0_TX2_N。

## T2 Rev K

- [接口区与通孔扇出](../T2_REV_K.md)从 J 归档重建。运行 `moon run scripts/compile-t2.mbtx -- --rev-k`。单独用 `moon run cmd/t1_export --target native --release -- --respace designs/t2-k-sites.json .` 统计各组平移最先碰到的约束。不能把固定周围铜线的平移搜索无解外推到整区重布。
- P2 的共用地孔连接两条引线。先找全两端，再拆孔、布差分线并接回每个地端。HDMI_TX3_P 主路径只跨一次板，分支仍有两个盲孔。要同时核对物理孔表与收发端路径。DP AUX 的铜长差减小但延迟差略增，换层时需重算实际介质和孔深。

## T2 Rev J

- [布局和扇出联合复核](../T2_REV_J.md)从 I 版归档开始。用 `moon run scripts/compile-t2.mbtx -- --rev-j` 生成独立评审工程。局部拆线要保留支路两端，含通孔焊盘的端点允许从另一面扇出。同一个分叉支路不能在一次拆线里切两次。
- GMAC1_TXCTL 只看单网长度会把约 58 mm 缩到 28 mm，反而拉大与 TXCLK 的时序差。要加上 R55、R57 另一侧的线长，避免末尾通用缩线破坏已匹配的绕行。I→J 四网清单来自 I 的归档回流表，须用两版各自重铺的地铜同间距复算，表外网络也要复查。

## T2 Rev I

- [连接器扇出与回流](../T2_REV_I.md)从 H 版归档开始。不要按孔数差直接改钻。先按实际跨度检查异网铜和最小孔壁间距，再核对端点和支线。孔的索引只对同版本有效。用 `moon run scripts/compile-t2.mbtx -- --rev-i` 重铺并回读后再比较。
- 19 条网络取自 H 版的 G→H 退化清单。参考地投影对分段和采样间距敏感，200 µm 的历史值不能直接减去 10 µm 的新值。H、I 需在各自重铺铜的板上按相同采样间距成对计算。全板另有四网退化，不能只看这组 19 网。

## T2 Rev H

- [差分换层和孔跨层复核](../T2_REV_H.md)从归档的 G 版开始。运行 `moon run scripts/compile-t2.mbtx -- --rev-h`，再用独立的 `scripts/wolong-layers.mbtx` 对照导出的收发端路径。路径穿过孔筒时会经过中间高度，只有同一铜层上的实际行进才计入层序。Type-C 的两个端点要分别检查。
- J33 的 NP1 定位孔旁，阻抗拟合曾将 TYPEC0_TX2_N 加宽到 195 µm，孔壁间距只剩 195.5 µm。铜间距通过也可能违反 200 µm 孔壁间距。编译器按机械孔径约束最终线宽，再复核阻抗。修改板子后必须重新铺铜检查，不能套用父版的回流结果。

## T2 Rev G

- [联合布局与分支重布](../T2_REV_G.md)以 `public/t2-f` 为父版。用 `moon run scripts/compile-t2.mbtx -- --rev-g` 重新导出并复核。评审命令仍以 `public/t2-d` 为选型基准。保留多版本的实际板文件及回填摘要。
- 先按起止层判断盲孔。另一半叠层上同网走线靠近投影孔盘时，不能自动把盲孔改成通孔。曾因此使 USB3_OTG0_SSTX1_P 穿过 I2C2_SDA。导出、回填与剖面显示共用同一份实际跨度，制造工艺仍需确认。
- 调宽要保留另一极性过孔的间距，短接试探路径要按 H5 实际孔壁复核。检查共享 USB-C 两方向、逐路时延增幅和未采样项。整板 DRC 通过不代表阻抗、装配和信号完整性通过。

- 引导点只是搜索约束。两段走线在引导点之前汇合会留下悬空线尾，端点测量仍会通过。保留 ETH1_TRX2_N 的回归例，并独立跑回填 DRC。不要并发运行两份高内存 KiCad 回填，本机有过容器提前退出且未生成 drc.json 的情况。
- 重新规划 HDMI TX1 与 TX3 时同时保留分支和保护器件接点。先按地孔覆盖范围筛选，再在局部以 10 µm 步长检查补孔空间。成对孔数均衡不等于换层顺序、支线或电气时延已验收。

## T2 Rev F

- [成组重布](../T2_REV_F.md)从 E 的实际走线和回填摘要开始。用 `moon run scripts/compile-t2.mbtx -- --rev-f` 创建独立目录。评审仍把 `public/t2-d` 作为选型和电容搜索入口。E、F 各自绑定直接前一版的板卡与回填摘要。
- P3 两个地焊盘的共用地孔挡住显示数据线出口。先拆分回流，再联合规划 DSI。每次移动铜后必须重新计算过孔索引。过孔剖面链接里的 `via` 是最终板的走线数组索引，不能沿用 E 的数值或只计算孔的序号。
- USB-C 两个方向共用走线，按 40 个事务搜索、42 个端点路径复核。过孔对称仍可能导致内层长度和延迟失衡。比较阻抗时一并报告外层采样长度，实测仍是未知。
- 调整 CSI2_CLK 时曾有过孔避让切断 RT5 狭颈。普通间距合格仍可能把平面分成孤岛。对 U12 至 C14 的 In2 走廊保留原孔位，并在所有机器复跑时强制回填检查。HDMI 树形布线如逆向重走主干，应保留一份中心线并重新检查所有支路焊盘。

## T2 Rev E

- 在独立仓库从 D 运行 `moon run scripts/compile-t2.mbtx -- --rev-e`。成品位于新建的 `_build/t2-build-*/source`。归档前核对 42 路、422 网、1,678 条路径并使用该版自己的回填。D 仍是原始电容搜索和触点评审的输入，不能把 E 路径当作 D 传给 `scripts/assess.mbtx`。该脚本在 E 已归档时自动追加 D → E。
- 信号试探路径不能污染后续搜索的占用图。禁用试探落铜，按已接受的真实几何复核。80 µm 差分网格独立于单端迷宫，后者的行跨度必须覆盖整个板宽，不能在 81.92 mm 处折回。调整线宽时从两侧复核 3W，单边优化可能给 MIPI D3 增加新风险。
- [Rev E](../T2_REV_E.md) 的 LM1 为试验装配，模型只验证有串联器件。X202 的 NC 选项和 C209 的 1.60 mm 空间假设尚未放行。保持 D 的低容量角点试验，不能用单个 50% 工况替代最差值。

## 时钟区域与差分层序

- [补充复核](../WOLONG_LAYERS.md)按端点路径比较铜层顺序。过孔数相同仍可穿过不同内层。X202 的焊盘外包框只作投影筛查，C256 供电走线按归档顺序核对，不能用两焊盘直线距离代替实际旁路回路。用 `moon run scripts/wolong-layers.mbtx` 复算。

## 多目标评审与 T2 Rev D

- 按[装配选型](../T2_ASSEMBLY.md)核对源 BOM。不能按 TBD 字符串推出采购数量，也不能把 ELF 规格别名当作厂商料号。LM1 不装会使射频开路，LE1 在供电支路。候选不改装配标记。反馈电阻两个端子的顺序可以互换，但不能把 FB1 与 FB2 混淆。
- 走线文件有反向重复和部分重叠。历史评分使用分段累加，跨板长度比较用 `@compiler.route_coverage` 的同层同网中心线并集。不能用长度去重结果重写铜面或取消阻抗复核。导出评审时同步更新两份选型 CSV 和 [Rev D 摘要](../T2_REV_D.md) 中的文件校验值。

- ELF 原始别名为空并不表示 FET3588-C 触点用途不明。按连接器编号和脚号查 [400 脚对照表](../../compiler/fet3588.mbt)，保留载板未接状态和旧档证据。P3:88 为开关机输入，手册未给出球位。不要将 101–104 固定焊盘算作电气触点。
- 对比时先判证据是否存在，再判单位、门槛和数值。门槛跨越优先于显示精度。MoonBit 把可选项直接写进 JSON 对象可能出现单元素数组，数值变更和模块元数据需要显式解包。D 版导出优先读取 robust.profile，父版本的 tree.profile 只适用于 C。
- KiCad 独立重覆铜可能改变 UUID 和导出的电源铜面轮廓，即使 DRC 与逐网连通结果相同。用同一次回填的 SHA-256 对齐铜面与评审记录，另核对几何变化，详见 [Rev D 复核](../T2_REV_D.md#本次评审归档)。
- 见[多目标复跑说明](../MULTI_OBJECTIVE.md)。先验证原板和历史版本，再从 C 编译 D。必须以 D 版回填铜面重跑三个 FP10 情景。D 沿用 C 的引脚和版图基线，三处 BOM 变更需要按明细比较。历史 tree 和 global 数据属于上游，D 的直接父版采用 robust.parent。
- R30 的 CAN0_L 焊盘在底面。C222 的 IO5 过孔向左会与焊盘重叠。保留移动焊盘与新增铜面的双向碰撞检查，斜线边界使用线段至焊盘四角的距离。走线加宽可能增加开关节点面积，必须与分段阻值、窄线长度分项报告。
- CA6 和 CB6 继承了父版 CFB0 的 10 µF 料号。回放时先用父版物料库解析替代料，再按 D 版名单核对三处电容变更。提前改写 CFB0 会使父版料库选择失败。
- 评审页由 MoonBit 生成，按需加载。只保留课程时间和摘要。布局候选先做几何筛选，最终方案另跑 KiCad。不要把候选通过、证据完整与生产放行混为一谈。

## MoonCast 电源复核

- [53 条逐项复核](../WOLONG_BOARD_REVIEW.md) 中 ELF 的 X2 物料说明与 VCC1V8_CAM 冲突。T1-U 与 T2-D 的 X202 沿用这条电源，型号待核。DSI D1 有同面穿越和框内换层。使用 `scripts/wolong-audit.mbtx` 重算坐标。T1-U 汇总缺阻抗字段时读取 Pairs 分段表，不能按零处理，也不要将分段长度差直接代替完整端点偏差。

- 卧龙会IT技术的六卷资料库与硬件何工的单卷分开校验。前者用 `--wolong` 从本机字幕重建 `knowledge/wolong.json`。合辑中会重复出现同一术语，只允许在指定章节内匹配唯一字幕。换源或校订时先复核时间码，禁止复制私有索引、原字幕、签名链接或媒体到 public。
- 热启动的小红书主页仅保留局部卡片，复扫验证需比较源视频标识集合。该批共 86 章。17 段无技术旁白，配乐可能被语音识别误写成广告或人名。重建时保留 tools/screen 中的逐段字幕覆盖，不能退回标题或自动识别。以【屏显】标记屏幕文字，以【画面】标记观察描述，核对字幕与案例来源一致。新增案例附到 wl_rules 末尾以保留评审链接序号，字幕编号应按新合辑重新绑定。跨版本评审的板卡数值来自原检查项，不得把课程建议升级为实测或用于抵消 HOLD。

- [复跑方法和边界](../POWER_REVIEW.md)。电源筛查的网络清单没有覆盖全部相机和音频电源。用独立补查保留原路由评分的可比性。比对开关电源时应保留重复焊盘，并用相同来源的输入电容。U203 的 XY 最近跨电源与地电容 C2 在另一面，不能代替 C211 做原位号对照。
- FP10 的 retain 以模型有效电容为基准。失效组合数不代表量产失效率。区分装配 HOLD、供电顺序的静态连线和实际时序。ELF 原载板与自动布线试验的报告不能混用。

## T2 Rev C and the ELF experiment

- See [the controls and results](../T2_REV_C.md). Run the ELF trial against the local carrier review file. Its digest differs from the original import. Check pad anchors and saved copper on that exact file. Only publish aggregates. The ELF router reserves In1 for ground and must never fall through to the T2 keepouts or In3 raster.
- Keep partial route lengths out of the score. Compare shared completed nets and explicit open branches. Larger spacing helped total opens but worsened GND and P26. The port CSV excludes four shared rails and can count one net at multiple connectors.
- Use `--rev-c` for the T2 compiler. Rev C inherits Rev B placement. The global moves still describe the original T2 to B transform. Use the tree parent and per-net rows for the B to C comparison. The ESP_TX escape just meets both limits with a 0.40 mm land and 0.20 mm drill. Preserve the nine thermal sites and the stencil windows.

## T2 Rev B floorplanning

- Run `moon run scripts/compile-t2.mbtx -- --global designs/t2-b.json` in a fresh directory created by the script. The source still uses T2 filenames. Publish only the reviewed output under `public/t2-b/`. Reusing a previous source folder can leave obsolete footprint variants in the archive.
- Preserve the parent T2 profile for elaboration. Read the actual outline from the exported ground boundary or the global result. Frame the six foils, cached sheet and hit test with the same height. The bank turn changes the physical left-to-right order, while pad 1 remains CAN_L.
- A greedy left-to-right connector pass can lose every legal rightmost mounting clearance. Propagate site constraints before beam pruning. Separate local copper islands on common planes. J40 branches must reconnect at their actual layer and trunk point. Keep the shared CAN3 ground escape with U21.
- J1 moves with the lower outline. A reused SOM12 dogleg can hit the ground pin inside the same footprint. Check internal contacts too. Feed C209 through the SOM12 plane and verify the new barrel after refill. Keep the fixed legacy legend coordinates on earlier T1 revisions.
- Run one KiCad refill at a time on the small Docker VM. Two concurrent checks exhausted its memory. Keep the board, ERC and DRC reports, copper hash and build record together. See [T2 Rev B](../T2_REV_B.md).

## T2 incremental PCB compilation

- Run `moon run scripts/compile-t2.mbtx -- designs/t2.json` from this repository.
  Keep the original KiCad source separate from the independently refilled copy.
  Only the source directory with a complete T2.compare.json and passing
  KiCad reports can replace public/t2. Leave public/t1-u unchanged.
- Keep T2 asset URLs and silks independent from the shared Rev U viewer.
  Via indices refer to a single export. Drop them across revisions.
- Direct bridges can overlap an incoming track, creating a shorter electrical
  path. Rewalk the endpoints. REFCLK showed 0.281 mm skew when bridged.
  STB has a third terminal on a pull resistor. Keep the full tree.
- Zero violations and an equivalent pin partition still leave the engineering
  limits listed in [the compiler report](../PCB_COMPILER.md). The app can
  explore the stored trials and export inputs. Only the native command routes
  a new board and validates its actual fill.

## MoonRend viewport

- Keep the local `web/moonrend-v1.mjs` release and the browser's
  `web/viewport/board_glb.mbt` loader together. Use `npm run test:renderer` after
  updating the renderer or re-exporting CAD. The five local boards use
  Meshopt-compressed, normalized 16-bit positions and normals with an
  eight-byte stride. Preserve node names, placement transforms and material
  names. A CAD reference such as P26 must still resolve on the copied scene.
- Dashed hypothesis links remain separate from measured geometry. The
  read-only CAD loader accepts only the packaged boards. The renderer never
  writes to the circuit model, fabrication data or physical hardware.

## Robot Console R01

- `cmd/console_electrical` reads the R01 DC fixture and uses the existing
  electrical solver for the power branches and two-pot stick divider. The
  open-screen and source-budget scenarios are static cases. Use the separate
  carrier PCB checker for copper and drill evidence, and source current and
  transient tests on actual hardware before release.

## ELF fabrication investigation · 1 December 2026

- `docs/ELF_JLCPCB_REPLICA.md` records the current **engineering hold**. Do not
  describe the generated Gerbers or BOM review as an order-ready replica.
- `scripts/export-elf-jlc.mbtx ORIGINAL_SOURCE_DIRECTORY KICAD_CLI` imports,
  cleans the three known outline fragments, independently compares originals,
  extracts all schematic parameters, plots CAM, checks drills/placements and
  packages a local engineering review. KiCad is explicitly the external plotting
  and DRC tool, while MoonBit owns extraction/comparison/packaging/UI. It does not order.
- Direct Altium CFB parsing is in `pcb/altium_*`. Header-excluded schematic
  OwnerIndex differs from the record array index by one, and binary records still
  occupy indices. Decode parameter values independently: a legacy byte in one
  field must not corrupt another field's `%UTF8%Name`/`%UTF8%Text` override.
- All 468 component transforms, 7,028 tracks, 1,534 vias and 2,073 original pad
  anchors/drills match. 43 component-owned vias become footprint pads. NPTH pad
  labels can disappear. Custom pad/slot/mask/fill contours still need validation.
- Original stack sum is 0.6237224 mm, including mask, and imported rounding yields
  0.6234 mm. Do not substitute 1.6 mm or invent a matching JLC stackup code.
- All 437 assembly positions have schematic parameters, plus 14 DNP and 17
  mechanical footprints. Internal stock codes are not manufacturer part numbers.
  P1-P4 socket identities, connector variants and supplier/package matching remain
  unresolved. Preserve DNP and do not guess LCSC numbers from footprint values.
- Actual CAM has eleven Gerbers, 1,663 PTH hits (20 slots) and 20 NPTH hits, all
  matching the derived board within export rounding. Full unfiltered placement
  export has 468 checked rows. These are structural checks, not full DFM.
- Latest screening has 259 reported errors. Repeated fresh imports produced
  257–259 entries, differing in zero-length-track crossing candidates and UUIDs.
  Retain each run's report/hashes. Do not suppress all thermal, hole,
  annular or mask findings to claim success. The zero-length-track crossing
  report needs a documented geometric disposition. M5-M8 outside-profile tooling
  and unmapped Mechanical 46 also require resolution before ordering.
- The app's Manufacturing review tab imports the local JSON and retains its
  source hash separately. Full native outputs and original vendor files remain
  outside Git/in ignored `_build`. Source queries, lab simulations and neck
  hardware behavior are unchanged.
- Verification passed: 105 JS tests, 50 native PCB tests, production build,
  all local/ZIP artifact hashes and negative tests using altered actual drills
  and an omitted actual placement row. Packaged browser imported the matching
  PCB/report, checked source binding, filtered parts and exported review data.

## Independent repository · 1 December 2026

- The checkout is `~/Workspace/moonwatt`, moved out of MoonRobo. Its remote is
  `git@github.com:vectie/moonwatt.git`. The existing `80ca469` history is retained.
  The former folder was untracked in MoonRobo, with no parent path history.
- The complete directory was moved, including ignored dependencies, build
  outputs and hosting configuration. A full local archive was taken first, and
  the moved tree matched the extracted snapshot byte-for-byte before the
  relocation-related documentation and export-path changes.
- Run MoonBit and npm commands from this repository, using its `moon.work`.
  `scripts/prepare-site.mbtx` exports to `_build/moonwatt-site`, avoiding a
  dependency on a parent checkout or output directory.
- The latest console R2, PCB fabrication and Rabbita changes are included.
  Keep the existing source provenance, license records and board identities.
- This remains an educational browser simulator. Moving the repository does
  not authorize hardware transport, servo writes, flashing or physical motion.
- MoonRobo's neck runbook is linked by repository URL, not a former relative
  parent path. Unrelated MoonRobo and MoonLink changes stay separate.
- Relocation checks passed: 48 JS-target tests, production build including
  ELF/ECB source checks, isolated export, and HTTP loading of the built page,
  JavaScript entry and ELF GLB. The pre-existing main package interface is
  unchanged, and MoonRobo's tracked working changes match the pre-move snapshot.

## Initial PCB reader · 1 December 2026 · bf3b085

- `pcb/` is a pure MoonBit evidence layer, and `cmd/pcb` is its native read-only CLI.
  It is separate from the browser simulator and adds no hardware transport.
  `docs/PCB_INVESTIGATION.md` defines its scope and remaining gaps.
- The existing ELF conversion uses KiCad 10 net names, whereas older board files
  use numeric net codes. Do not read the first `net` argument as a name for every
  version. Resolve code/name conflicts explicitly, and keep absent nets unknown.
- KiCad footprint-local positions rotate in the board's Y-down frame. Do not
  mirror back-side coordinates a second time. Pad angles are already board-frame
  angles. Raw decimal coordinates use integer nanometres. Arbitrary rotations
  round once, and that rounding is not manufacturing accuracy.
- Source offsets are UTF-16 units, not bytes. Preserve BOM/CRLF for source hashes.
  Appending isolated surrogate code units through StringBuilder corrupted emoji, so
  the parser now appends complete quoted-string runs. Evidence chunks reject
  surrogate-splitting boundaries.
- MoonBit Option ToJson uses array encoding. Explicit nullable conversion is
  required for the report's JSON null/scalar fields. Do not serialize Option
  directly into these contracts.
- Source queries preserve arcs, zones/fills, custom fields and evidence spans,
  but do not solve physical copper continuity. Net SVGs intentionally draw only
  supported segments/vias/anchors and line outlines and disclose omissions.
- ELF has 2,121 total pad records: 2,101 numbered plus 20 unnumbered. Earlier
  reports counted numbered pads only. The 40 P26 net assignments still match the
  existing CAD catalog. All investigation outputs remain in ignored `_build`.
  Do not commit vendor source or full-board derivatives without license review.
- Photo registration uses manually supplied datums and independent checks. It
  does not decode image pixels, identify components or infer verified nets.
  Actual photo calibration remains unperformed, and synthetic tests are not a real
  board measurement.
- macOS Quick Look generated a cropped square thumbnail for a rectangular SVG.
  The SVG itself rendered correctly in Chrome headless. Inspect an actual SVG
  render instead of treating Quick Look cropping as source-geometry evidence.
- Validation: complete JS suite, native investigation suite, production build,
  original ELF source replay, P26 compatibility check, OS hash comparison and
  rendered source SVG inspection. Photo transforms have synthetic coverage, and
  there is no independently surveyed real-photo accuracy result.

## Copper solver and in-app reconstruction · 1 December 2026

- Current entry: `/?inspect=pcb`, linked from the lab. `main/pcb_*` renders it, and
  `app/pcb_worker` invokes the shared `pcb/` engine. `main/pcb_browser.mbt` is
  browser I/O only. `predev` and production builds run `scripts/browser.mbtx`.
  A plain `moon build` leaves browser copies of the worker, viewport and
  catalog stale. Rebuild them together and run `npm run verify:browser`.
  The catalog is packaged from local JSON. Source files can exceed MoonBit’s
  text segment limits when embedded directly in a single string or byte array.
- Unlike the initial reader, `Copper` now solves conservative copper topology,
  draws real pad/void/fill geometry and constructs external-pin schematics.
  The legacy `Board::net`/`net_svg` remain declaration/anchor views for callers.
  API and app behavior are documented in `docs/PCB_INVESTIGATION.md`.
- Do not union equal labels or repeated pin numbers. Only same-layer overlap
  and modeled plated barrels create edges. NPTH/voids, blind-via stack intervals,
  custom fragments and saved zone fill all matter. Doubled polygon-hole bridges
  are serialization cuts, not zero-width copper. Unsupported geometry is typed
  internally and freshly serialized, so callers cannot alter coverage by editing
  a returned JSON issue.
- Large ground fills require contour row/edge spatial indexes, not nested scans
  of every polygon edge. Near-contact candidates on regions already connected
  by another proven path do not make topology indeterminate. Unresolved contacts
  and record-overflow/resource limits must never become a pass or a definite open.
- Full ELF: 15,819 copper regions, zero omissions, and all 412 named nets connected
  in saved source geometry, with no detected cross-net contacts. Deliberate
  copies lose continuity when a real UART segment or via is removed, and a TX–RX
  geometric bridge produces a short. Original source remains unchanged.
- A real assembled-ELF photo was registered using four source-identified mounting
  centres and two withheld checks. Use **pad centres**, not footprint origins.
  A reviewed M17 marking fixes a rejected fit without changing its 0.8 mm limit.
  Worst check residual is 0.6522 mm, while local header uncertainty estimates are
  about 1.64 mm. This is not an independent dimensional survey.
- Photo reconstruction now supports reviewed pads, visible-trace polylines,
  source-backed geometric links and separately displayed hypotheses. Hashes and
  unique coordinate matches prevent mixing source/photo cases. Hypotheses never
  enter the accepted netlist. Hidden SOM/occluded wiring remains unresolved.
- Browser RGBA decoding is a platform API, while candidate extraction and reconstruction
  remain MoonBit. Candidate metal/silkscreen regions are not identified parts.
  Evidence metadata autosaves by image hash, and reimporting bytes is required after
  reload/worker cancellation. Changing source invalidates the result and never
  silently changes the photo project's bound hash.
- Rabbita file inputs must use `input_type=@html.File`. A `type=file` custom
  attribute is overwritten by the builder's default Text input. Raw SVG insertion
  uses only our XML-escaped generated content, never an uploaded SVG. Keep that
  boundary and its escaping tests when changing rendering.
- The small public ELF UART excerpt is explicitly scoped, so it cannot establish
  whole-board clearance/short absence. Complete CAD, photos, reports and mutation
  copies stay outside Git or in ignored `_build`. No hardware transport was added.
- Validation: 96 JS-target tests and 43 native PCB tests passed, and the production build
  bundles the worker. Packaged-browser testing imported the full original ELF,
  audited all 412 nets, inspected P26 source spans, reconstructed the real photo
  case and downloaded the audit, schematic SVG and netlist. Reload restores the
  exact-photo evidence ledger. Missing source fails clearly and reimport recovers.
  Light/dark layouts and the console error log were checked. The browser viewport
  override returned a 1280 px document despite requesting 390 px, so narrow-screen
  CSS was reviewed but a real mobile viewport was not visually verified.

## Real-board investigation priorities · 12 December 2026

- [Product review](../MOONWATT_PRODUCT_REVIEW.md) records proposed work.
  Keep physical pad identity when crossing views. The ELF catalog has 21
  repeated nonempty reference/pin pairs. P18:E1 alone covers two lands with
  distinct DRC locations. A component lookup cannot disambiguate them.
- In the saved review, all 514 DRC error-item references resolve to 243
  distinct UUID declarations in the matching derived file. Restrict lookup
  to its exact digest. The two ELF conversions have different P26 UUIDs
  despite matching pin assignments and board anchors. Never transfer
  reviewed conclusions to another file solely on that match.

## Board workspace implementation · 12 December 2026

- See [workspace guide](../BOARD_WORKSPACE.md) and
  [regression results](../BOARD_WORKSPACE_PLAN.md). Run the portable check
  with `moon run scripts/verify-board-workspace.mbtx`. Local fixture arguments
  also exercise ELF review, saved fills and the two-layer console package.
- Rabbita captures links by default. Use `escape=true` on links crossing
  application entry points. Test an actual click and read the destination
  state. Opening the href directly missed this failure.
- A design reload invalidates physical selection. Preserve the independent
  front and back photo projects, but recompute their checks. A different
  source can never inherit a previous decision by reference or net name.
- KiCad's metric drill output can fall on the opposite side of a rounding
  tie. Preserve the exact event delta and the independent residual and
  tolerance counts. A different event is a review prompt, not a waiver.

## Board workspace follow-up · 12 December 2026

- [Post-refactor review](../MOONWATT_PRODUCT_REVIEW.md#after-the-seven-phases)
  records open issues against `e69b408`. The full ELF GND island is connected,
  but path search reads the first 1,000 report edges. Both P26:6 to P18:E1
  walks hit the report limit. The default endpoint pair succeeds and would
  miss this regression. Keep both E1 spans in the next route test.
- The copper index distinguishes those lands. The photo ledger still keys
  marks by reference and pin. Two different pixel marks with the same pair
  fail before registration. Use a synthetic ledger to test this independently
  of photograph quality. Do not rename the physical contacts.

## Workspace v2 · 12 December 2026

- The [v2 results](../BOARD_WORKSPACE_V2.md#results) supersede the two gaps
  above. Keep the contact graph independent of the serialized report. An
  actual joining contact has a witness. A union-find parent can skip it.
- A net and layer alone cannot identify a pending analysis. Switch between
  the two E1 destinations mid-request to test this. A picked span and its
  related finding have different scope. Keep the original selection and
  traced net through a case reload, even for paired findings.
- Preserve explicit mark IDs before editing legacy labels. Recheck the
  image, side and source before binding. A parts candidate can be removed
  locally without modifying any position or supplier record.
- The production check uses the worker and browser together. Render full
  experiment reports only when requested, especially on plane nets.

## Circuit investigation · 12 December 2026

- The [v3 checks](../BOARD_WORKSPACE_V3.md) address the
  [post-v2 findings](../BOARD_WORKSPACE_NEXT.md). Resolve supported groups
  before joining manual paths. A chain of individually plausible links can
  still join contradictory source anchors. Preserve disputes in the ledger.
- A route can survive a net split or a short. Use the [branch fixture](../examples/three-land-branch.kicad_pcb)
  and [paired case](../examples/three-land-branch.case.json) to check both
  scopes. Blanking an edit preserves surviving UTF-16 offsets and lines.
  Keep the byte deletion used by legacy whole-net trials for digest replay.
- Cache a single graph per immutable board and current net. Reuse a drawing
  only if its layer still matches. An edited copy and a candidate revision
  own their own geometry. A missing TX track can break the route while all
  single-terminal observations still agree.
- A DC comparison holds the drive constant. Resistances typed before a
  removal are inactive. A v2 envelope can contain either version of the
  calculation. Preserve the old high-impedance baseline for legacy trials.

## Simulation coverage review · 12 December 2026

- [After v3](../MOONWATT_SIMULATION_REVIEW.md) records the unmodified
  catalog at `ef0e23b`. The solver sees 108 of 173 intended ELF resistors.
  All 65 skipped rows have an explicit 1% suffix. An empty solver issue list
  cannot detect omissions made before the solve.
- Use R29/R32 at NetR29_2 to distinguish missing model inputs from a
  floating node. Preserve raw values and DNP state. The PRX100 missing
  values and S3 missing internal pins require different evidence.

## Simulation and replay · 12 December 2026

- [Workspace v4](../BOARD_WORKSPACE_V4.md) resolves the 65 omissions above.
  Keep the catalog and inspector on the same passive reader. Test the
  entire suffix, including spelled ohm units ending in m. The same
  physical pad can appear in both columns. Selecting it again must keep
  the active edits. Reset is a separate operation.
- Use the land offset and source hash when rebuilding a trial. Only the
  selected island supplies neighbors. Never infer ground on C71 from
  the synthetic RC example. The cut TAP fixture deliberately keeps the
  same net label on both sides.
- Large-net paths can carry valid steps and an empty SVG. Ask for the
  drawing on the same graph without clearing the trial. Compare browser
  latency separately from serialization time. The v4 payload reduction
  did not produce a measurable improvement in the paired browser run.

## Model scope review · 12 December 2026

- [After v4](../MOONWATT_MODEL_SCOPE_REVIEW.md) records the v4
  one-island boundary. R37:1 appears floating while R37:2 reads 3.3 V.
  R36 is on the next island. Keep the selected physical land distinct
  from the electrical node when extending the model.
- The shared and split TAP fixtures differ by one supply segment. V4
  permits opposite far-pad voltages in both. A copper-bound solve must
  distinguish those cases. Preserve independent boundaries in v4 replay.
- In v4, loading and rerunning a case did not import its trials into the
  export. A different probe cleared draft settings. Keep the original case
  when continuing a study. Measure cold base drawing and repeated island
  data separately from the warm route.

## Copper-bound studies · 12 December 2026

- [V5 results](../BOARD_WORKSPACE_V5.md) include the optional local ELF
  regression. Run it with `MOONWATT_ELF_REVIEW` set to the derived board.
  The public TAP and two-hop inputs exercise the same model without ELF.
- A source offset identifies a land only within its board. Discard island
  membership and probe drafts on import. A new selection must preserve
  historical settings on return. Converting a legacy model is an edit.
- Hash the saved envelope before expanding baseline references. Rerun on
  fresh source geometry. Imported history remains separate until the user
  opts in. An observation cannot supply a missing electrical boundary.
- The overview uses enlarged markers. Full export always uses the selected
  net and layer on the original drawing. Check both P18:E1 source lines
  when changing the worker or rendering.

## Independent board views

- The default route opens the library without importing a board. The
  three explicit view routes share one session. A direct view link with no
  source uses the UART excerpt. A reload with `source=local` must ask for
  the file again. Keep pending lookups independent of the mounted page.
  Preserve `?lab=1`,
  `#workspace=…`, `?inspect=pcb` and `?console=r2` when changing startup.
- A footprint origin can lie outside the board. Place mounting holes at
  their transformed pads. Check ELF M1, M3 and M4 in the top view with
  the core hidden. In copper, a segment can cover the tiny P4 pad and
  intercept its clicks. Check both directions of P26:8 and P4:21.

- The ELF top is rotated 180° in the catalog relative to KiCad XY. The
  bottom flips rows. Check P26 pins 1 and 8 in both views. Focus R37 on
  the underside. Restore both camera position and orbit target on remount,
  including the delayed CAD-ready and resize events.
- Resolve a reopened probe from its source offset in either component
  column. A right-column probe cannot inherit the left reference. Check
  both digest and request before displaying a delayed worker result.
- Combined copper must paint filled planes first. Late plane fills conceal
  fine traces. The faint display layer has no selectable evidence and stays
  out of the downloadable drawing. Keep label transforms scoped to the
  drawing so that flipping a board never flips toolbar icons.

## Saved case replay in the board workspace

Reproduced in the production previews of `26d6f7e` and `6212578`. Import
`docs/examples/three-land-branch.kicad_pcb`, open Investigations →
Saved cases and load `docs/examples/three-land-branch.case.json`. Rerun
either experiment. Both reproduce, but the screen switches to Compare
revisions. Select Saved cases again to see **Reproduced · fresh result
matches** under the chosen experiment.

`PcbInspector::receive_trial` in [pcb_trial.mbt](../../main/pcb_trial.mbt)
selects `compare`. The [board workspace](../../main/board_library.mbt)
renders that tab with `include_cases=false`. The rerun result remains in
the journal. The automated replay checks cover the calculation. Check
where the result appears separately in the browser.

## PP002111.02 photo reference

The back screenshot already faces the viewer. Keep both surface drawings in
the original full screenshot coordinates. The mounting correspondence in
[geometry.mbt](../../reference/pp002111/geometry.mbt) handles the reversal
once. A second mirror, or using the standard underside camera azimuth, puts
the connectors on the wrong edge. Verify J2 is upper left on Bottom and
that U3 projects close to U7. Keep label planes inside package bounds so
transparent text margins cannot intercept clicks intended for neighbours.

A reference session has a board without a loaded KiCad source or robot
catalog. Its local pad names and dashed proposals cannot establish continuity.
When testing a switch from ELF, complete the outstanding source selection
before changing boards. The desk ignores board changes during that read.
See the [photo study](../PP002111_REFERENCE.md) for the overlay and export checks.

The [pin research](../PP002111_WIRING.md) has a separate selection field.
`U7:P8` is a conditional DRAM ball, while `F1:P8` is a photo land. A
package lookup must leave the inspector's copper pin and probe empty.
Changing the assumed pin-one corner should move only the estimate.
In the two H6 comparators the PCB codes differ from PP002111.02, and
the WM232 functional diagram refers to a battery. Do not import that
diagram into the processor study.

For the PP002111 pin map, a package terminal can have a local candidate
and appear again in an independent rail comparison. Never union these
collections. Search U5:10 and check that Verified hides the PLL branch
in both views. For DRAM.VDD2, changing only U3 from SW to NE
moves the back-photo offset from (+2, 0) to (−223, +65) px. Preserve each
body's assumed corner across endpoint changes. The CSV always uses defaults.
J2:B3 and J4:C6 are geometry checks and must keep both net fields empty.
The Samsung package height and ball pitch are different dimensions. Use
the 0.50 mm pitch from the dimension drawing for U6.

For the [DJI study](../PP002111_WIRING.md#dji-study-in-circuit-and-copper),
Microchip's schematic checklist separates U5 pins 10 and 17 from 21/50
through two different ferrites. DC continuity across a bead does not collapse
the circuit nodes. AMD's core/BRAM condition can involve two pins on the
same package. Retain endpoint identity when following a tie.
F3 is empty in the photo. Keep ACT8846 functions in the comparison overlay
even if one rotation scores well. Check SE N2 versus NW S11 for SDA.
The port search should change when the assumed source rotates and leave
the contact unassigned. Never use a kit connector ID to name a local pin.
Keep H6 ball assignments and verified nets empty without new evidence.

For the [PP002111 probe guide](../PP002111_WIRING.md#probe-guide) use
full screenshots with their margins. A projected point is never a second
sample. The (674, 1571) spot projects near a ceramic body and the two
H04 discs differ in size. H01 and H04 need their adjacent controls.
The second F2 diagonal approaches A2 on the upper row. B1 belongs to
the lower fan-out. J2 springs, tails and connector drawing centres differ
because of viewing angle. Use the independent surface sites for aiming.
Keep U5 NW and U4 SE as explicit conditions for the cable sweeps. Opening
the opposite photo in the probe guide must preserve the active pair.
Keep the simulator probe, electrical nets and H6 ball map independent
of all surface checks and worksheet rows.

The PP002111 [reading log](../PP002111_WIRING.md#recording-and-comparing-readings)
keys a pair by the two physical sites, independent of direction and the
word “Custom”. Swap the raw direction values when reopening it in reverse.
The original lead order remains in the JSON. The worksheet uses the order
shown in its A and B columns. A low control at H08 must weaken an otherwise
promising H01. Restore and merge raw readings only, recompute findings on
each change, and keep them out of Verified and the solver. Local storage
depends on the port. Test reload, deletion, missing-only import and a
one-direction custom entry. A custom entry has no preset route ID, so its
editor must restore both site IDs directly.

## ELF power study

The built-in board uses a small UART file. [Power](../ELF_POWER.md) has a
separate, lazily loaded reviewed carrier bundle. Keep the two digests,
offset spaces and selections independent. A cap's supply pad can be 1 (C35)
or 2 (C9). U4:8 is repeated, so the nearby C22 has the unique VIN probe.
GND anchors at beads and fuses are chosen references. The copper walk
proves one geometric connection, without establishing current distribution.
DNP pads can have real copper. Exclude C142/C143 from nominal capacitance.
The PHY and codec internal sources are hypotheses even when their bypass
paths are complete. Check the RTC alternate input when suppressing them.
The 3D overlay follows the carrier rotation and uses the same front datum
as the pad projection. Avoid using footprint centres in place of lands.

Regeneration needs the exact review file and matching assembly ledger.
A fresh import can have new identifiers and offsets. Compare against the
originals again before adopting another digest. Verify the built-in view,
a return on In1.Cu, C9 focus, changing the rail in Circuit, and closing
Power to recover the original P26 selection.

## ELF scope

[Stage 01 and 02](../ELF_SIMULATION.md) run in the inspection worker. Keep
the simulated samples separate from observed node trials, source edits and
hardware. The full-file check uses MOONWATT_ELF_REVIEW and the existing
review digest. The shipped UART excerpt does not contain the power chain.

Each populated shunt gets its own branch. Assigning one part's ESL to an
entire bank made U4 switch edges distort U3 feedback and gave step-size
dependent peaks. Check at 60 and 120 MS/s. U3 needs R21 and C16 in the
feedback solve. U4 needs average feedback control as well as ramp sensing.
A load channel changes meaning when the stepped rail changes. Recompute it
and clear the held trace at that transition. Preserve extrema for rendering
and use raw samples for the cursor, statistics and CSV.

## Three-board power studies

[Stage 03](../STAGE03_POWER.md) uses PRX PDF page numbers, which lag
the printed sheets after the missing sheet 06. J9 supplies bank 35 and
J10 supplies bank 34 in the source graph. The BANK15_VCC3V3 suffix does
not determine the J25 position. Keep the jumper assumptions out of the
base graph. C97 uses digital ground while C98 and C99 use XADCGND across
FB2. Classify the return before constructing a capacitor branch.
C19 and C22 on PRX are starred options with unconfirmed assembly.

A positive header can have several suggested returns. Use the full pair
to select a comparison. S3.MODULE mirrors header labels and has no verified
physical supply pin. Never draw catalog overlays as measured copper.
The 3D view and the original desk selection use separate focus state.

## ELF scope imports

- Read [the bench guide](../ELF_BENCH.md) before interpreting a waveform.
  The P26 pin map does not establish available current. The sample is synthetic.
  Never mark a board or a rail verified from a file declaration or a fit.
- Scope data belongs to a pad pair. Changing either pad invalidates its
  alignment and fit, even on the same rail. Only simultaneous current from
  the actual branch can drive its replay. A second voltage record should
  remain independent of parameter estimation.
- MoonBit serializes a present optional value as a one-element array.
  Use the ordinary worker encoding internally and scalar-or-null fields
  in the portable comparison report. Keep both file hashes on a second run.

## ELF power integrity

- Build the reference plane before serializing the path bundle. Map to JSON
  conversion copies its entries. Otherwise fills outside the selected paths
  disappear. Projection tests cover overlapping fills and sub-sample slots.
- Position P26 power markers at the PCB pad. The raised 3D pin tip causes
  visible parallax when comparing the projection to the copper view.
- Recompute capacitor spans for both pads whenever the scope changes pairs,
  even before a CSV is loaded. Keep XY distance, capacitance retention and
  added ESL explicit as modeling assumptions. A gap near P26:2 can be normal
  through-hole clearance. It cannot establish a broken return.
- Compare only within the aligned capture window. Preserve CSV provenance
  separately from simulated impedance and leave missing readings unknown.

## T1 Compute Rev A

- [Rev A](https://github.com/vectie/moonwatt/tree/18fdd9a/public/t1) follows MoonLink R03. Do not substitute the
  earlier four CAN-FD trunks. CAN2 and CAN5 have two sockets each and
  intentionally omit local termination. The two-controller UART design is
  a proposal, independent of the NXP bench hardware.
- P1–P4 use the original front-view rotation, four anchors per socket and
  preserved pin numbering. Fan ground vias away from the USB escape lanes
  and P3 input contacts. A clear track centre does not imply via clearance.
- Keep R3/R4 unpopulated until the SOM UART bank and sequencing are proven.
  A pass on passive symbols establishes connectivity only. Check both the
  net labels and the physical programming supply paths separately.
- Regenerate public/t1 with cmd/t1_export. The review script works in a
  scratch directory so KiCad can save fills without rewriting deterministic
  MoonBit output. Use a space after each library table type. Without it,
  KiCad 10 skipped both tables. Use numeric fill IDs to resolve geometry.
- Rabbita links to the T1 application and its file downloads must escape
  local routing. Exercise entry from the library, lifting the SOM, switching
  to an inner plane, CAN2, over-budget edits, narrow BOM and a ZIP download.

## T1 Compute Rev B pilot

- [The B carrier](../T1_COMPUTE.md) supersedes A's voltage links. P4.21/23
  are 3.3 V UART9_M2. P3.87 has a weak pull-up. R14 separates U5 EN loading
  from U6 during startup. Check the actual boot device tree and missing
  PCIe3 reference clocks before interpreting a silent boot as bad power.
- Courtyard DRC misses parts underneath a pluggable module. Test the entire
  50 × 68 mm projection. Keep M2 and M3 NPTH libraries distinct and match
  1.50 mm stack height with actual standoffs. The 1:1 SVG includes a ruler.
- A missing B.Mask layer can silently drop the entire rear solder mask from
  CAM. Require six copper layers, two masks, top paste and legend, outline,
  separate drills, and the same refilled board hash for CAM and copper.
- Run the M7 verification and accelerated protocol simulation before
  repackaging firmware changes. Retain the original host timing failures.
  A virtual CPU has no real UART/FlexCAN or hard real-time guarantees.
  Re-run the PCB review after editing the guide, since it is bundled.

## T1 inspection sheets

- The six-layer net map and the outer-layer layout share the same front
  datum. Load actual even-odd refill paths on inner-layer deep links and
  layer changes. Neither SMD lands nor outer traces belong on inner sheets.
  Count plated through features once in the combined view, exclude NPTH
  holes from copper counts, and keep J3 pin S1 circular.
- Keep low-zoom stroke enhancement in the viewer only. The exported SVG
  must drop interactive highlights and include its own legend. Exercise
  the U12.6 to CAN2_L selection across tabs and verify the layer split in
  [the workspace guide](../BOARD_WORKSPACE.md).

## Evidence-aware board drawings

- The default ELF session owns only UART offsets. The separate power
  study has its own digest and region IDs. De-duplicate path and projection
  segments by review ID. A matching full local PCB replaces both excerpts.
  Preserve source offsets for duplicate pad names. Keep full-board source
  and rendered derivatives local.
- Some ELF installation-hole origins are off-board. Bound the footprint
  from rotated pads. Paint drill voids above the underlying copper, including
  in two-sided overlays. The catalog and path-bundle tests compare all 353
  power anchors to within one micrometre.
- The PRX100 U7 catalog uses overlapping perimeter points for logical pins.
  Index its 676 ball names as a logical matrix. S3.MODULE mirrors are
  distinct from the 44 photo labels. Do not feed guides, nominal pitch or
  estimated bodies into the copper solver or infer a layer from them.
- Exercise both views with the local ELF review, two-sided and single-layer
  exports, isolated UART RX, S3 header label picks and the PRX schematic
  handoff. The default test set reads tracked board catalogs. Set
  `MOONWATT_ELF_REVIEW` to include the whole carrier test.

## PRX100-D and S3 source reconciliation

- [Source review](../BOARD_SOURCE_REVIEW.md) supersedes the prior blanket
  classification of 44 photo labels. Only 21 are used as readable legends.
  Keep 23 header assignments and 39 module ports inferred. J1:21 is a
  carrier 5 V contact. Never synthesize a 5 V module endpoint.
- PRX silk reads V1.2. The 2020 PDF name says V1.1 but both title blocks
  say DDRV1.0. Preserve the 2021 graph. The Q19 and C33/U9 changes affect
  connectivity. The four ODT changes only rename a net. Run the MoonBit
  comparison against both bookmark trees and the archived MIG file.
- The YD Altium drawing is a size model. Set `MOONWATT_YD_SIZE` for the
  optional real-file test. Keep its geometry separate from the user's S3.
- Original photos have equal dimensions. Match the hash before loading.
  Use portrait coordinates for S3 and rotate the PRX JPEG 90° left.
  Photo fragments never enter regions, lengths or continuity. The SVG
  export must remove the local image. Vite preview on 4327 serves dist,
  so rebuild the production package before visually checking changes.

## T1 Compute Rev C

- B stays in public/t1. Use `--rev-c public/t1-c` with cmd/t1_export,
  and `--rev-c` with scripts/review-t1.mbtx. That review packs
  docs/T1_REV_C.md. Only the winning route has refilled and audited CAM.
  Keep the revision in URLs, SVG extents, downloads and lazy copper fetches.
  The shared host loopback remains a B-era software run.
- The B SLEW detour was caused by routing CARRIER_EN across the CT
  escape first. Reserve the short CT path. Keep both CAN bypass supply
  and ground pins on direct copper to their cap before the plane vias.
- Measure signal-to-ground transfers and refilled plane coverage separately.
  A shorter board can have less uncovered trace but a higher fraction over
  antipads. Do not report the reduction in trace mm as a power saving.

## T1 Compute Rev D

- Read [the review](../T1_REV_D.md). D lives in public/t1-d. Preserve the B/C
  six-layer projects. Use `--search-d` to reproduce the 16 placements and
  replay the selected index in the exporter. Only the chosen board has an
  independent KiCad refill, schematic parity check and copper readback.
- Keep board coordinates front-view on both sides. Flip rear SMD pin positions
  once at placement. KiCad library modules are front-side definitions. The
  0402 DNP orientations and compact 0805 need distinct library names.
- D references In1 and In6. Check through-hole courtyards on both sides
  and respect the fixed P4 ground barrels when moving U12. Preserve the
  RT5 region beneath the rear CAN bank and the AUX5 connection to C5.
- D uses its own rail budget and G474 bring-up plan. Never show B/C M7
  loopback results, module sockets, six-layer CAM or top-only CPL for D.

## T1 Compute Rev E

- [Rev E review](../T1_REV_E.md) retains D's outline, connector datum and pin
  assignments. Use `--search-e` and `--rev-e` with cmd/t1_export. The review
  script checks the regenerated files against public/t1-e before KiCad
  refill. Only the selected trial gets independent refill and net readback.
- Keep D's rear H/V names for passives with pin 1 on the right or above.
  Reversed lands need a separate library module. Using power group names
  to distinguish the rotations also renames D's unchanged MCU bypasses.
  Replay all four revisions when changing shared footprint code.
- Use each revision's own filled ground faces. Fixed polygon boundaries do
  not imply identical voids after changing drill positions or diameter.
  The control comparison covers TX, RX and STB only. Keep CAN_H/L, long
  IMU links, holes intersecting SMD lands and bench limits visible separately.

## T1 Compute Rev F

- Read [the F review](../T1_REV_F.md) before using the layout. Run
  `--search-f` against the preserved E geometry. Regenerate the selected
  `--rev-f` project, then run the review script with the same revision.
  F keeps the pin graph but moves J5, U1 and SWD targets. Recheck harness
  and test fixture clearance even when comparing identical board outlines.
- The A* search may start a branch on an existing barrel of its connected
  tree. Keep the CAN and fixed USB routes separate. Preserve existing
  return barrels before relocating isolated plane drops. Refill before
  comparing ground gaps. IMU and AB local gaps can increase despite a
  lower board-wide total. Compare IMU_CS with both monitor branches intact.
- For the board carousel, B/C use the joint C report. D onwards load each
  refill only for the requested comparison history. E's delta uses D and
  F's uses E. Keep the selected revision last when building the panels.

## T1 Compute Rev G

- See [the G review](../T1_REV_G.md). Build from the native F route,
  compare it with public/t1-f, then run --search-g, --rev-g and the
  independent review. Keep F and G reports separate. TP11 moved.
- Never merge a socket barrel that another branch uses. A raster endpoint
  at (60.6, 36.2) mm lands on the P2 ground via at (60.5, 36.2) mm.
  Coordinate equality alone missed that dependency. Retain both the J5
  contact and the upstream pull-up branch when changing IMU_CS.
- The 25 µm local check uses only the six IMU and peer signals and round
  drilled contacts. Preserve the 200 µm series for comparisons across
  B–G. An antipad creates a sampling gap even when a via has a close
  ground return. Neither check measures current distribution.
- Paint pad copper and return guides before via annuli and drill voids.
  Otherwise a via in U20:19 appears solid at high zoom. Test both return
  targets on AB and check the saved SVG key. Production preview uses dist.

## T1 Compute Rev H

- See [the six-layer review](../T1_REV_H.md). H is an onboard design with
  rear SMDs, nine supply pours and In1 / In4 reference planes. Do not infer
  an eight-layer board from onboard parts or reuse B/C's six-layer CAM.
  Keep G as the frozen eight-layer comparison. Reproduce with --search-h,
  --rev-h and the independent KiCad review using --rev-h.
- Check the FP18 tongue to U22.G8 after each refill. G9's antipad severed
  the first split. Inspect both sides of each candidate fan-out, including
  rear capacitors and SWD lines below the top-side VIO test point. A
  drill outside a pad is weaker evidence than a clear annulus. Widening
  all lands to 0.45 mm breaks fixed signal-to-pad clearances.
- When entering Layout from a scrolled comparison, wait for the new SVG
  before measuring and recentering the pad. Inspect B3 and R9 as well as
  the In2 and In3 links in the production preview. A selected via on the
  other inner layer need not have a pour on the requested layer.

## T1 Compute Rev I

- Reproduce [Rev I](../T1_REV_I.md) with --search-i, --rev-i and the
  --rev-i review. Preserve the H export. A 450 µm via still drills at
  200 µm. The 135 µm pour gap keeps a 360 µm nominal antipad radius.
  The full H enlargement screen includes the IMU_CS / GND via pair.
  Its 42 pairs include the 14 signal-pad pairs in H's restricted screen.
- Moving a barrel off a capacitor land must preserve the short lead to
  the capacitor. Test the filled PCB. Widening G9 without checking the
  new position of its antipad can pinch the G8 FP18 branch to 240 µm.
  Compare on the common expanded window and check the core ground
  barrels on both adjacent layers. A distance guide is not a current map.
- Count identical DONE and TDI segments once when comparing real routing.
  The historical H report keeps its original totals. In the calculator,
  keep TG155 and Kelvin testing enabled on both tiers. Only the difference
  in the small-via fee is relevant. Confirm the actual 0.20/0.45 combination
  during factory review. Both online forms group several combinations.
- The archived H BOM RFQ row inherited the D–G eight-layer label. The
  H PCB has six layers. Preserve the historical files for comparison
  and use I's corrected RFQ row when requesting six-layer quotes.
- Return selection inside Layout also needs an after-render focus command
  when the view and layer stay unchanged. Check the last L8 guide after
  opening F11. Hide the rear reference text during core inspection so
  CF06 does not obscure that pair. Footprints can be toggled back on.

## T1 Compute Rev J

- See [Rev J](../T1_REV_J.md). The I polygons for FP18 and FP10 overlap
  near LP0. Refills can change which rail owns the strip. The J source
  separates the boundaries by 200 µm and checks both rail sections again.
- Keep Rev H's clearance default tied to the actual test radius. A fixed
  325 µm same-net margin changed H replay and pushed I's U23.20 escape
  into the EP keepout. Rebuild the earlier revisions in regression tests.
- Test raw barrel intersections and solder windows separately. The EP
  remains solid copper. Verify both KiCad top plots, including the library
  footprint and all 16 windows per layer. Keep the nine thermal vias.
- In J, the TDO and PG2 probe lands face the rear. RF0, RF3 and RP22
  change sides too. Use placement.csv and inspect the target side.

## T1 Compute Rev K

- Reproduce [Rev K](../T1_REV_K.md) from the archived Rev J geometry.
  J3 uses the GSB311131HR top-view board edge and shell datum. Do not
  carry over P8's board edge offset. Check the relocated pin 7 against
  both bottom D traces and confirm finished hole tolerances separately.
- Compare FP10 ball escapes, capacitor leads and probe stubs separately.
  TP_OUT0 moved by 700 µm. Ground leads terminate on specific barrels,
  which can differ from the nearest ground to each core via.
- Re-run the paired section analysis across series parts after edits.
  The J3 breakout has a different width and gap from the main trunk.
  The J profile is preserved in its own directory. KiCad setup stores
  the K stackup, but actual impedance still needs coupons.
- The sidebar strips the Rear prefix before matching component groups.
  Match FPGA bypass after normalization to avoid the old regulator note.

## T1 Compute Rev L

- [Rev L](../T1_REV_L.md) keeps K contacts and routing centres. CP01.1
  has a segment pointing into its pad, sharing the FP10 via with TP_OUT0.
  Resolve both endpoint orientations before assigning a capacitor loop.
- The two independently refilled FP10 contours differ slightly even with
  identical polygon vertices and hole centres. Use each board's own sheet
  for the final comparison. The 150 µm search mesh is a screening model.
- LP0 sets PWM ripple and average slew limits. The dynamic source branch
  already includes assumed closed-loop impedance. Adding the entire
  inductor there again will change transient and sweep results.
- The 36 µs FP10 scope uses its own load and ripple windows. Do not use
  the older 180 µs bench excursion routine or promote simulated runs to
  measurements. The 2–3 MHz anti-resonance remains above budget.

## T1 Compute Rev M

- [Rev M](../T1_REV_M.md) defaults to a 1.4 A excursion in Scope.
  Use identical drive parameters for both revisions. The archived L page
  still compares K and L at 1 A. The L peak at 2.371 MHz is a log sample,
  while a 5 kHz grid finds 2.345 MHz. Check the entire band after edits.
- CFF0 bridges FP10 and FB0. It belongs in the feedback divider only.
  Exclude it from the shunt bank, total bypass capacitance and ground
  contact audit. Keep the normalized divider in both frequency and time
  solvers, including its history during slew limiting.
- The simulated return ratio assumes the same source dynamics for both
  inductors. Never read it as measured loop gain. The local bank and
  47 pF value still require bench validation. Heavy load dip exceeds the
  20 mV study budget. Keep the review package on hold.

## T1 Compute Rev N

- [Rev N](../T1_REV_N.md) retains M as the 47 pF reference. N uses 100 pF.
  At 1.4 A, compare excursions against the 0.4 A idle mean. The absolute
  minimum is below 980 mV even when the step dip passes 20 mV.
- Use the 401-point linear sweep for 100–500 kHz peaks. The 241-point
  log graph samples 273.842 kHz, missing the exact M and N maxima.
  Reduced C passes at 270 kHz but exceeds 20 mΩ near 307 kHz.
- Only CFB0 returns through DAMP0 and RDM0. Include the extra lead and
  package inductance once and keep fixed R separate from MLCC ESR.
  Opening the capacitor also removes the series path. Preserve the M
  derating control in the sensitivity report. N's bias, ESR and loop
  assumptions need measurements before the engineering hold can lift.

## T1 Rev O · FP10

- Keep the regulator setpoint, absolute U22 voltage and idle-relative dip
  separate. Reverting only RP01 to 5400 Ω fails 980 mV with a dip under
  20 mV. Include the upper limit and the divider ratio over temperature.
- Align PWM phase at the load edge across clocks. The assumed response pole
  is independent of PWM in the averaged AC solve. Repeat the equal-delay
  control and retention scan before claiming peak removal. Reduced C with
  slow feedback can exceed the upper limit on release.
- Check source planes and routing exactly. For archived N versus O a refill
  moved one 100 µm mesh cell. Refill both with the same KiCad version and
  compare FP10 contours and all six mesh transfer coefficients before
  attributing small differences to a layout change.

## T1 Rev P · cold load

- Compare O and P at the same response time, PWM frequency and FB errors.
  The P scope uses 800 ns for both. O’s own archived scope still uses 500 ns.
- Check independent parasitic combinations. Nominal plane and elevated
  via/capacitor inductance gave a larger unload peak than simultaneous
  stress. Keep both unscreened failures and the screened divider condition.
- Raw peak-to-peak PWM ripple can change with BDF2 step size. Cross-check
  with the LP0-to-U22 transfer impedance and a stated harmonic bandwidth.
  Always use raw samples for voltage-window checks.
- The 114 µF distributed bank exceeds U30’s 47 µF design range. Model
  headroom and KiCad checks cannot qualify the converter for this bank.

## T1 Compute Rev Q

- [Rev Q](../T1_REV_Q.md) uses DRL8 on U30 only. Pin 5 now senses FB0,
  6 drives PG0 and 4 grounds COMP/FSET. EN follows AUX5. Startup timing
  from the data sheet assumes VIN already present. Capture the actual
  common VIN/EN ramp separately. PG0 may release below 980 mV.
- Check CP01 alone against the local minimum, then the whole distributed
  bank against the maximum. The DC slope and the fast impedance in Q
  use distinct parameters. Keep the P overlay on its original source.
- Refill Q before calculating its sheet. Removing antipads changed the
  FP10 section even with the same zone outlines. Repeated refills shifted
  the last digits of the search scores. Rank at full precision and round
  only the summary to 0.001 mV and 0.001°. Keep full comparison data.
- Old revisions already use a different JSON schema under sensitivity.
  Decode Q checks only for Q. In hand-built JSON unwrap optional regulator
  records before export. MoonBit serializes a standalone Some as an array.

## T1 Rev R · partial copper

- Use [the R design notes](../T1_REV_R.md) and the separate R review path.
  The original Q PCB file included extra In5/In6 declarations outside the six
  layers in its stack. The exporter now emits six layers for both Q and R.
  The archive stays intact. Q regeneration compares after removing exactly
  the two unused declarations from the archived layer list.
- Keep the original Q traces and check all its nets after KiCad refill.
  Preserving a trace list alone did not prevent CTRL12, LOGIC33 and VIO
  plane cuts in development. A lower count of unrouted branches alone can
  therefore select a worse board.
- Thermal holes under RTL8211 and NAU88C22 repeat an exposed-pad number in
  the library. Preserve the single terminal plus physical vias. Keep pad,
  wire and note UUID ranges disjoint on the larger sheet. A* must also
  consider hole clearance within a newly generated branch.
- Regenerate into a clean output directory. Run KiCad on a separate copy
  including the matching JSON and libraries, then read the saved copper.
  Do not ship the refilled file as the original generator output. Never
  substitute a Q power simulation for measurement of R or use the partial
  reader to qualify a production board.

### T1 Rev S · copper review

- Zero outstanding router branches can coexist with split fills. Refill a separate copy of the board, run KiCad DRC with schematic parity and run strict MoonBit copper readback. In S, LOGIC33 at U3, C11 and CYB needed explicit links. Preserve the generated PCB next to the source geometry and keep the refill witness separate.
- Both faces share the top coordinate system. Back-side NPTHs pierce front routing. Moving J40 exposed a collision with RADIO_RX and an unassigned pad near the CE10 ground via. Check unmapped pads and old fixed copper after placement changes.
- Rev R is an intentionally incomplete baseline. Only its partial command tolerates opens in the review script. S compares each R branch by both terminal addresses and net. Compare total trace length only alongside connected path counts.

### T1 Rev T · differential groups

- Place return barrels before signal escape and check every monitored via against the actual final board. An old S coordinate may no longer have a via. The S risks tab therefore keeps each old location and inspects the worst T transfer on that same net.
- L3 and L4 also face neighboring power copper. The GND projection includes antipads and is only a centreline screen. Keep it separate from via distance and measured signal integrity. The 55 P/N groups include branched ESD and bias networks. Aggregate P/N length difference cannot establish end-to-end skew.
- T1-T.stubs.csv is an inspection list. Never send it as a secondary drill file. The board, drill model and continuity witness all assume full through barrels.
- Run KiCad ERC and PCB refill sequentially on a 2 GiB Docker VM. Overlapping these checks killed the refill process with exit 137 during validation.

### T1 Rev U · paired endpoints

- Preserve the Rev T terminal selection in `channel_t.mbt`. Separate an endpoint walk with the used barrel depth from total copper on the two nets. Bias, ESD and alternate contact arms can reverse the apparent mismatch. Compare both signed differences on J33 and J34 after each edit. Keep the correct A or B contact when using Mate.
- Shared taps can retrace a trunk in reverse and leave three dangling tracks in a board with zero opens. Emit each undirected edge once and split at true branches before sizing the widths. Use the original PCB for reproducibility and a refilled copy for copper readback.
- Keep whole-segment midpoint screens separate from grid sampling with real projected overlap. Missing estimates must remain visible. Fewer groups outside the impedance target can coincide with less coverage and more out-of-range length. Check both metrics. The generated drawing follows the shortest grid walk and leaves a gap at each series component.
- Run `moon run scripts/review-t1.mbtx -- --rev-u` with KiCad 10 available. It compares the generated sources and libraries, checks ERC and DRC with parity, then reads the filled copper and recomputes the channels. The numeric screens and passive ERC symbols provide no hardware qualification.

### T1 Rev U · linked assembly, copper and circuit

- Keep the exact `ref:pad` address when navigating. J33 A6 and B6 share a net. A net alone loses the USB-C contact. Board Back mirrors the camera only. Copper, section labels and saved coordinates remain in the top datum.
- The 11 front legends in `cmd/t1_export/board.mbt` are the printed text. Fabrication labels belong to the optional Refs overlay. Keep U23:57 window geometry separate from its continuous copper land. Draw drill openings after selected traces so a highlighted thermal pad cannot conceal them.
- Use the refilled contour index for via contacts. The pre-fill zone boundary includes antipads. Missing contours must remain unknown. A through barrel and its connected span have different depths. The section tests compare contact layers against all 63 Rev U stub rows.
- Run `moon test --target js web/t1view main/t1_studio_wbtest.mbt` and inspect the built app using the [Rev U walkthrough](../T1_REV_U.md). The camera, part shapes, picking and canvas lifecycle are in `web/t1view`. The browser only draws the design and sends selections back to the T1 desk.
