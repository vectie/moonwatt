///|
fn Board::land_groups(
  self : Board,
) -> Map[String, Array[Json]] raise InvestigationError {
  let groups : Map[String, Array[Json]] = Map([])
  let layers = copper_layers(self)
  for fp in self.footprints {
    for p in fp.fields("pad") {
      let (x, y, _) = anchor_nm(fp, p)
      let key : Json = [refdes(fp), p.word(1)]
      let size = node_point(p.required("size"))
      let observation : Json = {
        "reference": refdes(fp),
        "pin": p.word(1),
        "footprint": fp.word(1),
        "side": fp.value("layer"),
        "value": value(fp),
        "net": nullable(self.net_name(p)),
        "shape": p.word(3),
        "type": p.word(2),
        "angle": angle(p.required("at")),
        "xy_nm": [x.to_string(), y.to_string()],
        "size_mm": [size.x, size.y],
        "layers": layers_of(p, layers),
      }
      groups
      .get_or_init(key.stringify(), () => [])
      .push({ "observation": observation, "span": p.span.json() })
    }
  }
  groups
}

///|
fn Board::stack_signature(self : Board) -> String {
  if self.root.field("setup") is Some(setup) &&
    setup.field("stackup") is Some(stack) {
    return sha(
      @utf8.encode(self.text[stack.span.start:stack.span.end].to_owned()),
    )
  }
  ""
}

///|
/// Return candidates only. Repeated terminals retain all their physical
/// occurrences and no independent evidence transfers to the other revision.
pub fn Board::compare_revision(
  self : Board,
  other : Board,
) -> Json raise InvestigationError {
  Copper::new(self).compare_copper(Copper::new(other))
}

///|
/// Compare two independently prepared revisions including the consequences
/// of changed projected copper and drill events for modeled terminal pairs.
pub fn Copper::compare_copper(
  base : Copper,
  candidate : Copper,
) -> Json raise InvestigationError {
  let self = base.board
  let other = candidate.board
  let a = self.land_groups()
  let b = other.land_groups()
  let keys : Map[String, Bool] = Map([])
  for key in a.keys() {
    keys[key] = true
  }
  for key in b.keys() {
    keys[key] = true
  }
  let mut unchanged = 0
  let mut ambiguous = 0
  let differences : Array[Json] = []
  for key in keys.keys() {
    let old = a.get(key).unwrap_or([])
    let new_rows = b.get(key).unwrap_or([])
    let status = if old.length() > 1 || new_rows.length() > 1 {
      ambiguous += 1
      "ambiguous"
    } else if old.is_empty() {
      "added"
    } else if new_rows.is_empty() {
      "removed"
    } else if property(old[0], "observation") !=
      property(new_rows[0], "observation") {
      "changed"
    } else {
      unchanged += 1
      continue
    }
    differences.push({
      "terminal": key,
      "status": status,
      "before": old,
      "after": new_rows,
    })
  }
  let old = self.project_artwork(track=true)
  let next = other.project_artwork(track=true)
  self.envelope({
    "kind": "revision",
    "candidate": other.source(),
    "same_source": self.sha256 == other.sha256,
    "unchanged_single_lands": unchanged,
    "ambiguous_terminals": ambiguous,
    "differences": differences,
    "layer_order": [copper_layers(self), copper_layers(other)],
    "stackup_text_sha256": [self.stack_signature(), other.stack_signature()],
    "comparison": plot_delta(old, next),
    "impact": revision_impact(base, candidate, old, next),
    "recheck": [
      "Continuity and DRC", "Photo registration and identities", "BOM and placements",
      "Plotted layers, drills and saved fills",
    ],
    "scope": "Terminal observations, projected artwork and affected source nets. Unsupported graphics, changed layer stacks and ambiguous owners need wider review. No evidence transfer.",
  })
}
