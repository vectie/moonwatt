///|
fn main {
  if @env.args() is [_, "--check-cam", dir] {
    let pcb = dir + "/T1-B.kicad_pcb"
    let board = @pcb.Board::parse(
      @fs.read_file_to_string(pcb),
      path="T1-B.kicad_pcb",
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
  if @env.args() is [_, "--check-copper", file, output] {
    readback(file, output)
    return
  }
  guard @env.args() is [_, dir] else {
    fail("Supply an existing output directory")
  }
  let ps = @t1.carrier()
  let traces = route(ps)
  fn write(ext : String, data : String) -> Unit raise {
    @fs.write_string_to_file(dir + "/T1-B." + ext, data)
  }
  write("kicad_pro", rules)
  write("bom.csv", bom(ps))
  let (parts, place) = assembly(ps)
  write("JLC-BOM.csv", parts)
  write("JLC-CPL.csv", place)
  write("pins.csv", pinmap(ps))
  write("placement.csv", positions(ps))
  write("fit.svg", template(ps))
  write("kicad_sch", schematic(ps))
  libraries(dir, ps)
  write("kicad_pcb", board(ps, traces))
  let packet : Json = {
    "parts": ps,
    "traces": traces,
    "planes": @t1.planes(),
    "buses": @t1.trunks(),
  }
  write("json", packet.stringify())
  println(
    "\{ps.length()} footprints, \{net_ids(ps).length()} nets, \{traces.length()} track/via records",
  )
}
