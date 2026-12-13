///|
fn register_pin(
  pin : V,
  dot : V,
  pickables : Array[V],
  endpoints : Map[String, V],
) -> Unit {
  let id = s(pin, "id")
  put(data(dot), "pin", id)
  pickables.push(dot)
  endpoints[id] = dot
}

///|
fn elf_board(
  pins : Array[V],
  pickables : Array[V],
  endpoints : Map[String, V],
) -> V {
  let placements = items(p(catalog.val, "carrier"))
  let refs : Map[String, V] = Map([])
  for part in placements {
    refs[s(part, "ref")] = part
  }
  let root = blank("Group")
  let layers = parts(root)
  let reg = registry()
  let pcb = group(root)
  register(reg, "PCB", pcb)
  put(data(root), "components", reg)
  put(data(root), "padPosition", (endpoint : String) => {
    let (id, num) = pin_key(endpoint)
    let boundary = id is ("CORE.J1" | "CORE.J2" | "CORE.J3" | "CORE.J4")
    let key = if boundary { id.replace(old="CORE.J", new="P") } else { id }
    guard refs.get(key) is Some(part) && pin_at(part, num) is Some(pad) else {
      return g("undefined")
    }
    let (x, z) = carrier_pad(part, pad)
    if boundary {
      return c(layers[0], "localToWorld", [vec(x - 0.08, 0.183, z + 0.08)])
    }
    run(root, "updateWorldMatrix", [v(true), v(false)])
    c(root, "localToWorld", [
      vec(x, if s(part, "layer") == "B.Cu" { 0.115 } else { 0.158 }, z),
    ])
  })
  put(data(root), "netPads", (net : String) => {
    let result = []
    for part in placements {
      let id = s(part, "ref")
      for pad in items(p(part, "pads")) {
        if s(pad, "net") != net || !yes(pad, "number") {
          continue
        }
        let suffix = ":" + s(pad, "number")
        result.push(v(id + suffix))
        if id is ("P1" | "P2" | "P3" | "P4") {
          result.push(v(id.replace(old="P", new="CORE.J") + suffix))
        }
      }
    }
    list(result)
  })
  put(data(root), "labelText", "ELF 2 V1.2 / CAD CARRIER")
  put(data(root), "elfCad", true)
  core_module(layers[0], reg, refs)
  antenna(layers[7], reg)
  inferred_links(root, layers[0], reg)
  for part in placements {
    if int(p(part, "models"), "length") == 0 {
      carrier_part(reg, layers, part)
    }
  }
  let pin_group = group(layers[3])
  put(data(root), "pinGroup", pin_group)
  let header = refs["P26"]
  for pin in pins {
    guard pin_at(header, s(pin, "label").replace(old="P", new="")) is Some(pad) else {
      continue
    }
    let (x, z) = carrier_pad(header, pad)
    let color = match s(pin, "role") {
      "ground" => 0x596776
      "power" => 0xe2a462
      _ => 0x8ba7fa
    }
    let dot = cylinder(
      pin_group,
      0.035,
      0.025,
      x,
      0.52,
      z,
      material(color, metalness=0.4),
    )
    put(data(dot), "land", "P26:" + s(pad, "number"))
    register_pin(pin, dot, pickables, endpoints)
  }
  ignore(
    @js.Promise::from_async(() => {
      try {
        let copy = board_copy("elf-carrier")
        if yes(data(root), "disposed") {
          return
        }
        let connector = c(copy, "getObjectByName", [v("P26")])
        guard present(connector) && yes(connector, "parent") else {
          fail("CAD reference nodes missing")
        }
        let matrix = transform(148.501105, 0.13, 105.0036)
        for child in items(p(p(connector, "parent"), "children")) {
          let id = s(child, "name")
          run(child, "applyMatrix4", [matrix])
          let steel = id
            is ("P13" | "P8" | "P22" | "P5" | "P10" | "P11" | "P9" | "P24")
          let shadow = id.has_prefix("P") &&
            id.length() > 1 &&
            id[1:].iter().all(ch => ch >= '0' && ch <= '9')
          visit(child, item => {
            if !yes(item, "isMesh") {
              return
            }
            put(item, "receiveShadow", true)
            put(item, "castShadow", shadow)
            change_material(item, mat => {
              let finish = cad_finish(mat)
              if steel && (same(finish, gold) || same(finish, ceramic)) {
                metal
              } else {
                finish
              }
            })
          })
          if refs.contains(id) {
            register(reg, id, child)
            add(layers[layer_index(id)], child)
          } else {
            add(pcb, child)
          }
        }
        cad_status(root, true, "Carrier loaded from ELF V1.2 PCB source")
      } catch {
        err => {
          model_cache.remove("elf-carrier")
          run(g("console"), "error", [v("ELF CAD model"), v(err.to_string())])
          cad_status(
            root, false, "Carrier model could not load. Reload to retry.",
          )
        }
      }
    }),
  )
  root
}
