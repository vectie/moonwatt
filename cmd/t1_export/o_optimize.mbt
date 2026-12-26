///|
fn o_optimize(base : Geometry) -> Geometry raise {
  let records = @json.parse(
    @fs.read_file_to_string("public/t2-n/T2.compare.json"),
  )
  guard records
    is { "review": { "fanout": { "recovery": Array(rows), .. }, .. }, .. } else {
    fail("Missing N recovery targets")
  }
  let mut h = base
  for item in rows {
    guard item
      is {
        "net": String(n),
        "target10": Number(x, ..),
        "target20": Number(y, ..),
        "polygon_base": Number(z, ..),
        "met": false,
        ..
      } else {
      continue
    }
    h = o_returns(h, n, (x, y, z))
  }
  h = o_rx(h)
  // Widen the outer returns in place. All power traces, holes, pins and
  // inner planes stay fixed. Do not consume mechanical drill clearance.
  let out = h.traces.copy()
  for i, t in out {
    if t.net != "GND" ||
      t.width >= 200 ||
      (t.layer != "F.Cu" && t.layer != "B.Cu") {
      continue
    }
    let region = f_local(h, [t])
    for width in [250, 220, 200] {
      let q = { ..t, width, }
      if e_clear(region, q) &&
        !region.parts.any(p => {
          p.pads.any(a => {
            a.drill > 0 &&
            a.net == "" &&
            to_segment(q, a.x, a.y) < (a.drill + width + 406).to_double() / 2
          })
        }) {
        out[i] = q
        break
      }
    }
  }
  let result = { ..h, traces: out, }
  guard power_trace(result, "GND")
    is { "below_200um_mm": Number(a, ..), "track_sum_mohm": Number(r, ..), .. } &&
    power_trace(i_baseline("public/t2-m/T2."), "GND")
    is { "below_200um_mm": Number(b, ..), "track_sum_mohm": Number(s, ..), .. } &&
    a < b &&
    r < s else {
    fail("Ground width or resistance regression vs M")
  }
  result
}
