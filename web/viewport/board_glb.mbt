///|
fn require_board(condition : Bool) -> Unit raise {
  guard condition else { fail("Unsupported or damaged board geometry") }
}

///|
async fn load_board(id : String) -> V {
  require_board(
    id is ("elf-carrier" | "ecb-base" | "ecb-core" | "ecb-lcd" | "ecb-camera"),
  )
  let response = wait_for(
    c(@js.globalThis, "fetch", [
      v("/models/" + id + ".glb"),
      obj({ "redirect": v("error") }),
    ]),
  )
  guard yes(response, "ok") else { fail("Could not read local board geometry") }
  decode_board(wait_for(c(response, "arrayBuffer", [])))
}

///|
fn index_of(value : V) -> Int32 raise {
  require_board(
    c(g("Number"), "isInteger", [value]).cast() &&
    number(value) >= 0 &&
    number(value) <= 67108864,
  )
  number(value).to_int()
}

///|
fn checked_member(values : V, index : Int32) -> V raise {
  require_board(index >= 0 && index < int(values, "length"))
  at(values, index)
}

///|
async fn decode_board(buffer : V) -> V {
  let length = int(buffer, "byteLength")
  require_board(length >= 28 && length <= 16 * 1024 * 1024)
  let header = construct("DataView", [buffer])
  fn word(offset : Int32) -> Int32 {
    c(header, "getUint32", [v(offset), v(true)]).cast()
  }
  require_board(
    word(0) == 0x46546c67 &&
    word(4) == 2 &&
    word(8) == length &&
    word(16) == 0x4e4f534a,
  )
  let start = 28 + word(12)
  require_board(
    start >= 28 &&
    start <= length &&
    word(start - 4) == 0x004e4942 &&
    word(start - 8) == length - start,
  )
  let reader = construct("TextDecoder", [v("utf-8"), obj({ "fatal": v(true) })])
  let bytes = construct("Uint8Array", [buffer, v(20), v(word(12))])
  let doc = @js.Error_::wrap(() => {
    c(g("JSON"), "parse", [c(reader, "decode", [bytes])])
  })
  let nodes = p(doc, "nodes")
  let views = p(doc, "bufferViews")
  require_board(
    yes(doc, "asset") &&
    s(p(doc, "asset"), "version") == "2.0" &&
    !yes(doc, "images") &&
    present(nodes) &&
    present(views) &&
    int(nodes, "length") <= 4096,
  )
  for b in items(p(doc, "buffers")) {
    require_board(!yes(b, "uri"))
  }
  let mut total = 0
  for row in items(views) {
    total += index_of(p(row, "byteLength"))
    require_board(total <= 64 * 1024 * 1024)
  }
  let decoder = p(
    binding("MoonWattDecoder", "meshoptimizer/decoder"),
    "MeshoptDecoder",
  )
  ignore(wait_for(p(decoder, "ready")))
  let decoded : Map[Int32, V] = Map([])
  let attributes : Map[(Int32, Bool), V] = Map([])
  fn attribute(raw : V, scalar : Bool) -> V raise {
    let idx = index_of(raw)
    if attributes.get((idx, scalar)) is Some(cached) {
      return cached
    }
    let accessor = checked_member(p(doc, "accessors"), idx)
    let view_id = index_of(p(accessor, "bufferView"))
    let view = checked_member(views, view_id)
    require_board(yes(view, "extensions"))
    let packed = p(p(view, "extensions"), "EXT_meshopt_compression")
    require_board(
      present(packed) &&
      index_of(p(packed, "buffer")) == 0 &&
      !yes(packed, "filter"),
    )
    let mode = if scalar { "TRIANGLES" } else { "ATTRIBUTES" }
    let stride = index_of(p(packed, "byteStride"))
    let packed_count = index_of(p(packed, "count"))
    let size = int(view, "byteLength")
    require_board(
      s(packed, "mode") == mode &&
      stride is (2 | 4 | 8) &&
      packed_count * stride == size &&
      size > 0,
    )
    let offset = if yes(accessor, "byteOffset") {
      index_of(p(accessor, "byteOffset"))
    } else {
      0
    }
    let count = index_of(p(accessor, "count"))
    require_board(
      count > 0 && offset + count * stride <= size && offset % stride == 0,
    )
    let bytes = match decoded.get(view_id) {
      Some(cached) => cached
      None => {
        let begin = if yes(packed, "byteOffset") {
          index_of(p(packed, "byteOffset"))
        } else {
          0
        }
        let len = index_of(p(packed, "byteLength"))
        require_board(begin + len <= length - start)
        let src = construct("Uint8Array", [buffer, v(start + begin), v(len)])
        let dest = construct("Uint8Array", [v(size)])
        let _ : V = @js.Error_::wrap(() => {
          c(decoder, "decodeGltfBuffer", [
            dest,
            v(packed_count),
            v(stride),
            src,
            v(mode),
          ])
        })
        decoded[view_id] = dest
        dest
      }
    }
    let raw_buffer = p(bytes, "buffer")
    let component = int(accessor, "componentType")
    let result = if scalar {
      require_board(
        s(accessor, "type") == "SCALAR" &&
        count % 3 == 0 &&
        (
          (stride == 2 && component == 5123) ||
          (stride == 4 && component == 5125)
        ),
      )
      let indices = construct(
        if stride == 2 {
          "Uint16Array"
        } else {
          "Uint32Array"
        },
        [raw_buffer, v(offset), v(count)],
      )
      make("BufferAttribute", [construct("Uint32Array", [indices]), v(1)])
    } else {
      require_board(
        s(accessor, "type") == "VEC3" &&
        component == 5122 &&
        yes(accessor, "normalized") &&
        stride == 8,
      )
      let xyz = construct("Float32Array", [v(count * 3)])
      let q = construct("Int16Array", [raw_buffer, v(offset), v(count * 4)])
      for i in 0..<count {
        for j in 0..<3 {
          let sample : Double = q.get_with_index(i * 4 + j)
          xyz.set_with_index(i * 3 + j, (sample / 32767).max(-1))
        }
      }
      make("BufferAttribute", [xyz, v(3)])
    }
    attributes[(idx, scalar)] = result
    result
  }
  let materials = items(p(doc, "materials")).map(row => {
    let info = p(row, "pbrMetallicRoughness")
    let color = if present(info) && yes(info, "baseColorFactor") {
      let rgb = p(info, "baseColorFactor")
      make("Color", [at(rgb, 0), at(rgb, 1), at(rgb, 2)])
    } else {
      make("Color", [v(1), v(1), v(1)])
    }
    make("MeshStandardMaterial", [
      obj({
        "name": p(row, "name"),
        "color": color,
        "side": p(engine, "DoubleSide"),
      }),
    ])
  })
  let meshes : Array[Array[(V, V)]] = []
  for shape in items(p(doc, "meshes")) {
    let parts = []
    for primitive in items(p(shape, "primitives")) {
      let material = index_of(p(primitive, "material"))
      require_board(
        (!present(p(primitive, "mode")) || int(primitive, "mode") == 4) &&
        material < materials.length() &&
        yes(primitive, "attributes"),
      )
      let attrs = p(primitive, "attributes")
      let positions = attribute(p(attrs, "POSITION"), false)
      let normals = attribute(p(attrs, "NORMAL"), false)
      let indices = attribute(p(primitive, "indices"), true)
      let count = int(positions, "count")
      let within = (i : Double) => i < count.to_double()
      require_board(
        int(normals, "count") == count &&
        c(p(indices, "array"), "every", [v(within)]).cast(),
      )
      let geometry = blank("BufferGeometry")
      run(geometry, "setAttribute", [v("position"), positions])
      run(geometry, "setAttribute", [v("normal"), normals])
      run(geometry, "setIndex", [indices])
      parts.push((geometry, materials[material]))
    }
    meshes.push(parts)
  }
  let visited : Set[Int32] = Set([])
  fn attach(parent : V, raw : V, depth : Int32) -> Unit raise {
    let idx = index_of(raw)
    let node = checked_member(nodes, idx)
    require_board(
      present(node) &&
      !visited.contains(idx) &&
      depth < 64 &&
      !yes(node, "matrix"),
    )
    visited.insert(idx)
    let group = blank("Group")
    put(group, "name", s(node, "name"))
    if yes(node, "translation") {
      run(position(group), "fromArray", [p(node, "translation")])
    }
    if yes(node, "rotation") {
      let q = p(node, "rotation")
      require_board(int(q, "length") == 4)
      run(
        c(p(group, "quaternion"), "set", [
          at(q, 0),
          at(q, 1),
          at(q, 2),
          at(q, 3),
        ]),
        "normalize",
        [],
      )
    }
    if yes(node, "scale") {
      run(p(group, "scale"), "fromArray", [p(node, "scale")])
    }
    add(parent, group)
    if present(p(node, "mesh")) {
      let id = index_of(p(node, "mesh"))
      require_board(id < meshes.length())
      for (geometry, material) in meshes[id] {
        add(group, mesh(geometry, material))
      }
    }
    for child in items(p(node, "children")) {
      attach(group, child, depth + 1)
    }
  }
  let scene = blank("Group")
  let roots = checked_member(p(doc, "scenes"), int(doc, "scene"))
  for root in items(p(roots, "nodes")) {
    attach(scene, root, 0)
  }
  scene
}
