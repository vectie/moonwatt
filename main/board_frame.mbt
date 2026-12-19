///|
fn desk_icon(name : String) -> Html {
  let path = match name {
    "power" => "M13 2L4 14h7l-1 8 10-12h-8z"
    "photo" => "M3 6h5l2-3h4l2 3h5v14H3zM16 13a4 4 0 1 1-8 0 4 4 0 1 1 8 0"
    "case" => "M6 3h9l4 4v14H6zM14 3v5h5M9 12h7M9 16h5"
    "panel" => "M3 4h18v16H3zM15 4v16"
    "external" => "M14 3h7v7M21 3L10 14M10 5H4v15h15v-6"
    "mark" =>
      "M4 17l7-10M13 17l7-10M6 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0M13 6a2 2 0 1 1-4 0 2 2 0 1 1 4 0M15 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0M22 6a2 2 0 1 1-4 0 2 2 0 1 1 4 0"
    "board" => "M12 2L3 7v10l9 5 9-5V7z M3 7l9 5 9-5M12 12v10"
    "export" => "M12 3v12M7 10l5 5 5-5M4 15v5h16v-5"
    "circuit" =>
      "M4 6h5l3 6h8M4 18h5l3-6M6 6a2 2 0 1 1-4 0 2 2 0 1 1 4 0M6 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0M22 12a2 2 0 1 1-4 0 2 2 0 1 1 4 0"
    "open" => "M3 18V5h7l2 3h8v3M3 19h16l3-8H6z"
    "find" => "M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0M15 15l6 6"
    "down" => "M6 9l6 6 6-6"
    "fit" => "M3 9V4h6M15 4h6v5M21 15v5h-6M9 20H3v-5"
    "in" => "M5 12h14M12 5v14"
    "out" => "M5 12h14"
    "chip" =>
      "M5 5h14v14H5zM9 2v3M15 2v3M9 19v3M15 19v3M2 9h3M2 15h3M19 9h3M19 15h3M9 9h6v6H9z"
    "arrow" => "M3 12h17M14 6l6 6-6 6"
    "layers" | "copper" => "M2 7l10-5 10 5-10 5zM2 12l10 5 10-5M2 17l10 5 10-5"
    "local" => "M3 4h18v13H3zM12 17v4M7 21h10"
    "menu" => "M3 6h18M3 12h18M3 18h18"
    "close" => "M5 5l14 14M19 5L5 19"
    _ => return icon(name)
  }
  span(class="mw-icon", attrs=attrs([("aria-hidden", "true")]), [
    @svg.svg(view_box="0 0 24 24", [
      @svg.path(d=path, stroke="currentColor", fill="none"),
    ]),
  ])
}

///|
fn desk_btn(
  emit : @rabbita.Emit[PcbMsg],
  msg : PcbMsg,
  title : String,
  glyph : String,
  active~ : Bool = false,
  primary~ : Bool = false,
  compact~ : Bool = false,
  disabled~ : Bool = false,
) -> Html {
  let cls = "mw-btn" +
    (if active { " is-on" } else { "" }) +
    (if primary { " mw-primary" } else { "" }) +
    (if compact { " mw-compact" } else { "" })
  button(
    type_="button",
    class=cls,
    title~,
    disabled~,
    attrs=attrs([("aria-label", title)]),
    on_click=emit(msg),
    [
      if glyph != "" {
        desk_icon(glyph)
      } else {
        span("")
      },
      if compact {
        span("")
      } else {
        span(title)
      },
    ],
  )
}

///|
fn desk_link(url : String, title : String) -> Html {
  a(
    class="mw-btn",
    escape=true,
    href=url,
    attrs=attrs([("target", "_blank"), ("rel", "noopener")]),
    title,
  )
}

///|
fn PcbInspector::desk_board_name(m : PcbInspector) -> String {
  if m.is_pp() {
    return "PP002111.02"
  }
  if m.catalog_only() {
    if m.desk.family == "s3" {
      "ESP32-S3"
    } else {
      "PRX100-D"
    }
  } else if m.is_elf() {
    "ELF 2 V1.2"
  } else if !m.loaded {
    "Board"
  } else {
    ps(pg(m.catalog, "source"), "path")
  }
}

///|
fn PcbInspector::desk_source(m : PcbInspector) -> String {
  if m.is_elf() && m.desk.power.active {
    return "ELF 2 V1.2 · power"
  }
  if m.is_pp() {
    return "PP002111.02 · two photos"
  }
  if m.catalog_only() {
    return if m.desk.family == "s3" {
      "ESP32-S3 · photo"
    } else {
      "PRX100-DDR V1.2 · DDRV1.0 drawing"
    }
  }
  if !m.loaded {
    return if m.busy { "Loading source…" } else { "No source loaded" }
  }
  if m.is_excerpt() {
    return "ELF UART excerpt"
  }
  ps(pg(m.catalog, "source"), "path")
}

///|
fn desk_header(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let d = m.desk
  if d.page == "library" || d.page == "investigations" {
    return library_header(emit, m)
  }
  header(class="mw-header", [
    desk_brand(emit),
    button(
      class="mw-source",
      on_click=emit(Field("desk-page", "library")),
      title="Change board",
      [span(m.desk_board_name()), desk_icon("down")],
    ),
    nav(
      class="mw-nav",
      attrs=attrs([("aria-label", "Board views")]),
      [
        ..[
          ("board", "3D Board"),
          ("copper", "Copper"),
          ("nets", "Net map"),
          ("layout", "PCB layout"),
          ("circuit", "Circuit"),
        ]
        .filter(pair => m.has_catalog() || !(pair.0 is ("nets" | "layout")))
        .map(pair => {
          button(
            class="mw-tab",
            attrs=attrs([
              ("aria-pressed", if d.page == pair.0 { "true" } else { "false" }),
            ]),
            on_click=emit(Field("desk-page", pair.0)),
            [
              desk_icon(
                match pair.0 {
                  "nets" => "mark"
                  "layout" => "chip"
                  _ => pair.0
                },
              ),
              span(pair.1),
            ],
          )
        }),
      ],
    ),
    div(class="mw-actions", [
      desk_btn(
        emit,
        Field("desk-popup", "search"),
        "Find a part or pin",
        "find",
      ),
      desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open"),
      if m.has_catalog() {
        button(
          class="mw-btn ep-toggle",
          title=m.desk_board_name() + " power study",
          disabled=m.busy,
          attrs=attrs([
            ("aria-pressed", if d.power.active { "true" } else { "false" }),
            ("aria-label", "Power"),
          ]),
          on_click=emit(Action("elf-power")),
          [desk_icon("power"), span("Power")],
        )
      } else {
        span("")
      },
      desk_btn(
        emit,
        Action("desk-toggle"),
        if d.collapsed {
          "Show inspector"
        } else {
          "Hide inspector"
        },
        "panel",
        compact=true,
      ),
      desk_btn(
        emit,
        Field("desk-popup", "tools"),
        "More tools",
        "menu",
        compact=true,
      ),
    ]),
  ])
}

///|
fn desk_search(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let q = m.desk.search.trim().to_owned().to_upper()
  let results : Array[Html] = []
  fn add_part(id : String, value : String, pin : String) {
    if results.length() >= 24 {
      return
    }
    let name = if pin == "" { id } else { id + ":" + pin }
    results.push(
      button(
        class="mw-result",
        disabled=m.busy,
        on_click=emit(Field("desk-part", name)),
        [strong(name), span(value)],
      ),
    )
  }
  if m.is_pp() {
    if q != "" {
      if q.split(":").to_array() is [owner, number] &&
        @pp.terminal(owner.to_owned(), number.to_owned()) is Some(t) {
        add_part(owner.to_owned(), "Package only · " + t.signal, t.number)
      }
      if m.desk.pp.mode != "verified" &&
        m.desk.page is ("copper" | "circuit") &&
        q.contains(".") {
        for n in pp_cases {
          if results.length() >= 24 {
            break
          }
          if n.id.to_upper().has_prefix(q) {
            let caption = if n.group == "Test pair" {
              "Geometry check only"
            } else {
              "Inferred · " + n.group
            }
            results.push(
              button(
                class="mw-result",
                disabled=m.busy,
                on_click=emit(Field("pp-route", n.id)),
                [strong(n.id), span(caption)],
              ),
            )
          }
        }
      }
      for pkg in @pp.pinouts {
        for pin in pkg.terminals {
          let key = pkg.owner + ":" + pin.number
          if (q.contains(":") && key != q && key.has_prefix(q)) ||
            (!q.contains(":") && pin.signal.to_upper().contains(q)) {
            add_part(pkg.owner, "Package only · " + pin.signal, pin.number)
          }
        }
      }
    }
    for part in @pp.parts {
      for pad in @pp.pads(part) {
        if q.contains(":") && (part.id + ":" + pad.id).to_upper().contains(q) {
          add_part(part.id, "Local contact · " + part.name, pad.id)
        }
      }
      if part.id == q {
        add_part(part.id, part.name, "")
      }
    }
    for part in @pp.parts {
      if part.id != q &&
        (
          part.id.contains(q) ||
          part.name.to_upper().contains(q) ||
          part.label.to_upper().contains(q)
        ) {
        add_part(part.id, part.name, "")
      }
    }
  } else if m.has_catalog() {
    let parts = m.catalog_parts()
    for c in parts {
      if c.id.to_upper().contains(q) || c.value.to_upper().contains(q) {
        add_part(c.id, c.value, "")
      }
    }
    if q != "" && results.length() < 24 {
      for c in parts {
        if c.id.has_prefix("CORE.") {
          continue
        }
        for p in c.pins {
          if p.number != "" &&
            (
              (c.id + ":" + p.number).to_upper().contains(q) ||
              p.net.to_upper().contains(q) ||
              desk_signal(p.net).to_upper().contains(q)
            ) {
            add_part(c.id, p.net, p.number)
          }
        }
        if results.length() >= 24 {
          break
        }
      }
    }
  } else {
    for c in m.desk_parts() {
      let id = ps(c, "reference")
      if q.split(":").to_array() is [part, n] &&
        part.to_owned() == id.to_upper() &&
        n != "" {
        add_part(id, ps(c, "value"), n.to_owned())
      } else if id.to_upper().contains(q) ||
        ps(c, "value").to_upper().contains(q) {
        add_part(id, ps(c, "value"), "")
      }
    }
  }
  div([
    input(
      id="mw-find",
      placeholder=if m.is_pp() {
        "H6, XC7A75T, F1:P8…"
      } else {
        "P26:8, R37, 10K…"
      },
      value=m.desk.search,
      attrs=attrs([("aria-label", "Find a part or pin"), ("autofocus", "")]),
      on_input=emit.map(s => Field("desk-find", s)),
    ),
    if !m.has_board() {
      p(
        if m.busy {
          "Reading the design…"
        } else {
          "Open a board to search its parts."
        },
      )
    } else if results.is_empty() {
      p("No matching part. Try a reference or a value.")
    } else {
      div(class="mw-matches", results)
    },
  ])
}

///|
fn desk_popup(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let popup = m.desk.popup
  if popup == "" {
    return span("")
  }
  let heading = match popup {
    "tools" => "Workspace"
    "open" => "Open PCB"
    "search" => "Find a part or pin"
    _ => "Source details"
  }
  div(class="mw-backdrop", [
    button(
      class="mw-dismiss",
      attrs=attrs([("aria-label", "Dismiss"), ("tabindex", "-1")]),
      on_click=emit(Field("desk-popup", "")),
      "",
    ),
    section(
      class="mw-dialog",
      attrs=attrs([
        ("role", "dialog"),
        ("aria-modal", "true"),
        ("aria-label", heading),
      ]),
      [
        div(class="mw-row", [
          h2(heading),
          desk_btn(
            emit,
            Field("desk-popup", ""),
            "Close",
            "close",
            compact=true,
          ),
        ]),
        match popup {
          "search" => desk_search(emit, m)
          "open" =>
            div(class="mw-open", [
              label([
                span("KiCad design (.kicad_pcb)"),
                input(
                  id="pcb-design-file",
                  input_type=@html.File,
                  accept=".kicad_pcb",
                ),
              ]),
              pcb_button(
                emit,
                "board-file",
                "Import local design",
                primary=true,
                disabled=m.busy,
              ),
              p(
                "Files stay on this device. Export your case before changing boards.",
              ),
              pcb_button(emit, "demo", "Open ELF UART excerpt", disabled=m.busy),
              pcb_button(
                emit,
                "demo-rc",
                "Open 100 ns RC example",
                disabled=m.busy,
              ),
            ])
          "tools" =>
            div(class="mw-open", [
              button(class="mw-btn", attrs=attrs([("data-action", "theme")]), [
                icon("sun"),
                span("Toggle theme"),
              ]),
              pcb_button(
                emit,
                "download-handoff",
                "Export current case",
                disabled=m.busy || !m.loaded,
              ),
              desk_btn(
                emit,
                Field("desk-page", "library"),
                "Board library",
                "board",
              ),
              desk_btn(
                emit,
                Field("desk-page", "investigations"),
                "Investigations",
                "case",
              ),
              desk_link("/?inspect=pcb", "Advanced PCB inspector"),
              desk_link("/?lab=1", "Lab · lessons and robots"),
              desk_link("/?console=r2", "T1 console"),
              p(
                "Investigations shares your open board. Lab, console and the advanced inspector open in a new tab.",
              ),
            ])
          _ if m.is_pp() => pp_sources(emit)
          _ if m.is_elf() && m.desk.power.active => power_sources(m.desk.power)
          _ if m.catalog_only() && m.desk.power.active =>
            catalog_power_sources(m.desk.family)
          _ =>
            div(class="mw-open", [
              strong(m.desk_source()),
              code(pcb_digest(m.catalog)),
              p(
                if m.catalog_only() {
                  m.evidence_note() +
                  ". The original PCB is required to establish physical routes."
                } else if m.is_elf() {
                  "The 3D catalog includes reconstructed parts. Copper and circuit results use only the loaded KiCad design."
                } else {
                  "The placement view shows source footprint origins. Component bodies and board outline are unavailable."
                },
              ),
              if m.circuit.pin() is Some(pin) {
                p("Selected land · L" + ps(pg(pin, "evidence"), "line"))
              } else {
                span("")
              },
              desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open"),
            ])
        },
      ],
    ),
  ])
}

///|
fn desk_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let d = m.desk
  div(
    class="mw-desk mw-" +
      d.page +
      (if d.collapsed { " mw-collapsed" } else { "" }),
    attrs=attrs([("data-page", d.page)]),
    [
      a(class="skip-link", escape=true, href="#workspace", "Skip to workspace"),
      desk_header(emit, m),
      if m.error != "" {
        div(class="mw-warning", attrs=attrs([("role", "alert")]), [
          span(m.error),
          desk_btn(emit, Field("desk-popup", "open"), "Open PCB", "open"),
        ])
      } else {
        span(class="mw-spacer", "")
      },
      main_(
        id="workspace",
        class="mw-work",
        attrs=attrs([("tabindex", "-1")]),
        [
          match d.page {
            "library" => desk_library(emit, m)
            "investigations" => desk_investigations(emit, m)
            _ if m.is_pp() => pp_view(emit, m)
            "nets" | "layout" if m.has_catalog() => board_sheet(emit, m)
            _ if m.has_catalog() && d.power.active => power_view(emit, m)
            "copper" => desk_copper(emit, m)
            "circuit" => desk_circuit(emit, m)
            _ => desk_board(emit, m)
          },
          if !d.collapsed &&
            (d.page == "board" || d.page == "copper" || d.page == "circuit") {
            div(
              class="mw-divider",
              attrs=attrs([
                ("role", "separator"),
                ("aria-orientation", "vertical"),
                ("aria-label", "Resize inspector"),
                ("tabindex", "0"),
              ]),
              ([] : Array[Html]),
            )
          } else {
            span("")
          },
        ],
      ),
      div(class="mw-foot", [
        if m.has_board() {
          button(
            class="mw-file",
            title="Source details",
            on_click=emit(Field("desk-popup", "source")),
            [desk_icon("layers"), span(m.desk_source())],
          )
        } else {
          span(if m.busy { "Reading source…" } else { "MoonWatt" })
        },
        span(
          class="mw-status",
          attrs=attrs([("role", "status")]),
          if m.busy {
            "Reading board…"
          } else if d.page is ("nets" | "layout") && d.sheet.board is Some(b) {
            b.basis()
          } else if m.is_elf() && d.power.active {
            d.power.scope_evidence()
          } else {
            m.evidence_note()
          },
        ),
        if m.busy {
          pcb_button(emit, "cancel", "Cancel analysis")
        } else {
          span(class="mw-private", [desk_icon("local"), span("Local only")])
        },
      ]),
      desk_popup(emit, m),
    ],
  )
}
