///|
#derive(FromJson)
struct Geometry {
  parts : Array[@t1.Part]
  traces : Array[@t1.Track]
  planes : Array[@t1.Zone]
}

///|
fn compare_packet(prefix : String, copper_file : String) -> Json raise {
  let g : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string(prefix + "json")),
  )
  let dense = g.planes.any(z => z.layer == "In6.Cu")
  let copper = @json.parse(@fs.read_file_to_string(copper_file))
  guard copper
    is {
      "refilled_sha256": String(hash),
      "contours": Array(fills),
      "connections": Number(count, ..),
      ..
    } else {
    fail("Missing reviewed geometry")
  }
  let pins = g.parts.fold(init=0, fn(n, p) {
    n + p.pads.filter(a => a.net != "").length()
  })
  guard count.to_int() == pins - net_ids(g.parts).length() else {
    fail("Missing connections")
  }
  let ground : Map[String, String] = Map([])
  for f in fills {
    if f is { "net": "GND", "layer": String(layer), "d": String(d), .. } {
      guard !ground.contains(layer) else {
        fail("Expected one ground island on " + layer)
      }
      ground[layer] = d
    }
  }
  guard ground.get("In1.Cu") is Some(top) &&
    ground.get(if dense { "In6.Cu" } else { "In4.Cu" }) is Some(bottom) else {
    fail("Missing reference planes")
  }
  let coverage = @opt.coverage(g.traces, top, bottom)
  let outline = g.planes[0].polygon[2]
  let met = @opt.measure(g.parts, g.traces, outline.0 + 500, outline.1 + 500)
  println(
    "\{prefix}: \{@json.to_json(met).stringify()} uncovered \{coverage.uncovered_mm} / \{coverage.signal_mm}",
  )
  { "metrics": met, "coverage": coverage, "refilled_sha256": hash }
}

///|
fn compare_files(dir : String, rev : String) -> Unit raise {
  if onboard(rev) {
    let prefix = dir + "/T1-" + rev + "."
    let summary = compare_packet(prefix, prefix + "copper.json")
    let report : Json = if [
        "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q",
      ].contains(rev) {
      fn audit(path : String, measure : Json) -> @opt.EAudit raise {
        let data : Geometry = @json.from_json(
          @json.parse(@fs.read_file_to_string(path + "json")),
        )
        guard measure is { "coverage": cov, .. } else {
          fail("Missing coverage")
        }
        @opt.e_audit(data.parts, data.traces, @json.from_json(cov))
      }
      let base = if rev == "Q" {
        "public/t1-p/T1-P."
      } else if rev == "P" {
        "public/t1-o/T1-O."
      } else if rev == "O" {
        "public/t1-n/T1-N."
      } else if rev == "N" {
        "public/t1-m/T1-M."
      } else if rev == "M" {
        "public/t1-l/T1-L."
      } else if rev == "L" {
        "public/t1-k/T1-K."
      } else if rev == "K" {
        "public/t1-j/T1-J."
      } else if rev == "J" {
        "public/t1-i/T1-I."
      } else if rev == "I" {
        "public/t1-h/T1-H."
      } else if rev == "H" {
        "public/t1-g/T1-G."
      } else if rev == "G" {
        "public/t1-f/T1-F."
      } else if rev == "F" {
        "public/t1-e/T1-E."
      } else {
        "public/t1-d/T1-D."
      }
      let old = @json.parse(@fs.read_file_to_string(base + "compare.json"))
      let prior = audit(base, old)
      let current = audit(prefix, summary)
      guard summary is Object(data) else { fail("Missing comparison") }
      data["before"] = @json.to_json(prior)
      data["after"] = @json.to_json(current)
      if rev == "Q" {
        data["standard"] = i_review(base, prefix, j=true, k=true, q=true)
        data["returns_q"] = @json.to_json(review_returns(prefix))
        data["returns_p"] = @json.to_json(review_returns(base))
        data["pdn"] = q_review(base, prefix)
      } else if rev == "P" {
        data["standard"] = i_review(base, prefix, j=true, k=true, p=true)
        data["returns_p"] = @json.to_json(review_returns(prefix))
        data["returns_o"] = @json.to_json(review_returns(base))
        data["pdn"] = p_review(base, prefix)
      } else if rev == "O" {
        data["standard"] = i_review(base, prefix, j=true, k=true, o=true)
        data["returns_o"] = @json.to_json(review_returns(prefix))
        data["returns_n"] = @json.to_json(review_returns(base))
        data["pdn"] = o_review(base, prefix)
      } else if rev == "N" {
        data["standard"] = i_review(base, prefix, j=true, k=true, n=true)
        data["returns_n"] = @json.to_json(review_returns(prefix))
        data["returns_m"] = @json.to_json(review_returns(base))
        data["pdn"] = n_review(base, prefix)
      } else if rev == "M" {
        data["standard"] = i_review(base, prefix, j=true, k=true, m=true)
        data["returns_m"] = @json.to_json(review_returns(prefix))
        data["returns_l"] = @json.to_json(review_returns(base))
        data["pdn"] = m_review(base, prefix)
      } else if rev == "L" {
        data["standard"] = i_review(base, prefix, j=true, k=true, l=true)
        data["returns_l"] = @json.to_json(review_returns(prefix))
        data["returns_k"] = @json.to_json(review_returns(base))
        data["pdn"] = l_review(base, prefix)
      } else if rev == "K" || rev == "J" {
        if rev == "K" {
          let prior = k_router(i_baseline(base))
          let next = k_router(i_baseline(prefix))
          guard k_better(prior, next) else { fail("FP10 regression") }
          data["standard_k"] = {
            "j": k_compare_power(prior),
            "k": k_compare_power(next),
            "usb": k_usb(next.traces),
          }
        }
        data["standard"] = i_review(base, prefix, j=true, k=rev == "K")
        data[if rev == "K" { "returns_j" } else { "returns_i" }] = @json.to_json(
          review_returns(base),
        )
        data[if rev == "K" { "returns_k" } else { "returns_j" }] = @json.to_json(
          review_returns(prefix),
        )
        guard old
          is { "coverage": { "uncovered_mm": Number(previous, ..), .. }, .. } &&
          summary is { "coverage": { "uncovered_mm": Number(now, ..), .. }, .. } &&
          now <= previous else {
          fail("Review ground gaps after refill")
        }
      } else if rev == "I" {
        data["standard"] = i_review(base, prefix)
        data["returns_h"] = @json.to_json(review_returns(base))
        data["returns_i"] = @json.to_json(review_returns(prefix))
      } else if rev == "G" {
        data["returns_f"] = @json.to_json(review_returns(base))
        data["returns_g"] = @json.to_json(review_returns(prefix))
      } else if rev == "H" {
        data["fabrication"] = h_fabrication(prefix, base)
        data["returns_h"] = @json.to_json(review_returns(prefix))
        data["returns_g"] = @json.to_json(review_returns(base))
      }
      summary
    } else {
      summary
    }
    @fs.write_string_to_file(
      prefix + "compare.json",
      report.stringify(indent=2) + "\n",
    )
    return
  }
  let baseline = compare_packet("public/t1/T1-B.", "public/t1/T1-B.copper.json")
  let candidate = compare_packet(dir + "/T1-C.", dir + "/T1-C.copper.json")
  let data : Json = { "b": baseline, "c": candidate }
  @fs.write_string_to_file(
    dir + "/T1-C.compare.json",
    data.stringify(indent=2) + "\n",
  )
}

///|
fn review_returns(path : String) -> Array[@opt.LocalReturn] raise {
  let g : Geometry = @json.from_json(
    @json.parse(@fs.read_file_to_string(path + "json")),
  )
  guard @json.parse(@fs.read_file_to_string(path + "copper.json"))
    is { "contours": Array(fills), .. } else {
    fail("Missing refilled copper")
  }
  let faces : Map[String, String] = Map([])
  for z in fills {
    if z is { "net": "GND", "layer": String(key), "d": String(d), .. } {
      guard !faces.contains(key) else { fail("Split ground on " + key) }
      faces[key] = d
    }
  }
  guard faces.get("In1.Cu") is Some(top) &&
    faces.get(
      if g.planes.any(z => z.layer == "In6.Cu") {
        "In6.Cu"
      } else {
        "In4.Cu"
      },
    )
    is Some(bottom) else {
    fail("Missing ground")
  }
  @opt.local_audit(g.parts, g.traces, top, bottom)
}
