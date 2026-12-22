///|
fn row(cells : Array[String]) -> String {
  cells.map(s => "\"" + s.replace_all(old="\"", new="\"\"") + "\"").join(",") +
  "\n"
}

///|
/// Top-side SMT service only. The board coordinate datum is the upper
/// left corner. JLC / Gerber positive Y points up, rotation is CCW.
fn assembly(ps : Array[@t1.Part]) -> (String, String) {
  let bom = StringBuilder()
  let cpl = StringBuilder()
  bom.write_string(
    row(["Comment", "Designator", "Footprint", "Manufacturer Part Number"]),
  )
  cpl.write_string(row(["Designator", "Mid X", "Mid Y", "Layer", "Rotation"]))
  let groups : Map[String, Array[String]] = Map([])
  let model : Map[String, @t1.Part] = Map([])
  for p in ps {
    if p.fit != "FIT" || p.pads[0].drill != 0 {
      continue
    }
    let angle = match p.footprint {
      "SOIC8" => 270
      "SOT23" => 90
      "SOT23_5" | "SOT23_6" => 0
      _ => if p.pads[0].y < p.y { 270 } else { 0 }
    }
    cpl.write_string(row([p.id, mm(p.x), mm(-p.y), "Top", angle.to_string()]))
    groups.get_or_init(p.mpn, () => []).push(p.id)
    model[p.mpn] = p
  }
  for mpn, refs in groups {
    let p = model[mpn]
    bom.write_string(row([p.value, refs.join(","), p.footprint, mpn]))
  }
  (bom.to_string(), cpl.to_string())
}

///|
fn bom(
  ps : Array[@t1.Part],
  rev~ : String = "B",
  width~ : Int32 = @t1.WIDTH,
  height~ : Int32 = @t1.HEIGHT,
) -> String {
  let out = StringBuilder()
  out.write_string(
    row([
      "Status", "Qty", "Reference", "Function / value", "Candidate MPN", "Land / interface",
      "Scope",
    ]),
  )
  let groups : Map[String, Array[String]] = Map([])
  let first : Map[String, @t1.Part] = Map([])
  for p in ps {
    if p.fit == "BARE" {
      continue
    }
    let key = p.mpn + "|" + p.fit + "|" + p.value
    if !groups.contains(key) {
      groups[key] = []
      first[key] = p
    }
    groups[key].push(p.id)
  }
  for key, refs in groups {
    let p = first[key]
    out.write_string(
      row([
        p.fit,
        refs.length().to_string(),
        refs.join(" "),
        p.value,
        p.mpn,
        p.footprint,
        if (rev == "P" || rev == "O") && (p.id == "RP00" || p.id == "RP01") {
          "PCB - screen RP00/RP01 ratio within 0.05% of 3600/4990 over temperature"
        } else {
          "PCB"
        },
      ]),
    )
  }
  for
    line in [
      [
        "REUSE", "1", "P1 P2 P3 P4", "Linux SOM", "Forlinx FET3588-C", "Confirm suffix and mate",
        "Assembly",
      ],
      [
        "RFQ",
        "1",
        "PCB",
        "\{mm(width)} x \{mm(height)} x 1.6 mm",
        "T1-" + rev,
        if s_layout(rev) {
          "HOLD 6-layer 1.6 mm ENIG - 0.40/0.20 and 0.45/0.20 vias + 0.60/0.30 thermal - confirm stack, fill, cap and impedance coupons"
        } else if rev == "K" ||
          rev == "L" ||
          rev == "M" ||
          rev == "N" ||
          rev == "O" ||
          rev == "P" ||
          rev == "Q" ||
          rev == "R" {
          "HOLD JLC06161H-3313 6-layer 0.20 drill / 0.45 land mm - ENIG resin fill and cap - USB 90 ohm +/-10% TDR - J3 finished holes see contacts.csv"
        } else if rev == "J" {
          "HOLD 6-layer 0.20 drill / 0.45 land mm - U23 thermal grid - tenting subject to DFM or epoxy filled and capped - stackup TBD"
        } else if rev == "I" {
          "HOLD 6-layer epoxy filled and capped vias 0.20 drill / 0.45 land mm / stackup TBD"
        } else if onboard(rev) {
          "HOLD 8-layer capped vias / stackup TBD"
        } else {
          "JLC06161H-3313 / USB 90 ohm differential"
        },
        "Assembly",
      ],
      [
        "FIT", "6", "M1 M2 M4", "1x24 socket", "SSW-124-01-G-S", "2.54 mm", "Assembly",
      ],
      [
        "FIT", "4", "M1 M2", "1x24 pin strip", "TSW-124-07-G-S", "2.54 mm, bare Teensy",
        "Assembly",
      ],
      ["FIT", "2", "M3", "1x7 socket", "SSW-107-01-G-S", "2.54 mm", "Assembly"],
      [
        "FIT", "2", "M3", "1x7 pin strip", "TSW-107-07-G-S", "2.54 mm", "Assembly",
      ],
      [
        "HOLD", "1", "SOM", "Insulated sink + pad", "Forlinx OK3588-C 38x38x23 reference",
        "Check Z and independent chassis support", "Assembly",
      ],
      [
        "HOLD", "4", "H5-H8", "1.50 mm insulating spacer", "M2 ID 2.2 OD 3.5", "Match actual mated height",
        "Assembly",
      ],
      [
        "HOLD", "4", "H5-H8", "M2 through fastener set", "M2x8 + washer + nut", "Check thread and clearance",
        "Assembly",
      ],
      [
        "FIT", "1", "External", "12 V airflow", "Noctua NF-A4x10 FLX", "Separate protected supply and bracket",
        "Assembly",
      ],
      [
        "MATE", "2", "J1 J2", "12 V inputs", "VHR-2N", "Keep upstream fuses separate",
        "Harness",
      ],
      [
        "MATE", "4", "J1 J2", "VH terminal", "SVH-21T-P1.1", "Verify conductor and crimp",
        "Harness",
      ],
      [
        "MATE",
        "8",
        "J10-J15 J22 J25",
        "CAN",
        "XHP-3",
        if ps.any(p => p.id == "J10" && p.pads[0].x > p.x) {
          "Pins 1=L 2=H 3=GND. Front drawing left to right GND H L"
        } else {
          "L H GND"
        },
        "Harness",
      ],
      ["MATE", "1", "J4", "Debug", "XHP-4", "TX RX empty GND", "Harness"],
      ["MATE", "1", "J5", "IMU", "XHP-6", "3.3 V only", "Harness"],
      [
        "MATE", "33", "J4 J5 CAN", "XH terminal", "SXH-001T-P0.6", "Verify conductor and crimp",
        "Harness",
      ],
    ] {
    if onboard(rev) && line[2].has_prefix("M") {
      continue
    }
    out.write_string(row(line))
  }
  out.to_string()
}

///|
fn pinmap(ps : Array[@t1.Part]) -> String {
  let out = StringBuilder()
  out.write_string(
    row([
      "Ref", "Contact", "Pin / ELF source alias", "Carrier net", "Group", "Fit",
      "X mm", "Y mm",
    ]),
  )
  for p in ps {
    for a in p.pads {
      out.write_string(
        row([
          p.id,
          a.id,
          a.name,
          if a.net == "" {
            "NC"
          } else {
            a.net
          },
          p.group,
          p.fit,
          mm(a.x),
          mm(a.y),
        ]),
      )
    }
  }
  out.to_string()
}

///|
fn positions(ps : Array[@t1.Part]) -> String {
  let out = StringBuilder()
  out.write_string(
    row([
      "Ref", "Value", "Candidate MPN", "Land as drawn", "Fit", "X mm", "Y mm", "Height allocation mm",
      "Side",
    ]),
  )
  for p in ps {
    out.write_string(
      row([
        p.id,
        p.value,
        p.mpn,
        land_name(p),
        p.fit,
        mm(p.x),
        mm(p.y),
        mm(p.height),
        if @opt.rear(p) {
          "Bottom"
        } else {
          "Top"
        },
      ]),
    )
  }
  out.to_string()
}
