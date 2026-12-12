///|
/// Keep multiplicity. An aperture shared by several sources is evidence for
/// rechecking all its owners, never a unique object correspondence.
priv struct NetDelta {
  events : Array[Json]
  mut ambiguous : Bool
}

///|
fn collect_changes(
  a : Plot,
  b : Plot,
  side : String,
  changes : Map[String, NetDelta],
) -> Unit {
  for key, sources in a.origins {
    let peers = b.origins.get(key).unwrap_or([])
    let labels = sources.map(x => x.0)
    let other = peers.map(x => x.0)
    labels.sort()
    other.sort()
    if labels == other {
      continue
    }
    for (name, n) in sources {
      let delta = changes.get_or_init(name, () => {
        events: [],
        ambiguous: false,
      })
      if sources.length() > 1 || peers.length() > 1 || name == "" {
        delta.ambiguous = true
      }
      delta.events.push({
        "side": side,
        "layer": key.0,
        "event": key.1,
        "span": n.span.json(),
        "kind": n.tag(),
        "owners": sources.length(),
      })
    }
  }
}

///|
priv struct Topology {
  status : String
  groups : Map[String, Int32]
  repeated : Array[String]
  islands : Int32
}

///|
fn Topology::summary(t : Topology) -> Json {
  {
    "status": t.status,
    "islands": t.islands,
    "unique": t.groups.length(),
    "ambiguous": t.repeated,
  }
}

///|
fn label_counts(c : Copper) -> Map[String, Int32] {
  let labels : Map[String, Int32] = Map([])
  for fp in c.board.footprints {
    let id = refdes(fp)
    for p in fp.fields("pad") {
      let key = node_label(id, p.word(1))
      labels[key] = labels.get(key).unwrap_or(0) + 1
    }
  }
  labels
}

///|
fn Copper::topology(
  c : Copper,
  name : String,
  counts : Map[String, Int32],
  exists : Bool,
) -> Topology {
  let groups : Map[String, Int32] = Map([])
  let repeated : Array[String] = []
  let empty : Topology = { status: "absent", groups, repeated, islands: 0, }
  if !exists {
    return empty
  }
  let r = c.scan_contacts(name, None, report_limit=0) catch {
    _ => return { ..empty, status: "not_evaluated", }
  }
  guard r
    is {
      "result": { "status": String(status), "islands": Array(islands), .. },
      ..
    } else {
    return { ..empty, status: "not_evaluated", }
  }
  for i, row in islands {
    guard row is { "pad_owners": Array(owners), .. } else { continue }
    for key in owners {
      guard key is String(raw) &&
        c.objects.by_offset.get(@string.parse_int(raw) catch { _ => -1 })
        is Some(obj) &&
        obj.parent is Some(fp) else {
        continue
      }
      let pin = obj.node.word(1)
      let label = node_label(refdes(fp), pin)
      if pin == "" ||
        refdes(fp) == "" ||
        counts.get(label) != Some(1) ||
        groups.contains(label) ||
        repeated.contains(label) {
        if !repeated.contains(label) {
          repeated.push(label)
        }
        groups.remove(label)
      } else {
        groups[label] = i
      }
    }
  }
  { status, groups, repeated, islands: islands.length(), }
}

///|
/// Compare partitions without materializing every pair on a plane net.
fn Topology::splits(a : Topology, b : Topology) -> Array[Json] {
  let representatives : Map[Int32, (String, Int32)] = Map([])
  let pairs : Array[Json] = []
  for land, group in a.groups {
    guard b.groups.get(land) is Some(dest) else { continue }
    if representatives.get(group) is Some((first, other)) {
      if dest != other {
        pairs.push([first, land])
      }
    } else {
      representatives[group] = (land, dest)
    }
  }
  pairs
}

///|
fn topology_delta(
  a : Topology,
  b : Topology,
  delta : NetDelta,
  net : String,
) -> Json {
  let certain = ["connected", "disconnected"]
  let known = certain.contains(a.status) && certain.contains(b.status)
  let lost = if known { a.splits(b) } else { [] }
  let gained = if known { b.splits(a) } else { [] }
  let removed = a.groups.keys().filter(k => !b.groups.contains(k)).collect()
  let added = b.groups.keys().filter(k => !a.groups.contains(k)).collect()
  let review = delta.ambiguous ||
    !a.repeated.is_empty() ||
    !b.repeated.is_empty() ||
    !known
  let status = if b.status == "short_detected" {
    "short detected"
  } else if !lost.is_empty() {
    "path lost"
  } else if !gained.is_empty() {
    "path gained"
  } else if !removed.is_empty() || !added.is_empty() {
    "terminal set changed"
  } else if review || a.groups.length() < 2 {
    "review required"
  } else {
    "terminal connectivity preserved"
  }
  {
    "net": net,
    "status": status,
    "before": a.summary(),
    "after": b.summary(),
    "lost": lost,
    "gained": gained,
    "removed": removed,
    "added": added,
    "wider_review": review,
    "events": delta.events,
  }
}

///|
fn revision_impact(
  base : Copper,
  candidate : Copper,
  a : Plot,
  b : Plot,
) -> Json raise InvestigationError {
  let changes : Map[String, NetDelta] = Map([])
  collect_changes(a, b, "before", changes)
  collect_changes(b, a, "after", changes)
  let old = label_counts(base)
  let next = label_counts(candidate)
  let an = base.board.all_nets()
  let bn = candidate.board.all_nets()
  let rows : Array[Json] = []
  for name, delta in changes {
    let before = base.topology(name, old, an.contains(name))
    let after = candidate.topology(name, next, bn.contains(name))
    rows.push(topology_delta(before, after, delta, name))
  }
  {
    "nets": rows,
    "scope": "Projected source objects only. Pairs are witnesses to a partition change. Unassigned objects, repeated terminals and unsupported artwork require wider review.",
  }
}

///|
/// Draw the same local window on either side of a physical edit. No
/// candidate span or drawing is a selection in the baseline board.
pub fn Copper::revision_region(
  self : Copper,
  other : Copper,
  offset : Int32,
) -> Json raise InvestigationError {
  guard self.objects.by_offset.get(offset) is Some(obj) else {
    raise Invalid("No such revision object")
  }
  let ids = self.objects.regions.get(offset).unwrap_or([])
  let points : Array[Point?] = []
  let colors : Map[Int32, String] = Map([])
  for i in ids {
    let r = self.regions[i]
    colors[i] = "#ffc166"
    points.push(Some({ x: r.bounds.left, y: r.bounds.top, }))
    points.push(Some({ x: r.bounds.right, y: r.bounds.bottom, }))
  }
  if points.is_empty() {
    points.push(obj.anchor())
  }
  let visible_layers = ids.map(i => self.regions[i].layer)
  let focus = self.detail_svg(points, colors, markers=false, visible_layers~)
  let context = other.detail_svg(
    points,
    Map([]),
    markers=false,
    visible_layers~,
    context_fills=obj.node.tag() == "filled_polygon",
  )
  {
    "focus": focus,
    "context": context,
    "offset": offset,
    "supported": !ids.is_empty(),
  }
}
