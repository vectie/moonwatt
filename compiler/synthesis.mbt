///|
pub(all) struct Netlist {
  parts : Array[@t1.Part]
  aliases : Map[String, String]
  removed : Array[String]
  bridges : Array[@t1.Track]
}

///|
/// Only the explicitly modelled paired links can be replaced by copper.
/// Preserve the host-side names and both external terminal identities.
pub fn synthesize(s : Spec, d : Design, fold : Bool) -> Netlist raise {
  let aliases = Map([])
  let removed = []
  let bridges = []
  let legal = {
    "PCIE20_1_REFCLK": "S_PCIE_CLK",
    "PCIE20_1_RX": "S_PCIE_RX",
    "USB3_OTG0_SSRX1": "TYPEC0_RX1",
    "USB3_OTG0_SSRX2": "TYPEC0_RX2",
  }
  let ps = select_parts(s, d)
  for pair in s.links {
    guard pair.length() == 2 else { fail("Incomplete differential link") }
    let mut root = ""
    for i, id in pair {
      let suffix = if i == 0 { "_P" } else { "_N" }
      guard d.by_ref.get(id) is Some(p) &&
        p.value == "0R" &&
        @opt.rear(p) &&
        p.fit == "HOLD" &&
        p.pads is [a, b] &&
        a.drill == 0 &&
        b.drill == 0 &&
        a.y == b.y else {
        fail("Protected link " + id)
      }
      let mut matched = false
      for host, socket in legal {
        let h = host + suffix
        let n = socket + suffix
        if ((a.net == h && b.net == n) || (b.net == h && a.net == n)) &&
          (i == 0 || root == host) &&
          !aliases.contains(n) &&
          d.nets[n].filter(x => !x.has_prefix("DT")).length() == 2 &&
          d.nets[h].length() == 2 {
          matched = true
          root = host
          aliases[n] = h
          removed.push(id)
          fn snap(x : Int32) -> Int32 {
            (x + 40) / 80 * 80
          }
          bridges.push(@t1.Track::{
            net: h,
            layer: "B.Cu",
            x: snap(a.x),
            y: snap(a.y),
            u: snap(b.x),
            v: snap(b.y),
            width: 150,
          })
        }
      }
      guard matched else { fail("Differential role mismatch " + id) }
    }
  }
  if !fold {
    return { parts: ps, aliases: Map([]), removed: [], bridges: [], }
  }
  let parts = ps
    .filter(p => !removed.contains(p.id))
    .map(p => {
      ..p,
      pads: p.pads.map(a => {
        match aliases.get(a.net) {
          Some(net) =>
            { ..a, net, name: if a.name == a.net { net } else { a.name }, }
          None => a
        }
      }),
    })
  { parts, aliases, removed, bridges, }
}

///|
/// Permute whole RX/TX/STB tuples within a controller. Never exchange
/// physical transceivers, controller domains or peripheral roles.
pub fn pin_maps() -> Array[Array[Int32]] {
  let choices = [
    [0, 1, 2],
    [0, 2, 1],
    [1, 0, 2],
    [1, 2, 0],
    [2, 0, 1],
    [2, 1, 0],
  ]
  let out = []
  for a in choices {
    for b in choices {
      out.push(a + b.map(i => i + 3))
    }
  }
  out
}

///|
pub fn assign(
  ps : Array[@t1.Part],
  slots : Array[Int32],
) -> Array[@t1.Part] raise {
  guard pin_maps().contains(slots) else { fail("Illegal CAN assignment") }
  let result = ps.copy()
  for idx, p in ps {
    if p.id != "U20" && p.id != "U21" {
      continue
    }
    let pads = p.pads.copy()
    for i, a in p.pads {
      for j, ids in [["45", "46", "38"], ["34", "35", "39"], ["56", "57", "40"]] {
        for k, num in ids {
          if a.id == num {
            let prefix = ["RX", "TX", "STB"][k]
            let port = j + (if p.id == "U20" { 0 } else { 3 })
            guard a.net == prefix + port.to_string() else {
              fail("Unexpected CAN pin " + p.id + ":" + num)
            }
            pads[i] = { ..a, net: prefix + slots[port].to_string(), }
          }
        }
      }
    }
    result[idx] = { ..p, pads, }
  }
  result
}

///|
/// Prove the quotient of the original pin partition, including NC pins.
/// Compare addresses directly so two same-size buses cannot be swapped.
pub fn equivalent(
  d : Design,
  result : Design,
  netlist : Netlist,
  slots : Array[Int32],
) -> Unit raise {
  let mut count = 0
  for p in assign(d.parts, slots) {
    if netlist.removed.contains(p.id) {
      guard !result.by_ref.contains(p.id) else {
        fail("Unexpected link " + p.id)
      }
      continue
    }
    guard result.by_ref.get(p.id) is Some(q) &&
      p.footprint == q.footprint &&
      p.value == q.value &&
      @opt.rear(p) == @opt.rear(q) else {
      fail("Missing or incompatible footprint " + p.id)
    }
    for a in p.pads {
      let terminal = p.id + ":" + a.id
      guard result.pins.get(terminal) is Some(b) &&
        b.net == netlist.aliases.get(a.net).unwrap_or(a.net) &&
        b.drill == a.drill else {
        fail("Terminal mismatch " + terminal)
      }
      count += 1
    }
  }
  guard result.pins.length() == count &&
    result.parts.length() + netlist.removed.length() == d.parts.length() else {
    fail("Unexpected pad or component")
  }
}
