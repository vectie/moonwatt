///|
#derive(Eq, FromJson)
struct JointLeg {
  vias : Int32
  mm : Double
  ps : Double
}

///|
#derive(Eq, FromJson)
struct JointChannel {
  name : String
  legs : Array[JointLeg]
}

///|
#derive(Eq, FromJson)
struct JointSample {
  root : String
  target : Int32
  coupled : Double
  error : Double
  spacing : Double
}

///|
#derive(Eq, FromJson)
struct JointSnapshot {
  spans : Array[Double]
  clock_hits : Int32
  switch_mm2 : Double
  channels : Array[JointChannel]
  unequal : Int32
  via_delta : Int32
  sum_ps : Double
  worst_ps : Double
  stubs : Int32
  impedance : Int32
  samples : Array[JointSample]
}

///|
#derive(Eq, FromJson)
struct JointRule {
  id : Int32
  topic : String
  mode : String
  object : String
  next : String
}

///|
#derive(Eq, FromJson)
struct JointReview {
  profile : Json
  parent : @compiler.Metrics
  before : JointSnapshot
  after : JointSnapshot
  rules : Array[JointRule]
}

///|
fn joint_panel(j : JointReview) -> Html {
  let d = j.before
  let e = j.after
  fn row(name : String, a : Double, b : Double) {
    tr([td(name), td(pi_round3(a)), td([strong(pi_round3(b))])])
  }
  fn count(name : String, a : Int32, b : Int32) {
    tr([td(name), td(a.to_string()), td([strong(b.to_string())])])
  }
  fn locate(id : String, net : String, view : String) {
    a(
      escape=true,
      href="/?source=t2-e&view=" +
        view +
        "&layer=B.Cu&ref=" +
        id +
        "&net=" +
        pcb_encode(net),
      id,
    )
  }
  fn vias(c : JointChannel) {
    c.legs[0].vias.to_string() + " / " + c.legs[1].vias.to_string()
  }
  fn delta(c : JointChannel) {
    pi_round3((c.legs[0].ps - c.legs[1].ps).abs())
  }
  fn trace(label : String, n : String) {
    a(escape=true, href="/?source=t2-e&view=copper&net=" + pcb_encode(n), label)
  }
  fn error(s : JointSample) {
    if s.coupled <= 0 {
      "No sample"
    } else {
      pi_round3(s.error)
    }
  }
  div(class="t2-joint", [
    h3("Rev D → E · Clock, switch nodes and differential channels"),
    table([
      thead([tr([th("Geometry and model"), th("Rev D"), th("Rev E")])]),
      tbody([
        count("MIPI records in clock bounds", d.clock_hits, e.clock_hits),
        row("X202 to C256 · mm", d.spans[2], e.spans[2]),
        row("U203 to L201 · mm", d.spans[0], e.spans[0]),
        row("U204 to L202 · mm", d.spans[1], e.spans[1]),
        row("SW length × width · mm²", d.switch_mm2, e.switch_mm2),
        count("Unequal via counts / 42", d.unequal, e.unequal),
        count("Sum of via differences", d.via_delta, e.via_delta),
        row("Worst P/N delay difference · ps", d.worst_ps, e.worst_ps),
        row("Sum of absolute differences · ps", d.sum_ps, e.sum_ps),
        count("Estimated ΔZ over 10%", d.impedance, e.impedance),
        row(
          "Near other nets · 3W screen · mm",
          d.samples.fold(init=0.0, fn(total, z) { total + z.spacing }),
          e.samples.fold(init=0.0, fn(total, z) { total + z.spacing }),
        ),
        count("Via stubs", d.stubs, e.stubs),
      ]),
    ]),
    div(class="t2-files", [
      locate("X202", "VCC1V8_CAM", "board"),
      locate("C256", "VCC1V8_CAM", "copper"),
      locate("L201", "NetC8_1", "copper"),
      locate("L202", "NetL2_1", "copper"),
      locate("LM1", "RF_IN", "circuit"),
      locate("C209", "SOM12", "board"),
      a(escape=true, href="/?source=t2-d&view=compare", "Open Rev D"),
    ]),
    p(
      "X202 · 24 MHz, 1.8 V, pin 1 open. Confirm the SiTime configuration and startup. LM1 · 0 Ω bring-up link. Verify J6 lands and match the antenna. C209 · 1.60 mm reserved for a 1.45 mm maximum part. Check enclosure clearance.",
    ),
    details([
      summary("42 endpoint paths · vias, skew and propagation"),
      p(
        "First-order estimate with effective permittivity 3.15 outside and 4.10 inside, including used via depth. Excludes package and connector delay. Select a channel to inspect its positive leg.",
      ),
      table([
        thead([
          tr([
            th("Channel"),
            th("D P/N"),
            th("E P/N"),
            th("D Δps"),
            th("E Δps"),
            th("E Δmm"),
          ]),
        ]),
        tbody(
          e.channels.mapi((i, c) => {
            let prev = d.channels[i]
            let net = c.name.split(" + ").collect()[0]
              .to_owned()
              .split(" · ")
              .collect()[0].to_owned() +
              "_P"
            tr([
              td([trace(c.name, net)]),
              td(vias(prev)),
              td(vias(c)),
              td(delta(prev)),
              td(delta(c)),
              td(pi_round3((c.legs[0].mm - c.legs[1].mm).abs())),
            ])
          }),
        ),
      ]),
    ]),
    details([
      summary("Outer copper · impedance and neighbouring traces"),
      p(
        "Midpoint samples on parallel legs. Validate the stack, pads and transitions with the fabricator. The last column counts the length near other nets under the 3W screen.",
      ),
      table([
        thead([
          tr([
            th("Section"),
            th("Target Ω"),
            th("D ΔΩ"),
            th("E ΔΩ"),
            th("E sampled mm"),
            th("E near mm"),
          ]),
        ]),
        tbody(
          e.samples.mapi((i, z) => {
            tr([
              td([trace(z.root, z.root + "_P")]),
              td(z.target.to_string()),
              td(error(d.samples[i])),
              td(error(z)),
              td(pi_round3(z.coupled)),
              td(pi_round3(z.spacing)),
            ])
          }),
        ),
      ]),
    ]),
    details(class="joint-cases", [
      summary(
        "53 expert checks · compiler decisions and evidence still needed",
      ),
      p(
        "Search and gate checks affect the candidate. Screens guide review. Bench tests and quotes are pending. Off-board topics fall outside the carrier.",
      ),
      table([
        thead([tr([th("Case"), th("Use"), th("Scope"), th("Verification")])]),
        tbody(
          j.rules.map(r => {
            tr([
              td([
                a(
                  escape=true,
                  href="/review.html#wl-" + r.id.to_string(),
                  r.id.to_string() + " " + r.topic,
                ),
              ]),
              td(r.mode),
              td(r.object),
              td(r.next),
            ])
          }),
        ),
      ]),
    ]),
  ])
}
