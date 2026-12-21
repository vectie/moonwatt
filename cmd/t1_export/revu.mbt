///|
fn u_design(dir : String) -> Router raise {
  let old = i_baseline("public/t1-t/T1-T.")
  let channels = t_channels(old)
  let bank : Map[String, Array[@t1.Track]] = Map([])
  for root in t_pairs(old.parts) {
    for suffix in ["_P", "_N"] {
      let name = root + suffix
      bank[name] = old.traces.filter(t => t.net == name)
    }
  }
  let u = UField::new(old, bank)
  let keys = channels.keys().collect()
  keys.sort()
  let rows : Array[Json] = []
  for key in keys {
    if key.has_suffix(" · B") {
      continue
    }
    let roots = key.split(" · ").collect()[0]
      .split(" + ")
      .collect()
      .map(x => x.to_owned())
    let mut combos : Array[UChoice] = [
      { copper: [], da: 0.0, db: 0.0, price: 0.0, stubs: 0, vias: 0, },
    ]
    for root in roots {
      let p = bank[root + "_P"]
      let n = bank[root + "_N"]
      u.stamp(p, -1)
      u.stamp(n, -1)
      let choices = u.choices(root, bank)
      u.stamp(p, 1)
      u.stamp(n, 1)
      let next = []
      for a in combos {
        for b in choices {
          if !a.copper.is_empty() && u_overlap(a.copper, b.copper) {
            continue
          }
          next.push(UChoice::{
            copper: a.copper + b.copper,
            da: a.da + b.da,
            db: a.db + b.db,
            price: a.price + b.price,
            stubs: a.stubs + b.stubs,
            vias: a.vias + b.vias,
          })
        }
      }
      combos = next
    }
    let base = combos[0]
    let fixed = u.engine.g.r.traces.copy()
    for name, tracks in bank {
      if roots.any(root => name == root + "_P" || name == root + "_N") {
        u.stamp(tracks, -1)
      } else {
        for t in tracks {
          fixed.push(t)
        }
      }
    }
    let mut best = base
    fn score(c : UChoice) -> Double {
      c.price +
      35.0 * (c.error() - 0.15).max(0.0) +
      4.0 * (c.da.abs() + c.db.abs())
    }
    combos.sort_by((a, b) => score(a).compare(score(b)))
    for i, c in combos {
      if i >= 7 {
        break
      }
      let fit = u.balance(roots, c, fixed)
      if fit.da.abs() <= base.da.abs() &&
        fit.db.abs() <= base.db.abs() &&
        score(fit) < score(best) {
        best = fit
      }
    }
    fn commit(best : UChoice) -> Unit {
      for root in roots {
        for suffix in ["_P", "_N"] {
          let name = root + suffix
          bank[name] = best.copper.filter(t => t.net == name)
          u.stamp(bank[name], 1)
        }
      }
    }
    fn fit(c : UChoice) -> UChoice {
      commit(c)
      let mut a = c.da
      let mut b = c.db
      for skirt in [52, 0, 15, 0] {
        for root in roots {
          let add = if a.abs() >= b.abs() { a < 0 } else { b < 0 }
          for suffix in (if add { ["_P", "_N"] } else { ["_N", "_P"] }) {
            if a.abs().max(b.abs()) <= 0.16 {
              break
            }
            let (x, y) = u.refine(bank, root + suffix, a, b, skirt)
            a = x
            b = y
          }
        }
      }
      let copper = []
      if (a - b).abs() < 0.00001 {
        for root in roots {
          if a.abs() <= 0.17 {
            break
          }
          let delta = u.micro(
            bank,
            root + (if a < 0 { "_P" } else { "_N" }),
            a.abs(),
          )
          a += if a < 0 { delta } else { -delta }
          b = a
        }
      }
      for root in roots {
        for suffix in ["_P", "_N"] {
          let ts = bank[root + suffix]
          u.stamp(ts, -1)
          for t in ts {
            copper.push(t)
          }
        }
      }
      { ..c, copper, da: a, db: b, }
    }
    best = fit(best)
    for i, c in combos {
      if best.error() <= 0.225 || i >= 38 {
        break
      }
      let alt = fit(c)
      if alt.error() < best.error() &&
        alt.da.abs() <= base.da.abs() &&
        alt.db.abs() <= base.db.abs() {
        best = alt
      }
    }
    commit(best)
    let a = best.da
    let b = best.db
    let row : Json = {
      "channel": key,
      "candidates": combos.length(),
      "before": base.error(),
      "after": a.abs().max(b.abs()),
      "a": a,
      "b": b,
      "vias": best.vias,
      "stubs": best.stubs,
    }
    println(row.stringify())
    rows.push(row)
  }
  let r = u.engine.g.r
  for name, ts in bank {
    let unique = u.unique_edges(ts, name)
    bank[name] = unique
    for t in unique {
      r.traces.push(t)
    }
  }
  let widths = u_widths(r, t_pairs(old.parts)) + u_necks(r, t_pairs(old.parts))
  let tuning : Json = { "widths": widths, "channels": rows }
  @fs.write_string_to_file(dir + "/T1-U.tuning.json", tuning.stringify())
  @fs.write_string_to_file(
    dir + "/T1-U.sites.json",
    @fs.read_file_to_string("public/t1-t/T1-T.sites.json"),
  )
  let gaps : Array[Json] = []
  for name, ts in bank {
    for branch in u.pins[name].tree {
      let end = branch.to.unwrap()
      ignore(t_measure(ts, name, branch.pin, end)) catch {
        _ =>
          gaps.push({
            "pin": branch.pin.address,
            "net": name,
            "to": end.address,
          })
      }
    }
  }
  @fs.write_string_to_file(
    dir + "/T1-U.gaps.json",
    @json.to_json(gaps).stringify(),
  )
  guard gaps.is_empty() else { fail("Unconnected U channel branches") }
  r
}
