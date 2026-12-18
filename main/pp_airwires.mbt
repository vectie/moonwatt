///|
// Project cross-face rail checks in violet. Stop at an outline
// for unresolved components. No coordinates exist for H6 package pins.
fn pp_airwires(
  objects : Array[@svg.Svg],
  m : PcbInspector,
  back : Bool,
  n : @pp.Candidate,
) -> Unit {
  let points : Array[(Int32, Int32, @pp.End)] = []
  let bodies : Array[@pp.Part] = []
  let remote : Array[@svg.Svg] = []
  for e in n.ends {
    guard @pp.part(e.owner) is Some(p) else { continue }
    let corner = m.desk.pp.at_corner(e.owner)
    if p.back != back {
      if n.group == "Rail tie" && e.position(corner) is Some((x, y)) {
        let (u, v) = @pp.opposite(p.back, x, y)
        remote.push(
          @svg.g(attrs=pp_key(e.key()), [
            @svg.node("title", @svg.Attrs::build(), [
              @svg.text("Projected · " + e.key()),
            ]),
            @svg.circle(
              cx=u,
              cy=v,
              r=6,
              stroke="#c69bff",
              stroke_width=2,
              fill="none",
            ),
            @svg.path(
              d="M\{u-7} \{v}h14M\{u} \{v-7}v14",
              stroke="#c69bff",
              stroke_width=2,
            ),
          ]),
        )
      }
      continue
    }
    if e.position(corner) is Some((x, y)) {
      points.push((x, y, e))
    } else {
      bodies.push(p)
    }
  }
  let pair = n.group == "Test pair"
  let hue = if pair { "#dbb5ff" } else { "#ffbd52" }
  let r = if m.desk.pp.detail { 3 } else { 6 }
  let lines : Array[@svg.Svg] = []
  fn span_wire(a : Int32, b : Int32, x : Int32, y : Int32) {
    lines.push(
      @svg.path(
        d="M\{a} \{b}L\{x} \{y}",
        class=if pair { "pp-air pair" } else { "pp-air" },
        fill="none",
        stroke=hue,
      ),
    )
  }
  // A single logical node with a shared spine, independent of routing.
  if points.length() >= 2 {
    let x0 = points[0].0
    let y0 = points[0].1
    if points.length() == 2 {
      span_wire(x0, y0, points[1].0, points[1].1)
    } else {
      let mut low = y0
      let mut high = y0
      let mut left = x0
      let mut right = x0
      for (x, y, _) in points {
        low = low.min(y)
        high = high.max(y)
        left = left.min(x)
        right = right.max(x)
      }
      let mid = (left + right) / 2
      span_wire(mid, low, mid, high)
      for (x, y, _) in points {
        span_wire(x, y, mid, y)
      }
    }
  }
  for p in bodies {
    lines.push(
      @svg.rect(
        x=p.x - p.w / 2 - 3,
        y=p.y - p.h / 2 - 3,
        width=p.w + 6,
        height=p.h + 6,
        rx=5,
        fill="none",
        stroke=hue,
        class="pp-air",
      ),
    )
  }
  objects.push(@svg.g(class="pp-estimate", lines))
  objects.append(remote)
  for (x, y, e) in points {
    let key = if e.pin == "" && e.owner == n.ends[0].owner {
      n.ends[0].key()
    } else {
      e.key()
    }
    if m.desk.pp.detail &&
      !pair &&
      points.length() <= 6 &&
      n.group != "Rail tie" &&
      e.pin != "" {
      let p = @pp.part(e.owner).unwrap()
      let dx = if x <= p.x { -13 } else { 13 }
      objects.push(pp_text(x + dx, y + 2, e.pin, "pp-ball-id"))
    }
    objects.push(
      @svg.g(attrs=pp_key(key), [
        @svg.node("title", @svg.Attrs::build(), [
          @svg.text(key + " · " + e.signal),
        ]),
        @svg.circle(cx=x, cy=y, r~, stroke=hue, stroke_width=2, fill="#132131"),
      ]),
    )
  }
}

///|
fn pp_wire_label(m : PcbInspector) -> String {
  if m.desk.pp.comparing() {
    return pp_study_legend(m)
  }
  if m.desk.pp.mode == "verified" {
    return "0 verified nets · photo fragments only"
  }
  guard pp_case(m) is Some(n) else {
    return "No inferred net · surface fragments only"
  }
  let known = n.ends.filter(e => e.pin != "").length()
  if n.group == "Test pair" {
    return n.id + " · violet dots mark a geometric check only"
  }
  let open = n.ends.filter(e => e.pin == "").map(e => e.owner).join(", ")
  let limit = if open == "" {
    "logical airwires only"
  } else {
    "unknown pin · " + open
  }
  let count = if known == 1 { "1 package pin" } else { "\{known} package pins" }
  "Inferred " + n.id + " · " + count + " · " + limit
}

///|
fn pp_projection_note(m : PcbInspector, n : @pp.Candidate) -> Html {
  guard n.group == "Rail tie" && n.ends is [a, b] else { return span("") }
  let front = @pp.part(a.owner).unwrap()
  let q = @pp.part(b.owner).unwrap()
  guard front.back != q.back else { return span("") }
  let ca = m.desk.pp.at_corner(a.owner)
  let cb = m.desk.pp.at_corner(b.owner)
  let (ax, ay) = a.position(ca).unwrap()
  let (bx, by) = b.position(cb).unwrap()
  let (x, y) = @pp.opposite(front.back, ax, ay)
  p(
    a.key() +
    " (" +
    ca +
    ") → " +
    b.key() +
    " (" +
    cb +
    ") · offset in back photo (\{bx-x}, \{by-y}) px. Violet cross marks the opposite face.",
  )
}
