///|
using @host {
  type V,
  v,
  p,
  g,
  c,
  run,
  present,
  put,
  at,
  s,
  n,
  int,
  number,
  yes,
  same,
  obj,
  items,
  list,
  construct,
  wait_for,
}

///|
fn node_module(name : String) -> V {
  let proc = g("process")
  let modules = c(proc, "getBuiltinModule", [v("module")])
  let base = c(proc, "cwd", []).to_string() + "/package.json"
  let load = c(modules, "createRequire", [v(base)])
  load.apply([v(name)])
}

///|
fn binding(name : String, source : String) -> V {
  let value = g(name)
  if present(value) {
    value
  } else {
    node_module(source)
  }
}

///|
let engine : V = binding("MoonRend", "./web/moonrend-v1.mjs")

///|
fn make(key : String, args : FixedArray[V]) -> V {
  engine.new_with_string(key, args)
}

///|
fn blank(key : String) -> V {
  make(key, [])
}

///|
fn vec(x : Double, y : Double, z : Double) -> V {
  make("Vector3", [v(x), v(y), v(z)])
}

///|
fn position(o : V) -> V {
  p(o, "position")
}

///|
fn rotate(o : V, axis : String, radians : Double) -> Unit {
  put(p(o, "rotation"), axis, radians)
}

///|
fn data(o : V) -> V {
  p(o, "userData")
}

///|
fn set_xyz(o : V, x : Double, y : Double, z : Double) -> Unit {
  run(o, "set", [v(x), v(y), v(z)])
}

///|
fn place(o : V, x : Double, y : Double, z : Double) -> Unit {
  set_xyz(position(o), x, y, z)
}

///|
fn add(o : V, child : V) -> Unit {
  run(o, "add", [child])
}

///|
fn visit(o : V, fn_ : (V) -> Unit) -> Unit {
  run(o, "traverse", [v(fn_)])
}

///|
fn mesh(geometry : V, material : V) -> V {
  make("Mesh", [geometry, material])
}

///|
fn registry() -> V {
  let empty : @js.Nullable[V] = @js.Nullable::null()
  c(g("Object"), "create", [v(empty)])
}
