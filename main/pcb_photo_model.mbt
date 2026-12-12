///|
fn pcb_point(model : PcbInspector, message : Json) -> PcbInspector {
  if model.photo_url.is_empty() {
    return model
  }
  guard pj(model.project) is Object(fields) else {
    return { ..model, error: "The evidence project must be a JSON object.", }
  }
  let x = pn(message, "x")
  let y = pn(message, "y")
  if x < 0.0 ||
    y < 0.0 ||
    x >= model.photo_width.to_double() ||
    y >= model.photo_height.to_double() {
    return {
      ..model,
      error: "Image coordinates must be inside \{model.photo_width} × \{model.photo_height} pixels.",
    }
  }
  if model.mode == "inspect" {
    return {
      ..model,
      pixel_x: x.to_string(),
      pixel_y: y.to_string(),
      notice: "Image position (\{x.to_int()}, \{y.to_int()}). Choose a marking tool to add evidence.",
    }
  }
  if model.mode == "trace" {
    let points = pa(pj(model.trace_points)).copy()
    points.push({ "x": x, "y": y })
    return {
      ..model,
      trace_points: Json::array(points).stringify(),
      notice: "\{points.length()} trace points recorded. Add connection when the path reaches the destination pad.",
    }
  }
  let (key, record) : (String, Json) = if model.mode == "pad" ||
    model.mode == "unknown" {
    let known = model.mode == "pad"
    if known && (model.photo_ref.is_empty() || model.pin.is_empty()) {
      return {
        ..model,
        error: "Enter a reference and pin number before marking a pad.",
      }
    }
    let ids = @investigation.photo_mark_ids(
      pa(pg(Json::object(fields), "pads")),
    )
    let mut serial = ids.length() + 1
    while ids.contains("mark-\{serial}") {
      serial += 1
    }
    (
      "pads",
      {
        "mark_id": "mark-\{serial}",
        "reference": if known {
          model.photo_ref
        } else {
          ""
        },
        "pin": if known {
          model.pin
        } else {
          ""
        },
        "value": if known {
          model.value
        } else {
          "Unknown feature"
        },
        "pixel_x": x,
        "pixel_y": y,
        "identity_confirmed": known,
      },
    )
  } else {
    let bx = @string.parse_double(model.datum_x) catch {
      _ =>
        return {
          ..model,
          error: "Enter the datum's board X coordinate in mm.",
        }
    }
    let by = @string.parse_double(model.datum_y) catch {
      _ =>
        return {
          ..model,
          error: "Enter the datum's board Y coordinate in mm.",
        }
    }
    if !bx.is_finite() || !by.is_finite() {
      return { ..model, error: "Datum coordinates must be finite numbers.", }
    }
    let id = if model.label.is_empty() {
      "datum-\{pa(pg(Json::object(fields),"landmarks")).length()+1}"
    } else {
      model.label
    }
    (
      "landmarks",
      {
        "id": id,
        "pixel_x": x,
        "pixel_y": y,
        "board_x_mm": bx,
        "board_y_mm": by,
        "check": model.mode == "check",
      },
    )
  }
  let items = pa(fields.get(key).unwrap_or(Json::array([]))).copy()
  items.push(record)
  fields[key] = Json::array(items)
  {
    ..model,
    project: Json::object(fields).stringify(indent=2),
    photo_report: "{}",
    pixel_x: x.to_string(),
    pixel_y: y.to_string(),
    error: "",
    notice: "Marked \{key} at pixel (\{x.to_int()}, \{y.to_int()}). Use the evidence ledger to edit or remove a record.",
  }
}
