///|
fn record_probe(m : PcbInspector, key : String, value : String) -> PcbInspector {
  let check = send_desk(m, Field("pp-check", key))
  let a = send_desk(check, Field("pp-lead", "0.2"))
  let b = send_desk(a, Field("pp-forward", value))
  let c = send_desk(b, Field("pp-reverse", value))
  send_desk(c, Action("pp-save"))
}

///|
test "save, edit, switch diagrams and remove a control, recomputing the H6 finding" {
  let m = pcb_initial().device_session("pp002111", "copper")
  let h = record_probe(m, "H01", "0.3")
  let k = record_probe(h, "H08", "OL")
  let book = k.desk.pp.book
  assert_eq(book.rows.length(), 2)
  assert_true(@pp.findings(book.rows)["H01"].text.contains("Prioritize"))
  let log = send_desk(k, Field("pp-log", "H01"))
  let circuit = send_desk(log, Field("desk-page", "circuit"))
  assert_eq(circuit.desk.pp.mode, "readings")
  assert_eq(circuit.desk.pp.book.current().unwrap().key(), "H01")
  assert_true(pp_case(circuit) is None && circuit.pp_visible_estimate() is None)
  let other = send_desk(circuit, Field("pp-reopen", "H08"))
  assert_eq(other.desk.pp.guide.key, "H08")
  let bad = send_desk(other, Field("pp-forward", "-1"))
  assert_true(send_desk(bad, Action("pp-save")).desk.pp.book.rows == book.rows)
  let changed = record_probe(other, "H08", "0.3")
  assert_eq(changed.desk.pp.book.rows.length(), 2)
  assert_true(
    @pp.findings(changed.desk.pp.book.rows)["H01"].text.contains(
      "common return",
    ),
  )
  let pending = send_desk(changed, Action("pp-remove"))
  assert_eq(pending.desk.pp.book.rows.length(), 2)
  let deleted = send_desk(pending, Action("pp-erase"))
  assert_eq(deleted.desk.pp.book.rows.length(), 1)
  assert_true(
    @pp.findings(deleted.desk.pp.book.rows)["H01"].next.contains("H08"),
  )
  let verified = send_desk(deleted, Field("pp-mode", "verified"))
  assert_true(
    pp_case(verified) is None && verified.pp_visible_estimate() is None,
  )
  assert_true(
    verified.desk_net() == "" &&
    verified.circuit.probe == "" &&
    !verified.loaded,
  )
  assert_eq(
    send_desk(verified, Action("pp-erase")).desk.pp.book.rows.length(),
    1,
  )
  assert_true(
    send_desk(verified, Field("desk-board", "s3")).desk.pp.book.rows.is_empty(),
  )
}

///|
test "pending notes are local to each pair and custom readings restore either way" {
  let m = pcb_initial().device_session("pp002111", "circuit")
  let start = send_desk(m, Field("pp-check", "H01"))
  let dirty = send_desk(start, Field("pp-note", "west"))
  let other = send_desk(dirty, Field("pp-a", "F3:centre"))
  let s = other.desk.pp
  let pair = s.guide.pair()
  assert_eq(s.book.form(pair).note, "")
  let edited = s.book
    .edit(pair, "pp-lead", "0.1")
    .edit(pair, "pp-forward", "OL")
    .edit(pair, "pp-reverse", "1.3")
  let saved = edited.commit(pair, "pp-save")
  let r = saved.rows[0]
  let back = saved.form({ ..pair, a: pair.b, b: pair.a, })
  assert_eq((back.forward, back.reverse), ("1.3", "OL"))
  assert_eq(saved.form(@pp.probe_pair("H01").unwrap()).note, "west")
  let restored = ProbeBook::load(@pp.reading_log(saved.rows).stringify())
  let opened = { ..s, book: restored, }.reopen(r.key())
  assert_eq(opened.guide.pair().id, "Custom")
  assert_true(opened.book.form(opened.guide.pair()) == r)
}

///|
test "JSON merge is additive and cannot import a netlist, a stale pair or different photo history" {
  let m = pcb_initial().device_session("pp002111", "circuit")
  let log = record_probe(m, "V01", "OL").desk.pp.book
  let v = log.rows[0]
  let next : @pp.Reading = { ..v, a: "H.W", b: "R.W", }
  let data = @pp.reading_log([{ ..v, forward: "0.2", }, next])
  let joined = log.merge({ "probe_readings": data, "verified_nets": ["fake"] })
  assert_eq(joined.rows.length(), 2)
  assert_eq(joined.saved("V01").unwrap().forward, "OL")
  assert_true(joined.merge(data).rows == joined.rows)
  assert_true(joined.merge({ "board": "different" }).rows == joined.rows)
  assert_true(
    joined.merge(@pp.reading_log([{ ..v, a: "U2:1", }])).rows == joined.rows,
  )
  assert_true(ProbeBook::load("bad json").warning != "")
}
