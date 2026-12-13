///|
async test "MoonRend preserves meshes, material names and P26 transforms" {
  let fs = node_module("node:fs")
  for
    (id, mesh_count, triangle_count) in [
      ("elf-carrier", 1378, 1672854),
      ("ecb-camera", 424, 295726),
      ("ecb-core", 2421, 2792657),
      ("ecb-base", 65, 1539454),
      ("ecb-lcd", 199, 304590),
    ] {
    let bytes = c(fs, "readFileSync", [v("public/models/" + id + ".glb")])
    let offset = int(bytes, "byteOffset")
    let board = decode_board(
      c(p(bytes, "buffer"), "slice", [
        v(offset),
        v(offset + int(bytes, "byteLength")),
      ]),
    )
    let model = c(board, "clone", [v(true)])
    let mut meshes = 0
    let mut triangles = 0
    let mut named = true
    visit(model, o => {
      if yes(o, "isMesh") {
        meshes += 1
        triangles += int(p(p(o, "geometry"), "index"), "count") / 3
        if !s(p(o, "material"), "name").has_prefix("mat_") {
          named = false
        }
      }
    })
    assert_true(named)
    assert_eq((meshes, triangles), (mesh_count, triangle_count))
    if id == "elf-carrier" {
      let connector = c(model, "getObjectByName", [v("P26")])
      assert_true(present(connector))
      let original = c(
        position(c(board, "getObjectByName", [v("P26")])),
        "clone",
        [],
      )
      run(connector, "applyMatrix4", [
        c(blank("Matrix4"), "makeScale", [v(40), v(40), v(40)]),
      ])
      let distance : Double = c(position(connector), "distanceTo", [
        c(original, "multiplyScalar", [v(40)]),
      ]).cast()
      assert_true(distance < 0.000001)
    }
  }
}

///|
async test "CAD decoder fails closed on damaged containers and unknown boards" {
  let invalid = try {
    ignore(decode_board(construct("ArrayBuffer", [v(32)])))
    false
  } catch {
    e => e.to_string().contains("damaged board")
  }
  let unknown = try {
    ignore(load_board("../unknown"))
    false
  } catch {
    e => e.to_string().contains("damaged board")
  }
  assert_true(invalid && unknown)
}

///|
test "extruded board holes remain open on both faces" {
  let outline = blank("Shape")
  run(outline, "moveTo", [v(-2), v(-1)])
  for (x, y) in [(2, -1), (2, 1), (-2, 1)] {
    run(outline, "lineTo", [v(x), v(y)])
  }
  run(outline, "closePath", [])
  run(p(outline, "holes"), "push", [
    c(blank("Path"), "absarc", [
      v(0),
      v(0),
      v(0.5),
      v(0),
      v(@math.PI * 2),
      v(true),
    ]),
  ])
  let geometry = make("ExtrudeGeometry", [
    outline,
    obj({ "depth": v(0.1), "curveSegments": v(32), "bevelEnabled": v(false) }),
  ])
  let pos = p(p(geometry, "attributes"), "position")
  let indices = p(p(geometry, "index"), "array")
  fn x(i : Int32) -> Double {
    c(pos, "getX", [at(indices, i)]).cast()
  }
  fn y(i : Int32) -> Double {
    c(pos, "getY", [at(indices, i)]).cast()
  }
  let mut area = 0.0
  for i = 0; i < int(indices, "length"); i = i + 3 {
    let cross = (x(i + 1) - x(i)) * (y(i + 2) - y(i)) -
      (x(i + 2) - x(i)) * (y(i + 1) - y(i))
    area += cross.abs() / 2
  }
  assert_true((area - 2 * (8 - @math.PI * 0.25)).abs() < 0.003)
}

///|
test "cables, rings and chips have finite vertices and consistent face winding" {
  let path = make("CatmullRomCurve3", [
    list([vec(0, 0, 0), vec(0, 1, 0), vec(2, 1, 0)]),
  ])
  for
    geometry in [
      make("TubeGeometry", [path, v(32), v(0.01), v(6)]),
      make("RoundedBoxGeometry", [v(2), v(1), v(0.2), v(2), v(0.05)]),
      make("TorusGeometry", [v(0.3), v(0.05), v(8), v(16)]),
    ] {
    let pos = p(p(geometry, "attributes"), "position")
    let normals = p(p(geometry, "attributes"), "normal")
    assert_true(
      c(p(pos, "array"), "every", [p(g("Number"), "isFinite")]).cast(),
    )
    let indices = p(p(geometry, "index"), "array")
    fn vertex(i : Int32) -> V {
      c(blank("Vector3"), "fromBufferAttribute", [pos, at(indices, i)])
    }
    for i = 0; i < int(indices, "length"); i = i + 3 {
      let face = c(c(vertex(i + 1), "sub", [vertex(i)]), "cross", [
        c(vertex(i + 2), "sub", [vertex(i)]),
      ])
      let normal = c(blank("Vector3"), "fromBufferAttribute", [
        normals,
        at(indices, i),
      ])
      let dot : Double = c(face, "dot", [normal]).cast()
      assert_true(dot > 0)
    }
  }
}

///|
test "ELF mounting holes follow transformed pads" {
  let fixtures : Map[String, (Double, Double)] = {
    "M1": (-1.364, -1.36),
    "M3": (2.26, -1.36),
    "M4": (-1.364, 1.36),
  }
  let mut checked = 0
  for part in items(node_module("./web/elf-placements.json")) {
    if fixtures.get(s(part, "ref")) is Some((x, z)) {
      let (actual_x, actual_z) = carrier_pad(part, at(p(part, "pads"), 0))
      assert_true((x - actual_x).abs() < 0.000001)
      assert_true((z - actual_z).abs() < 0.000001)
      checked += 1
    }
  }
  assert_eq(checked, 3)
}
