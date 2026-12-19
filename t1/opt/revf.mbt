///|
pub fn placements_f() -> Array[DPlacement] {
  let trials = []
  for
    (ax, ay) in [(47300, 72750), (45900, 73750), (47100, 72550), (46300, 73550)] {
    for
      (bx, by) in [
        (77100, 75750),
        (77900, 76150),
        (77300, 77150),
        (78900, 76750),
      ] {
      trials.push({ ax, ay, bx, by, })
    }
  }
  trials
}

///|
pub const F_SELECTED : Int32 = 2

///|
/// Keep all pin identities. Translate entire clock and bypass cells as
/// rigid assemblies. Place reset and SWD pads beside their pin rows.
pub fn rev_f(index~ : Int32 = F_SELECTED) -> Array[@t1.Part] {
  let t = placements_f()[index]
  let e = rev_e()
  let a = e.iter().find_first(p => p.id == "U20").unwrap()
  let b = e.iter().find_first(p => p.id == "U21").unwrap()
  e.map(p => {
    match p.id {
      "J5" => place(p, 71200, 60400)
      "C18" => place(p, 67200, 55600)
      "R6" => place(p, 74100, 55500)
      "R12" => place(p, 74100, 53500)
      "U1" => place(p, 81500, 47800)
      "C3" => place(p, 78500, 53400)
      "C5" => place(p, 85600, 53400)
      "TP1" => place(p, 88400, 53400)
      "U3" | "U4" | "C10" | "C11" | "C12" | "C13" =>
        place(p, p.x - 2100, p.y - 1600)
      _ => {
        if rear(p) &&
          [
            "Rear Realtime", "Rear Clock", "Rear Probe", "Rear Boot", "Rear Reset",
            "Rear MCU bypass", "Rear VDDA",
          ].contains(p.group) {
          let (old, x, y) = if (p.x - a.x).abs() < (p.x - b.x).abs() {
            (a, t.ax, t.ay)
          } else {
            (b, t.bx, t.by)
          }
          if p.group == "Rear Probe" {
            if p.id.has_suffix("_RST") {
              return place(p, x + 1900, y - 9100)
            }
            return place(
              p,
              x - 8200,
              y + (if p.id.has_suffix("_SWDIO") { 5000 } else { 3100 }),
            )
          }
          if p.group == "Rear Boot" {
            return place(p, x - 7500, y - 1650)
          }
          return place(p, p.x - old.x + x, p.y - old.y + y)
        }
        p
      }
    }
  })
}
