///|
fn r2_read(value : StringView) -> Int32 {
  @string.parse_int(value) catch {
    _ => -1
  }
}

///|
fn r2_command(model : R2Sim, command : String) -> R2Sim {
  match command.split(":").to_array() {
    ["down", bit] => model.control(r2_read(bit), true)
    ["up", bit] => model.control(r2_read(bit), false)
    ["pulse", bit] if r2_read(bit) != 11 => {
      let key = r2_read(bit)
      model.control(key, true).control(key, false)
    }
    ["axis", stick, x, y] => model.axes(r2_read(stick), r2_read(x), r2_read(y))
    ["tick", ms] => model.tick(r2_read(ms))
    ["link"] if model.status == LinkLost =>
      { ..model.lost(), status: AwaitNeutral, }
    ["link"] | ["lost"] => model.lost()
    ["reset"] => r2_initial()
    _ => model
  }
}

///|
fn r2_position(x : Int32, y : Int32) -> String {
  "--x:\{(x + 53).to_double() / 1.06}%;--y:\{(79 - y).to_double() / 1.58}%;"
}

///|
fn r2_key(
  model : R2Sim,
  bit : Int32,
  x : Int32,
  y : Int32,
  caption : String,
  name : String,
  style : String,
) -> @rabbita.Html {
  button(
    class="r2-key \{style}",
    type_="button",
    attrs=attrs([
      ("style", r2_position(x, y)),
      ("data-r2-key", bit.to_string()),
      ("aria-label", name),
      (
        "aria-pressed",
        if r2_bit(model.buttons, bit) {
          "true"
        } else {
          "false"
        },
      ),
    ]),
    caption,
  )
}

///|
fn r2_stick(
  model : R2Sim,
  side : Int32,
  x : Int32,
  label : String,
) -> @rabbita.Html {
  let (dx, dy) = if side == 0 { model.left } else { model.right }
  button(
    class="r2-stick",
    type_="button",
    attrs=attrs([
      ("style", r2_position(x, -52) + "--dx:\{dx / 50}%;--dy:\{dy / 50}%;"),
      ("aria-label", label),
      ("data-r2-stick", side.to_string()),
    ]),
    [span("")],
  )
}

///|
fn r2_dot(x : Int32, y : Int32, class : String) -> @rabbita.Html {
  span(
    class~,
    attrs=attrs([
      ("style", "left:\{x.to_double() / 1.88}%;top:\{y.to_double() / 1.09}%;"),
    ]),
    "",
  )
}

///|
fn r2_screen(model : R2Sim) -> @rabbita.Html {
  let status = r2_status(model.status)
  div(class="r2-screen", [
    div(class="r2-display", [
      div(class="r2-display-heading", [
        span("VECTIE T1"),
        span(
          class=if model.status == Paused || model.status == LinkLost {
            "r2-fault"
          } else {
            "r2-indicator"
          },
          attrs=attrs([("role", "status")]),
          status,
        ),
      ]),
      if model.diagnostics {
        div(class="r2-diagnostics", [
          div([span("LEFT"), span("\{model.left.0} / \{model.left.1}")]),
          div([span("RIGHT"), span("\{model.right.0} / \{model.right.1}")]),
          div([span("SWITCH MASK"), span(model.buttons.to_string())]),
        ])
      } else {
        div(
          class="r2-fixture",
          attrs=attrs([("aria-label", "Simulated pick and place fixture")]),
          [
            r2_dot(147, 69, "r2-target"),
            match model.waypoint {
              Some((x, y)) => r2_dot(x, y, "r2-waypoint")
              None => span("")
            },
            r2_dot(model.block_x, model.block_y, "r2-block"),
            span(
              class="r2-gripper",
              attrs=attrs([
                (
                  "style",
                  "left:\{model.x.to_double() / 1.88}%;top:\{model.y.to_double() / 1.09}%;rotate:\{model.yaw}deg;",
                ),
              ]),
              if model.gripping {
                "■"
              } else {
                "┆"
              },
            ),
          ],
        )
      },
      div(class="r2-display-foot", [
        span(
          if model.completed {
            "PART PLACED"
          } else if model.diagnostics {
            "SELECT TO RETURN"
          } else {
            "PICK AND PLACE"
          },
        ),
        span("PITCH \{model.pitch}°"),
      ]),
    ]),
  ])
}

///|
fn render_r2(emit : @rabbita.Emit[String], model : R2Sim) -> @rabbita.Html {
  let held = [
    for
      i, key in [
        "Up", "Down", "Left", "Right", "X", "A", "B", "Y", "Fn", "Select", "Start",
        "L1", "L2", "R2", "R1",
      ] if r2_bit(model.buttons, i) => key
  ]
  main_(class="r2-app", [
    input(
      id="t1-r2-event",
      input_type=Text,
      attrs=attrs([("hidden", ""), ("aria-hidden", "true")]),
      on_input=value => emit(value),
    ),
    section(class="r2-heading", [
      a(class="r2-home", escape=true, href="/", "MoonWatt"),
      h1("T1 handheld console"),
      p("Simulate the supported-arm input session"),
    ]),
    div(class="r2-workspace", [
      div(class="r2-physical", [
        section(class="r2-side", [
          h2("Front"),
          div(class="r2-case r2-front", [
            r2_screen(model),
            div(class="r2-vents", [ for _ in 0..<9 => span("") ]),
            div(
              class="r2-dpad-body",
              attrs=attrs([("style", r2_position(-31, -13))]),
              "",
            ),
            r2_key(model, 0, -31, -3, "▲", "D-pad up", "r2-pad"),
            r2_key(model, 1, -31, -23, "▼", "D-pad down", "r2-pad"),
            r2_key(model, 2, -41, -13, "◀", "D-pad left", "r2-pad"),
            r2_key(model, 3, -21, -13, "▶", "D-pad right", "r2-pad"),
            r2_key(
              model, 4, 31, 1, "X", "X · mark waypoint", "r2-facekey r2-x",
            ),
            r2_key(
              model, 5, 45, -13, "A", "A · close gripper", "r2-facekey r2-a",
            ),
            r2_key(
              model, 6, 31, -27, "B", "B · open gripper", "r2-facekey r2-b",
            ),
            r2_key(
              model, 7, 17, -13, "Y", "Y · clear waypoint", "r2-facekey r2-y",
            ),
            r2_key(model, 8, 0, -26, "Fn", "Fn · pause", "r2-middle"),
            r2_key(
              model, 9, -10, -40, "SEL", "Select · input inspection", "r2-middle",
            ),
            r2_key(
              model, 10, 10, -40, "ST", "Start · acknowledge pause", "r2-middle",
            ),
            r2_stick(model, 0, -34, "Left stick · jog"),
            r2_stick(model, 1, 34, "Right stick · wrist"),
            div(class="r2-usb", [span("")]),
          ]),
        ]),
        section(class="r2-side", [
          h2("Rear"),
          div(class="r2-case r2-back", [
            div(class="r2-label", [span("VECTIE"), span("T1 CONTROL")]),
            div(class="r2-trigger-well", ""),
            r2_key(
              model, 14, -38, -1, "R1", "R1 · auxiliary input", "r2-trigger",
            ),
            r2_key(
              model, 13, -15, -1, "R2", "R2 · auxiliary input", "r2-trigger",
            ),
            r2_key(model, 12, 15, -1, "L2", "L2 · fine motion", "r2-trigger"),
            r2_key(
              model, 11, 38, -1, "L1", "L1 · hold to enable", "r2-trigger r2-enable",
            ),
            div(class="r2-cover", [span("SERVICE COVER")]),
            div(class="r2-usb", [span("")]),
          ]),
        ]),
      ]),
      section(class="r2-instructions", [
        h2("Pick and place"),
        p(
          "Hold L1, jog to the part, close the gripper, and release it in the marked square.",
        ),
        div(class="r2-legend", [
          div([span("Space / rear L1"), span("Hold to enable")]),
          div([span("WASD / left stick"), span("Jog")]),
          div([span("IJKL / right stick"), span("Wrist yaw and pitch")]),
          div([span("Arrow keys / D-pad"), span("Fine jog")]),
          div([span("Z / A · C / B"), span("Close · open gripper")]),
          div([span("P / Fn · Enter / Start"), span("Pause · acknowledge")]),
          div([
            span("Tab to Select"),
            span("Inspect all button and axis values"),
          ]),
        ]),
        div(class="r2-readout", [
          span("Held"),
          span(if held.is_empty() { "None" } else { held.join(" · ") }),
        ]),
        div(class="r2-actions", [
          button(
            class="button",
            type_="button",
            attrs=attrs([("data-r2-command", "link")]),
            if model.status == LinkLost {
              "Reconnect"
            } else {
              "Drop link"
            },
          ),
          button(
            class="button",
            type_="button",
            attrs=attrs([("data-r2-command", "reset")]),
            "Reset scene",
          ),
        ]),
      ]),
    ]),
  ])
}

///|
fn mount_r2_console() -> Unit {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_pure_state(
      r2_initial(),
      update=r2_command,
    )
    model.map(model => render_r2(emit, model))
  }).mount("app")
}
