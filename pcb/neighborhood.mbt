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
/// Explore each pin independently. A component boundary is never a
/// conductive edge. Large nets and high pin counts expand by physical span.
pub fn Copper::neighborhood(
  c : Copper,
  references : Array[String],
  expanded~ : Array[Int32] = [],
) -> Json raise InvestigationError {
  guard !references.is_empty() && references.length() <= 2 else {
    raise Invalid("Choose one or two component references.")
  }
  let counts : Map[String, Int32] = Map([])
  for fp in c.board.footprints {
    for pin in fp.fields("pad") {
      if c.board.net_name(pin) is Some(net) {
        counts[net] = counts.get(net).unwrap_or(0) + 1
      }
    }
  }
  let cache : Map[String, Json] = Map([])
  let columns : Array[Json] = []
  for reference in references {
    guard c.board.footprints.filter(fp => refdes(fp) == reference) is [fp] else {
      raise Invalid(
        "Choose a unique component reference. Check \{reference} in this design.",
      )
    }
    let pads = fp.fields("pad")
    let rows : Array[Json] = []
    for pin in pads {
      let net = c.board.net_name(pin).unwrap_or("")
      let size = counts.get(net).unwrap_or(0)
      let folded = (size > 12 || pads.length() > 8) &&
        !expanded.contains(pin.span.start)
      let groups : Array[Json] = []
      let mut status = if net == "" { "unassigned" } else { "not expanded" }
      if net != "" && !folded {
        if !cache.contains(net) {
          cache[net] = c.scan_contacts(net, None, report_limit=0) catch {
            _ => @json.null
          }
        }
        status = "not evaluated"
        if cache[net]
          is {
            "result": { "islands": Array(islands), "status": String(state), .. },
            ..
          } {
          status = state
          for n, island in islands {
            guard island is { "pad_owners": Array(owners), .. } &&
              owners.contains(Json::string(pin.span.start.to_string())) else {
              continue
            }
            let nearby : Array[Json] = []
            for key in owners {
              guard key is String(s) else { continue }
              let offset = @string.parse_int(s) catch { _ => -1 }
              guard offset != pin.span.start &&
                c.objects.by_offset.get(offset) is Some(obj) &&
                obj.parent is Some(other) else {
                continue
              }
              nearby.push(c.terminal(other, obj.node))
            }
            groups.push({ "island": n + 1, "neighbors": nearby })
          }
        }
      }
      rows.push({
        "land": c.terminal(fp, pin),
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
  c.board.envelope({
    "kind": "neighborhood",
    "columns": columns,
    "scope": "One hop per physical island. Shared names and components do not create edges.",
  })
}
