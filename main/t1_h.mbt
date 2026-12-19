///|
#derive(Eq, FromJson)
struct T1Escape {
  ball : String
  net : String
  old : @t1.Track
  lead : @t1.Track
}

///|
#derive(Eq, FromJson)
struct T1Fab {
  before : Int32
  after : Int32
  escapes : Array[T1Escape]
  fixed_450 : Array[@opt.WidthConflict]
  fp18_section_um : Int32
}

///|
fn t1_fabrication(report : Json) -> T1Fab raise {
  guard report is { "fabrication": data, "returns_g": g, "returns_h": h, .. } else {
    fail("Missing H review")
  }
  let fab : T1Fab = @json.from_json(data)
  let rows : Array[@opt.LocalReturn] = @json.from_json(h)
  guard !fab.escapes.is_empty() &&
    fab.before - fab.after == fab.escapes.length() &&
    fab.fp18_section_um > 0 &&
    rows.map(r => r.net) == @opt.local_returns() &&
    g == h else {
    fail("Incomplete H review")
  }
  fab
}

///|
fn t1_h_heading(f : T1Fab, delta : T1Change) -> Html {
  let a = delta.before.drills.through_smd
  let b = delta.after.drills.through_smd
  div(class="t1-compare-title", [
    h2("Rev H · Six layers, \{f.escapes.length()} BGA drills moved off pads"),
    code("Holes in SMD pads · \{a} → \{b}  /  G → H"),
  ])
}

///|
/// Both crops use the actual FTG256 pads and trace widths. Only the
/// annular colour and drill outline convey the inspection classification.
fn t1_fanout_map(d : T1Layout, rev : String) -> Html {
  let chip = d.parts.iter().find_first(p => p.id == "U22").unwrap()
  let holes = @opt.ball_holes(chip, d.traces)
  let nodes : Array[@svg.Svg] = []
  for t in d.traces {
    if t.layer == "F.Cu" &&
      t.x.min(t.u) < 91800 &&
      t.x.max(t.u) > 74200 &&
      t.y.min(t.v) < 25500 &&
      t.y.max(t.v) > 7900 {
      nodes.push(
        @svg.path(
          d="M\{t.x} \{t.y}L\{t.u} \{t.v}",
          stroke="#6a93a3",
          stroke_width=t.width,
        ),
      )
    }
  }
  for a in chip.pads {
    nodes.push(
      @svg.circle(
        cx=a.x,
        cy=a.y,
        r=a.w / 2,
        fill=if a.net == "" { "#3b5860" } else { "#c4d8dc" },
      ),
    )
  }
  for t in d.traces {
    if t.layer != "via" ||
      (t.x - chip.x).abs() > 8700 ||
      (t.y - chip.y).abs() > 8700 {
      continue
    }
    let hit = @opt.crosses_land(t, chip)
    nodes.push(
      @svg.circle(
        cx=t.x,
        cy=t.y,
        r=t.width / 2,
        fill=if hit { "#ffad59" } else { "#4ce0c1" },
      ),
    )
    nodes.push(
      @svg.circle(cx=t.x, cy=t.y, r=@opt.via_drill(t.width) / 2, fill="#10252d"),
    )
  }
  div(class="t1-fanout", [
    div([strong("Rev " + rev), code("\{holes.length()} in pad")]),
    @svg.svg(view_box="74200 7900 17600 17600", nodes),
  ])
}

///|
fn t1_h_results(
  emit : @rabbita.Emit[T1Msg],
  f : T1Fab,
  g : T1Layout,
  h : T1Layout,
) -> Html {
  fn plane(key : String) -> Html {
    button(on_click=emit(SetT1("plane", key)), key + " →")
  }
  fn xy(x : Int32, y : Int32) -> String {
    pi_round3(x.to_double() / 1000) + ", " + pi_round3(y.to_double() / 1000)
  }
  div(class="t1-h-review", [
    div(class="t1-h-split", [
      div(class="t1-h-pair", [t1_fanout_map(g, "G"), t1_fanout_map(h, "H")]),
      div([
        h3("U22 · Artix-7 / FTG256"),
        div(class="t1-h-legend", [
          span("Drill intersects ball pad"),
          span("Clear of ball pads"),
        ]),
        p(
          "Front copper on a 1 mm grid. Back-side capacitors also constrain drill positions. Lengths above exclude planes.",
        ),
        div(class="t1-quick", [
          button(
            on_click=emit(SetT1("escape", f.escapes[0].ball)),
            "Inspect U22." + f.escapes[0].ball + " →",
          ),
          t1_download("review.zip", "KiCad review", rev="H"),
        ]),
        h3("Two supply layers between ground planes"),
        div(class="t1-plane-row", [
          plane("In2.Cu"),
          span("SOM12 · CTRL12 · AUX5 · RT5 · FP33 · VIO"),
        ]),
        div(class="t1-plane-row", [
          plane("In3.Cu"),
          span("FP10 · FP18 · LOGIC33"),
        ]),
        p(
          "In1 and In4 reference both signal faces. Eight IMU and MCU returns match G. Check the \{f.fp18_section_um} µm sampled FP18 section near G8 under load.",
        ),
      ]),
    ]),
    details([
      summary("Inspect \{f.escapes.length()} relocated holes · U22"),
      p(
        "Select a ball to zoom into its escape in Layout. Front datum in mm from the upper left.",
      ),
      table([
        thead([tr([th("Ball"), th("Net"), th("G · X, Y"), th("H · X, Y")])]),
        tbody(
          f.escapes.map(e => {
            tr([
              td([
                button(on_click=emit(SetT1("escape", e.ball)), e.ball + " →"),
              ]),
              td(e.net),
              td(xy(e.old.x, e.old.y)),
              td(xy(e.lead.u, e.lead.v)),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary(
        "JLCPCB · why the 0.45 mm land fails at \{f.fixed_450.length()} fixed pad pairs",
      ),
      p(
        "Keep the 0.20 mm drill and 0.40 mm land. The wider option violates the 100 µm rule even before checking power, ground or other tracks. Signal via centres stay fixed.",
      ),
      table([
        thead([
          tr([
            th("Signal"),
            th("Via X, Y · mm"),
            th("Other pad"),
            th("Gap · µm"),
          ]),
        ]),
        tbody(
          f.fixed_450.map(c => {
            tr([
              td(c.net),
              td(xy(c.x, c.y)),
              td(c.pad),
              td(c.gap_um.to_string()),
            ])
          }),
        ),
      ]),
      p(
        "Request matched quotes. Via-in-pad may be included on six layers. Smaller via lands may still cost extra. Filled and plated vias remain necessary.",
      ),
      div(class="t1-quick", [
        a(
          escape=true,
          href="https://jlcpcb.com/capabilities/pcb-capabilities",
          "Fabrication limits ↗",
        ),
        a(
          escape=true,
          href="https://jlcpcb.com/6-layer-pcb/",
          "Six-layer options ↗",
        ),
      ]),
    ]),
  ])
}
