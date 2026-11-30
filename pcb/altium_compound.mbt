///|
/// Read-only Compound File Binary container. No vendor code or executable data
/// is loaded. Stream names and byte ranges are checked before every traversal.
pub struct Altium {
  priv bytes : Bytes
  priv sector_size : Int32
  priv fat : Array[Int32]
  priv mini_fat : Array[Int32]
  priv mini_stream : Bytes
  priv streams : Map[String, (Int32, Int32)]
}

///|
fn le16(b : Bytes, p : Int32) -> Int32 raise InvestigationError {
  if p < 0 || p > b.length() - 2 {
    raise Invalid("Truncated CFB integer")
  }
  b[p].to_int() + b[p + 1].to_int() * 256
}

///|
fn le32(b : Bytes, p : Int32) -> Int32 raise InvestigationError {
  if p < 0 || p > b.length() - 4 {
    raise Invalid("Truncated CFB integer")
  }
  le16(b, p) | (le16(b, p + 2) << 16)
}

///|
fn cfb_chain(
  data : Bytes,
  size : Int32,
  fat : Array[Int32],
  first : Int32,
  length : Int32?,
) -> Bytes raise InvestigationError {
  let chunks : Array[Bytes] = []
  let seen : Map[Int32, Bool] = Map([])
  let mut id = first
  let mut total = 0
  while id != -2 {
    if id < 0 ||
      id >= fat.length() ||
      seen.contains(id) ||
      id > data.length() / size - 1 {
      raise Invalid("Invalid or cyclic CFB allocation chain")
    }
    seen[id] = true
    let start = id * size
    if start > data.length() - size {
      raise Invalid("CFB sector outside file")
    }
    chunks.push(data[start:start + size].to_owned())
    total += size
    if total > 67108864 {
      raise Invalid("CFB stream exceeds 64 MiB")
    }
    id = fat[id]
  }
  let n = length.unwrap_or(total)
  if n < 0 || n > total || total - n >= size {
    raise Invalid("CFB chain length mismatch")
  }
  Bytes::makei(n, i => chunks[i / size][i % size])
}

///|
/// Parse CFB v3/v4, including FAT, DIFAT, mini-FAT and the directory tree.
pub fn Altium::parse(bytes : Bytes) -> Altium raise InvestigationError {
  if bytes.length() < 512 ||
    bytes.length() > 67108864 ||
    bytes[0:8] != b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1" {
    raise Invalid("Expected an Altium CFB file, at most 64 MiB")
  }
  let major = le16(bytes, 26)
  let shift = le16(bytes, 30)
  if le16(bytes, 28) != 65534 ||
    !((major == 3 && shift == 9) || (major == 4 && shift == 12)) ||
    le16(bytes, 32) != 6 ||
    le32(bytes, 56) != 4096 {
    raise Invalid("Unsupported CFB header")
  }
  let size = 1 << shift
  let data = bytes[size:].to_owned()
  let sector_count = data.length() / size
  let fat_ids : Array[Int32] = []
  for i in 0..<109 {
    let id = le32(bytes, 76 + i * 4)
    if id >= 0 {
      fat_ids.push(id)
    }
  }
  let mut next = le32(bytes, 68)
  let seen : Map[Int32, Bool] = Map([])
  let difat_count = le32(bytes, 72)
  if difat_count < 0 || difat_count > sector_count {
    raise Invalid("Invalid DIFAT count")
  }
  for _ in 0..<difat_count {
    if next < 0 || next >= sector_count || seen.contains(next) {
      raise Invalid("Invalid CFB DIFAT")
    }
    seen[next] = true
    let start = next * size
    for i in 0..<(size / 4 - 1) {
      let id = le32(data, start + i * 4)
      if id >= 0 {
        fat_ids.push(id)
      }
    }
    next = le32(data, start + size - 4)
  }
  if fat_ids.length() != le32(bytes, 44) {
    raise Invalid("CFB FAT count mismatch")
  }
  let fat : Array[Int32] = []
  for id in fat_ids {
    if id < 0 || id >= sector_count {
      raise Invalid("CFB FAT outside file")
    }
    for i in 0..<(size / 4) {
      fat.push(le32(data, id * size + i * 4))
    }
  }
  let directory = cfb_chain(data, size, fat, le32(bytes, 48), None)
  let mini_table = if le32(bytes, 64) == 0 {
    b""
  } else {
    cfb_chain(data, size, fat, le32(bytes, 60), Some(le32(bytes, 64) * size))
  }
  let mini_fat = Array::makei(mini_table.length() / 4, i => {
    le32(mini_table, i * 4)
  })
  let entries = directory.length() / 128
  if entries == 0 || directory[66] != 5 {
    raise Invalid("CFB root entry missing")
  }
  fn entry_size(id : Int32) -> Int32 raise InvestigationError {
    if le32(directory, id * 128 + 124) != 0 {
      raise Invalid("CFB stream too large")
    }
    let n = le32(directory, id * 128 + 120)
    if n < 0 || n > 67108864 {
      raise Invalid("CFB stream size invalid")
    }
    n
  }
  let mini_stream = cfb_chain(
    data,
    size,
    fat,
    le32(directory, 116),
    Some(entry_size(0)),
  )
  let streams : Map[String, (Int32, Int32)] = Map([])
  let visited : Map[Int32, Bool] = Map([])
  let queue = [(le32(directory, 76), "")]
  while !queue.is_empty() {
    let (id, prefix) = queue.pop().unwrap()
    if id == -1 {
      continue
    }
    if id < 0 || id >= entries || visited.contains(id) {
      raise Invalid("Invalid CFB directory tree")
    }
    visited[id] = true
    let p = id * 128
    let len = le16(directory, p + 64)
    if len < 2 || len > 64 || len % 2 != 0 {
      raise Invalid("Invalid CFB stream name")
    }
    let name = StringBuilder()
    for i in 0..<(len / 2 - 1) {
      let c = le16(directory, p + i * 2)
      if c == 0 || c == 47 || (c >= 0xd800 && c <= 0xdfff) {
        raise Invalid("Unsupported CFB stream name")
      }
      name.write_char(c.unsafe_to_char())
    }
    let path = prefix + name.to_string()
    queue.push((le32(directory, p + 68), prefix))
    queue.push((le32(directory, p + 72), prefix))
    match directory[p + 66] {
      1 => queue.push((le32(directory, p + 76), path + "/"))
      2 => {
        if streams.contains(path) {
          raise Invalid("Duplicate CFB stream")
        }
        streams[path] = (le32(directory, p + 116), entry_size(id))
      }
      _ => raise Invalid("Invalid CFB directory entry type")
    }
  }
  { bytes, sector_size: size, fat, mini_fat, mini_stream, streams, }
}

///|
/// Names are exact CFB storage/stream paths, for example `Board6/Data`.
pub fn Altium::names(self : Altium) -> Array[String] {
  let names = self.streams.keys().collect()
  names.sort()
  names
}

///|
/// Original stream bytes; absent, truncated or cyclic streams fail explicitly.
pub fn Altium::stream(
  self : Altium,
  name : String,
) -> Bytes raise InvestigationError {
  let (first, size) = self.streams
    .get(name)
    .unwrap_or_else(() => raise Invalid("Missing Altium stream: " + name))
  if size == 0 {
    return b""
  }
  if size < 4096 {
    cfb_chain(self.mini_stream, 64, self.mini_fat, first, Some(size))
  } else {
    cfb_chain(
      self.bytes[self.sector_size:].to_owned(),
      self.sector_size,
      self.fat,
      first,
      Some(size),
    )
  }
}

///|
fn altium_text(bytes : Bytes) -> String {
  @utf8.decode(bytes) catch {
    _ => String::from_iter(bytes.iter().map(b => b.to_int().unsafe_to_char()))
  }
}

///|
fn altium_properties(bytes : Bytes) -> Map[String, String] {
  let result : Map[String, String] = Map([])
  let mut start = 0
  for p in 0..<=bytes.length() {
    if p == bytes.length() || bytes[p] == 124 || bytes[p] == 0 {
      let field = bytes[start:p].to_owned()
      if field.find(b"=") is Some(eq) {
        let key = altium_text(field[:eq].to_owned())
        result[key] = altium_text(field[eq + 1:].to_owned())
          .trim(chars="\r\n")
          .to_owned()
      }
      start = p + 1
    }
  }
  let overrides : Array[(String, String)] = []
  for k, v in result {
    if k.has_prefix("%UTF8%") {
      overrides.push((k[6:].to_owned(), v))
    }
  }
  for (k, v) in overrides {
    result[k] = v
  }
  result
}

///|
/// Altium length-prefixed parameter records. Binary records retain their index
/// as an empty map, so schematic OwnerIndex references cannot shift.
pub fn Altium::records(
  self : Altium,
  name : String,
) -> Array[Map[String, String]] raise InvestigationError {
  let bytes = self.stream(name)
  let records = []
  let mut p = 0
  while p < bytes.length() {
    let word = le32(bytes, p)
    let length = word & 0xffffff
    if length == 0 ||
      length > bytes.length() - p - 4 ||
      records.length() > 200000 {
      raise Invalid("Invalid Altium record length")
    }
    records.push(
      if (word & -16777216) == 0 {
        altium_properties(bytes[p + 4:p + 4 + length].to_owned())
      } else {
        Map([])
      },
    )
    p += 4 + length
  }
  records
}
