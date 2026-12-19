///|
priv struct Session {
  mut wave : (String, @power.WaveTable)?
  mut board : @investigation.Board?
  mut copper : @investigation.Copper?
  mut workspace : @investigation.NetWorkspace?
  mut candidate : (@investigation.Copper, String)?
  photos : Map[String, (Bytes, String)]
  mut source_hash : String
}

///|
let session : Session = {
  wave: None,
  board: None,
  copper: None,
  workspace: None,
  candidate: None,
  photos: Map([]),
  source_hash: "",
}

///|
fn project(side : String, identity : Json) -> Json raise {
  guard @investigation.photo_project() is Object(fields) else {
    fail("project schema")
  }
  if !session.source_hash.is_empty() {
    fields["source_sha256"] = Json::string(session.source_hash)
  }
  fields["side"] = Json::string(side)
  fields["image_sha256"] = field(identity, "sha256")
  Json::object(fields)
}

///|
fn field(value : Json, key : String) -> Json raise {
  guard value is Object(fields) else { fail("Expected request object") }
  fields.get(key).unwrap_or_else(() => fail("Missing \{key}"))
}

///|
fn text(value : Json, key : String) -> String raise {
  guard field(value, key) is String(s) else { fail("Expected \{key}") }
  s
}

///|
fn read_circuit(req : Json) -> Json raise {
  guard session.workspace is Some(w) else { fail("Open a PCB first.") }
  let refs = [text(req, "left")]
  if text(req, "right") != "" {
    refs.push(text(req, "right"))
  }
  let expanded = match field(req, "expanded") {
    Array(items) =>
      items.filter_map(x => {
        match x {
          Number(n, ..) => Some(n.to_int())
          _ => None
        }
      })
    _ => []
  }

  let traverse : Array[Int32] = []
  let probe = match req {
    { "probe": String(offset), "settings": Object(settings), .. } if settings.get(
        "node-mode",
      ) ==
      Some(Json::string("copper")) => {
      for key, value in settings {
        if key.has_prefix("node-expand-") && value is "yes" {
          traverse.push(
            @string.parse_int(key["node-expand-".length():].to_owned()),
          )
        }
      }
      @string.parse_int(offset)
    }
    _ => -1
  }
  w.circuit(refs, expanded~, probe~, traverse~)
}

///|
fn run(request : String, bytes : Bytes, pixels : Bytes) -> Json raise {
  let req = @json.parse(request)
  match text(req, "command") {
    "wave-open" | "wave-align" | "wave-fit" | "wave-drive" =>
      wave_request(req, bytes) catch {
        @power.Invalid(reason) => { "command": "wave-error", "error": reason }
        _ =>
          {
            "command": "wave-error",
            "error": "Could not read the capture. Use a UTF-8 waveform CSV.",
          }
      }
    "power-scope" => {
      let mode = text(req, "mode")
      let values : Map[String, Double] = @json.from_json(field(req, "values"))
      let trace = @power.simulate(mode, values) catch {
        @power.Invalid(reason) =>
          return { "command": "power-scope", "error": reason }
        err => return { "command": "power-scope", "error": err.to_string() }
      }
      { "command": "power-scope", "capture": @json.to_json(trace) }
    }
    "digest" =>
      {
        "command": "digest",
        "name": text(req, "name"),
        "sha256": @crypto.bytes_to_hex_string(@crypto.sha256(bytes)),
      }
    "fabrication" => {
      let raw = @utf8.decode(bytes, ignore_bom=false)
      let report = @json.parse(raw)
      {
        "command": "fabrication",
        "name": text(req, "name"),
        "sha256": @crypto.bytes_to_hex_string(@crypto.sha256(bytes)),
        "report": report,
      }
    }
    "parts" => { "command": "parts", "data": @json.parse(@utf8.decode(bytes)) }
    "load" => {
      let source = @utf8.decode(bytes, ignore_bom=false)
      let board = @investigation.Board::parse(source, path=text(req, "name"))
      let copper = @investigation.Copper::new(board)
      // Replace the previous board only after a completely successful import.
      session.board = Some(board)
      session.copper = Some(copper)
      session.workspace = Some(copper.workspace())
      session.candidate = None
      session.source_hash = text(field(copper.coverage(), "source"), "sha256")
      {
        "command": "loaded",
        "rc": req is { "rc": true, .. },
        "catalog": copper.catalog(),
        "coverage": copper.coverage(),
      }
    }
    "revision" => {
      guard session.copper is Some(copper) else {
        fail("Import the baseline PCB first")
      }
      let other = @investigation.Board::parse(
        @utf8.decode(bytes, ignore_bom=false),
        path=text(req, "name"),
      )
      let candidate = @investigation.Copper::new(other)
      let report = copper.compare_copper(candidate)
      session.candidate = Some(
        (candidate, text(field(field(report, "result"), "candidate"), "sha256")),
      )
      { "command": "comparison", "report": report }
    }
    "region" => {
      guard session.copper is Some(base) &&
        session.candidate is Some((other, sha)) &&
        sha == text(req, "candidate") &&
        session.source_hash == text(req, "baseline") else {
        fail("Compare these boards again to inspect the region.")
      }
      let i = @string.parse_int(text(req, "offset"))
      let drawings = if text(req, "side") == "before" {
        base.revision_region(other, i)
      } else {
        other.revision_region(base, i)
      }
      { "command": "region", "request": req, "drawings": drawings }
    }
    "plots" => {
      let baseline = plot_files(field(req, "baseline"))
      let candidate = plot_files(field(req, "candidate"))
      if baseline.is_empty() {
        guard session.board is Some(board) else {
          fail("Import a KiCad PCB or select two CAM sets")
        }
        { "command": "comparison", "report": board.artwork(candidate) }
      } else {
        {
          "command": "comparison",
          "report": {
            "result": {
              "kind": "plots",
              "comparison": @investigation.compare_plots(baseline, candidate),
            },
          },
        }
      }
    }
    "features" => {
      guard session.copper is Some(copper) else {
        fail("Load the matching PCB first")
      }
      let index = copper.review_index(field(req, "review"))
      {
        "command": "features",
        "digest": session.source_hash,
        "report_hash": text(req, "report_hash"),
        "features": field(field(index, "result"), "features"),
      }
    }
    "locate" => {
      guard session.copper is Some(copper) && session.board is Some(board) else {
        fail("Import a PCB first")
      }
      guard field(req, "items") is Array(items) else {
        fail("Selection missing")
      }
      let focus = copper.locate(text(req, "digest"), items)
      let mut component = Json::empty_object()
      if focus is { "result": { "objects": Array(objects), .. }, .. } {
        for row in objects {
          if row is { "reference": String(name), "page": Number(page, ..), .. } &&
            !name.is_empty() {
            component = board.component(name, offset=page.to_int(), limit=100) catch {
              _ => Json::empty_object()
            }
            break
          }
        }
      }
      {
        "command": "located",
        "selection": focus,
        "component": component,
        "finding": field(req, "finding"),
        "layer": field(req, "layer"),
      }
    }
    "experiment" | "replay" => {
      guard session.copper is Some(copper) &&
        session.board is Some(board) &&
        session.source_hash == text(req, "digest") else {
        fail("Open the exact experiment board first")
      }
      let trial = field(req, "trial")
      let result = match text(trial, "kind") {
        "island" => read_circuit(field(trial, "view"))
        "pullup" => board.component(text(trial, "reference"))
        "copper" => {
          let offset = @string.parse_int(text(trial, "offset"))
          let net = text(trial, "net")
          let change = text(trial, "change")
          if trial is { "scope": "pair", .. } && session.workspace is Some(w) {
            w.experiment(
              net,
              change,
              offset,
              @string.parse_int(text(trial, "start")),
              @string.parse_int(text(trial, "finish")),
            )
          } else {
            copper.experiment(net, change, offset)
          }
        }
        _ => fail("Unknown experiment")
      }
      {
        "command": text(req, "command"),
        "report": result,
        "trial": trial,
        "case": field(req, "case"),
      }
    }
    "neighborhood" => {
      guard session.copper is Some(_) &&
        session.source_hash == text(req, "digest") else {
        fail("Open the recorded PCB.")
      }
      { "command": "neighborhood", "request": req, "report": read_circuit(req) }
    }
    "inspection-sheet" => {
      guard session.copper is Some(copper) &&
        session.source_hash == text(req, "digest") else {
        fail("Reopen the board to inspect its layers.")
      }
      { "command": "inspection-sheet", "drawing": copper.inspection_sheet() }
    }
    "backdrop" => {
      guard session.copper is Some(copper) &&
        session.source_hash == text(req, "digest") else {
        fail("Reopen the original design to view the board.")
      }
      {
        "command": "backdrop",
        "request": req,
        "svg": copper.backdrop(text(req, "layer")),
      }
    }
    "drawing" => {
      guard session.copper is Some(copper) &&
        session.source_hash == text(req, "digest") else {
        fail("Open the same design to draw copper.")
      }
      {
        "command": "drawing",
        "request": req,
        "svg": copper.view_svg(text(req, "net"), text(req, "layer")),
      }
    }
    "diagram" => {
      guard session.workspace is Some(w) else { fail("Import a PCB first") }
      let net = text(req, "net")
      { "command": "diagram", "net": net, "schematic": w.diagram(net) }
    }
    "net" => {
      let workspace = session.workspace.unwrap_or_else(() => {
        fail("Import a PCB design first")
      })
      let name = text(req, "net")
      let layer = text(req, "layer")
      let start = match req {
        { "start": Number(n, ..), .. } => n.to_int()
        _ => -1
      }
      let finish = match req {
        { "finish": Number(n, ..), .. } => n.to_int()
        _ => -1
      }
      let result = workspace.select(
        name,
        layer,
        start~,
        finish~,
        retain_report=req is { "retain_report": true, .. },
        retain_drawing=req is { "retain_drawing": true, .. },
        defer_board=true,
        defer_route=!(req is { "context": true, .. }),
      )
      {
        "command": "net",
        "request": req,
        "source_sha256": session.source_hash,
        "scans": field(result, "scans"),
        "route": field(result, "route"),
        "report": field(result, "report"),
        "svg": field(result, "svg"),
        "overview": match result {
          { "overview": value, .. } => value
          _ => @json.null
        },
        "schematic": field(result, "schematic"),
      }
    }
    "audit" => {
      let copper = session.copper.unwrap_or_else(() => {
        fail("Import a PCB design first")
      })
      {
        "command": "audit",
        "report": copper.audit(progress=fn(name, index, total) {
          if index % 10 == 0 || index == total {
            progress(name, index, total)
          }
        }),
      }
    }
    "component" => {
      let board = session.board.unwrap_or_else(() => {
        fail("Import a PCB design first")
      })
      let offset = match req {
        Object(m) =>
          match m.get("offset") {
            Some(Number(n, ..)) => n.to_int()
            _ => 0
          }
        _ => 0
      }
      {
        "command": "component",
        "component": board.component(text(req, "reference"), offset~, limit=100),
      }
    }
    "photo" => {
      guard field(req, "width") is Number(w, ..) &&
        field(req, "height") is Number(h, ..) else {
        fail("Image dimensions missing")
      }
      let identity = @investigation.photo_identity(
        bytes,
        path=text(req, "name"),
      )
      if field(identity, "width") != field(req, "width") ||
        field(identity, "height") != field(req, "height") {
        fail(
          "Decoded photo dimensions differ from raw image frame; normalize orientation first",
        )
      }
      let candidates = @investigation.photo_candidates(
        pixels,
        w.to_int(),
        h.to_int(),
      )
      let side = text(req, "side")
      session.photos[side] = (bytes, text(req, "name"))
      {
        "command": "photo",
        "width": w,
        "height": h,
        "candidates": candidates,
        "project": project(side, identity),
      }
    }
    "reconstruct" => {
      let side = text(req, "side")
      if side != text(field(req, "project"), "side") {
        fail("Switch to the photographed side before importing this ledger")
      }
      guard session.photos.get(side) is Some((image, path)) else {
        fail("Import the corresponding photo first")
      }
      {
        "command": "reconstructed",
        "report": @investigation.photo_reconstruct(
          field(req, "project"),
          image,
          image_path=path,
          source=session.copper,
        ),
      }
    }
    "evidence" => {
      let board = session.board.unwrap_or_else(() => {
        fail("Import a PCB design first")
      })
      guard field(req, "start") is Number(a, ..) &&
        field(req, "end") is Number(b, ..) else {
        fail("Evidence span missing")
      }
      {
        "command": "evidence",
        "evidence": board.evidence(a.to_int(), b.to_int()),
      }
    }
    _ => fail("Unknown investigation command")
  }
}

///|
fn plot_files(value : Json) -> Array[(String, String)] raise {
  guard value is Array(items) else { fail("Expected CAM files") }
  items.map(item => (text(item, "name"), text(item, "text")))
}

///|
fn handle(request : String, bytes : Bytes, pixels : Bytes) -> String {
  run(request, bytes, pixels).stringify() catch {
    @investigation.Invalid(message) => {
      let error : Json = { "command": "error", "message": message }
      error.stringify()
    }
    error => {
      let result : Json = { "command": "error", "message": error.to_string() }
      result.stringify()
    }
  }
}

///|
using @host {type V, v, p, g, c, obj, put, s, present}

///|
let request_id : Ref[Int32] = Ref(0)

///|
fn worker_reply(id : Int32, result : String, progress : Bool) -> Unit {
  let packet = obj({ "id": v(id), "result": v(result), "progress": v(progress) })
  ignore(c(g("self"), "postMessage", [packet]))
}

///|
fn progress(name : String, index : Int32, total : Int32) -> Unit {
  let event : Json = {
    "command": "progress",
    "name": name,
    "index": index,
    "total": total,
  }
  worker_reply(request_id.val, event.stringify(), true)
}

///|
fn main {
  put(g("self"), "onmessage", (event : V) => {
    let packet = p(event, "data")
    let id = @host.int(packet, "id")
    request_id.val = id
    fn bytes(name : String) -> Bytes {
      let value = p(packet, name)
      if present(value) {
        value.cast()
      } else {
        b""
      }
    }
    let result : String = @js.Error_::wrap(() => {
      v(handle(s(packet, "request"), bytes("bytes"), bytes("pixels")))
    }) catch {
      err => {
        let error : Json = { "command": "error", "message": err.to_string() }
        error.stringify()
      }
    }
    worker_reply(id, result, false)
  })
}
