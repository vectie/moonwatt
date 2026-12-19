///|
/// The original files and the simulator stay outside this notebook. Edits
/// are scoped to a site pair even when a different view or preset is open.
#derive(Eq)
struct ProbeBook {
  rows : Array[@pp.Reading]
  drafts : Array[@pp.Reading]
  snapshot : String
  warning : String
  confirm : String
  selected : String
  back : Bool
}

///|
let pp_store_key : String = "moonwatt.pp002111.02.readings.v1"

///|
fn ProbeBook::empty() -> ProbeBook {
  {
    rows: [],
    drafts: [],
    snapshot: "",
    warning: "",
    confirm: "",
    selected: "",
    back: false,
  }
}

///|
fn ProbeBook::load(raw : String) -> ProbeBook {
  let empty = ProbeBook::empty()
  if raw == "" {
    return empty
  }
  guard @pp.restore_readings(pj(raw)) is Some(rows) else {
    return {
      ..empty,
      warning: "Unreadable local log. It will be preserved. Export new readings before leaving.",
    }
  }
  { ..empty, rows, snapshot: raw, }
}

///|
fn ProbeBook::saved(self : ProbeBook, key : String) -> @pp.Reading? {
  for r in self.rows {
    if r.key() == key {
      return Some(r)
    }
  }
  None
}

///|
fn ProbeBook::current(self : ProbeBook) -> @pp.Reading? {
  match self.saved(self.selected) {
    None => self.rows.get(0)
    entry => entry
  }
}

///|
fn ProbeBook::form(self : ProbeBook, p : @pp.ProbePair) -> @pp.Reading {
  let blank : @pp.Reading = {
    a: p.a,
    b: p.b,
    lead: self.rows.get(0).map(r => r.lead).unwrap_or(""),
    forward: "",
    reverse: "",
    margin: self.rows.get(0).map(r => r.margin).unwrap_or("0.5"),
    note: "",
  }
  let key = blank.key()
  for r in self.drafts {
    if r.key() == key {
      return r.orient(p.a)
    }
  }
  self.saved(key).unwrap_or(blank).orient(p.a)
}

///|
fn ProbeBook::edit(
  self : ProbeBook,
  p : @pp.ProbePair,
  field : String,
  value : String,
) -> ProbeBook {
  let r = self.form(p)
  let next = match field {
    "pp-lead" => { ..r, lead: value, }
    "pp-forward" => { ..r, forward: value, }
    "pp-reverse" => { ..r, reverse: value, }
    "pp-margin" => { ..r, margin: value, }
    "pp-note" => { ..r, note: value, }
    _ => return self
  }
  {
    ..self,
    drafts: [next, ..self.drafts.filter(d => d.key() != r.key())],
    confirm: "",
  }
}

///|
fn ProbeBook::commit(
  self : ProbeBook,
  p : @pp.ProbePair,
  action : String,
) -> ProbeBook {
  let r = self.form(p)
  let key = r.key()
  let drafts = self.drafts.filter(t => t.key() != key)
  match action {
    "pp-discard" => { ..self, drafts, confirm: "", }
    "pp-remove" if self.saved(key) is Some(_) => { ..self, confirm: key, }
    "pp-erase" if self.confirm == key => {
      let rows = self.rows.filter(t => t.key() != key)
      { ..self, rows, drafts, selected: "", confirm: "", warning: "", }
    }
    "pp-save" if r.problem() == "" => {
      let rows = [r, ..self.rows.filter(t => t.key() != key)]
      {
        ..self,
        rows,
        drafts,
        warning: "",
        selected: key,
        confirm: "",
        back: @pp.probe_site(r.a).unwrap().back,
      }
    }
    _ => { ..self, confirm: "", }
  }
}

///|
/// A JSON import contains observations only. Merging never replaces an
/// existing local reading, a pending edit or any reference data.
fn ProbeBook::merge(self : ProbeBook, raw : Json) -> ProbeBook {
  let data = if raw is { "probe_readings": v, .. } { v } else { raw }
  guard @pp.restore_readings(data) is Some(rows) else {
    return {
      ..self,
      warning: "Choose a valid PP002111.02 reading log or reference JSON. Nothing imported.",
    }
  }
  let incoming = rows.filter(r => {
    self.saved(r.key()) is None && !self.drafts.any(d => d.key() == r.key())
  })
  let skipped = rows.length() - incoming.length()
  {
    ..self,
    rows: [..incoming, ..self.rows],
    confirm: "",
    selected: "",
    warning: "Imported pairs · \{incoming.length()} new, \{skipped} kept locally.",
  }
}

///|
fn ProbeBook::persist(self : ProbeBook, prior : ProbeBook) -> ProbeBook {
  if self.rows == prior.rows {
    if prior.warning != "" &&
      self.warning == "" &&
      prior.snapshot != @pp.reading_log(self.rows).stringify() {
      return { ..self, warning: prior.warning, }
    }
    return self
  }
  if storage_read(pp_store_key) != self.snapshot {
    return {
      ..self,
      warning: "Local log differs. Changes are in this tab only. Export before reloading.",
    }
  }
  let raw = @pp.reading_log(self.rows).stringify()
  if !storage_write(pp_store_key, raw) {
    return {
      ..self,
      warning: "Storage unavailable. Changes are in this tab only. Export before leaving.",
    }
  }
  {
    ..self,
    snapshot: raw,
    warning: if self.warning.has_prefix("Imported ") {
      self.warning
    } else {
      ""
    },
  }
}

///|
fn ReferenceDisplay::journal(
  s : ReferenceDisplay,
  key : String,
) -> ReferenceDisplay {
  let r = match s.book.saved(key) {
    None => s.book.current()
    entry => entry
  }
  let book = if r is Some(row) {
    {
      ..s.book,
      selected: row.key(),
      back: @pp.probe_site(row.a).unwrap().back,
      confirm: "",
    }
  } else {
    s.book
  }
  { ..s, mode: "readings", book, }
}

///|
fn ReferenceDisplay::reopen(
  s : ReferenceDisplay,
  key : String,
) -> ReferenceDisplay {
  guard s.book.saved(key) is Some(r) else { return s }
  let guide = if @pp.probe_pair(key) is Some(_) {
    { ..s.guide, key, a: "", b: "", }
  } else {
    { ..s.guide, a: r.a, b: r.b, }
  }
  { ..s, mode: "probe", guide, book: { ..s.book, confirm: "", }, }
}
