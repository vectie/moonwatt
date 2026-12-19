///|
fn main {
  let args = @env.args()
  let c = args.contains("--rev-c")
  let rev = if c { "C" } else { "B" }
  let name = "T1-" + rev + "."
  let options = args.filter(s => s != "--rev-c")
  if options is [_, "--compare", dir] {
    compare_files(dir)
    return
  }
  if options is [_, "--check-cam", dir] {
    let pcb = dir + "/" + name + "kicad_pcb"
    let board = @pcb.Board::parse(
      @fs.read_file_to_string(pcb),
      path=name + "kicad_pcb",
    )
    let files = []
    for f in @fs.read_dir(dir + "/cam") {
      if f.has_suffix(".gbr") || f.has_suffix(".drl") {
        files.push((f, @fs.read_file_to_string(dir + "/cam/" + f)))
      }
    }
    let audit = board.check_cam(files, six_layer_top=true)
    @fs.write_string_to_file(
      dir + "/cam.json",
      audit.stringify(indent=2) + "\n",
    )
    guard audit
      is {
        "result": {
          "structural_check_passed": true,
          "unexpected_drills": 0,
          ..
        },
        ..
      } &&
      files.length() == 13 else {
      fail("CAM mismatch")
    }
    return
  }
  if options is [_, "--check-copper", file, output] {
    readback(file, output)
    return
  }
  guard options is [_, dir] else { fail("Supply an existing output directory") }
  fn write(ext : String, data : String) -> Unit raise {
    @fs.write_string_to_file(dir + "/" + name + ext, data)
  }
  let (ps, traces, width, height) = if c {
    let (w, report) = optimized()
    println("Winner: " + @json.to_json(w.metrics).stringify())
    write("search.json", report.stringify(indent=2) + "\n")
    (w.ps, w.traces, w.t.width, w.t.height)
  } else {
    let ps = @t1.carrier()
    (ps, route(ps), @t1.WIDTH, @t1.HEIGHT)
  }
  write("kicad_pro", rules.replace_all(old="T1-B.", new=name))
  write("bom.csv", bom(ps, rev~, width~, height~))
  let (parts, place) = assembly(ps)
  write("JLC-BOM.csv", parts)
  write("JLC-CPL.csv", place)
  write("pins.csv", pinmap(ps))
  write("placement.csv", positions(ps))
  write("fit.svg", template(ps, rev~, width~, height~))
  write("kicad_sch", schematic(ps, rev~))
  libraries(dir, ps, rev~)
  write("kicad_pcb", board(ps, traces, rev~, width~, height~))
  let packet : Json = {
    "parts": ps,
    "traces": traces,
    "planes": @opt.zones(width, height),
    "buses": @t1.trunks(),
  }
  write("json", packet.stringify())
  println(
    "\{ps.length()} footprints, \{net_ids(ps).length()} nets, \{traces.length()} track/via records",
  )
}
