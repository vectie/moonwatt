///|
/// Search reference/value/footprint and net names; matching is case sensitive.
pub fn Board::search(
  self : Board,
  term : String,
  offset~ : Int32 = 0,
  limit~ : Int32 = 50,
) -> Json raise InvestigationError {
  check_page(offset, limit)
  if term.is_empty() {
    raise Invalid("Search term must not be empty")
  }
  let records : Array[Json] = []
  for fp in self.footprints {
    if refdes(fp).contains(term) ||
      value(fp).contains(term) ||
      fp.word(1).contains(term) {
      records.push({
        "kind": "component",
        "reference": refdes(fp),
        "value": value(fp),
        "footprint": fp.word(1),
        "evidence": fp.span.json(),
      })
    }
  }
  for name in self.all_nets() {
    if name.contains(term) {
      records.push({ "kind": "net", "name": name })
    }
  }
  let page = []
  for i in offset..<records.length().min(offset + limit) {
    page.push(records[i])
  }
  self.envelope({
    "kind": "search",
    "term": term,
    "total": records.length(),
    "offset": offset,
    "next_offset": nullable(next_offset(offset, limit, records.length())),
    "records": page,
  })
}

///|
/// Return declared pad membership and routed copper evidence for an exact net.
/// Copper records include original fields, never an invented straight-line wire.
/// `pads` and `copper` use independent pagination with the same offset/limit.
pub fn Board::net(
  self : Board,
  name : String,
  offset~ : Int32 = 0,
  limit~ : Int32 = 50,
) -> Json raise InvestigationError {
  check_page(offset, limit)
  if name.is_empty() || !self.all_nets().contains(name) {
    raise Invalid("Unknown named net: \{name}")
  }
  let pads : Array[(Node, Node)] = []
  for fp in self.footprints {
    for p in fp.fields("pad") {
      if self.net_name(p) == Some(name) {
        pads.push((fp, p))
      }
    }
  }
  let copper = self.copper.filter(pair => self.net_name(pair.0) == Some(name))
  let pad_page : Array[Json] = []
  for i in offset..<pads.length().min(offset + limit) {
    let (fp, p) = pads[i]
    pad_page.push({ "reference": refdes(fp), "pad": self.pad_json(fp, p) })
  }
  let copper_page : Array[Json] = []
  for i in offset..<copper.length().min(offset + limit) {
    let (n, fp) = copper[i]
    copper_page.push({
      "kind": n.tag(),
      "uuid": n.value("uuid"),
      "evidence": n.span.json(),
      "coordinate_frame": if fp is Some(_) {
        "footprint-local"
      } else {
        "board"
      },
      "parent_reference": nullable(fp.map(refdes)),
      "source_fields": n.json(),
    })
  }
  let counts : Map[String, Int32] = Map([])
  for (n, _) in copper {
    counts[n.tag()] = counts.get(n.tag()).unwrap_or(0) + 1
  }
  self.envelope({
    "kind": "net",
    "name": name,
    "basis": "declared_in_source",
    "physical_continuity": "not_evaluated",
    "total_pads": pads.length(),
    "copper_counts": counts,
    "total_copper_items": copper.length(),
    "offset": offset,
    "pads": pad_page,
    "copper": copper_page,
    "next_pad_offset": nullable(next_offset(offset, limit, pads.length())),
    "next_copper_offset": nullable(next_offset(offset, limit, copper.length())),
  })
}

///|
/// Retrieve at most 16 Ki UTF-16 code units from the unmodified source.
/// Offsets are those returned by evidence spans, including any UTF-8 BOM.
pub fn Board::evidence(
  self : Board,
  start : Int32,
  end : Int32,
) -> Json raise InvestigationError {
  if start < 0 || end < start || end > self.text.length() || end - start > 16384 {
    raise Invalid(
      "Evidence requires an in-range half-open span of at most 16384 UTF-16 code units",
    )
  }
  for boundary in [start, end] {
    if boundary > 0 && boundary < self.text.length() {
      let before = self.text[boundary - 1].to_int()
      let after = self.text[boundary].to_int()
      if before >= 0xd800 &&
        before <= 0xdbff &&
        after >= 0xdc00 &&
        after <= 0xdfff {
        raise Invalid(
          "Evidence boundary splits a UTF-16 surrogate pair; move it by one code unit",
        )
      }
    }
  }
  self.envelope({
    "kind": "evidence",
    "start_utf16": start,
    "end_utf16_exclusive": end,
    "text": self.text[start:end].to_owned(),
  })
}
