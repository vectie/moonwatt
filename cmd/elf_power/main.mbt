///|
let sha = "88d1d355e00f98e0229e377a48d6b95bfea8fbecf3a297ea4e008cce1b5ca65d"

///|
fn net(label : String) -> String raise {
  if label == "" {
    return ""
  }
  guard label.split(":").to_array() is [id, pin] &&
    @lab.hardware_component(id.to_owned()) is Some(part) else {
    fail(label)
  }
  let names = part.pins.filter(p => p.number == pin.to_owned()).map(p => p.net)
  guard names is [name, ..] && name != "" && names.all(n => n == name) else {
    fail(label)
  }
  name
}

///|
fn main {
  guard @env.args() is [_, file, ledger, output] else {
    fail("Expected review .kicad_pcb, assembly-ledger.json and output file")
  }
  guard @json.parse(@fs.read_file_to_string(ledger))
    is {
      "source": { "sha256": String(digest), .. },
      "result": { "kind": "assembly_ledger", "parts": Array(parts), .. },
      ..
    } &&
    digest == sha else {
    fail("ELF assembly ledger and review must match")
  }
  let specs : Map[String, Json] = Map([])
  for part in parts {
    if part is { "reference": String(id), .. } {
      specs[id] = part
    }
  }
  let board = @pcb.Board::parse(
    @fs.read_file_to_string(file),
    path="elf-carrier-review.kicad_pcb",
  )
  let copper = @pcb.Copper::new(board)
  let plan : Array[(String, String, String)] = []
  let rails : Array[Json] = []
  let caps = @lab.elf_components().filter(c => {
    c.id.has_prefix("C") &&
    c.kind == "capacitor" &&
    c.pins.length() == 2 &&
    c.pins.any(p => p.net == "GND")
  })
  let mut cap_count = 0
  let known : Map[String, Bool] = Map([])
  let rows = branches()
  for r in rows {
    let name = net(r.source)
    let parent = net(r.input)
    guard !known.contains(name) &&
      (parent == "" || known.contains(parent)) &&
      net(r.ground) == "GND" else {
      fail("Check \{name}, parent \{parent}, ground \{r.ground}")
    }
    known[name] = true
    let sites : Array[Json] = []
    let loads : Array[(String, String)] = []
    fn add(a : String, b : String, cap : String, value : String) -> Unit raise {
      guard net(a) == name && net(b) == "GND" else {
        fail("Bad pair \{a}/\{b} on \{name}")
      }
      let spec = if cap == "" {
        ""
      } else {
        guard specs.get(cap)
          is Some(
            {
              "value": String(marking),
              "specification": String(spec),
              "populate": String(status),
              ..
            },
          ) &&
          value == marking &&
          spec != "" &&
          status == (if value.contains("DNP") { "DNP" } else { "assemble" }) else {
          fail("Check schematic against PCB for " + cap)
        }
        spec
      }
      sites.push({
        "a": a,
        "b": b,
        "cap": cap,
        "value": value,
        "dnp": value.contains("DNP"),
        "spec": spec,
      })
      plan.push((name, r.source, a))
      plan.push(("GND", b, r.ground))
      if cap == "" {
        loads.push((a, b))
      } else if !value.contains("DNP") {
        // Keep both lands, including shared references at filters and fuses.
        for (v, g) in loads {
          if v != a {
            plan.push((name, a, v))
          }
          if g != b {
            plan.push(("GND", g, b))
          }
        }
      }
    }
    for (a, b) in r.loads {
      add(a, b, "", "")
    }
    // U4 VIN has two pad records. C22 remains a unique input probe.
    for branch in rows {
      if net(branch.input) == name &&
        branch.input != "U4:8" &&
        !r.loads.any(pair => pair.0 == branch.input) {
        add(branch.input, branch.ground, "", "")
      }
    }
    for c in caps {
      guard c.pins.filter(p => p.net == name) is [p] &&
        c.pins.filter(p => p.net == "GND") is [g] else {
        continue
      }
      add(c.id + ":" + p.number, c.id + ":" + g.number, c.id, c.value)
      cap_count += 1
    }
    guard !sites.is_empty() else { fail("No sites on " + name) }
    // The named IC pins are known. An internal supply dependency cannot
    // be witnessed by the carrier polygons.
    let inferred = name
      is ("NetC19_2" | "ETH0_VDDIO_1.8V" | "NetC112_2" | "MICBIAS" | "VDD")
    rails.push({
      "net": name,
      "name": r.name,
      "sheet": r.sheet,
      "stage": r.stage,
      "inferred_parent": inferred,
      "source": r.source,
      "ground": r.ground,
      "input": r.input,
      "parent": parent,
      "alternate": if name == "VCC_RTC" {
        net("D3:2")
      } else {
        ""
      },
      "detail": r.detail,
      "hypothesis": r.hypothesis,
      "sites": sites,
    })
  }
  let bundle = copper.path_bundle(plan, reference=Some(("GND", "In1.Cu")))
  guard bundle
    is {
      "sha256": String(hash),
      "reports": Object(reports),
      "paths": Object(paths),
      ..
    } &&
    hash == sha else {
    fail("Wrong ELF review SHA")
  }
  for key, report in reports {
    println("\{key} \{report.stringify()}")
  }
  for key, route in paths {
    if route is [] && key.split(">").to_array() is [a, b] && a != b {
      println("open \{key}")
    }
  }
  println("\{cap_count} caps, \{rails.length()} rails, \{paths.length()} paths")
  let packet : Json = {
    "command": "elf-power",
    "rails": rails,
    "copper": bundle,
  }
  @fs.write_string_to_file(output, packet.stringify() + "\n")
}
