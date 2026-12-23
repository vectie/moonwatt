///|
#derive(Eq, FromJson)
struct GBarrel {
  index : Int32
  net : String
  x : Int32
  y : Int32
  first : Int32
  last : Int32
}

///|
fn T1Layout::span(d : T1Layout, t : @t1.Track) -> (Int32, Int32) {
  if d.bores is Some(holes) {
    for h in holes {
      if h.x == t.x && h.y == t.y && h.net == t.net {
        return (h.first - 1, h.last - 1)
      }
    }
  }
  (0, 5)
}

///|
/// Keyed by the actual contour so separate islands of the same rail remain distinct.
let u_refills : Map[String, @opt.FillIndex?] = Map([])

///|
fn u_contacts(d : T1Layout, m : T1Desk, t : @t1.Track) -> Array[String] {
  let unknown : Set[String] = Set([])
  let contacts = @studio.contacts(d.parts, d.traces, t, fn(layer, x, y) {
    if layer == "F.Cu" || layer == "B.Cu" {
      return false
    }
    guard m.fills is Some(fills) else {
      unknown.insert(layer)
      return false
    }
    let r = (t.width + @opt.via_drill(t.width)) / 4
    for fill in fills {
      if fill.net != t.net || fill.layer != layer {
        continue
      }
      let index = u_refills.get_or_init(fill.d, fn() {
        Some(@opt.FillIndex::new(fill.d)) catch {
          _ => None
        }
      })
      if index is Some(z) {
        if z.contains(x, y) ||
          z.contains(x + r, y) ||
          z.contains(x - r, y) ||
          z.contains(x, y + r) ||
          z.contains(x, y - r) {
          return true
        }
      } else {
        unknown.insert(layer)
      }
    }
    false
  })
  let (start, end) = d.span(t)
  for i, layer in @studio.foils {
    if i < start || i > end {
      contacts[i] = ""
      continue
    }
    if unknown.contains(layer) {
      contacts[i] += (if contacts[i] == "" { "" } else { " + " }) + "Fill?"
    }
  }
  contacts
}

///|
fn u_barrel(
  t : @t1.Track,
  states : Array[String],
  start~ : Int32 = 0,
  end~ : Int32 = 5,
) -> Html {
  let cx = 111
  let half = (t.width.to_double() * 0.06).round().to_int()
  let bore = (@opt.via_drill(t.width).to_double() * 0.06).round().to_int()
  fn y(i : Int32) {
    18 + (@studio.depth(i) * 0.12).round().to_int()
  }
  let shapes : Array[@svg.Svg] = []
  fn block(x : Int32, y : Int32, w : Int32, h : Int32, ink : String) {
    shapes.push(@svg.rect(x~, y~, width=w, height=h, fill=ink))
  }
  for i in 0..<13 {
    let top = y(i)
    let h = y(i + 1) - top
    if i % 2 == 0 {
      let color = if i == 0 || i == 12 {
        "#299174"
      } else if i % 4 == 2 {
        "#37485a"
      } else {
        "#283a4b"
      }
      block(48, top, 126, h, color)
    } else {
      let l = i / 2
      let color = @studio.palette[l]
      let center = top + h / 2
      let row = [14, 43, 96, 132, 184, 213][l]
      let present = l >= start && l <= end
      let status = if present { states[l] } else { "No bore" }
      let open = !present || status == "" || status == "Fill?"
      block(48, top, 126, h, "#1b2b3d")
      if !open {
        block(48, top, 126, h, color)
      }
      if present {
        block(cx - half, top, half * 2, h, color)
      }
      shapes.push(
        @svg.line(x1=32, y1=row, x2=48, y2=center, stroke=color, stroke_width=1),
      )
      shapes.push(
        @svg.line(
          x1=174,
          y1=center,
          x2=191,
          y2=row,
          stroke=color,
          stroke_width=1,
        ),
      )
      shapes.push(t1_plot_label(17, row, "L" + (l + 1).to_string(), 12, color))
      shapes.push(
        t1_plot_label(
          196,
          row,
          if status == "" {
            "Ring only"
          } else {
            status
          },
          if status.length() > 12 {
            9
          } else {
            11
          },
          if open {
            "#a8b7c7"
          } else {
            "#f1f6fd"
          },
          anchor="start",
        ),
      )
    }
  }
  let a = y(1 + 2 * start)
  let b = y(2 + 2 * end)
  block(cx - bore - 2, a, 2 * bore + 4, b - a, "#ffc465")
  let top = if start == 0 { y(0) } else { a + 2 }
  let bottom = if end == 5 { y(13) } else { b - 2 }
  block(cx - bore, top, 2 * bore, bottom - top, "#0d1826")
  @svg.svg(class="u-section-plot", view_box="0 0 290 228", shapes)
}

///|
fn u_span(states : Array[String]) -> (Int32, Int32)? {
  let mut first = 6
  let mut last = -1
  for i, state in states {
    if state.contains("?") {
      return None
    }
    if state != "" {
      first = first.min(i)
      last = i
    }
  }
  if last > first {
    Some((first, last))
  } else {
    None
  }
}

///|
fn u_section(emit : @rabbita.Emit[T1Msg], d : T1Layout, m : T1Desk) -> Html {
  let t = d.traces[m.studio.via]
  let (start, end) = d.span(t)
  let drill = @opt.via_drill(t.width)
  let states = u_contacts(d, m, t)
  section(class="u-section", [
    div([
      strong(
        if (start, end) == (0, 5) {
          "Through via · " + t.net
        } else {
          "Blind L" +
          (start + 1).to_string() +
          "–L" +
          (end + 1).to_string() +
          " · " +
          t.net
        },
      ),
      button(
        title="Close section",
        attrs=attrs([("aria-label", "Close section")]),
        on_click=emit(SetT1("via", "-1")),
        desk_icon("close"),
      ),
    ]),
    u_barrel(t, states, start~, end~),
    code("Ø " + u_mm(drill) + " drill · Ø " + u_mm(t.width) + " land (mm)"),
    if u_span(states) is Some((first, last)) {
      let front = u_mm(
        (@studio.foil_z(first) - @studio.foil_z(start)).round().to_int(),
      )
      let back = u_mm(
        (@studio.foil_z(end) - @studio.foil_z(last)).round().to_int(),
      )
      p(
        "L" +
        (first + 1).to_string() +
        "–L" +
        (last + 1).to_string() +
        " · front / back stubs (foil centres) ≈ " +
        front +
        " / " +
        back +
        " mm",
      )
    } else {
      p("Contact span unresolved")
    },
    p(
      "1.599 mm stack · illustrative plating · fill sampled around the drill.",
    ),
  ])
}
