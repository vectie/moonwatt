# 从 MoonCast 课程核查载板电源

在 MoonWatt 仓库根目录执行以下命令。将 `LIBRARY` 设为本机已导出的 MoonCast 资料库目录。评审只读本地文件，将含课程来源标识的输出保留在本地。

```sh
mkdir -p _build/board-knowledge
ELF=_build/elf-replica/elf-carrier-review.kicad_pcb
moon run cmd/elf_power --target native --release -- "$ELF" \
  _build/elf-replica/assembly-ledger.json _build/board-knowledge/elf-power.json
cmp public/elf-power.json _build/board-knowledge/elf-power.json
moon run cmd/t1_export --target native --release -- \
  --power-review "$LIBRARY" "$ELF" > _build/board-knowledge/review.json
```

先确认重生成的 ELF 文件一致。最后一条命令读取固定版本的评审载板和已发布的 ELF 铜连接摘要，复核 T1 Rev U 和 T2 原版、Rev B、Rev C 的回填路径统计及电源审计行，重算 FP10。保存的 KiCad DRC 另行查看，命令不运行 KiCad，也不操作硬件。ELF 资料不含核心板内部。

## 如何阅读输出

- `links.lessons` 专用于这套中文课程。先核对合并字幕的 SHA-256，按唯一短语和章节范围定位八处字幕。来源路径相对于资料库。MoonFind 和 MoonBook 字段用于跳转。修改转写后若短语缺失或重复，先核对案例再调整锚点。
- `evidence` 指向能帮助核对该案例的字段。空列表表示缺少适用模型，例如 MOS 安全工作区。T1 的 `loss_model` 为空。时序只比较选定引脚和装配记录。
- `placement` 取开关管脚与电感同网焊盘中心的最小 XY 距离。另将输入电容两端到 VIN 和功率地的距离相加。按 ELF C11、C22 对应 C211、C222 配对。参考 [MP8765 第 19 页](https://www.monolithicpower.com/en/documentview/productdocument/index/version/2/document_type/Datasheet/lang/EN/sku/MP8765/document_id/777/#page=19) 和 [MP2147](https://www.mouser.com/pdfdocs/MPS_MP2147_Datasheet.PDF) 核查实际铜面与回路。距离仅供比较。
- `rail_flags` 为原有无同网铺铜且有小于 200 µm 走线的关注项。`supplemental_flags` 将同一条件用于补查清单。单网长度与电阻为分段累计，未求解并联铜皮、焊盘、过孔和分支电流。ELF 的零走线长度可以来自铺铜连接。地层投影空缺包括通孔避让。
- `fp10` 用 100 µm 网格提取电源平面。0.4 A 至 1.4 A 阶跃，上升 20 ns，响应参数 1.6 µs，CFF0 为 680 pF。平面、过孔、ESL 各取 1 或 1.5 倍，ESR 取 1 或 0.5 倍。每档有效电容保留率有 16 组，每组计算两端反馈偏差和四个 PWM 相位的电压包络。环路另用标称反馈。项目门槛为 0.98 至 1.05 V，单次交越且相位裕度至少 45°。保留率没有温度映射。需根据 [TPS628503](https://www.ti.com/lit/ds/symlink/tps628503.pdf#page=11) 与实装电容偏压、容差和温度资料验证。

回归命令为 `moon test --target native cmd/t1_export/power_review_wbtest.mbt` 和 `moon test --target js`。
