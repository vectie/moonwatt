///|
#derive(Eq, FromJson)
struct SSample {
  pitch_um : Int32
  b9_mohm : Double
  b9_ma : Array[Double]
  spread_ma : Array[Double]
  ground_ma : Array[Double]
}

///|
#derive(Eq, FromJson)
struct SStudy {
  mpn : String
  theta_ja : Double
  theta_jb : Double
  hot_bound_mohm : Double
  hot_margin_k : Double
  tps2069c_2_board_only : RHeat
  thermal_120 : RHeat
  s_copper_r_switch : RHeat
  r_copper_s_switch : RHeat
  sweep : Array[SSample]
}

///|
fn ss_panel(d : SStudy, url : String) -> Html {
  fn pair(x : Array[Double]) {
    td(pi_round3(x[0]) + " → " + pi_round3(x[1]))
  }
  fn drop(x : RHeat) {
    pi_round3(x.mv.fold(init=0.0, (v, y) => v + y))
  }
  let alt = d.tps2069c_2_board_only
  let weak = d.thermal_120
  details([
    summary("B9 resistance sweep and thermal margin"),
    p(
      "1 A at 25 °C · vary only B9. All seven other contacts start at 10 mΩ. The two grids resolve the same nominal copper differently.",
    ),
    ss_graph(d.sweep),
    table([
      thead([
        tr([
          th("Grid · µm"),
          th("B9 · mΩ"),
          th("B9 · mA · R → S"),
          th("VBUS spread · mA"),
          th("GND spread · mA"),
        ]),
      ]),
      tbody(
        d.sweep.map(v => {
          tr([
            td(v.pitch_um.to_string()),
            td(pi_round3(v.b9_mohm)),
            pair(v.b9_ma),
            pair(v.spread_ma),
            pair(v.ground_ma),
          ])
        }),
      ),
    ]),
    p(
      "1 A loop drop with only the switch changed · " +
      drop(d.r_copper_s_switch) +
      " mV. With only the copper changed · " +
      drop(d.s_copper_r_switch) +
      " mV. Both are model comparisons.",
    ),
    p(
      d.mpn +
      " · θJA " +
      pi_round3(d.theta_ja) +
      " K/W · θJB " +
      pi_round3(d.theta_jb) +
      " K/W. At " +
      pi_round3(d.hot_bound_mohm) +
      " mΩ, junction margin to 125 °C is " +
      pi_round3(d.hot_margin_k) +
      " K. Raising all thermal resistances by 20% gives " +
      pi_round3(weak.ambient_c + weak.rise_k[1]) +
      " °C.",
    ),
    p(
      "TPS2069C-2 · no discharge · 121 mΩ. Its reference θJA cannot be matched with this board model. With the direct air path removed, the junction estimate is " +
      pi_round3(alt.ambient_c + alt.rise_k[1]) +
      " °C. This sensitivity case uses a different thermal boundary. Check leakage, capacitance and attach timing for the intended Type-C role.",
    ),
    div(class="t2-files", [
      a(escape=true, href=url + "copper&ref=J33&net=GND&pad=A1", "A1 return"),
      a(
        escape=true,
        href=url + "circuit&ref=P4&net=TYPEC0_PWREN&pad=4",
        "P4.4 enable",
      ),
      a(
        escape=true,
        href=url + "circuit&ref=U215&net=NetR102_1&pad=3",
        "FLT pull-up",
      ),
      a(
        escape=true,
        href="https://www.ti.com/lit/ds/symlink/tps2069e.pdf#page=6",
        "TI switch data",
      ),
    ]),
  ])
}

///|
/// Plot the solved samples on a resistance axis. The spread can first
/// decrease as the initially stronger B9 contact loses its advantage.
fn ss_graph(samples : Array[SSample], dual~ : Bool = false) -> Html {
  let ink = "var(--hint)"
  let current = "var(--action)"
  let spread = "var(--text)"
  let art : Array[@svg.Svg] = []
  for level in [0, 100, 200, 300] {
    let y = 220 - level * 3 / 5
    art.push(@svg.path(d="M56 \{y}H536", stroke="var(--border)"))
    art.push(t1_plot_label(44, y, level.to_string(), 12, ink, anchor="end"))
  }
  art.push(t1_plot_label(44, 16, "mA", 12, ink, anchor="end"))
  art.push(t1_plot_label(295, 262, "B9 contact resistance · mΩ", 13, ink))
  let points = samples.filter(v => v.pitch_um == 25)
  for i, color in [current, spread] {
    let path = StringBuilder()
    for k, v in points {
      let x = 56 +
        ((v.b9_mohm - 10) * (if dual { 12.0 } else { 16.0 })).to_int()
      let value = if i == 0 { v.b9_ma[1] } else { v.spread_ma[1] }
      let y = 220 - (value * 0.6).round().to_int()
      if i == 0 {
        art.push(t1_plot_label(x, 236, v.b9_mohm.to_int().to_string(), 12, ink))
      }
      path.write_string((if k == 0 { "M" } else { "L" }) + "\{x} \{y}")
      art.push(@svg.circle(cx=x, cy=y, r=3, fill=color))
    }
    let line = if i == 0 {
      @svg.Attrs::build()
    } else {
      @svg.Attrs::build().stroke_dasharray("6 4")
    }
    art.push(
      @svg.path(
        d=path.to_string(),
        fill="none",
        stroke=color,
        stroke_width=2,
        attrs=line,
      ),
    )
    let a = if i == 0 { 100 } else { 308 }
    art.push(
      @svg.path(d="M\{a} 16h30", stroke=color, stroke_width=2, attrs=line),
    )
    art.push(
      t1_plot_label(
        a + 40,
        16,
        if i == 0 {
          "B9 current"
        } else {
          "VBUS spread"
        },
        13,
        color,
        anchor="start",
      ),
    )
  }
  div([
    strong(if dual { "Rev T · 25 µm grid" } else { "Rev S · 25 µm grid" }),
    @svg.svg(
      view_box="0 0 570 280",
      style=["display:block", "width:100%", "max-width:690px", "margin:8px 0"],
      art,
    ),
  ])
}
