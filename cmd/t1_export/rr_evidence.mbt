///|
/// Each missing measurement in SheetReview must have one matching
/// request. A simulated or catalogued value never supplies this record.
fn rr_requests() -> Array[(String, String, String)] {
  [
    (
      "实装模块版本、引脚复用与悬空条件", "P1–P4", "核对 FET3588-C 实装版次、触点表、NC 条件及启动后的复用寄存器转储",
    ),
    (
      "接口电平与绝对最大额定值", "U215 / J33", "核对 IO33 上拉、使能和故障网，提交各接口双向电平和上下电峰值限额表",
    ),
    (
      "负载端实测瞬态与偏压曲线", "J33 / FP10", "提交同步电压电流、负载阶跃和偏压曲线，核对各负载端电压窗口",
    ),
    (
      "实测眼图与时序", "J33 / R309", "核对正反插收发通道的夹具去嵌数据、眼图模板和时序裕量",
    ),
    (
      "负载与采样地间的实测噪声", "J33 / U215.2", "对照 GND 四针压降与采样地差分噪声，按接收端噪声预算判定",
    ),
    (
      "传导与辐射测试", "U203 / U204", "提交目标整机标准、最差负载频谱和限值余量",
    ),
    (
      "实机结温与环境边界", "J33 / U215", "记录八触点四线电阻、分流、插接次数、环境、壳温与结温估算边界，按锁定料号降额",
    ),
    (
      "反灌、预偏置和重启波形", "TP_PG0 / PG1", "提交 AUX5、FP10、PG0、FP18、PG1 冷启动与掉电同步波形，核对 EN 门限和次序",
    ),
    (
      "浪涌脉冲与器件安全工作区", "U6 / U215", "提交实测峰值、电流持续时间、温度与原厂 SOA 叠图",
    ),
    (
      "短路、反接与单点故障试验", "U215.3 / R302", "提交受控故障测试报告，确认限流、故障可观测性和复位策略",
    ),
    (
      "整机碰撞与装配公差", "J33 / P1–P4", "对照锁定连接器图纸与机壳公差叠加，验证插拔、固定及间隙",
    ),
    (
      "目标板厂工艺确认", "六层叠构", "提交板厂确认的铜厚、孔铜、阻抗券与截面报告，核对仿真输入",
    ),
    (
      "焊接工艺与首件验证", "U30 / J33", "比对 DRL8 钢网、Type-C 壳脚和实装首件 AOI 或 X 光报告",
    ),
    (
      "夹具可达性与故障覆盖", "TP_PG0 / J33", "提交测试点坐标、针床可达图和未覆盖网络例外清单",
    ),
    (
      "有效报价、库存及替代料", "BOM", "逐项匹配原厂订货号、供货数量、替代签核和有效期",
    ),
    (
      "启动配置与复位联调", "U30–U33", "核对 PG 链、启动绑带及多次冷启动和复位日志",
    ),
    (
      "整机满载功能、功耗与寿命", "T2-R", "按实际任务谱提交整机功耗、所有接口自检和耐久试验结果",
    ),
    (
      "FP10 启动浪涌与软启动实测", "U30 / TP_PG0", "提交 AUX5 浪涌、FP10 软启动及 PG0 波形，核对限流和启动顺序",
    ),
    (
      "实际偏压、温度与 ESR 对照", "CFB0 / CF05 / CF06", "提交实装批次阻抗曲线，在电压和温度角点重新计算稳压裕量",
    ),
    (
      "射频匹配、阻抗与天线实测", "U23 / LM1 / J6", "提交实装外壳与天线下校准的 S 参数及匹配记录",
    ),
  ]
}

///|
fn rr_ledgers(
  parts : Array[@t1.Part],
  dir : String,
  dual~ : Bool = false,
  switching~ : Bool = false,
) -> Unit raise {
  let parent = i_baseline(
      if dual {
        "public/t2-s/T2."
      } else if switching {
        "public/t2-r/T2."
      } else {
        "public/t2-q/T2."
      },
    ).parts
  guard parts ==
    (if dual {
      tt_parts(parent)
    } else if switching {
      ss_parts(parent)
    } else {
      rr_parts(parent)
    }) else {
    fail("R selection mismatch")
  }
  let r = @compiler.assembly_review(parent)
  let left = if dual { "S" } else if switching { "R" } else { "Q" }
  let right = if dual { "T" } else if switching { "S" } else { "R" }
  let sites = StringBuilder()
  sites.write_string(
    row([
      "Site",
      left + " status",
      right + " status",
      left + " value",
      right + " value",
      left + " MPN",
      right + " engineering MPN",
      "Disposition",
      "Review option",
      "Source",
    ]),
  )
  for i, p in parts {
    let q = parent[i]
    if p == q && p.fit != "HOLD" {
      continue
    }
    let (reason, option, source) = match p.id {
      "RP02" | "U30" =>
        (
          "PG0 static only / scope required", "", "https://www.ti.com/lit/ds/symlink/tps628503.pdf",
        )
      "J33" if dual =>
        (
          "Gen 2 dual SMT / HOLD for B12, pegs, shell slots, edge, 8-contact Kelvin and aged mating pair",
          "", "https://cdn.amphenol-cs.com/media/wysiwyg/files/drawing/10163749.pdf",
        )
      "U215" if dual =>
        (
          "B without discharge, never BD / HOLD for 1.5 A loss, short, leakage and lands",
          "", "https://www.sg-micro.com/rect/assets/1cd591fb-7a94-477c-80ab-cdb7ca421660/SGM2594.pdf",
        )
      "R301" if dual =>
        (
          "EN external pull-down / verify reset and GPIO drive", "", "https://www.sg-micro.com/rect/assets/1cd591fb-7a94-477c-80ab-cdb7ca421660/SGM2594.pdf",
        )
      "R315" | "R601" | "C601" if dual =>
        ("0.6 ratio / test VBUSDET impedance, thresholds and RC", "", "")
      "C279" | "C280" if dual =>
        (
          "DRP port / check height, C at 5 V, overshoot, inrush and detach", "",
          "",
        )
      "U215" if switching =>
        (
          "DBV5 / HOLD for EN at boot, FLT access, discharge with Rp, reverse blocking and thermal test",
          "", "https://www.ti.com/lit/ds/symlink/tps2069e.pdf",
        )
      "U215" =>
        (
          "Switch / verify thermal boundary and pinout", "", "https://www.sg-micro.com/rect/assets/61be143c-9c08-4804-b123-57db50d09072/SGM2588.pdf",
        )
      "J33" => ("Lock exact mating pair, current and resistance rating", "", "")
      _ =>
        match r.offers.get(p.id) {
          Some(o) => (o.action, o.offer.mpn, o.offer.url)
          None => ("Verify order code, ratings and mechanical drawing", "", "")
        }
    }
    sites.write_string(
      row([
        p.id,
        q.fit,
        p.fit,
        q.value,
        p.value,
        q.mpn,
        p.mpn,
        reason,
        option,
        source,
      ]),
    )
  }
  @fs.write_string_to_file(dir + "/T2.selection.csv", sites.to_string())
  let requests = StringBuilder()
  requests.write_string(
    row([
      "Check", "Site", "Evidence required", "State", "Sample", "Artifact", "Reviewer",
    ]),
  )
  for (key, site, need) in rr_requests() {
    let evidence = if dual && site == "U215 / J33" {
      need +
      "。实测高阻复位、双向插接、断开计时、未连接漏电和 VBUSDET，复核 SGM2594B 限流和故障输出"
    } else if switching && site == "U215 / J33" {
      need +
      "。复核 R301 启动态、未连接时的 VBUS 对地阻抗和端口角色对应的有效电容"
    } else {
      need
    }
    requests.write_string(
      row([
        key,
        if dual && site == "T2-R" {
          "T2-T"
        } else if switching && site == "T2-R" {
          "T2-S"
        } else {
          site
        },
        evidence,
        "unknown",
        "",
        "",
        "",
      ]),
    )
  }
  @fs.write_string_to_file(dir + "/T2.evidence.csv", requests.to_string())
}
