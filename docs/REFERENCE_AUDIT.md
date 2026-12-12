# Reference crawl and implementation mapping

Observed in the in-app browser on **25 November 2026**. The originally typed
`robotics-lab-app-vercel.app` did not load, so the user corrected the address to
[robotics-lab-app.vercel.app](https://robotics-lab-app.vercel.app/).

## Robotics Lab

Inspected its initial Arduino Uno page, board catalog, lesson/specification
sections, parts list, comparison table, quiz/assembly descriptions, workbench,
parts library, and complete mission picker.

| Observed feature | MoonWatt implementation |
| --- | --- |
| Uno, Nano, Mega, ESP32, NodeMCU, Pico, STM32, Pi 4 | Eight-board catalog, lessons, comparison and representative procedural models |
| Camera presets, rotate, labels, orbit/zoom | Six presets, OrbitControls, labels, picking and explodes |
| Guided wiring and free build | Twelve guided lessons including ELF; open bench and searchable library |
| Sensors, displays, motors, supplies, level shifting | All reference part categories, plus ELF/interface/STS study modules |
| Pin-to-pin wiring, remove wires, reference wiring | MoonBit connection graph, editable wire list, undo, pin-map buttons |
| Connection checks before Run | Explicit-net short, output conflict, voltage and motor/logic checks |
| Steps, code, serial | Mission steps, board-specific reference sketches, synthetic input/output monitor |
| Find-part exercises, hints and score | Eight representative part groups; first-try/hint scoring |
| Assemble parts and solder | Ordered placement of eight groups and auto-build; no soldering minigame |
| Board lessons, pin functions, first sketch | Explorer inspector, per-board pin map, reference firmware and ELF circuit notes |
| Compare all boards | Eight-board comparison, with selection opening the explorer |
| Full screen and optional music | Full screen and original synthesized ambient chord; no copied audio |

The eleven reference missions are represented by: Hello LED, Push to light,
Knob dimmer, Servo follows the knob, Parking sensor, Night light on 3.3 V,
Two boards talking, 5 V meets 3.3 V, Pico weather screen, Wi-Fi weather node,
and Robot: brain and muscle. Instructions and prose are rewritten.

## RoboLabs

Inspected the [robot hangar](https://robolabs-app.vercel.app/), G1 introduction,
the loaded ten-robot comparison, build-mode controls, and proving-ground
controls. Its URLs expose robot/build/drive/compare state.

| Observed feature | MoonWatt implementation |
| --- | --- |
| Optimus Gen 2, Atlas, Atlas HD, NEO Gamma, G1, H1, Go2, Stretch, Vector, Microduck | Ten-model catalog and hangar |
| Hero/front/side/back/top/isometric view | Isometric/front/side/back/top/bottom presets |
| Robot intro, systems, specs and parts | Explorer summary, metrics, anatomical parts and contextual specifications |
| Height, mass, DoF, speed, payload, runtime comparison | Sortable table; unpublished fields stay absent rather than becoming zero |
| Build steps, hint, auto-build | Ordered eight-group placement, highlighted next footprint, auto-build |
| Part quiz | Eight questions, model/name picking, hint, skip, score |
| Walk, run, jump, flip, punch, kung-fu, reset | Procedural animation controls and keyboard shortcuts |
| Physics/proving-ground distance and course metrics | Virtual speed, distance, and jump-height readouts from a bounded MoonBit kinematic model; no dynamics or course benchmark |
| Full screen/music | Full screen and original optional ambience |

The source's comparison sometimes disagrees with its short catalog labels
(for example NEO height). MoonWatt uses the observed comparison value and
labels all figures as dated reference data, not independently verified
manufacturer specifications. Prices are dated values from the source app,
not current quotations, and unpublished prices remain missing.

## Recovered ELF context

The relevant conversation is **“搜集 VR 机器人遥操作方案”**. Its UART-interface
turns established ELF 2 V1.2 P26 physical pins 1/6/8/10 as 3.3 V/GND/TX/RX,
using the user's schematic sheets 2 and 11. This was the intended earlier
discussion. The Zynq discussion is unrelated.

The recorded interface uses SN74LVC1G126DBVR, SN74LVC1G125DBVR,
MMBT3906LT1G, four 10 kΩ resistors, one 20 kΩ resistor, and two 100 nF
capacitors. The lesson reproduces the recorded external netlist and the
saved diagrams, including separate motor power and shared ground. It does
not claim the custom interface has been built or electrically tested.

Provenance: `ELF2-V1.2-schematic.pdf`, SHA-256
`239865fa02826af7e584fecbea22e529cfb9498febd01e7bf52ad827e9de022b`,
and the prior `CIRCUIT_WIRING.json`. Reference interface:
[Feetech STS3215-C018 datasheet](https://akizukidenshi.com/goodsaffix/STS3215-C018.pdf).
The copied SVGs are the user's earlier generated wiring artifacts. Private
network/device records and the full schematic were not copied into the site.

MoonRobo's [neck control runbook](https://github.com/vectie/moonrobo/blob/main/docs/E1_NECK_CONTROL.md)
remains the authority for actual hardware. No MoonRobo control source was changed.
