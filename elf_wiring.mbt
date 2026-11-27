///|
/// Logical module boundary contacts use carrier numbering. They do not claim
/// Forlinx SOM designators, BGA balls, internal rails or population values.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct ElfContact {
  carrier : String
  number : String
  net : String
  role : String
  destination : String
}

///|
pub fn elf_net_role(net : String) -> String {
  if net == "" {
    "Unassigned in carrier"
  } else if net == "GND" {
    "Ground"
  } else if net == "VCC12V_DCIN" {
    "12 V module input"
  } else if net.has_prefix("VCC") {
    "Power rail"
  } else {
    "Signal"
  }
}

///|
/// Functional inference only. No pin-exact IC wiring or behavioral simulation.
pub fn elf_internal_destination(net : String) -> String {
  if net == "" {
    "Unknown: no carrier net"
  } else if net == "GND" {
    "Module ground plane; internal pads unknown"
  } else if net == "VCC12V_DCIN" {
    "Inferred: module input protection / DC-DC stage; never a direct RK806 or SoC supply"
  } else if net == "CARRIER_EN" || net == "RESET_L" {
    "Inferred: module sequencing / reset domain; circuitry unknown"
  } else {
    "Inferred: RK3588 peripheral domain; BGA ball, mux and I/O rail unverified"
  }
}

///|
/// All 400 electrical contacts, including unnamed pads (not assumed NC).
pub fn elf_contacts() -> Array[ElfContact] {
  let result = []
  for id in ["P1", "P2", "P3", "P4"] {
    if hardware_component(id) is Some(c) {
      for n in 1..<=100 {
        for pin in c.pins {
          if pin.number == n.to_string() {
            result.push({
              carrier: id,
              number: pin.number,
              net: pin.net,
              role: elf_net_role(pin.net),
              destination: elf_internal_destination(pin.net),
            })
          }
        }
      }
    }
  }
  result
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct RobotBoardModule {
  name : String
  connection : String
  requirement : String
  status : String
}

///|
/// Proposal interfaces are intentionally independent of the ELF/ECB netlists.
pub fn robot_board_modules(target : String) -> Array[RobotBoardModule] {
  [
    {
      name: "Compute carrier",
      connection: "FET3588-C + Ethernet + USB 3 + M.2",
      requirement: "Reuse the SOM and keep DDR/eMMC on it. Reserve a replaceable compute module; qualify workload latency, camera throughput and cooling before choosing the walking compute path.",
      status: "Proposed common module",
    },
    {
      name: "Sensor hub",
      connection: "Timestamped IMU + trigger inputs + camera sync",
      requirement: "Separate real-time sensor timestamping from Linux. Front RGB-D and two wrist cameras need a measured USB/CSI bandwidth and power budget. ELF currently exposes two distinct CSI connectors; do not promise three native CSI cameras.",
      status: "Proposed common module",
    },
    {
      name: "Independent supervisor",
      connection: "Hardwired inhibit + watchdog + fault latch",
      requirement: "Actuator enable defaults off. A stale command, brownout or lost heartbeat latches inhibition. Boot/reconnect must not replay targets; preserve durable audit and fresh-feedback gates.",
      status: "Proposed common module; hardware validation required",
    },
    if target == "e1" {
      {
        name: "E1 integration",
        connection: "Dedicated Ethernet to existing E1 controller",
        requirement: "Keep the commissioned body controller and its DDS interface. The new carrier is an accessory compute/sensor host, not a replacement motor controller.",
        status: "Existing architecture; new carrier integration proposed",
      }
    } else {
      {
        name: "T1 real-time controller",
        connection: "Ethernet host link + four CAN-FD buses",
        requirement: "Proposed allocation: left leg, right leg, left arm, right arm; waist and grippers require a measured schedule or extra bus. Target 500 Hz state/servo bridge and 50 Hz actor. Budget arbitration, stuffing, retries and worst-case jitter before fixing bus count.",
        status: "Proposed T1 module; 28 body DoF + 2 gripper channels",
      }
    },
    if target == "e1" {
      {
        name: "E1 neck adapter",
        connection: "USB serial now; isolated accessory bridge later",
        requirement: "STS3215 IDs 7/8 use 1 Mbaud half-duplex single-wire TTL. Keep the existing USB adapter until a replacement is electrically qualified. P26 pins 8/10 are 3.3 V UART9, not the servo bus; a direction/level interface is required.",
        status: "USB path commissioned; new adapter proposed",
      }
    } else {
      {
        name: "T1 accessory adapter",
        connection: "Separate TTL servo / gripper expansion",
        requirement: "Keep accessory traffic and supply away from body actuator CAN-FD. Use a dedicated transceiver/bridge, keyed connectors, current sensing and independent power switching; protocol and actuator selection remain open.",
        status: "Proposed optional module",
      }
    },
    if target == "e1" {
      {
        name: "E1 power entry",
        connection: "Qualified robot accessory supply → clean compute + separate neck rail",
        requirement: "Do not assume the robot accessory output voltage/current. The neck run recorded 10.4 V below its 10.5 V floor; measure droop, return paths and peak load. Keep motor transients off the SOM rail.",
        status: "Power source limits and protection values unresolved",
      }
    } else {
      {
        name: "T1 power entry",
        connection: "48 V class pack → protected actuator branch + regulated compute branch",
        requirement: "600 Wh is a starting energy target, not a converter rating. Specify pack min/max, surge current, regeneration, fuse/contactor, precharge and thermal limits before component selection. Never feed 48 V into ELF VCC12V_DCIN.",
        status: "Proposed swappable T1 power module",
      }
    },
  ]
}
