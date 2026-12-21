///|
/// Integer priority buckets for weighted A*. A label can be superseded,
/// but a settled cell is expanded at most once per branch. Bucket heads
/// are tagged with the search epoch instead of clearing them each time.
struct SFrontier {
  epoch : FixedArray[Int32]
  head : FixedArray[Int32]
  cells : Array[Int32]
  links : Array[Int32]
  mut run : Int32
  mut first : Int32
  mut last : Int32
}

///|
fn SFrontier::new() -> SFrontier {
  {
    epoch: FixedArray::make(262144, 0),
    head: FixedArray::make(262144, 0),
    cells: [],
    links: [],
    run: 0,
    first: 262144,
    last: 0,
  }
}

///|
fn SFrontier::reset(q : SFrontier) -> Unit {
  q.run += 1
  q.first = 262144
  q.last = 0
  q.cells.clear()
  q.links.clear()
}

///|
fn SFrontier::push(q : SFrontier, k : Int32, cost : Int32) -> Unit {
  let b = (cost / 4).min(262143)
  q.links.push(if q.epoch[b] == q.run { q.head[b] } else { -1 })
  q.epoch[b] = q.run
  q.head[b] = q.cells.length()
  q.cells.push(k)
  q.first = q.first.min(b)
  q.last = q.last.max(b)
}

///|
fn SFrontier::take(q : SFrontier) -> Int32 {
  while q.first <= q.last {
    let b = q.first
    if q.epoch[b] == q.run && q.head[b] >= 0 {
      let i = q.head[b]
      q.head[b] = q.links[i]
      return q.cells[i]
    }
    q.first += 1
  }
  -1
}
