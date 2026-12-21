///|
let t1_return_ink = "#6dffcf"

///|
fn t1_signal_returns(m : T1Desk) -> Bool {
  (m.rev == "S" || m.rev == "T" || m.rev == "U") &&
  m.io is Some(report) &&
  report.rows.any(row => row.section == "Returns" && row.net == m.net)
}

///|
fn t1_return_sites(m : T1Desk, d : T1Layout) -> Array[@opt.Transfer] {
  if m.view == "layout" &&
    m.net == "FP10" &&
    ["H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"].contains(
      m.rev,
    ) {
    return @opt.core_returns(d.parts, d.traces).map(row => row.ground) catch {
      _ => []
    }
  }
  if m.view != "layout" ||
    ![
      "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
      "U",
    ].contains(m.rev) ||
    (!@opt.local_returns().contains(m.net) && !t1_signal_returns(m)) {
    return []
  }
  @opt.transfers(d.parts, d.traces, m.net) catch {
    _ => []
  }
}

///|
#derive(Eq, FromJson)
struct T1Returns {
  returns_f : Array[@opt.LocalReturn]
  returns_g : Array[@opt.LocalReturn]
}

///|
fn t1_return_report(packet : Json) -> T1Returns raise {
  let value : T1Returns = @json.from_json(packet)
  for rows in [value.returns_f, value.returns_g] {
    guard rows.map(r => r.net) == @opt.local_returns() &&
      rows.all(r => {
        r.changes.length() == (if r.net.has_prefix("IMU") { 1 } else { 2 })
      }) else {
      fail("Incomplete transfer report")
    }
  }
  value
}

///|
fn t1_previous(rev : String) -> String {
  match rev {
    "U" => "T"
    "T" => "S"
    "S" => "R"
    "R" => "Q"
    "Q" => "P"
    "P" => "O"
    "O" => "N"
    "N" => "M"
    "M" => "L"
    "L" => "K"
    "K" => "J"
    "J" => "I"
    "I" => "H"
    "H" => "G"
    "G" => "F"
    "F" => "E"
    _ => "D"
  }
}

///|
fn t1_g_heading(change : T1Change, f : @opt.Metrics, g : @opt.Metrics) -> Html {
  let saving = comparison_number((1.0 - g.power / f.power) * 100)
  let holes = change.before.drills.through_smd - change.after.drills.through_smd
  div(class="t1-compare-title", [
    h2("Rev G · \{saving}% shorter supply traces"),
    code("\{f.vias-g.vias} fewer vias · \{holes} fewer holes in pads vs F"),
  ])
}

///|
fn t1_return_summary(rows : T1Returns) -> Html {
  fn peak(data : Array[@opt.LocalReturn], imu : Bool) -> Double {
    let mut worst = 0.0
    for row in data {
      if row.net.has_prefix("IMU") == imu {
        for site in row.changes {
          worst = worst.max(site.mm)
        }
      }
    }
    worst
  }
  fn distance(imu : Bool) -> String {
    comparison_number(peak(rows.returns_f, imu)) +
    " → " +
    comparison_number(peak(rows.returns_g, imu)) +
    " mm"
  }
  p(
    "Farthest return via · IMU " +
    distance(true) +
    " · MCU pair " +
    distance(false),
  )
}

///|
fn t1_g_results(
  emit : @rabbita.Emit[T1Msg],
  m : T1Desk,
  rows : T1Returns,
  f : T1Layout,
  g : T1Layout,
) -> Html {
  fn point(x : Int32, y : Int32) -> String {
    comparison_number(x.to_double() / 1000) +
    ", " +
    comparison_number(y.to_double() / 1000)
  }
  fn net(name : String) -> Html {
    t1_switch(emit, "net", name, name, m.net == name)
  }
  fn total(b : T1Layout, n : String) -> Double {
    b.traces.fold(init=0.0, fn(sum, t) {
      if t.layer != "via" &&
        (if n == "Supply" {
          t.net != "GND" && !@opt.is_signal(t.net)
        } else {
          t.net == n
        }) {
        sum + @opt.length(t)
      } else {
        sum
      }
    })
  }
  let sites = []
  for i, row in rows.returns_g {
    for j, site in row.changes {
      let old = rows.returns_f[i].changes[j]
      sites.push(
        tr([
          td([net(row.net)]),
          td(point(site.x, site.y)),
          td(point(site.gx, site.gy)),
          td(comparison_number(old.mm) + " → " + comparison_number(site.mm)),
        ]),
      )
    }
  }
  div(class="t1-g-review", [
    table(class="t1-g-summary", [
      thead([
        tr([
          th("Outer traces"),
          th("F mm"),
          th("G mm"),
          th("Change mm"),
          th("Vias F → G"),
        ]),
      ]),
      tbody(
        ["Supply", "VIO", "LOGIC33", "HOST33", "GND"].map(n => {
          let a = total(f, n)
          let b = total(g, n)
          fn drops(d : T1Layout) -> String {
            d.traces
            .filter(t => {
              t.layer == "via" && !@opt.is_signal(t.net) && t.net != "GND"
            })
            .length()
            .to_string()
          }
          tr([
            if n == "Supply" {
              td([strong("All supplies")])
            } else {
              td([net(n)])
            },
            td(comparison_number(a)),
            td(comparison_number(b)),
            td((if b > a { "+" } else { "" }) + comparison_number(b - a)),
            td(
              if n == "Supply" {
                drops(f) + " → " + drops(g)
              } else {
                t1_via_delta(f, g, n)
              },
            ),
          ])
        }),
      ),
    ]),
    t1_return_summary(rows),
    details([
      summary("Inspect 8 signal and ground via pairs"),
      p(
        "Front datum · mm from the upper left. Select a net, then Inspect G to locate its nearest ground via. Dashed lines show distance only.",
      ),
      table(class="t1-sites", [
        thead([
          tr([th("Net"), th("Signal X, Y"), th("GND X, Y"), th("F → G mm")]),
        ]),
        tbody(sites),
      ]),
      button(
        on_click=emit(SetT1("view", "layout")),
        "Open selected net in layout",
      ),
      p(
        "Local gap check · ≤25 µm sampling on In1 and In6. Outside counts the gap beyond this signal’s own via and connector clearances. Via distance and missing copper measure different things.",
      ),
      table(class="t1-sites", [
        thead([
          tr([th("Link"), th("F gap mm"), th("G gap mm"), th("G outside mm")]),
        ]),
        tbody(
          rows.returns_g.mapi((i, r) => {
            tr([
              td(r.net),
              td(comparison_number(rows.returns_f[i].gap_mm)),
              td(comparison_number(r.gap_mm)),
              td(comparison_number(r.outside_mm)),
            ])
          }),
        ),
      ]),
      p(
        "MOSI moves off its land. Its extra rear segment crosses its own clearance. BA loses a redundant 0.4 mm segment inside U21. Board-wide tables below use the historical ≤0.2 mm sampling interval.",
      ),
    ]),
  ])
}
