///|
fn catalog_power_sources(family : String) -> Html {
  if family == "s3" {
    div(class="mw-open", [
      strong("S3-N16R8 · USB-C photo"),
      code(board_photo_hash("s3")),
      p(
        "Antenna up. J1 and J3 are local names for the left and right headers. J1:1–3 are inferred from a comparison board. Verify the labels on the actual board.",
      ),
      p(
        "DevKitC-1 is a comparison only. No matching schematic, fitted capacitor values, copper data or bench readings.",
      ),
    ])
  } else {
    div(class="mw-open", [
      strong("PRX100-D · DDRV1.0 schematic"),
      code("191f46fe65da1cb8788dd6393da1b03bed132c5dbe4d14a84dccebebe0959842"),
      p(
        "PDF pages 1–24, 2021. The photo shows PRX100-DDR V1.2. The 2020 schematic differs around U9, C33 and Q19. Values come from the 2021 symbols.",
      ),
      p(
        "No PCB layout, BOM, jumper survey or bench results. Component positions and BGA coordinates are illustrative. Do not treat them as probe coordinates.",
      ),
    ])
  }
}

///|
fn power_site_id(site : Json) -> String {
  ps(site, "a") + "|" + ps(site, "b")
}

///|
fn catalog_selector(emit : @rabbita.Emit[PcbMsg], s : PowerStudy) -> Html {
  let id = ps(s.rail, "selector")
  guard id != "" else { return span("") }
  let pick = s.choices.get(id).unwrap_or("")
  label([
    span(class="ep-sheet", id + " · simulation assumption"),
    select(
      attrs=attrs([("aria-label", id + " assumption")]),
      on_change=emit.map(v => Field("power-selector", v)),
      ["", "1", "3"].map(n => {
        let text = if n == "" {
          "Unknown position"
        } else {
          n +
          " ↔ 2 · " +
          power_short(@lab.hardware_pad_net("PRX100." + id + ":" + n))
        }
        option(value=n, selected=n == pick, text)
      }),
    ),
  ])
}

///|
fn catalog_panel(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.power
  let r = s.rail
  let net = ps(r, "net")
  let prx = m.desk.family == "prx100"
  let sites = s.sites()
  let caps = sites.filter(x => ps(x, "cap") != "")
  let volts = pn(r, "volts")
  let point = s.site
  let pick = power_site_id(point)
  aside(class="mw-panel ep-panel", [
    div([
      div(class="mw-row", [
        h3("Power tree"),
        desk_btn(
          emit,
          Field("scope-open", ""),
          "Oscilloscope",
          "",
          primary=true,
          disabled=m.busy,
        ),
        desk_btn(
          emit,
          Action("elf-power"),
          "Close power study",
          "close",
          compact=true,
        ),
      ]),
      select(
        attrs=attrs([("aria-label", "Power rail")]),
        on_change=emit.map(v => Field("power", v)),
        s.rails.map(row => {
          option(
            value=ps(row, "net"),
            selected=ps(row, "net") == net,
            ps(row, "name") + " · " + power_short(ps(row, "net")),
          )
        }),
      ),
      div(class="mw-row", [
        strong(ps(r, "stage")),
        span(
          class="ep-sheet",
          if prx {
            "PDF p. " + ps(r, "sheet")
          } else {
            "Photo · antenna up"
          },
        ),
      ]),
      catalog_selector(emit, s),
      span(
        class="ep-stamp",
        if prx {
          "Verified · schematic nets only"
        } else {
          "Verified · labels and landmarks only"
        },
      ),
      p(ps(r, "detail")),
      if s.parent(r) != "" {
        div(class="ep-links", [
          span(if power_internal(r) { "Inferred feed" } else { "Upstream" }),
          power_btn(emit, s.parent(r), power_short(s.parent(r))),
        ])
      } else {
        span("")
      },
      p(
        class="ep-note",
        if volts > 0 {
          "Model input · \{volts} V · unmeasured"
        } else {
          "Unknown voltage · no default drive"
        },
      ),
      power_btn(
        emit,
        "verified",
        if s.verified_only {
          "Show inferred links"
        } else {
          "Hide inferred links"
        },
        selected=s.verified_only,
      ),
    ]),
    div(
      [
        h3(
          if ps(point, "basis") == "Landmark only" {
            "Inspection landmarks"
          } else {
            "Suggested probe pair"
          },
        ),
        select(
          attrs=attrs([("aria-label", "Probe pair")]),
          on_change=emit.map(v => Field("power", v)),
          sites.map(site => {
            option(
              value=power_site_id(site),
              selected=power_site_id(site) == pick,
              power_short(ps(site, "a") + " / " + ps(site, "b")) +
              "  " +
              ps(site, "value"),
            )
          }),
        ),
        ..["a", "b"].map(field => {
          let key = ps(point, field)
          button(
            class=if field == "a" { "ep-pad" } else { "ep-pad ep-return" },
            attrs=attrs([
              ("aria-pressed", if key == s.focus { "true" } else { "false" }),
            ]),
            on_click=emit(Field("power-focus", key)),
            [
              strong(power_short(key)),
              code(
                if field == "a" {
                  ps(point, "basis") + " " + ps(point, "page")
                } else {
                  power_short(ps(point, "return")) + " · reference"
                },
              ),
            ],
          )
        }),
        if m.desk.page == "board" {
          desk_btn(
            emit,
            Field("desk-camera", "component"),
            "Focus " + power_short(s.focus),
            "chip",
          )
        } else {
          span("")
        },
        p(
          class="ep-note",
          if prx {
            "3D placement is approximate. BGA balls are logical endpoints. Prefer an accessible capacitor pair after checking the assembly."
          } else {
            "Compare header labels first. Package outlines are landmarks, not identified pads."
          },
        ),
        details([
          summary("Measurement limits"),
          p(
            "Verify the reference and access first. Check continuity only with all power disconnected and capacitors discharged. These are suggested checks. No bench readings recorded.",
          ),
        ]),
      ],
    ),
    div([
      h3("Bypass candidates"),
      if !prx {
        div([
          p(
            "Unknown · no verified pairs or values. Inspect the two light rectangular parts above and below the tabbed package, towards the module and RGB LED.",
          ),
          desk_btn(
            emit,
            Field("power-board", "S3.REGULATOR"),
            "Locate package in 3D",
            "chip",
          ),
          p(
            class="ep-note",
            "Check both ends against GND, 5V and 3V3 separately. Catalog capacitor placeholders are excluded.",
          ),
        ])
      } else if caps.is_empty() {
        p("No direct capacitor pair to a known return on this segment.")
      } else {
        div([
          p(
            "\{caps.length()} pairs · " +
            power_cap_total(caps) +
            " µF nominal",
          ),
          div(
            class="ep-caps",
            caps.map(c => {
              power_btn(
                emit,
                ps(c, "a"),
                power_short(ps(c, "cap")) + " · " + ps(c, "value"),
                selected=pick == power_site_id(c),
              )
            }),
          ),
          p(
            class="ep-note",
            "Pair and marking from drawing. Function inferred. * = population unknown, excluded by default. Effective capacitance unknown.",
          ),
        ])
      },
      desk_btn(
        emit,
        Field("desk-popup", "source"),
        "Source and limits",
        "layers",
      ),
    ]),
  ])
}

///|
fn catalog_power_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let panel = catalog_panel(emit, m)
  let s = m.desk.power
  match m.desk.page {
    "circuit" =>
      div(class="mw-study ep-study", [
        panel,
        div(class="ep-schematic", [
          catalog_loop(emit, s, false),
          power_tree(emit, s),
        ]),
      ])
    "copper" =>
      div(class="mw-stage", [
        div(class="ep-schematic cp-map", [catalog_loop(emit, s, true)]),
        panel,
      ])
    _ => div(class="mw-stage", [desk_canvas(emit, s.display(m)), panel])
  }
}

///|
/// Return domains are not interchangeable with the digital ground net.
fn prx_return_link(net : String) -> String {
  match net {
    "PRX100.XADCGND" => "FB2"
    "PRX100.NetC170_2" => "LB6"
    "PRX100.NetC175_2" => "LB8"
    _ => ""
  }
}

///|
fn catalog_loop(
  emit : @rabbita.Emit[PcbMsg],
  s : PowerStudy,
  copper : Bool,
) -> Html {
  let r = s.rail
  let net = ps(r, "net")
  let prx = ps(r, "family") == "prx100"
  let (src, a) = s.ends(false)
  let (b, gnd) = s.ends(true)
  let ret = ps(s.site, "return")
  let anchor = ps(r, "ground_net")
  let bridge = prx_return_link(if ret == "PRX100.GND" { anchor } else { ret })
  fn lead(key : String) -> Html {
    button(
      class="ep-option",
      attrs=attrs([
        ("aria-pressed", if key == s.focus { "true" } else { "false" }),
      ]),
      on_click=emit(Field("power-focus", key)),
      power_short(key),
    )
  }
  let sites = s.sites()
  div(class="ep-schematic-head", [
    div(class="mw-row", [
      h2(ps(r, "name")),
      span(
        class="ep-stamp",
        if prx {
          "Schematic · p. " + ps(r, "sheet")
        } else {
          "Photo reference"
        },
      ),
    ]),
    if prx && prx_revision("", net) != "" {
      p(class="mw-source-note", prx_revision("", net))
    } else {
      span("")
    },
    if copper {
      p(
        "Endpoint map · " +
        (if prx { "logical nets only" } else { "labels and inferred pins" }) +
        ". Copper geometry, planes and current distribution unknown.",
      )
    } else {
      div(class="ep-links", [
        if s.parent(r) != "" {
          power_btn(
            emit,
            s.parent(r),
            (if power_internal(r) { "Inferred · " } else { "" }) +
            power_short(s.parent(r) + " " + ps(r, "input")),
          )
        } else {
          span(
            if power_internal(r) || ps(r, "selector") != "" {
              "Feed unknown"
            } else {
              "Entry"
            },
          )
        },
        desk_icon("arrow"),
        strong(ps(r, "stage")),
        desk_icon("arrow"),
        code(power_short(net)),
      ])
    },
    if !prx && copper {
      s3_header_map(emit, s)
    } else {
      div(class="ep-loop", [
        div([
          if !prx && s.verified_only {
            span("Unknown")
          } else {
            lead(src)
          },
          span(if prx { "Feed" } else { "Landmark" }),
          lead(gnd),
        ]),
        div(class="ep-rails", [
          span(
            class=if prx { "ep-flow" } else { "ep-open" },
            if prx {
              power_short(net)
            } else {
              "Path unknown"
            },
          ),
          strong(
            if ps(s.site, "cap") != "" {
              power_short(ps(s.site, "cap")) + " · " + ps(s.site, "value")
            } else {
              ps(s.site, "basis")
            },
          ),
          span(
            class=if !prx { "ep-open" } else { "ep-flow ep-return" },
            if !prx {
              "Return unknown"
            } else if ret != anchor {
              power_short(anchor + " · " + bridge + " · " + ret)
            } else {
              power_short(ret)
            },
          ),
        ]),
        div([lead(a), span("Selected"), lead(b)]),
      ])
    },
    if copper {
      desk_btn(
        emit,
        Field("power-board", s.focus),
        "View " + power_short(s.focus) + " in 3D",
        "chip",
      )
    } else {
      span("")
    },
    if bridge != "" {
      div(class="ep-links", [
        span("Filtered return"),
        lead(bridge_prefix(bridge, "1")),
        desk_icon("arrow"),
        lead(bridge_prefix(bridge, "2")),
        code("GND"),
      ])
    } else {
      span("")
    },
    if net == "PRX100.PC_USB5V" {
      div(class="ep-links", [
        span("Also fed by"),
        power_btn(emit, "PRX100.NetJ3_1", "J3:1 → L1:1"),
        desk_icon("arrow"),
        lead("PRX100.L1:2"),
      ])
    } else {
      span("")
    },
    p(ps(r, "detail")),
    div(class="cp-set", [
      h3(if prx { "Probe pairs" } else { "Photo comparisons" }),
      div(
        class="ep-caps",
        sites.map(x => {
          power_btn(
            emit,
            power_site_id(x),
            power_short(ps(x, "a") + " / " + ps(x, "b")),
            selected=power_site_id(s.site) == power_site_id(x),
          )
        }),
      ),
    ]),
    if copper && prx {
      div(class="cp-set", [
        h3("All contacts · " + power_short(net)),
        div(
          class="ep-caps",
          pa(pg(r, "pins")).map(x => lead(if x is String(k) { k } else { "" })),
        ),
        p(
          "Inspect a contact in 3D. A suggested negative probe is a reference, not a confirmed current path.",
        ),
      ])
    } else {
      span("")
    },
    if prx {
      details(class="cp-set", [
        summary("Unresolved · MGT and board revision"),
        p(
          "Page 12 shows resistor links to GND around the MGT domains (R258–R263). Population and any active supply are unresolved. No live MGT rail assumed. Confirm DDRV1.0 against the photographed revision.",
        ),
      ])
    } else {
      p("No hidden contacts, decoupling values or internal rails are verified.")
    },
  ])
}

///|
fn bridge_prefix(bridge : String, pin : String) -> String {
  "PRX100." + bridge + ":" + pin
}

///|
/// Compress signal-only positions while keeping the header numbering and
/// left/right orientation. No tracks or component footprints are implied.
fn s3_header_map(emit : @rabbita.Emit[PcbMsg], s : PowerStudy) -> Html {
  fn contact(id : String, n : Int32) -> Html {
    let key = "S3." + id + ":" + n.to_string()
    let net = @lab.hardware_pad_net(key)
    let name = match net {
      "S3.VCC_5V" => "5V"
      "S3.VCC_3V3" => "3V3"
      "S3.GND" => "GND"
      "S3.EN" => "EN"
      _ => return code(class="cp-signal", power_short(key + "  " + net))
    }
    let active = ps(s.site, "a") == key || ps(s.site, "b") == key
    button(
      class=if name == "GND" { "ep-pad ep-return" } else { "ep-pad" },
      attrs=attrs([("aria-pressed", if active { "true" } else { "false" })]),
      on_click=emit(Field("power-header", key)),
      power_short(key) +
      "  " +
      name +
      (if s3_legible("S3." + id, n.to_string()) { "" } else { " ?" }),
    )
  }
  div(class="cp-photo", [
    strong("Antenna ↑"),
    div(class="cp-bank", [
      contact("J1", 1),
      contact("J3", 1),
      contact("J1", 2),
      contact("J3", 2),
      contact("J1", 3),
      contact("J3", 3),
    ]),
    span("4–20 · signal pins omitted"),
    div(class="cp-bank", [
      contact("J1", 21),
      contact("J3", 21),
      contact("J1", 22),
      contact("J3", 22),
    ]),
    strong("↓ USB-C sockets"),
    code("Pair · " + power_short(ps(s.site, "a") + " / " + ps(s.site, "b"))),
    span("Select a label for 3D focus. Highlighted pairs are comparisons only."),
  ])
}
