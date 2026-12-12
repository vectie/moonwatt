///|
/// A terminal is a logical name. A land is one node at one source offset.
/// A single land can produce several region fragments on several layers.
priv struct SourceObject {
  node : Node
  parent : Node?
  ordinal : Int32
}

///|
priv struct ObjectIndex {
  by_uuid : Map[String, Array[Int32]]
  by_offset : Map[Int32, SourceObject]
  regions : Map[Int32, Array[Int32]]
}

///|
fn ObjectIndex::new(board : Board, regions : Array[Region]) -> ObjectIndex {
  let index : ObjectIndex = {
    by_uuid: Map([]),
    by_offset: Map([]),
    regions: Map([]),
  }
  fn record(n : Node, parent : Node?, ordinal : Int32) {
    let key = n.span.start
    index.by_offset[key] = { node: n, parent, ordinal, }
    let uuid = n.value("uuid")
    if !uuid.is_empty() {
      index.by_uuid.get_or_init(uuid, () => []).push(key)
    }
  }
  for n in board.root.children {
    if n.atom is Some(_) {
      continue
    }
    record(n, None, 0)
    if n.tag() == "footprint" {
      let mut ordinal = 0
      for child in n.children {
        if child.atom is Some(_) {
          continue
        }
        record(child, Some(n), ordinal)
        if child.tag() == "pad" {
          ordinal += 1
        }
      }
    }
  }
  for i, r in regions {
    index.regions.get_or_init(r.span.start, () => []).push(i)
  }
  // Saved fills use their own spans. A DRC zone references the parent.
  for (zone, _) in board.copper {
    if zone.tag() == "zone" {
      for fill in zone.fields("filled_polygon") {
        record(fill, Some(zone), 0)
        if index.regions.get(fill.span.start) is Some(ids) {
          index.regions.get_or_init(zone.span.start, () => []).append(ids)
        }
      }
    }
  }
  index
}

///|
fn ObjectIndex::resolve(self : ObjectIndex, item : Json) -> SourceObject? {
  match item {
    { "uuid": String(uuid), .. } =>
      match self.by_uuid.get(uuid) {
        Some([offset]) => self.by_offset.get(offset)
        _ => None
      }
    { "offset": Number(n, ..), .. } if n >= 0 && n < 100000000 && n.floor() == n =>
      self.by_offset.get(n.to_int())
    _ => None
  }
}

///|
fn object_position(item : Json) -> Point? {
  match item {
    { "pos": { "x": Number(x, ..), "y": Number(y, ..), .. }, .. } if x.abs() <
      100000.0 &&
      y.abs() < 100000.0 => Some({ x, y, })
    _ => None
  }
}

///|
fn SourceObject::anchor(self : SourceObject) -> Point? raise InvestigationError {
  if self.node.tag() == "pad" && self.parent is Some(fp) {
    let (x, y, _) = anchor_nm(fp, self.node)
    return Some({ x: mm(x), y: mm(y), })
  }
  if self.parent is None {
    for field in ["at", "start"] {
      if self.node.field(field) is Some(n) {
        return Some(node_point(n))
      }
    }
  }
  None
}

///|
/// Locate report items or picked spans in exactly one design. Ambiguous and
/// missing objects retain their reported anchor without claiming a match.
/// See the worked selection example in README.mbt.md.
pub fn Copper::locate(
  self : Copper,
  digest : String,
  items : Array[Json],
  draw~ : Bool = true,
) -> Json raise InvestigationError {
  if digest != self.board.sha256 {
    raise Invalid("The selection belongs to a different PCB")
  }
  if items.length() > 32 || items.is_empty() {
    raise Invalid("Select 1 to 32 objects at a time")
  }
  let rows : Array[Json] = []
  let marks : Array[Point?] = []
  let masks : Array[Array[Point]] = []
  let colors : Map[Int32, String] = Map([])
  for i, item in items {
    let mut position = object_position(item)
    guard self.objects.resolve(item) is Some(obj) else {
      rows.push({ "resolved": false, "item": item })
      marks.push(position)
      continue
    }
    let n = obj.node
    let outline = obj.mask_outline() catch { _ => [] }
    if !outline.is_empty() {
      masks.push(outline)
      if position is None {
        position = Some(outline[0])
      }
    }
    let ids = self.objects.regions.get(n.span.start).unwrap_or([])
    let layers : Map[String, Bool] = Map([])
    for id in ids {
      colors[id] = if i == 0 { "#ffc166" } else { "#67deff" }
      layers[self.regions[id].layer] = true
    }
    let source_anchor = obj.anchor()
    if position is None {
      position = source_anchor
    }
    if position is None && ids.length() > 0 {
      let b = self.regions[ids[0]].bounds
      position = Some({ x: (b.left + b.right) / 2, y: (b.top + b.bottom) / 2, })
    }
    marks.push(position)
    let reference = if n.tag() == "filled_polygon" {
      ""
    } else if n.tag() == "footprint" {
      refdes(n)
    } else {
      obj.parent.map(refdes).unwrap_or("")
    }
    rows.push({
      "resolved": true,
      "item": item,
      "kind": n.tag(),
      "pad_type": if n.tag() == "pad" {
        n.word(2)
      } else {
        ""
      },
      "mask_vertices": outline.length(),
      "uuid": n.value("uuid"),
      "reference": reference,
      "unique_uuid": self.objects.by_uuid
      .get(n.value("uuid"))
      .unwrap_or([])
      .length() ==
      1,
      "source_anchor_mm": match source_anchor {
        Some(p) => Json::array([p.x, p.y])
        None => @json.null
      },
      "pin": if n.tag() == "pad" {
        n.word(1)
      } else {
        ""
      },
      "net": nullable(
        if n.tag() == "filled_polygon" && obj.parent is Some(zone) {
          self.board.net_name(zone)
        } else {
          self.board.net_name(n)
        },
      ),
      "page": obj.ordinal / 100 * 100,
      "evidence": n.span.json(),
      "regions": ids.length(),
      "layers": if layers.is_empty() {
        [n.value("layer")]
      } else {
        layers.keys().collect()
      },
      "anchor_mm": match position {
        Some(p) => Json::array([p.x, p.y])
        None => @json.null
      },
    })
  }
  self.board.envelope({
    "kind": "selection",
    "objects": rows,
    "svg": if draw {
      self.detail_svg(marks, colors, masks~)
    } else {
      ""
    },
  })
}
