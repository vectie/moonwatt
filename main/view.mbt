///|
using @html {
  div,
  span,
  button,
  h1,
  h2,
  h3,
  p,
  input,
  label,
  section,
  aside,
  header,
  nav,
  main_,
  a,
  code,
  pre,
  details,
  summary,
  table,
  thead,
  tbody,
  tr,
  th,
  td,
  progress,
}

///|
using @rabbita {type Html}

///|
fn attrs(pairs : Array[(String, String)]) -> @html.Attrs {
  let result = @html.Attrs::build()
  for (name, value) in pairs {
    ignore(result.attribute(name, value))
  }
  result
}

///|
fn icon(name : String) -> Html {
  span(class="icon icon-\{name}", attrs=attrs([("aria-hidden", "true")]), "")
}

///|
fn action(
  emit : @rabbita.Emit[Msg],
  msg : Msg,
  name : String,
  glyph : String,
  class~ : String = "button",
) -> Html {
  let toggle = match msg {
    Workspace(_) | Camera(_) | Labels | Rotate | Explode => true
    _ => false
  }
  button(
    class~,
    type_="button",
    attrs=if toggle {
      attrs([
        (
          "aria-pressed",
          if class.contains("active") {
            "true"
          } else {
            "false"
          },
        ),
      ])
    } else {
      @html.Attrs::build()
    },
    on_click=emit(msg),
    [icon(glyph), span(name)],
  )
}

///|
fn badge(text : String, class~ : String = "") -> Html {
  span(class="badge \{class}", text)
}

///|
fn metric(name : String, value : String) -> Html {
  div(class="metric", [
    span(class="muted", name),
    span(class="metric-value", value),
  ])
}

///|
fn render(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let circuits = model.workspace == "circuits"
  div(class="app-shell", [
    a(class="skip-link", escape=true, href="#workspace", "Skip to workspace"),
    header(class="app-header", [
      button(class="brand", on_click=emit(Workspace("circuits")), [
        span(class="brand-symbol", [icon("circuit")]),
        span("MoonWatt"),
        span(class="byline", "by MoonRobo"),
      ]),
      a(class="button", escape=true, href="/?console=r2", "T1 console"),
      nav(
        class="workspace-switch",
        attrs=attrs([("aria-label", "Workspace")]),
        [
          action(
            emit,
            Workspace("circuits"),
            "Circuits",
            "circuit",
            class=if circuits { "switch active" } else { "switch" },
          ),
          action(
            emit,
            Workspace("robots"),
            "Robots",
            "robot",
            class=if !circuits { "switch active" } else { "switch" },
          ),
        ],
      ),
      div(class="header-end", [
        span(class="saved", [icon("check"), span("Saved on device")]),
        button(
          class="icon-button",
          title="Ambient sound off",
          attrs=attrs([
            ("data-action", "audio"),
            ("aria-label", "Toggle ambient sound"),
            ("aria-pressed", "false"),
          ]),
          [icon("music")],
        ),
        button(
          class="icon-button",
          title="Toggle light and dark theme",
          attrs=attrs([("data-action", "theme"), ("aria-label", "Toggle theme")]),
          [icon("sun")],
        ),
      ]),
    ]),
    div(class="page-heading", [
      div([
        p(class="eyebrow", "LEARN BY BUILDING"),
        h1(
          if circuits {
            "A little curiosity. A working circuit."
          } else {
            "Meet the machines. Understand the motion."
          },
        ),
      ]),
      if circuits {
        action(emit, Mission(12), "Free build", "plus")
      } else {
        action(emit, Page("compare"), "Compare robots", "compare")
      },
    ]),
    nav(class="page-tabs", attrs=attrs([("aria-label", "Lab views")]), [
      a(class="page-tab", escape=true, href="/?view=board", "Board views"),
      a(class="page-tab", escape=true, href=pcb_lab_link(model), "Inspect PCB"),
      if circuits {
        action(
          emit,
          Page("devices"),
          "Your boards",
          "chip",
          class=tab_class(model.page == "devices"),
        )
      } else {
        span("")
      },
      if circuits {
        action(
          emit,
          Page("workbench"),
          "Workbench",
          "tools",
          class=tab_class(model.page == "workbench"),
        )
      } else {
        action(
          emit,
          Page("drive"),
          "Test drive",
          "play",
          class=tab_class(model.page == "drive"),
        )
      },
      action(
        emit,
        Page("explore"),
        if circuits {
          "Boards"
        } else {
          "Hangar"
        },
        if circuits {
          "board"
        } else {
          "robot"
        },
        class=tab_class(model.page == "explore"),
      ),
      action(
        emit,
        Page("missions"),
        if circuits {
          "Missions"
        } else {
          "Build & learn"
        },
        "book",
        class=tab_class(model.page == "missions"),
      ),
      action(
        emit,
        Page("compare"),
        "Compare",
        "compare",
        class=tab_class(model.page == "compare"),
      ),
      if circuits {
        action(
          emit,
          Page("kit"),
          "RK3588 kit",
          "circuit",
          class=tab_class(model.page == "kit"),
        )
      } else {
        span("")
      },
      div(class="nav-spacer", ""),
      span(
        class="workspace-context",
        if circuits && model.page == "workbench" {
          @lab.mission(model.mission).name
        } else if circuits && model.page == "kit" {
          "ECB · source wiring"
        } else if circuits && model.page == "devices" {
          if model.device_board == "s3" {
            "Your ESP32-S3"
          } else {
            "Your PRX100-D"
          }
        } else if circuits {
          @lab.component_name(model.board)
        } else {
          "\{@lab.robot(model.robot).maker} / \{@lab.robot(model.robot).name}"
        },
      ),
    ]),
    main_(id="workspace", class="workspace", [
      match model.page {
        "workbench" => workbench(emit, model)
        "missions" => missions_view(emit, model)
        "compare" => comparison(emit, model)
        "kit" => kit_view(emit, model)
        "devices" => device_view(emit, model)
        _ => exploration(emit, model)
      },
    ]),
    div(class="app-footer", [
      span("MoonWatt / A MoonRobo learning lab"),
      span(
        "\{model.completed.length()} missions completed · Browser simulation",
      ),
    ]),
  ])
}

///|
fn tab_class(active : Bool) -> String {
  if active {
    "page-tab active"
  } else {
    "page-tab"
  }
}

///|
fn scene(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let data : Json = {
    "workspace": model.workspace,
    "page": model.page,
    "board": model.board,
    "robot": model.robot,
    "mission": model.mission,
    "nodes": @json.to_json(model.nodes),
    "pins": @json.to_json(model.nodes.map(n => @lab.pins(n))),
    "explore_pins": @json.to_json(@lab.pins({ id: "hero", kind: model.board, })),
    "wires": @json.to_json(model.wires),
    "camera": model.camera,
    "labels": model.labels,
    "rotate": model.rotate,
    "explode": model.explode,
    "part": model.part,
    "assembly": model.assembly,
    "running": model.running,
    "selected": model.selected_pin,
    "value": model.value,
    "drive": model.drive,
    "motion": @json.to_json(model.motion),
    "hardware_id": model.hardware_id,
    "hardware_net": model.hardware_net,
    "hardware_members": traced_components(model),
    "hardware_nets": traced_nets(model),
    "hardware_edits": @json.to_json(model.hardware_edits),
    "hardware_jumpers": @json.to_json(
      active_jumpers(model).map(pair => {
        let (_, w) = pair
        w
      }),
    ),
    "core_visible": model.core_visible,
    "kit_links": model.kit_links,
    "elf_hypothesis": model.elf_hypothesis,
    "device_board": model.device_board,
    "device_mode": model.device_mode,
    "device_value": model.device_value,
    "device_output": if device_ready(model) {
      device_output(model)
    } else {
      0
    },
    "device_ready": device_ready(model),
  }
  div(class="scene-shell", [
    input(id="component-pick", hidden=true, on_input=s => {
      emit(Hardware("select", s))
    }),
    if model.hardware_running || model.device_running {
      input(id="hardware-tick", hidden=true, on_input=s => emit(Tick(s)))
    } else {
      span("")
    },
    div(class="scene-topline", [
      badge(
        if model.workspace == "circuits" && model.page == "workbench" {
          "VIRTUAL WORKBENCH"
        } else {
          "INTERACTIVE MODEL"
        },
      ),
      div(class="scene-tools", [
        action(
          emit,
          Camera("iso"),
          "3/4",
          "cube",
          class=if model.camera == "iso" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Camera("top"),
          "Top",
          "top",
          class=if model.camera == "top" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Camera("front"),
          "Front",
          "front",
          class=if model.camera == "front" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Camera("back"),
          "Back",
          "back",
          class=if model.camera == "back" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Camera("side"),
          "Side",
          "side",
          class=if model.camera == "side" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Camera("bottom"),
          "Bottom",
          "bottom",
          class=if model.camera == "bottom" {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        button(
          class="icon-button",
          title="Full screen",
          attrs=attrs([
            ("data-action", "fullscreen"),
            ("aria-label", "Full screen"),
          ]),
          [icon("expand")],
        ),
      ]),
    ]),
    div(
      id="viewport",
      attrs=attrs([
        ("data-scene", data.stringify()),
        ("role", "img"),
        (
          "aria-label", "Interactive 3D model. Drag to orbit, scroll to zoom. Pins and parts are also available as buttons below.",
        ),
      ]),
      "",
    ),
    div(class="scene-bottom", [
      span(class="scene-help", [
        icon("mouse"),
        span("Drag to orbit · Scroll to zoom · Click to inspect"),
      ]),
      div(class="scene-tools", [
        action(
          emit,
          Labels,
          "Labels",
          "label",
          class=if model.labels {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Rotate,
          "Rotate",
          "rotate",
          class=if model.rotate {
            "small-button active"
          } else {
            "small-button"
          },
        ),
        action(
          emit,
          Explode,
          "Explode",
          "layers",
          class=if model.explode {
            "small-button active"
          } else {
            "small-button"
          },
        ),
      ]),
    ]),
  ])
}

///|
fn workbench(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let mission = @lab.mission(model.mission)
  let issues = @lab.validate(model.nodes, model.wires)
  div(class="bench-layout", [
    aside(class="parts-rail panel", [
      div(class="rail-heading", [
        h2("Parts library"),
        badge("\{model.nodes.length()} on bench"),
      ]),
      input(
        input_type=Search,
        class="search",
        placeholder="Find a component",
        value=model.search,
        attrs=attrs([("aria-label", "Search components")]),
        on_input=s => emit(Search(s)),
      ),
      div(
        class="parts-scroll",
        [
          details(open=model.mission == 12, [
            summary("Boards"),
            div(
              @lab.boards()
              .filter(b => b.name.to_lower().contains(model.search.to_lower()))
              .map(b => {
                part_button(emit, b.id, "\{@lab.logic_label(b.voltage)} logic")
              }),
            ),
          ]),
          ..[
            "ELF study", "Outputs", "Inputs", "Sensors", "Actuators", "Passives",
            "Power", "Interface",
          ].map(group => {
            div(class="part-group", [
              p(class="group-label", group),
              div(
                @lab.parts_catalog()
                .filter(p => {
                  p.1 == group &&
                  @lab.component_name(p.0)
                  .to_lower()
                  .contains(model.search.to_lower())
                })
                .map(p => part_button(emit, p.0, group)),
              ),
            ])
          }),
        ],
      ),
    ]),
    section(class="bench-main panel", [
      div(class="bench-toolbar", [
        div([
          h2(mission.name),
          span(
            class="muted",
            if mission.minutes > 0 {
              "\{mission.level} · \{mission.minutes} min"
            } else {
              "Your ideas, your wiring"
            },
          ),
        ]),
        div(class="toolbar-actions", [
          action(emit, Undo, "Undo", "undo", class="small-button"),
          action(
            emit,
            Run,
            if model.running {
              "Stop"
            } else {
              "Run"
            },
            if model.running {
              "stop"
            } else {
              "play"
            },
            class=if model.running { "button danger" } else { "button primary" },
          ),
        ]),
      ]),
      scene(emit, model),
      div(
        class=if issues.is_empty() {
          "bench-status"
        } else {
          "bench-status error"
        },
        attrs=attrs([("role", "status")]),
        [
          icon(if issues.is_empty() { "connection" } else { "alert" }),
          span(
            if model.notice == "" {
              "Click two pins to connect them."
            } else {
              model.notice
            },
          ),
        ],
      ),
      div(class="connections-heading", [
        h3("Connections"),
        span(class="muted", "\{model.wires.length()} wires"),
        action(emit, Clear, "Remove wires", "trash", class="text-button"),
      ]),
      div(
        class="wire-list",
        if model.wires.is_empty() {
          [
            p(
              class="muted empty-wires",
              "Your connections will appear here. Select a pin on the model or in the pin map.",
            ),
          ]
        } else {
          model.wires.mapi((i, w) => {
            button(
              class="wire-row",
              title="Remove wire \{w.a} to \{w.b}",
              on_click=emit(RemoveWire(i)),
              [
                span(class="wire-dot wire-\{i % 5}", ""),
                code(w.a),
                span(class="connection-line", ""),
                code(w.b),
                icon("close"),
              ],
            )
          })
        },
      ),
      details(class="pin-map", open=model.mission == 12, [
        summary("Pin map · keyboard wiring"),
        div(
          class="node-pin-grid",
          model.nodes.map(node => {
            div(class="node-pins", [
              div(class="node-title", [
                h3(@lab.component_name(node.kind)),
                action(
                  emit,
                  RemoveNode(node.id),
                  "Remove",
                  "close",
                  class="text-button",
                ),
              ]),
              div(
                class="pin-buttons",
                @lab.pins(node).map(pin => {
                  button(
                    id="pin-\{pin.id}",
                    class=if model.selected_pin == pin.id {
                      "pin-button selected"
                    } else {
                      "pin-button \{pin.role}"
                    },
                    title="\{node.id} · \{pin.label} · \{pin.role}",
                    on_click=emit(Pin(pin.id)),
                    "\{node.id}.\{pin.label}",
                  )
                }),
              ),
            ])
          }),
        ),
      ]),
    ]),
    aside(class="lesson-rail panel", [
      nav(
        class="inspector-tabs",
        attrs=attrs([("aria-label", "Mission details")]),
        [
          ..(if model.nodes.any(n => {
              ["elf", "resistor", "capacitor"].contains(n.kind)
            }) {
            ["steps", "code", "serial", "hardware"]
          } else {
            ["steps", "code", "serial"]
          }).map(panel => {
            button(
              class=if model.panel == panel {
                "inspector-tab active"
              } else {
                "inspector-tab"
              },
              on_click=emit(Panel(panel)),
              if model.mission >= 13 && panel == "code" {
                "Pin assignments"
              } else if model.mission >= 13 && panel == "serial" {
                "Check"
              } else {
                panel
              },
            )
          }),
        ],
      ),
      if model.panel == "steps" {
        steps(emit, model)
      } else if model.panel == "code" {
        code_panel(model)
      } else if model.panel == "hardware" {
        hardware_panel(emit, model)
      } else {
        serial_panel(emit, model)
      },
    ]),
  ])
}

///|
fn part_button(
  emit : @rabbita.Emit[Msg],
  kind : String,
  subtitle : String,
) -> Html {
  button(class="part-card", on_click=emit(Add(kind)), [
    span(class="component-thumb thumb-\{kind}", [
      icon(if kind == "elf" || kind == "interface" { "board" } else { "chip" }),
    ]),
    span(class="part-copy", [
      span(@lab.component_name(kind)),
      span(class="muted", subtitle),
    ]),
    icon("plus"),
  ])
}

///|
fn steps(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let mission = @lab.mission(model.mission)
  let done = @lab.completed_connections(mission, model.wires)
  div(class="lesson-content", [
    div(class="lesson-caption", [
      badge(mission.level, class=if model.mission == 0 { "blue" } else { "" }),
      span(
        class="muted",
        if model.mission == 12 {
          "Sandbox"
        } else {
          "\{mission.minutes} min"
        },
      ),
    ]),
    h2(mission.name),
    p(class="lesson-description", mission.description),
    if model.mission == 0 {
      div(class="project-note", [
        icon("bookmark"),
        span("From your ELF board design"),
      ])
    } else {
      div("")
    },
    div(class="progress-heading", [
      span("Wiring progress"),
      span("\{done} / \{mission.wires.length()}"),
    ]),
    progress(
      max=mission.wires.length(),
      value=done,
      attrs=attrs([("aria-label", "Wiring progress")]),
      "",
    ),
    div(
      class="steps-list",
      mission.wires.mapi((i, wire) => {
        let complete = @lab.connected(model.wires, wire.a, wire.b)
        div(
          class=if complete { "wiring-step complete" } else { "wiring-step" },
          [
            span(class="step-check", if complete { "✓" } else { "\{i + 1}" }),
            div([
              button(class="endpoint", on_click=emit(Pin(wire.a)), wire.a),
              div(class="step-join", "connect to"),
              button(class="endpoint", on_click=emit(Pin(wire.b)), wire.b),
            ]),
          ],
        )
      }),
    ),
    if model.mission != 12 {
      action(emit, WireAll, "Wire it for me", "wand", class="button full-width")
    } else {
      p(
        class="muted",
        "Add a board or module from the library. Open the pin map to connect it.",
      )
    },
    div(class="learning-note", [
      icon("bulb"),
      div([h3("What you’ll learn"), p(mission.learn)]),
    ]),
    if model.mission == 0 {
      elf_details()
    } else if model.mission == 13 {
      a(
        escape=true,
        href="/t1-console-r0.txt",
        target=Blank,
        "Open board design and pin assignments",
      )
    } else {
      div("")
    },
    action(
      emit,
      Page("missions"),
      "Choose a mission",
      "book",
      class="text-button full-width",
    ),
  ])
}

///|
fn elf_details() -> Html {
  details(class="elf-details", [
    summary("Hardware sources & interface circuit"),
    p(
      "Carrier geometry and pin/net assignments come from ELF 2 V1.2.PcbDoc in folder 05. The core module and antenna accessory use individual constructed 3D objects. There is no board-photo surface. Their unavailable internal netlists and device behavior models are identified in the inspector.",
    ),
    a(
      escape=true,
      href="/elf-hardware-sources.txt",
      target=Blank,
      "Read model provenance",
    ),
    a(
      escape=true,
      href="https://www.forlinx.com/activity/FET3588-C_FET3588J-C_Product_spec.pdf",
      target=Blank,
      "Forlinx module mechanical reference",
    ),
    p(
      "P26 physical pins: 1 = 3.3 V, 6 = GND, 8 = UART9 TX, 10 = UART9 RX. Locate the physical pin-1 marker.",
    ),
    p(
      "U1 SN74LVC1G126DBVR; U2 SN74LVC1G125DBVR; Q1 MMBT3906LT1G; 4 × 10 kΩ; 1 × 20 kΩ; 2 × 100 nF.",
    ),
    p(
      "U1: pin 2 TX, pin 4 DATA. U2: pin 2 DATA, pin 4 RX. Both: pin 5 = 3.3 V, pin 3 = GND. Join both pin 1 enables to Q1 collector and a 20 kΩ ground pull-down.",
    ),
    p(
      "Q1 base/emitter/collector = 1/2/3. Emitter to 3.3 V, base through 10 kΩ to TX. Separate 10 kΩ pull-ups on TX, RX and DATA. A 100 nF capacitor across each IC’s pins 5–3.",
    ),
    p(
      "Motor IDs 7 and 8 share DATA, VMOTOR and ground. Signal names do not specify connector orientation. Match the supply to the actual servo variant; never join VMOTOR to an ELF power rail.",
    ),
    p(
      "Header routing verified from ELF 2 V1.2 schematic sheets 2 and 11. Interface assembly and electrical bring-up remain untested. This educational model does not send servo commands.",
    ),
    a(
      escape=true,
      href="/elf-interface.svg",
      target=Blank,
      "Open saved interface diagram",
    ),
    a(
      escape=true,
      href="/elf-wiring.svg",
      target=Blank,
      "Open saved system wiring",
    ),
  ])
}

///|
fn code_panel(model : Model) -> Html {
  if model.mission >= 13 {
    return div(class="lesson-content", [
      h2("Input mapping"),
      pre([
        code(
          "A0 / A1   stick X / Y\nD5        Enable when LOW\nD6        Grip when LOW\nD9        Pause when HIGH",
        ),
      ]),
      if model.mission == 14 {
        p(
          "J1 connects the stick through the 1 kΩ supply and return resistors. J2 carries the three switch/ground pairs. The OLED plugs into the Feather.",
        )
      } else {
        a(
          escape=true,
          href="/t1-console-r0.txt",
          target=Blank,
          "Open R0 board study",
        )
      },
    ])
  }
  div(class="lesson-content", [
    h2("Reference sketch"),
    p(
      class="muted",
      "Illustrative firmware. Run uses the mission’s behavioral model, not a compiler.",
    ),
    div(class="code-heading", [
      badge(if model.mission == 0 { "Wiring reference" } else { "Arduino C++" }),
      button(
        class="small-button",
        attrs=attrs([("data-action", "copy-code")]),
        [icon("copy"), span("Copy")],
      ),
    ]),
    pre(id="reference-code", [code(reference_code(model))]),
    p(
      class="muted",
      "Use the serial panel to change the simulated input. No hardware connection is opened.",
    ),
  ])
}

///|
fn reference_code(model : Model) -> String {
  match model.mission {
    0 =>
      "ELF 2 V1.2 / P26\n\n1  3.3 V  → interface logic\n6  GND    → common ground\n8  TX     → U1 pin 2\n10 RX     ← U2 pin 4\n\nU1 pin 4 ↔ DATA ↔ U2 pin 2\nDATA → servo 7 → servo 8\n\nExternal supply → motor V+\nExternal GND → common ground\n\n// Study only; no servo writes."
    1 =>
      "const int led = 13;\n\nvoid setup() {\n  pinMode(led, OUTPUT);\n  Serial.begin(9600);\n}\n\nvoid loop() {\n  digitalWrite(led, HIGH);\n  Serial.println(\"LED on\");\n  delay(500);\n  digitalWrite(led, LOW);\n  Serial.println(\"LED off\");\n  delay(500);\n}"
    2 =>
      "void setup() {\n  pinMode(2, INPUT);\n  pinMode(13, OUTPUT);\n}\n\nvoid loop() {\n  digitalWrite(13, digitalRead(2));\n}"
    3 =>
      "void setup() {\n  pinMode(9, OUTPUT);\n}\n\nvoid loop() {\n  int value = analogRead(A0);\n  analogWrite(9, value / 4);\n}"
    4 =>
      "#include <Servo.h>\nServo arm;\n\nvoid setup() { arm.attach(9); }\nvoid loop() {\n  int angle = map(analogRead(A0),\n                  0, 1023, 0, 180);\n  arm.write(angle);\n  delay(20);\n}"
    5 =>
      "const int trig = 9, echo = 8;\nconst int buzzer = 3;\nvoid setup() {\n  pinMode(trig, OUTPUT);\n  pinMode(echo, INPUT);\n  pinMode(buzzer, OUTPUT);\n}\nvoid loop() {\n  digitalWrite(trig, LOW);\n  delayMicroseconds(2);\n  digitalWrite(trig, HIGH);\n  delayMicroseconds(10);\n  digitalWrite(trig, LOW);\n  long us = pulseIn(echo,HIGH,30000);\n  if (us == 0) { noTone(buzzer); return; }\n  float cm = us * 0.0343 / 2;\n  if (cm < 100) {\n    tone(buzzer, 1200, 30);\n    delay(max(40, int(cm * 8)));\n  } else { noTone(buzzer); delay(100); }\n}"
    6 =>
      "// STM32 Arduino core\nvoid setup() {\n  pinMode(PC13, OUTPUT);\n}\nvoid loop() {\n  int light = analogRead(PA0);\n  digitalWrite(PC13, light < 410);\n  delay(50);\n}"
    7 =>
      "// UNO sender (button module on D2)\nvoid setup() {\n  pinMode(2, INPUT);\n  Serial.begin(9600);\n}\nvoid loop() {\n  Serial.write(digitalRead(2) ? '1' : '0');\n  delay(50);\n}\n\n// NANO receiver: upload separately\n// void setup() {\n//   pinMode(13, OUTPUT);\n//   Serial.begin(9600);\n// }\n// void loop() {\n//   if (Serial.available())\n//     digitalWrite(13, Serial.read() == '1');\n// }\n// Disconnect the external UART wiring\n// while using the Uno/Nano USB uploader."
    8 =>
      "// UNO sender\nvoid setup() { Serial.begin(9600); }\nvoid loop() {\n  Serial.write('1');\n  delay(500);\n}\n\n// ESP32 receiver: separate sketch\n// void setup() { Serial.begin(9600); }\n// void loop() {\n//   if (Serial.available()) {\n//     char command = Serial.read();\n//     // Consume the level-shifted byte.\n//   }\n// }\n// UNO TX → HV channel\n// LV channel → ESP32 RX\n// Independent HV/LV rails, shared GND."
    9 =>
      "# Pico MicroPython\nfrom machine import Pin, I2C\nimport dht, ssd1306, time\n\nsensor = dht.DHT11(Pin(2))\ni2c = I2C(0, sda=Pin(4), scl=Pin(5))\nscreen = ssd1306.SSD1306_I2C(128,64,i2c)\nwhile True:\n    try:\n        sensor.measure()\n        screen.fill(0)\n        screen.text(str(sensor.temperature())+' C',0,0)\n        screen.text(str(sensor.humidity())+' %',0,16)\n        screen.show()\n    except OSError:\n        print('Sensor unavailable')\n    time.sleep(2)"
    10 =>
      "// ESP8266 Arduino core + DHT library\n#include <DHT.h>\nDHT sensor(D4, DHT11);\nvoid setup() {\n  Serial.begin(9600);\n  sensor.begin();\n  pinMode(D1, OUTPUT);\n  pinMode(D2, OUTPUT);\n  pinMode(D3, OUTPUT);\n}\nvoid loop() {\n  float t = sensor.readTemperature();\n  if (!isnan(t)) {\n    analogWrite(D1, t > 25 ? 255 : 0);\n    analogWrite(D2, t <= 25 ? 255 : 0);\n    analogWrite(D3, 0);\n    Serial.println(t);\n    // Simulation records a local event.\n    // Real Wi-Fi needs configuration.\n  }\n  delay(2000);\n}"
    11 =>
      "// Mega: Pi TX at 3.3 V → RX1 (pin 19)\n// Motor supply → L298N VM; common GND.\n// Driver enable must be asserted;\n// use the module's ENA jumper.\nvoid setup() {\n  Serial1.begin(9600);\n  pinMode(9, OUTPUT);\n  pinMode(8, OUTPUT);\n}\nvoid loop() {\n  if (Serial1.available()) {\n    char c = Serial1.read();\n    digitalWrite(9, c == 'F');\n    digitalWrite(8, c == 'B');\n  }\n}\n// Pi sender example:\n// import serial\n// s = serial.Serial('/dev/serial0',9600)\n// s.write(b'F')\n// s.write(b'S')  # stop"
    _ =>
      "// Free build checks your connections.\n// No arbitrary firmware is executed.\n// Pick a guided mission for a\n// reference sketch and behavior."
  }
}

///|
fn serial_panel(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  if model.mission >= 13 {
    return div(class="lesson-content", [
      h2("Wiring check"),
      p(
        attrs=attrs([("aria-live", "polite")]),
        if model.running {
          "The reference nets pass the static check. Try input events in the MoonRobo simulator."
        } else {
          "Complete the wiring and press Run to check the reference nets."
        },
      ),
    ])
  }
  let output = if !model.running {
    "Simulation is stopped.\nComplete the wiring and press Run."
  } else {
    match model.mission {
      0 =>
        "[virtual] UART9 · 3.3 V\n[virtual] TX → automatic interface\n[virtual] DATA bus → IDs 7 and 8\n[virtual] Separate motor supply\n\nExternal netlist complete.\nNo serial device opened.\nNo motor commands sent."
      1 => "[virtual] LED on\n[virtual] LED off\n[virtual] 500 ms half-period"
      2 =>
        if model.value > 50 {
          "[virtual] button HIGH\n[virtual] LED on"
        } else {
          "[virtual] button LOW\n[virtual] LED off"
        }
      3 =>
        "[virtual] ADC: \{model.value * 1023 / 100}\n[virtual] PWM: \{model.value * 255 / 100}\n[virtual] Brightness: \{model.value}%"
      4 =>
        "[virtual] ADC: \{model.value * 1023 / 100}\n[virtual] Servo angle: \{model.value * 180 / 100}°"
      5 =>
        "[virtual] Distance: \{model.value * 4 + 2} cm\n[virtual] Buzzer interval: \{model.value * 10 + 20} ms"
      6 =>
        "[virtual] Light level: \{model.value}%\n[virtual] Lamp: \{if model.value < 40 { "on" } else { "off" }}"
      9 | 10 =>
        "[virtual] Temperature: \{model.value / 2} °C\n[virtual] Humidity: 55%\n[virtual] Display / RGB updated\n[virtual] Network message stays local"
      12 =>
        "[virtual] Static netlist check passed.\nFree build has no firmware execution."
      _ =>
        "[virtual] Input: \{model.value}\n[virtual] Connected outputs updated"
    }
  }
  div(class="lesson-content", [
    div(class="lesson-caption", [
      h2("Serial monitor"),
      badge(
        if model.running {
          "Running"
        } else {
          "Stopped"
        },
        class=if model.running { "green" } else { "" },
      ),
    ]),
    pre(class="serial-output", attrs=attrs([("aria-live", "polite")]), output),
    label(class="input-control", [
      span(
        if model.mission == 5 {
          "Distance"
        } else if model.mission == 2 {
          "Button state"
        } else {
          "Simulated input"
        },
      ),
      input(input_type=Range, min=0, max=100, value=model.value.to_string(), on_input=s => {
        emit(Value(s))
      }),
      span("\{model.value}%"),
    ]),
    p(class="muted", "Behavioral simulation · Values are synthetic inputs."),
  ])
}
