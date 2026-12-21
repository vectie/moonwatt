///|
#derive(Eq, FromJson)
struct ULeg {
  nets : Array[String]
  first : String
  last : String
  mm : Double
  vertical : Int32
  lines : Array[(String, Int32, Int32, Int32, Int32)]
}

///|
/// Render the measured centreline, not every track carrying the signal.
/// In particular there is no invented copper across series components.
fn u_channel_view(emit : @rabbita.Emit[T1Msg], legs : Array[ULeg]) -> Html {
  guard legs is [p, n] && !p.lines.is_empty() && !n.lines.is_empty() else {
    return p("Channel geometry missing. Reopen the board to reload the report.")
  }
  let mut x0 = 122000
  let mut x1 = 0
  let mut y0 = 113000
  let mut y1 = 0
  for leg in legs {
    for (_, x, y, u, v) in leg.lines {
      x0 = x0.min(x).min(u)
      y0 = y0.min(y).min(v)
      x1 = x1.max(x).max(u)
      y1 = y1.max(y).max(v)
    }
  }
  let gap = 800 + (x1 - x0).max(y1 - y0) / 32
  let width = (gap / 9).clamp(min=78, max=370)
  let frame = [x0 - gap, y0 - gap, x1 - x0 + 2 * gap, y1 - y0 + 2 * gap]
    .map(v => v.to_string())
    .join(" ")
  let art : Array[@svg.Svg] = []
  let holes : Array[@svg.Svg] = []
  let colors = ["#72fff2", "#ffd184"]
  let detail = []
  for i, leg in legs {
    let color = colors[i]
    let mut vias = 0
    let label = if i == 0 { "P" } else { "N" }
    for (layer, x, y, u, v) in leg.lines {
      if layer == "via" {
        holes.push(
          @svg.circle(
            cx=x,
            cy=y,
            r=width * 2,
            fill="#101824",
            stroke=color,
            stroke_width=width,
          ),
        )
        vias += 1
      } else {
        art.push(
          @svg.path(
            d="M" +
              x.to_string() +
              " " +
              y.to_string() +
              "L" +
              u.to_string() +
              " " +
              v.to_string(),
            stroke=color,
            stroke_width=width,
            fill="none",
          ),
        )
      }
    }
    detail.push(
      div(class="u-leg", [
        strong(
          style=["color:" + color],
          label + " · " + pi_round3(leg.mm) + " mm",
        ),
        code(leg.nets.join(" → ")),
        span(
          vias.to_string() +
          (if vias == 1 { " via · " } else { " vias · " }) +
          pi_round3(leg.vertical.to_double() / 1000) +
          " mm vertical",
        ),
        div([
          button(on_click=emit(SetT1("inspect", leg.first)), leg.first + " →"),
          button(on_click=emit(SetT1("inspect", leg.last)), leg.last + " →"),
        ]),
      ]),
    )
  }
  div(class="u-channel", [
    div(class="u-trace", [
      strong("Δ " + pi_round3((p.mm - n.mm).abs()) + " mm"),
      @svg.svg(view_box=frame, art + holes),
      span(
        "Top projection · rings mark vias · series parts separate copper sections",
      ),
    ]),
    div(class="u-ports", detail),
  ])
}
