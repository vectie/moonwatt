///|
fn node_branch(
  emit : @rabbita.Emit[PcbMsg],
  row : Json,
  currents : Map[String, Double],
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
          if pg(row, "to") == @json.null && pg(row, "from") != @json.null {
            p("Check the far pad in Copper & continuity.")
          } else {
            pcb_input(
              emit,
              "node-volts-" + key,
              name + " far pad · V or blank",
              ps(row, "boundary"),
            )
          },
        ]),
        if ps(row, "to") != "" {
          branch_path(emit, row, busy)
        } else {
          span("")
        },
        if currents.get(key) is Some(amps) {
          p("Into near pad · \{(amps*1.0e9).round()/1000} µA")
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
fn branch_currents(result : Json) -> Map[String, Double] {
  let currents : Map[String, Double] = Map([])
  for branch in pa(pg(result, "currents")) {
    if branch is { "id": String(id), "amps": Number(amps, ..), .. } {
      currents[id] = amps
    }
  }
  currents
}

///|
fn node_view(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  record~ : Json? = None,
) -> Html {
  let c = m.circuit
  guard (if record is Some(_) { record } else { c.node_record() }) is Some(item) else {
    return span("")
  }
  let result = pg(item, "after")
  let before = pg(item, "before")
  let omitted = pa(pg(result, "omitted"))
  let rows = pa(pg(result, "rows"))
  let state = ps(result, "state")
  div(id="node-study", class="pcb-results", [
    h3(ps(item, "question")),
    lab_comparison(emit, m, result),
    p(ps(item, "boundary")),
    if ps(item, "solver") == "copper-dc/1" {
      node_scope_view(emit, c, result, m.busy)
    } else {
      div(class="pcb-status", [
        strong("Independent terminals · historical model"),
        pcb_button(
          emit,
          "probe:" + c.probe,
          "Start a copper model",
          disabled=m.busy,
        ),
      ])
    },
    if ps(pg(item, "trial"), "status") == "disconnected" {
      strong("Split net · only the selected island enters from this net.")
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
        ..pa(pg(result, "issues")).map(issue => {
          p(
            match issue {
              String(t) => t
              _ => issue.stringify()
            },
          )
        }),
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
    if record is Some(_) && ps(item, "solver") == "copper-dc/1" {
      span("")
    } else {
      let currents = branch_currents(result)
      div(
        class="pcb-branches",
        rows.map(row => node_branch(emit, row, currents, m.busy)),
      )
    },
    rc_view(emit, c, pg(result, "rc")),
    if ps(item, "solver") == "copper-dc/1" {
      observation_view(emit, c, item)
    } else {
      span("")
    },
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

///|
fn branch_path(emit : @rabbita.Emit[PcbMsg], row : Json, busy : Bool) -> Html {
  let land = pg(row, "land")
  let far = pg(land, "far")
  let next = pa(pg(row, "next")).filter_map(p => {
    match p {
      String(x) => Some(x)
      _ => None
    }
  })
  let dest = ps(row, "to")
  let expanded = pg(row, "expanded") == Json::boolean(true)
  div(class="pcb-results", [
    p(
      "Island \{ps(row,"from")} → \{ps(land,"reference")} → island \{dest} · \{ps(far,"net")}",
    ),
    if pg(row, "shared") == Json::boolean(true) {
      strong("Shared copper · one voltage applies to all connected pads.")
    } else {
      span("")
    },
    if expanded {
      p("Included in this study")
    } else if !next.is_empty() {
      let hint = if next.length() <= 4 {
        next.join(", ")
      } else {
        "\{next.length()} passive positions"
      }
      div([
        p("Next on \{ps(far,"net")} · \{hint}"),
        pcb_button(
          emit,
          "extend:" + dest,
          "Follow through " + ps(land, "reference"),
          disabled=busy,
        ),
      ])
    } else {
      span("")
    },
  ])
}

///|
fn node_scope_view(
  emit : @rabbita.Emit[PcbMsg],
  c : CircuitStudy,
  result : Json,
  busy : Bool,
) -> Html {
  let nodes = pa(pg(result, "nodes"))
  if nodes.is_empty() {
    return span("")
  }
  let state = ps(result, "state")
  let net = ps(nodes[0], "net")
  let rows = pa(pg(result, "rows"))
  let jump = rows
    .filter(r => {
      !pa(pg(r, "next")).is_empty() &&
      pg(r, "expanded") == Json::boolean(false) &&
      pg(r, "removed") == Json::boolean(false) &&
      pg(r, "dnp") == Json::boolean(false)
    })
    .get(0)
  div(
    class="pcb-source-card",
    [
      strong(
        "Modeled islands \{nodes.length()} · Passive positions \{rows.length()} · Omissions \{pa(pg(result,"omitted")).length()}",
      ),
      ..nodes.mapi((i, n) => {
        let volts = match pg(n, "volts") {
          Number(v, ..) => node_voltage(Some(v))
          _ =>
            if state == "floating" || state == "solved" {
              "Floating"
            } else {
              "Unresolved"
            }
        }
        let role = if i == 0 { "Probe" } else { "Included" }
        let drive = if pg(n, "driven") == Json::boolean(true) {
          " · fixed"
        } else {
          ""
        }
        p(
          "\{role} · island \{ps(n,"id")} · \{ps(n,"net")} · Lands \{ps(n,"count")} · \{volts}\{drive}",
        )
      }),
      if state == "no branches" {
        p(
          "Inspect the connected lands. A device model or external load is needed for a passive prediction.",
        )
      } else if state == "floating" &&
        suggested_boundary(net) == "" &&
        jump is Some(link) {
        p(
          "No drive reaches this probe yet. Follow through \{ps(pg(link,"land"),"reference")} to include the next island.",
        )
      } else if state == "floating" {
        p(
          "This model has no DC path to a fixed source. Assign a reference or include a connected branch.",
        )
      } else {
        span("")
      },
      div(class="pcb-row", [
        pcb_input(
          emit,
          "node-drive",
          "Probe island · V or blank for undriven",
          c.settings.get("node-drive").unwrap_or(""),
        ),
        pcb_button(emit, "node-ground", "Set probe to 0 V", disabled=busy),
        if net == "VCC_3V3" {
          pcb_button(emit, "node-supply", "Assume 3.3 V", disabled=busy)
        } else {
          span("")
        },
      ]),
      p(
        class="muted",
        "GND and VCC_3V3 on far pads suggest 0 V and 3.3 V. Blank removes that drive. Other connections on the island still apply.",
      ),
    ],
  )
}
