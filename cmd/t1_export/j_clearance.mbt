///|
/// Trace the connected span of a gap back to neighbouring holes on the
/// refilled parent before choosing a new launch or return corridor.
fn j_gaps(g : Geometry, file : String) -> Unit raise {
  guard @json.parse(@fs.read_file_to_string(file))
    is { "contours": Array(cu), .. } else {
    fail("missing fill")
  }
  let planes = Map([])
  for zone in cu {
    if zone is { "layer": String(l), "net": "GND", "d": String(d), .. } {
      planes[l] = @opt.FillIndex::new(d)
    }
  }
  let holes = g.traces.filter(t => t.layer == "via" && t.net != "GND")
  for net in ["ETH1_TRX3_P", "ETH1_TRX3_N", "HOST0_P", "GMAC1_TXCTL"] {
    let mut total = 0.0
    for i, t in g.traces {
      if t.layer == "via" || t.net != net {
        continue
      }
      let plane = planes[if t_layer(t.layer) % 2 == 0 {
          "In1.Cu"
        } else {
          "In4.Cu"
        }]
      let k = (@opt.length(t) * 100).ceil().to_int().max(1)
      let mut out = 0
      for c in 0..<k {
        let x = t.x + (t.u - t.x) * (2 * c + 1) / (k * 2)
        let y = t.y + (t.v - t.y) * (2 * c + 1) / (k * 2)
        if !plane.contains(x, y) {
          out += 1
        }
      }
      if out == 0 {
        continue
      }
      let mm = @opt.length(t) * out.to_double() / k.to_double()
      total += mm
      let near = holes
        .filter(q => to_segment(t, q.x, q.y) < 580)
        .map(q => q.net + "@\{q.x},\{q.y}")
      println(
        "\{i} " +
        t.layer +
        " " +
        r_fmt(mm) +
        " of " +
        r_fmt(@opt.length(t)) +
        " " +
        near.join(" "),
      )
    }
    println(net + " " + r_fmt(total))
  }
}

///|
/// Translate a package and its immediate pad escapes on the routing grid.
/// Fixed supply contacts may slide within their lands, never off them.
/// Pins sharing a branch stay attached to the original junction.
fn j_translate(g : Geometry, p : @t1.Part, dx : Int32, dy : Int32) -> Geometry? {
  let q = @opt.place(p, p.x + dx, p.y + dy, turns=0)
  let rest = g.parts.filter(x => x.id != p.id)
  if q.x - q.w / 2 < 0 ||
    q.x + q.w / 2 > 122000 ||
    q.y - q.h / 2 < 0 ||
    q.y + q.h / 2 > 111500 ||
    !e_fits({ ..g, parts: rest, traces: [], }, q) {
    return None
  }
  let changed = []
  let fixed = []
  let side = if @opt.rear(p) { "B.Cu" } else { "F.Cu" }
  for t in g.traces {
    let mut found = false
    for i, a in p.pads {
      if t.net != a.net || (t.layer != side && a.drill == 0) || t.layer == "via" {
        continue
      }
      let x = r_xy(r_cell(a.x, a.y, 0))
      if x != (t.x, t.y) && x != (t.u, t.v) {
        continue
      }
      if t.net != "GND" && !@opt.is_signal(t.net) {
        let dst = q.pads[i]
        if (x.0 - dst.x).abs() + 50 >= dst.w / 2 ||
          (x.1 - dst.y).abs() + 50 >= dst.h / 2 {
          return None
        }
        break
      }
      if x == (t.x, t.y) {
        changed.push((t, x, (t.u, t.v)))
      } else {
        changed.push((t, x, (t.x, t.y)))
      }
      found = true
      break
    }
    if !found {
      fixed.push(t)
    }
  }
  if changed.is_empty() ||
    fixed.any(t => copper_on_body(q, t, rounded=true, clearance=102)) {
    return None
  }
  let parts = g.parts.map(x => if x.id == p.id { q } else { x })
  let h = { ..g, parts, traces: fixed, }
  let box = e_box(h, q.x, q.y, q.w + 4000, q.h + 4000)
  for (t, x, b) in changed {
    let a = (x.0 + dx, x.1 + dy)
    if a == b ||
      fixed.any(v => v.layer == "via" && (v.x, v.y) == x && v.net == t.net) {
      return None
    }
    let mut ok = false
    for initial in [true, false] {
      let path = g_octant(t, a, b, initial)
      if path.all(z => e_clear(box, z) && u_cells(z).all(s_usable)) {
        fixed.append(path)
        box.traces.append(path)
        ok = true
        break
      }
    }
    if !ok {
      return None
    }
  }
  Some(h)
}

///|
fn j_slide(
  g : Geometry,
  id : String,
  radius : Int32,
  all : Array[FGroup],
  direct : Set[String],
) -> Geometry raise {
  guard g.parts.iter().find_first(p => p.id == id) is Some(p) &&
    radius > 0 &&
    radius <= 25 else {
    fail("Unknown site")
  }
  let groups = all.filter(b => p.pads.any(a => b.nets.contains(a.net)))
  guard !groups.is_empty() else { fail("Not a high speed launch") }
  let keys = groups.map(b => b.keys).flatten()
  let prior = keys.map(k => e_pair(g, k, direct))
  let region = e_box(g, p.x, p.y, p.w + 4000, p.h + 4000)
  let mut winner = None
  let mut best = 1.0e10
  for i in -radius..<=radius {
    for j in -radius..<=radius {
      if (i == 0 && j == 0) ||
        (
          p.id.has_prefix("J") &&
          !((i == 0 && p.x < 11000) || (j == 0 && p.y < 11000))
        ) {
        continue
      }
      guard j_translate(region, p, i * RS, j * RS) is Some(_) &&
        j_translate(g, p, i * RS, j * RS) is Some(h) else {
        continue
      }
      let mut price = k_sum(h.traces) -
        k_sum(g.traces) +
        (h.traces.length() - g.traces.length()).to_double() * 0.20
      let mut valid = true
      for index, k in keys {
        let path = e_pair(h, k, direct) catch {
          _ => {
            valid = false
            break
          }
        }
        if path.gap() != 0 ||
          path.skew() > 0.25 ||
          path.delay() > prior[index].delay() + 0.25 {
          valid = false
          break
        }
        price += (path.delay() - prior[index].delay()) * 4
      }
      if valid && price < best {
        best = price
        winner = Some(h)
      }
    }
  }
  guard winner is Some(board) else { fail("No legal launch " + id) }
  let moved = e_part(board, id)
  println("slide " + id + " \{moved.x} \{moved.y} price \{best}")
  board
}
