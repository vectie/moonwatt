///|
/// The layout is spatial evidence. A logical terminal does not imply that a
/// footprint, trace, layer count or the position of its copper is known.
#derive(Eq)
struct SheetPin {
  owner : String
  pin : String
  net : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  drill : Int32
  round : Bool
  side : String
  known : Bool
}

///|
fn SheetPin::key(p : SheetPin) -> String {
  p.owner + ":" + p.pin
}

///|
#derive(Eq)
struct SheetPart {
  id : String
  title : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  side : String
  pins : Array[SheetPin]
}

///|
#derive(Eq)
struct SheetBoard {
  family : String
  width : Int32
  height : Int32
  left : Int32
  top : Int32
  outline : String
  parts : Array[SheetPart]
  nets : Map[String, Array[SheetPin]]
  colors : Map[String, String]
  names : Array[String]
  regions : Array[Json]
  excerpt : Bool
  omissions : Int32
}

///|
#derive(Eq)
struct SheetState {
  board : SheetBoard?
  trace_view : Bool
  photograph : String
  loading : Bool
  failed : Bool
  options : T1Plot
  layer : String
  verified : Bool
  inferred : Bool
  unknown : Bool
}

///|
fn SheetState::new() -> SheetState {
  {
    board: None,
    trace_view: false,
    photograph: "",
    loading: false,
    failed: false,
    options: {
      inner_2: false,
      inner_3: false,
      front: true,
      back: true,
      pins: false,
      bodies: true,
      isolate: false,
      pad: "",
      enhance: true,
    },
    layer: "F.Cu",
    verified: true,
    inferred: true,
    unknown: true,
  }
}

///|
fn SheetState::change(self : SheetState, action : String) -> SheetState {
  match action {
    "traces" => { ..self, trace_view: !self.trace_view, }
    "retry" => { ..self, failed: false, }
    "verified" => { ..self, verified: !self.verified, }
    "inferred" => { ..self, inferred: !self.inferred, }
    "unknown" => { ..self, unknown: !self.unknown, }
    "F.Cu" | "In1.Cu" | "In2.Cu" | "B.Cu" => { ..self, layer: action, }
    _ => { ..self, options: self.options.toggle(action, "selection"), }
  }
}

///|
fn PcbInspector::sheet_id(m : PcbInspector) -> String {
  if m.is_elf() {
    pcb_digest(m.catalog)
  } else {
    m.desk.family
  }
}

///|
async fn sheet_asset(path : String) -> Json {
  let response = wait_for(checked(@js.globalThis, "fetch", [v(path)]))
  guard yes(response, "ok") else { fail("Missing board data") }
  @json.parse(wait_for(checked(response, "text", [])).to_string())
}

///|
/// Request real geometry only from the worker holding this exact PCB. The
/// small ELF example also has an independently identified power-path study.
fn sheet_request(
  m : PcbInspector,
  emit : @rabbita.Emit[PcbMsg],
) -> @rabbita.Cmd {
  let id = m.sheet_id()
  let excerpt = m.is_excerpt()
  let elf = m.is_elf()
  @commands.perform(emit.0, async fn() noraise {
    let packet : Json = try {
      let data = sheet_asset("/moonwatt-catalog.generated.json")
      let catalog = pg(
        data,
        if elf {
          "carrier"
        } else if id == "s3" {
          "s3"
        } else {
          "prx"
        },
      )
      let copper = if excerpt {
        pg(sheet_asset("/elf-power.json"), "copper")
      } else {
        @json.null
      }
      let source = if elf {
        let request : Json = { "command": "inspection-sheet", "digest": id }
        let submit = (resolve : (String) -> Unit) => {
          pcb_channel.send(request, resolve)
        }
        let promise : @js.Promise[String] = @js.globalThis.new_with_string(
          "Promise",
          [v(submit)],
        )
        pg(pj(promise.wait()), "drawing")
      } else {
        @json.null
      }
      {
        "id": id,
        "catalog": catalog,
        "power": copper,
        "source": source,
        "layer": route_param("layer"),
        "traces": route_param("traces"),
      }
    } catch {
      _ => { "id": id, "failed": true }
    }
    Field("sheet-ready", packet.stringify())
  })
}

///|
fn sheet_dim(row : Json, index : Int32) -> Double {
  match pa(row).get(index) {
    Some(Number(n, ..)) => n
    Some(String(s)) => @string.parse_double(s) catch { _ => 0.0 }
    _ => 0
  }
}

///|
fn sheet_um(x : Double) -> Int32 {
  (x * 1000).round().to_int()
}

///|
fn elf_sheet_part(row : Json) -> SheetPart {
  let at = pg(row, "at")
  let id = ps(row, "ref")
  let side = ps(row, "layer")
  let x = sheet_dim(at, 1)
  let y = sheet_dim(at, 2)
  let angle = sheet_dim(at, 3).to_int()
  // Mounting holes can have a footprint origin outside the carrier.
  let mut left = 100000000
  let mut right = -100000000
  let mut top = 100000000
  let mut bottom = -100000000
  let pins : Array[SheetPin] = []
  for a in pa(pg(row, "pads")) {
    let anchor = pg(a, "at")
    let u = sheet_dim(anchor, 1)
    let v = sheet_dim(anchor, 2)
    let (dx, dy) = match angle {
      90 => (v, -u)
      -90 => (-v, u)
      180 => (-u, -v)
      _ => (u, v)
    }
    let size = pg(a, "size")
    let drill = pg(a, "drill")
    let hole = sheet_um(sheet_dim(drill, 1))
    let rotated = sheet_dim(anchor, 3).to_int() % 180 != 0
    let pw = sheet_um(sheet_dim(size, if rotated { 2 } else { 1 }))
    let ph = sheet_um(sheet_dim(size, if rotated { 1 } else { 2 }))
    left = left.min(sheet_um(x + dx) - pw / 2)
    right = right.max(sheet_um(x + dx) + pw / 2)
    top = top.min(sheet_um(y + dy) - ph / 2)
    bottom = bottom.max(sheet_um(y + dy) + ph / 2)
    pins.push({
      owner: id,
      pin: ps(a, "number"),
      net: ps(a, "net"),
      x: sheet_um(x + dx),
      y: sheet_um(y + dy),
      w: pw,
      h: ph,
      drill: hole,
      round: ps(a, "shape") is ("circle" | "oval"),
      side,
      known: ps(a, "shape") is ("rect" | "oval" | "circle") &&
      pa(drill).length() <= 2,
    })
  }
  {
    id,
    title: ps(row, "value"),
    x: if pins.is_empty() {
      sheet_um(x)
    } else {
      (left + right) / 2
    },
    y: if pins.is_empty() {
      sheet_um(y)
    } else {
      (top + bottom) / 2
    },
    w: (right - left).max(450) + 440,
    h: (bottom - top).max(450) + 440,
    side,
    pins,
  }
}

///|
/// BGA bookmarks are addresses. Draw a logical matrix inside the estimated
/// body instead of treating the 3D connector's perimeter placeholders as balls.
fn sheet_ball(pin : String, w : Int32, h : Int32) -> (Int32, Int32)? {
  let rows = [
    "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R", "T",
    "U", "V", "W", "Y", "AA", "AB", "AC", "AD", "AE", "AF",
  ]
  for i in 0..<rows.length() {
    let name = rows[rows.length() - 1 - i]
    if pin.has_prefix(name) {
      let col = @string.parse_int(pin[name.length():]) catch {
        _ => return None
      }
      guard col >= 1 && col <= 26 else { return None }
      return Some(((2 * col - 27) * w / 54, (25 - 2 * i) * h / 54))
    }
  }
  None
}

///|
fn reference_position(
  id : String,
  pin : String,
  w : Int32,
  h : Int32,
) -> (Int32, Int32)? {
  match id {
    "PRX100.U7" => sheet_ball(pin, w, h)
    "PRX100.U3" => {
      // Logical 96-ball memory map. No assumed ball-to-board rotation.
      guard pin.length() == 2 else { return None }
      let rows = [
        "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R",
        "T",
      ]
      let col = @string.parse_int(pin[1:]) catch { _ => return None }
      for i, row in rows {
        if pin.has_prefix(row) && col >= 1 && col <= 9 {
          return Some(((col - 5) * w / 10, (2 * i - 15) * h / 34))
        }
      }
      None
    }
    "PRX100.J7" | "PRX100.U8" => {
      let n = @string.parse_int(pin) catch { _ => return None }
      if id == "PRX100.J7" && n >= 1 && n <= 40 {
        Some(
          (
            if n % 2 == 1 {
              w / 4
            } else {
              -w / 4
            },
            (2 * ((n - 1) / 2) - 19) * h / 40,
          ),
        )
      } else if id == "PRX100.U8" && n >= 1 && n <= 34 {
        Some(
          (
            (2 * ((n - 1) / 2) - 16) * w / 36,
            if n % 2 == 1 {
              h / 4
            } else {
              -h / 4
            },
          ),
        )
      } else {
        // 35/36 are ground tabs outside the two rows.
        None
      }
    }
    "S3.MODULE" => {
      guard s3_pad(pin) is Some(n) else { return None }
      if n <= 14 {
        Some((-w / 2, (n - 1) * 1270 - 5700))
      } else if n <= 26 {
        Some(((2 * n - 41) * 635, h / 2))
      } else {
        Some((w / 2, (40 - n) * 1270 - 5700))
      }
    }
    _ => None
  }
}

///|
fn catalog_sheet_part(row : Json, width : Int32, height : Int32) -> SheetPart {
  let component = pg(row, "component")
  let id = ps(component, "id")
  let side = if pg(row, "bottom") is True { "B.Cu" } else { "F.Cu" }
  let x = sheet_um(sheet_dim(pg(row, "at"), 0)) + width / 2
  let y = sheet_um(sheet_dim(pg(row, "at"), 1)) + height / 2
  let w = sheet_um(sheet_dim(pg(row, "size"), 0))
  let h = sheet_um(sheet_dim(pg(row, "size"), 1))
  let pins : Array[SheetPin] = []
  for p in pa(pg(component, "pins")) {
    let pin = ps(p, "number")
    let (dx, dy) = if reference_position(id, pin, w, h) is Some(point) {
      point
    } else {
      (power_um(p, "x"), power_um(p, "y"))
    }
    let size = if id is ("S3.J1" | "S3.J3") {
      1480
    } else if id == "S3.MODULE" {
      496
    } else if id == "PRX100.U7" {
      515
    } else {
      620
    }
    pins.push({
      owner: id,
      pin,
      net: ps(p, "net"),
      x: x + dx,
      y: y + dy,
      w: size,
      h: size,
      drill: 0,
      round: true,
      side,
      known: !id.has_prefix("S3.") || s3_legible(id, pin),
    })
  }
  { id, title: ps(component, "value"), x, y, w, h, side, pins, }
}

///|
fn PcbInspector::read_sheet(m : PcbInspector, packet : Json) -> SheetState {
  let s = m.desk.sheet
  guard m.has_catalog() && ps(packet, "id") == m.sheet_id() && s.loading else {
    return s
  }
  let failed = { ..s, loading: false, failed: true, }
  let catalog = pg(packet, "catalog")
  let source = pg(packet, "source")
  let power = pg(packet, "power")
  let elf = m.is_elf()
  let excerpt = m.is_excerpt()
  let family = if elf { "elf" } else { m.desk.family }
  let width = if elf { 120000 } else { power_um(catalog, "width") }
  let height = if elf { 75000 } else { power_um(catalog, "height") }
  if elf {
    guard ps(source, "sha256") == m.sheet_id() &&
      !pa(pg(source, "regions")).is_empty() &&
      (!excerpt || ps(power, "sha256") == elf_power_hash) else {
      return failed
    }
  } else if ps(catalog, "id") != family || width <= 0 || height <= 0 {
    return failed
  }
  let parts = if elf {
    pa(catalog).map(elf_sheet_part)
  } else {
    pa(pg(catalog, "parts")).map(r => catalog_sheet_part(r, width, height))
  }
  guard !parts.is_empty() &&
    parts.all(p => @lab.hardware_family(p.id) == family) else {
    return failed
  }
  let nets : Map[String, Array[SheetPin]] = Map([])
  for p in parts {
    for a in p.pins {
      if a.net != "" {
        nets.get_or_init(a.net, () => []).push(a)
      }
    }
  }
  let regions = if elf { pa(pg(source, "regions")).copy() } else { [] }
  if excerpt {
    guard pg(power, "geometry") is Object(geo) &&
      pg(pg(power, "reference"), "tracks") is Object(tracks) else {
      return failed
    }
    // Region IDs are local to the power review. The same segment can be in
    // both a path and the reference projection. Never plot or count it twice.
    for k, r in geo {
      if ps(r, "kind") != "pad" && !tracks.contains(k) {
        regions.push(r)
      }
    }
    regions.append(tracks.values().to_array())
  }
  let names = nets.keys().to_array()
  names.sort()
  let board : SheetBoard = {
    family,
    width,
    height,
    left: if elf {
      88501
    } else {
      0
    },
    top: if elf {
      67504
    } else {
      0
    },
    outline: ps(if excerpt { power } else { source }, "outline"),
    parts,
    nets,
    names,
    colors: t1_net_colors(names),
    regions,
    excerpt,
    omissions: pn(source, "omissions").to_int(),
  }
  let layer = ps(packet, "layer")
  let next = if excerpt && layer is ("F.Cu" | "In1.Cu" | "In2.Cu" | "B.Cu") {
    s.change(layer)
  } else {
    s
  }
  {
    ..next,
    board: Some(board),
    loading: false,
    failed: false,
    trace_view: !elf && (s.trace_view || ps(packet, "traces") == "1"),
  }
}
