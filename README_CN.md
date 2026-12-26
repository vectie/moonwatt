<img align="right" src="assets/moonwatt.svg" width="88" height="88" alt="MoonWatt" />

# MoonWatt

[English](README.md) | [Product Contract](docs/PRODUCT_CONTRACT.md)

MoonWatt 是一个独立的 MoonBit 仓库，面向电子电路探索、连线实验、研究模型装配与机器人原理学习。名称由 `moon` 与 `watt` 两个四字母词组成。

仓库地址：[vectie/moonwatt](https://github.com/vectie/moonwatt)。本地检出目录为 `~/Workspace/moonwatt`，与 MoonRobo 相互独立。

打开 [板卡库](http://127.0.0.1:5186/) 即可开始。你可以选择 ELF 2 V1.2、ESP32-S3 或 PRX100-D，导入本地 KiCad 设计，或者续跑已保存的调查案例。[板卡优先工作流](docs/BOARD_FIRST.md) 会围绕同一个物理引脚，串联起板卡位置、已保存铜皮走线与局部电路模型。**ELF 2 V1.2 颈部接口** 任务留在实验室中运行。这套教学应用不含任何机器人通信链路或物理执行端点。

## 运行

在当前目录执行：

```sh
moon update
npm ci
npm run dev
```

想快速查看 UART 研究示例，可以直接打开 [3D Board](http://127.0.0.1:5186/?view=board)、[Copper](http://127.0.0.1:5186/?view=copper) 或 [Circuit](http://127.0.0.1:5186/?view=circuit)。顶部导航可在三个页面间切换，并沿用当前的选中引脚、铜层过滤和草稿状态。点击 **Open PCB** 可载入本地设计，选择 **Investigations** 可在同一会话内查看照片、重建记录、版本对比与案例回放。切换设计或刷新页面前，请先导出案例。刷新页面后需要重新选择本地文件。

**More tools** 会在新标签页打开 [实验室](http://127.0.0.1:5186/?lab=1)、T1 控制台以及 [PCB 检查器](http://127.0.0.1:5186/?inspect=pcb)。`predev` 会编译 MoonBit 应用。修改 MoonBit 代码后，执行 `moon build --target js --release main` 并刷新浏览器即可生效。CSS 与渲染器改动由 Vite 自动热更新。

```sh
moon check --target js
moon test --target js
moon info --target js
moon fmt
npm run build
```

生产站点输出在 `dist/` 目录，`npm run preview` 会在 4186 端口启动本地预览。所有构建编排脚本均采用 MoonBit `.mbtx` 编写。仓库自带的 `moon.work` 让本模块与 MoonRobo 的原生学习及硬件依赖保持隔离。

执行 `moon run scripts/prepare-site.mbtx` 可在当前检出目录的 `_build/moonwatt-site/` 下生成独立的源码与静态导出包。

[双层 PCB 制板工作流](docs/PCB_FABRICATION.md) 负责检查显式布线的载板几何，并输出 Gerber 文件和独立钻孔文件。

打开 **More tools → Advanced PCB inspector**，或从实验室沿引脚进入，先点击 **Open ELF UART excerpt** 与 **Trace P26:8** 即可体验。[板卡工作区指南](docs/BOARD_WORKSPACE.md) 说明了可证路径、隔离实验、正反面证据、DRC 位置、器件调研、版本与 CAM 对比以及本地案例重开方法。[调查指南](docs/PCB_INVESTIGATION.md) 覆盖测量边界、整板审计、源码核查和照片到原理图重建。核验通过的记录见 [ELF 源码调查结果](docs/ELF_SOURCE_INVESTIGATION.md)。**Manufacturing review** 标签页导入了原生的 [ELF 载板导出调查](docs/ELF_JLCPCB_REPLICA.md)，涵盖原始 Altium 对比、BOM 规格、叠层和已校验制板输出。当前制造包仍有未解决的发布问题，暂不可下单打样。

[工作区规划与结果](docs/BOARD_WORKSPACE_V2.md) 承接了 [产品评审](docs/MOONWATT_PRODUCT_REVIEW.md#after-the-seven-phases)。在实测 ELF 载板上，你可以按源码行号从 P26 第 6 脚追踪到任意 P18:E1 焊盘。仅用内置 UART 摘录时，也可以在副本上挑选一条走线割断、预测变化，再导出并在同一设计上重跑实验。[电路调查更新](docs/BOARD_WORKSPACE_V3.md) 承接了 [v2 后续评审](docs/BOARD_WORKSPACE_NEXT.md)，可在完整 ELF 设计的 **Local circuit** 中追踪 R81 和 R83 的两条支路。有争议的照片关联会保留在可编辑台账中。版本对比会列出受铜皮改动影响的端子。打开 [三焊盘示例](docs/examples/three-land-branch.kicad_pcb) 可以观察网络分裂时所选引脚对为何仍保持导通。

[仿真评审](docs/MOONWATT_SIMULATION_REVIEW.md) 曾排查出 65 个被跳过的 ELF 电阻。[已完成的五个阶段](docs/BOARD_WORKSPACE_V4.md) 现已覆盖全部 329 个无源器件位号，包括 13 个标记为 DNP 的空贴位。在完整 ELF 板上进入 **Local circuit → Explore R29 and R32 → Model R29:2**，修改某条支路并记录解释，之后可在同一源文件上重新打开。手头没有私有板卡文件时，可以点击 **Open 100 ns RC example**，或回放 [两条实录试验](docs/examples/rc-step.case.json)。

[我们究竟求解了哪个电路？](docs/MOONWATT_MODEL_SCOPE_REVIEW.md) 解释了为何同一 ELF 焊盘在两个视图下会给出不同结果。[v5 规划与结果](docs/BOARD_WORKSPACE_V5.md) 展示了如何扩展这类计算。在完整 ELF 板上进入 **Local circuit → Trace R37 to R36 → Model R37:1 → Follow through R37**，或者导入 [双电阻链示例](docs/examples/two-hop.kicad_pcb) 并从 R602:1 沿 R602 追踪。空载探针会从悬空变为 3.3 V。将探针设为 0 V 即可查看中点电压。你现在可以对照手工直流观测值，并在保留原始试验的前提下继续编辑已保存的案例。

## 内置工作流

- **个人板卡：** 内置 PRX100-D Artix-7 与双 USB-C S3-N16R8 照片模型，各自拥有独立的网格元件、目录、引脚、编辑记录、跳线与隔离源码图。PRX100 收录 936 个原理图器件身份与 3,424 个引脚。S3 模型包含 35 个重建对象与 44 个排针触点。虚拟开关/计数器与 RGB 课程仅在浏览器内运行。
- [已连接板卡来源与保真度](public/connected-boards-evidence.txt) 区分了 PRX100 的原始原理图连通性、重建摆放位置与尚未核实的 S3 内部走线。ECB 作为独立参考保留。
- 八块参考板卡与 ELF P26 研究模型，均配备原创程序化 3D 模型、六个相机预设视角、旋转缩放、爆炸视图与器件点选。
- 十一个参考电路任务、一个 ELF 任务以及自由搭建模式。
- [Vectie T1 掌机控制台工作台](http://127.0.0.1:5186/#workspace=circuits&page=workbench&mission=13) 对 Feather 载板输入及其上拉电阻建模。引脚分配见 [电气概念说明](public/t1-console-r0.txt)。
- 支持器件搜索、引脚连线、删线、撤销、参考连线对照、静态电气检查、进度记录、参考固件展示以及带可调输入的虚拟串口面板。
- 十款机器人模型，支持可排序参数对比、八部件装配、带提示与首答计分的部件测验，以及具备受限运动学、方向控制、速度、距离和跳跃读数的虚拟试驾模式。
- 支持浅色/深色主题、可选合成环境音、全屏显示、键盘引脚控制、响应式布局、工作区与进度持久化以及可分享路由。
- ELF 接线图谱：覆盖全部 400 个模块边界触点、源码网络追踪、可下载载板器件与网表，以及单独标注的功能推断叠加层。已完整清点的外部归档中缺少 FET3588-C 内部原理图、BOM 和网表，因此未知部分始终显式标出。
- 模块化机器人主板提案：共享计算、传感与监管模块，并区分 E1 与 T1 的电机接口及供电规格。详见可下载的 [接口提案](public/robot-board-proposal.txt) 与 [ELF 证据审计](public/elf-wiring-audit.txt)。

UI、数据模型、状态迁移、目录、连接图、校验逻辑与课程内容全部使用 MoonBit 编写。JavaScript 仅限于 MoonRend 渲染、浏览器集成、指针拾取、动画驱动与可选音频。项目中没有 React 应用，也没有 JavaScript 领域模型。

浏览器端采用版本化的本地 MoonRend 模块 [`web/moonrend-v1.mjs`](web/moonrend-v1.mjs) 与 WebGL 2。板卡检查按需加载独立的 [Meshopt 解码器](public/meshoptimizer-LICENSE.md) 以解析五个压缩 GLB 资源。板卡加载器只接受打包内的模型 ID。运行 `npm run test:renderer` 可在不连接设备的情况下检验全部五个资产、CAD 变换、钻孔轮廓与线缆几何。

## API 示例

```moonbit
///|
test "ELF study has separate motor and logic nets" {
  let lesson = @moonwatt.mission(0)
  assert_true(@moonwatt.ready(lesson, lesson.nodes, lesson.wires))
  assert_true(!@moonwatt.connected(lesson.wires, "elf.P1", "pan.VMOTOR"))
}
```

## 保真度与限制

本项目按 MoonRobo 的设计体系重现参考教学流程，未复制第三方源码、音乐或网格资源。3D 模型代表器件分组。ELF 载板与独立的 ECB 套件基于原始 CAD，缺失源几何的部位采用重建实体。核心板内部走线与远期机器人主板提案均非制板图纸。机器人移动属于教学动画，并非经验证的动力学引擎或性能基准。缺失的原始规格统一标注为“Not published.”。

电路运行模式执行的是预定义行为课程模型。页面展示的 Arduino 与 MicroPython 代码仅作参考固件，本应用不会编译或执行它们。自由搭建模式只校验网表，不运行任意固件。静态检查器可发现显式网络短路、输出冲突、明显过压以及电机与逻辑混接，但无法判断模拟特性、负载效应、时序、热极限或物理制板就绪度。

刷新页面会恢复连线与学习进度，同时保持运行状态为停止。应用不暴露串口、WebUSB、SSH、蓝牙、电机写入或已存物理设备目标。ELF 自动方向接口仍停留在已记录设计的分析阶段，本任务未验证其实物装配与上电调试。

延伸文档见 [参考爬取与功能映射](docs/REFERENCE_AUDIT.md)、[设计决策](docs/DESIGN.md)、[ELF 照片对比](docs/ELF_PHOTO_COMPARISON.md) 与 [验证记录](docs/VERIFICATION.md)。
