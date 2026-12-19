///|
/// Render the same micrometre contours as the copper desk. Interior layer
/// heights are illustrative. Filled planes remain in the plan view.
fn Viewport::power_paths(self : Viewport, model : V) -> Unit {
  let overlay = p(self.state, "elf_power")
  if !present(overlay) || !yes(data(model), "elfCad") {
    return
  }
  for
    (leg, probe, color) in [
      ("supply", "a", 0xffaf28),
      ("return", "b", 0x15efdc),
    ] {
    let pad = c(data(model), "padPosition", [p(overlay, probe)])
    if present(pad) {
      let marker = make("Mesh", [
        make("SphereGeometry", [v(0.026), v(14), v(10)]),
        make("MeshBasicMaterial", [
          obj({
            "color": v(color),
            "depthTest": v(false),
            "depthWrite": v(false),
          }),
        ]),
      ])
      run(p(marker, "position"), "copy", [pad])
      put(marker, "renderOrder", 9)
      add(self.selection, marker)
    }
    for region in items(p(overlay, leg)) {
      let height = match s(region, "layer") {
        "F.Cu" => 0.158
        "In1.Cu" => 0.144
        "In2.Cu" => 0.130
        _ => 0.115
      }
      // Each subpath is a closed contour, including drill holes.
      for ring in s(region, "d").split("Z") {
        if ring.is_empty() {
          continue
        }
        let xy = ring[1:].split(" ").to_array()
        let points = []
        for i = 0; i + 1 < xy.length(); i = i + 2 {
          let (x, z) = carrier_xy(
            number(v(xy[i].to_owned())) / 1000,
            number(v(xy[i + 1].to_owned())) / 1000,
          )
          points.push(c(model, "localToWorld", [vec(x, height, z)]))
        }
        let line = make("LineLoop", [
          line_geometry(points),
          make("LineBasicMaterial", [
            obj({
              "color": v(color),
              "depthTest": v(false),
              "depthWrite": v(false),
            }),
          ]),
        ])
        put(line, "renderOrder", 8)
        add(self.selection, line)
      }
    }
  }
}
