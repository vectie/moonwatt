///|
/// All distances are micrometres. Rotation is clockwise about the body
/// centre. The pad order is electrical identity, including unused pads.
pub fn place(
  p : @t1.Part,
  x : Int32,
  y : Int32,
  turns~ : Int32 = 0,
) -> @t1.Part {
  let r = (turns % 4 + 4) % 4
  let pads = p.pads.map(a => {
    let dx = a.x - p.x
    let dy = a.y - p.y
    let (i, j) = match r {
      1 => (-dy, dx)
      2 => (-dx, -dy)
      3 => (dy, -dx)
      _ => (dx, dy)
    }
    {
      ..a,
      x: x + i,
      y: y + j,
      w: if r % 2 == 0 {
        a.w
      } else {
        a.h
      },
      h: if r % 2 == 0 {
        a.h
      } else {
        a.w
      },
    }
  })
  {
    ..p,
    x,
    y,
    pads,
    w: if r % 2 == 0 {
      p.w
    } else {
      p.h
    },
    h: if r % 2 == 0 {
      p.h
    } else {
      p.w
    },
  }
}

///|
/// Reject body overlap, even for items whose pads happen to clear.
pub fn fits(ps : Array[@t1.Part], w : Int32, h : Int32) -> Bool {
  for i, p in ps {
    if p.x < p.w / 2 || p.y < p.h / 2 || p.x + p.w / 2 > w || p.y + p.h / 2 > h {
      return false
    }
    for j in 0..<i {
      let q = ps[j]
      if (p.x - q.x).abs() * 2 <= p.w + q.w &&
        (p.y - q.y).abs() * 2 <= p.h + q.h {
        return false
      }
    }
  }
  true
}

///|
/// Pin graph. Shared planes are evaluated separately, so a hundred ground
/// contacts do not attract every movable object to the SOM. Each net
/// contributes its own half-perimeter wirelength and a worst span penalty.
pub fn wire_cost(ps : Array[@t1.Part], planes : Array[String]) -> Int32 {
  let bounds : Map[String, (Int32, Int32, Int32, Int32)] = Map([])
  for p in ps {
    for a in p.pads {
      if a.net == "" || planes.contains(a.net) {
        continue
      }
      let (x, y, u, v) = bounds.get(a.net).unwrap_or((a.x, a.y, a.x, a.y))
      bounds[a.net] = (x.min(a.x), y.min(a.y), u.max(a.x), v.max(a.y))
    }
  }
  let mut sum = 0
  let mut worst = 0
  for _, (x, y, u, v) in bounds {
    let length = u - x + v - y
    sum += length
    worst = worst.max(length)
  }
  sum + 2 * worst
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Trial {
  width : Int32
  height : Int32
  a : Int32
  b : Int32
  top : Int32
  slots : Array[Int32]
  cost : Int32
}

///|
/// Rev C retains both reference planes, the USB escape, the regulator
/// boundaries and the SOM datum. Only the outside edges are cropped.
pub fn zones(w : Int32, h : Int32) -> Array[@t1.Zone] {
  @t1.planes().map(z => {
    ..z,
    polygon: z.polygon.map(pt => (pt.0.min(w - 500), pt.1.min(h - 500))),
  })
}

///|
/// Four single exits in the two vertical lanes. Each dual exit needs
/// a wider bay under the IMU header. No connector is silently mirrored.
fn layout(base : Array[@t1.Part], t : Trial) -> Array[@t1.Part] {
  let anchors : Map[String, @t1.Part] = Map([])
  for p in base {
    if p.footprint == "SOIC8" && p.group.has_prefix("CAN") {
      anchors[p.group] = p
    }
  }
  let mid = (t.a + t.b) / 2
  let right = t.b + 15600
  let bays = [
    (mid, t.top),
    (mid, t.top + 29200),
    (right, t.top),
    (right, t.top + 29200),
    (123300, t.height - 24600),
    (145200, t.height - 24600),
  ]
  base.map(p => {
    if p.group.has_prefix("CAN") {
      let i = try! @string.parse_int(p.group[3:])
      let (x, y) = bays[t.slots[i]]
      let anchor = anchors[p.group]
      let dx = p.x - anchor.x
      let dy = p.y - anchor.y
      if p.id == "C\{30+2*i}" {
        // Align the supply land with pin 3. C30 was vertical in B.
        return place(p, x + 200, y - 4800, turns=if p.h > p.w { 3 } else { 0 })
      }
      if p.id == "C\{31+2*i}" {
        return place(p, x - 3650, y + 3350)
      }
      return place(p, x + dx, y + dy)
    }
    match p.id {
      "M1" => place(p, t.a, p.y)
      "M2" => place(p, t.b, p.y)
      "C16" => place(p, t.a + 10900, 4200)
      "C17" => place(p, t.b + 10900, 4200)
      "H2" => place(p, t.width - 4500, 4500)
      "H3" => place(p, 4500, t.height - 4500)
      "H4" => place(p, t.width - 4500, t.height - 4500)
      "J1" => place(p, p.x, 107600)
      "C22" => place(p, 99900, 76200)
      "R13" => place(p, 88500, 79600)
      "C24" => place(p, 89300, p.y)
      "C25" => place(p, 86300, p.y)
      "J5" | "C18" | "R6" => place(p, p.x - 4900, p.y - 2600)
      _ => p
    }
  })
}

///|
/// Apply the selected legal placement to a fresh copy of the B netlist.
pub fn candidate(t : Trial) -> Array[@t1.Part] {
  layout(@t1.carrier(), t)
}

///|
/// Match the number of exits at each socket before considering cost.
fn assignments() -> Array[Array[Int32]] {
  let dual = @t1.trunks().map(b => !b.other.is_empty())
  let results = []
  fn fill(slots : Array[Int32]) -> Unit {
    if slots.length() == dual.length() {
      results.push(slots)
      return
    }
    for slot in 0..<dual.length() {
      if (slot >= 4) == dual[slots.length()] && !slots.contains(slot) {
        fill(slots + [slot])
      }
    }
  }
  fill([])
  results
}

///|
/// Exhaust the lane assignments, retaining a winner per board outline
/// for detailed routing. Units of the area penalty are 0.10 mm/mm².
pub fn search() -> (Array[Trial], Int32, Int32) {
  let base = @t1.carrier()
  let planes = @t1.planes().map(z => z.net)
  let orders = assignments()
  let best : Map[(Int32, Int32), Trial] = Map([])
  let mut tried = 0
  let mut legal = 0
  for w in [164000, 166000, 168000] {
    for h in [113000, 116000] {
      for a in [110000, 111000, 112000] {
        for gap in [30500, 31500, 32500] {
          for top in [14400, 16400] {
            for slots in orders {
              let trial : Trial = {
                width: w,
                height: h,
                a,
                b: a + gap,
                top,
                slots,
                cost: 0,
              }
              tried += 1
              let ps = layout(base, trial)
              if !fits(ps, w, h) {
                continue
              }
              // Additional plug and service clearance at both sides.
              if trial.b + 15600 + 6100 > w || trial.a - 9150 < 100900 {
                continue
              }
              legal += 1
              let score = wire_cost(ps, planes) + w / 1000 * (h / 10)
              if best.get((w, h)) is Some(old) && score >= old.cost {
                continue
              }
              best[(w, h)] = { ..trial, cost: score, }
            }
          }
        }
      }
    }
  }
  let ranked = best.values().to_array()
  ranked.sort_by((a, b) => a.cost.compare(b.cost))
  (ranked, tried, legal)
}
