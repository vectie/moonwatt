///|
/// Both sides use the fabrication datum. Reconstruct the previous body's
/// outline from the actual macro transform. No per-pixel PCB imagery.
fn t2_floor_map(d : T1Layout, f : T2Floor, rear : Bool) -> Html {
  let shifts : Map[String, (Int32, Int32)] = Map([])
  for (_, dx, dy, rotation, items) in f.cells {
    if dx != 0 || dy != 0 || rotation != 0 {
      for id in items {
        shifts[id] = (dx, dy)
      }
    }
  }
  let art : Array[@svg.Svg] = [
    @svg.rect(x=0, y=0, width=d.width(), height=d.height(), fill="#113936"),
    @svg.path(d="M0 113000H122000", stroke="#ffca75", stroke_width=360),
  ]
  let old = StringBuilder()
  let fixed = StringBuilder()
  let labels = []
  for p in d.parts {
    if @opt.rear(p) != rear && p.footprint != "NPTH" {
      continue
    }
    let x = p.x - p.w / 2
    let y = p.y - p.h / 2
    guard shifts.get(p.id) is Some((dx, dy)) else {
      fixed.write_string("M\{x} \{y}h\{p.w}v\{p.h}h-\{p.w}Z")
      continue
    }
    if dx != 0 || dy != 0 {
      old.write_string("M\{x-dx} \{y-dy}h\{p.w}v\{p.h}h-\{p.w}Z")
    }
    let body = [
      @svg.rect(
        x~,
        y~,
        width=p.w,
        height=p.h,
        fill="#62e6bd",
        stroke="#113936",
        stroke_width=240,
      ),
    ]
    if p.w >= 5000 && p.h >= 3600 {
      body.push(t1_plot_label(p.x, p.y, p.id, 2300, "#082d31"))
    }
    labels.push(
      @svg.g(
        class="t1-device",
        attrs=@svg.Attrs::build().data_set("t1-part", p.id),
        body,
      ),
    )
  }
  art.push(
    @svg.path(
      d=fixed.to_string(),
      fill="#456363",
      stroke="#113936",
      stroke_width=210,
    ),
  )
  art.append(labels)
  art.push(
    @svg.path(
      d=old.to_string(),
      fill="none",
      stroke="#ffca75",
      stroke_width=290,
      style=["pointer-events:none"],
      attrs=@svg.Attrs::build().stroke_dasharray("850 550"),
    ),
  )
  div(class="t1-mini", [
    div([strong(if rear { "Back" } else { "Front" }), span("Top datum")]),
    @svg.svg(
      view_box="-1300 -1300 124600 115600",
      style=["max-height:46vh"],
      art,
    ),
  ])
}
