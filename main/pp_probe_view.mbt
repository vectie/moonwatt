///|
/// The two views have independent centres. A projection is only text.
/// Targets are open rings so that the actual joint remains visible.
fn pp_site_view(
  m : PcbInspector,
  site : @pp.ProbeSite,
  letter : String,
) -> Html {
  let state = m.desk.pp
  let back = site.back
  let url = if back { state.back } else { state.front }
  let photo = state.overlay && url != ""
  let size = match state.guide.zoom {
    "Board" => 1080
    "Region" => 352
    _ => 116
  }
  let radius = match size {
    1080 => 24
    352 => 11
    _ => 5
  }
  let x = site.x
  let y = site.y
  let left = (x - size / 2).max(0).min(1080 - size)
  let top = if size == 1080 {
    if back {
      709
    } else {
      786
    }
  } else {
    y - size / 2
  }
  let box = "\{left} \{top} \{size} \{size}"
  let objects : Array[@svg.Svg] = []
  let colour = if letter == "A" { "#ffbd3b" } else { "#4becff" }
  if photo {
    objects.push(@svg.image(href=url, x=0, y=0, width=1080, height=2400))
  } else {
    objects.push(
      @svg.path(
        d=pp_line(@pp.outline(back)) + "Z",
        fill="#303d4c",
        stroke="#708497",
        stroke_width=3,
      ),
    )
    objects.push(
      @svg.path(
        d=pp_line(@pp.shield(back)),
        fill="none",
        stroke="#7a8999",
        stroke_width=10,
      ),
    )
    for part in @pp.parts {
      if part.back != back ||
        part.x + part.w / 2 < left ||
        part.y + part.h / 2 < top ||
        part.x - part.w / 2 > left + size ||
        part.y - part.h / 2 > top + size {
        continue
      }
      objects.push(pp_footprint(part, m, false))
    }
    if size < 1080 {
      for pad in @pp.probe_sites {
        if pad.back == back &&
          (pad.x - x).abs() < size &&
          (pad.y - y).abs() < size {
          objects.push(@svg.circle(cx=pad.x, cy=pad.y, r=2, fill="#d9b87c"))
        }
      }
    }
  }
  if !photo || state.guide.mask {
    for frag in @pp.fragments {
      if @pp.part(frag.near).unwrap().back == back {
        objects.push(
          @svg.path(
            d=pp_line(frag.points),
            stroke="#69e5ea",
            fill="none",
            class="pp-mask-segment",
          ),
        )
      }
    }
  }
  let length = radius * 2
  for ink in ["#0c1828", colour] {
    let width = if ink == colour { 2 } else { 4 }
    objects.push(
      @svg.circle(
        cx=x,
        cy=y,
        r=radius,
        stroke=ink,
        fill="none",
        stroke_width=width,
        class="pp-target",
      ),
    )
    objects.push(
      @svg.path(
        d="M\{x-length} \{y}h\{radius} M\{x+radius} \{y}h\{radius} M\{x} \{y-length}v\{radius} M\{x} \{y+radius}v\{radius}",
        stroke=ink,
        fill="none",
        stroke_width=width,
        class="pp-target",
      ),
    )
  }
  div(class="pp-point", [
    div(class="pp-point-head", [
      strong(class=if letter == "A" { "pp-tip-a" } else { "pp-tip-b" }, letter),
      strong(site.id),
      span(site.face() + " · \{x}, \{y} px"),
    ]),
    @svg.svg(class="pp-drawing pp-site-drawing", view_box=box, objects),
    div(class="pp-point-foot", [
      strong(
        if photo {
          "Original photo"
        } else if url == "" {
          "Drawing · load " + site.face().to_lower() + " PNG"
        } else {
          "Drawing"
        },
      ),
      p(site.landmark),
      span("Projects to " + site.projection()),
    ]),
  ])
}
