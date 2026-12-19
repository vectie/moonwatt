///|
/// The browser owns file handles, image URLs and request lifetimes only.
/// The worker validates evidence and computes board and copper geometry.
struct WorkerCall {
  reply : (String) -> Unit
  timer : V
}

///|
struct PcbChannel {
  mut worker : V
  mut sequence : Int32
  mut generation : Int32
  pending : Map[Int32, WorkerCall]
  photos : Map[String, V]
}

///|
let pcb_channel : PcbChannel = {
  worker: g("undefined"),
  sequence: 0,
  generation: 0,
  pending: Map([]),
  photos: Map([]),
}

///|
fn error_reply(message : String, reset~ : Bool = true) -> String {
  let packet : Json = if reset {
    { "command": "error", "reset": true, "message": message }
  } else {
    { "command": "error", "message": message }
  }
  packet.stringify()
}

///|
fn PcbChannel::stop(self : PcbChannel, reason : String) -> Unit {
  self.generation += 1
  if present(self.worker) {
    run(self.worker, "terminate", [])
  }
  self.worker = g("undefined")
  let calls = self.pending.values().to_array()
  self.pending.clear()
  for request in calls {
    run(@js.globalThis, "clearTimeout", [request.timer])
    (request.reply)(reason)
  }
}

///|
fn PcbChannel::connect(self : PcbChannel) -> V raise {
  if present(self.worker) {
    return self.worker
  }
  let worker : V = @js.Error_::wrap(() => {
    construct("Worker", [
      v("/moonwatt-worker.generated.js"),
      obj({ "type": v("module") }),
    ])
  })
  put(worker, "onmessage", (event : V) => {
    let packet = @host.p(event, "data")
    let id = int(packet, "id")
    if self.pending.get(id) is Some(request) {
      if !yes(packet, "progress") {
        run(@js.globalThis, "clearTimeout", [request.timer])
        self.pending.remove(id)
      }
      (request.reply)(s(packet, "result"))
    }
  })
  put(worker, "onerror", () => {
    if same(self.worker, worker) {
      self.stop(
        error_reply(
          "The analysis worker stopped. Reimport the board and photograph to recover.",
        ),
      )
    }
  })
  self.worker = worker
  worker
}

///|
fn PcbChannel::send(
  self : PcbChannel,
  request : Json,
  reply : (String) -> Unit,
  bytes? : V,
  pixels? : V,
) -> Unit {
  let worker = self.connect() catch {
    _ => {
      reply(
        error_reply("The analysis worker could not start. Reload and retry."),
      )
      return
    }
  }
  self.sequence += 1
  let id = self.sequence
  let timer = later(
    () => {
      if self.pending.contains(id) {
        self.stop(
          error_reply(
            "Analysis timed out. Worker cancelled; reimport the board and photograph before retrying.",
          ),
        )
      }
    },
    120000,
  )
  self.pending[id] = { reply, timer, }
  let envelope = obj({ "id": v(id), "request": v(request.stringify()) })
  let transfers = []
  if bytes is Some(raw) {
    put(envelope, "bytes", raw)
    transfers.push(@host.p(raw, "buffer"))
  }
  if pixels is Some(image) {
    put(envelope, "pixels", image)
    transfers.push(@host.p(image, "buffer"))
  }
  ignore(checked(worker, "postMessage", [envelope, list(transfers)])) catch {
    _ =>
      self.stop(
        error_reply(
          "The analysis worker stopped. Reimport the board and photograph to recover.",
        ),
      )
  }
}

///|
async fn read_buffer(file : V) -> V {
  wait_for(checked(file, "arrayBuffer", []))
}

///|
fn utf8_text(bytes : V) -> String raise {
  let decoder = construct("TextDecoder", [v("utf-8"), obj({ "fatal": v(true) })])
  checked(decoder, "decode", [bytes]).to_string()
}

///|
async fn read_plots(id : String, total : Ref[Double]) -> Json {
  let rows : Array[Json] = []
  for file in items(@host.p(by_id(id), "files")) {
    total.val += n(file, "size")
    guard total.val <= 67108864 else {
      fail("Combined CAM input exceeds 64 MiB.")
    }
    rows.push({ "name": s(file, "name"), "text": utf8_text(read_buffer(file)) })
  }
  Json(rows)
}

///|
async fn PcbChannel::photo(
  self : PcbChannel,
  file : V,
  bytes : V,
  epoch : Int32,
  side : String,
  reply : (String) -> Unit,
) -> Unit {
  let image = wait_for(
    checked(@js.globalThis, "createImageBitmap", [
      file,
      obj({ "imageOrientation": v("none") }),
    ]),
  )
  defer run(image, "close", [])
  if self.generation != epoch {
    reply(error_reply("Photo import cancelled."))
    return
  }
  let width = int(image, "width")
  let height = int(image, "height")
  guard width.to_double() * height.to_double() <= 16000000 else {
    fail("Photo exceeds 16 million pixels.")
  }
  let canvas : V = @js.Error_::wrap(() => {
    construct("OffscreenCanvas", [v(width), v(height)])
  })
  let context = checked(canvas, "getContext", [
    v("2d"),
    obj({ "willReadFrequently": v(true) }),
  ])
  ignore(checked(context, "drawImage", [image, v(0), v(0)]))
  let data = checked(context, "getImageData", [v(0), v(0), v(width), v(height)])
  let pixels = construct("Uint8Array", [
    @host.p(@host.p(data, "data"), "buffer"),
  ])
  let url = checked(g("URL"), "createObjectURL", [file])
  self.send(
    {
      "command": "photo",
      "name": s(file, "name"),
      "width": width,
      "height": height,
      "side": side,
    },
    result => {
      let packet = @json.parse(result) catch { _ => @json.null }
      if packet is Object(fields) && ps(packet, "command") == "photo" {
        if self.photos.get(side) is Some(old) {
          run(g("URL"), "revokeObjectURL", [old])
        }
        self.photos[side] = url
        fields["url"] = Json(url.to_string())
        reply(packet.stringify())
      } else {
        if ps(packet, "command") != "progress" {
          run(g("URL"), "revokeObjectURL", [url])
        }
        reply(result)
      }
    },
    bytes~,
    pixels~,
  )
}

///|
async fn PcbChannel::request(
  self : PcbChannel,
  request : Json,
  reply : (String) -> Unit,
) -> Unit {
  let epoch = self.generation
  match ps(request, "command") {
    "cancel" => {
      let reason = error_reply(
        "Analysis cancelled. Reimport the board and photograph; your evidence ledger is retained.",
      )
      self.stop(reason)
      reply(reason)
    }
    "verify" => {
      let files = items(@host.p(by_id("pcb-verify"), "files"))
      guard !files.is_empty() else { fail("Choose local files to check.") }
      for file in files {
        guard n(file, "size") <= 67108864 else {
          fail("A file exceeds 64 MiB.")
        }
        let bytes = construct("Uint8Array", [read_buffer(file)])
        if epoch != self.generation {
          return
        }
        let register = (resolve : (String) -> Unit) => {
          self.send(
            { "command": "digest", "name": s(file, "name") },
            resolve,
            bytes~,
          )
        }
        let promise : @js.Promise[String] = @js.globalThis.new_with_string(
          "Promise",
          [v(register)],
        )
        let result = promise.wait()
        reply(result)
        if ps(@json.parse(result), "command") == "error" {
          return
        }
      }
      reply("{\"command\":\"verified\"}")
    }
    "plots" => {
      let total = Ref(0.0)
      let baseline = read_plots("pcb-cam-baseline", total)
      let candidate = read_plots("pcb-cam-candidate", total)
      if epoch == self.generation {
        self.send(
          { "command": "plots", "baseline": baseline, "candidate": candidate },
          reply,
        )
      }
    }
    "file" => {
      guard items(@host.p(by_id(ps(request, "input")), "files")) is [file, ..] else {
        fail("Choose a file first.")
      }
      guard n(file, "size") <= 67108864 else { fail("File exceeds 64 MiB.") }
      let bytes = construct("Uint8Array", [read_buffer(file)])
      if epoch != self.generation {
        reply(
          error_reply("Import cancelled. Your evidence ledger is retained."),
        )
        return
      }
      let kind = ps(request, "kind")
      match kind {
        "pp-readings" => {
          let result : Json = {
            "command": kind,
            "log": @json.parse(utf8_text(bytes)),
          }
          reply(result.stringify())
        }
        "pp-photo" | "sheet-photo" => {
          let content : Bytes = bytes.cast()
          let source = @crypto.bytes_to_hex_string(@crypto.sha256(content))
          let family = ps(request, "family")
          let key = if kind == "sheet-photo" {
            guard source == board_photo_hash(family) else {
              fail(
                "Photo does not match the registered board. Choose its original 1279 × 1706 JPEG without cropping or re-encoding.",
              )
            }
            "sheet-" + family
          } else if source == @pp.photo_hash(false) {
            "pp-front"
          } else if source == @pp.photo_hash(true) {
            "pp-back"
          } else {
            fail(
              "Use the original front or back PP002111.02 screenshot. The file hash does not match.",
            )
          }
          let url = checked(g("URL"), "createObjectURL", [file])
          if self.photos.get(key) is Some(old) {
            run(g("URL"), "revokeObjectURL", [old])
          }
          self.photos[key] = url
          let result : Json = {
            "command": kind,
            "family": family,
            "source": source,
            "url": url.to_string(),
          }
          reply(result.stringify())
        }
        "photo" => self.photo(file, bytes, epoch, ps(request, "side"), reply)
        "project" | "handoff" => {
          let packet : Json = {
            "command": kind,
            "project": @json.parse(utf8_text(bytes)),
          }
          reply(packet.stringify())
        }
        _ =>
          self.send(
            {
              "command": if kind == "board" {
                "load"
              } else {
                kind
              },
              "name": s(file, "name"),
            },
            reply,
            bytes~,
          )
      }
    }
    "wave-example" => {
      let response = wait_for(
        checked(@js.globalThis, "fetch", [v("/examples/elf-5v-synthetic.csv")]),
      )
      guard yes(response, "ok") else {
        fail("Example unavailable. Choose a local CSV.")
      }
      let bytes = construct("Uint8Array", [read_buffer(response)])
      if epoch == self.generation {
        self.send(
          { "command": "wave-open", "name": "elf-5v-synthetic.csv" },
          reply,
          bytes~,
        )
      }
    }
    "elf-power" => {
      let response = wait_for(
        checked(@js.globalThis, "fetch", [v("/elf-power.json")]),
      )
      guard yes(response, "ok") else {
        fail("ELF power data unavailable. Retry Power.")
      }
      let bytes = construct("Uint8Array", [read_buffer(response)])
      if epoch == self.generation {
        reply(utf8_text(bytes))
      }
    }
    "demo" => {
      let rc = ps(request, "example") == "rc"
      let url = if rc {
        "/examples/rc-step.kicad_pcb"
      } else {
        "/examples/elf-uart.kicad_pcb"
      }
      let response = wait_for(checked(@js.globalThis, "fetch", [v(url)]))
      guard yes(response, "ok") else {
        fail("Example could not be loaded. Import your local design instead.")
      }
      let bytes = construct("Uint8Array", [read_buffer(response)])
      if epoch != self.generation {
        reply(error_reply("Example import cancelled."))
        return
      }
      let name = if rc {
        "rc-step.kicad_pcb"
      } else {
        "ELF UART excerpt — full board requires local import"
      }
      self.send({ "command": "load", "rc": rc, "name": name }, reply, bytes~)
    }
    _ => self.send(request, reply)
  }
}

///|
fn pcb_request(value : String, reply : (String) -> Unit) -> Unit {
  ignore(
    @js.Promise::from_async(() => {
      let request = @json.parse(value) catch { _ => @json.null }
      pcb_channel.request(request, reply) catch {
        err =>
          if ps(request, "kind") == "wave-open" ||
            ps(request, "command") == "wave-example" {
            let failure : Json = {
              "command": "wave-error",
              "error": err.to_string(),
            }
            reply(failure.stringify())
          } else {
            reply(error_reply(err.to_string(), reset=false))
          }
      }
    }),
  )
}

///|
fn pcb_download(name : String, value : String, mime : String) -> Unit {
  let blob = construct("Blob", [list([v(value)]), obj({ "type": v(mime) })])
  let url = c(g("URL"), "createObjectURL", [blob])
  let link = c(g("document"), "createElement", [v("a")])
  put(link, "href", url)
  put(link, "download", name)
  run(link, "click", [])
  ignore(later(() => run(g("URL"), "revokeObjectURL", [url]), 1000))
}

///|
fn pcb_listen(callback : (String) -> Unit) -> Unit {
  on(g("document"), "click", event => {
    let target = @host.p(event, "target")
    let row = closest(target, "[id^=\"finding-\"]")
    if present(row) {
      return_row.val = Some(
        (s(row, "id"), n(c(row, "getBoundingClientRect", []), "top")),
      )
    }
    let pad = @host.p(closest(target, "[data-pcb-offset]"), "dataset")
    if yes(pad, "pcbOffset") {
      let packet : Json = {
        "command": "select-pad",
        "offset": n(pad, "pcbOffset"),
        "layer": s(pad, "pcbLayer"),
      }
      callback(packet.stringify())
      return
    }
    let svg = closest(target, "#pcb-photo-stage svg")
    if !present(svg) {
      return
    }
    let screen = construct("DOMPoint", [
      @host.p(event, "clientX"),
      @host.p(event, "clientY"),
    ])
    let point = c(screen, "matrixTransform", [
      c(c(svg, "getScreenCTM", []), "inverse", []),
    ])
    let packet : Json = {
      "command": "point",
      "x": n(point, "x"),
      "y": n(point, "y"),
    }
    callback(packet.stringify())
  })
}
