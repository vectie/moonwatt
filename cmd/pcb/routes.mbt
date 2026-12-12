///|
/// Measure a net switch in the native adapter, including route serialization.
/// Keep the cold references independent of the workspace under test.
fn route_profile(
  board : @investigation.Board,
  net : String,
  start : Int32,
  left : Int32,
  right : Int32,
) -> Json raise {
  let copper = @investigation.Copper::new(board)
  let expected : Map[Int32, Json] = Map([])
  for finish in [left, right] {
    guard copper.inspect(net, "All", start~, finish~) is { "route": route, .. } &&
      route is { "steps": Array(_), .. } else {
      fail("Missing cold route")
    }
    expected[finish] = route
  }
  let w = copper.workspace()
  let cold = w.select(net, "All", start~, finish=left)
  let times : Array[Double] = []
  let sizes : Array[Int32] = []
  for i in 0..<10 {
    let finish = if i % 2 == 0 { right } else { left }
    let begin = @env.now()
    let response = w.select(
      net,
      "All",
      start~,
      finish~,
      retain_report=true,
      retain_drawing=true,
    )
    let size = @utf8.encode(response.stringify()).length()
    times.push((@env.now() - begin).to_double())
    sizes.push(size)
    guard response
      is {
        "scans": 1,
        "route": route,
        "report": Null,
        "svg": Null,
        "schematic": Null,
        ..
      } &&
      route == expected[finish] else {
      fail(
        "Endpoint change diverged from cold route or repeated a scan or drawing",
      )
    }
  }
  times.sort()
  {
    "net": net,
    "scans": 1,
    "cold_equal": true,
    "initial_bytes": @utf8.encode(cold.stringify()).length(),
    "switch_bytes": sizes,
    "median_ms": (times[4] + times[5]) / 2,
  }
}
