///|
fn pcb_test_emit() -> @rabbita.Emit[PcbMsg] {
  @commands.Emit(_ => @rabbita.none)
}

///|
test "photo side switch restores its own image, ledger and unfinished trace" {
  let front = {
    ..pcb_initial(),
    photo_url: "blob:f",
    image_hash: "front",
    project: "front ledger",
    trace_points: "[1]",
  }
  let back = front.switch_side("back")
  assert_eq(back.project, "{}")
  assert_eq(back.photo_url, "")
  let restored = { ..back, project: "back ledger", image_hash: "back", }.switch_side(
    "front",
  )
  assert_true(restored.current_photo() == front.current_photo())
  assert_eq(restored.other.project, "back ledger")
  assert_eq(restored.photo_report, "{}")
  let (rejected, _) = pcb_update(
    restored,
    Reply(
      "{\"command\":\"project\",\"project\":{\"image_sha256\":\"front\",\"side\":\"back\"}}",
    ),
    pcb_test_emit(),
  )
  assert_eq(rejected.project, "front ledger")
  assert_false(rejected.error.is_empty())
}

///|
test "manufacturing imports cannot replace retained evidence with an unqualified ready claim" {
  let model = {
    ..pcb_initial(),
    fabrication: { "retained": true },
    busy: true,
  }
  let response : Json = {
    "command": "fabrication",
    "report": {
      "schema": "moonwatt.fabrication-review.v1",
      "status": "ready",
      "release_ready": true,
      "source": {
        "sha256": "0123456789012345678901234567890123456789012345678901234567890123",
      },
    },
  }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_eq(next.fabrication, model.fabrication)
  assert_false(next.busy)
  assert_false(next.error.is_empty())
}

///|
test "manufacturing review retains its source identity independently of the current board" {
  let model = {
    ..pcb_initial(),
    catalog: { "source": { "sha256": "different" } },
  }
  let report : Json = {
    "schema": "moonwatt.fabrication-review.v1",
    "status": "blocked",
    "release_ready": false,
    "source": {
      "sha256": "0123456789012345678901234567890123456789012345678901234567890123",
    },
    "assembly": {},
    "comparison": {},
    "cam": {},
    "blockers": [{ "id": "example", "detail": "pending source evidence" }],
  }
  let response : Json = { "command": "fabrication", "report": report }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_eq(next.fabrication, report)
  assert_eq(next.catalog, model.catalog)
  assert_eq(next.tab, "fabrication")
}

///|
test "late net replies cannot overwrite a changed layer or net selection" {
  let model = { ..pcb_initial(), busy: true, net: "CURRENT", layer: "B.Cu", }
  let response : Json = {
    "command": "net",
    "layer": "F.Cu",
    "report": { "result": { "net": "OLD" } },
    "svg": "old svg",
    "schematic": {},
  }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_false(next.busy)
  assert_eq(next.copper_svg, "")
  assert_eq(next.net, "CURRENT")
  assert_eq(next.layer, "B.Cu")
}

///|
test "late photo reconstruction cannot replace newly edited evidence" {
  let model = { ..pcb_initial(), busy: true, project: "{\"revision\":2}", }
  let response : Json = {
    "command": "reconstructed",
    "report": { "project": { "revision": 1 }, "svg": "old schematic" },
  }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_eq(next.photo_report, "{}")
  assert_false(next.busy)
  assert_eq(next.project, model.project)
}

///|
test "changing imported boards retains the photo's source identity instead of rebinding it" {
  let model = { ..pcb_initial(), project: "{\"source_sha256\":\"old-board\"}", }
  let response : Json = {
    "command": "loaded",
    "catalog": {
      "source": { "sha256": "new-board" },
      "result": { "nets": ["N"] },
    },
    "coverage": {},
    "project": { "source_sha256": "new-board" },
  }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_eq(next.project, model.project)
  assert_true(next.loaded)
}

///|
test "keyboard image coordinates create the same datum record as a pointer" {
  let model = {
    ..pcb_initial(),
    mode: "fit",
    photo_url: "blob:test",
    photo_width: 1000,
    photo_height: 1000,
    project: "{\"landmarks\":[],\"pads\":[],\"traces\":[]}",
    datum_x: "10",
    datum_y: "20",
    pixel_x: "300",
    pixel_y: "400",
  }
  let (next, _) = pcb_update(model, Action("mark-coordinate"), pcb_test_emit())
  let landmarks = pa(pg(pj(next.project), "landmarks"))
  assert_eq(landmarks.length(), 1)
  assert_eq(pn(landmarks[0], "pixel_x"), 300.0)
  assert_eq(pn(landmarks[0], "board_x_mm"), 10.0)
  assert_eq(pn(landmarks[0], "board_y_mm"), 20.0)
  let invalid = { ..model, pixel_x: "1001", }
  let (rejected, _) = pcb_update(
    invalid,
    Action("mark-coordinate"),
    pcb_test_emit(),
  )
  assert_true(!rejected.error.is_empty())
  assert_eq(pa(pg(pj(rejected.project), "landmarks")).length(), 0)
}

///|
test "worker reset keeps editable evidence while requiring the source to be reimported" {
  let model = {
    ..pcb_initial(),
    loaded: true,
    busy: true,
    project: "{\"preserve\":true}",
  }
  let response : Json = {
    "command": "error",
    "reset": true,
    "message": "Analysis cancelled. Reimport the source.",
  }
  let (next, _) = pcb_update(
    model,
    Reply(response.stringify()),
    pcb_test_emit(),
  )
  assert_false(next.loaded)
  assert_false(next.busy)
  assert_eq(next.project, model.project)
}

///|
test "matching findings keep their exact row across a pick and a filtered return" {
  let source : Json = { "sha256": "same" }
  let report : Json = {
    "source": source,
    "drc": {
      "violations": [
        {
          "type": "annular",
          "severity": "error",
          "items": [{ "uuid": "first", "description": "P18 E1 GND" }],
        },
        {
          "type": "annular",
          "severity": "error",
          "items": [{ "uuid": "second", "description": "P18 E1 GND" }],
        },
      ],
    },
  }
  let m = {
    ..pcb_initial(),
    loaded: true,
    catalog: { "source": source },
    fabrication: report,
    review: Review::new(report),
  }
  let m = pcb_field(m, "drc_query", "p18")
  assert_eq(m.review.matches(), [0, 1])
  let reply : Json = {
    "command": "located",
    "finding": -1,
    "selection": {
      "source": source,
      "result": {
        "objects": [{ "uuid": "second", "unique_uuid": true, "net": "GND" }],
      },
    },
  }
  let (picked, _) = pcb_located(m, reply, pcb_test_emit())
  assert_eq(picked.finding, 1)
  let (back, _) = pcb_update(picked, Action("return-finding"), pcb_test_emit())
  assert_eq(back.review.query, "p18")
  let (stale, _) = pcb_update(
    { ..back, catalog: @json.null, },
    Action("finding:0"),
    pcb_test_emit(),
  )
  assert_false(stale.busy)
  assert_true(stale.related().is_empty())
}
