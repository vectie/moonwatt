///|
/// Recompute per-net deltas from the parent copper, independently of the
/// routing shortlist. These rows drive the clickable before/after report.
fn review_tree(
  g : Geometry,
  r : RAudit,
  build : Json,
  spec : @compiler.Spec,
) -> Unit raise {
  guard build
    is {
      "tree": { "parent": prior, "experiment": experiment, .. },
      "rerouted": raw,
      ..
    } else {
    fail("Missing tree provenance")
  }
  let b = i_baseline("public/t2-b/T2.")
  let parent = @compiler.index(b.parts, b.traces, b.planes)
  let base = @compiler.measure(parent, spec)
  let selected : Array[String] = @json.from_json(raw)
  guard b.parts == g.parts &&
    b.planes == g.planes &&
    base == @json.from_json(prior) &&
    experiment ==
    @json.parse(@fs.read_file_to_string("designs/elf-experiment.json")) else {
    fail(
      "C requires the reviewed B placement, reference stack and current ELF trial",
    )
  }
  let mut count = 0
  for net, _ in parent.nets {
    let a = b.traces.filter(t => t.net == net)
    let z = g.traces.filter(t => t.net == net)
    if a == z {
      continue
    }
    let i = a.filter(t => t.layer == "via").length()
    let j = z.filter(t => t.layer == "via").length()
    guard selected.contains(net) &&
      !s_monitored(net) &&
      !spec.rails.any(v => v.0 == net) &&
      net != "GND" &&
      k_sum(z) <= k_sum(a) + 0.00001 &&
      j <= i &&
      z.length() - j <= a.length() - i else {
      fail("Revision C route regression " + net)
    }
    fn farthest(ts : Array[@t1.Track], board : Geometry) {
      ts.fold(init=0.0, fn(gap, t) {
        if t.layer == "via" {
          gap.max(
            @opt.reference_gap(t, board.parts, board.traces).unwrap_or(999.0),
          )
        } else {
          gap
        }
      })
    }
    let reference = if i == 0 {
      ""
    } else {
      " · ground distance " +
      r_fmt(farthest(a, b)) +
      " → " +
      (if j == 0 { "—" } else { r_fmt(farthest(z, g)) + " mm" })
    }
    r.add(
      "Refinement",
      net,
      r_fmt(k_sum(a)) +
      " → " +
      r_fmt(k_sum(z)) +
      " mm · \{i} → \{j} vias · \{a.length()-i} → \{z.length()-j} segments" +
      reference,
      "Compared",
      r.first(net),
      net,
    )
    count += 1
  }
  guard count == selected.length() && count > 0 else {
    fail("Incorrect changed net list")
  }
}
