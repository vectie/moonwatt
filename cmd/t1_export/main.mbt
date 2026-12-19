///|
fn main {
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
    @fs.write_string_to_file(dir + "/T1-A." + ext, data)
  }
  write("kicad_pro", rules)
  write("bom.csv", bom(ps))
  write("pins.csv", pinmap(ps))
  write("placement.csv", positions(ps))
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
