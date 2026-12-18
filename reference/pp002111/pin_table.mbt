///|
/// Pin-by-pin worksheet for this revision. A shared candidate ID groups
/// members. A tie or a test pair never populates either node column.
pub fn pin_table() -> String {
  let rows = [
    "local_id,face,source,function,default_corner,estimated_x_px,estimated_y_px,inferred_node,unlocated_roles,possible_rail_ties,geometry_checks,verified_net",
  ]
  let nodes : Map[String, Candidate] = Map([])
  for n in inferred_nets {
    for e in n.ends {
      if e.pin != "" {
        nodes[e.key()] = n
      }
    }
  }
  fn references(key : String, cases : Array[Candidate]) -> String {
    cases
    .filter(n => n.ends.any(e => e.key() == key))
    .map(n => {
      let peer = n.ends.filter(e => e.key() != key)[0]
      let name = if peer.pin == "" {
        peer.owner + " " + peer.signal
      } else {
        peer.key()
      }
      n.id + " / " + name
    })
    .join(" | ")
  }
  fn append(e : End) {
    let key = e.key()
    let corner = corners(e.owner).get(0).unwrap_or("")
    let (x, y) = e.position(corner).unwrap()
    let net = nodes.get(key)
    let roles = match net {
      Some(n) =>
        n.ends
        .filter(p => p.pin == "")
        .map(p => p.owner + " " + p.signal)
        .join(" | ")
      None => ""
    }
    let fields = [
      key,
      if part(e.owner).unwrap().back {
        "back"
      } else {
        "front"
      },
      e.kind,
      e.signal,
      corner,
      x.to_string(),
      y.to_string(),
      net.map(n => n.id).unwrap_or(""),
      roles,
      references(key, possible_rail_ties),
      references(key, test_pairs),
      "",
    ]
    rows.push(
      fields
      .map(value => "\"" + value.replace_all(old="\"", new="\"\"") + "\"")
      .join(","),
    )
  }
  for pkg in pinouts {
    for pin in pkg.terminals {
      append(ball(pkg.owner, pin.number))
    }
  }
  for p in parts {
    if !pads(p).is_empty() {
      for e in contacts(p.id) {
        append(e)
      }
    }
  }
  rows.join("\r\n") + "\r\n"
}
