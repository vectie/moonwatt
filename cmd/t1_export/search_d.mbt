///|
/// Compare placements after routing. Front and rear share the through-hole
/// courtyards. Final review also checks the filled board and all via clearances.
fn search_d(dir : String) -> Unit raise {
  let w = @opt.D_WIDTH
  let h = @opt.D_HEIGHT
  let runs : Array[Json] = []
  let mut winner = -1
  let mut score = 1.0e9
  for i, t in @opt.placements_d() {
    let ps = @opt.rev_d(index=i)
    if !@opt.fits(ps.filter(p => !@opt.rear(p)), w, h) ||
      !@opt.fits(ps.filter(p => @opt.rear(p) || p.pads[0].drill > 0), w, h) {
      runs.push({ "trial": t, "index": i, "status": "overlap" })
      continue
    }
    let tracks = route(ps, width=w, height=h, mode=3) catch {
      e => {
        println("Unrouted \{i} \{e}")
        runs.push({ "trial": t, "index": i, "status": "unrouted" })
        continue
      }
    }
    let met = @opt.measure(ps, tracks, w, h)
    let cost = @opt.rank(met, "balanced")
    if cost < score {
      score = cost
      winner = i
    }
    runs.push({
      "trial": t,
      "index": i,
      "status": "routed",
      "metrics": met,
      "score": cost,
    })
    println(
      "\{i} · \{met.total} mm · \{met.can_io} CAN · \{met.vias} vias · \{cost}",
    )
  }
  guard winner >= 0 else { fail("No solution") }
  let data : Json = {
    "runs": runs,
    "selected": winner,
    "width": w,
    "height": h,
  }
  @fs.write_string_to_file(
    dir + "/T1-D.search.json",
    data.stringify(indent=2) + "\n",
  )
  println("Selected \{winner}")
}
