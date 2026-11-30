///|
#derive(Eq)
struct PcbInspector {
  tab : String
  busy : Bool
  loaded : Bool
  error : String
  notice : String
  catalog : String
  coverage : String
  net : String
  layer : String
  query : String
  report : String
  copper_svg : String
  schematic : String
  component : String
  reference : String
  photo_url : String
  photo_width : Int32
  photo_height : Int32
  candidates : String
  project : String
  photo_report : String
  mode : String
  pin : String
  value : String
  datum_x : String
  datum_y : String
  label : String
  from : String
  to : String
  basis : String
  note : String
  trace_points : String
  zoom : String
  pixel_x : String
  pixel_y : String
  show_candidates : Bool
  schematic_origin : String
  audit : String
  fabrication : String
  fabrication_query : String
}

///|
fn pcb_initial() -> PcbInspector {
  {
    tab: "copper",
    busy: false,
    loaded: false,
    error: "",
    notice: "Open your local KiCad design. Files stay on this device; analysis runs in a worker.",
    catalog: "{}",
    coverage: "{}",
    net: "UART6--UART9--TX",
    layer: "All",
    query: "",
    report: "{}",
    copper_svg: "",
    schematic: "{}",
    component: "{}",
    reference: "P26",
    photo_url: "",
    photo_width: 0,
    photo_height: 0,
    candidates: "{}",
    project: "{}",
    photo_report: "{}",
    mode: "inspect",
    pin: "8",
    value: "Header",
    datum_x: "",
    datum_y: "",
    label: "",
    from: "P26:8",
    to: "P4:21",
    basis: "source_copper",
    note: "",
    trace_points: "[]",
    zoom: "100",
    pixel_x: "",
    pixel_y: "",
    show_candidates: false,
    schematic_origin: "source",
    audit: "{}",
    fabrication: "{}",
    fabrication_query: "",
  }
}

///|
enum PcbMsg {
  Field(String, String)
  Action(String)
  Reply(String)
}

///|
fn pj(text : String) -> Json {
  @json.parse(text) catch {
    _ => Json::empty_object()
  }
}

///|
fn pg(value : Json, key : String) -> Json {
  match value {
    Object(m) => m.get(key).unwrap_or(@json.null)
    _ => @json.null
  }
}

///|
fn ps(value : Json, key : String) -> String {
  match pg(value, key) {
    String(s) => s
    Number(n, ..) => n.to_string()
    _ => ""
  }
}

///|
fn pa(value : Json) -> Array[Json] {
  match value {
    Array(a) => a
    _ => []
  }
}

///|
fn pn(value : Json, key : String) -> Double {
  match pg(value, key) {
    Number(n, ..) => n
    _ => 0.0
  }
}

///|
fn pcb_field(
  model : PcbInspector,
  key : String,
  value : String,
) -> PcbInspector {
  match key {
    "tab" => { ..model, tab: value, }
    "net" =>
      { ..model, net: value, report: "{}", copper_svg: "", schematic: "{}", }
    "layer" => { ..model, layer: value, copper_svg: "", }
    "query" => { ..model, query: value, }
    "fabrication_query" => { ..model, fabrication_query: value, }
    "reference" => { ..model, reference: value, }
    "project" => { ..model, project: value, photo_report: "{}", }
    "photo_side" => {
      guard pj(model.project) is Object(fields) else { return model }
      fields["side"] = Json::string(value)
      {
        ..model,
        project: Json::object(fields).stringify(indent=2),
        photo_report: "{}",
      }
    }
    "mode" => { ..model, mode: value, }
    "pin" => { ..model, pin: value, }
    "value" => { ..model, value, }
    "datum_x" => { ..model, datum_x: value, }
    "datum_y" => { ..model, datum_y: value, }
    "label" => { ..model, label: value, }
    "from" => { ..model, from: value, }
    "to" => { ..model, to: value, }
    "basis" => { ..model, basis: value, }
    "note" => { ..model, note: value, }
    "zoom" => { ..model, zoom: value, }
    "pixel_x" => { ..model, pixel_x: value, }
    "pixel_y" => { ..model, pixel_y: value, }
    "schematic_origin" => { ..model, schematic_origin: value, }
    _ => model
  }
}
