///|
fn missions_view(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  if model.workspace == "robots" {
    div(class="learning-cards", [
      div(class="learning-card", [
        icon("layers"),
        h2("Build it, part by part"),
        p(
          "Place the structure, power, actuation, and sensing assemblies in order.",
        ),
        action(emit, Build, "Start assembly", "tools", class="button primary"),
      ]),
      div(class="learning-card", [
        icon("bulb"),
        h2("Find the part"),
        p(
          "Locate eight systems on the model. Rotate the view, use a hint, and test what you remember.",
        ),
        action(emit, Quiz, "Start quiz", "play", class="button primary"),
      ]),
      div(class="learning-card", [
        icon("robot"),
        h2("Take a virtual test drive"),
        p(
          "Walk, run, jump, and inspect the motion of a simplified educational model.",
        ),
        action(
          emit,
          Page("drive"),
          "Open test drive",
          "play",
          class="button primary",
        ),
      ]),
    ])
  } else {
    div(class="missions-page", [
      div(class="section-heading", [
        div([
          h2("Small builds. Real understanding."),
          p(class="muted", "Start with a spark, then connect the whole system."),
        ]),
        badge("\{@lab.missions().length() - 1} guided missions + free build"),
      ]),
      div(
        class="mission-grid",
        @lab.missions().mapi((i, mission) => {
          button(
            class=if i == 0 { "mission-card featured" } else { "mission-card" },
            on_click=emit(Mission(i)),
            [
              div(class="mission-card-top", [
                span(class="mission-icon", [
                  icon(
                    if i == 0 {
                      "board"
                    } else if i == 12 {
                      "plus"
                    } else {
                      "circuit"
                    },
                  ),
                ]),
                badge(
                  if model.completed.contains(i) {
                    "Completed"
                  } else {
                    mission.level
                  },
                  class=if model.completed.contains(i) { "green" } else { "" },
                ),
              ]),
              h3(mission.name),
              p(mission.description),
              div(class="mission-card-bottom", [
                span(
                  if i == 12 {
                    "Open-ended"
                  } else {
                    "\{mission.minutes} min · \{mission.wires.length()} connections"
                  },
                ),
                span(if i == 0 { "Your ELF project" } else { "Open mission" }),
              ]),
            ],
          )
        }),
      ),
    ])
  }
}

///|
fn exploration(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let circuits = model.workspace == "circuits"
  let board = @lab.board(model.board)
  let robot = @lab.robot(model.robot)
  let names = if circuits {
    @lab.board_parts_for(model.board)
  } else {
    @lab.robot_parts(model.robot)
  }
  let assembling = model.page == "assemble"
  let quiz = model.page == "quiz"
  div(class="explore-layout", [
    section(class="explore-main panel", [
      div(class="bench-toolbar", [
        div([
          span(
            class="eyebrow",
            if circuits {
              "BOARD EXPLORER"
            } else if model.page == "drive" {
              "VIRTUAL PROVING GROUND"
            } else {
              "ROBOT HANGAR"
            },
          ),
          h2(
            if circuits {
              @lab.component_name(model.board)
            } else {
              robot.name
            },
          ),
        ]),
        badge(
          if assembling {
            "Assembly \{model.assembly} / 8"
          } else if quiz {
            "Find the part"
          } else if circuits && model.board == "elf" {
            "V1.2 PCB source"
          } else {
            "Procedural study model"
          },
        ),
      ]),
      scene(emit, model),
      if circuits && model.board == "elf" && !assembling && !quiz {
        elf_wiring_view(emit, model)
      } else {
        div("")
      },
      if assembling && model.notice != "" {
        p(
          class="activity-feedback",
          attrs=attrs([("role", "status")]),
          model.notice,
        )
      } else {
        div("")
      },
      if model.page == "drive" {
        drive_controls(emit, model)
      } else if assembling {
        div(class="activity-bar", [
          span(
            if model.assembly >= 8 {
              "Assembly complete. All eight groups are in place."
            } else {
              "Next: \{names[model.assembly]}"
            },
          ),
          action(emit, AutoBuild, "Auto-build", "wand", class="small-button"),
        ])
      } else {
        div(class="activity-bar", [
          span("Choose a model to explore"),
          action(emit, Build, "Assemble", "tools", class="small-button"),
          action(emit, Quiz, "Find the part", "bulb", class="small-button"),
        ])
      },
      div(
        class="model-dock",
        if circuits {
          [
            button(
              class=if model.board == "elf" {
                "model-card selected"
              } else {
                "model-card"
              },
              on_click=emit(Board("elf")),
              [
                span(class="model-monogram", "ELF"),
                span("ELF 2 V1.2"),
                span(class="muted", "Your project"),
              ],
            ),
            ..@lab.boards().map(b => {
              button(
                class=if b.id == model.board {
                  "model-card selected"
                } else {
                  "model-card"
                },
                on_click=emit(Board(b.id)),
                [
                  span(class="model-monogram", b.chip),
                  span(b.name),
                  span(class="muted", @lab.logic_label(b.voltage)),
                ],
              )
            }),
          ]
        } else {
          @lab.robots().map(r => {
            button(
              class=if r.id == model.robot {
                "model-card selected"
              } else {
                "model-card"
              },
              on_click=emit(Robot(r.id)),
              [
                span(class="model-monogram", r.name),
                span(r.maker),
                span(class="muted", r.category),
              ],
            )
          })
        },
      ),
    ]),
    aside(class="explore-inspector panel", [
      if quiz {
        quiz_panel(emit, model, names)
      } else if circuits && model.board == "elf" && !assembling {
        hardware_panel(emit, model)
      } else {
        div(class="lesson-content", [
          div(class="lesson-caption", [
            badge(if circuits { "Electronics" } else { robot.category }),
            span(
              class="muted",
              if circuits {
                "Board anatomy"
              } else {
                robot.maker
              },
            ),
          ]),
          h2(
            if circuits {
              @lab.component_name(model.board)
            } else {
              robot.name
            },
          ),
          p(
            class="lesson-description",
            if circuits && model.board == "elf" {
              "The 120 × 75 mm carrier now comes from the original ELF V1.2 PCB: placed components, embedded connector models, copper, pads, vias and silkscreen. The FET3588 module and separate antenna panel follow your photo. Use Explode to inspect how the module mates to the carrier."
            } else if circuits {
              board.summary
            } else {
              robot.summary
            },
          ),
          div(
            class="metric-grid",
            if circuits {
              [
                metric(
                  "Logic",
                  if model.board == "elf" {
                    "3.3 V"
                  } else {
                    @lab.logic_label(board.voltage)
                  },
                ),
                metric(
                  "Controller",
                  if model.board == "elf" {
                    "RK3588"
                  } else {
                    board.chip
                  },
                ),
                metric(
                  if model.board == "elf" {
                    "Carrier"
                  } else {
                    "Clock"
                  },
                  if model.board == "elf" {
                    "120 × 75 mm"
                  } else {
                    board.clock
                  },
                ),
                metric(
                  "I/O",
                  if model.board == "elf" {
                    "P26 · 40 pin"
                  } else {
                    "\{board.gpio} pins"
                  },
                ),
              ]
            } else {
              [
                metric("Height", "\{robot.height} m"),
                metric("Mass", "\{robot.mass} kg"),
                metric("Joints", "\{robot.dof} DoF"),
                metric("Speed", number_label(robot.speed, "m/s")),
              ]
            },
          ),
          if model.board == "elf" && circuits {
            action(
              emit,
              Mission(0),
              "Open ELF wiring lesson",
              "circuit",
              class="button primary full-width",
            )
          } else {
            div("")
          },
          h3(if assembling { "Parts tray" } else { "Explore the parts" }),
          div(
            class="anatomy-list",
            names.mapi((i, name) => {
              button(
                id="part-\{i}",
                class=if (assembling && i == model.assembly) || i == model.part {
                  "anatomy-row active"
                } else {
                  "anatomy-row"
                },
                on_click=emit(if assembling { Place(i) } else { Part(i) }),
                [
                  span(
                    class="part-index",
                    if assembling && i < model.assembly {
                      "✓"
                    } else {
                      "\{i + 1}"
                    },
                  ),
                  span(name),
                  icon(if assembling { "plus" } else { "focus" }),
                ],
              )
            }),
          ),
          if model.part >= 0 && model.part < names.length() {
            div(class="learning-note", [
              icon("bulb"),
              div([
                h3(names[model.part]),
                p(
                  if circuits {
                    @lab.part_description(names[model.part])
                  } else {
                    robot_part_description(model.part)
                  },
                ),
              ]),
            ])
          } else {
            div("")
          },
          if circuits && model.board == "elf" {
            elf_details()
          } else {
            details([
              summary("Specifications & context"),
              p(
                if circuits {
                  "Flash: \{board.flash}. RAM: \{board.ram}. Analog: \{board.analog}. Wireless: \{board.wireless}."
                } else {
                  "Payload: \{number_label(robot.payload, "kg")}. Runtime: \{number_label(robot.runtime, "h")}. The source app's published comparison values are reproduced here as a dated learning reference."
                },
              ),
              p(
                "Procedural models show representative assemblies. They are not manufacturer CAD, pin-accurate fabrication files, or dynamically validated robot simulations.",
              ),
            ])
          },
        ])
      },
    ]),
  ])
}

///|
fn robot_part_description(index : Int32) -> String {
  match index {
    0 =>
      "The main structure carries loads and defines the mounting frames for the other assemblies."
    1 =>
      "The battery and power distribution feed the actuators and logic through their own protected rails."
    2 | 3 =>
      "Actuators, transmissions, and encoders turn motion commands into measured joint movement."
    4 =>
      "The central assembly connects structure, computation, and the rest of the moving body."
    5 | 6 =>
      "This assembly combines sensing or actuation with mechanical links. Its exact arrangement depends on the robot."
    _ =>
      "Cameras, inertial sensors, and other feedback help estimate the robot and its surroundings."
  }
}

///|
fn quiz_panel(
  emit : @rabbita.Emit[Msg],
  model : Model,
  names : Array[String],
) -> Html {
  if model.quiz >= 8 {
    div(class="lesson-content quiz-complete", [
      span(class="large-icon", [icon("check")]),
      h2("You know your way around."),
      p("\{model.score} of 8 parts found on the first try without a hint."),
      action(emit, Quiz, "Try again", "rotate", class="button primary"),
      action(emit, Page("explore"), "Keep exploring", "cube"),
    ])
  } else {
    div(class="lesson-content", [
      badge("Question \{model.quiz + 1} of 8"),
      h2("Find the \{names[quiz_target(model)].to_lower()}"),
      p(class="muted", "Select the part on the model or choose its name below."),
      div(
        class="anatomy-list",
        names.mapi((i, name) => {
          button(
            id="part-\{i}",
            class=if model.hint && i == quiz_target(model) {
              "anatomy-row active"
            } else {
              "anatomy-row"
            },
            on_click=emit(Answer(i)),
            [span(class="part-index", "\{i + 1}"), span(name)],
          )
        }),
      ),
      p(class="quiz-feedback", attrs=attrs([("role", "status")]), model.answer),
      div(class="quiz-actions", [
        action(emit, Hint, "Hint", "bulb"),
        action(
          emit,
          Next,
          if model.answered {
            "Next part"
          } else {
            "Skip"
          },
          "plus",
          class="button primary",
        ),
      ]),
      p(
        class="muted",
        "Score: \{model.score} · Only first-try answers without hints count.",
      ),
    ])
  }
}

///|
fn drive_controls(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  div(class="drive-controls", [
    input(id="drive-tick", hidden=true, value="", on_input=raw => {
      emit(Tick(raw))
    }),
    button(
      hidden=true,
      attrs=attrs([("data-drive", "hold")]),
      on_click=emit(Drive("hold")),
      "Hold",
    ),
    div(class="drive-stats", [
      metric("Virtual speed", "\{(model.motion.speed * 100).to_int()} cm/s"),
      metric("Distance", "\{(model.motion.distance * 100).to_int()} cm"),
      metric("Best jump", "\{(model.motion.best_jump * 100).to_int()} cm"),
    ]),
    div(class="drive-heading", [
      badge("Animated preview"),
      span("\{model.drive} · kinematic preview, no dynamics"),
    ]),
    div(
      class="drive-buttons",
      [
        ..[("forward", "W"), ("left", "A"), ("backward", "S"), ("right", "D")].map(pair => {
            button(
              class="button",
              title="Move \{pair.0}",
              attrs=attrs([
                ("data-drive", pair.0),
                ("aria-label", "Move \{pair.0}"),
              ]),
              on_click=emit(Drive(pair.0)),
              pair.1,
            )
          },
        ),
        ..[
          ("walk", "Walk"),
          ("run", "Run"),
          ("jump", "Jump"),
          ("flip", "Flip"),
          ("punch", "Punch"),
          ("kungfu", "Kung-fu"),
          ("idle", "Reset"),
        ].map(pair => {
          button(
            class=if model.drive == pair.0 { "button active" } else { "button" },
            attrs=attrs([("data-drive", pair.0)]),
            on_click=emit(Drive(pair.0)),
            pair.1,
          )
        }),
      ],
    ),
    p(
      class="muted",
      "WASD move · Shift run · Space jump · F flip · Q punch · E kung-fu · R reset",
    ),
  ])
}

///|
fn number_label(value : Double, unit : String) -> String {
  if value < 0 {
    "Not published"
  } else {
    "\{value} \{unit}"
  }
}

///|
fn comparison(emit : @rabbita.Emit[Msg], model : Model) -> Html {
  let circuits = model.workspace == "circuits"
  div(class="comparison-page panel", [
    div(class="section-heading", [
      div([
        h2(
          if circuits {
            "The right board for your idea."
          } else {
            "A closer look at the fleet."
          },
        ),
        p(
          class="muted",
          "Select a model to explore it. Reference values captured from the source labs on 25 Nov 2026.",
        ),
      ]),
      badge(if circuits { "8 boards" } else { "10 robots" }),
    ]),
    div(class="table-scroll", [
      table([
        thead([
          tr(
            if circuits {
              [
                ..[
                  "Board", "Controller", "Clock", "Flash", "RAM", "GPIO", "Wireless",
                  "Analog in", "Logic", "Reference price",
                ].map(name => th(name)),
              ]
            } else {
              [
                th("Robot"),
                ..[
                  ("height", "Height"),
                  ("mass", "Mass"),
                  ("dof", "DoF"),
                  ("speed", "Speed"),
                  ("payload", "Payload"),
                  ("runtime", "Runtime"),
                  ("price", "Reference price"),
                ].map(pair => {
                  th([
                    button(
                      class=if model.sort == pair.0 {
                        "sort-button active"
                      } else {
                        "sort-button"
                      },
                      on_click=emit(Sort(pair.0)),
                      [span(pair.1), icon("sort")],
                    ),
                  ])
                }),
              ]
            },
          ),
        ]),
        tbody(
          if circuits {
            @lab.boards().map(b => {
              tr([
                td([
                  button(class="table-model", on_click=emit(Board(b.id)), [
                    span(b.name),
                    span(class="muted", b.maker),
                  ]),
                ]),
                td(b.chip),
                td(b.clock),
                td(b.flash),
                td(b.ram),
                td("\{b.gpio}"),
                td(b.wireless),
                td(b.analog),
                td([badge(@lab.logic_label(b.voltage))]),
                td(@lab.board_reference_price(b.id)),
              ])
            })
          } else {
            let robots = @lab.robots()
            robots.sort_by((a, b) => {
              let av = robot_sort_value(a, model.sort)
              let bv = robot_sort_value(b, model.sort)
              if av > bv {
                -1
              } else if av < bv {
                1
              } else {
                0
              }
            })
            robots.map(r => {
              tr([
                td([
                  button(class="table-model", on_click=emit(Robot(r.id)), [
                    span(r.name),
                    span(class="muted", r.maker),
                  ]),
                ]),
                td("\{r.height} m"),
                td("\{r.mass} kg"),
                td("\{r.dof}"),
                td(number_label(r.speed, "m/s")),
                td(number_label(r.payload, "kg")),
                td(number_label(r.runtime, "h")),
                td(
                  if @lab.robot_reference_price(r.id) < 0 {
                    "Not published"
                  } else {
                    "$\{@lab.robot_reference_price(r.id)}"
                  },
                ),
              ])
            })
          },
        ),
      ]),
    ]),
    div(class="comparison-note", [
      icon("book"),
      p(
        if circuits {
          "I/O levels vary by board. A 5 V signal needs level conversion before entering a 3.3 V input. The ELF P26 project is available as its own lesson."
        } else {
          "These figures describe different versions and conditions. A missing value means it was not published in the source comparison. They do not establish a shared performance benchmark."
        },
      ),
    ]),
  ])
}

///|
fn robot_sort_value(robot : @lab.Robot, sort : String) -> Double {
  match sort {
    "height" => robot.height
    "mass" => robot.mass
    "dof" => robot.dof.to_double()
    "speed" => robot.speed
    "payload" => robot.payload
    "runtime" => robot.runtime
    "price" => @lab.robot_reference_price(robot.id).to_double()
    _ => 0
  }
}
