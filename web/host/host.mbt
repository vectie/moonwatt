///|
pub type V = @js.Value

///|
pub fn[T] v(value : T) -> V {
  @js.Value::cast_from(value)
}

///|
pub fn p(obj : V, key : String) -> V {
  if present(obj) {
    obj.get_with_string(key)
  } else {
    obj
  }
}

///|
pub fn g(key : String) -> V {
  p(@js.globalThis, key)
}

///|
pub fn present(obj : V) -> Bool {
  !obj.is_null() && !obj.is_undefined()
}

///|
pub fn c(obj : V, key : String, args : FixedArray[V]) -> V {
  obj.apply_with_string(key, args)
}

///|
pub fn run(obj : V, key : String, args : FixedArray[V]) -> Unit {
  ignore(c(obj, key, args))
}

///|
pub fn[T] put(obj : V, key : String, value : T) -> Unit {
  obj.set_with_string(key, value)
}

///|
pub fn at(obj : V, index : Int32) -> V {
  obj.get_with_index(index)
}

///|
pub fn s(obj : V, key : String) -> String {
  let x = p(obj, key)
  if present(x) {
    x.to_string()
  } else {
    ""
  }
}

///|
pub fn number(x : V) -> Double {
  if present(x) {
    c(@js.globalThis, "Number", [x]).cast()
  } else {
    0
  }
}

///|
pub fn n(obj : V, key : String) -> Double {
  number(p(obj, key))
}

///|
pub fn int(obj : V, key : String) -> Int32 {
  n(obj, key).to_int()
}

///|
pub fn yes(obj : V, key : String) -> Bool {
  c(@js.globalThis, "Boolean", [p(obj, key)]).cast()
}

///|
pub fn same(a : V, b : V) -> Bool {
  c(g("Object"), "is", [a, b]).cast()
}

///|
pub fn obj(values : Map[String, V]) -> V {
  let o : V = @js.Object::new().0
  for k, x in values {
    put(o, k, x)
  }
  o
}

///|
pub fn items(x : V) -> Array[V] {
  if !present(x) {
    return []
  }
  Array::makei(int(x, "length"), i => at(x, i))
}

///|
pub fn list(data : Array[V]) -> V {
  v(FixedArray::makei(data.length(), i => data[i]))
}

///|
pub fn construct(key : String, args : FixedArray[V]) -> V {
  @js.globalThis.new_with_string(key, args)
}

///|
pub async fn wait_for(value : V) -> V {
  let promise : @js.Promise[V] = value.cast()
  promise.wait()
}
