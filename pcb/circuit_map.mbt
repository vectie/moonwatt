///|
/// Only compact pad membership survives between reads. A new board owns
/// a new workspace, including any edited copy of the original.
priv struct IslandMap {
  status : Map[String, String]
  by_pad : Map[Int32, Array[PadGroup]]
  terminals : Map[Int32, Json]
  mut inventory : CircuitInventory?
}

///|
priv struct PadGroup {
  id : Int32
  number : Int32
  net : String
  pads : Array[Int32]
}

///|
fn IslandMap::new() -> IslandMap {
  { status: Map([]), by_pad: Map([]), terminals: Map([]), inventory: None, }
}

///|
fn IslandMap::index(self : IslandMap, net : String, report : Json) -> Unit {
  if self.status.contains(net) {
    return
  }
  guard report
    is {
      "result": { "islands": Array(groups), "status": String(status), .. },
      ..
    } else {
    return
  }
  self.status[net] = status
  for i, g in groups {
    guard g is { "pad_owners": Array(owners), .. } else { continue }
    let pads = owners.filter_map(o => {
      guard o is String(s) else { return None }
      Some(@string.parse_int(s)) catch {
        _ => None
      }
    })
    if pads.is_empty() {
      continue
    }
    // A split physical pad can be in multiple groups. Assign distinct
    // group identities even then, and never bind that pad automatically.
    let group : PadGroup = { id: island_id(g), number: i + 1, net, pads, }
    for pad in pads {
      self.by_pad.get_or_init(pad, () => []).push(group)
    }
  }
}

///|
fn island_id(g : Json) -> Int32 {
  match g {
    { "island": Number(n, ..), .. } => n.to_int()
    _ => -1
  }
}

///|
fn NetWorkspace::groups(
  self : NetWorkspace,
  net : String,
  offset : Int32,
) -> Array[PadGroup] {
  if net == "" {
    return []
  }
  if !self.islands.status.contains(net) {
    let report = self.copper.scan_contacts(net, None, report_limit=0) catch {
      _ => @json.null
    }
    self.islands.index(net, report)
  }
  self.islands.by_pad.get(offset).unwrap_or([]).filter(g => g.net == net)
}

///|
fn NetWorkspace::resolve(
  self : NetWorkspace,
  net : String,
  offset : Int32,
) -> PadGroup? {
  guard self.groups(net, offset) is [g] &&
    g.id >= 0 &&
    self.islands.status.get(net) is Some("connected" | "disconnected") else {
    return None
  }
  Some(g)
}

///|
fn NetWorkspace::land(
  self : NetWorkspace,
  offset : Int32,
) -> Json raise InvestigationError {
  if self.islands.terminals.get(offset) is Some(land) {
    return land
  }
  guard self.copper.objects.by_offset.get(offset) is Some(obj) &&
    obj.parent is Some(fp) else {
    raise Invalid("Missing source pad at \{offset}")
  }
  let land = self.copper.terminal(fp, obj.node)
  self.islands.terminals[offset] = land
  land
}

///|
fn NetWorkspace::members(
  self : NetWorkspace,
  g : PadGroup,
  skip~ : Int32 = -1,
) -> Array[Json] raise InvestigationError {
  let lands = []
  for id in g.pads {
    if id != skip {
      lands.push(self.land(id))
    }
  }
  lands
}

///|
/// Traverse only explicitly included islands. Verify the opposite pad
/// before assigning it a solver node. Each footprint contributes once.
fn NetWorkspace::scope(
  self : NetWorkspace,
  net : String,
  probe : Int32,
  traverse : Array[Int32],
) -> Json raise InvestigationError {
  guard self.resolve(net, probe) is Some(root) else {
    return { "probe": probe, "unresolved": true }
  }
  let queue = [root]
  let visited : Map[Int32, Bool] = Map([(root.id, true)])
  let seen : Map[Int32, Bool] = Map([])
  let nodes : Array[Json] = []
  let links : Array[Json] = []
  let omitted : Array[Json] = []
  let mut pos = 0
  while pos < queue.length() {
    let g = queue[pos]
    pos += 1
    nodes.push({
      "id": g.id,
      "net": g.net,
      "count": g.pads.length(),
      "number": g.number,
    })
    for id in g.pads {
      if seen.contains(id) {
        continue
      }
      let land = self.land(id)
      guard land
        is { "far": { "offset": Number(n, ..), "net": String(other), .. }, .. } else {
        omitted.push({ "land": land, "reason": "No device model" })
        continue
      }
      let end = n.to_int()
      seen[id] = true
      seen[end] = true
      guard self.resolve(g.net, id) is Some(_) &&
        self.resolve(other, end) is Some(far) else {
        links.push({
          "land": land,
          "from": g.id,
          "to": @json.null,
          "reason": match self.islands.status.get(other) {
            Some("connected" | "disconnected") => "ambiguous pad membership"
            Some(state) => state
            None => "unassigned or ambiguous"
          },
        })
        continue
      }
      if far.id == g.id {
        omitted.push({ "land": land, "reason": "Both pads on this island" })
        continue
      }
      let next : Array[String] = []
      for p in far.pads {
        if p == end {
          continue
        }
        let terminal = self.land(p)
        if string_field(terminal, "kind") != "" &&
          !(terminal is { "dnp": true, .. }) {
          next.push(string_field(terminal, "reference"))
        }
      }
      links.push({
        "land": land,
        "from": g.id,
        "to": far.id,
        "number": far.number,
        "next": next,
      })
      if traverse.contains(far.id) && !visited.contains(far.id) {
        visited[far.id] = true
        queue.push(far)
      }
    }
  }
  {
    "probe": probe,
    "root": root.id,
    "nodes": nodes,
    "links": links,
    "omitted": omitted,
  }
}
