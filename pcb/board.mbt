///|
/// A read-only KiCad source investigation. Source text and unmodelled fields are
/// retained, rather than approximated by the browser's educational model.
pub struct Board {
  priv text : String
  priv path : String
  priv sha256 : String
  priv root : Node
  priv footprints : Array[Node]
  priv copper : Array[(Node, Node?)]
  priv nets : Map[String, String]
}

///|
/// Parse KiCad 6–10 board syntax. Unknown fields remain available as evidence.
/// The hash identifies the UTF-8 encoding of `text`; the CLI decodes strictly
/// and retains any BOM, so this identifies the exact input bytes.
///
/// ```mbt check
/// test {
///   let board = @pcb.Board::parse(
///     "(kicad_pcb (version 20260206))",
///     path="example",
///   )
///   assert_true(board.summary() is Object(_))
/// }
/// ```
pub fn Board::parse(
  text : String,
  path~ : String,
) -> Board raise InvestigationError {
  let root = parse(text)
  if root.tag() != "kicad_pcb" {
    raise Invalid("Expected kicad_pcb root")
  }
  let version = root.value("version")
  let number = @string.parse_int(version) catch {
    _ => raise Invalid("Missing or invalid KiCad version")
  }
  if number < 20210101 || number > 20260206 {
    raise Invalid(
      "Unsupported KiCad version \{version}; supported 6–10 through 20260206",
    )
  }
  let nets = Map([])
  for n in root.fields("net") {
    if n.children.length() != 3 {
      raise Invalid("Invalid legacy net definition at line \{n.span.line}")
    }
    let code = n.word(1)
    if nets.get(code) is Some(previous) && previous != n.word(2) {
      raise Invalid("Conflicting net code \{code} at line \{n.span.line}")
    }
    nets[code] = n.word(2)
  }
  let footprints = root.fields("footprint")
  let copper = []
  for n in root.children {
    if is_copper(n) {
      copper.push((n, None))
    }
  }
  for fp in footprints {
    for n in fp.children {
      if is_copper(n) {
        copper.push((n, Some(fp)))
      }
    }
  }
  {
    text,
    path,
    root,
    footprints,
    copper,
    nets,
    sha256: @crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(text))),
  }
}

///|
fn is_copper(n : Node) -> Bool {
  match n.tag() {
    "segment" | "arc" | "via" | "zone" => true
    "gr_line"
    | "gr_arc"
    | "gr_rect"
    | "gr_poly"
    | "gr_circle"
    | "fp_line"
    | "fp_arc"
    | "fp_rect"
    | "fp_poly"
    | "fp_circle" => n.value("layer").has_suffix(".Cu")
    _ => false
  }
}

///|
fn refdes(fp : Node) -> String {
  for p in fp.fields("property") {
    if p.word(1) == "Reference" {
      return p.word(2)
    }
  }
  for p in fp.fields("fp_text") {
    if p.word(1) == "reference" {
      return p.word(2)
    }
  }
  ""
}

///|
fn value(fp : Node) -> String {
  for p in fp.fields("property") {
    if p.word(1) == "Value" {
      return p.word(2)
    }
  }
  for p in fp.fields("fp_text") {
    if p.word(1) == "value" {
      return p.word(2)
    }
  }
  ""
}

///|
fn Board::net_name(
  self : Board,
  item : Node,
) -> String? raise InvestigationError {
  guard item.field("net") is Some(n) else { return None }
  let name = match n.children.length() {
    2 =>
      if !n.children[1].quoted && self.root.value("version") < "20260000" {
        self.nets
        .get(n.word(1))
        .unwrap_or_else(() => {
          raise Invalid(
            "Unresolved net code \{n.word(1)} at line \{n.span.line}",
          )
        })
      } else {
        n.word(1)
      }
    3 => {
      let declared = self.nets
        .get(n.word(1))
        .unwrap_or_else(() => {
          raise Invalid(
            "Unresolved net code \{n.word(1)} at line \{n.span.line}",
          )
        })
      if declared != n.word(2) {
        raise Invalid("Net code/name conflict at line \{n.span.line}")
      }
      declared
    }
    _ => raise Invalid("Invalid net expression at line \{n.span.line}")
  }
  if name.is_empty() {
    None
  } else {
    Some(name)
  }
}

///|
fn Board::source(self : Board) -> Json {
  {
    "path": self.path,
    "sha256": self.sha256,
    "format": "kicad_pcb",
    "version": self.root.value("version"),
    "generator": self.root.value("generator"),
    "generator_version": self.root.value("generator_version"),
    "scope": "this supplied design file; import fidelity and as-built hardware unverified",
    "span_units": "UTF-16 code units, 0-based half-open offsets; 1-based line/column",
  }
}

///|
fn Board::envelope(self : Board, result : Json) -> Json {
  {
    "schema": "moonwatt.pcb-investigation.v1",
    "source": self.source(),
    "result": result,
  }
}

///|
fn Board::all_nets(self : Board) -> Array[String] raise InvestigationError {
  let names : Map[String, Bool] = Map([])
  for _, name in self.nets {
    if !name.is_empty() {
      names[name] = true
    }
  }
  for fp in self.footprints {
    for p in fp.fields("pad") {
      if self.net_name(p) is Some(name) {
        names[name] = true
      }
    }
  }
  for (n, _) in self.copper {
    if self.net_name(n) is Some(name) {
      names[name] = true
    }
  }
  let sorted = names.keys().collect()
  sorted.sort()
  sorted
}

///|
/// Inventory and coverage, without asserting that declared nets conduct.
pub fn Board::summary(self : Board) -> Json raise InvestigationError {
  let stackup : Json? = match self.root.field("setup") {
    Some(n) => n.field("stackup").map(Node::json)
    None => None
  }
  let counts : Map[String, Int32] = Map([])
  for n in self.root.children {
    if n.atom is None {
      counts[n.tag()] = counts.get(n.tag()).unwrap_or(0) + 1
    }
  }
  let mut pads = 0
  let mut numbered_pads = 0
  let mut unknown_pads = 0
  let mut custom_pads = 0
  let mut footprint_zones = 0
  let references : Map[String, Int32] = Map([])
  for fp in self.footprints {
    references[refdes(fp)] = references.get(refdes(fp)).unwrap_or(0) + 1
    footprint_zones += fp.fields("zone").length()
    for p in fp.fields("pad") {
      pads += 1
      if !p.word(1).is_empty() {
        numbered_pads += 1
      }
      if self.net_name(p) is None {
        unknown_pads += 1
      }
      if p.word(3) == "custom" {
        custom_pads += 1
      }
    }
  }
  let duplicate_refs = references
    .iter()
    .filter_map(pair => if pair.1 > 1 { Some(pair.0) } else { None })
    .collect()
  self.envelope({
    "kind": "summary",
    "basis": "declared_in_source",
    "source_units": "mm; parsed coordinates use exact integer nanometres",
    "footprints": self.footprints.length(),
    "pads": pads,
    "numbered_pads": numbered_pads,
    "unnumbered_pads": pads - numbered_pads,
    "pads_without_named_net": unknown_pads,
    "custom_pads": custom_pads,
    "named_nets": self.all_nets().length(),
    "root_item_counts": counts,
    "footprint_zones": footprint_zones,
    "duplicate_references": duplicate_refs,
    "layers": nullable(self.root.field("layers").map(Node::json)),
    "stackup": nullable(stackup),
    "coverage": {
      "retained": [
        "original source", "component/pad fields", "segments", "arcs", "vias", "zones and stored fills",
        "copper graphics", "layer/stackup declarations",
      ],
      "derived": ["pad board anchors, rounded once onto the 1 nm grid"],
      "continuity_api": "Copper::continuity, audit and inspect analyze saved physical copper geometry",
      "not_solved": [
        "zone refill and DRC", "unsupported geometry is reported by Copper::coverage",
        "impedance and power qualification", "Altium-to-KiCad import fidelity", "hidden SOM circuitry",
        "as-built continuity",
      ],
    },
  })
}

///|
fn Board::pad_json(
  self : Board,
  fp : Node,
  pad : Node,
) -> Json raise InvestigationError {
  {
    "number": pad.word(1),
    "uuid": pad.value("uuid"),
    "pad_type": pad.word(2),
    "shape": pad.word(3),
    "local_anchor": point_json(pad.required("at")),
    "board_anchor": board_anchor(fp, pad),
    "board_angle_degrees": angle(pad.required("at")),
    "size": point_json(pad.required("size")),
    "net": nullable(self.net_name(pad)),
    "net_basis": "declared_in_source; physical continuity unverified",
    "layers": nullable(pad.field("layers").map(Node::json)),
    "evidence": pad.span.json(),
    "source_fields": pad.json(),
  }
}

///|
/// Inspect an exact reference. Duplicate references are rejected as ambiguous.
/// Pagination is over pads; repeated pad numbers retain separate source spans.
pub fn Board::component(
  self : Board,
  reference : String,
  offset~ : Int32 = 0,
  limit~ : Int32 = 50,
) -> Json raise InvestigationError {
  check_page(offset, limit)
  let matches = self.footprints.filter(fp => refdes(fp) == reference)
  if matches.length() != 1 {
    raise Invalid(
      "Reference \{reference}: expected one footprint, found \{matches.length()}",
    )
  }
  let fp = matches[0]
  let pads = fp.fields("pad")
  let records = []
  for i in offset..<pads.length().min(offset + limit) {
    records.push(self.pad_json(fp, pads[i]))
  }
  self.envelope({
    "kind": "component",
    "reference": reference,
    "value": value(fp),
    "footprint": fp.word(1),
    "layer": fp.value("layer"),
    "uuid": fp.value("uuid"),
    "origin": point_json(fp.required("at")),
    "angle_degrees": angle(fp.required("at")),
    "evidence": fp.span.json(),
    "pads": records,
    "total_pads": pads.length(),
    "offset": offset,
    "next_offset": nullable(next_offset(offset, limit, pads.length())),
  })
}

///|
fn check_page(offset : Int32, limit : Int32) -> Unit raise InvestigationError {
  if offset < 0 || offset > 2000000 || limit < 1 || limit > 100 {
    raise Invalid("Pagination requires offset 0..2000000 and limit 1..100")
  }
}

///|
fn next_offset(offset : Int32, limit : Int32, total : Int32) -> Int32? {
  if offset + limit < total {
    Some(offset + limit)
  } else {
    None
  }
}

///|
fn[T : @json.ToJson] nullable(value : T?) -> Json {
  match value {
    Some(value) => @json.ToJson::to_json(value)
    None => @json.null
  }
}
