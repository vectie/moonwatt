///|
/// A boundary describes the other pad of this footprint. Its assignment
/// can suggest a load, but cannot create a connection to another island.
fn Copper::terminal(
  c : Copper,
  fp : Node,
  pin : Node,
) -> Json raise InvestigationError {
  let name = refdes(fp)
  let pads = fp.fields("pad")
  let kind = if pads.length() == 2 &&
    name.length() > 1 &&
    name[1:].to_owned().iter().all(k => k >= '0' && k <= '9') {
    if name.has_prefix("R") {
      "resistor"
    } else if name.has_prefix("C") {
      "capacitor"
    } else {
      ""
    }
  } else {
    ""
  }
  let far : Json = if kind != "" && pads is [a, b] {
    let p = if pin.span.start == a.span.start { b } else { a }
    {
      "pin": p.word(1),
      "net": c.board.net_name(p).unwrap_or(""),
      "offset": p.span.start,
      "evidence": p.span.json(),
    }
  } else {
    @json.null
  }
  let dnp = fp.children.any(n => {
    n.tag() == "attr" && n.children.any(child => child.atom == Some("dnp"))
  })
  {
    "reference": name,
    "pin": pin.word(1),
    "value": value(fp),
    "offset": pin.span.start,
    "evidence": pin.span.json(),
    "footprint": fp.word(1),
    "kind": kind,
    "far": far,
    "dnp": dnp,
  }
}

///|
priv struct CircuitInventory {
  footprints : Map[String, Array[Node]]
  counts : Map[String, Int32]
}

///|
/// Index only when the local circuit view is used. Counts control folding
/// in the inspector and never participate in determining connectivity.
fn NetWorkspace::inventory(
  self : NetWorkspace,
) -> CircuitInventory raise InvestigationError {
  if self.islands.inventory is Some(saved) {
    return saved
  }
  let index : CircuitInventory = { footprints: Map([]), counts: Map([]), }
  let board = self.copper.board
  for fp in board.footprints {
    index.footprints.get_or_init(refdes(fp), () => []).push(fp)
    for pin in fp.fields("pad") {
      if board.net_name(pin) is Some(net) {
        index.counts[net] = index.counts.get(net).unwrap_or(0) + 1
      }
    }
  }
  self.islands.inventory = Some(index)
  index
}

///|
/// Explore each pin independently. A component boundary is never a
/// conductive edge. Large nets and high pin counts expand by physical span.
pub fn Copper::neighborhood(
  c : Copper,
  references : Array[String],
  expanded~ : Array[Int32] = [],
) -> Json raise InvestigationError {
  c.workspace().circuit(references, expanded~, compact=false)
}

///|
/// Return the evidence for one or two columns, plus an optional physical
/// model rooted at a selected source offset. Shared memberships travel once.
pub fn NetWorkspace::circuit(
  self : NetWorkspace,
  references : Array[String],
  expanded~ : Array[Int32] = [],
  probe~ : Int32 = -1,
  traverse~ : Array[Int32] = [],
  compact~ : Bool = true,
) -> Json raise InvestigationError {
  let c = self.copper
  let members : Map[String, Json] = Map([])
  let mut model : Json = @json.null
  guard !references.is_empty() && references.length() <= 2 else {
    raise Invalid("Choose one or two component references.")
  }
  let inventory = self.inventory()
  let columns : Array[Json] = []
  for reference in references {
    guard inventory.footprints.get(reference) is Some([fp]) else {
      raise Invalid(
        "Choose a unique component reference. Check \{reference} in this design.",
      )
    }
    let pads = fp.fields("pad")
    let rows : Array[Json] = []
    for pin in pads {
      let net = c.board.net_name(pin).unwrap_or("")
      let size = inventory.counts.get(net).unwrap_or(0)
      let folded = (size > 12 || pads.length() > 8) &&
        !expanded.contains(pin.span.start)
      let groups : Array[Json] = []
      let mut status = if net == "" { "unassigned" } else { "not expanded" }
      if net != "" && !folded {
        let id = pin.span.start
        let islands = self.groups(net, id)
        status = self.islands.status.get(net).unwrap_or("not evaluated")
        for g in islands {
          let key = g.id.to_string()
          if compact {
            if !members.contains(key) {
              members[key] = Json::array(self.members(g))
            }
            groups.push({ "island": g.number, "shared": key })
          } else {
            groups.push({
              "island": g.number,
              "neighbors": self.members(g, skip=id),
            })
          }
        }
        if id == probe {
          model = self.scope(net, id, traverse)
        }
      }
      rows.push({
        "land": self.land(pin.span.start),
        "pin": pin.word(1),
        "net": net,
        "declared": size,
        "folded": folded && net != "",
        "offset": pin.span.start,
        "evidence": pin.span.json(),
        "status": status,
        "groups": groups,
      })
    }
    columns.push({
      "reference": reference,
      "value": value(fp),
      "evidence": fp.span.json(),
      "pins": rows,
    })
  }
  let result : Json = {
    "kind": "neighborhood",
    "columns": columns,
    "scope": "One hop per physical island. Shared names and components do not create edges.",
  }
  if compact && result is Object(obj) {
    obj["members"] = Json::object(members)
    obj["model"] = model
  }
  c.board.envelope(result)
}
