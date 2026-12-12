///|
/// An editable evidence project. Empty projects deliberately have no calibration
/// or connectivity claims; both must be supplied from the actual photograph.
pub fn photo_project() -> Json {
  {
    "schema": "moonwatt.photo-project.v1",
    "side": "front",
    "datum_source": "Identify the actual board datums and source revision",
    "pixel_uncertainty": 1.0,
    "datum_uncertainty_mm": 0.1,
    "max_check_error_mm": 0.5,
    "landmarks": [],
    "observations": [],
    "pads": [],
    "traces": [],
  }
}

///|
fn bool_property(value : Json, key : String) -> Bool {
  match value {
    Object(m) => m.get(key) == Some(Json::boolean(true))
    _ => false
  }
}

///|
/// Photo mark keys are scoped by the image digest and photographed side.
/// Legacy unique labels remain valid trace endpoints. Repeated legacy labels
/// have no unambiguous endpoint, so each gets a separate provisional key.
pub fn photo_mark_ids(pads : Array[Json]) -> Array[String] {
  let counts : Map[String, Int32] = Map([])
  let labels = pads.map(p => {
    let label = node_label(string_field(p, "reference"), string_field(p, "pin"))
    if string_field(p, "mark_id").is_empty() {
      counts[label] = counts.get(label).unwrap_or(0) + 1
    }
    label
  })
  pads.mapi((i, p) => {
    let id = string_field(p, "mark_id")
    if !id.is_empty() {
      id
    } else if labels[i] != ":" && counts[labels[i]] == 1 {
      labels[i]
    } else {
      "legacy-\{i+1}"
    }
  })
}

///|
fn Copper::match_photo_pad(
  self : Copper,
  reference : String,
  pin : String,
  x : Double,
  y : Double,
  tolerance : Double,
  side : String,
) -> Json raise InvestigationError {
  let matches : Array[Json] = []
  for fp in self.board.footprints {
    for p in fp.fields("pad") {
      if p.word(2) == "smd" &&
        fp.value("layer") != (if side == "front" { "F.Cu" } else { "B.Cu" }) {
        continue
      }
      let (px, py, _) = anchor_nm(fp, p)
      let residual = distance(mm(px) - x, mm(py) - y)
      if residual <= tolerance {
        matches.push({
          "owner": p.span.start.to_string(),
          "reference": refdes(fp),
          "pin": p.word(1),
          "footprint": fp.word(1),
          "value": value(fp),
          "net": nullable(self.board.net_name(p)),
          "distance_mm": residual,
          "evidence": p.span.json(),
        })
      }
    }
  }
  if matches is [Object(m)] &&
    m.get("pin") == Some(Json::string(pin)) &&
    m.get("reference") == Some(Json::string(reference)) {
    m["status"] = Json::string("one matching source anchor")
    m["radius_mm"] = Json::number(tolerance)
    m["next"] = Json::string(
      "Verify the visible marking. Check a copper path separately before claiming a connection.",
    )
    Json::object(m)
  } else {
    {
      "radius_mm": tolerance,
      "next": if matches.is_empty() {
        "Check the side and datum registration against a nearby known pad."
      } else {
        "Use a closer view and a nearby independent check to distinguish these anchors. Keep the link hypothetical."
      },
      "status": if matches.is_empty() {
        "no_match"
      } else if matches.length() == 1 && (reference == "" || pin == "") {
        "candidate · confirm the marking"
      } else if matches.length() == 1 {
        "identity conflict"
      } else {
        "ambiguous"
      },
      "candidates": matches,
    }
  }
}

///|
/// Reconstruct an editable external-pin schematic from calibrated photo pads
/// and explicit trace evidence. Hypotheses never union observed networks.
/// Source-assisted connections require both geometric registration and an
/// actual source-copper island, rather than merely matching net labels.
pub fn photo_reconstruct(
  project : Json,
  image : Bytes,
  image_path~ : String,
  source~ : Copper? = None,
) -> Json raise InvestigationError {
  guard project is Object(project_fields) else {
    raise Invalid("Invalid photo project")
  }
  let expected = text_property(project, "image_sha256")
  if expected != @crypto.bytes_to_hex_string(@crypto.sha256(image)) {
    raise Invalid(
      "This project belongs to a different photograph; import its matching image",
    )
  }
  let pads = array_property(project, "pads")
  if pads.is_empty() {
    raise Invalid(
      "Mark and identify at least one photo pad before reconstruction",
    )
  }
  guard project is Object(fields) else {
    raise Invalid("Invalid photo project")
  }
  let registration_fields = fields.copy()
  let observations : Array[Json] = []
  let ids : Map[String, Int32] = Map([])
  let marks = photo_mark_ids(pads)
  for i in 0..<pads.length() {
    let p = pads[i]
    let id = marks[i]
    if ids.contains(id) {
      raise Invalid(
        "Duplicate photo mark \{id}. Give each observation its own mark_id.",
      )
    }
    ids[id] = i
    observations.push({
      "id": id,
      "pixel_x": number_property(p, "pixel_x"),
      "pixel_y": number_property(p, "pixel_y"),
      "basis": "observed_surface_feature",
      "claim": "Observed mark \{id}",
    })
  }
  registration_fields["observations"] = Json::array(observations)
  let calibrated = photo_report(
    Json::object(registration_fields),
    image,
    image_path~,
  )
  let mapped = array_property(calibrated, "observations")
  let nodes : Array[Json] = []
  let matches : Map[String, Json] = Map([])
  for i in 0..<pads.length() {
    let p = pads[i]
    let id = marks[i]
    let reference = string_field(p, "reference")
    let pin = string_field(p, "pin")
    let confirmation = bool_property(p, "identity_confirmed") &&
      reference != "" &&
      pin != ""
    let found : Json = if bool_property(p, "hidden") {
      {
        "status": "hidden",
        "next": "Obtain an unobstructed view of this contact or separate source evidence.",
      }
    } else {
      match source {
        Some(copper) if project_fields.get("source_sha256") !=
          Some(Json::string(copper.board.sha256)) =>
          {
            "status": "unbound",
            "next": "Open the exact board bound to this photograph.",
          }
        Some(copper) =>
          copper.match_photo_pad(
            reference,
            pin,
            number_property(mapped[i], "board_x_mm"),
            number_property(mapped[i], "board_y_mm"),
            number_property(mapped[i], "estimated_error_mm").max(0.25),
            text_property(project, "side"),
          )
        None =>
          {
            "status": "photo only",
            "next": "Record a visible path or load the matching source. Inner layers remain unknown.",
          }
      }
    }
    let previous = string_field(p, "source_owner")
    let match_result : Json = if previous != "" &&
      string_field(found, "owner") != "" &&
      previous != string_field(found, "owner") {
      {
        "status": "source land changed",
        "candidates": [found],
        "next": "Check calibration and the original land before rebinding.",
      }
    } else {
      found
    }
    matches[id] = match_result
    let value = match p {
      Object(f) =>
        match f.get("value") {
          Some(String(v)) => v
          _ => "unidentified part"
        }
      _ => "unidentified part"
    }
    nodes.push({
      "id": id,
      "reference": reference,
      "pin": pin,
      "value": value,
      "identity_confirmed": confirmation,
      "basis": if confirmation {
        "manual_photo_identity"
      } else {
        "observed_surface_feature"
      },
      "position": mapped[i],
      "source_match": match_result,
    })
  }
  let parents = Array::makei(pads.length(), i => i)
  let accepted : Array[Json] = []
  let hypotheses : Array[Json] = []
  let measurements : Array[Json] = []
  let cache : Map[String, Json] = Map([])
  let drawn : Array[DrawnLink] = []
  for index, trace in array_property(project, "traces") {
    let from = text_property(trace, "from")
    let to = text_property(trace, "to")
    guard ids.get(from) is Some(a) && ids.get(to) is Some(b) && a != b else {
      raise Invalid("Trace requires two existing, distinct photo pad IDs")
    }
    let basis = text_property(trace, "basis")
    let note = text_property(trace, "note")
    if basis == "measurement_note" {
      measurements.push(trace)
      continue
    }
    if basis == "hypothesis" {
      hypotheses.push({
        "name": "Hypothesis \{hypotheses.length()+1}",
        "members": [from, to],
        "basis": "hypothesis",
        "note": note,
      })
      continue
    }
    if bool_property(pads[a], "hidden") ||
      bool_property(pads[b], "hidden") ||
      !bool_property(nodes[a], "identity_confirmed") ||
      !bool_property(nodes[b], "identity_confirmed") {
      raise Invalid(
        "Confirm both photo pad identities before accepting a connection",
      )
    }
    let mut evidence = @json.null
    if basis == "manual_visible_trace" {
      let points = array_property(trace, "points")
      if points.length() < 2 {
        raise Invalid("Visible trace needs at least two recorded image points")
      }
      let first = points[0]
      let last = points[points.length() - 1]
      let pa = pads[a]
      let pb = pads[b]
      let tolerance = number_property(project, "pixel_uncertainty") * 2.0 + 2.0
      let mismatch = distance(
        number_property(first, "x") - number_property(pa, "pixel_x"),
        number_property(first, "y") - number_property(pa, "pixel_y"),
      ).max(
        distance(
          number_property(last, "x") - number_property(pb, "pixel_x"),
          number_property(last, "y") - number_property(pb, "pixel_y"),
        ),
      )
      if mismatch > tolerance {
        raise Invalid("Visible trace endpoints do not meet their recorded pads")
      }
      evidence = trace
    } else if basis == "source_copper" {
      guard source is Some(copper) else {
        raise Invalid("Source-copper evidence requires an imported board")
      }
      if project_fields.get("source_sha256") !=
        Some(Json::string(copper.board.sha256)) {
        raise Invalid(
          "Project source hash does not match the imported board; review board identity before source-assisted wiring",
        )
      }
      let ma = matches[from]
      let mb = matches[to]
      if string_field(ma, "owner") == "" ||
        string_field(mb, "owner") == "" ||
        string_field(ma, "owner") == string_field(mb, "owner") {
        raise Invalid(
          "Source evidence needs two distinct, uniquely matched lands. Inspect nearby candidates first.",
        )
      }
      let owner_a = text_property(ma, "owner")
      let owner_b = text_property(mb, "owner")
      let net = text_property(ma, "net")
      if property(mb, "net") != Json::string(net) {
        raise Invalid("Matched source pins are not assigned to the same net")
      }
      let report = source_report(copper, net, cache)
      let result = property(report, "result")
      if property(result, "status") != Json::string("connected") {
        raise Invalid(
          "Source-copper connection is not fully resolved: inspect continuity issues first",
        )
      }
      let mut same_island = false
      for island in array_property(result, "islands") {
        let owners = array_property(island, "pad_owners")
        if owners.contains(Json::string(owner_a)) &&
          owners.contains(Json::string(owner_b)) {
          same_island = true
        }
      }
      if !same_island {
        raise Invalid("Matched source pins are on different geometric islands")
      }
      evidence = report
    } else {
      raise Invalid(
        "Trace basis must be manual_visible_trace, source_copper or hypothesis",
      )
    }
    let claim : Json = {
      "from": from,
      "to": to,
      "basis": basis,
      "note": note,
      "evidence": evidence,
    }
    if basis == "manual_visible_trace" {
      drawn.push({ index, a, b, claim, })
    } else {
      ignore(join(parents, a, b))
      accepted.push(claim)
    }
  }
  let conflicts = review_drawn_links(
    drawn, parents, nodes, source, cache, accepted,
  )
  let groups : Map[Int32, Array[String]] = Map([])
  for i in 0..<pads.length() {
    let r = root(parents, i)
    if !groups.contains(r) {
      groups[r] = []
    }
    groups[r].push(marks[i])
  }
  let nets : Array[Json] = []
  let roots = groups.keys().collect()
  roots.sort()
  for r in roots {
    let links = accepted.filter(link => {
      match link {
        Object(f) =>
          match f.get("from") {
            Some(String(id)) => root(parents, ids[id]) == r
            _ => false
          }
        _ => false
      }
    })
    let basis = if links.is_empty() {
      "unresolved"
    } else if links.all(link => {
        match link {
          Object(f) => f.get("basis") == Some(Json::string("source_copper"))
          _ => false
        }
      }) {
      "copper_geometry"
    } else {
      "manual_visible_trace"
    }
    let label = if basis == "copper_geometry" {
      text_property(matches[groups[r][0]], "net") + " / "
    } else {
      ""
    }
    nets.push({
      "name": "\{label}PHOTO_\{nets.length()+1}",
      "members": groups[r],
      "basis": basis,
    })
  }
  let display = nets + hypotheses
  let labels : Map[(String, String), Bool] = Map([])
  let exportable = nodes.all(n => {
    let label = (string_field(n, "reference"), string_field(n, "pin"))
    let ok = label.0 != "" && label.1 != "" && !labels.contains(label)
    labels[label] = true
    ok
  })
  let netlist = if exportable { netlist_text(nodes, nets) } else { "" }
  {
    "schema": "moonwatt.photo-schematic.v1",
    "image": property(calibrated, "image"),
    "registration": property(calibrated, "registration"),
    "source": nullable(source.map(c => c.board.source())),
    "nodes": nodes,
    "nets": nets,
    "accepted_connections": accepted,
    "conflicts": conflicts,
    "hypotheses": hypotheses,
    "measurement_notes": measurements,
    "unconnected_pads": nets
    .filter(n => array_property(n, "members").length() == 1)
    .length(),
    "svg": schematic_svg(
      nodes, display, "Photo reconstruction · evidence ledger",
    ),
    "netlist": netlist,
    "project": project,
    "scope": "External-pin connectivity reconstruction; manual visible traces are analyst claims, not electrical measurements. Hidden wiring stays unresolved.",
  }
}

///|
fn netlist_quote(s : String) -> String {
  Json::string(s).stringify()
}

///|
fn netlist_text(
  nodes : Array[Json],
  nets : Array[Json],
  origin~ : String = "MoonWatt photo reconstruction",
) -> String raise InvestigationError {
  let out = StringBuilder()
  out.write_string(
    "(export (version \"E\") (design (source \{netlist_quote(origin)})) (components ",
  )
  let refs : Map[String, Bool] = Map([])
  for n in nodes {
    let reference = text_property(n, "reference")
    if refs.contains(reference) {
      continue
    }
    refs[reference] = true
    out.write_string(
      "(comp (ref \{netlist_quote(reference)}) (value \{netlist_quote(text_property(n,"value"))})) ",
    )
  }
  out.write_string(") (nets ")
  for i in 0..<nets.length() {
    let n = nets[i]
    out.write_string(
      "(net (code \{i+1}) (name \{netlist_quote(text_property(n,"name"))}) ",
    )
    for item in array_property(n, "members") {
      guard item is String(id) else { continue }
      let node = nodes
        .iter()
        .filter(n => {
          match n {
            Object(f) => f.get("id") == Some(Json::string(id))
            _ => false
          }
        })
        .next()
        .unwrap()
      out.write_string(
        "(node (ref \{netlist_quote(text_property(node,"reference"))}) (pin \{netlist_quote(text_property(node,"pin"))})) ",
      )
    }
    out.write_string(") ")
  }
  out.write_string("))")
  out.to_string()
}
