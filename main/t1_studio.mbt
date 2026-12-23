///|
#derive(Eq)
struct UStudio {
  via : Int32
  spread : Int32
  cut : Int32
  mask : Bool
  coat : Bool
  silk : Bool
  print : Bool
  paste : Bool
  bodies : Bool
  labels : Bool
  som : Bool
  highlight : Bool
}

///|
fn u_defaults() -> UStudio {
  {
    via: -1,
    spread: 0,
    cut: 0,
    mask: true,
    coat: false,
    silk: true,
    print: false,
    paste: false,
    bodies: true,
    labels: false,
    som: false,
    highlight: true,
  }
}

///|
fn T1Desk::u_face(m : T1Desk) -> Int32 {
  if m.view == "board" && m.studio.spread > 0 {
    return m.studio.cut
  }
  if m.view != "board" {
    for i, l in @studio.foils {
      if l == m.layer {
        return i
      }
    }
  }
  if m.rear {
    5
  } else {
    0
  }
}

///|
fn T1Desk::u_change(m : T1Desk, msg : T1Msg) -> T1Desk {
  let a = m.studio
  match msg {
    SetT1("ambient", key) if m.t2 => {
      for value in [25, 40, 55, 70] {
        if key == value.to_string() {
          return { ..m, ambient: Some(value), }
        }
      }
      m
    }
    SetT1("pin-t2", address) if m.t2 => {
      let picked = m.u_change(SetT1("pad", address))
      { ..picked, view: "board", }
    }
    SetT1("trace-t2", net) if m.t2 => {
      let picked = m.u_change(SetT1("net", net))
      if picked.net != net {
        return m
      }
      {
        ..picked,
        view: "copper",
        layer: if picked.rear {
          "B.Cu"
        } else {
          "F.Cu"
        },
        studio: { ..picked.studio, highlight: true, },
      }
    }
    PickT1(id) if m.t2 &&
      (m.view == "bom" || (m.synthesis && m.view == "compare")) => {
      let picked = m.base_change(PickT1(id))
      { ..picked, view: "board", studio: { ..picked.studio, via: -1, }, }
    }
    SetT1("unpin", _) => { ..m, plot: { ..m.plot, pad: "", }, }
    SetT1("see-foil", layer) if @studio.foils.contains(layer) =>
      { ..m, view: "copper", layer, }
    SetT1("studio", key) => {
      let side = if m.rear { 5 } else { 0 }
      let studio = match key {
        "explode" =>
          { ..a, spread: if a.spread == 0 { 70 } else { 0 }, cut: side, }
        "mask" => { ..a, mask: !a.mask, }
        "coat" => { ..a, coat: !a.coat, }
        "silk" => { ..a, silk: !a.silk, }
        "print" => { ..a, print: !a.print, }
        "paste" => { ..a, paste: !a.paste, }
        "bodies" => { ..a, bodies: !a.bodies, }
        "labels" => { ..a, labels: !a.labels, }
        "som" => { ..a, som: !a.som, }
        "highlight" => { ..a, highlight: !a.highlight, }
        _ => a
      }
      { ..m, studio, }
    }
    SetT1("side", side) => {
      let rear = side == "back"
      {
        ..m,
        rear,
        layer: if rear {
          "B.Cu"
        } else {
          "F.Cu"
        },
        studio: { ..a, cut: if rear { 5 } else { 0 }, },
      }
    }
    SetT1("spread", value) => {
      let gap = @string.parse_int(value) catch { _ => return m }
      { ..m, studio: { ..a, spread: gap.clamp(min=20, max=100), }, }
    }
    SetT1("foil", layer) => {
      for i, l in @studio.foils {
        if l == layer {
          return { ..m, layer, studio: { ..a, cut: i, }, }
        }
      }
      m
    }
    SetT1("via", "-1") => { ..m, studio: { ..a, via: -1, }, }
    SetT1("via", value) => {
      let via = @string.parse_int(value) catch { _ => return m }
      guard m.design is Some(d) &&
        via >= 0 &&
        via < d.traces.length() &&
        d.traces[via].layer == "via" else {
        return m
      }
      let t = d.traces[via]
      let next = if m.net == t.net {
        m
      } else {
        m.base_change(SetT1("net", t.net))
      }
      guard next.net == t.net else { return m }
      { ..next, layer: m.layer, rear: m.rear, studio: { ..a, via, }, }
    }
    PickT1(_) | SetT1("pad" | "net", _) => {
      let next = m.base_change(msg)
      let by_net = msg is SetT1("net", _)
      if by_net && next.net == m.net {
        return m
      }
      if msg is PickT1(id) && id != next.selection {
        return m
      }
      if msg is SetT1("pad", addr) &&
        addr != next.selection + ":" + next.plot.pad {
        return m
      }
      let side = if next.rear { 5 } else { 0 }
      let same_part = msg is PickT1(_) && next.selection == m.selection
      let stay = by_net && (m.view == "copper" || m.view == "board")
      {
        ..next,
        plot: if same_part {
          m.plot
        } else {
          next.plot
        },
        rear: if stay {
          m.rear
        } else {
          next.rear
        },
        layer: if by_net {
          m.layer
        } else {
          @studio.foils[side]
        },
        studio: { ..a, via: -1, cut: if stay { a.cut } else { side }, },
      }
    }
    _ => m.base_change(msg)
  }
}

///|
fn T1Desk::u_scene(m : T1Desk) -> @studio.Scene? {
  guard m.rev == "U" &&
    m.design is Some(d) &&
    (m.view == "board" || m.view == "copper") else {
    return None
  }
  let a = m.studio
  let assembly = m.view == "board"
  Some({
    board_h: d.height(),
    legend: if m.synthesis {
      "T2 / " + m.t2_letter()
    } else if m.t2 {
      "T2"
    } else {
      "T1 / U"
    },
    parts: d.parts,
    tracks: d.traces,
    bores: Map::from_iter(
      d.bores
      .unwrap_or([])
      .iter()
      .map(b => (b.index, (b.first - 1, b.last - 1))),
    ),
    fills: m.fills.unwrap_or([]).map(z => (z.layer, z.net, z.d)),
    assembly,
    face: m.u_face(),
    rear: m.rear,
    spread: if assembly {
      a.spread
    } else {
      0
    },
    mask: if assembly {
      a.mask
    } else {
      a.coat
    },
    silk: if assembly {
      a.silk
    } else {
      a.print
    },
    paste: !assembly && a.paste,
    bodies: a.bodies,
    labels: a.labels,
    som: a.som,
    selection: m.selection,
    pin: m.plot.pad,
    net: if a.highlight {
      m.net
    } else {
      ""
    },
    via: a.via,
  })
}

///|
fn u_pick(key : String, value : String) -> Unit {
  let id = match key {
    "part" => "t1-pick"
    "via" | "foil" | "som" => "u-" + key
    _ => "t1-" + key
  }
  dispatch_input(by_id(id), value)
}

///|
fn u_share_url(m : T1Desk) -> String {
  let base = t1_plot_url(m)
  guard m.rev == "U" && m.design is Some(_) else { return base }
  base +
  "&ref=" +
  pcb_encode(m.selection) +
  "&net=" +
  pcb_encode(m.net) +
  (if m.plot.pad != "" { "&pad=" + pcb_encode(m.plot.pad) } else { "" }) +
  (if m.studio.via >= 0 { "&via=" + m.studio.via.to_string() } else { "" }) +
  (if m.view == "board" {
    (if m.rear { "&side=back" } else { "&side=front" }) +
    (if m.studio.spread > 0 {
      "&spread=" +
      m.studio.spread.to_string() +
      "&layer=" +
      @studio.foils[m.u_face()]
    } else {
      ""
    })
  } else {
    ""
  })
}
