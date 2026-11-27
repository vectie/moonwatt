///|
test "every guided reference has known endpoints and passes the static checker" {
  for lesson in @moonwatt.missions() {
    assert_eq(@moonwatt.validate(lesson.nodes, lesson.wires), [])
    assert_true(@moonwatt.ready(lesson, lesson.nodes, lesson.wires))
  }
}

///|
test "ELF lesson uses the verified physical P26 pins and separate motor power" {
  let lesson = @moonwatt.mission(0)
  assert_eq(lesson.nodes.length(), 5)
  assert_true(@moonwatt.connected(lesson.wires, "elf.P1", "bus.3V3"))
  assert_true(@moonwatt.connected(lesson.wires, "elf.P8", "bus.TX"))
  assert_true(@moonwatt.connected(lesson.wires, "elf.P10", "bus.RX"))
  assert_true(@moonwatt.connected(lesson.wires, "elf.P6", "pan.GND"))
  assert_true(!@moonwatt.connected(lesson.wires, "elf.P1", "pan.VMOTOR"))
  assert_true(!@moonwatt.connected(lesson.wires, "elf.P8", "pan.DATA"))
  assert_true(!@moonwatt.ready(lesson, lesson.nodes, []))
}

///|
test "a short through an intermediate pin is rejected" {
  let nodes : Array[@moonwatt.Node] = [
    { id: "elf", kind: "elf", },
    { id: "bus", kind: "interface", },
  ]
  let wires : Array[@moonwatt.Wire] = [
    { a: "elf.P1", b: "bus.3V3", },
    { a: "bus.3V3", b: "elf.P6", },
  ]
  assert_true(!@moonwatt.validate(nodes, wires).is_empty())
}

///|
test "motor supply on ELF logic and direct 5 V UART into 3.3 V are rejected" {
  let lesson = @moonwatt.mission(0)
  assert_true(
    !@moonwatt.validate(lesson.nodes, [{ a: "power.V+", b: "elf.P1", }]).is_empty(),
  )
  assert_true(
    !@moonwatt.validate(lesson.nodes, [{ a: "pan.VMOTOR", b: "elf.P8", }]).is_empty(),
  )
  let mixed = @moonwatt.mission(8)
  assert_true(
    !@moonwatt.validate(mixed.nodes, [{ a: "b.TX", b: "b2.RX", }]).is_empty(),
  )
}

///|
test "outputs conflict and unknown endpoints fail closed" {
  let nodes : Array[@moonwatt.Node] = [
    { id: "a", kind: "uno", },
    { id: "b", kind: "uno", },
  ]
  assert_true(
    !@moonwatt.validate(nodes, [{ a: "a.TX", b: "b.TX", }]).is_empty(),
  )
  assert_true(
    !@moonwatt.validate(nodes, [{ a: "missing.pin", b: "a.RX", }]).is_empty(),
  )
}

///|
test "net traversal handles cycles and reversed wires" {
  let wires : Array[@moonwatt.Wire] = [
    { a: "a", b: "b", },
    { a: "c", b: "b", },
    { a: "c", b: "a", },
  ]
  assert_eq(@moonwatt.net(wires, "a").length(), 3)
  assert_true(@moonwatt.connected(wires, "c", "a"))
  assert_true(!@moonwatt.connected(wires, "a", "d"))
}

///|
test "missing robot figures stay missing" {
  assert_eq(@moonwatt.boards().length(), 8)
  assert_eq(@moonwatt.robots().length(), 10)
  assert_eq(@moonwatt.robot("optimus").speed, -1)
  assert_eq(@moonwatt.robot("g1").dof, 23)
}

///|
test "ELF anatomy describes the photographed carrier rather than an AVR board" {
  let parts = @moonwatt.board_parts_for("elf")
  assert_eq(parts.length(), 8)
  assert_eq(parts[0], "FET3588 core module")
  assert_eq(parts[7], "Separate antenna panel")
  assert_true(!parts.contains("Analog inputs"))
  assert_eq(@moonwatt.board_parts_for("uno"), @moonwatt.board_parts())
}
