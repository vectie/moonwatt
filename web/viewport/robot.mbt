///|
fn robot_model(id : String) -> V {
  let root = blank("Group")
  let layers = parts(root)
  let limbs = []
  fn layer(i : Int32) -> V {
    layers[i]
  }
  if id == "go2" {
    block(
      layer(0),
      2.7,
      0.8,
      1.15,
      0,
      1.7,
      0,
      material(0xc4bba0, metalness=0.35),
    )
    block(layer(1), 1.1, 0.13, 0.85, -0.25, 2.17, 0, dark)
    for i in 0..<4 {
      let leg = layer(if i < 2 { 2 } else { 3 })
      let pivot = group(leg)
      place(
        pivot,
        if i % 2 == 1 {
          1.0
        } else {
          -1.0
        },
        1.65,
        if i < 2 {
          -0.55
        } else {
          0.55
        },
      )
      limbs.push(pivot)
      post(pivot, 0.23, 0.34, 0, 0, 0, dark)
      block(pivot, 0.2, 0.7, 0.23, 0, -0.4, 0, body_mat)
      block(pivot, 0.16, 0.65, 0.17, 0.15, -1, 0, dark)
      post(pivot, 0.14, 0.18, 0.16, -1.37, 0, dark)
    }
    post(layer(4), 0.23, 0.2, 1.1, 1.9, 0.25, accent)
    post(layer(5), 0.28, 0.28, 0.92, 2.35, 0, dark)
    block(layer(6), 0.8, 0.08, 0.55, -0.5, 2.28, 0, accent)
    block(layer(7), 0.45, 0.08, 0.24, -1.1, 0.17, 0.55, dark)
  } else if id == "vector" {
    block(layer(0), 2.15, 0.65, 1.45, 0, 0.55, 0, body_mat)
    block(layer(1), 1.1, 0.12, 0.9, 0, 0.95, 0, accent)
    let tracks = layer(2)
    for z in [-0.88, 0.88] {
      block(tracks, 2.4, 0.6, 0.35, 0, 0.4, z, dark, radius=0.14)
    }
    block(layer(3), 0.2, 1, 1.3, -1.1, 0.8, 0, dark)
    block(layer(4), 1.5, 1, 1.3, 0.35, 1.5, 0, body_mat, radius=0.15)
    block(layer(5), 0.08, 0.65, 0.95, -0.45, 1.55, 0, dark)
    let camera = layer(6)
    for z in [-0.25, 0.25] {
      block(camera, 0.02, 0.2, 0.15, -0.5, 1.6, z, material(0x4cf7de))
    }
    block(layer(7), 0.7, 0.05, 0.45, 0.2, 2.05, 0, metal)
  } else if id == "stretch" {
    block(layer(0), 2.5, 0.55, 2.1, 0, 0.4, 0, material(0xe4c336))
    block(layer(1), 1.2, 0.15, 1, 0, 0.8, 0, dark)
    block(layer(2), 0.4, 2.6, 0.4, 0.35, 2, 0, body_mat)
    let arm = layer(3)
    block(arm, 1.7, 0.25, 0.32, -0.42, 3.25, 0, body_mat)
    block(arm, 0.25, 1.25, 0.32, -1.1, 2.75, 0, body_mat)
    limbs.push(arm)
    post(layer(4), 0.22, 0.3, -1.1, 2, 0, dark)
    block(layer(5), 0.75, 0.12, 0.75, -1.1, 1.75, 0, material(0x303944))
    block(layer(6), 0.5, 0.3, 0.3, 0.35, 3.5, 0, dark)
    block(layer(7), 0.7, 0.4, 0.6, 0.35, 1, 0, dark)
  } else {
    let micro = id == "microduck"
    let shell = material(
      if id == "neo" {
        0xa69a8c
      } else if id.has_prefix("atlas") {
        0x575c60
      } else if micro {
        0xf2c75b
      } else {
        0xe6e9eb
      },
      metalness=0.32,
    )
    block(layer(0), 1.15, 0.45, 0.65, 0, 1.85, 0, dark, radius=0.12)
    block(layer(1), 0.65, 0.48, 0.2, 0, 2.35, 0.45, accent)
    for i in 0..<2 {
      let leg = layer(i + 2)
      let pivot = group(leg)
      place(pivot, if i == 1 { 0.35 } else { -0.35 }, 1.7, 0)
      limbs.push(pivot)
      post(pivot, 0.21, 0.32, 0, 0, 0, metal)
      block(pivot, 0.36, 0.65, 0.37, 0, -0.4, 0, shell, radius=0.1)
      post(pivot, 0.18, 0.38, 0, -0.78, 0, dark)
      block(pivot, 0.3, 0.65, 0.3, 0, -1.12, 0, shell, radius=0.09)
      block(pivot, 0.43, 0.19, 0.75, 0, -1.52, -0.13, dark, radius=0.08)
    }
    let torso = layer(4)
    block(torso, 1.25, 0.9, 0.65, 0, 2.55, 0, shell, radius=0.18)
    block(torso, 0.77, 0.38, 0.06, 0, 2.7, -0.36, dark, radius=0.09)
    caption(
      torso,
      if micro {
        "MICRODUCK"
      } else {
        id.to_upper()
      },
      0,
      2.58,
      -0.4,
      0.28,
      color="#c3d1e5",
      horizontal=false,
    )
    for i in 0..<2 {
      let arm = layer(i + 5)
      let pivot = group(arm)
      place(pivot, if i == 1 { 0.82 } else { -0.82 }, 2.85, 0)
      limbs.push(pivot)
      post(pivot, 0.2, 0.32, 0, 0, 0, dark)
      block(pivot, 0.29, 0.65, 0.3, 0, -0.38, 0, shell, radius=0.09)
      post(pivot, 0.15, 0.3, 0, -0.78, 0, metal)
      block(pivot, 0.25, 0.54, 0.27, 0, -1.05, -0.02, shell, radius=0.09)
      block(pivot, 0.24, 0.25, 0.22, 0, -1.42, -0.02, dark, radius=0.06)
    }
    let head = layer(7)
    post(head, 0.16, 0.2, 0, 3.12, 0, metal)
    block(
      head,
      if micro {
        0.95
      } else {
        0.64
      },
      0.5,
      0.54,
      0,
      3.48,
      0,
      shell,
      radius=0.15,
    )
    block(head, 0.53, 0.18, 0.08, 0, 3.5, -0.28, dark, radius=0.05)
    for x in [-0.14, 0.14] {
      block(
        head,
        0.09,
        0.05,
        0.015,
        x,
        3.5,
        -0.33,
        material(0x608aff),
        radius=0.01,
      )
    }
  }

  put(data(root), "limbs", list(limbs))
  root
}
