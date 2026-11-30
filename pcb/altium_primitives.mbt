///|
fn altium_blocks(
  bytes : Bytes,
  kind : Int32,
  subrecords : Int32,
) -> Array[Array[Bytes]] raise InvestigationError {
  let result = []
  let mut p = 0
  while p < bytes.length() {
    if bytes[p].to_int() != kind || result.length() >= 100000 {
      raise Invalid("Unexpected Altium primitive record")
    }
    p += 1
    let blocks = []
    for _ in 0..<subrecords {
      let n = le32(bytes, p)
      p += 4
      if n < 0 || n > bytes.length() - p {
        raise Invalid("Truncated Altium primitive")
      }
      blocks.push(bytes[p:p + n].to_owned())
      p += n
    }
    result.push(blocks)
  }
  result
}

///|
fn altium_binary_mm(b : Bytes, p : Int32) -> Double raise InvestigationError {
  le32(b, p).to_double() * 0.00000254
}

///|
fn numeric_layer(id : Int32) -> String {
  match id {
    1 => "F.Cu"
    2 => "In1.Cu"
    5 => "In2.Cu"
    32 => "B.Cu"
    _ => "Altium:\{id}"
  }
}

///|
fn Board::compare_primitives(
  self : Board,
  archive : Altium,
  dx : Double,
  dy : Double,
) -> Json raise InvestigationError {
  let nets = archive.records("Nets6/Data")
  fn net(b : Bytes) -> String raise InvestigationError {
    let id = le16(b, 3)
    if id == 65535 {
      return ""
    }
    guard nets.get(id) is Some(fields) else {
      raise Invalid("Original primitive net index outside table")
    }
    fields.get("NAME").unwrap_or("")
  }
  let errors : Array[Json] = []
  let tracks = altium_blocks(archive.stream("Tracks6/Data"), 4, 1)
  let vias = altium_blocks(archive.stream("Vias6/Data"), 3, 1)
  let pads = altium_blocks(archive.stream("Pads6/Data"), 2, 6)
  let segments = self.root.fields("segment")
  let imported_vias = self.root.fields("via")
  let components = archive.records("Components6/Data")
  let tolerance = 0.000015
  let mut track_checked = 0
  let mut via_checked = 0
  let mut pad_checked = 0
  let used_tracks : Map[Int32, Bool] = Map([])
  let used_vias : Map[Int32, Bool] = Map([])
  let via_pads : Map[String, Bool] = Map([])
  let used_pads : Map[String, Bool] = Map([])
  for record in tracks {
    let b = record[0]
    if b.length() < 33 {
      raise Invalid("Short original track")
    }
    let layer = numeric_layer(b[0].to_int())
    if !layer.has_suffix(".Cu") || b[2] == 2 || (b[1].to_int() & 2) != 0 {
      continue
    }
    let ax = altium_binary_mm(b, 13) + dx
    let ay = -altium_binary_mm(b, 17) + dy
    let bx = altium_binary_mm(b, 21) + dx
    let by = -altium_binary_mm(b, 25) + dy
    let width = altium_binary_mm(b, 29)
    let name = net(b)
    let mut found = false
    for i, s in segments {
      if used_tracks.contains(i) ||
        s.value("layer") != layer ||
        self.net_name(s).unwrap_or("") != name {
        continue
      }
      let a = node_point(s.required("start"))
      let z = node_point(s.required("end"))
      let w = decimal(s, "width", 0.0)
      if (w - width).abs() <= tolerance &&
        (
          distance(a.x - ax, a.y - ay).max(distance(z.x - bx, z.y - by)) <=
          tolerance ||
          distance(z.x - ax, z.y - ay).max(distance(a.x - bx, a.y - by)) <=
          tolerance
        ) {
        used_tracks[i] = true
        found = true
        break
      }
    }
    track_checked += 1
    if !found && errors.length() < 100 {
      errors.push({
        "kind": "track",
        "net": name,
        "layer": layer,
        "at_mm": [ax, ay],
        "end_mm": [bx, by],
        "width_mm": width,
      })
    }
  }
  for record in vias {
    let b = record[0]
    if b.length() < 31 {
      raise Invalid("Short original via")
    }
    let x = altium_binary_mm(b, 13) + dx
    let y = -altium_binary_mm(b, 17) + dy
    let diameter = altium_binary_mm(b, 21)
    let drill = altium_binary_mm(b, 25)
    let name = net(b)
    let mut found = false
    for i, v in imported_vias {
      if used_vias.contains(i) || self.net_name(v).unwrap_or("") != name {
        continue
      }
      let p = node_point(v.required("at"))
      let layers = v.required("layers")
      if distance(p.x - x, p.y - y) <= tolerance &&
        (decimal(v, "size", 0.0) - diameter).abs() <= tolerance &&
        (decimal(v, "drill", 0.0) - drill).abs() <= tolerance &&
        layers.word(1) == numeric_layer(b[29].to_int()) &&
        layers.word(2) == numeric_layer(b[30].to_int()) {
        used_vias[i] = true
        found = true
        break
      }
    }
    if !found {
      let owner = le16(b, 7)
      if components.get(owner) is Some(component) {
        let reference = component.get("SOURCEDESIGNATOR").unwrap_or("")
        for fp in self.footprints {
          if refdes(fp) != reference {
            continue
          }
          for i, pad in fp.fields("pad") {
            let key = "\{reference}:\{i}"
            if via_pads.contains(key) ||
              pad.word(2) != "thru_hole" ||
              self.net_name(pad).unwrap_or("") != name {
              continue
            }
            let (px, py, _) = anchor_nm(fp, pad)
            let size = pad.required("size")
            let d = @string.parse_double(size.word(1)) catch { _ => 0.0 }
            if distance(
                px.to_double() / 1000000.0 - x,
                py.to_double() / 1000000.0 - y,
              ) <=
              tolerance &&
              (decimal(pad, "drill", 0.0) - drill).abs() <= tolerance &&
              (d - diameter).abs() <= tolerance &&
              size.word(1) == size.word(2) &&
              pad.required("layers").word(1) == "*.Cu" {
              via_pads[key] = true
              found = true
              break
            }
          }
        }
      }
    }
    via_checked += 1
    if !found && errors.length() < 100 {
      errors.push({
        "kind": "via",
        "net": name,
        "at_mm": [x, y],
        "diameter_mm": diameter,
        "drill_mm": drill,
      })
    }
  }
  let by_ref : Map[String, Node] = Map([])
  for fp in self.footprints {
    by_ref[refdes(fp)] = fp
  }
  for record in pads {
    let b = record[4]
    if b.length() < 61 || record[0].length() < 1 {
      raise Invalid("Short original pad")
    }
    let owner = le16(b, 7)
    guard components.get(owner) is Some(c) else {
      errors.push({ "kind": "pad", "issue": "unowned source pad" })
      continue
    }
    let reference = c.get("SOURCEDESIGNATOR").unwrap_or("")
    let pin = altium_text(record[0][1:].to_owned())
      .trim(chars="\u0000")
      .to_owned()
    let x = altium_binary_mm(b, 13) + dx
    let y = -altium_binary_mm(b, 17) + dy
    let drill = altium_binary_mm(b, 45)
    let slot = if record[5].length() >= 596 && record[5][262] == 2 {
      altium_binary_mm(record[5], 263)
    } else {
      drill
    }
    let name = net(b)
    let mut found = false
    if by_ref.get(reference) is Some(fp) {
      for i, p in fp.fields("pad") {
        let key = "\{reference}:\{i}"
        if used_pads.contains(key) ||
          (
            p.word(1) != pin &&
            !(p.word(2) == "np_thru_hole" && b[60] == 0 && p.word(1).is_empty())
          ) ||
          self.net_name(p).unwrap_or("") != name {
          continue
        }
        let (px, py, _) = anchor_nm(fp, p)
        let sizes = p
          .field("drill")
          .map(n => {
            if n.word(1) == "oval" {
              (n.word(2), n.word(3))
            } else {
              (n.word(1), n.word(1))
            }
          })
          .unwrap_or(("0", "0"))
        let a = @string.parse_double(sizes.0) catch { _ => 0.0 }
        let z = @string.parse_double(sizes.1) catch { _ => 0.0 }
        if distance(
            px.to_double() / 1000000.0 - x,
            py.to_double() / 1000000.0 - y,
          ) <=
          tolerance &&
          (a.min(z) - drill.min(slot)).abs() <= tolerance &&
          (a.max(z) - drill.max(slot)).abs() <= tolerance {
          used_pads[key] = true
          found = true
          break
        }
      }
    }
    pad_checked += 1
    if !found && errors.length() < 100 {
      errors.push({
        "kind": "pad",
        "reference": reference,
        "pin": pin,
        "net": name,
        "at_mm": [x, y],
        "drill_mm": drill,
        "slot_mm": slot,
      })
    }
  }
  {
    "tolerance_mm": tolerance,
    "original_copper_tracks": track_checked,
    "matched_tracks": used_tracks.length(),
    "imported_tracks": segments.length(),
    "original_vias": via_checked,
    "matched_vias": used_vias.length() + via_pads.length(),
    "component_vias_as_pads": via_pads.length(),
    "imported_vias": imported_vias.length(),
    "original_pads": pad_checked,
    "matched_pads": used_pads.length(),
    "mismatches_first_100": errors,
    "scope": "Independent binary anchor, net, track width/endpoints and via size/drill/layer comparison; pad shapes, slot transforms, fills and masks require additional validation",
  }
}
