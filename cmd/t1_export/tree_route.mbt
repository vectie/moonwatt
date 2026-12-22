///|
/// Negotiate temporary contention, then tear down the soft occupancy.
/// Final legalization only accepts branches clear of all earlier nets.
fn SRoute::negotiate(s : SRoute, jobs : Array[SNet], passes : Int32) -> Unit {
  for pass in 0..<passes {
    s.fee = 85 + pass * 25
    for n in jobs {
      for b in n.tree {
        s.paint(b, -1)
        s.holes(b, 1)
      }
      for b in n.tree {
        if pass > 0 && !b.path.is_empty() && s.conflict(b, 28 + pass * 10) == 0 {
          continue
        }
        s.holes(b, -1)
        let path = s.search(n, b, b.to is Some(_) && pass % 2 == 1)
        if !path.is_empty() {
          b.path = path
        }
        s.holes(b, 1)
      }
      for b in n.tree {
        s.paint(b, 1)
        s.holes(b, -1)
      }
    }
  }
  for n in jobs {
    for b in n.tree {
      s.paint(b, -1)
    }
  }
  s.fee = -1
}

///|
fn branch_cost(path : Array[Int32]) -> Int32 {
  if path.is_empty() {
    return 999999999
  }
  let mut cost = 0
  for i in 1..<path.length() {
    let d = (path[i] - path[i - 1]).abs()
    cost += if d >= RC { 540 } else if d == 1 || d == RX { 10 } else { 14 }
    if i > 1 && path[i] - path[i - 1] != path[i - 1] - path[i - 2] {
      cost += 12
    }
  }
  cost
}

///|
/// Prim order guarantees a branch's target is in the preceding tree.
/// Attach to already routed copper when it is cheaper than walking all
/// the way back to the next terminal. No shortcuts past a disconnected root.
fn SRoute::legalize(s : SRoute, n : SNet, graft : Bool) -> Array[SBranch] {
  let tree : Array[SBranch] = []
  let mut complete = true
  let ground = n.name == "GND"
  for b in n.tree {
    s.holes(b, 1)
  }
  for b in n.tree {
    s.holes(b, -1)
    if b.path.is_empty() || s.conflict(b, 0) > 0 {
      b.path = s.search(n, b, false)
      if b.path.is_empty() && !ground {
        b.path = s.search(n, b, true)
      }
    }
    let mut choice = b
    if graft && (ground || complete) && !s_monitored(n.name) && !tree.is_empty() {
      let (x, y) = r_xy(b.pin.cell)
      let mut best = if ground { 1501 } else { 999999 }
      let mut tap = -1
      for prev in tree {
        if ground && prev.to is Some(_) {
          continue
        }
        for i, k in prev.path {
          if ground && i != 0 {
            break
          }
          let (u, v) = r_xy(k)
          let d = (x - u).abs() +
            (y - v).abs() +
            (if k / RC == b.pin.cell / RC { 0 } else { 1800 })
          if d < best {
            best = d
            tap = k
          }
        }
      }
      if tap >= 0 && !(b.to is Some(pin) && pin.cell == tap) {
        let target = RPin::{ cell: tap, address: "tree", hole: false, }
        let alt = { ..b, to: Some(target), }
        alt.path = s.search(n, alt, false)
        let credit = if ground { 100 } else { 0 }
        if !alt.path.is_empty() &&
          branch_cost(alt.path) < branch_cost(b.path) + credit &&
          (!ground || branch_cost(alt.path) <= 230) {
          choice = alt
        }
      }
    }
    if choice.path.is_empty() {
      complete = false
    }
    tree.push(choice)
    s.holes(choice, 1)
  }
  for b in tree {
    s.paint(b, 1)
    s.holes(b, -1)
    s.emit(n, b)
  }
  tree
}
