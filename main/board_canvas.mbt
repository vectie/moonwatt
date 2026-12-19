///|
fn PcbInspector::desk_nodes(m : PcbInspector) -> Array[Json] {
  pa(pg(pg(m.schematic, "result"), "nodes"))
}

///|
fn PcbInspector::desk_terminal(m : PcbInspector, id : String) -> Json {
  for n in m.desk_nodes() {
    if ps(n, "offset") == id {
      return n
    }
  }
  @json.null
}

///|
fn PcbInspector::desk_steps(m : PcbInspector) -> Int32 {
  if m.study.start == "" ||
    m.study.start != m.circuit.probe ||
    m.study.finish == m.study.start ||
    m.desk_terminal(m.study.finish) == @json.null {
    return 0
  }
  pa(pg(m.study.route, "steps")).length()
}

///|
fn desk_id(n : Json) -> String {
  ps(n, "reference") + ":" + ps(n, "pin")
}

///|
fn PcbInspector::desk_title(m : PcbInspector) -> String {
  m.reference + (if m.desk.pin == "" { "" } else { ":" + m.desk.pin })
}

///|
fn PcbInspector::desk_net(m : PcbInspector) -> String {
  if !m.has_board() {
    return ""
  }
  if m.net != "" {
    return m.net
  }
  if m.desk_choice() is Some(p) {
    return ps(p, "net")
  }
  ""
}

///|
fn desk_signal(s : String) -> String {
  match s {
    "UART6--UART9--TX" => "UART9 TX"
    "UART6--UART9--RX" => "UART9 RX"
    "" => "Unassigned"
    _ => s
  }
}

///|
fn desk_canvas(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let d = m.desk
  let elf = m.is_elf()
  let data : Json = {
    "workspace": "circuits",
    "page": "desk",
    "device_board": d.family,
    "board": if m.is_pp() {
      "pp002111"
    } else if m.catalog_only() {
      "device"
    } else if elf {
      "elf"
    } else {
      "placements"
    },
    "nodes": [],
    "wires": [],
    "part": -1,
    "camera": d.camera,
    "side": d.side,
    "fit": d.fit,
    "zoom": d.zoom,
    "hardware_id": m.reference,
    "hardware_net": "",
    "elf_power": d.power.overlay(),
    "core_visible": d.core,
    "pin": if m.is_pp() || m.desk_choice() is Some(_) {
      d.pin
    } else {
      ""
    },
    "explore_pins": if elf {
      @json.to_json(@lab.pins({ id: "hero", kind: "elf", }))
    } else {
      @json.null
    },
    "source": pcb_digest(m.catalog),
    "placements": if m.has_catalog() {
      []
    } else {
      m
      .desk_parts()
      .map(p => {
        let r : Json = {
          "ref": ps(p, "reference"),
          "x": pg(p, "x"),
          "y": pg(p, "y"),
        }
        r
      })
    },
  }
  div(class="mw-canvas", [
    if m.loaded && m.desk_parts().is_empty() {
      div(class="mw-wait", "This design has no footprint positions.")
    } else if m.has_board() {
      div(
        id="viewport",
        attrs=attrs([
          ("data-scene", data.stringify()),
          (
            "aria-label",
            if elf {
              "ELF carrier 3D model"
            } else if m.catalog_only() || m.is_pp() {
              m.desk_board_name() + " reconstructed model"
            } else {
              "Footprint locations"
            },
          ),
        ]),
        ([] : Array[Html]),
      )
    } else {
      div(
        class="mw-wait",
        if m.busy {
          "Opening board…"
        } else {
          "Open a board to begin."
        },
      )
    },
    input(id="component-pick", hidden=true, on_input=s => {
      emit(Field("desk-part", s))
    }),
    div(
      class="mw-camera",
      [
        ..[("iso", "3/4"), ("top", "Top"), ("bottom", "Bottom")].map(p => {
          desk_btn(
            emit,
            Field("desk-camera", p.0),
            p.1,
            "",
            active=d.camera == p.0,
          )
        }),
        if elf {
          desk_btn(
            emit,
            Action("desk-core"),
            if d.core {
              "Hide core"
            } else {
              "Show core"
            },
            "layers",
          )
        } else {
          span("")
        },
      ],
    ),
    div(class="mw-orbit", [
      desk_btn(
        emit,
        Field("desk-camera", "iso"),
        "Fit board",
        "fit",
        compact=true,
      ),
      desk_btn(emit, Action("desk-out"), "Zoom out", "out", compact=true),
      desk_btn(emit, Action("desk-in"), "Zoom in", "in", compact=true),
      if m.has_catalog() || m.is_pp() {
        desk_btn(
          emit,
          Field("desk-camera", "component"),
          "Focus part",
          "chip",
          compact=true,
          active=d.camera == "component",
        )
      } else {
        span("")
      },
    ]),
  ])
}

///|
fn PcbInspector::pin_list(m : PcbInspector) -> Array[Json] {
  let source = m.desk_pin_rows()
  if m.has_catalog() &&
    @lab.hardware_component(m.reference) is Some(c) &&
    c.pins.length() > source.length() {
    return c.pins.map(p => {
      let pin : Json = { "pin": p.number, "net": p.net }
      pin
    })
  }
  source
}

///|
/// The carrier top is rotated 180° relative to its KiCad XY drawing.
/// Turning over the board reverses rows, not the order of columns.
fn header_layout(pins : Array[Json], backside : Bool) -> Array[Json] {
  let indexed : Map[String, Json] = Map([])
  for pin in pins {
    indexed[ps(pin, "pin")] = pin
  }
  let rows : Array[Json] = []
  for i in 0..<40 {
    let n = 39 - i / 2 * 2 + (if backside { 1 - i % 2 } else { i % 2 })
    guard indexed.get(n.to_string()) is Some(pin) else { return [] }
    rows.push(pin)
  }
  rows
}

///|
fn desk_pins(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  grid : Bool,
) -> Html {
  let pins = m.pin_list()
  let header = grid && m.is_elf() && m.reference == "P26" && pins.length() == 40
  fn pin_button(p : Json) -> Html {
    let n = ps(p, "pin")
    let id = ps(p, "offset")
    let title = m.reference +
      ":" +
      n +
      " · " +
      desk_signal(ps(p, "net")) +
      (if id == "" { "" } else { " · L" + ps(pg(p, "evidence"), "line") })
    let chosen = if id != "" { id == m.desk.offset } else { n == m.desk.pin }
    button(
      class="mw-pin",
      title~,
      disabled=m.busy,
      attrs=attrs([
        ("aria-label", title),
        ("aria-pressed", if chosen { "true" } else { "false" }),
      ]),
      on_click=emit(
        if id == "" {
          Field("desk-pin", n)
        } else {
          Field("desk-land", id)
        },
      ),
      [
        span(if n == "" { "–" } else { n }),
        if header {
          span("")
        } else {
          span(desk_signal(ps(p, "net")))
        },
      ],
    )
  }
  if header {
    div(
      class="mw-bank",
      header_layout(pins, m.desk.side == "back").map(pin_button),
    )
  } else if pins.is_empty() {
    p("No pin records available.")
  } else {
    div(
      class="mw-list",
      [
        div(class="mw-list-head", [span("Pin"), span("Signal")]),
        ..pins.map(pin_button),
      ],
    )
  }
}

///|
fn desk_missing(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  if m.busy {
    return p("Resolving the selected land…")
  }
  if m.catalog_only() {
    return catalog_scope(emit, m)
  }
  if !m.loaded {
    return desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open")
  }
  div(class="mw-missing", [
    strong(
      if m.circuit.pin() is Some(_) {
        "No copper path available"
      } else {
        "No matching source land"
      },
    ),
    p(
      if m.desk_source() == "ELF UART excerpt" {
        "The excerpt covers TX and RX only. Load the full ELF design to inspect other pins."
      } else {
        "Choose a numbered land with a net, or open the corresponding KiCad file."
      },
    ),
    desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open"),
  ])
}

///|
fn desk_board(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let id = m.desk_title()
  let net = m.desk_net()
  let other = m.desk_terminal(m.study.finish)
  let count = m.desk_steps()
  let physical = m.is_elf() &&
    m.reference == "P26" &&
    m.pin_list().length() == 40
  let value = if m.has_catalog() &&
    @lab.hardware_component(m.reference) is Some(part) {
    [part.value, part.footprint, part.side].filter(s => s != "").join(" · ")
  } else {
    match m.desk_parts().filter(p => ps(p, "reference") == m.reference).get(0) {
      Some(c) => ps(c, "value")
      None => ""
    }
  }
  div(class="mw-stage", [
    div(class="mw-board-surface", [
      desk_canvas(emit, m),
      if physical {
        div(class="mw-pinstrip", [
          div(class="mw-row", [
            h3(
              "P26 · " + (if m.desk.side == "back" { "Bottom" } else { "Top" }),
            ),
            span(id + " · " + desk_signal(net)),
          ]),
          desk_pins(emit, m, true),
        ])
      } else {
        span("")
      },
    ]),
    aside(class="mw-panel", [
      div(class="mw-part", [
        div(class="mw-row", [
          h1(if m.has_board() { id } else { "Board" }),
          desk_btn(
            emit,
            Field("desk-popup", "search"),
            "Select component",
            "find",
            compact=true,
          ),
        ]),
        strong(desk_signal(net)),
        if desk_signal(net) != net && net != "" {
          code(net)
        } else {
          span("")
        },
      ]),
      if physical {
        div(class="mw-spec", [h3("40-pin header"), p(value)])
      } else {
        div(class="mw-contacts", [
          div(class="mw-row", [
            h3(m.reference),
            span("\{m.pin_list().length()} pins"),
          ]),
          if value != "" {
            p(value)
          } else {
            span("")
          },
          desk_pins(emit, m, false),
        ])
      },
      div(class="mw-path", [
        h2([desk_icon("layers"), span("Copper path")]),
        if count > 0 && other != @json.null {
          div(class="mw-path-info", [
            div([strong(id), desk_icon("arrow"), strong(desk_id(other))]),
            p("\{count} regions · " + ps(pg(m.report, "result"), "status")),
            desk_btn(
              emit,
              Field("desk-page", "copper"),
              "Trace in copper",
              "copper",
              primary=true,
            ),
          ])
        } else if m.report != @json.null {
          div([
            p("Net · " + ps(pg(m.report, "result"), "status")),
            desk_btn(
              emit,
              Field("desk-page", "copper"),
              "Inspect copper",
              "copper",
              primary=true,
            ),
          ])
        } else {
          desk_missing(emit, m)
        },
      ]),
    ]),
  ])
}

///|
fn catalog_scope(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let net = m.desk_net()
  let is_photo = m.desk.family == "s3"
  let refs : Array[String] = []
  if net != "" && m.desk.page == "circuit" {
    for part in m.catalog_parts() {
      for p in part.pins {
        if p.net == net {
          refs.push(part.id + ":" + p.number)
        }
      }
    }
  }
  div(class="mw-missing", [
    strong(
      if is_photo {
        "S3-N16R8 · photo and header comparison"
      } else {
        "PRX100-DDR V1.2 · schematic assignments only"
      },
    ),
    p(
      if is_photo {
        "21 legible header labels. Other assignments and module links are inferred."
      } else {
        "The 2021 DDRV1.0 schematic identifies pins. Physical routes remain unknown."
      },
    ),
    board_review(emit, m.reference, m.desk.pin, net),
    desk_btn(emit, Field("sheet-photo-view", "layout"), "Photo traces", "photo"),
    if refs.length() > 0 {
      div(
        class="mw-assignments",
        [
          h3("\{refs.length()} catalog pins · " + net),
          ..refs.map(id => {
            button(class="mw-btn", on_click=emit(Field("desk-part", id)), id)
          }),
        ],
      )
    } else {
      span("")
    },
    desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open"),
    desk_link(
      "/?lab=1#workspace=circuits&page=devices&device=" + m.desk.family,
      "Open board in Lab",
    ),
  ])
}
