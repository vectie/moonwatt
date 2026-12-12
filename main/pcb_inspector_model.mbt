///|
#derive(Eq)
struct PcbInspector {
  desk : BoardDesk
  tab : String
  busy : Bool
  loaded : Bool
  error : String
  notice : String
  catalog : Json
  coverage : Json
  net : String
  layer : String
  query : String
  report : Json
  overview : String
  copper_svg : String
  schematic : Json
  component : Json
  circuit : CircuitStudy
  reference : String
  photo_url : String
  side : String
  image_hash : String
  photo_ref : String
  other : PhotoSlot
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
  fabrication : Json
  comparison : Json
  delta_index : String
  impact_index : String
  event_index : String
  region : Json
  journal : Journal
  library : PartLibrary
  fabrication_query : String
  focus : Json
  finding : Int32
  pick_layer : String
  excerpt : String
  review : Review
  study : Study
  lab_context : Json
  lab_pin : String
  follow_after_pick : Bool
  raw_panel : String
}

///|
fn pcb_initial() -> PcbInspector {
  {
    desk: BoardDesk::new(""),
    tab: "copper",
    busy: false,
    loaded: false,
    error: "",
    notice: "Open your local KiCad design. Files stay on this device; analysis runs in a worker.",
    catalog: @json.null,
    coverage: @json.null,
    net: "UART6--UART9--TX",
    layer: "All",
    query: "",
    report: @json.null,
    overview: "",
    copper_svg: "",
    schematic: @json.null,
    component: @json.null,
    circuit: CircuitStudy::new(),
    reference: "P26",
    photo_url: "",
    side: "front",
    image_hash: "",
    photo_ref: "",
    other: PhotoSlot::empty(),
    photo_width: 0,
    photo_height: 0,
    candidates: "{}",
    project: "{}",
    photo_report: "{}",
    mode: "inspect",
    pin: "",
    value: "",
    datum_x: "",
    datum_y: "",
    label: "",
    from: "",
    to: "",
    basis: "source_copper",
    note: "",
    trace_points: "[]",
    zoom: "100",
    pixel_x: "",
    pixel_y: "",
    show_candidates: false,
    schematic_origin: "source",
    audit: "{}",
    fabrication: @json.null,
    comparison: @json.null,
    delta_index: "0",
    impact_index: "0",
    event_index: "0",
    region: @json.null,
    journal: Journal::new(),
    library: PartLibrary::new(),
    fabrication_query: "",
    focus: @json.null,
    finding: -1,
    pick_layer: "",
    excerpt: "",
    review: Review::new(@json.null),
    study: Study::new(),
    lab_context: @json.null,
    lab_pin: "",
    follow_after_pick: false,
    raw_panel: "",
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
  if key.has_prefix("node-") {
    return { ..model, circuit: model.circuit.set(key, value), }
  }
  if key.has_prefix("part-") {
    let draft = model.library.draft.copy()
    draft[key] = value
    return { ..model, library: { ..model.library, draft, }, }
  }
  match key {
    "circuit-left" =>
      { ..model, circuit: model.circuit.change(value, model.circuit.right), }
    "circuit-right" =>
      { ..model, circuit: model.circuit.change(model.circuit.left, value), }
    "review_note" => { ..model, journal: { ..model.journal, note: value, }, }
    "alternative" =>
      { ..model, journal: { ..model.journal, alternative: value, }, }
    "tab" => { ..model, tab: value, }
    "delta_index" => { ..model, delta_index: value, }
    "impact_index" =>
      { ..model, impact_index: value, event_index: "0", region: @json.null, }
    "event_index" => { ..model, event_index: value, region: @json.null, }
    "resistance" => { ..model, study: { ..model.study, resistance: value, }, }
    "load" => { ..model, study: { ..model.study, load: value, }, }
    "change" => { ..model, study: model.study.select_change(value), }
    "target" =>
      {
        ..model,
        study: {
          ..model.study,
          target: value,
          experiment: @json.null,
          prediction: "",
        },
      }
    "prediction" =>
      {
        ..model,
        study: { ..model.study, prediction: value, experiment: @json.null, },
      }
    "start" =>
      { ..model, study: { ..model.study.clear_route(), start: value, }, }
    "finish" =>
      { ..model, study: { ..model.study.clear_route(), finish: value, }, }
    "net" =>
      {
        ..model,
        net: value,
        raw_panel: "",
        study: { ..model.study.clear_route(), start: "", finish: "", },
        report: @json.null,
        overview: "",
        copper_svg: "",
        schematic: @json.null,
      }
    "layer" => { ..model, layer: value, overview: "", copper_svg: "", }
    "query" => { ..model, query: value, }
    "fabrication_query" =>
      {
        ..model,
        fabrication_query: value,
        review: { ..model.review, part_page: 0, },
      }
    "inventory" =>
      { ..model, review: { ..model.review, inventory: value, part_page: 0, }, }
    "rule" =>
      {
        ..model,
        review: { ..model.review, rule: value, page: 0, feature: "", },
      }
    "feature" =>
      {
        ..model,
        review: {
          ..model.review,
          feature: value,
          page: 0,
          rule: "errors",
          query: "",
        },
      }
    "drc_query" =>
      { ..model, review: { ..model.review, query: value, page: 0, }, }
    "reference" => { ..model, reference: value, lab_pin: "", }
    "project" => { ..model, project: value, photo_report: "{}", }
    "photo_side" => model.switch_side(value)
    "photo_ref" => { ..model, photo_ref: value, }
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
