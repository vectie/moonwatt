///|
/// Render the same micrometre contours as the copper desk. Interior layer
/// heights are illustrative. Filled planes remain in the plan view.
fn Viewport::power_paths(self : Viewport, model : V) -> Unit {
  let overlay = p(self.state, "elf_power")
  if present(overlay) &&
    yes(overlay, "catalog") &&
    yes(data(model), "padPosition") {
    self.catalog_probes(model, overlay)
    return
  }
  if !present(overlay) || !yes(data(model), "elfCad") {
    return
  }
  fn spot(position : V, color : Int32, size : Double) {
    if !present(position) {
      return
    }
    let marker = make("Mesh", [
      make("SphereGeometry", [v(size), v(12), v(8)]),
      make("MeshBasicMaterial", [
        obj({ "color": v(color), "depthTest": v(false), "depthWrite": v(false) }),
      ]),
    ])
    run(p(marker, "position"), "copy", [position])
    put(marker, "renderOrder", 9)
    add(self.selection, marker)
  }
  for pad in strings(overlay, "local") {
    spot(c(data(model), "padPosition", [v(pad)]), 0xffed99, 0.021)
  }
  // Projected gaps live on the reference plane. They are not breaks in
  // the power conductor or a suggested jumper between layers.
  for gap in items(p(overlay, "gaps")) {
    let (x, z) = carrier_xy(
      (n(gap, "x") + n(gap, "u")) / 2,
      (n(gap, "y") + n(gap, "v")) / 2,
    )
    spot(c(model, "localToWorld", [vec(x, 0.144, z)]), 0xff5899, 0.016)
  }
  for barrel in items(p(overlay, "barrels")) {
    let (x, z) = carrier_xy(n(barrel, "x"), n(barrel, "y"))
    spot(c(model, "localToWorld", [vec(x, 0.144, z)]), 0x7aaaff, 0.019)
  }
  for
    (leg, probe, color) in [
      ("supply", "a", 0xffaf28),
      ("return", "b", 0x15efdc),
    ] {
    let pad = c(data(model), "padPosition", [p(overlay, probe)])
    spot(pad, color, 0.026)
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

///|
/// Only display endpoints. Neither catalog contains track coordinates.
fn Viewport::catalog_probes(self : Viewport, model : V, overlay : V) -> Unit {
  let info = data(model)
  fn dot(key : String, color : Int32, size : Double) {
    if !key.contains(":") {
      let component = p(p(info, "components"), key)
      if present(component) {
        self.outline(component, color)
      }
      return
    }
    let pad = c(info, "padPosition", [v(key)])
    guard present(pad) else { return }
    let marker = make("Mesh", [
      make("SphereGeometry", [v(size), v(12), v(8)]),
      make("MeshBasicMaterial", [
        obj({ "color": v(color), "depthTest": v(false), "depthWrite": v(false) }),
      ]),
    ])
    run(p(marker, "position"), "copy", [pad])
    put(marker, "renderOrder", if size >= 0.013 { 10 } else { 9 })
    add(self.selection, marker)
  }
  for cap in strings(overlay, "caps") {
    dot(cap, 0xf0c461, 0.008)
  }
  for
    (key, color) in [
      ("source", 0xffaf28),
      ("ground", 0x15efdc),
      ("a", 0xffaf28),
      ("b", 0x15efdc),
    ] {
    if s(overlay, key) != "" {
      dot(s(overlay, key), color, if key.length() == 1 { 0.013 } else { 0.010 })
    }
  }
}
