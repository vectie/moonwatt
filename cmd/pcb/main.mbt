///|
fn usage() -> String {
  let help =
    #|MoonWatt PCB investigation (read only)
    #|  pcb summary BOARD.kicad_pcb
    #|  pcb search BOARD.kicad_pcb TERM [OFFSET LIMIT]
    #|  pcb component BOARD.kicad_pcb REFERENCE [OFFSET LIMIT]
    #|  pcb neighborhood BOARD.kicad_pcb REFERENCE [SECOND_REFERENCE]
    #|  pcb net BOARD.kicad_pcb NET_NAME [OFFSET LIMIT]
    #|  pcb continuity BOARD.kicad_pcb NET_NAME
    #|  pcb catalog BOARD.kicad_pcb
    #|  pcb coverage BOARD.kicad_pcb
    #|  pcb review-index BOARD.kicad_pcb REVIEW.json
    #|  pcb locate BOARD.kicad_pcb SHA256 UUID [UUID]
    #|  pcb experiment BOARD.kicad_pcb segment|via|bridge
    #|  pcb experiment BOARD.kicad_pcb segment|via NET OFFSET_UTF16 [START_UTF16 END_UTF16]
    #|  pcb audit BOARD.kicad_pcb
    #|  pcb schematic BOARD.kicad_pcb NET_NAME
    #|  pcb inspect BOARD.kicad_pcb NET_NAME LAYER_OR_All [START_UTF16 END_UTF16]
    #|  pcb route-profile BOARD.kicad_pcb NET_NAME START_UTF16 END_A_UTF16 END_B_UTF16
    #|  pcb svg BOARD.kicad_pcb NET_NAME
    #|  pcb evidence BOARD.kicad_pcb START_UTF16 END_UTF16
    #|  pcb photo IMAGE MANIFEST.json
    #|  pcb reconstruct IMAGE PROJECT.json [BOARD.kicad_pcb]
    #|  pcb altium ORIGINAL.PcbDoc_or_SchDoc [STREAM]
    #|  pcb altium-bom ORIGINAL.SchDoc
    #|  pcb compare-altium BOARD.kicad_pcb ORIGINAL.PcbDoc
    #|  pcb assembly BOARD.kicad_pcb SCHEMATIC_EVIDENCE_ARRAY.json
    #|  pcb cam-check BOARD.kicad_pcb CAM_DIRECTORY
    #|  pcb artwork BOARD.kicad_pcb CAM_DIRECTORY
    #|  pcb console-artwork BOARD.pcb.json CAM_DIRECTORY
    #|  pcb compare-plots BASE_DIRECTORY NEW_DIRECTORY
    #|  pcb revision BOARD.kicad_pcb CANDIDATE.kicad_pcb
    #|  pcb placement-check BOARD.kicad_pcb KICAD_UNFILTERED_PLACEMENT.csv
    #|JSON on stdout; errors are JSON with a nonzero exit status.
  help
}

///|
fn integer(text : String) -> Int32 raise {
  @string.parse_int(text)
}

///|
fn read_text(path : String) -> String raise {
  if @fs.file_size(path) > 64L * 1024L * 1024L {
    fail("Input exceeds 64 MiB")
  }
  @utf8.decode(@fs.read_file(path), ignore_bom=false)
}

///|
fn cam_files(path : String) -> Array[(String, String)] raise {
  let files = []
  for name in @fs.read_dir(path) {
    if [
        ".drl", ".gtl", ".gbl", ".g1", ".g2", ".gts", ".gbs", ".gto", ".gbo", ".gtp",
        ".gbp", ".gm1", ".gbr",
      ].any(s => name.has_suffix(s)) {
      files.push((name, read_text(path + "/" + name)))
    }
  }
  files
}

///|
fn run(args : Array[String]) -> Json raise {
  if args.length() < 3 {
    fail(usage())
  }
  let command = args[1]
  if command == "placement-check" && args.length() == 4 {
    return @investigation.Board::parse(read_text(args[2]), path=args[2]).check_placements(
      read_text(args[3]),
    )
  }
  if command == "altium-bom" {
    return @investigation.Altium::parse(@fs.read_file(args[2])).schematic_bom(
      path=args[2],
    )
  }
  if command == "compare-altium" && args.length() == 4 {
    return @investigation.Board::parse(read_text(args[2]), path=args[2]).compare_altium(
      @fs.read_file(args[3]),
    )
  }
  if command == "assembly" && args.length() == 4 {
    guard @json.parse(read_text(args[3])) is Array(sheets) else {
      fail("Expected schematic evidence array")
    }
    return @investigation.Board::parse(read_text(args[2]), path=args[2]).assembly(
      sheets,
    )
  }
  if command == "console-artwork" && args.length() == 4 {
    return @investigation.console_artwork(
      read_text(args[2]),
      cam_files(args[3]),
    )
  }
  if command == "compare-plots" && args.length() == 4 {
    return @investigation.compare_plots(cam_files(args[2]), cam_files(args[3]))
  }
  if command == "artwork" && args.length() == 4 {
    return @investigation.Board::parse(read_text(args[2]), path=args[2]).artwork(
      cam_files(args[3]),
    )
  }
  if command == "cam-check" && args.length() == 4 {
    let files = cam_files(args[3])
    return @investigation.Board::parse(read_text(args[2]), path=args[2]).check_cam(
      files,
    )
  }
  if command == "altium" {
    let archive = @investigation.Altium::parse(@fs.read_file(args[2]))
    if args.length() == 3 {
      return Json::array(archive.names().map(Json::string))
    }
    if args.length() == 4 {
      return Json::array(
        archive
        .records(args[3])
        .map(fields => Json::object(fields.map((_, v) => Json::string(v)))),
      )
    }
    fail(usage())
  }
  if command == "reconstruct" {
    if args.length() != 4 && args.length() != 5 {
      fail("Usage: pcb reconstruct IMAGE PROJECT.json [BOARD.kicad_pcb]")
    }
    let project = @json.parse(read_text(args[3]))
    if @fs.file_size(args[2]) > 64L * 1024L * 1024L {
      fail("Image exceeds 64 MiB")
    }
    let source = if args.length() == 5 {
      Some(
        @investigation.Copper::new(
          @investigation.Board::parse(read_text(args[4]), path=args[4]),
        ),
      )
    } else {
      None
    }
    return @investigation.photo_reconstruct(
      project,
      @fs.read_file(args[2]),
      image_path=args[2],
      source~,
    )
  }
  if command == "photo" {
    if args.length() != 4 {
      fail(usage())
    }
    let manifest = @json.parse(read_text(args[3]))
    if @fs.file_size(args[2]) > 64L * 1024L * 1024L {
      fail("Image exceeds 64 MiB")
    }
    let bytes = @fs.read_file(args[2])
    return @investigation.photo_report(manifest, bytes, image_path=args[2])
  }
  let board = @investigation.Board::parse(read_text(args[2]), path=args[2])
  if command == "neighborhood" && (args.length() == 4 || args.length() == 5) {
    return @investigation.Copper::new(board).neighborhood(args[3:].to_owned())
  }
  if command == "route-profile" && args.length() == 7 {
    return route_profile(
      board,
      args[3],
      integer(args[4]),
      integer(args[5]),
      integer(args[6]),
    )
  }
  if command == "revision" && args.length() == 4 {
    return board.compare_revision(
      @investigation.Board::parse(read_text(args[3]), path=args[3]),
    )
  }
  if command == "experiment" && args.length() == 4 {
    return @investigation.Copper::new(board).uart_experiment(args[3])
  }
  if command == "experiment" && args.length() == 6 {
    return @investigation.Copper::new(board).experiment(
      args[4],
      args[3],
      integer(args[5]),
    )
  }
  if command == "experiment" && args.length() == 8 {
    return @investigation.Copper::new(board)
      .workspace()
      .experiment(
        args[4],
        args[3],
        integer(args[5]),
        integer(args[6]),
        integer(args[7]),
      )
  }
  if command == "review-index" && args.length() == 4 {
    return @investigation.Copper::new(board).review_index(
      @json.parse(read_text(args[3])),
    )
  }
  if command == "locate" && args.length() >= 5 {
    return @investigation.Copper::new(board).locate(
      args[3],
      args[4:].map(id => { "uuid": id }),
    )
  }
  if command == "summary" && args.length() == 3 {
    return board.summary()
  }
  if command == "catalog" && args.length() == 3 {
    return @investigation.Copper::new(board).catalog()
  }
  if command == "coverage" && args.length() == 3 {
    return @investigation.Copper::new(board).coverage()
  }
  if command == "audit" && args.length() == 3 {
    return @investigation.Copper::new(board).audit()
  }
  if command == "schematic" && args.length() == 4 {
    return @investigation.Copper::new(board).schematic(args[3])
  }
  if command == "inspect" && (args.length() == 5 || args.length() == 7) {
    let start = if args.length() == 7 { integer(args[5]) } else { -1 }
    let finish = if args.length() == 7 { integer(args[6]) } else { -1 }
    return @investigation.Copper::new(board).inspect(
      args[3],
      args[4],
      start~,
      finish~,
    )
  }
  if command == "continuity" && args.length() == 4 {
    return @investigation.Copper::new(board).continuity(args[3])
  }
  if command == "evidence" && args.length() == 5 {
    return board.evidence(integer(args[3]), integer(args[4]))
  }
  if args.length() != 4 && args.length() != 6 {
    fail(usage())
  }
  let offset = if args.length() == 6 { integer(args[4]) } else { 0 }
  let limit = if args.length() == 6 { integer(args[5]) } else { 50 }
  match command {
    "search" => board.search(args[3], offset~, limit~)
    "component" => board.component(args[3], offset~, limit~)
    "net" => board.net(args[3], offset~, limit~)
    _ => fail(usage())
  }
}

///|
fn main {
  try {
    let args = @env.args()
    if args.length() == 4 && args[1] == "svg" {
      println(
        @investigation.Board::parse(read_text(args[2]), path=args[2]).net_svg(
          args[3],
        ),
      )
    } else {
      println(run(args).stringify())
    }
  } catch {
    @investigation.Invalid(message) => {
      let result : Json = {
        "schema": "moonwatt.pcb-investigation.v1",
        "error": message,
      }
      println(result.stringify())
      @env.exit(1)
    }
    error => {
      let result : Json = {
        "schema": "moonwatt.pcb-investigation.v1",
        "error": error.to_string(),
      }
      println(result.stringify())
      @env.exit(1)
    }
  }
}
