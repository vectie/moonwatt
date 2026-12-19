///|
fn power_sources(s : PowerStudy) -> Html {
  div(class="mw-open", [
    strong("ELF 2 V1.2 · carrier"),
    p(
      "The power study uses a separate extract from elf-carrier-review.kicad_pcb. The open design and its probe remain unchanged.",
    ),
    code(ps(s.copper, "sha256")),
    p(
      "Rail topology follows the ELF 2 V1.2 schematics. Expand Supply or Return for source lines. Coordinates use the KiCad front datum in mm.",
    ),
    p(
      "A path is one chain of saved copper overlaps and plated barrels. Current density, fitted parts, voltages, timing and the FET3588-C interior remain unverified.",
    ),
  ])
}

///|
fn power_btn(
  emit : @rabbita.Emit[PcbMsg],
  key : String,
  label : String,
  selected~ : Bool = false,
) -> Html {
  button(
    class="ep-option",
    attrs=attrs([("aria-pressed", if selected { "true" } else { "false" })]),
    on_click=emit(Field("power", key)),
    label,
  )
}

///|
fn power_path(s : PowerStudy, back : Bool) -> Html {
  let (a, b) = s.ends(back)
  let steps = s.regions(back)
  let report = pg(pg(s.copper, "reports"), ps(s.pad(a), "net"))
  details(
    class=if back { "ep-leg ep-return" } else { "ep-leg" },
    [
      summary([
        strong(if back { "Return" } else { "Supply" }),
        code(a + " → " + b),
      ]),
      p(
        if a == b {
          "Shared pad · no intervening track"
        } else if steps.is_empty() {
          "No copper path established."
        } else {
          "\{steps.length()} copper regions · net " + ps(report, "status")
        },
      ),
      ..steps.map(r => {
        div(class="mw-row", [
          span(ps(r, "layer") + " · " + ps(r, "kind")),
          code("L" + ps(r, "line")),
        ])
      }),
    ],
  )
}

///|
fn power_point(
  emit : @rabbita.Emit[PcbMsg],
  s : PowerStudy,
  field : String,
) -> Html {
  let key = ps(s.site, field)
  let pad = s.pad(key)
  fn coord(k : String) -> String {
    ((pn(pad, k) * 1000).round() / 1000).to_string()
  }
  button(
    class=if field == "b" { "ep-pad ep-return" } else { "ep-pad" },
    attrs=attrs([
      ("aria-pressed", if key == s.focus { "true" } else { "false" }),
    ]),
    title="Focus " + key + " · source line " + ps(pad, "line"),
    on_click=emit(Field("power", key)),
    [
      strong((if field == "b" { "GND  " } else { "+  " }) + key),
      code(
        (if ps(pad, "side") == "F.Cu" { "Top" } else { "Bottom" }) +
        " · " +
        coord("x") +
        ", " +
        coord("y") +
        " mm",
      ),
    ],
  )
}

///|
fn power_panel(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.power
  let rail = s.rail
  let sites = s.sites()
  let caps = sites.filter(p => ps(p, "cap") != "")
  let dnp = caps.filter(p => pg(p, "dnp") == Json::boolean(true)).length()
  let net = ps(rail, "net")
  let ground = ps(s.site, "b")
  let layer = ps(s.pad(ground), "side")
  let hypothesis = ps(rail, "hypothesis")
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
        s.rails.map(r => {
          option(
            value=ps(r, "net"),
            selected=ps(r, "net") == net,
            ps(r, "name") + " · " + ps(r, "net"),
          )
        }),
      ),
      div(class="mw-row", [
        strong(ps(rail, "stage")),
        span(class="ep-sheet", "Sheet " + ps(rail, "sheet")),
      ]),
      if s.parent(rail) != "" {
        div(class="ep-links", [
          span(if power_internal(rail) { "Inferred from" } else { "From" }),
          power_btn(emit, ps(rail, "parent"), ps(rail, "parent")),
          if ps(rail, "alternate") != "" {
            power_btn(emit, ps(rail, "alternate"), "P7 backup")
          } else {
            span("")
          },
        ])
      } else {
        span("")
      },
      div(class="ep-stamp", "Verified pads · " + net),
      power_path(s, false),
      power_path(s, true),
      p(
        class="ep-note",
        "One copper path per leg. Current distribution is unknown.",
      ),
    ]),
    integrity_panel(emit, m),
    div([
      h3("Suggested probe pair"),
      select(
        attrs=attrs([("aria-label", "Probe pair")]),
        on_change=emit.map(v => Field("power", v)),
        sites.map(p => {
          option(
            value=ps(p, "a"),
            selected=ps(p, "a") == ps(s.site, "a"),
            ps(p, "a") + " / " + ps(p, "b") + "  " + ps(p, "value"),
          )
        }),
      ),
      power_point(emit, s, "a"),
      power_point(emit, s, "b"),
      if ps(s.site, "spec") != "" {
        p("BOM · " + ps(s.site, "spec").replace_all(old=",", new=" · "))
      } else {
        span("")
      },
      if pg(s.site, "dnp") == Json::boolean(true) {
        p("DNP · footprint only. Check the fitted board.")
      } else if layer != ps(s.pad(ps(s.site, "a")), "side") {
        p("Opposite faces. Confirm access on the assembly.")
      } else {
        span("")
      },
      if m.desk.page == "board" {
        desk_btn(
          emit,
          Field("desk-camera", "component"),
          "Focus " + s.focus,
          "chip",
        )
      } else {
        span("")
      },
      details([
        summary("Measurement limits"),
        p(
          "Pad centres are design coordinates. Socket contacts may be covered. Check physical access and the reference first. Use resistance or continuity only on a disconnected, discharged board.",
        ),
      ]),
    ]),
    div([
      div(class="mw-row", [
        h3("Bypass candidates"),
        span(
          (caps.length() - dnp).to_string() +
          (if dnp > 0 { " + \{dnp} DNP" } else { "" }),
        ),
      ]),
      if caps.is_empty() {
        p("No two-pad capacitor to GND on this net.")
      } else {
        div([
          p("Nominal total · " + power_cap_total(caps) + " µF"),
          div(
            class="ep-caps",
            caps.map(c => {
              power_btn(
                emit,
                ps(c, "a"),
                ps(c, "cap") +
                " · " +
                ps(c, "value").replace(old="_DNP", new=" DNP"),
                selected=ps(c, "a") == ps(s.site, "a"),
              )
            }),
          ),
        ])
      },
      p(
        class="ep-note",
        "Rail and GND pads verified. Local bypass role inferred unless identified in the drawing.",
      ),
    ]),
    div([
      h3("Design notes"),
      p(ps(rail, "detail")),
      if !s.verified_only && hypothesis != "" {
        p(class="ep-infer", "Inference · " + hypothesis)
      } else {
        span("")
      },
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
fn power_view(emit : @rabbita.Emit[PcbMsg], m : PcbInspector) -> Html {
  let s = m.desk.power
  if m.desk.page == "circuit" && s.scope is Some(lab) && lab.open {
    return scope_view(emit, lab, m.busy)
  }
  if m.catalog_only() {
    return catalog_power_view(emit, m)
  }
  let panel = power_panel(emit, m)
  match m.desk.page {
    "circuit" => div(class="mw-study ep-study", [panel, power_circuit(emit, s)])
    "copper" => div(class="mw-stage", [power_copper(emit, s), panel])
    _ => div(class="mw-stage", [desk_canvas(emit, s.display(m)), panel])
  }
}
