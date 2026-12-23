///|
/// Public evidence keeps the movie clock and cue number, never the post ID,
/// local path, signed URL, or recognized text. Bind within one chapter only.
fn wl_anchor(
  blocks : Array[String],
  first : Int32,
  last : Int32,
  term : String,
) -> (Int32, String) raise {
  guard first >= 1 &&
    first <= last &&
    last <= blocks.length() &&
    !term.is_blank() else {
    fail("Invalid chapter range")
  }
  let mut hit = 0
  for n in first..<=last {
    if blocks[n - 1].contains(term) {
      guard hit == 0 else { fail("Ambiguous chapter evidence") }
      hit = n
    }
  }
  guard hit > 0 &&
    blocks[hit - 1].split("\n").to_array() is [index, timing, ..] &&
    index.to_owned() == hit.to_string() &&
    timing.split_once(" --> ") is Some((start, _)) &&
    start.length() == 12 else {
    fail("Missing caption evidence")
  }
  (hit, start.to_owned())
}

///|
fn wl_origin(text : String) -> String {
  if text.has_prefix("【屏显】") {
    "屏显文字"
  } else if text.has_prefix("【画面】") {
    "画面观察"
  } else {
    "口述转写"
  }
}

///|
fn wl_catalog(root : String) -> Json raise {
  let hashes : Array[String] = []
  let seen : Map[String, Bool] = Map([])
  let records : Map[String, Json] = Map([])
  let specs = wl_rules()
  for part in 1..<=6 {
    let base = root + "/MoonCast-\{part}/Library/"
    let file = base + "combined.srt"
    guard @json.parse(@fs.read_file_to_string(base + "index.json"))
      is {
        "contract": "mooncast.mooncatch-library.v1",
        "chapters": Array(chapters),
        "captions_sha256": String(hash),
        ..
      } &&
      chapters.length() == (if part == 6 { 11 } else { 15 }) &&
      review_hash(file) == hash else {
      fail("Verify MoonCast volume \{part}")
    }
    let blocks = @fs.read_file_to_string(file)
      .replace_all(old="\r\n", new="\n")
      .trim()
      .split("\n\n")
      .map(b => b.to_owned())
      .collect()
    hashes.push(hash)
    let mut next = 1
    for j, chapter in chapters {
      let clip = (part - 1) * 15 + j + 1
      guard chapter
        is {
          "first_cue": Number(a, ..),
          "last_cue": Number(b, ..),
          "source_id": String(id),
          ..
        } &&
        !seen.contains(id) &&
        a == next.to_double() &&
        b >= a &&
        b == b.round() &&
        b <= blocks.length().to_double() else {
        fail("Invalid or duplicate chapter \{clip}")
      }
      seen[id] = true
      next = b.to_int() + 1
      for (n, term, topic, decision, verify, domain, key) in specs {
        if n != clip {
          continue
        }
        let (cue, time) = wl_anchor(blocks, a.to_int(), b.to_int(), term) catch {
          _ => fail("Check evidence in clip \{clip} for " + topic)
        }
        guard !records.contains(topic) &&
          blocks[cue - 1].split("\n").to_array() is [_, _, line, ..] &&
          wl_origin(line.to_owned()) == wl_origin(term) else {
          fail("Ambiguous lesson or unexpected caption type: " + topic)
        }
        records[topic] = {
          "origin": wl_origin(term),
          "clip": clip,
          "volume": part,
          "chapter": j + 1,
          "cue": cue,
          "time": time,
          "topic": topic,
          "decision": decision,
          "verify": verify,
          "domain": domain,
          "key": key,
        }
      }
    }
    guard next == blocks.length() + 1 else { fail("Unbound captions") }
  }
  guard records.length() == specs.length() else {
    fail("Unbound expert guidance")
  }
  let topics = specs.map(rule => records[rule.2])
  {
    "contract": "moonwatt.wolong.v1",
    "clips": seen.length(),
    "level": 1,
    "captions_sha256": hashes,
    "topics": topics,
  }
}

///|
/// Course advice annotates existing evidence. It cannot raise its grade or
/// vote on release. Check exact metric names so a rename cannot orphan it.
fn wl_validate(catalog : Json, packets : Array[Json]) -> Unit raise {
  guard catalog
    is {
      "contract": "moonwatt.wolong.v1",
      "clips": 86,
      "level": 1,
      "captions_sha256": Array(hashes),
      "topics": Array(topics),
      ..
    } &&
    hashes.length() == 6 &&
    hashes.all(h => h is String(s) && s.length() == 64) &&
    topics.length() == wl_rules().length() else {
    fail("Refresh the Wolong evidence index")
  }
  for (i, term, topic, decision, verify, domain, key) in wl_rules() {
    guard topics
      .filter(t => {
        t
        is {
          "clip": Number(n, ..),
          "topic": String(title),
          "origin": String(origin),
          "domain": String(d),
          "key": String(k),
          "volume": Number(v, ..),
          "chapter": Number(c, ..),
          "cue": Number(q, ..),
          "time": String(clock),
          "decision": String(advice),
          "verify": String(action),
          ..
        } &&
        n == i.to_double() &&
        title == topic &&
        origin == wl_origin(term) &&
        domain == d &&
        key == k &&
        decision == advice &&
        verify == action &&
        v == ((i - 1) / 15 + 1).to_double() &&
        c == ((i - 1) % 15 + 1).to_double() &&
        q > 0 &&
        q.round() == q &&
        clock.length() == 12
      })
      .length() ==
      1 &&
      packets.any(p => {
        p is { "checks": Array(rows), .. } &&
        rows.any(r => {
          r is { "domain": String(d), "key": String(k), .. } &&
          d == domain &&
          k == key
        })
      }) else {
      fail("Stale Wolong lesson or missing metric: " + topic)
    }
  }
}
