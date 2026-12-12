///|
fn inactive_branch(row : Json) -> Bool {
  pg(row, "removed") == Json::boolean(true) ||
  pg(row, "dnp") == Json::boolean(true)
}

///|
/// One row is one physical passive branch. The two island IDs, including
/// those shared across rows, are the same identifiers the solver receives.
fn branch_symbol(row : Json) -> String {
  if inactive_branch(row) {
    return "M0 18H38L78 3M82 18H120"
  }
  match ps(pg(row, "land"), "kind") {
    "resistor" => "M0 18H30L35 8L45 28L55 8L65 28L75 8L85 28L90 18H120"
    "capacitor" => "M0 18H55M55 3V33M65 3V33M65 18H120"
    _ => "M0 18H40V6H80V30H40V18M80 18H120"
  }
}

///|
fn branch_terminal(row : Json) -> String {
  if ps(row, "to") == "" || inactive_branch(row) {
    return "M0 16H7M10 16a3 3 0 1 1 6 0a3 3 0 1 1 -6 0"
  }
  match voltage_input(ps(row, "boundary")) {
    Some(0.0) => "M0 16H12V22M2 22H22M5 26H19M9 30H15"
    Some(_) => "M0 16H12V5M5 12L12 5L19 12"
    None => "M0 16H10M10 12H18V20H10Z"
  }
}

///|
fn branch_value(row : Json) -> String {
  if inactive_branch(row) {
    return ps(row, "reason")
  }
  if pg(row, "nominal") is Number(n, ..) && n > 0 {
    let capacitor = ps(pg(row, "land"), "kind") == "capacitor"
    let units = if capacitor {
      [
        (1.0, "F"),
        (1.0e-3, "mF"),
        (1.0e-6, "µF"),
        (1.0e-9, "nF"),
        (1.0e-12, "pF"),
      ]
    } else {
      [(1.0e6, "MΩ"), (1.0e3, "kΩ"), (1.0, "Ω"), (1.0e-3, "mΩ")]
    }
    for (scale, unit) in units {
      if n >= scale {
        let value = (n / scale * 1.0e6).round() / 1.0e6
        let accuracy = ps(row, "tolerance")
        return "\{value} " +
          unit +
          (if accuracy == "" { "" } else { " ±" + accuracy + "%" })
      }
    }
  }
  ps(row, "display")
}

///|
fn desk_branch(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  row : Json,
  net : String,
  amps : Double?,
) -> Html {
  let land = pg(row, "land")
  let far = pg(land, "far")
  let reference = ps(land, "reference")
  let key = ps(land, "offset")
  let dest = ps(row, "to")
  let boundary = ps(row, "boundary")
  let selected = m.desk.branch == key
  let rail = if inactive_branch(row) {
    "Open"
  } else if dest == "" {
    "Unresolved pad"
  } else if boundary == "" {
    "Island " + dest
  } else {
    "Assume " + boundary + " V"
  }
  let end = if ps(far, "net") != "" { ps(far, "net") } else { "Unknown net" }
  button(
    class="mw-branch",
    disabled=m.busy,
    attrs=attrs([
      (
        "aria-label",
        "Edit " +
        reference +
        " · " +
        branch_value(row) +
        " · " +
        net +
        " to " +
        end,
      ),
      ("aria-expanded", if selected { "true" } else { "false" }),
    ]),
    on_click=emit(Field("desk-branch", key)),
    [
      span(class="mw-pole", [strong(net), span("Island " + ps(row, "from"))]),
      span(class="mw-symbol", [
        strong(reference + " · " + branch_value(row)),
        @svg.svg(view_box="0 0 120 36", [
          @svg.path(
            d=branch_symbol(row),
            stroke="currentColor",
            stroke_width=2,
            fill="none",
          ),
        ]),
        span(
          if amps is Some(a) {
            "\{(a*1.0e9).round()/1000} µA → near pad"
          } else {
            ps(row, "reason")
          },
        ),
      ]),
      @svg.svg(view_box="0 0 24 32", [
        @svg.path(
          d=branch_terminal(row),
          stroke="currentColor",
          stroke_width=2,
          fill="none",
        ),
      ]),
      span(class="mw-pole", [strong(end), span(rail)]),
    ],
  )
}

///|
fn desk_network(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  result : Json,
) -> Html {
  let currents = branch_currents(result)
  let nodes : Map[String, String] = Map([])
  for node in pa(pg(result, "nodes")) {
    nodes[ps(node, "id")] = ps(node, "net")
  }
  let rows = pa(pg(result, "rows"))
  div(
    class="mw-local",
    [
      div(class="mw-row", [h3("Local circuit"), span("Select a part to edit")]),
      ..rows.map(row => {
        let key = ps(pg(row, "land"), "offset")
        let net = nodes.get(ps(row, "from")).unwrap_or("Unknown net")
        div([
          desk_branch(emit, m, row, net, currents.get(key)),
          if m.desk.branch == key {
            node_branch(emit, row, currents, m.busy)
          } else {
            span("")
          },
        ])
      }),
    ],
  )
}

///|
fn desk_tau(result : Json) -> String {
  match pg(result, "rc") {
    { "tau": Number(t, ..), .. } => time_label(t)
    _ => "Unavailable"
  }
}

///|
fn predicted_dc(result : Json) -> String {
  if result == @json.null || ps(result, "state") == "no branches" {
    "Unknown voltage"
  } else {
    ps(result, "reading")
  }
}

///|
fn desk_readings(before : Json, after : Json) -> Html {
  let has_rc = pg(before, "rc") != @json.null || pg(after, "rc") != @json.null
  div(class="mw-prediction", attrs=attrs([("role", "status")]), [
    if predicted_dc(after) == "Unknown voltage" &&
      predicted_dc(before) == "Unknown voltage" {
      div(class="mw-reading", [
        strong("DC model"),
        span("Unknown voltage"),
        span("No passive branches"),
      ])
    } else {
      div(class="mw-reading", [
        strong("DC model"),
        span("Baseline · " + predicted_dc(before)),
        strong("Prediction · " + predicted_dc(after)),
      ])
    },
    if has_rc {
      div(class="mw-reading", [
        strong("RC time · τ"),
        span("Baseline · " + desk_tau(before)),
        strong("Prediction · " + desk_tau(after)),
      ])
    } else {
      span("")
    },
  ])
}
