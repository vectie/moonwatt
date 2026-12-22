///|
/// All dimensions are in µm. Each supply row gives net, driver, input,
/// mV, local mA, assumed efficiency percent and thermal resistance K/W.
#derive(Eq, FromJson, ToJson)
pub(all) struct Spec {
  board : String
  core : String
  width : Int32
  height : Int32
  layers : Int32
  control_hz : Int32
  features : Map[String, Array[String]]
  substitutes : Map[String, Array[String]]
  links : Array[Array[String]]
  movable : Array[String]
  max_move : Int32
  signals : Array[String]
  max_skew_mm : Double
  ambient_c : Int32
  limit_c : Int32
  rails : Array[(String, String, String, Int32, Int32, Int32, Int32)]
  weights : Weights
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) struct Weights {
  mm : Double
  via : Double
  part : Double
  corner : Double
}

///|
pub(all) struct Design {
  parts : Array[@t1.Part]
  by_ref : Map[String, @t1.Part]
  pins : Map[String, @t1.Pad]
  nets : Map[String, Array[String]]
  traces : Array[@t1.Track]
  planes : Array[@t1.Zone]
}

///|
pub fn index(
  parts : Array[@t1.Part],
  traces : Array[@t1.Track],
  planes : Array[@t1.Zone],
) -> Design raise {
  let by_ref = Map([])
  let pins = Map([])
  let nets = Map([])
  for p in parts {
    guard !by_ref.contains(p.id) else { fail("Duplicate component " + p.id) }
    by_ref[p.id] = p
    for a in p.pads {
      let key = p.id + ":" + a.id
      guard !pins.contains(key) else { fail("Duplicate pin " + key) }
      pins[key] = a
      if a.net != "" {
        nets.get_or_init(a.net, () => []).push(key)
      }
    }
  }
  for n, ids in nets {
    guard ids.length() >= 2 else { fail("Floating net " + n) }
  }
  for t in traces {
    guard nets.contains(t.net) &&
      t.width > 0 &&
      ["F.Cu", "In2.Cu", "In3.Cu", "B.Cu", "via"].contains(t.layer) else {
      fail("Invalid routing " + t.net)
    }
  }
  for z in planes {
    guard nets.contains(z.net) else { fail("Unknown plane " + z.net) }
  }
  { parts, by_ref, pins, nets, traces, planes, }
}

///|
pub fn Spec::validate(s : Spec, d : Design) -> Unit raise {
  guard s.board == "T2" &&
    s.core == "FET3588-C" &&
    s.control_hz == 400 &&
    s.width == 122000 &&
    s.height == 113000 &&
    s.layers == 6 else {
    fail("Unsupported module or stack contract")
  }
  guard s.weights.mm > 0 &&
    s.weights.part >= 0 &&
    s.weights.via >= 0 &&
    s.weights.corner >= 0 &&
    s.max_skew_mm > 0 &&
    s.max_skew_mm <= 0.25 &&
    s.max_move >= 0 else {
    fail("Invalid objective")
  }
  let used = Set([])
  let library = {
    "compute": ["P1", "P2", "P3", "P4"],
    "realtime": ["U20", "U21"],
    "fpga": ["U22"],
    "can": [
      "U10", "U11", "U12", "U13", "U14", "U15", "J10", "J11", "J12", "J13", "J14",
      "J15", "J22", "J25",
    ],
    "wireless": ["U23", "J6"],
    "imu": ["J5"],
    "ethernet": ["J30", "J31", "U207", "U407"],
    "usb_a": ["J3", "J32"],
    "usb_c": ["J33", "J34"],
    "hdmi": ["J35"],
    "display": ["J36"],
    "csi": ["J37", "J38"],
    "nvme": ["J39"],
    "audio": ["J40", "J41", "U217"],
  }
  guard s.features.length() == library.length() else {
    fail("Feature set is incompatible with this core")
  }
  for name, cells in library {
    guard s.features.get(name) is Some(ids) &&
      ids.length() == cells.length() &&
      ids.all(id => cells.contains(id)) else {
      fail("Missing capability " + name)
    }
    for id in ids {
      guard !used.contains(id) &&
        d.by_ref.get(id) is Some(p) &&
        p.fit != "DNP" &&
        p.pads.any(a => a.net != "") else {
        fail("Resource conflict " + id)
      }
      used.insert(id)
    }
  }
  let allowed = [
    "MON_TX", "RADIO_RX", "OBS_A", "OBS_B", "A_EVENT", "B_EVENT", "OBS_CS", "AB",
    "BA", "A_SWCLK", "A_SWDIO", "B_SWCLK", "B_SWDIO", "A_TX", "A_RX", "ESP_TX", "ESP_RX",
    "DEBUG_TX", "DEBUG_RX", "TCK", "TDI", "TMS", "TDO", "SSD_WAKE_L", "SSD_CLKREQ_L",
    "SSD_PERST_L",
  ]
  let unique = Set([])
  for n in s.signals {
    guard d.nets.contains(n) &&
      allowed.contains(n) &&
      !unique.contains(n) &&
      !s.rails.any(row => row.0 == n) else {
      fail("Invalid signal " + n)
    }
    unique.insert(n)
  }
  for id in s.movable {
    guard !used.contains(id) &&
      d.by_ref.get(id) is Some(p) &&
      id.has_prefix("R") &&
      p.pads.length() == 2 &&
      p.pads.all(a => {
        s.signals.contains(a.net) && a.drill == 0 && d.nets[a.net].length() == 2
      }) else {
      fail("Locked placement " + id)
    }
    used.insert(id)
  }
}

///|
/// Prefer stocked identities already in this assembly. A footprint match
/// cannot qualify current, derating or package height. Always emit HOLD.
pub fn select_parts(s : Spec, d : Design) -> Array[@t1.Part] raise {
  let out = d.parts.copy()
  for id, refs in s.substitutes {
    guard d.by_ref.get(id) is Some(p) && p.mpn.has_prefix("TBD ") else {
      fail("Locked BOM " + id)
    }
    let mut best : @t1.Part? = None
    let mut score = -1
    for item in refs {
      guard d.by_ref.get(item) is Some(q) &&
        q.footprint == p.footprint &&
        q.value == p.value &&
        !q.mpn.has_prefix("TBD") &&
        q.fit != "DNP" &&
        q.pads.length() == p.pads.length() else {
        continue
      }
      let k = d.parts.filter(a => a.mpn == q.mpn).length()
      if k > score {
        score = k
        best = Some(q)
      }
    }
    guard best is Some(q) else { fail("No compatible library candidate " + id) }
    for i, v in out {
      if v.id == id {
        out[i] = { ..p, mpn: q.mpn, fit: "HOLD", }
      }
    }
  }
  out
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Rail {
  net : String
  driver : String
  parent : String
  ma : Double
  loss_w : Double
  estimate_c : Double
}

///|
/// Reverse topological load propagation. Include converter losses once.
pub fn power(s : Spec, d : Design) -> Array[Rail] raise {
  let seen = Set([])
  let demand : Map[String, Double] = Map([])
  for (n, id, parent, mv, ma, eff, r) in s.rails {
    guard !seen.contains(n) &&
      mv > 0 &&
      ma >= 0 &&
      eff > 0 &&
      eff <= 100 &&
      r >= 0 &&
      (parent == "" || seen.contains(parent)) &&
      d.by_ref.get(id) is Some(p) &&
      (parent == "" || p.pads.any(a => a.net == parent)) else {
      fail("Invalid supply dependency " + n)
    }
    if !p.pads.any(a => a.net == n) {
      guard d.parts.any(q => {
        q.id.has_prefix("L") &&
        q.pads.any(a => a.net == n) &&
        q.pads.any(a => {
          a.net != "" && a.net != "GND" && p.pads.any(b => b.net == a.net)
        })
      }) else {
        fail("Undriven rail " + n)
      }
    }
    seen.insert(n)
    demand[n] = mv.to_double() * ma.to_double() / 1000000
  }
  guard [
    "SOM12", "CTRL_IN", "CTRL12", "AUX5", "RT5", "FP10", "FP18", "FP33", "LOGIC33",
    "HOST33", "IO5", "IO33", "IO18", "VCC1V2_CAM", "VCC2V8_CAM", "VCC1V8_CAM", "VCC_1V8_CODEC",
    "VCC_3V3_CODEC",
  ].all(n => seen.contains(n)) else {
    fail("Incomplete power budget")
  }
  let out = []
  for i = s.rails.length() - 1; i >= 0; i = i - 1 {
    let (n, id, parent, mv, _, eff, r) = s.rails[i]
    let w = demand[n]
    let input = w * 100 / eff.to_double()
    let loss = input - w
    let temp = s.ambient_c.to_double() + loss * r.to_double()
    let ma = w * 1000000 / mv.to_double()
    guard temp <= s.limit_c.to_double() &&
      (!(id == "U1" || id == "U2") || ma <= 2000) else {
      fail("Supply budget " + n)
    }
    if parent != "" {
      demand[parent] += input
    }
    out.push(Rail::{
      net: n,
      driver: id,
      parent,
      ma,
      loss_w: loss,
      estimate_c: temp,
    })
  }
  out.rev_in_place()
  out
}
