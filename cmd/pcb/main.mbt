///|
fn usage() -> String {
  let help =
    #|MoonWatt PCB investigation (read only)
    #|  pcb summary BOARD.kicad_pcb
    #|  pcb search BOARD.kicad_pcb TERM [OFFSET LIMIT]
    #|  pcb component BOARD.kicad_pcb REFERENCE [OFFSET LIMIT]
    #|  pcb net BOARD.kicad_pcb NET_NAME [OFFSET LIMIT]
    #|  pcb continuity BOARD.kicad_pcb NET_NAME
    #|  pcb catalog BOARD.kicad_pcb
    #|  pcb coverage BOARD.kicad_pcb
    #|  pcb audit BOARD.kicad_pcb
    #|  pcb schematic BOARD.kicad_pcb NET_NAME
    #|  pcb inspect BOARD.kicad_pcb NET_NAME LAYER_OR_All
    #|  pcb svg BOARD.kicad_pcb NET_NAME
    #|  pcb evidence BOARD.kicad_pcb START_UTF16 END_UTF16
    #|  pcb photo IMAGE MANIFEST.json
    #|  pcb reconstruct IMAGE PROJECT.json [BOARD.kicad_pcb]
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
fn run(args : Array[String]) -> Json raise {
  if args.length() < 3 {
    fail(usage())
  }
  let command = args[1]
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
  if command == "inspect" && args.length() == 5 {
    return @investigation.Copper::new(board).inspect(args[3], args[4])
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
