# T1 Rev B · 400 Hz 通信固件内核

本包给双 i.MX RT1062 实时控制器提供无堆、无系统调用的 Cortex-M7 Thumb 可重定位目标文件及 MoonBit 源码。目标文件按软浮点 ABI 生成，只传有符号 32 位整数。链接到实际板级工程时复核工具链 ABI。不要把目标文件、仿真用 ELF 或仓库的主机程序烧入硬件。没有接入或使能关节的代码。

## 接口与状态

调用方持有收发缓冲、状态和硬件时间戳。每次启动协商全新正整数 session，tick 从 0 开始。复位任一端时清空所有缓存和请求，停止调度，双方显式重新建立会话。达到 2147483647 后必须换会话。CRC 只能发现传输错误。帧头、命令和反馈是 T1 内部试验格式，不能直接解释成电机协议。

- t1_crc(crc, byte) 更新 CRC16/CCITT-FALSE，初值 65535。
- t1_octet(kind, session, tick, i, byte, crc) 按索引生成字节。前 14 字节依次为 54 31 01、kind、session 和 tick 各四字节小端、关节数、保留 00。载荷按关节 ID 升序，每个 8 字节。末尾两个字节依次是所有前导字节的 CRC 高位、低位。kind 0 主机到 A、3 A 到主机各 240 字节。1 A 到 B、2 B 到 A 仅 ID 14–27，各 128 字节。
- t1_feed(state, kind, session, tick, byte) 自 65535 开始逐字节接收，使用本地期望会话及周期。每帧固定这三个参数和独立状态，错误锁在 −1。t1_complete(state, kind) 返回 1 表示长度和校验通过。每次 tick 都得新建接收状态。禁止把上一帧完成值当成新数据。
- t1_joint(bus, slot) 返回逻辑关节 ID 或 −1。t1_dispatch(sent, bus, slot, us, inhibit) 每条总线从 0 掩码开始，窗口为槽起点至 +20 µs。必须严格递增。非零禁止标志、错序、越窗返回 −1。每槽只有一次发送机会。t1_reply(mask, bus, slot, id, us) 在槽结束前登记唯一匹配响应，A、B 分别维护一份 14 位掩码。任何错误需置外部故障，禁止重发。
- t1_boundary(prev, tick, host, peer, ack, a, b, us, skew, flags) 以 −1 初始化 prev。host、peer、ack 分别传入当期 0、1、2 接收结果。a、b 为当期两侧反馈掩码。us 使用两侧最迟完成时间，skew 为有符号同步误差。非负返回值为可交付的逻辑周期。−2 外部抑制、−3 跳号、−4 链路不完整、−5 反馈不完整、−6 超时或偏差。任何错误锁存直至新会话。跨控制器结果在离线验证台汇合，实机需要一致的分布式决策和独立停机验证。
- t1_bist() 返回 400 表示仿真帧和故障自检通过。没有复位向量、BSP、定时器中断、UART DMA、FlexCAN 驱动、驱动器命令编码、物理停机或运动许可。MoonWatt 保持离线。

## 时序预算与复现

沿用 MoonLink R02 的 180 bit/帧预算，六路 1 Mbit/s 经典 CAN 并行，每槽 360 µs 含一次请求和响应。5 槽 1800 µs，4 槽 1440 µs。预算包含余量，无法保证仲裁、响应或重试实际耗时。当前周期只执行上一周期已就绪的缓冲。本周期 3 Mbaud 8N1 全双工，接收主机 800 µs，转发 427 µs，B 确认及上一批反馈 427 µs。反向主机帧并行发上一批状态。禁止拿早期确认当作尚未完成的当期反馈。通信与 CAN 两条流水线并行，取较慢者再加处理和抖动预算。串行相加时无法满足 2500 µs。400 Hz 表示吞吐目标，端到端延迟须独立测量。

在仓库根目录执行以下命令。容器需要把 _build 挂为 /review，安装 gcc-arm-none-eabi、binutils-arm-none-eabi、qemu-system-arm、gdb-multiarch，预建 /moon 目录。验证脚本仅在本地容器中连接 QEMU 的标准输入输出。

~~~sh
moon run scripts/verify-t1-m7.mbtx -- CONTAINER
moon run cmd/t1_bench --target native --release -- _build/host.json
~~~

主机实跑报告 T1-B.host.json 保留全部迟到，发生超时后在新会话继续，不追发。虚拟 AN500 验证指令执行，无法代表 Teensy 时钟、外设或中断时延。

## 台架验收条件

在无执行器的负载仿真台上，同时采集 TICK、A_EVENT、B_EVENT、UART 和六条总线。使用硬件时间戳逐周期记录序号、两侧掩码、最大完成时间、同步偏差、重传及错误。先验证断链、CRC、停钟、单侧重启、会话切换均抑制下一周期。拟定连续一小时 1,440,000 周期无遗漏、无重发、每周期小于 2500 µs、同步偏差不超过 50 µs。该项尚无实测数据。

## 三类证据

| 记录 | 本次结果 | 边界 |
|---|---|---|
| T1-B.M7.zip 内 verification.txt | QEMU 中返回 400，链接对象无外部未解析符号 | CPU 指令和协议自检 |
| T1-B.soak.json | 1,440,000 周期，5,760,000 帧，40,320,000 次模拟回复 | 加速运行，没有等待一小时 |
| T1-B.host.json | 4,000 个实际调度周期，17 次超时，0 次协议错误，最大启动延迟 12,241 µs | 主机负载相关，单次结果，不具备硬实时保证 |
| T1 实机 | 尚无时间戳或波形 | 待台架 |

重新生成加速测试记录并校验台架数据的方法如下。默认复核包沿用留档的主机实跑结果，避免以新一轮测试覆盖过往超时。

~~~sh
moon run cmd/t1_bench --target native --release -- --soak _build/soak.json
moon run cmd/t1_bench --target native --release -- --capture /path/to/single-session.csv
~~~

CSV 首行固定如下。每个周期一行十进制整数，从 tick 0 开始，start_us 为单调硬件时间戳，finish_us 为本周期最后完成事件相对起点的耗时。a_mask、b_mask 各为 16383 表示对应 14 个回复齐全。将 CRC、重发、迟到、丢帧和复位异常汇总为非零 flags。检查器拒绝换会话、局部周期或累计漂移超过 ±50 µs、超时、漏反馈和非零故障位。累计漂移以同一硬件时钟为基准，外部分析仪须先校时。Pilot 页可预览短记录，完整记录用命令行。汇总字段不能独立证明总线帧内容或记录来源。

~~~csv
session,tick,start_us,finish_us,skew_us,a_mask,b_mask,flags
~~~
