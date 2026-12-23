///|
test "G compare, studio, hard links and downloads preserve the regional board" {
  let d : T1Layout = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-g/T2.json")),
  )
  let panel : RPanel = @json.from_json(
    @json.parse(@fs.read_file_to_string("public/t2-g/T2.compare.json")),
  )
  let m = t1_initial(
      "compare",
      rev="U",
      t2=true,
      synthesis=true,
      robust=true,
      joint=true,
      bundle=true,
      regional=true,
    )
    .change(OpenT1(Some(d)))
    .change(IOReport(Some(panel)))
  let emit : @rabbita.Emit[T1Msg] = @commands.Emit(_ => @rabbita.none)
  assert_eq(m.t2_letter(), "G")
  assert_eq(t1_path("T2-G"), "/t2-g/T2.")
  for view in ["compare", "power", "bom", "board", "copper", "circuit"] {
    let q = m.change(SetT1("view", view))
    assert_true(u_share_url(q).has_prefix("/?source=t2-g&view=" + view))
    let html = t1_workspace(emit, q).render_to_string()
    if ["compare", "power", "bom"].contains(view) {
      assert_true(
        html.contains("/t2-g/T2.review.zip") && !html.contains("/t2-f/T2."),
        msg=view,
      )
    }
    if view == "compare" {
      for
        term in [
          "Rev F → G", "growth budget for P/N delay mismatch", "Open Rev F", "blind vias",
          "0 paths with unequal via counts · inspect all 42", "0 differential via stubs",
          "51 of 54 sections", "F · P / N", "G · P / N", "copper&amp;net=ETH1_TRX2_N",
          "sections sampled on outer copper", "relocated parts", "42 endpoint paths",
          "13 paths with equal via counts but different layer order", "15 auxiliary nets · compare copper",
          "F · GMAC0_RESET", "G · GMAC1_RXD3", "HDMI_TX3 · 9.99%", "MIPI_DPHY_CSI2_RX_CLK · 9.99%",
          "53 expert checks", "No parallel outer-layer sample", "/t2-g/T2.stubs.csv",
          "J38", "U209", "TYPEC0_TX1", "HOLD",
        ] {
        assert_true(html.contains(term), msg=term)
      }
    }
  }
  let holes = d.bores.unwrap()
  for b in holes {
    let t = d.traces[b.index]
    assert_true(t.layer == "via" && t.net == b.net && t.x == b.x && t.y == b.y)
    assert_true(d.span(t) == (b.first - 1, b.last - 1))
    let picked = m
      .change(SetT1("view", "copper"))
      .change(SetT1("via", b.index.to_string()))
    let url = u_share_url(picked)
    assert_true(
      url.contains("source=t2-g") && url.contains("&via=" + b.index.to_string()),
    )
    let section = u_section(emit, d, picked).render_to_string()
    assert_true(
      section.contains(
        "Blind L" + b.first.to_string() + "–L" + b.last.to_string(),
      ),
    )
    assert_true(section.contains("No bore"))
    let scene = picked.u_scene().unwrap()
    assert_true(scene.bores.get(b.index) == Some((b.first - 1, b.last - 1)))
  }
  let through = d.traces
    .iter()
    .find_first(t => t.layer == "via" && t.net == "GND")
    .unwrap()
  assert_true(d.span(through) == (0, 5))
}
