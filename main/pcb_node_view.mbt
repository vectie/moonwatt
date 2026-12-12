///|
fn node_branch(
  emit : @rabbita.Emit[PcbMsg],
  row : Json,
  currents : Array[Json],
  busy : Bool,
) -> Html {
  let land = pg(row, "land")
  let far = pg(land, "far")
  let key = ps(land, "offset")
  let name = ps(land, "reference")
  let removed = pg(row, "removed") == Json::boolean(true)
  let excluded = pg(row, "dnp") == Json::boolean(true)
  let label = if ps(far, "net") == "" { "Unassigned" } else { ps(far, "net") }
  div(class="pcb-source-card", [
    strong("\{name} · \{ps(land,"value")} · \{ps(row,"reason")}"),
    p(
      "\{name}:\{ps(land,"pin")} → \{name}:\{ps(far,"pin")} · \{label} · L\{ps(pg(far,"evidence"),"line")}",
    ),
    if excluded || removed {
      span("")
    } else {
      div(class="pcb-results", [
        p("Model value · \{ps(row,"display")}"),
        div(class="pcb-row", [
          pcb_input(
            emit,
            "node-value-" + key,
            name + " substitute · blank uses source",
            ps(row, "value"),
          ),
          pcb_input(
            emit,
            "node-volts-" + key,
            name + " far pad · V or blank for open",
            ps(row, "boundary"),
          ),
        ]),
        if currents.filter(i => ps(i, "id") == key)
          is [{ "amps": Number(amps, ..), .. }] {
          p("Into node · \{(amps*1.0e9).round()/1000} µA")
        } else {
          span("")
        },
      ])
    },
    if excluded {
      span("")
    } else {
      pcb_button(
        emit,
        "toggle-node:" + key,
        if removed {
          "Restore " + name
        } else {
          "Remove " + name
        },
        disabled=busy,
      )
    },
  ])
}

///|
fn node_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let c = m.circuit
  guard c.node_record() is Some(item) else { return span("") }
  let result = pg(item, "after")
  let before = pg(item, "before")
  let omitted = pa(pg(result, "omitted"))
  let rows = pa(pg(result, "rows"))
  let state = ps(result, "state")
  div(id="node-study", class="pcb-results", [
    h3(ps(item, "question")),
    p(
      ps(item, "boundary") +
      " Suggested GND and VCC_3V3 values are assumptions. Clear a voltage to leave that pad open.",
    ),
    if ps(pg(item, "trial"), "status") == "disconnected" {
      strong("Split net · only this island enters the calculation.")
    } else {
      span("")
    },
    pcb_input(
      emit,
      "node-prediction",
      "My prediction",
      c.settings.get("node-prediction").unwrap_or(""),
    ),
    div(
      class=if state == "solved" {
        "pcb-status connected"
      } else {
        "pcb-status indeterminate"
      },
      [
        strong("Model · " + ps(result, "reading")),
        p("Original assumptions · " + ps(before, "reading")),
        if pg(result, "range") is [Number(low, ..), Number(high, ..)] {
          p(
            "Independent tolerance limits · \{node_voltage(Some(low))} to \{node_voltage(Some(high))}",
          )
        } else {
          span("")
        },
        ..pa(pg(result, "issues")).map(issue => p(issue.stringify())),
      ],
    ),
    if !omitted.is_empty() {
      div(
        class="pcb-list",
        [
          strong("Outside this model"),
          ..omitted.map(o => {
            p(land_title(pg(o, "land")) + " · " + ps(o, "reason"))
          }),
        ],
      )
    } else {
      span("")
    },
    div(
      class="pcb-branches",
      rows.map(row => node_branch(emit, row, pa(pg(result, "currents")), m.busy)),
    ),
    rc_view(emit, c, pg(result, "rc")),
    pcb_input(
      emit,
      "node-explanation",
      "My explanation",
      c.settings.get("node-explanation").unwrap_or(""),
    ),
    div(class="pcb-row", [
      pcb_button(
        emit,
        "keep-node",
        if m.journal.history.contains(item) {
          "Model kept"
        } else {
          "Keep node trial"
        },
        primary=true,
        disabled=m.busy ||
          state == "invalid" ||
          m.journal.history.contains(item),
      ),
      pcb_button(emit, "reset-node", "Reset node model", disabled=m.busy),
    ]),
  ])
}
