///|
fn desk_brand(emit : @rabbita.Emit[PcbMsg]) -> Html {
  button(
    class="mw-logo",
    title="Board library",
    attrs=attrs([("aria-label", "Board library")]),
    on_click=emit(Field("desk-page", "library")),
    [desk_icon("mark"), span("MoonWatt")],
  )
}

///|
fn library_header(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let home = m.desk.page == "library"
  header(class="mw-header mw-library-header", [
    desk_brand(emit),
    nav(
      class="mw-library-nav",
      attrs=attrs([("aria-label", "Main navigation")]),
      [
        ..[("library", "Boards"), ("investigations", "Investigations")].map(item => {
          button(
            class="mw-section",
            attrs=attrs([
              (
                "aria-pressed",
                if m.desk.page == item.0 {
                  "true"
                } else {
                  "false"
                },
              ),
            ]),
            on_click=emit(Field("desk-page", item.0)),
            item.1,
          )
        }),
        desk_link("/?lab=1", "Lab"),
      ],
    ),
    div(class="mw-actions", [
      if !home && m.has_board() {
        desk_btn(emit, Field("desk-page", "board"), "Return to board", "board")
      } else {
        span("")
      },
      desk_btn(
        emit,
        Field("desk-popup", "open"),
        "Open PCB",
        "open",
        primary=true,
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
fn desk_card(
  emit : @rabbita.Emit[PcbMsg],
  m : PcbInspector,
  id : String,
  name : String,
  family : String,
  count : String,
  scope : String,
) -> Html {
  button(
    class="mw-card",
    disabled=m.busy,
    attrs=attrs([("aria-label", "Open " + name)]),
    on_click=emit(Field("desk-board", id)),
    [
      span(
        class="mw-preview",
        attrs=attrs([("data-board-preview", id), ("aria-hidden", "true")]),
        [span(class="mw-preview-state", "Rendering board…")],
      ),
      span(class="mw-card-info", [
        span(class="mw-card-name", [strong(name), desk_icon("arrow")]),
        span(class="mw-card-spec", family + " · " + count),
        span(class="mw-card-scope", [
          desk_icon(
            if id == "elf" {
              "layers"
            } else if id == "s3" {
              "photo"
            } else {
              "circuit"
            },
          ),
          span(scope),
        ]),
      ]),
    ],
  )
}

///|
fn desk_library(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let fpga = @lab.prx100_components().length()
  let s3 = @lab.s3_components().length()
  div(class="mw-library-page", [
    section(class="mw-shelf", [
      div(class="mw-intro", [
        h1("Board library"),
        p("Choose the board in front of you or open a local KiCad design."),
      ]),
      if m.has_board() {
        button(class="mw-resume", on_click=emit(Field("desk-page", "board")), [
          desk_icon("board"),
          strong("Continue"),
          span(m.desk_board_name()),
          code(m.desk_title()),
          desk_icon("arrow"),
        ])
      } else {
        span("")
      },
      div(class="mw-collection", [
        desk_card(
          emit, m, "elf", "ELF 2 V1.2", "RK3588", "468 footprints", "Power tree · 3D assembly · UART excerpt",
        ),
        desk_card(
          emit,
          m,
          "s3",
          "ESP32-S3",
          "N16R8",
          "\{s3} parts",
          "Photo model · header labels",
        ),
        desk_card(
          emit,
          m,
          "prx100",
          "PRX100-D",
          "Artix-7",
          "\{fpga} parts",
          "Reconstructed layout · schematic pins",
        ),
      ]),
      a(
        escape=true,
        class="t1-entry",
        href="/?source=t2-t&view=compare&ref=J33&net=VBUS_TYPEC0",
        [
          desk_icon("layers"),
          strong("T2 Compute · Rev T"),
          span(
            "Compare Rev S and T · USB-C roles, startup and contact balance",
          ),
          desk_icon("arrow"),
        ],
      ),
      a(
        escape=true,
        class="t1-entry",
        href="/?source=t2-s&view=compare&ref=J33&net=VBUS_TYPEC0",
        [
          desk_icon("layers"),
          strong("T2 Compute · Rev S"),
          span("Compare Rev R and S · U215 junction, B9 and ground sharing"),
          desk_icon("arrow"),
        ],
      ),
      a(escape=true, class="t1-entry", href="/?source=t2-r&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev R"),
        span("Compare Rev Q and R · J33 pins, switch losses and ground return"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-q&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev Q"),
        span("Compare Rev P and Q · R309 return and J33 current sharing"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-p&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev P"),
        span("Compare Rev O and P · J33 power, return vias and SSRX1"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-o&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev O"),
        span(
          "Compare Rev N and O · SSRX1 timing, return paths and ground widths",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-n&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev N"),
        span(
          "Compare Rev M and N · SSRX1 coupling, impedance and ground returns",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-m&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev M"),
        span(
          "Compare Rev L and M · USB-C routing, drill spans and ground returns",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-l&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev L"),
        span(
          "Compare Rev K and L · HDMI and USB-C routing, ground returns and drill spans",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-k&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev K"),
        span(
          "Compare Rev J and K · through-hole escapes, ground returns and delay",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-j&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev J"),
        span(
          "Compare Rev I and J · component moves, connector escapes and local returns",
        ),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-i&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev I"),
        span("Compare Rev H and I · through holes, fanout and return paths"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-h&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev H"),
        span("Compare Rev G and H · layer order, HDMI timing and drill spans"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-g&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev G"),
        span("Compare Rev F and G · placement, routing and blind vias"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-f&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev F"),
        span("Compare Rev E and F · channel routing and via stubs"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-e&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev E"),
        span("Compare Rev D and E · 42 channels · 53 design checks"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-d&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev D"),
        span("FP10 power · assembly review · KiCad"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-c&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · Rev C"),
        span("ELF routing experiment · compare Rev B and C"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2-b&view=compare", [
        desk_icon("board"),
        strong("T2 Compute · Rev B"),
        span("Global layout · compare T1 Rev U, T2 and Rev B"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t2&view=compare", [
        desk_icon("layers"),
        strong("T2 Compute · PCB compiler"),
        span("Compare with T1 Rev U · inspect the compiled board"),
        desk_icon("arrow"),
      ]),
      a(escape=true, class="t1-entry", href="/?source=t1&rev=U&view=board", [
        desk_icon("board"),
        strong("T1 Compute · Rev U"),
        span("3D assembly · six copper layers · circuit · compare B–U"),
        desk_icon("arrow"),
      ]),
      div(class="mw-library-links", [
        section([
          h2("Investigations"),
          button(on_click=emit(Field("desk-page", "investigations")), [
            desk_icon("case"),
            span("Reopen a saved case"),
            desk_icon("arrow"),
          ]),
          button(on_click=emit(Field("desk-review", "photo")), [
            desk_icon("photo"),
            span("Inspect a board photo"),
            desk_icon("arrow"),
          ]),
        ]),
        section([
          h2("Examples & references"),
          button(
            disabled=m.busy,
            on_click=emit(Field("desk-board", "pp002111")),
            [
              desk_icon("chip"),
              span("PP002111.02 · T1 design reference"),
              desk_icon("arrow"),
            ],
          ),
          button(disabled=m.busy, on_click=emit(Field("desk-board", "rc")), [
            desk_icon("circuit"),
            span("100 ns RC circuit"),
            desk_icon("arrow"),
          ]),
          a(
            escape=true,
            href="/?lab=1#workspace=circuits&page=kit",
            attrs=attrs([("target", "_blank"), ("rel", "noopener")]),
            [
              desk_icon("chip"),
              span("ECB reference kit"),
              desk_icon("external"),
            ],
          ),
        ]),
      ]),
    ]),
  ])
}

///|
fn desk_investigations(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  div(class="mw-investigations pcb-inspector", [
    div(class="mw-invest-body", [
      div(class="mw-intro", [
        h1("Investigations"),
        p(
          if m.loaded {
            "Active source · " + m.desk_source()
          } else {
            "Open the original KiCad design to check a case or compare a revision."
          },
        ),
      ]),
      nav(
        class="mw-tool-tabs",
        attrs=attrs([("aria-label", "Investigation tools")]),
        [
          ..[
            ("cases", "Saved cases"),
            ("photo", "Photos"),
            ("schematic", "Reconstruction"),
            ("compare", "Compare revisions"),
            ("fabrication", "Manufacturing"),
          ].map(item => {
            desk_btn(
              emit,
              Field("tab", item.0),
              item.1,
              "",
              active=m.tab == item.0,
            )
          }),
        ],
      ),
      if m.busy || m.journal.record != @json.null || m.comparison != @json.null {
        p(attrs=attrs([("role", "status")]), m.notice)
      } else {
        span("")
      },
      match m.tab {
        "photo" => pcb_photo_view(emit, m)
        "schematic" => pcb_schematic_view(emit, m)
        "compare" => pcb_compare_view(emit, m, include_cases=false)
        "fabrication" => pcb_fabrication_view(emit, m)
        "copper" => pcb_copper_view(emit, m)
        "circuit" => pcb_circuit_view(emit, m)
        _ => pcb_handoff_view(emit, m)
      },
    ]),
  ])
}
