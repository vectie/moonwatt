///|
/// A reversible measurement question, never an electrical edge.
/// Related IDs offer context only. A surface check may cover just one
/// escape from a candidate with many inaccessible or unlocated endpoints.
#derive(Eq, Debug, ToJson)
pub(all) struct ProbePair {
  id : String
  area : String
  title : String
  a : String
  b : String
  basis : String
  limit : String
  related : Array[String]
}

///|
pub fn ProbePair::points(p : ProbePair) -> (ProbeSite, ProbeSite) {
  (site_index[p.a], site_index[p.b])
}

///|
pub fn ProbePair::offset(p : ProbePair) -> (Int32, Int32)? {
  let (a, b) = p.points()
  if a.back == b.back {
    return None
  }
  let (u, v) = opposite(a.back, a.x, a.y)
  Some((b.x - u, b.y - v))
}

///|
// Only these two package poses have sampled contact locations. Keep
// alternative rotations in the comparison study, outside the probe guide.
fn signal_fillet(chip : String, number : String) -> String {
  if chip == "U5" {
    return "U5.W" + number
  }
  match number {
    "12" => "U4.E1"
    "13" => "U4.N12"
    "30" => "U4.W6"
    "31" => "U4.W7"
    "32" => "U4.W8"
    "33" => "U4.W9"
    "34" => "U4.W10"
    "37" => "U4.S1"
    _ => abort("No sampled signal fillet")
  }
}

///|
pub fn Window::first_check(w : Window) -> String? {
  guard signal_groups.filter(g => g.name == w.group) is [g] &&
    w.corner == corners(g.chip)[0] &&
    w.contacts is [c, ..] else {
    return None
  }
  let key = signal_fillet(g.chip, g.numbers[0]) + "-" + w.connector + ":" + c
  if probe_pair(key) is Some(_) {
    Some(key)
  } else {
    None
  }
}

///|
fn build_pairs() -> Array[ProbePair] {
  let rows : Array[ProbePair] = []
  fn check(
    area : String,
    id : String,
    title : String,
    a : String,
    b : String,
    basis : String,
    limit : String,
    related : Array[String],
  ) {
    rows.push({ area, id, title, a, b, basis, limit, related, })
  }
  let ctrl = "Check the adjacent pad as a control. A shared plane can give low resistance on several pads. No H6 ball or through barrel is identified."
  check(
    "H6",
    "H01",
    "West edge · possible via",
    "H.W",
    "R.W",
    "Two independently visible round spots. The front spot has a short diagonal neck. The rear spot lies beside the lower F4 passive row. Compare H02 and H03.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H02",
    "West edge · front fillet",
    "H.W",
    "H.WC",
    "A short mask line leaves the lower end of this part toward H.W. Check this local leg before comparing faces.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H03",
    "West edge · rear fillet",
    "R.W",
    "R.WC",
    "The rear dot aligns with the end of this part. A low result on H01 and H03 would give a second access point on the rear.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H04",
    "East edge · opposed pads",
    "H.E",
    "R.E",
    "The small spot by the cans projects near a larger round pad on the other face. The pads differ in size. Compare H05.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H05",
    "East edge · adjacent control",
    "H.E2",
    "R.E",
    "Move A to the lower of the two front dots. Compare with H04 without moving B.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H06",
    "East edge · front fillet",
    "H.E",
    "H.EC",
    "The upper dot lies between two passives. Check the left fillet of the one to its right.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H07",
    "Rear group · return check",
    "R.E",
    "R.E2",
    "Check whether the two larger discs around the six-dot group share a low-resistance path before interpreting H04.",
    ctrl,
    [],
  )
  check(
    "H6",
    "H08",
    "West edge · adjacent control",
    "H.W2",
    "R.W",
    "Keep B on R.W and move A to the smaller spot adjacent to H.W. Compare against H01.",
    ctrl,
    [],
  )
  for
    (idx, src, dst) in [
      (1, "LAN.1", "H.N1"),
      (2, "LAN.2", "H.N2"),
      (3, "LAN.1", "H.N2"),
      (4, "LAN.2", "H.N1"),
      (5, "LAN.1", "H.N3"),
      (6, "LAN.2", "H.N4"),
      (7, "LAN.1", "H.N4"),
      (8, "LAN.2", "H.N3"),
    ] {
    check(
      "H6",
      "HX" + idx.to_string(),
      "USB search · " + src + " to " + dst,
      src,
      dst,
      "First check U11 and U12. Two parallel runs turn toward the northwest H6 edge beside four gold spots. Test both orders and both rows. The intervening copper is hidden.",
      "Exploratory only. A low path would locate an escape, without proving USB, polarity or the H6 ball. Series parts could interrupt DC.",
      ["U5.USBDM", "U5.USBDP"],
    )
  }
  let buried = "These are exposed escape checks only. No named memory signal can be assigned without a traced breakout or board-specific ball map."
  for
    (id, a, b, title, why) in [
      (
        "M01", "EM.1", "EM.C1", "eMMC · diagonal escape", "A short diagonal runs from the U6 edge to this dot. Check the adjacent passive end independently.",
      ),
      (
        "M02", "EM.3", "EM.C2", "eMMC · left escape", "One of two oblique tracks below U6 approaches this dot and the small part above.",
      ),
      (
        "M03", "EM.4", "EM.C3", "eMMC · right escape", "Check the adjacent track separately. Its spacing resembles the left escape.",
      ),
      (
        "M04", "EM.3", "EM.4", "eMMC · pair control", "Test whether the two small dots are independent before treating the tracks as signals.",
      ),
      (
        "M05", "EM.5", "EM.6", "eMMC · west pair control", "Two tiny rings appear next to the U6 corner. Check for a common return before considering them as signal escapes.",
      ),
      (
        "M06", "R.S3", "MEM.L", "Memory gap · left", "A short route approaches the upper component from the left group above U7.",
      ),
      (
        "M07", "R.S4", "MEM.R", "Memory gap · right", "The matching right group projects to the lower H6 edge. Test the other fillet separately.",
      ),
      (
        "M08", "TB28", "MEM.C", "Memory gap · bend", "A long diagonal passes the large disc near the tan part above U7. Check whether it actually meets that part.",
      ),
      (
        "M09", "R.S1", "R.S2", "Memory gap · common path", "Check the first two dots in the row projecting under the H6 south edge.",
      ),
      (
        "M10", "H.S1", "H.S2", "H6 to U3 · common path", "These two small spots flank the fan-out between H6 and U3. Their rear projections do not identify mating contacts.",
      ),
    ] {
    check("Memory", id, title, a, b, why, buried, [])
  }
  for
    (num, k, goal) in [
      (11, "LAN.1", "U5.USBDM"),
      (12, "LAN.2", "U5.USBDP"),
      (13, "LAN.3", "U5.VSS"),
      (14, "LAN.4", ""),
      (2, "TA8", "U5.TXN"),
      (3, "TA8", "U5.TXP"),
      (5, "TA9", "U5.RXN"),
      (6, "TA9", "U5.RXP"),
    ] {
    let n = num.to_string()
    check(
      "Signals",
      "U" + n,
      "U5 left " + n + " · " + (if goal == "" { "NC control" } else { goal }),
      "U5.W" + n,
      k,
      if num >= 11 {
        "Compare the bottom four visible left fillets with the adjacent gold column in order. W14 is an NC control only under the NW assumption."
      } else {
        "The two gold spots sit across a bank of parts from the left PHY pins. Compare both legs. A termination can give a finite resistance."
      },
      "Pin names assume U5 pin 1 NW. Check the actual orientation, PHY_SEL and PORT_SWAP. This tests a local escape only.",
      if goal == "" {
        []
      } else {
        [goal]
      },
    )
  }
  for
    (id, a, b, title) in [
      ("D1", "U4.W6", "MCU.1", "PA9 · USART1 TX?"),
      ("D2", "U4.W8", "MCU.2", "PA11 · USB DM?"),
      ("D3", "U4.W9", "MCU.3", "PA12 · USB DP?"),
      ("D4", "U4.S1", "MCU.4", "PA14 · SWCLK?"),
      ("D5", "U4.W10", "MCU.3", "PA13 · SWDIO?"),
    ] {
    check(
      "Signals",
      id,
      title,
      a,
      b,
      "Compare a visible U4 fillet with the nearby round pad. Names require pin 1 SE and compatible firmware.",
      "Check adjacent fillets separately. Contact alone cannot select an MCU alternate function.",
      [],
    )
  }
  for
    (id, a, b, title) in [
      ("F01", "F2:A1", "TB4", "F2 upper left · first diagonal"),
      ("F02", "F2:A2", "TB5", "F2 upper left · second diagonal"),
      ("F03", "F2:A1", "TB5", "F2 upper left · crossed control"),
      ("F04", "F2:A2", "TB4", "F2 upper left · crossed control"),
      ("F05", "F2:B1", "F2.R1", "F2 lower row · first escape"),
      ("F06", "F2:B2", "F2.R2", "F2 lower row · second escape"),
      ("F07", "F2:B3", "F2.R3", "F2 lower row · third escape"),
    ] {
    check(
      "Ports",
      id,
      title,
      a,
      b,
      "The two upper diagonals disappear under the F2 bracket. The lower row fans toward the small bank below.",
      "Compare the neighbouring column. A result locates a pad on this empty footprint only.",
      [],
    )
  }
  check(
    "Ports",
    "F08",
    "F2 · diagonal pair control",
    "TB4",
    "TB5",
    "Two visible lines continue below these discs toward the shield. Check whether the discs are isolated before assigning the diagonals.",
    "Nothing identifies the signal family or destination beyond the frame.",
    [],
  )
  check(
    "Ports",
    "F09",
    "F2 · adjacent disc control",
    "TB3",
    "TB4",
    "The leftmost disc sits above a plus symbol. Check it separately against the other two discs.",
    "The symbol alone cannot identify polarity, voltage or a supply contact.",
    [],
  )
  for i in 1..<=15 {
    let n = i.to_string()
    for row in ["B", "A"] {
      check(
        "Ports",
        "J2." + row + n,
        "J2 " + row + n + " · tail " + n,
        "J2:" + row + n,
        "J2.T" + n,
        "Fifteen visible tails sit below two rows of springs. Compare both rows against this tail. The angular view offsets the springs.",
        "An open reading can mean a different ordering or a recessed spring. This cannot identify a cable signal.",
        if row == "B" {
          ["J2.B" + n]
        } else {
          []
        },
      )
    }
  }
  for t in test_pairs {
    let e = t.ends[0]
    if e.owner == "J2" {
      continue
    }
    let key = e.key()
    let dst = if e.owner == "J4" {
      "TB14"
    } else {
      e.owner + ".R" + e.pin[1:].to_owned()
    }
    check(
      "Ports",
      t.id,
      key + " · local escape",
      key,
      dst,
      if e.owner == "J4" {
        "Lead six and the lower round pad are level across the recess."
      } else {
        "Test the solder end in the nearest visible bank column. The housing or shield hides the route. Use the metal marker here over the approximate passive outline."
      },
      "Only alignment supports this check. No cable order, signal, supply or polarity follows from it.",
      [t.id],
    )
  }
  for
    (id, a, b) in [
      ("J4.2", "J4:C2", "J4.R1"),
      ("J4.4", "J4:C4", "J4.R2"),
      ("J4.8", "J4:C8", "J4.R3"),
    ] {
    check(
      "Ports",
      id,
      a + " · local part",
      a,
      b,
      "The exposed toe is level with a nearby passive end. Check both ends independently.",
      "No named connector function is established.",
      [],
    )
  }
  for g in signal_groups {
    for w in windows(g.name, corners(g.chip)[0]) {
      for number in g.numbers {
        let src = signal_fillet(g.chip, number)
        let signal = terminal(g.chip, number).unwrap().signal
        for contact in w.contacts {
          let dst = w.connector + ":" + contact
          check(
            "Cable",
            src + "-" + dst,
            g.name + " · " + signal + "?",
            src,
            dst,
            g.chip +
            " pin " +
            number +
            " assumes pin 1 " +
            w.corner +
            ". " +
            g.condition,
            "Distance only. No visible trace spans this gap. Sweep every contact in this window in both signal orders. Check local escapes first. Series parts or magnetics may interrupt DC. No cable pin is assigned.",
            [],
          )
        }
      }
    }
  }
  add_power(rows)
  rows
}

///|
pub let probe_pairs : Array[ProbePair] = build_pairs()

///|
let pair_index : Map[String, ProbePair] = Map(probe_pairs.map(p => (p.id, p)))

///|
pub fn probe_pair(id : String) -> ProbePair? {
  pair_index.get(id)
}
