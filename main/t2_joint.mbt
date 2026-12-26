///|
#derive(Eq, FromJson)
struct JointBarrel {
  index : Int32
  first : Int32
  last : Int32
  top_um : Int32
  bottom_um : Int32
  ground_mm : Double
}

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
struct BundleTrial {
  name : String
  changed : Bool
  candidates : Int32
  balanced : Int32
  via_before : Int32
  via_after : Int32
  stub_before : Int32
  stub_after : Int32
  mm_before : Double
  mm_after : Double
}

///|
#derive(Eq, FromJson)
struct BundleBus {
  complete : Int32
  tuned : Int32
  trials : Int32
  family : String
  changed : Bool
}

///|
#derive(Eq, FromJson)
struct GroundWidth {
  below_200um_mm : Double
  track_sum_mohm : Double
}

///|
#derive(Eq, FromJson)
struct JointReview {
  socket : J33Review?
  ground : Array[GroundWidth]?
  corridor : NCorridor?
  sequence : Array[HSequence]?
  parent_blind : Int32?
  moves : Array[GMovement]?
  buses : Array[BundleBus]?
  parent_uncovered_mm : Double?
  groups : Array[BundleTrial]?
  profile : Json
  parent : @compiler.Metrics
  before : JointSnapshot
  after : JointSnapshot
  rules : Array[JointRule]
}

///|
fn joint_panel(
  j : JointReview,
  review : T2Review,
  design : T1Layout,
  paths : Map[String, Array[ULeg]]?,
  emit : @rabbita.Emit[T1Msg],
  readings : Array[String],
) -> Html {
  let bundle = j.groups is Some(_)
  let regional = j.moves is Some(_)
  let ordered = j.sequence is Some(_)
  let dual = j.profile is { "parent": "T2-S", .. }
  let switching = dual || j.profile is { "parent": "T2-R", .. }
  let balance = switching || j.profile is { "parent": "T2-Q", .. }
  let share = balance || j.profile is { "parent": "T2-P", .. }
  let socket = share || j.profile is { "parent": "T2-O", .. }
  let auto = socket || j.profile is { "parent": "T2-N", .. }
  let corridor = auto || j.profile is { "parent": "T2-M", .. }
  let usb = corridor || j.profile is { "parent": "T2-L", .. }
  let islands = usb || j.profile is { "parent": "T2-K", .. }
  let respace = islands || j.profile is { "parent": "T2-J", .. }
  let placed = respace || j.profile is { "parent": "T2-I", .. }
  let fan = placed || j.profile is { "parent": "T2-H", .. }
  let from = if dual {
    "S"
  } else if switching {
    "R"
  } else if balance {
    "Q"
  } else if share {
    "P"
  } else if socket {
    "O"
  } else if auto {
    "N"
  } else if corridor {
    "M"
  } else if usb {
    "L"
  } else if islands {
    "K"
  } else if respace {
    "J"
  } else if placed {
    "I"
  } else if fan {
    "H"
  } else if ordered {
    "G"
  } else if regional {
    "F"
  } else if bundle {
    "E"
  } else {
    "D"
  }
  let to = if dual {
    "T"
  } else if switching {
    "S"
  } else if balance {
    "R"
  } else if share {
    "Q"
  } else if socket {
    "P"
  } else if auto {
    "O"
  } else if corridor {
    "N"
  } else if usb {
    "M"
  } else if islands {
    "L"
  } else if respace {
    "K"
  } else if placed {
    "J"
  } else if fan {
    "I"
  } else if ordered {
    "H"
  } else if regional {
    "G"
  } else if bundle {
    "F"
  } else {
    "E"
  }
  let url = "/?source=t2-" + to.to_lower() + "&view="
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
      href=url + view + "&layer=B.Cu&ref=" + id + "&net=" + pcb_encode(net),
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
    a(escape=true, href=url + "copper&net=" + pcb_encode(n), label)
  }
  fn error(s : JointSample) {
    if s.coupled <= 0 {
      "No sample"
    } else {
      pi_round3(s.error)
    }
  }
  fn type_c(z : JointSample) {
    z.root.has_prefix("TYPEC0_") ||
    z.root.has_prefix("USB3_OTG0_") ||
    z.root == "USB2_OTG0_D" ||
    z.root == "DP_TX_AUX"
  }
  fn peak(xs : Array[JointSample]) {
    xs.fold(init=0.0, (max, z) => max.max(z.error))
  }
  fn proximity(xs : Array[JointSample]) {
    xs.fold(init=0.0, (sum, z) => sum + z.spacing)
  }
  div(
    class="t2-joint",
    [
      h3(
        if dual {
          "Rev S → T · J33 contact balance and dual-role VBUS"
        } else if switching {
          "Rev R → S · U215 switch and J33 current sharing"
        } else if balance {
          "Rev Q → R · J33 current balance and loop heating"
        } else if share {
          "Rev P → Q · R309 return and J33 current sharing"
        } else if socket {
          "Rev O → P · J33 power, return vias and SSRX1"
        } else if auto {
          "Rev N → O · Automatic bends, vias and ground widths"
        } else if corridor {
          "Rev M → N · SSRX1 coupling and ground returns"
        } else if usb {
          "Rev L → M · USB-C routing and ground returns"
        } else if islands {
          "Rev K → L · Interface synthesis and return paths"
        } else if respace {
          "Rev J → K · Through holes and return paths"
        } else if placed {
          "Rev I → J · Placement, fanout and timing"
        } else if fan {
          "Rev H → I · Connector fanout and ground returns"
        } else if ordered {
          "Rev G → H · Differential layer order and drill spans"
        } else if regional {
          "Rev F → G · Placement and channel routing"
        } else if bundle {
          "Rev E → F · Group routing and signal integrity"
        } else {
          "Rev D → E · Clock, switch nodes and differential channels"
        },
      ),
      ..if balance {
        if review.electrothermal is Some(study) && review.sharing is Some(dc) {
          rr_view(study, dc, url, emit, readings, dual~, switching~)
        } else {
          [p("Missing J33 simulation. Rebuild Rev " + to + " to retry.")]
        }
      } else if review.sharing is Some(rows) &&
        review.fanout is Some({ rx_samples: Some(rx), .. }) {
        q_view(rows, rx, design, url)
      } else if j.socket is Some(detail) &&
        review.fanout is Some({ rx_clipped_mm: Some([n, o, p]), .. }) {
        j33_view(detail, design, url, n, o, p)
      } else {
        []
      },
      ..if auto {
        [o_transfers(design, url, socket~)]
      } else {
        []
      },
      ..if j.corridor is Some(pair) {
        n_corridor(
          pair,
          url,
          dual~,
          switching~,
          balance~,
          share~,
          socket~,
          auto~,
        )
      } else {
        []
      },
      table([
        thead([
          tr([th("Geometry and model"), th("Rev " + from), th("Rev " + to)]),
        ]),
        tbody(
          [
            ..if j.ground is Some([old, b]) {
              [
                tr([
                  td([
                    a(
                      escape=true,
                      href=url + "copper&net=GND",
                      "GND below 200 µm · mm",
                    ),
                  ]),
                  td(pi_round3(old.below_200um_mm)),
                  td(pi_round3(b.below_200um_mm)),
                ]),
                row(
                  "GND · sum of track resistances · mΩ",
                  old.track_sum_mohm,
                  b.track_sum_mohm,
                ),
              ]
            } else {
              []
            },
            ..if corridor {
              let rx = "USB3_OTG0_SSRX1 + TYPEC0_RX1"
              match
                (
                  d.channels.iter().find_first(c => c.name == rx),
                  e.channels.iter().find_first(c => c.name == rx),
                ) {
                (Some(a), Some(b)) =>
                  [
                    row("RX1 · end-to-end P · mm", a.legs[0].mm, b.legs[0].mm),
                    row("RX1 · end-to-end N · mm", a.legs[1].mm, b.legs[1].mm),
                    tr([
                      td("RX1 · P/N delay difference · ps"),
                      td(delta(a)),
                      td(delta(b)),
                    ]),
                  ]
                _ => []
              }
            } else {
              []
            },
            count("MIPI records in clock bounds", d.clock_hits, e.clock_hits),
            row("X202 to C256 · mm", d.spans[2], e.spans[2]),
            row("U203 to L201 · mm", d.spans[0], e.spans[0]),
            row("U204 to L202 · mm", d.spans[1], e.spans[1]),
            row("SW length × width · mm²", d.switch_mm2, e.switch_mm2),
            ..if j.sequence is Some(paths) && j.parent_blind is Some(prev) {
              [
                count(
                  "Unequal layer sequences",
                  paths.filter(s => s.old_p != s.old_n).length(),
                  paths.filter(s => s.p != s.n).length(),
                ),
                count("Blind vias", prev, design.bores.unwrap_or([]).length()),
                count(
                  "Sections without outer samples",
                  d.samples.filter(s => s.coupled <= 0).length(),
                  e.samples.filter(s => s.coupled <= 0).length(),
                ),
              ]
            } else {
              []
            },
            count("Unequal via counts / 42", d.unequal, e.unequal),
            count("Sum of via differences", d.via_delta, e.via_delta),
            ..if placed {
              let tx = "USB3_OTG0_SSTX1 + TYPEC0_TX1"
              match
                (
                  d.channels.iter().find_first(c => c.name == tx),
                  e.channels.iter().find_first(c => c.name == tx),
                ) {
                (Some(a), Some(b)) =>
                  [
                    tr([
                      td([
                        trace(
                          "USB-C TX1 · P/N delay difference · ps", "TYPEC0_TX1_P",
                        ),
                      ]),
                      td(delta(a)),
                      td(delta(b)),
                    ]),
                  ]
                _ => []
              }
            } else {
              []
            },
            row("Worst P/N delay difference · ps", d.worst_ps, e.worst_ps),
            row("Sum of absolute differences · ps", d.sum_ps, e.sum_ps),
            count("Estimated ΔZ over 10%", d.impedance, e.impedance),
            ..if usb {
              let before = d.samples.filter(type_c)
              let after = e.samples.filter(type_c)
              [
                row(
                  "USB-C · peak estimated ΔZ · Ω",
                  peak(before),
                  peak(after),
                ),
                row(
                  "USB-C · 3W screen · mm",
                  proximity(before),
                  proximity(after),
                ),
              ]
            } else {
              []
            },
            row(
              "Sampled parallel copper · mm",
              d.samples.fold(init=0.0, (a, z) => a + z.coupled),
              e.samples.fold(init=0.0, (a, z) => a + z.coupled),
            ),
            row(
              "Near other nets · 3W screen · mm",
              d.samples.fold(init=0.0, fn(total, z) { total + z.spacing }),
              e.samples.fold(init=0.0, fn(total, z) { total + z.spacing }),
            ),
            count("Via stubs", d.stubs, e.stubs),
            ..if j.parent_uncovered_mm is Some(ground) {
              [
                row(
                  "Missing ground projection · 200 µm pitch · mm",
                  ground,
                  review.after_mm,
                ),
              ]
            } else {
              []
            },
          ],
        ),
      ]),
      ..if usb {
        let rows = []
        for z in e.samples.filter(type_c) {
          guard d.samples.iter().find_first(t => t.root == z.root) is Some(prev) else {
            continue
          }
          let net = z.root + "_N"
          rows.push(
            tr([
              td([trace(z.root, net)]),
              td([
                a(
                  escape=true,
                  href="/?source=t2-" +
                    from.to_lower() +
                    "&view=copper&net=" +
                    pcb_encode(net),
                  error(prev),
                ),
              ]),
              td(error(z)),
              td(pi_round3(prev.spacing)),
              td(pi_round3(z.spacing)),
              td(pi_round3(z.coupled)),
            ]),
          )
        }
        [
          details([
            summary("USB-C · compare individual sections"),
            p(
              "Select a section for Rev \{to} copper or its previous impedance error for Rev \{from}. This table samples whole segments at their midpoints. A short parallel overlap can miss the midpoint. Confirm impedance and crosstalk on hardware.",
            ),
            table([
              thead([
                tr([
                  th("Section"),
                  th(from + " ΔΩ"),
                  th(to + " ΔΩ"),
                  th(from + " near mm"),
                  th(to + " near mm"),
                  th(to + " sampled mm"),
                ]),
              ]),
              tbody(rows),
            ]),
          ]),
        ]
      } else {
        []
      },
      div(
        class="t2-files",
        [
          ..if usb {
            [
              trace("USB-C RX1", "USB3_OTG0_SSRX1_N"),
              trace("USB-C OTG", "TYPEC0_OTG_N"),
              trace("USB-C TX1", "USB3_OTG0_SSTX1_N"),
              trace("USB-C TX2", "TYPEC0_TX2_N"),
            ]
          } else if islands {
            [
              trace("HDMI TX0", "HDMI_TX0_P"),
              trace("HDMI D1", "HDMI_TX_D1_N"),
              trace("USB-C RX2", "USB3_OTG0_SSRX2_P"),
              trace("USB-C TX2", "TYPEC0_TX2_N"),
            ]
          } else if respace {
            [
              trace("PCIe RX", "PCIE20_1_RX_P"),
              trace("HDMI TX3", "HDMI_TX3_P"),
              trace("Ethernet", "ETH1_TRX1_N"),
              trace("DP AUX", "DP_TX_AUX_P"),
            ]
          } else if placed {
            [
              trace("TX control", "GMAC1_TXCTL"),
              trace("TX clock", "GMAC1_TXCLK"),
              trace("Host USB", "HOST0_P"),
              trace("Ethernet", "ETH1_TRX3_N"),
            ]
          } else {
            []
          },
          locate("X202", "VCC1V8_CAM", "board"),
          locate("C256", "VCC1V8_CAM", "copper"),
          locate("L201", "NetC8_1", "copper"),
          locate("L202", "NetL2_1", "copper"),
          locate("LM1", "RF_IN", "circuit"),
          locate("C209", "SOM12", "board"),
          a(
            escape=true,
            href="/?source=t2-" + from.to_lower() + "&view=compare",
            "Open Rev " + from,
          ),
        ],
      ),
      p(
        "X202 · 24 MHz, 1.8 V, pin 1 open. Confirm the SiTime configuration and startup. LM1 · 0 Ω bring-up link. Verify J6 lands and match the antenna. C209 · 1.60 mm reserved for a 1.45 mm maximum part. Check enclosure clearance.",
      ),
      ..if review.fanout is Some(result) {
        fan_view(
          result,
          url,
          placed~,
          respace~,
          islands~,
          usb~,
          dual~,
          switching~,
          balance~,
          share~,
          socket~,
          auto~,
          corridor~,
        )
      } else {
        []
      },
      ..if review.returns is Some(nets) {
        [
          h_returns(
            nets,
            url,
            fan~,
            placed~,
            respace~,
            islands~,
            usb~,
            dual~,
            switching~,
            balance~,
            share~,
            socket~,
            auto~,
            corridor~,
          ),
        ]
      } else {
        []
      },
      ..if j.moves is Some(changes) {
        g_changes(changes, design, url, j, paths)
      } else {
        []
      },
      ..if j.buses is Some(buses) {
        [
          h3("Bus routing · P3 return paths"),
          p(
            "Two separate ground drops at P3 free the DSI launch. The total includes the extra ground via. Reference projection is measured on the refilled planes.",
          ),
          div(class="t2-files", [
            a(
              escape=true,
              href=url +
                "copper&layer=F.Cu&ref=P3&pad=63&net=MIPI_DPHY_DSI_TX_D1_N",
              "P3 · D1−",
            ),
            a(
              escape=true,
              href=url + "copper&layer=F.Cu&ref=P3&net=GND",
              "P3 · ground",
            ),
            a(
              escape=true,
              href="/?source=t2-e&view=copper&layer=F.Cu&ref=P3&pad=63&net=MIPI_DPHY_DSI_TX_D1_N",
              "D1− in Rev E",
            ),
          ]),
          table([
            thead([
              tr([
                th("Bus"),
                th("Trials"),
                th("Routed"),
                th("Matched"),
                th("Bus decision"),
              ]),
            ]),
            tbody(
              buses.map(b => {
                tr([
                  td(b.family),
                  td(b.trials.to_string()),
                  td(b.complete.to_string()),
                  td(b.tuned.to_string()),
                  td(
                    if b.changed {
                      "Replaced"
                    } else {
                      "Keep for pair search"
                    },
                  ),
                ])
              }),
            ),
          ]),
          p(
            "\{review.transitions} monitored transfers · worst distance to ground \{pi_round3(review.worst_gap)} mm. The next pass optimizes individual groups on the resulting board.",
          ),
        ]
      } else {
        []
      },
      ..if review.barrels is Some([]) {
        [
          p(
            "0 differential via stubs in the routed barrel model. Check manufacturing tolerances before release.",
          ),
          t1_download("stubs.csv", "Via stub report", rev="T2-" + to),
        ]
      } else if review.barrels is Some(entries) {
        [
          details([
            summary("\{entries.length()} via stubs · open a section"),
            p(
              "Top and bottom lengths use the nominal 1.60 mm channel model. The section view uses foil centres. Ground distance is measured to the nearest GND transfer.",
            ),
            t1_download(
              "stubs.csv",
              "Via coordinates and spans",
              rev="T2-" + to,
            ),
            table([
              thead([
                tr([
                  th("Net"),
                  th("X / Y mm"),
                  th("Span"),
                  th("Top / bottom mm"),
                  th("GND mm"),
                ]),
              ]),
              tbody(
                entries.map(b => {
                  guard b.index >= 0 &&
                    b.index < design.traces.length() &&
                    design.traces[b.index].layer == "via" else {
                    return tr([td("Via unavailable")])
                  }
                  let t = design.traces[b.index]
                  tr([
                    td([
                      a(
                        escape=true,
                        href=url +
                          "copper&net=" +
                          pcb_encode(t.net) +
                          "&via=" +
                          b.index.to_string(),
                        t.net,
                      ),
                    ]),
                    td(u_mm(t.x) + " / " + u_mm(t.y)),
                    td("L\{b.first}–L\{b.last}"),
                    td(u_mm(b.top_um) + " / " + u_mm(b.bottom_um)),
                    td(pi_round3(b.ground_mm)),
                  ])
                }),
              ),
            ]),
          ]),
        ]
      } else {
        []
      },
      ..if j.groups is Some(groups) {
        let changed = groups.filter(g => g.changed)
        let trials = groups.fold(init=0, fn(n, g) { n + g.candidates })
        let rows = changed + groups.filter(g => !g.changed)
        [
          details([
            summary(
              "\{changed.length()} of \{groups.length()} groups rerouted · \{trials} alternatives",
            ),
            p(
              "One group includes both polarities, any series links and both USB orientations. Length is the sum of routed segments. Open a group to inspect the positive trace.",
            ),
            table([
              thead([
                tr([
                  th("Group"),
                  th("Decision"),
                  th("Tuned / options"),
                  th("Vias E → F"),
                  th("Stubs E → F"),
                  th("Δ mm"),
                ]),
              ]),
              tbody(
                rows.map(g => {
                  let net = g.name.split(" + ").collect()[0]
                    .to_owned()
                    .split(" · ")
                    .collect()[0].to_owned() +
                    "_P"
                  tr([
                    td([trace(g.name, net)]),
                    td(if g.changed { "Rerouted" } else { "Retained" }),
                    td("\{g.balanced} / \{g.candidates}"),
                    td("\{g.via_before} → \{g.via_after}"),
                    td("\{g.stub_before} → \{g.stub_after}"),
                    td(pi_round3(g.mm_after - g.mm_before)),
                  ])
                }),
              ),
            ]),
          ]),
        ]
      } else {
        []
      },
      details([
        summary("42 endpoint paths · vias, skew and propagation"),
        p(
          "First-order estimate with effective permittivity 3.15 outside and 4.10 inside, including used via depth. Excludes package and connector delay. Select a channel to inspect its positive leg.",
        ),
        table([
          thead([
            tr([
              th("Channel"),
              th(from + " P/N"),
              th(to + " P/N"),
              th(from + " Δps"),
              th(to + " Δps"),
              th(to + " Δmm"),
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
          "Midpoint samples on parallel legs. Shorter coverage can hide discontinuities. Validate the stack, pads and transitions with the fabricator. The last column counts the length near other nets under the 3W screen.",
        ),
        table([
          thead([
            tr([
              th("Section"),
              th("Target Ω"),
              th(from + " ΔΩ"),
              th(to + " ΔΩ"),
              th(from + " sampled mm"),
              th(to + " sampled mm"),
              th(to + " near mm"),
            ]),
          ]),
          tbody(
            e.samples.mapi((i, z) => {
              tr([
                td([trace(z.root, z.root + "_P")]),
                td(z.target.to_string()),
                td(error(d.samples[i])),
                td(error(z)),
                td(pi_round3(d.samples[i].coupled)),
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
    ],
  )
}
