///|
/// Life-size overlay and ruler. All geometry uses the same front-view
/// datum as the carrier. No external fonts, device models or image assets.
fn template(
  parts : Array[@t1.Part],
  rev~ : String = "B",
  width~ : Int32 = @t1.WIDTH,
  height~ : Int32 = @t1.HEIGHT,
) -> String {
  let b = StringBuilder()
  fn add(s : String) {
    b.write_string(s + "\n")
  }
  add(
    (
      $|<svg xmlns="http://www.w3.org/2000/svg" width="192mm" height="160mm" viewBox="-10 -15 192 160" font-family="sans-serif">
      $|<rect x="-10" y="-15" width="192" height="160" fill="white"/>
      $|<text x="0" y="-9" font-size="3.3" font-weight="bold">T1 Compute / \{rev}     ·     Top    /    \{mm(width)} × \{mm(height)} mm</text>
      $|<text x="0" y="-4" font-size="2.2">Print at 100%    /    Check ruler first    /    Red = contact 1 or polarity    /    Dashed = SOM    /    Not for fabrication</text>
      $|<rect width="\{mm(width)}" height="\{mm(height)}" fill="none" stroke="#132a37" stroke-width=".18"/>
      $|<rect x="11.5" y="29" width="50" height="68" stroke-dasharray="1 0.5" fill="#f2faf6" stroke="#278269" stroke-width=".16"/>
      $|<g font-size="2.4" fill="#1e765e" text-anchor="middle"><text x="36.5" y="59">FET3588-C</text><text x="36.5" y="63">64 × 46 mm holes</text><text x="36.5" y="67">M2 / 1.50 mm stack</text></g>
    ),
  )
  for p in parts {
    let hole = p.footprint == "NPTH"
    let col = match p.fit {
      "DNP" => "#c4c4c4"
      "HOLD" => "#b54a1b"
      _ => "#334655"
    }
    add("<g transform=\"translate(\{pos(p.x,p.y)})\"><title>\{p.id}</title>")
    if !hole {
      add(
        "<rect x=\"-\{mm(p.w/2)}\" y=\"-\{mm(p.h/2)}\" width=\"\{mm(p.w)}\" height=\"\{mm(p.h)}\" stroke=\"\{col}\" stroke-width=\".09\" fill=\"none\"/>",
      )
    }
    for i, a in p.pads {
      let color = if (i == 0 && p.fit != "BARE" && p.id != "J3") ||
        (p.id == "J3" && a.id == "1") {
        "#ba3527"
      } else {
        "#7f959e"
      }
      if a.drill == 0 {
        add(
          "<rect x=\"\{mm(a.x-p.x-a.w/2)}\" y=\"\{mm(a.y-p.y-a.h/2)}\" width=\"\{mm(a.w)}\" height=\"\{mm(a.h)}\" fill=\"\{color}\"/>",
        )
      } else {
        add(
          "<circle cx=\"\{mm(a.x-p.x)}\" cy=\"\{mm(a.y-p.y)}\" r=\"\{mm(a.drill/2)}\" stroke=\"\{color}\" stroke-width=\".12\" fill=\"white\"/>",
        )
      }
    }
    let label = if p.w > 8000 && p.h > 20000 {
      p.id + " / USB ↑"
    } else {
      p.id
    }
    let vertical = p.h > p.w && p.w < 5000
    let size = if p.w > 8000 { 1800 } else if p.w >= 3900 { 1100 } else { 780 }
    let y = if p.footprint == "XH" ||
      p.footprint == "VH" ||
      p.footprint == "SIP3" {
      -1500
    } else if p.id == "J3" {
      -4500
    } else if hole {
      2300
    } else {
      size / 3
    }
    let rot = if vertical { -90 } else { 0 }
    add(
      "<text transform=\"rotate(\{rot})\" y=\"\{mm(y)}\" text-anchor=\"middle\" font-size=\"\{mm(size)}\" font-weight=\"bold\" fill=\"#142231\" stroke=\"white\" stroke-width=\".24\" paint-order=\"stroke\">\{label}</text></g>",
    )
  }
  add("<path d=\"M0 134H100\" stroke=\"#122631\" stroke-width=\".2\"/>")
  for i in 0..<=10 {
    add("<path d=\"M\{i*10} 132v4\" stroke=\"#122631\" stroke-width=\".15\"/>")
  }
  add(
    "<text x=\"105\" y=\"135\" font-size=\"2.4\">100 mm calibration</text></svg>",
  )
  b.to_string()
}
