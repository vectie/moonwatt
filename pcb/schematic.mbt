///|
fn field_json(value : Json, key : String) -> Json raise InvestigationError {
  property(value, key)
}

///|
fn string_json(value : Json, key : String) -> String raise InvestigationError {
  text_property(value, key)
}

///|
fn node_label(reference : String, pin : String) -> String {
  "\{reference}:\{pin}"
}

///|
fn schematic_svg(
  nodes : Array[Json],
  nets : Array[Json],
  title : String,
) -> String raise InvestigationError {
  let width = 1040
  let height = (nodes.length() * 70 + 100).max(300)
  let body = StringBuilder()
  let positions : Map[String, Int32] = Map([])
  for i in 0..<nodes.length() {
    let n = nodes[i]
    let id = string_json(n, "id")
    let y = 85 + i * 70
    positions[id] = y
    let reference = string_field(n, "reference")
    let pin = string_field(n, "pin")
    let label = if reference == "" || pin == "" {
      id + " · unidentified"
    } else if string_field(n, "basis") == "source_component_identity" ||
      node_label(reference, pin) == id {
      reference + " · pin " + pin
    } else {
      id + " · " + node_label(reference, pin)
    }
    body.write_string(
      "<g data-photo-pad=\"\{xml(id)}\"><rect x=\"30\" y=\"\{y-24}\" width=\"330\" height=\"48\" rx=\"6\" fill=\"#18352b\" stroke=\"#8dafa0\"/><text x=\"45\" y=\"\{y-4}\" fill=\"#f3f8f4\" font-size=\"14\">\{xml(label)}</text><text x=\"45\" y=\"\{y+14}\" fill=\"#b7cdc3\" font-size=\"11\">\{xml(string_field(n,"value"))}</text><line x1=\"360\" x2=\"390\" y1=\"\{y}\" y2=\"\{y}\" stroke=\"#b7cdc3\" stroke-width=\"2\"/><circle cx=\"390\" cy=\"\{y}\" r=\"3\" fill=\"#fff2b1\"/></g>",
    )
  }
  for i in 0..<nets.length() {
    let n = nets[i]
    let x = 460 + i % 8 * 65
    let members = array_property(n, "members")
    let ys = members.filter_map(m => {
      match m {
        String(id) => positions.get(id)
        _ => None
      }
    })
    if ys.is_empty() {
      continue
    }
    let mut low = ys[0]
    let mut high = ys[0]
    for y in ys {
      low = low.min(y)
      high = high.max(y)
    }
    let basis = string_json(n, "basis")
    let color = if basis == "copper_geometry" {
      "#6ee4bc"
    } else if basis == "manual_visible_trace" {
      "#67cfff"
    } else {
      "#ffbf6a"
    }
    let dashed = if basis == "hypothesis" {
      " stroke-dasharray=\"5 4\""
    } else {
      ""
    }
    body.write_string(
      "<g stroke=\"\{color}\" fill=\"none\" stroke-width=\"2\"\{dashed}><path d=\"M \{x} \{low} V \{high}\"/>",
    )
    for y in ys {
      body.write_string("<path d=\"M 390 \{y} H \{x}\"/>")
    }
    body.write_string(
      "</g><text x=\"\{x+5}\" y=\"\{low-12}\" fill=\"\{color}\" font-size=\"11\">\{xml(string_json(n,"name"))}</text>",
    )
  }
  "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\{width}\" height=\"\{height}\" viewBox=\"0 0 \{width} \{height}\" role=\"img\" aria-label=\"Reconstructed connectivity schematic\"><rect width=\"100%\" height=\"100%\" fill=\"#10241e\"/><g font-family=\"ui-monospace,monospace\"><text x=\"30\" y=\"30\" fill=\"#f3f8f4\" font-size=\"18\">\{xml(title)}</text><text x=\"30\" y=\"50\" fill=\"#b7cdc3\" font-size=\"12\">Generic external pin symbols · no inferred component internals</text>\{body.to_string()}</g></svg>"
}

///|
/// Reconstruct a connectivity schematic from geometrically connected islands.
/// Separate islands stay separate, even if their source net names are equal.
pub fn Copper::schematic(
  self : Copper,
  name : String,
) -> Json raise InvestigationError {
  let analysis = self.continuity(name)
  self.schematic_from(name, analysis)
}

///|
fn Copper::schematic_from(
  self : Copper,
  name : String,
  analysis : Json,
) -> Json raise InvestigationError {
  let result = field_json(analysis, "result")
  let nodes : Array[Json] = []
  let used : Map[String, Bool] = Map([])
  let nets : Array[Json] = []
  for island in array_property(result, "islands") {
    let members = array_property(island, "pad_owners")
    let ids = []
    for item in members {
      guard item is String(key) else { continue }
      let offset = @string.parse_int(key) catch {
        _ => raise Invalid("Missing physical land")
      }
      let obj = self.objects.by_offset[offset]
      guard obj.parent is Some(fp) else { continue }
      let reference = refdes(fp)
      let pin = obj.node.word(1)
      let label = node_label(reference, pin)
      let id = "\{label}@\{key}/\{nets.length()}"
      ids.push(id)
      used[label] = true
      let declared_value = value(fp)
      nodes.push({
        "id": id,
        "offset": offset,
        "evidence": obj.node.span.json(),
        "reference": reference,
        "pin": pin,
        "value": if declared_value.is_empty() {
          "value not stated"
        } else {
          declared_value
        },
        "basis": "source_component_identity",
      })
    }
    nets.push({
      "name": "\{name} / island \{nets.length()+1}",
      "members": ids,
      "basis": "copper_geometry",
    })
  }
  self.board.envelope({
    "kind": "schematic",
    "nodes": nodes,
    "nets": nets,
    "netlist": if used.length() != nodes.length() ||
      nodes.any(n => string_field(n, "pin") == "") {
      ""
    } else {
      netlist_text(
        nodes,
        nets,
        origin="MoonWatt saved copper · SHA-256 \{self.board.sha256}",
      )
    },
    "continuity_status": field_json(result, "status"),
    "svg": schematic_svg(nodes, nets, "\{name} · geometric connectivity"),
    "scope": "reconstructed external connectivity; not the original vendor schematic",
  })
}

///|
/// One analysis shared by the synchronized app views, avoiding duplicate work.
pub fn Copper::inspect(
  self : Copper,
  name : String,
  layer : String,
  start~ : Int32 = -1,
  finish~ : Int32 = -1,
) -> Json raise InvestigationError {
  let paths = ContactGraph::new()
  let report = self.scan_contacts(name, Some(paths))
  let schematic = self.schematic_from(name, report)
  {
    "report": report,
    "svg": self.view_svg(name, layer),
    "schematic": schematic,
    "route": self.walk(paths, schematic, start, finish),
  }
}
