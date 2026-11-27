// Generated from web/ecb-kit.json by scripts/import-ecb.mbtx.
// Original hardware copyright 2026 SuperPixelElectronics; CC BY-NC-SA 4.0.
// See public/licenses/ecb-rk3588.txt for the hardware data license.

///|
let ecb_chunk_0 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.BOARD","value":"RK3588 core","footprint":"Board assembly","side":"RK3588 core","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"assembly","pins":[]}
      #|,
      #|{"id":"ECB.core.C32","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDA_DDR_PLL_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C101","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C45","value":"22uf","footprint":"C0805_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":0.00008},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.94992,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C17","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R135","value":"4.7K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCCA_3V3_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_VBUSDET","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C20","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C81","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C34","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C39","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R123","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR123_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.UART2_RX_M0_DEBUG","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C15","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDA_1V2_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R141","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_D3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R137","value":"4.7K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetLED1_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R121","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PCIE30_PORT0_REF_CLKN","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R27","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_NPU_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_1 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.U16","value":"SN74LVC1G125DBVR","footprint":"SOT23-5","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-1.2,"y":-0.95},
      #|{"number":"2","net":"ECB.core.NetR127_1","x":-1.2,"y":0},
      #|{"number":"3","net":"ECB.core.GND","x":-1.2,"y":0.95},
      #|{"number":"4","net":"ECB.core.NetR126_2","x":1.20001,"y":0.95},
      #|{"number":"5","net":"ECB.core.VCC_3V3_S3","x":1.2,"y":-0.95}]}
      #|,
      #|{"id":"ECB.core.L14","value":"2.2uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL14_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C74","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C33","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U18","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42511,"y":0},
      #|{"number":"2","net":"ECB.core.UART2_TX","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.C41","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R34","value":"22R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_SPI_MOSI_R1","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_MOSI","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.R130","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.TYPEC0_USB20_OTG_DP_R","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_OTG_DP","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C36","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U14","value":"SN74LVC1G125DBVR","footprint":"SOT23-5","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-1.2,"y":-0.95},
      #|{"number":"2","net":"ECB.core.NetR122_2","x":-1.2,"y":0},
      #|{"number":"3","net":"ECB.core.GND","x":-1.2,"y":0.95},
      #|{"number":"4","net":"ECB.core.NetR123_1","x":1.2,"y":0.94999},
      #|{"number":"5","net":"ECB.core.VCC_3V3_S3","x":1.2,"y":-0.95}]}
      #|,
      #|{"id":"ECB.core.R65","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC244_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C54","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R124","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PCIE30_PORT1_REF_CLKP","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R101","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXD2_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_TXD2","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.R52","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.EMMC_RSTN_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.EMMC_RSTN","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.R115","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_MCLKINOUT_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_MCLKINOUT","x":0.275,"y":0.00008}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_2 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C288","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C37","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C97","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C51","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S3_PLDO6","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C52","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C87","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R117","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_MDIO_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_MDIO","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C21","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C231","value":"1nf","footprint":"C0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.RECOVERY_KEY","x":-0.29999,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GND","x":0.3,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.R60","value":"10K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.RECOVERY_KEY","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C3","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.L4","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL4_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C398","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R125","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PCIE30_PORT1_REF_CLKN","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.LED2","value":"绿色","footprint":"LED0603_R","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetLED2_1","x":-0.76208,"y":0.00004},
      #|{"number":"2","net":"ECB.core.NetLED2_2","x":0.76192,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.U5","value":"RK860-3","footprint":"WLCSP-20_L2.0-W1.6-R5-C4-P0.40-TL","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"ECB.core.CPU_BIG1_VSEL","x":-0.46999,"y":-0.80012},
      #|{"number":"A2","net":"ECB.core.BIG/NPU_EN","x":-0.06994,"y":-0.80012},
      #|{"number":"A3","net":"ECB.core.I2C0_SCL_M2","x":0.32986,"y":-0.80012},
      #|{"number":"A4","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.72991,"y":-0.80012},
      #|{"number":"B1","net":"ECB.core.I2C0_SDA_M2","x":-0.46999,"y":-0.40007},
      #|{"number":"B2","net":"ECB.core.GND","x":-0.06994,"y":-0.40007},
      #|{"number":"B3","net":"ECB.core.GND","x":0.32986,"y":-0.40007},
      #|{"number":"B4","net":"ECB.core.GND","x":0.72991,"y":-0.40007},
      #|{"number":"C1","net":"ECB.core.GND","x":-0.46999,"y":-0.00002},
      #|{"number":"C2","net":"ECB.core.GND","x":-0.06994,"y":-0.00002},
      #|{"number":"C3","net":"ECB.core.GND","x":0.32986,"y":-0.00002},
      #|{"number":"C4","net":"ECB.core.GND","x":0.72991,"y":-0.00002},
      #|{"number":"D1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.40003},
      #|{"number":"D2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.40003},
      #|{"number":"D3","net":"ECB.core.NetL12_1","x":0.32986,"y":0.40003},
      #|{"number":"D4","net":"ECB.core.NetL12_1","x":0.72991,"y":0.40003},
      #|{"number":"E1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.80008},
      #|{"number":"E2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.80008},
      #|{"number":"E3","net":"ECB.core.NetL12_1","x":0.32986,"y":0.80008},
      #|{"number":"E4","net":"ECB.core.NetL12_1","x":0.72991,"y":0.80008}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_3 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.R5","value":"100K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC25_1","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.SW3","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.core.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.core.NetC402_2","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.core.U1","value":"PMIC_RK806","footprint":"QFN68_7R00X7R00X0R80_T","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"","net":"","x":-3.50012,"y":-2.8001},
      #|{"number":"2","net":"","x":-3.50012,"y":-2.45008},
      #|{"number":"3","net":"","x":-3.50012,"y":-2.10007},
      #|{"number":"4","net":"ECB.core.PWR_ON","x":-3.50012,"y":-1.75006},
      #|{"number":"5","net":"ECB.core.VCC_3V3_S3","x":-3.50012,"y":-1.40005},
      #|{"number":"6","net":"ECB.core.NetL7_1","x":-3.50012,"y":-1.05004},
      #|{"number":"7","net":"ECB.core.VCC4V0_SYS","x":-3.50012,"y":-0.70002},
      #|{"number":"8","net":"ECB.core.VDD_0V75_S0","x":-3.50012,"y":-0.35001},
      #|{"number":"9","net":"ECB.core.VCC_1V1_NLDO_S3","x":-3.50012,"y":0},
      #|{"number":"10","net":"ECB.core.VDDA_0V85_S0","x":-3.50012,"y":0.35001},
      #|{"number":"11","net":"ECB.core.HDMI_VDDA0V85_S0","x":-3.50012,"y":0.70002},
      #|{"number":"12","net":"ECB.core.VDDA_DDR_PLL_S0","x":-3.50012,"y":1.05004},
      #|{"number":"13","net":"ECB.core.VCC_1V1_NLDO_S3","x":-3.50012,"y":1.40005},
      #|{"number":"14","net":"ECB.core.VDD_0V75_S3","x":-3.50012,"y":1.75006},
      #|{"number":"15","net":"ECB.core.PMIC_SPI_MOSI","x":-3.50012,"y":2.10007},
      #|{"number":"16","net":"ECB.core.PMIC_PWR_CTRL3","x":-3.50012,"y":2.45008},
      #|{"number":"17","net":"ECB.core.PMIC_SPI_CLK","x":-3.50012,"y":2.8001},
      #|{"number":"18","net":"ECB.core.PMIC_SPI_CS","x":-2.8001,"y":3.50012},
      #|{"number":"19","net":"ECB.core.PMIC_INT","x":-2.45008,"y":3.50012},
      #|{"number":"20","net":"ECB.core.VCC_1V8_S3_PLDO6","x":-2.10007,"y":3.50012},
      #|{"number":"21","net":"ECB.core.VCC4V0_SYS","x":-1.75006,"y":3.50012},
      #|{"number":"22","net":"ECB.core.VCC4V0_SYS","x":-1.40005,"y":3.50012},
      #|{"number":"23","net":"ECB.core.NetL8_1","x":-1.05004,"y":3.50012},
      #|{"number":"24","net":"ECB.core.VDD_VDENC_S0","x":-0.70002,"y":3.50012},
      #|{"number":"25","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.35001,"y":3.50012},
      #|{"number":"26","net":"ECB.core.NetL9_1","x":0,"y":3.50012},
      #|{"number":"27","net":"ECB.core.VCC4V0_SYS","x":0.35001,"y":3.50012},
      #|{"number":"28","net":"ECB.core.VCC4V0_SYS","x":0.70002,"y":3.50012},
      #|{"number":"29","net":"ECB.core.NetL3_1","x":1.05004,"y":3.50012},
      #|{"number":"30","net":"ECB.core.VDD2_DDR_S3","x":1.40005,"y":3.50012},
      #|{"number":"31","net":"ECB.core.NetC25_1","x":1.75006,"y":3.50012},
      #|{"number":"32","net":"ECB.core.NetC63_2","x":2.10007,"y":3.50012},
      #|{"number":"33","net":"ECB.core.VCC4V0_SYS","x":2.45008,"y":3.50012},
      #|{"number":"34","net":"ECB.core.VCC4V0_SYS","x":2.8001,"y":3.50012},
      #|{"number":"35","net":"ECB.core.NetL4_1","x":3.50012,"y":2.8001},
      #|{"number":"36","net":"ECB.core.NetL4_1","x":3.50012,"y":2.45008},
      #|{"number":"37","net":"ECB.core.VDD_CPU_LIT_S0","x":3.50012,"y":2.10007},
      #|{"number":"38","net":"","x":3.50012,"y":1.75006},
      #|{"number":"39","net":"ECB.core.EXT_PWR_EN","x":3.50012,"y":1.40005},
      #|{"number":"40","net":"ECB.core.RESETn","x":3.50012,"y":1.05004},
      #|{"number":"41","net":"ECB.core.VCC_2V0_PLDO_S3","x":3.50012,"y":0.70002},
      #|{"number":"42","net":"ECB.core.NetL10_1","x":3.50012,"y":0.35001},
      #|{"number":"43","net":"ECB.core.VCC4V0_SYS","x":3.50012,"y":0},
      #|{"number":"44","net":"ECB.core.VCC4V0_SYS","x":3.50012,"y":-0.35001},
      #|{"number":"45","net":"ECB.core.NetL1_1","x":3.50012,"y":-0.70002},
      #|{"number":"46","net":"ECB.core.VDD_DDR_S0","x":3.50012,"y":-1.05004},
      #|{"number":"47","net":"","x":3.50012,"y":-1.40005},
      #|{"number":"48","net":"","x":3.50012,"y":-1.75006},
      #|{"number":"49","net":"ECB.core.VDD_GPU_S0","x":3.50012,"y":-2.10007},
      #|{"number":"50","net":"ECB.core.NetL2_1","x":3.50012,"y":-2.45008},
      #|{"number":"51","net":"ECB.core.NetL2_1","x":3.50012,"y":-2.8001},
      #|{"number":"52","net":"ECB.core.VCC4V0_SYS","x":2.8001,"y":-3.50012},
      #|{"number":"53","net":"ECB.core.VCC4V0_SYS","x":2.45008,"y":-3.50012},
      #|{"number":"54","net":"ECB.core.VCC4V0_SYS","x":2.10007,"y":-3.50012},
      #|{"number":"55","net":"ECB.core.NetL6_1","x":1.75006,"y":-3.50012},
      #|{"number":"56","net":"ECB.core.VDD_LOGIC_S0","x":1.40005,"y":-3.50012},
      #|{"number":"57","net":"ECB.core.VDDA_1V2_S0","x":1.05004,"y":-3.50012},
      #|{"number":"58","net":"ECB.core.VCC_1V8_S0","x":0.70002,"y":-3.50012},
      #|{"number":"59","net":"ECB.core.VCC_2V0_PLDO_S3","x":0.35001,"y":-3.50012},
      #|{"number":"60","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0,"y":-3.50012},
      #|{"number":"61","net":"ECB.core.PMIC_PWR_CTRL2","x":-0.35001,"y":-3.50012},
      #|{"number":"62","net":"ECB.core.PMIC_PWR_CTRL1","x":-0.70002,"y":-3.50012},
      #|{"number":"63","net":"ECB.core.VCCA_3V3_S0","x":-1.05004,"y":-3.50012},
      #|{"number":"64","net":"ECB.core.VCC4V0_SYS","x":-1.40005,"y":-3.50012},
      #|{"number":"65","net":"ECB.core.VCCIO_SD_S0","x":-1.75006,"y":-3.50012},
      #|{"number":"66","net":"ECB.core.NetC42_1","x":-2.10007,"y":-3.50012},
      #|{"number":"67","net":"ECB.core.VDDQ_DDR","x":-2.45008,"y":-3.50012},
      #|{"number":"68","net":"ECB.core.NetL5_1","x":-2.8001,"y":-3.50012},
      #|{"number":"69","net":"ECB.core.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.core.C67","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U19","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42511,"y":0},
      #|{"number":"2","net":"ECB.core.UART2_RX","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.C98","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C26","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_LIT_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R67","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC244_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R51","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.EMMC_CLKOUT_R","x":-0.275001,"y":0.000078},
      #|{"number":"2","net":"ECB.core.EMMC_CLKOUT","x":0.275001,"y":0.000078}]}
      #|,
      #|{"id":"ECB.core.C4","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_2V0_PLDO_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U15","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.typec_dp","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.SW4","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.core.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.core.NetC403_2","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.core.C11","value":"47uf","footprint":"C0805_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":0.00008},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.94992,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.U3","value":"RK860-2","footprint":"WLCSP-20_L2.0-W1.6-R5-C4-P0.40-TL","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"ECB.core.CPU_BIG0_VSEL","x":-0.46999,"y":-0.80012},
      #|{"number":"A2","net":"ECB.core.BIG/NPU_EN","x":-0.06994,"y":-0.80012},
      #|{"number":"A3","net":"ECB.core.I2C0_SCL_M2","x":0.32986,"y":-0.80012},
      #|{"number":"A4","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.72991,"y":-0.80012},
      #|{"number":"B1","net":"ECB.core.I2C0_SDA_M2","x":-0.46999,"y":-0.40007},
      #|{"number":"B2","net":"ECB.core.GND","x":-0.06994,"y":-0.40007},
      #|{"number":"B3","net":"ECB.core.GND","x":0.32986,"y":-0.40007},
      #|{"number":"B4","net":"ECB.core.GND","x":0.72991,"y":-0.40007},
      #|{"number":"C1","net":"ECB.core.GND","x":-0.46999,"y":-0.00002},
      #|{"number":"C2","net":"ECB.core.GND","x":-0.06994,"y":-0.00002},
      #|{"number":"C3","net":"ECB.core.GND","x":0.32986,"y":-0.00002},
      #|{"number":"C4","net":"ECB.core.GND","x":0.72991,"y":-0.00002},
      #|{"number":"D1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.40003},
      #|{"number":"D2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.40003},
      #|{"number":"D3","net":"ECB.core.NetL11_1","x":0.32986,"y":0.40003},
      #|{"number":"D4","net":"ECB.core.NetL11_1","x":0.72991,"y":0.40003},
      #|{"number":"E1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.80008},
      #|{"number":"E2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.80008},
      #|{"number":"E3","net":"ECB.core.NetL11_1","x":0.32986,"y":0.80008},
      #|{"number":"E4","net":"ECB.core.NetL11_1","x":0.72991,"y":0.80008}]}
      #|,
      #|{"id":"ECB.core.R102","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXD3_R","x":-0.275,"y":0.00009},
      #|{"number":"2","net":"ECB.core.GMAC0_TXD3","x":0.275,"y":0.00009}]}
      #|,
      #|{"id":"ECB.core.L8","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL8_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.95,"y":0.00004}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_4 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C8","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R18","value":"4.7K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetLED2_1","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.L3","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL3_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C23","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C18","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCCIO_SD_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U7","value":"RT8097CHGB","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BR","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.NetC102_2","x":1.29994,"y":0.94994},
      #|{"number":"2","net":"ECB.core.GND","x":1.29999,"y":-0.00002},
      #|{"number":"3","net":"ECB.core.NetL14_1","x":1.30004,"y":-0.94998},
      #|{"number":"4","net":"ECB.core.VCC4V0_SYS","x":-1.29995,"y":-0.95013},
      #|{"number":"5","net":"ECB.core.NetC92_1","x":-1.30005,"y":0.94979}]}
      #|,
      #|{"id":"ECB.core.R12","value":"200K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC70_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC63_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R131","value":"2.2R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.typec_dn","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_OTG_DM_R","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C90","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R120","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PCIE30_PORT0_REF_CLKP","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.L10","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL10_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VCC_2V0_PLDO_S3","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.R145","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_D0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.LED1","value":"红色","footprint":"LED0603_R","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.76208,"y":0.00004},
      #|{"number":"2","net":"ECB.core.NetLED1_2","x":0.76192,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C174","value":"18pf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.NetC174_2","x":0.449974,"y":0}]}
      #|,
      #|{"id":"ECB.core.U4","value":"LPW5209AB5F","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BL","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S0","x":1.67888,"y":1.71219},
      #|{"number":"2","net":"ECB.core.GND","x":2.62889,"y":1.71219},
      #|{"number":"3","net":"ECB.core.NetR23_2","x":3.5789,"y":1.71219},
      #|{"number":"4","net":"ECB.core.NetC80_2","x":3.5789,"y":-0.5953},
      #|{"number":"5","net":"ECB.core.VCC_3V3_S3","x":1.67888,"y":-0.5953}]}
      #|,
      #|{"id":"ECB.core.R64","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.SARADC_IN0_BOOT","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_5 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.R30","value":"510K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC174_2","x":-0.424999,"y":0},
      #|{"number":"2","net":"ECB.core.NetR29_1","x":0.424999,"y":0}]}
      #|,
      #|{"id":"ECB.core.C5","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C63","value":"1nf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC63_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C79","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.U25","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.SW1","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.core.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.core.NetC400_2","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.core.R143","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_D2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C86","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R147","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_DET","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R25","value":"100K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC92_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C68","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_2V0_PLDO_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R36","value":"22R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_SPI_MOSI_R2","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_MOSI","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C58","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R128","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.AUTO_PWRON_EN","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.X1","value":"24M","footprint":"XTAL-3225-4P","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.NetC172_2","x":-1.049997,"y":0.849999},
      #|{"number":"2","net":"ECB.core.GND","x":1.049997,"y":0.849999},
      #|{"number":"3","net":"ECB.core.NetC174_2","x":1.050004,"y":-0.850006},
      #|{"number":"4","net":"ECB.core.GND","x":-1.049997,"y":-0.849999}]}
      #|,
      #|{"id":"ECB.core.C399","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44999,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_6 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C147","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C73","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.L7","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL7_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C10","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_GPU_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R146","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_DET","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C89","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C13","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R22","value":"120K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.BIG/NPU_EN","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R20","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.U8","value":"RK3588","footprint":"BGA1088_23R00X23R00X2R00","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"ECB.core.GND","x":-10.724894,"y":-10.724894},
      #|{"number":"A2","net":"ECB.core.DDR_CH1_DQ10_C","x":-10.074907,"y":-10.724894},
      #|{"number":"A3","net":"ECB.core.DDR_CH1_DQ8_C","x":-9.42492,"y":-10.724894},
      #|{"number":"A4","net":"ECB.core.DDR_CH1_DQ14_C","x":-8.774934,"y":-10.724894},
      #|{"number":"A5","net":"ECB.core.DDR_CH1_DQ12_C","x":-8.125208,"y":-10.724901},
      #|{"number":"A6","net":"ECB.core.DDR_CH1_DQ4_C","x":-7.475222,"y":-10.724901},
      #|{"number":"A7","net":"ECB.core.DDR_CH1_DQ6_C","x":-6.824733,"y":-10.724894},
      #|{"number":"A8","net":"ECB.core.DDR_CH1_DQ0_C","x":-6.175001,"y":-10.724894},
      #|{"number":"A9","net":"ECB.core.DDR_CH1_DQ2_C","x":-5.525014,"y":-10.724894},
      #|{"number":"A10","net":"ECB.core.DDR_CH1_A4_C","x":-4.875027,"y":-10.724894},
      #|{"number":"A11","net":"ECB.core.GND","x":-4.224786,"y":-10.724894},
      #|{"number":"A12","net":"ECB.core.DDR_CH1_CLKN_C","x":-3.5748,"y":-10.724894},
      #|{"number":"A13","net":"ECB.core.DDR_CH1_CLKN_D","x":-2.924813,"y":-10.724894},
      #|{"number":"A14","net":"ECB.core.GND","x":-2.274826,"y":-10.724894},
      #|{"number":"A15","net":"ECB.core.DDR_CH1_A4_D","x":-1.624839,"y":-10.724894},
      #|{"number":"A16","net":"ECB.core.DDR_CH1_DQ2_D","x":-0.975107,"y":-10.724894},
      #|{"number":"A17","net":"ECB.core.DDR_CH1_DQ0_D","x":-0.325121,"y":-10.724894},
      #|{"number":"A18","net":"ECB.core.DDR_CH1_DQ6_D","x":0.325121,"y":-10.724894},
      #|{"number":"A19","net":"ECB.core.DDR_CH1_DQ4_D","x":0.975107,"y":-10.724894},
      #|{"number":"A20","net":"ECB.core.DDR_CH1_DQ12_D","x":1.625094,"y":-10.724894},
      #|{"number":"A21","net":"ECB.core.DDR_CH1_DQ14_D","x":2.275081,"y":-10.724894},
      #|{"number":"A22","net":"ECB.core.DDR_CH1_DQ8_D","x":2.92506,"y":-10.724901},
      #|{"number":"A23","net":"ECB.core.DDR_CH1_DQ10_D","x":3.574792,"y":-10.724901},
      #|{"number":"A24","net":"ECB.core.I2C2_SDA_M4","x":4.224786,"y":-10.724894},
      #|{"number":"A25","net":"ECB.core.I2C2_SCL_M4","x":4.875268,"y":-10.724894},
      #|{"number":"A26","net":"ECB.core.GPIO1_A2","x":5.525255,"y":-10.724894},
      #|{"number":"A27","net":"","x":6.174994,"y":-10.724901},
      #|{"number":"A28","net":"ECB.core.PCIE30_PORT1_REF_CLKP","x":6.824981,"y":-10.724901},
      #|{"number":"A30","net":"ECB.core.PCIE30_PORT1_TX0N","x":8.125201,"y":-10.724894},
      #|{"number":"A32","net":"ECB.core.PCIE30_PORT1_RX0N","x":9.425175,"y":-10.724894},
      #|{"number":"A33","net":"ECB.core.NetR73_1","x":10.075161,"y":-10.724894},
      #|{"number":"A34","net":"ECB.core.GND","x":10.724894,"y":-10.724894},
      #|{"number":"AA1","net":"ECB.core.DDR_CH0_DQ14_A","x":-10.724894,"y":2.274826},
      #|{"number":"AA2","net":"ECB.core.DDR_CH0_DQ15_A","x":-10.074907,"y":2.274826},
      #|{"number":"AA3","net":"ECB.core.GND","x":-9.424927,"y":2.274819},
      #|{"number":"AA4","net":"ECB.core.DDR_CH0_DQS1N_A","x":-8.774934,"y":2.274826},
      #|{"number":"AA5","net":"ECB.core.DDR_CH0_DQS1P_A","x":-8.125201,"y":2.274826},
      #|{"number":"AA6","net":"ECB.core.GND","x":-7.475215,"y":2.274826},
      #|{"number":"AA7","net":"ECB.core.VCC_1V8_S0","x":-6.824733,"y":2.274826},
      #|{"number":"AA8","net":"ECB.core.GND","x":-6.175001,"y":2.274826},
      #|{"number":"AA9","net":"ECB.core.HDMI_VDDA0V85_S0","x":-5.525014,"y":2.274826},
      #|{"number":"AA10","net":"ECB.core.GND","x":-4.875027,"y":2.274826},
      #|{"number":"AA11","net":"ECB.core.GND","x":-4.224786,"y":2.274826},
      #|{"number":"AA12","net":"ECB.core.VDD_GPU_S0","x":-3.5748,"y":2.274826},
      #|{"number":"AA13","net":"ECB.core.VDD_GPU_S0","x":-2.924813,"y":2.274826},
      #|{"number":"AA14","net":"ECB.core.VDD_GPU_S0","x":-2.274826,"y":2.274826},
      #|{"number":"AA15","net":"ECB.core.VDD_GPU_S0","x":-1.624839,"y":2.274826},
      #|{"number":"AA16","net":"ECB.core.GND","x":-0.975107,"y":2.274826},
      #|{"number":"AA17","net":"ECB.core.GND","x":-0.325121,"y":2.274826},
      #|{"number":"AA18","net":"ECB.core.GND","x":0.325121,"y":2.274826},
      #|{"number":"AA19","net":"ECB.core.GND","x":0.975107,"y":2.274826},
      #|{"number":"AA20","net":"ECB.core.GND","x":1.625094,"y":2.274826},
      #|{"number":"AA21","net":"ECB.core.GND","x":2.275081,"y":2.274826},
      #|{"number":"AA22","net":"ECB.core.GND","x":2.925067,"y":2.274826},
      #|{"number":"AA23","net":"ECB.core.GND","x":3.5748,"y":2.274826},
      #|{"number":"AA24","net":"ECB.core.GND","x":4.224786,"y":2.274826},
      #|{"number":"AA25","net":"ECB.core.GND","x":4.875282,"y":2.274826},
      #|{"number":"AA26","net":"ECB.core.GND","x":5.525262,"y":2.274819},
      #|{"number":"AA27","net":"","x":6.174987,"y":2.274826},
      #|{"number":"AA28","net":"","x":6.824973,"y":2.274826},
      #|{"number":"AA29","net":"","x":7.475215,"y":2.274826},
      #|{"number":"AA30","net":"","x":8.125201,"y":2.274826},
      #|{"number":"AA31","net":"ECB.core.GND","x":8.775188,"y":2.274826},
      #|{"number":"AA32","net":"ECB.core.EMMC_D5","x":9.425175,"y":2.274826},
      #|{"number":"AA33","net":"ECB.core.FSPI_D3_M0","x":10.075161,"y":2.274826},
      #|{"number":"AA34","net":"ECB.core.EMMC_RSTN_R","x":10.724894,"y":2.274826},
      #|{"number":"AB1","net":"ECB.core.DDR_CH0_DQ9_A","x":-10.724894,"y":2.924813},
      #|{"number":"AB2","net":"ECB.core.DDR_CH0_DQ8_A","x":-10.074914,"y":2.924806},
      #|{"number":"AB3","net":"ECB.core.GND","x":-9.42492,"y":2.924813},
      #|{"number":"AB4","net":"ECB.core.DDR_CH0_DM1_A","x":-8.774934,"y":2.924813},
      #|{"number":"AB5","net":"ECB.core.GND","x":-8.125201,"y":2.924813},
      #|{"number":"AB6","net":"ECB.core.GND","x":-7.475222,"y":2.924806},
      #|{"number":"AB7","net":"ECB.core.GND","x":-6.824733,"y":2.924813},
      #|{"number":"AB8","net":"ECB.core.GND","x":-6.175001,"y":2.924813},
      #|{"number":"AB9","net":"ECB.core.HDMI_VDDA0V85_S0","x":-5.525014,"y":2.924813},
      #|{"number":"AB10","net":"ECB.core.GND","x":-4.875027,"y":2.924813},
      #|{"number":"AB11","net":"ECB.core.GND","x":-4.224786,"y":2.924813},
      #|{"number":"AB12","net":"ECB.core.VDD_GPU_S0","x":-3.5748,"y":2.924813},
      #|{"number":"AB13","net":"ECB.core.VDD_GPU_S0","x":-2.924813,"y":2.924813},
      #|{"number":"AB14","net":"ECB.core.VDD_GPU_S0","x":-2.274826,"y":2.924813},
      #|{"number":"AB15","net":"ECB.core.VDD_GPU_S0","x":-1.624839,"y":2.924813},
      #|{"number":"AB16","net":"ECB.core.GND","x":-0.975107,"y":2.924813},
      #|{"number":"AB17","net":"ECB.core.GND","x":-0.325121,"y":2.924813},
      #|{"number":"AB18","net":"ECB.core.GND","x":0.325121,"y":2.924813},
      #|{"number":"AB19","net":"ECB.core.GND","x":0.975107,"y":2.924813},
      #|{"number":"AB20","net":"ECB.core.GND","x":1.625094,"y":2.924813},
      #|{"number":"AB21","net":"ECB.core.VDD_NPU_S0","x":2.275081,"y":2.924813},
      #|{"number":"AB22","net":"ECB.core.VDD_NPU_S0","x":2.925067,"y":2.924813},
      #|{"number":"AB23","net":"ECB.core.VDD_NPU_S0","x":3.5748,"y":2.924813},
      #|{"number":"AB24","net":"ECB.core.GND","x":4.224779,"y":2.924806},
      #|{"number":"AB25","net":"ECB.core.GND","x":4.875275,"y":2.924806},
      #|{"number":"AB26","net":"ECB.core.GND","x":5.525262,"y":2.924806},
      #|{"number":"AB27","net":"ECB.core.GND","x":6.174994,"y":2.924806},
      #|{"number":"AB28","net":"ECB.core.GPIO3_D5","x":6.824973,"y":2.924813},
      #|{"number":"AB29","net":"ECB.core.GND","x":7.475215,"y":2.924813},
      #|{"number":"AB30","net":"ECB.core.HDMI_TX1_SCL_M0","x":8.125201,"y":2.924813},
      #|{"number":"AB31","net":"ECB.core.HDMI_TX1_SDA_M0","x":8.775188,"y":2.924813},
      #|{"number":"AB32","net":"ECB.core.GND","x":9.425175,"y":2.924813},
      #|{"number":"AB33","net":"ECB.core.GMAC0_MDIO_R","x":10.075161,"y":2.924813},
      #|{"number":"AB34","net":"ECB.core.GMAC0_MDC_R","x":10.724894,"y":2.924813},
      #|{"number":"AC1","net":"ECB.core.DDR_CH0_DQ10_A","x":-10.724901,"y":3.574792},
      #|{"number":"AC2","net":"ECB.core.DDR_CH0_DQ11_A","x":-10.074907,"y":3.5748},
      #|{"number":"AC3","net":"ECB.core.GND","x":-9.42492,"y":3.5748},
      #|{"number":"AC4","net":"ECB.core.GND","x":-8.774941,"y":3.574792},
      #|{"number":"AC5","net":"ECB.core.GND","x":-8.125208,"y":3.574792},
      #|{"number":"AC6","net":"ECB.core.VCC_1V8_S0","x":-7.475222,"y":3.574792},
      #|{"number":"AC7","net":"ECB.core.VCC_1V8_S0","x":-6.824726,"y":3.574792},
      #|{"number":"AC8","net":"ECB.core.GND","x":-6.174994,"y":3.574792},
      #|{"number":"AC9","net":"ECB.core.HDMI_VDDA0V85_S0","x":-5.525014,"y":3.5748},
      #|{"number":"AC10","net":"ECB.core.GND","x":-4.875027,"y":3.5748},
      #|{"number":"AC11","net":"ECB.core.GND","x":-4.224786,"y":3.5748},
      #|{"number":"AC12","net":"ECB.core.GND","x":-3.5748,"y":3.5748},
      #|{"number":"AC13","net":"ECB.core.VDD_GPU_S0","x":-2.924813,"y":3.5748},
      #|{"number":"AC14","net":"ECB.core.VDD_GPU_S0","x":-2.274826,"y":3.5748},
      #|{"number":"AC15","net":"ECB.core.VDD_GPU_S0","x":-1.624839,"y":3.5748},
      #|{"number":"AC16","net":"ECB.core.GND","x":-0.975107,"y":3.5748},
      #|{"number":"AC17","net":"ECB.core.VDD_LOGIC_S0","x":-0.325121,"y":3.5748},
      #|{"number":"AC18","net":"ECB.core.VDD_LOGIC_S0","x":0.325121,"y":3.5748},
      #|{"number":"AC19","net":"ECB.core.VDD_LOGIC_S0","x":0.975107,"y":3.5748},
      #|{"number":"AC20","net":"ECB.core.GND","x":1.625094,"y":3.5748},
      #|{"number":"AC21","net":"ECB.core.GND","x":2.275081,"y":3.5748},
      #|{"number":"AC22","net":"ECB.core.VDD_NPU_S0","x":2.92506,"y":3.574792},
      #|{"number":"AC23","net":"ECB.core.VDD_NPU_S0","x":3.574792,"y":3.574792},
      #|{"number":"AC24","net":"ECB.core.GND","x":4.224779,"y":3.574792},
      #|{"number":"AC25","net":"ECB.core.VCC_1V8_S0","x":4.875275,"y":3.574792},
      #|{"number":"AC26","net":"ECB.core.VCC_3V3_S0","x":5.525262,"y":3.574792},
      #|{"number":"AC27","net":"ECB.core.GND","x":6.174994,"y":3.574792},
      #|{"number":"AC28","net":"","x":6.824981,"y":3.574792},
      #|{"number":"AC29","net":"","x":7.475215,"y":3.5748},
      #|{"number":"AC30","net":"ECB.core.HDMI_TX1_CEC_M0","x":8.125201,"y":3.5748},
      #|{"number":"AC31","net":"ECB.core.GMAC0_RXD3","x":8.775188,"y":3.5748},
      #|{"number":"AC32","net":"ECB.core.GMAC0_RXD2","x":9.425175,"y":3.5748},
      #|{"number":"AC33","net":"ECB.core.GMAC0_TXD2_R","x":10.075161,"y":3.5748},
      #|{"number":"AC34","net":"ECB.core.GMAC0_TXD3_R","x":10.724894,"y":3.5748},
      #|{"number":"AD1","net":"ECB.core.SDMMC_D1","x":-10.724894,"y":4.224786},
      #|{"number":"AD2","net":"ECB.core.SDMMC_D0","x":-10.074907,"y":4.224786},
      #|{"number":"AD3","net":"ECB.core.VDD_0V75_S0","x":-9.424927,"y":4.224779},
      #|{"number":"AD4","net":"","x":-8.774941,"y":4.224779},
      #|{"number":"AD5","net":"ECB.core.GND","x":-8.125208,"y":4.224779},
      #|{"number":"AD6","net":"ECB.core.VCC_1V8_S0","x":-7.475222,"y":4.224779},
      #|{"number":"AD7","net":"ECB.core.VCC_1V8_S0","x":-6.824726,"y":4.224779},
      #|{"number":"AD8","net":"ECB.core.GND","x":-6.174994,"y":4.224779},
      #|{"number":"AD9","net":"ECB.core.HDMI_VDDA0V85_S0","x":-5.525007,"y":4.224779},
      #|{"number":"AD10","net":"ECB.core.GND","x":-4.875027,"y":4.224786},
      #|{"number":"AD11","net":"ECB.core.GND","x":-4.224779,"y":4.224779},
      #|{"number":"AD12","net":"ECB.core.GND","x":-3.5748,"y":4.224786},
      #|{"number":"AD13","net":"ECB.core.VDD_GPU_S0","x":-2.924813,"y":4.224786},
      #|{"number":"AD14","net":"ECB.core.VDD_GPU_S0","x":-2.274826,"y":4.224786},
      #|{"number":"AD15","net":"ECB.core.VDD_GPU_S0","x":-1.624839,"y":4.224786},
      #|{"number":"AD16","net":"ECB.core.GND","x":-0.975107,"y":4.224786},
      #|{"number":"AD17","net":"ECB.core.VDD_LOGIC_S0","x":-0.325121,"y":4.224786},
      #|{"number":"AD18","net":"ECB.core.VDD_LOGIC_S0","x":0.325121,"y":4.224786},
      #|{"number":"AD19","net":"ECB.core.VDD_LOGIC_S0","x":0.975107,"y":4.224786},
      #|{"number":"AD20","net":"ECB.core.GND","x":1.625094,"y":4.224786},
      #|{"number":"AD21","net":"ECB.core.GND","x":2.275074,"y":4.224779},
      #|{"number":"AD22","net":"ECB.core.VDD_NPU_S0","x":2.92506,"y":4.224779},
      #|{"number":"AD23","net":"ECB.core.VDD_NPU_S0","x":3.574792,"y":4.224779},
      #|{"number":"AD24","net":"ECB.core.GND","x":4.224779,"y":4.224779},
      #|{"number":"AD25","net":"ECB.core.GND","x":4.875275,"y":4.224779},
      #|{"number":"AD26","net":"ECB.core.GND","x":5.525262,"y":4.224779},
      #|{"number":"AD27","net":"","x":6.174994,"y":4.224779},
      #|{"number":"AD28","net":"","x":6.824981,"y":4.224779},
      #|{"number":"AD29","net":"","x":7.475222,"y":4.224779},
      #|{"number":"AD30","net":"","x":8.125201,"y":4.224786},
      #|{"number":"AD31","net":"ECB.core.GMAC0_RXD1","x":8.775188,"y":4.224786},
      #|{"number":"AD32","net":"ECB.core.GMAC0_RXD0","x":9.425175,"y":4.224786},
      #|{"number":"AD33","net":"ECB.core.GMAC0_TXD0_R","x":10.075161,"y":4.224786},
      #|{"number":"AD34","net":"ECB.core.GMAC0_TXD1_R","x":10.724894,"y":4.224786},
      #|{"number":"AE1","net":"ECB.core.SDMMC_CLK_R","x":-10.724901,"y":4.87502},
      #|{"number":"AE2","net":"ECB.core.SDMMC_CMD","x":-10.074914,"y":4.87502},
      #|{"number":"AE3","net":"ECB.core.GND","x":-9.424927,"y":4.87502},
      #|{"number":"AE4","net":"ECB.core.GND","x":-8.774941,"y":4.87502},
      #|{"number":"AE5","net":"ECB.core.GND","x":-8.125208,"y":4.87502},
      #|{"number":"AE6","net":"ECB.core.GND","x":-7.475222,"y":4.87502},
      #|{"number":"AE7","net":"ECB.core.GND","x":-6.824726,"y":4.87502},
      #|{"number":"AE8","net":"ECB.core.GND","x":-6.174994,"y":4.87502},
      #|{"number":"AE9","net":"ECB.core.GND","x":-5.525007,"y":4.87502},
      #|{"number":"AE11","net":"ECB.core.GND","x":-4.224786,"y":4.875027},
      #|{"number":"AE12","net":"ECB.core.GND","x":-3.5748,"y":4.875027},
      #|{"number":"AE13","net":"ECB.core.GND","x":-2.924813,"y":4.875027},
      #|{"number":"AE14","net":"ECB.core.GND","x":-2.274826,"y":4.875027},
      #|{"number":"AE15","net":"ECB.core.GND","x":-1.624839,"y":4.875027},
      #|{"number":"AE16","net":"ECB.core.GND","x":-0.975107,"y":4.875027},
      #|{"number":"AE18","net":"ECB.core.GND","x":0.325121,"y":4.875027},
      #|{"number":"AE19","net":"ECB.core.GND","x":0.9751,"y":4.87502},
      #|{"number":"AE20","net":"ECB.core.GND","x":1.625087,"y":4.87502},
      #|{"number":"AE21","net":"ECB.core.GND","x":2.275081,"y":4.875027},
      #|{"number":"AE22","net":"ECB.core.VDD_NPU_S0","x":2.92506,"y":4.87502},
      #|{"number":"AE23","net":"ECB.core.VDD_NPU_S0","x":3.574792,"y":4.87502},
      #|{"number":"AE24","net":"ECB.core.GND","x":4.224779,"y":4.87502},
      #|{"number":"AE26","net":"ECB.core.GND","x":5.525262,"y":4.87502},
      #|{"number":"AE27","net":"","x":6.174994,"y":4.87502},
      #|{"number":"AE28","net":"ECB.core.GPIO3_B2","x":6.824981,"y":4.87502},
      #|{"number":"AE29","net":"","x":7.475222,"y":4.87502},
      #|{"number":"AE30","net":"ECB.core.GPIO2_C5","x":8.125208,"y":4.87502},
      #|{"number":"AE31","net":"ECB.core.GMAC0_RXDV_CRS","x":8.775188,"y":4.875027},
      #|{"number":"AE32","net":"ECB.core.GMAC0_RXCLK","x":9.425175,"y":4.875027},
      #|{"number":"AE33","net":"ECB.core.GMAC0_TXCLK_R","x":10.075161,"y":4.875027},
      #|{"number":"AE34","net":"ECB.core.GMAC0_TXEN_R","x":10.724894,"y":4.875027},
      #|{"number":"AF1","net":"ECB.core.SDMMC_D3","x":-10.724901,"y":5.525007},
      #|{"number":"AF2","net":"ECB.core.SDMMC_D2","x":-10.074914,"y":5.525007},
      #|{"number":"AF3","net":"","x":-9.424927,"y":5.525007},
      #|{"number":"AF4","net":"ECB.core.GND","x":-8.774941,"y":5.525007},
      #|{"number":"AF5","net":"","x":-8.125208,"y":5.525007},
      #|{"number":"AF6","net":"","x":-7.475222,"y":5.525007},
      #|{"number":"AF7","net":"ECB.core.GND","x":-6.824726,"y":5.525007},
      #|{"number":"AF8","net":"ECB.core.GND","x":-6.174994,"y":5.525007},
      #|{"number":"AF11","net":"ECB.core.GND","x":-4.224779,"y":5.525007},
      #|{"number":"AF12","net":"ECB.core.GND","x":-3.5748,"y":5.525014},
      #|{"number":"AF13","net":"ECB.core.GND","x":-2.924813,"y":5.525014},
      #|{"number":"AF14","net":"ECB.core.GND","x":-2.274826,"y":5.525014},
      #|{"number":"AF15","net":"ECB.core.GND","x":-1.624839,"y":5.525014},
      #|{"number":"AF16","net":"ECB.core.GND","x":-0.975107,"y":5.525014},
      #|{"number":"AF18","net":"","x":0.325114,"y":5.525007},
      #|{"number":"AF19","net":"","x":0.9751,"y":5.525007},
      #|{"number":"AF20","net":"ECB.core.NetC242_1","x":1.625094,"y":5.525014},
      #|{"number":"AF21","net":"ECB.core.GND","x":2.275074,"y":5.525007},
      #|{"number":"AF22","net":"ECB.core.GND","x":2.92506,"y":5.525007},
      #|{"number":"AF24","net":"ECB.core.GND","x":4.224779,"y":5.525007},
      #|{"number":"AF25","net":"ECB.core.GND","x":4.875275,"y":5.525007},
      #|{"number":"AF27","net":"ECB.core.GND","x":6.174994,"y":5.525007},
      #|{"number":"AF28","net":"ECB.core.GND","x":6.824981,"y":5.525007},
      #|{"number":"AF29","net":"ECB.core.GND","x":7.475222,"y":5.525007},
      #|{"number":"AF30","net":"ECB.core.GND","x":8.125208,"y":5.525007},
      #|{"number":"AF31","net":"ECB.core.GND","x":8.775195,"y":5.525007},
      #|{"number":"AF32","net":"ECB.core.GND","x":9.425175,"y":5.525014},
      #|{"number":"AF33","net":"ECB.core.GPIO4_C6","x":10.075161,"y":5.525014},
      #|{"number":"AF34","net":"ECB.core.GMAC0_MCLKINOUT_R","x":10.724894,"y":5.525014},
      #|{"number":"AG1","net":"ECB.core.HDMI_TX0_SBDN","x":-10.724901,"y":6.174994},
      #|{"number":"AG2","net":"ECB.core.HDMI_TX0_SBDP","x":-10.074914,"y":6.174994},
      #|{"number":"AG3","net":"ECB.core.GND","x":-9.424927,"y":6.174994},
      #|{"number":"AG4","net":"","x":-8.774941,"y":6.174994},
      #|{"number":"AG5","net":"","x":-8.125208,"y":6.174994},
      #|{"number":"AG6","net":"ECB.core.GND","x":-7.475222,"y":6.174994},
      #|{"number":"AG7","net":"ECB.core.GND","x":-6.824726,"y":6.174994},
      #|{"number":"AG9","net":"ECB.core.NetR57_1","x":-5.525007,"y":6.174994},
      #|{"number":"AG10","net":"ECB.core.GND","x":-4.87502,"y":6.174994},
      #|{"number":"AG11","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-4.224779,"y":6.174994},
      #|{"number":"AG12","net":"ECB.core.GND","x":-3.574792,"y":6.174994},
      #|{"number":"AG13","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-2.924813,"y":6.175001},
      #|{"number":"AG14","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-2.274826,"y":6.175001},
      #|{"number":"AG15","net":"ECB.core.GND","x":-1.624839,"y":6.175001},
      #|{"number":"AG16","net":"ECB.core.NetR59_1","x":-0.975107,"y":6.175001},
      #|{"number":"AG18","net":"ECB.core.GND","x":0.325114,"y":6.174994},
      #|{"number":"AG19","net":"","x":0.975107,"y":6.175001},
      #|{"number":"AG20","net":"ECB.core.NetC244_2","x":1.625087,"y":6.174994},
      #|{"number":"AG21","net":"ECB.core.GND","x":2.275074,"y":6.174994},
      #|{"number":"AG22","net":"ECB.core.GND","x":2.92506,"y":6.174994},
      #|{"number":"AG23","net":"","x":3.574792,"y":6.174994},
      #|{"number":"AG24","net":"","x":4.224779,"y":6.174994},
      #|{"number":"AG25","net":"","x":4.875275,"y":6.174994},
      #|{"number":"AG26","net":"","x":5.525262,"y":6.174994},
      #|{"number":"AG28","net":"","x":6.824981,"y":6.174994},
      #|{"number":"AG29","net":"","x":7.475222,"y":6.174994},
      #|{"number":"AG30","net":"ECB.core.GND","x":8.125208,"y":6.174994},
      #|{"number":"AG31","net":"","x":8.775195,"y":6.174994},
      #|{"number":"AG32","net":"","x":9.425182,"y":6.174994},
      #|{"number":"AG33","net":"","x":10.075161,"y":6.175001},
      #|{"number":"AG34","net":"","x":10.724894,"y":6.175001},
      #|{"number":"AH2","net":"ECB.core.HDMI_TX0_D3N","x":-10.074914,"y":6.824726},
      #|{"number":"AH3","net":"ECB.core.HDMI_TX0_D3P","x":-9.424927,"y":6.824726},
      #|{"number":"AH4","net":"ECB.core.GND","x":-8.774941,"y":6.824726},
      #|{"number":"AH5","net":"","x":-8.125208,"y":6.824726},
      #|{"number":"AH6","net":"","x":-7.475222,"y":6.824726},
      #|{"number":"AH8","net":"ECB.core.GND","x":-6.174994,"y":6.824726},
      #|{"number":"AH9","net":"ECB.core.NetR58_1","x":-5.525007,"y":6.824726},
      #|{"number":"AH10","net":"ECB.core.VDD_0V75_S0","x":-4.87502,"y":6.824726},
      #|{"number":"AH11","net":"ECB.core.GND","x":-4.224779,"y":6.824726},
      #|{"number":"AH12","net":"ECB.core.GND","x":-3.574792,"y":6.824726},
      #|{"number":"AH13","net":"ECB.core.VDDA_0V85_S0","x":-2.924813,"y":6.824733},
      #|{"number":"AH14","net":"ECB.core.VDDA_0V85_S0","x":-2.274826,"y":6.824733},
      #|{"number":"AH15","net":"ECB.core.GND","x":-1.624832,"y":6.824726},
      #|{"number":"AH16","net":"ECB.core.NetR55_1","x":-0.975107,"y":6.824733},
      #|{"number":"AH18","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.325114,"y":6.824726},
      #|{"number":"AH19","net":"","x":0.975107,"y":6.824733},
      #|{"number":"AH20","net":"ECB.core.VDDA_1V2_S0","x":1.625087,"y":6.824726},
      #|{"number":"AH21","net":"ECB.core.GND","x":2.275074,"y":6.824726},
      #|{"number":"AH22","net":"ECB.core.GND","x":2.92506,"y":6.824726},
      #|{"number":"AH23","net":"ECB.core.GND","x":3.574792,"y":6.824726},
      #|{"number":"AH24","net":"","x":4.224779,"y":6.824726},
      #|{"number":"AH25","net":"","x":4.875275,"y":6.824726},
      #|{"number":"AH26","net":"","x":5.525262,"y":6.824726},
      #|{"number":"AH27","net":"ECB.core.GPIO3_A6","x":6.174994,"y":6.824726},
      #|{"number":"AH29","net":"","x":7.475222,"y":6.824726},
      #|{"number":"AH30","net":"","x":8.125208,"y":6.824726},
      #|{"number":"AH31","net":"","x":8.775195,"y":6.824726},
      #|{"number":"AH32","net":"","x":9.425182,"y":6.824726},
      #|{"number":"AH33","net":"","x":10.075169,"y":6.824726},
      #|{"number":"AH34","net":"","x":10.724894,"y":6.824733},
      #|{"number":"AJ1","net":"ECB.core.HDMI_TX0_D0N","x":-10.724901,"y":7.475222},
      #|{"number":"AJ2","net":"ECB.core.HDMI_TX0_D0P","x":-10.074914,"y":7.475222},
      #|{"number":"AJ3","net":"ECB.core.GND","x":-9.424927,"y":7.475222},
      #|{"number":"AJ4","net":"","x":-8.774941,"y":7.475222},
      #|{"number":"AJ5","net":"","x":-8.125208,"y":7.475222},
      #|{"number":"AJ7","net":"ECB.core.GND","x":-6.824726,"y":7.475222},
      #|{"number":"AJ8","net":"ECB.core.GND","x":-6.174994,"y":7.475222},
      #|{"number":"AJ9","net":"ECB.core.GND","x":-5.525007,"y":7.475222},
      #|{"number":"AJ10","net":"ECB.core.VCCA_3V3_S0","x":-4.87502,"y":7.475222},
      #|{"number":"AJ11","net":"ECB.core.GND","x":-4.224779,"y":7.475222},
      #|{"number":"AJ12","net":"ECB.core.GND","x":-3.574792,"y":7.475222},
      #|{"number":"AJ13","net":"ECB.core.VDDA_0V85_S0","x":-2.924806,"y":7.475222},
      #|{"number":"AJ14","net":"ECB.core.VDDA_0V85_S0","x":-2.274826,"y":7.475215},
      #|{"number":"AJ15","net":"ECB.core.GND","x":-1.624839,"y":7.475215},
      #|{"number":"AJ16","net":"ECB.core.GND","x":-0.975114,"y":7.475222},
      #|{"number":"AJ18","net":"ECB.core.GND","x":0.325114,"y":7.475222},
      #|{"number":"AJ19","net":"","x":0.9751,"y":7.475222},
      #|{"number":"AJ20","net":"ECB.core.VCC_1V8_S0","x":1.625087,"y":7.475222},
      #|{"number":"AJ21","net":"ECB.core.GND","x":2.275074,"y":7.475222},
      #|{"number":"AJ22","net":"ECB.core.GND","x":2.92506,"y":7.475222},
      #|{"number":"AJ23","net":"ECB.core.GND","x":3.575047,"y":7.475222},
      #|{"number":"AJ24","net":"","x":4.224779,"y":7.475222},
      #|{"number":"AJ25","net":"ECB.core.HDMI_TX0_SDA_M0","x":4.875275,"y":7.475222},
      #|{"number":"AJ26","net":"ECB.core.PCIE30X4_WAKEN_M1","x":5.525262,"y":7.475222},
      #|{"number":"AJ27","net":"ECB.core.PCIE30X4_PERSTN_M1","x":6.174994,"y":7.475222},
      #|{"number":"AJ28","net":"ECB.core.HDMI_TX0_SCL_M0","x":6.824981,"y":7.475222},
      #|{"number":"AJ30","net":"ECB.core.GND","x":8.125208,"y":7.475222},
      #|{"number":"AJ31","net":"","x":8.775195,"y":7.475222},
      #|{"number":"AJ32","net":"","x":9.425175,"y":7.475215},
      #|{"number":"AJ33","net":"","x":10.075169,"y":7.475222},
      #|{"number":"AJ34","net":"","x":10.724901,"y":7.475222},
      #|{"number":"AK2","net":"ECB.core.HDMI_TX0_D1N","x":-10.074914,"y":8.125208},
      #|{"number":"AK3","net":"ECB.core.HDMI_TX0_D1P","x":-9.424927,"y":8.125208},
      #|{"number":"AK4","net":"ECB.core.GND","x":-8.774941,"y":8.125208},
      #|{"number":"AK5","net":"ECB.core.GND","x":-8.125208,"y":8.125208},
      #|{"number":"AK6","net":"ECB.core.USB20_HOST0_DP","x":-7.475222,"y":8.125208},
      #|{"number":"AK7","net":"ECB.core.GND","x":-6.824726,"y":8.125208},
      #|{"number":"AK8","net":"ECB.core.TYPEC1_USB20_OTG_ID","x":-6.174994,"y":8.125208},
      #|{"number":"AK9","net":"ECB.core.TYPEC1_USB20_OTG_DP","x":-5.525007,"y":8.125208},
      #|{"number":"AK10","net":"ECB.core.GND","x":-4.87502,"y":8.125208},
      #|{"number":"AK11","net":"ECB.core.GND","x":-4.224779,"y":8.125208},
      #|{"number":"AK12","net":"ECB.core.GND","x":-3.574792,"y":8.125208},
      #|{"number":"AK13","net":"ECB.core.GND","x":-2.924813,"y":8.125201},
      #|{"number":"AK14","net":"ECB.core.GND","x":-2.274826,"y":8.125201},
      #|{"number":"AK15","net":"","x":-1.624832,"y":8.125208},
      #|{"number":"AK16","net":"ECB.core.SARADC_IN2","x":-0.9751,"y":8.125208},
      #|{"number":"AK17","net":"","x":-0.325128,"y":8.125208},
      #|{"number":"AK18","net":"","x":0.325121,"y":8.125201},
      #|{"number":"AK19","net":"","x":0.9751,"y":8.125208},
      #|{"number":"AK20","net":"","x":1.625087,"y":8.125208},
      #|{"number":"AK21","net":"","x":2.275074,"y":8.125208},
      #|{"number":"AK22","net":"","x":2.92506,"y":8.125208},
      #|{"number":"AK23","net":"ECB.core.GND","x":3.574792,"y":8.125208},
      #|{"number":"AK24","net":"ECB.core.HDMI_TX0_CEC_M0","x":4.224779,"y":8.125208},
      #|{"number":"AK25","net":"","x":4.875275,"y":8.125208},
      #|{"number":"AK26","net":"ECB.core.PCIE30X2_PERSTN_M1","x":5.525262,"y":8.125208},
      #|{"number":"AK27","net":"","x":6.174994,"y":8.125208},
      #|{"number":"AK28","net":"ECB.core.GND","x":6.824981,"y":8.125208},
      #|{"number":"AK29","net":"ECB.core.GND","x":7.475222,"y":8.125208},
      #|{"number":"AK30","net":"","x":8.125208,"y":8.125208},
      #|{"number":"AK31","net":"","x":8.775188,"y":8.125201},
      #|{"number":"AK32","net":"","x":9.425182,"y":8.125208},
      #|{"number":"AK33","net":"","x":10.075169,"y":8.125208},
      #|{"number":"AK34","net":"","x":10.724901,"y":8.125208},
      #|{"number":"AL1","net":"ECB.core.HDMI_TX0_D2N","x":-10.724901,"y":8.774941},
      #|{"number":"AL2","net":"ECB.core.HDMI_TX0_D2P","x":-10.074914,"y":8.774941},
      #|{"number":"AL3","net":"ECB.core.GND","x":-9.424927,"y":8.774941},
      #|{"number":"AL4","net":"ECB.core.GND","x":-8.774941,"y":8.774941},
      #|{"number":"AL5","net":"ECB.core.GND","x":-8.125208,"y":8.774941},
      #|{"number":"AL6","net":"ECB.core.USB20_HOST0_DM","x":-7.475222,"y":8.774941},
      #|{"number":"AL7","net":"ECB.core.USB20_HOST1_DP","x":-6.824726,"y":8.774941},
      #|{"number":"AL8","net":"ECB.core.TYPEC1_USB20_VBUSDET","x":-6.174994,"y":8.774941},
      #|{"number":"AL9","net":"ECB.core.TYPEC1_USB20_OTG_DM","x":-5.525007,"y":8.774941},
      #|{"number":"AL10","net":"ECB.core.TYPEC1_SBU1","x":-4.87502,"y":8.774941},
      #|{"number":"AL11","net":"ECB.core.GND","x":-4.224779,"y":8.774941},
      #|{"number":"AL12","net":"ECB.core.TYPEC0_USB20_OTG_DP","x":-3.574792,"y":8.774941},
      #|{"number":"AL13","net":"ECB.core.GND","x":-2.924813,"y":8.774934},
      #|{"number":"AL14","net":"ECB.core.TYPEC0_USB20_OTG_ID","x":-2.274826,"y":8.774934},
      #|{"number":"AL15","net":"ECB.core.TYPEC0_SBU1","x":-1.624832,"y":8.774941},
      #|{"number":"AL16","net":"ECB.core.RECOVERY_KEY","x":-0.9751,"y":8.774941},
      #|{"number":"AL17","net":"","x":-0.325121,"y":8.774934},
      #|{"number":"AL18","net":"","x":0.325114,"y":8.774941},
      #|{"number":"AL19","net":"","x":0.9751,"y":8.774941},
      #|{"number":"AL20","net":"","x":1.625087,"y":8.774941},
      #|{"number":"AL21","net":"","x":2.275074,"y":8.774941},
      #|{"number":"AL22","net":"","x":2.92506,"y":8.774941},
      #|{"number":"AL23","net":"ECB.core.GND","x":3.574792,"y":8.774941},
      #|{"number":"AL24","net":"ECB.core.GPIO4_B1","x":4.224779,"y":8.774941},
      #|{"number":"AL25","net":"ECB.core.GND","x":4.875275,"y":8.774941},
      #|{"number":"AL26","net":"ECB.core.PCIE30X4_CLKREQN_M1","x":5.525262,"y":8.774941},
      #|{"number":"AL27","net":"ECB.core.PCIE30X2_CLKREQN_M1","x":6.174994,"y":8.774941},
      #|{"number":"AL28","net":"","x":6.824981,"y":8.774941},
      #|{"number":"AL29","net":"ECB.core.GPIO4_A3","x":7.475222,"y":8.774941},
      #|{"number":"AL30","net":"","x":8.125208,"y":8.774941},
      #|{"number":"AL31","net":"","x":8.775195,"y":8.774941},
      #|{"number":"AL32","net":"","x":9.425182,"y":8.774941},
      #|{"number":"AL33","net":"","x":10.075169,"y":8.774941},
      #|{"number":"AL34","net":"","x":10.724894,"y":8.774934},
      #|{"number":"AM2","net":"ECB.core.NetR69_1","x":-10.074914,"y":9.424927},
      #|{"number":"AM3","net":"ECB.core.HDMI_TX1_D3P","x":-9.424927,"y":9.424927},
      #|{"number":"AM4","net":"ECB.core.GND","x":-8.774941,"y":9.424927},
      #|{"number":"AM5","net":"ECB.core.HDMI_TX1_D1P","x":-8.125208,"y":9.424927},
      #|{"number":"AM7","net":"ECB.core.USB20_HOST1_DM","x":-6.824726,"y":9.424927},
      #|{"number":"AM8","net":"ECB.core.GND","x":-6.174994,"y":9.424927},
      #|{"number":"AM9","net":"ECB.core.GND","x":-5.525007,"y":9.424927},
      #|{"number":"AM10","net":"ECB.core.TYPEC1_SBU2","x":-4.87502,"y":9.424927},
      #|{"number":"AM12","net":"ECB.core.TYPEC0_USB20_OTG_DM","x":-3.5748,"y":9.42492},
      #|{"number":"AM14","net":"ECB.core.TYPEC0_USB20_VBUSDET","x":-2.274819,"y":9.424927},
      #|{"number":"AM15","net":"ECB.core.TYPEC0_SBU2","x":-1.624839,"y":9.42492},
      #|{"number":"AM16","net":"ECB.core.SARADC_IN0_BOOT","x":-0.975107,"y":9.42492},
      #|{"number":"AM17","net":"ECB.core.SARADC_IN4","x":-0.325121,"y":9.42492},
      #|{"number":"AM18","net":"ECB.core.GND","x":0.325114,"y":9.424927},
      #|{"number":"AM20","net":"ECB.core.GND","x":1.625087,"y":9.424927},
      #|{"number":"AM22","net":"ECB.core.GND","x":2.92506,"y":9.424927},
      #|{"number":"AM23","net":"ECB.core.GND","x":3.574792,"y":9.424927},
      #|{"number":"AM24","net":"ECB.core.GND","x":4.224779,"y":9.424927},
      #|{"number":"AM25","net":"","x":4.875275,"y":9.424927},
      #|{"number":"AM26","net":"ECB.core.GND","x":5.525262,"y":9.424927},
      #|{"number":"AM27","net":"ECB.core.PCIE30X2_WAKEN_M1","x":6.174994,"y":9.424927},
      #|{"number":"AM28","net":"ECB.core.GND","x":6.824981,"y":9.424927},
      #|{"number":"AM29","net":"","x":7.475222,"y":9.424927},
      #|{"number":"AM30","net":"ECB.core.GND","x":8.125208,"y":9.424927},
      #|{"number":"AM31","net":"","x":8.775195,"y":9.424927},
      #|{"number":"AM32","net":"","x":9.425182,"y":9.424927},
      #|{"number":"AM33","net":"","x":10.075161,"y":9.42492},
      #|{"number":"AM34","net":"","x":10.724894,"y":9.42492},
      #|{"number":"AN1","net":"ECB.core.NetR70_1","x":-10.724901,"y":10.074914},
      #|{"number":"AN2","net":"ECB.core.HDMI_TX1_SBDP","x":-10.074914,"y":10.074914},
      #|{"number":"AN3","net":"ECB.core.HDMI_TX1_D3N","x":-9.424927,"y":10.074914},
      #|{"number":"AN4","net":"ECB.core.HDMI_TX1_D0P","x":-8.774941,"y":10.074914},
      #|{"number":"AN5","net":"ECB.core.HDMI_TX1_D1N","x":-8.125208,"y":10.074914},
      #|{"number":"AN6","net":"ECB.core.HDMI_TX1_D2P","x":-7.475222,"y":10.074914},
      #|{"number":"AN7","net":"ECB.core.GND","x":-6.824726,"y":10.074914},
      #|{"number":"AN8","net":"ECB.core.TYPEC1_SSRX1P","x":-6.174994,"y":10.074914},
      #|{"number":"AN9","net":"ECB.core.TYPEC1_SSTX1N","x":-5.525007,"y":10.074914},
      #|{"number":"AN10","net":"ECB.core.TYPEC1_SSRX2P","x":-4.87502,"y":10.074914},
      #|{"number":"AN11","net":"ECB.core.TYPEC1_SSTX2N","x":-4.224786,"y":10.074907},
      #|{"number":"AN12","net":"ECB.core.GND","x":-3.5748,"y":10.074907},
      #|{"number":"AN13","net":"ECB.core.TYPEC0_SSRX1P","x":-2.924806,"y":10.074914},
      #|{"number":"AN14","net":"ECB.core.TYPEC0_SSTX1N","x":-2.274826,"y":10.074907},
      #|{"number":"AN15","net":"ECB.core.TYPEC0_SSRX2P","x":-1.624839,"y":10.074907},
      #|{"number":"AN16","net":"ECB.core.TYPEC0_SSTX2N","x":-0.975107,"y":10.074907},
      #|{"number":"AN17","net":"ECB.core.SARADC_IN3","x":-0.325121,"y":10.074907},
      #|{"number":"AN18","net":"","x":0.325121,"y":10.074907},
      #|{"number":"AN19","net":"","x":0.9751,"y":10.074914},
      #|{"number":"AN20","net":"","x":1.625087,"y":10.074914},
      #|{"number":"AN21","net":"","x":2.275074,"y":10.074914},
      #|{"number":"AN22","net":"","x":2.92506,"y":10.074914},
      #|{"number":"AN23","net":"ECB.core.GND","x":3.574792,"y":10.074914},
      #|{"number":"AN24","net":"ECB.core.MIPI_DPHY0_TX_D0P","x":4.224779,"y":10.074914},
      #|{"number":"AN25","net":"ECB.core.MIPI_DPHY0_TX_D1P","x":4.875275,"y":10.074914},
      #|{"number":"AN26","net":"ECB.core.MIPI_DPHY0_TX_CLKP","x":5.525262,"y":10.074914},
      #|{"number":"AN27","net":"ECB.core.MIPI_DPHY0_TX_D2P","x":6.174994,"y":10.074914},
      #|{"number":"AN28","net":"ECB.core.MIPI_DPHY0_TX_D3P","x":6.824981,"y":10.074914},
      #|{"number":"AN29","net":"ECB.core.MIPI_DPHY0_RX_D0P","x":7.475222,"y":10.074914},
      #|{"number":"AN30","net":"ECB.core.MIPI_DPHY0_RX_D1P","x":8.125208,"y":10.074914},
      #|{"number":"AN31","net":"ECB.core.GND","x":8.775195,"y":10.074914},
      #|{"number":"AN32","net":"ECB.core.MIPI_DPHY0_RX_CLKP","x":9.425175,"y":10.074907},
      #|{"number":"AN33","net":"ECB.core.MIPI_DPHY0_RX_D2P","x":10.075161,"y":10.074907},
      #|{"number":"AN34","net":"ECB.core.MIPI_DPHY0_RX_D3P","x":10.725148,"y":10.074907},
      #|{"number":"AP1","net":"ECB.core.GND","x":-10.724894,"y":10.724894},
      #|{"number":"AP2","net":"ECB.core.HDMI_TX1_SBDN","x":-10.074914,"y":10.724901},
      #|{"number":"AP4","net":"ECB.core.HDMI_TX1_D0N","x":-8.774941,"y":10.724901},
      #|{"number":"AP6","net":"ECB.core.HDMI_TX1_D2N","x":-7.475222,"y":10.724901},
      #|{"number":"AP7","net":"ECB.core.NetR56_1","x":-6.824726,"y":10.724901},
      #|{"number":"AP8","net":"ECB.core.TYPEC1_SSRX1N","x":-6.174994,"y":10.724901},
      #|{"number":"AP9","net":"ECB.core.TYPEC1_SSTX1P","x":-5.525007,"y":10.724901},
      #|{"number":"AP10","net":"ECB.core.TYPEC1_SSRX2N","x":-4.87502,"y":10.724901},
      #|{"number":"AP11","net":"ECB.core.TYPEC1_SSTX2P","x":-4.224786,"y":10.724894},
      #|{"number":"AP12","net":"ECB.core.NetR54_1","x":-3.574792,"y":10.724901},
      #|{"number":"AP13","net":"ECB.core.TYPEC0_SSRX1N","x":-2.924813,"y":10.724894},
      #|{"number":"AP14","net":"ECB.core.TYPEC0_SSTX1P","x":-2.274826,"y":10.724894},
      #|{"number":"AP15","net":"ECB.core.TYPEC0_SSRX2N","x":-1.624839,"y":10.724894},
      #|{"number":"AP16","net":"ECB.core.TYPEC0_SSTX2P","x":-0.975107,"y":10.724894},
      #|{"number":"AP17","net":"ECB.core.GND","x":-0.325121,"y":10.724894},
      #|{"number":"AP18","net":"","x":0.325121,"y":10.724894},
      #|{"number":"AP19","net":"","x":0.975107,"y":10.724894},
      #|{"number":"AP20","net":"","x":1.625087,"y":10.724901},
      #|{"number":"AP21","net":"","x":2.275074,"y":10.724901},
      #|{"number":"AP22","net":"","x":2.92506,"y":10.724901},
      #|{"number":"AP23","net":"ECB.core.GND","x":3.574792,"y":10.724901},
      #|{"number":"AP24","net":"ECB.core.MIPI_DPHY0_TX_D0N","x":4.224779,"y":10.724901},
      #|{"number":"AP25","net":"ECB.core.MIPI_DPHY0_TX_D1N","x":4.875275,"y":10.724901},
      #|{"number":"AP26","net":"ECB.core.MIPI_DPHY0_TX_CLKN","x":5.525262,"y":10.724901},
      #|{"number":"AP27","net":"ECB.core.MIPI_DPHY0_TX_D2N","x":6.174994,"y":10.724901},
      #|{"number":"AP28","net":"ECB.core.MIPI_DPHY0_TX_D3N","x":6.824981,"y":10.724901},
      #|{"number":"AP29","net":"ECB.core.MIPI_DPHY0_RX_D0N","x":7.475222,"y":10.724901},
      #|{"number":"AP30","net":"ECB.core.MIPI_DPHY0_RX_D1N","x":8.125208,"y":10.724901},
      #|{"number":"AP31","net":"ECB.core.MIPI_DPHY0_RX_CLKN","x":8.775188,"y":10.724894},
      #|{"number":"AP32","net":"ECB.core.MIPI_DPHY0_RX_D2N","x":9.425175,"y":10.724894},
      #|{"number":"AP33","net":"ECB.core.MIPI_DPHY0_RX_D3N","x":10.075161,"y":10.724894},
      #|{"number":"AP34","net":"ECB.core.GND","x":10.724894,"y":10.724894},
      #|{"number":"B1","net":"ECB.core.DDR_CH0_DQ11_B","x":-10.724894,"y":-10.075161},
      #|{"number":"B2","net":"ECB.core.DDR_CH1_DQ11_C","x":-10.074907,"y":-10.075161},
      #|{"number":"B3","net":"ECB.core.DDR_CH1_DQ9_C","x":-9.42492,"y":-10.075161},
      #|{"number":"B4","net":"ECB.core.DDR_CH1_DQ15_C","x":-8.774941,"y":-10.075169},
      #|{"number":"B5","net":"ECB.core.DDR_CH1_DQ13_C","x":-8.125208,"y":-10.075169},
      #|{"number":"B6","net":"ECB.core.GND","x":-7.475222,"y":-10.075169},
      #|{"number":"B7","net":"ECB.core.DDR_CH1_DQ5_C","x":-6.824726,"y":-10.075169},
      #|{"number":"B8","net":"ECB.core.DDR_CH1_DQ7_C","x":-6.175001,"y":-10.075161},
      #|{"number":"B9","net":"ECB.core.DDR_CH1_DQ1_C","x":-5.525014,"y":-10.075161},
      #|{"number":"B10","net":"ECB.core.DDR_CH1_DQ3_C","x":-4.875027,"y":-10.075161},
      #|{"number":"B11","net":"ECB.core.DDR_CH1_A5_C","x":-4.224786,"y":-10.075161},
      #|{"number":"B12","net":"ECB.core.DDR_CH1_CLKP_C","x":-3.5748,"y":-10.075161},
      #|{"number":"B13","net":"ECB.core.DDR_CH1_CLKP_D","x":-2.924813,"y":-10.075161},
      #|{"number":"B14","net":"ECB.core.DDR_CH1_A5_D","x":-2.274826,"y":-10.075161},
      #|{"number":"B15","net":"ECB.core.DDR_CH1_DQ3_D","x":-1.624839,"y":-10.075161},
      #|{"number":"B16","net":"ECB.core.DDR_CH1_DQ1_D","x":-0.975107,"y":-10.075161},
      #|{"number":"B17","net":"ECB.core.DDR_CH1_DQ7_D","x":-0.325121,"y":-10.075161},
      #|{"number":"B18","net":"ECB.core.DDR_CH1_DQ5_D","x":0.325121,"y":-10.075161},
      #|{"number":"B19","net":"ECB.core.GND","x":0.975107,"y":-10.075161},
      #|{"number":"B20","net":"ECB.core.DDR_CH1_DQ13_D","x":1.625094,"y":-10.075161},
      #|{"number":"B21","net":"ECB.core.DDR_CH1_DQ15_D","x":2.275081,"y":-10.075161},
      #|{"number":"B22","net":"ECB.core.DDR_CH1_DQ9_D","x":2.92506,"y":-10.075169},
      #|{"number":"B23","net":"ECB.core.DDR_CH1_DQ11_D","x":3.574792,"y":-10.075169},
      #|{"number":"B24","net":"ECB.core.GND","x":4.224786,"y":-10.075161},
      #|{"number":"B25","net":"ECB.core.GPIO1_A4","x":4.875275,"y":-10.075169},
      #|{"number":"B26","net":"ECB.core.HDMI_TX0_HPD_M0","x":5.525255,"y":-10.075161},
      #|{"number":"B27","net":"ECB.core.GND","x":6.174987,"y":-10.075161},
      #|{"number":"B28","net":"ECB.core.PCIE30_PORT1_REF_CLKN","x":6.824981,"y":-10.075169},
      #|{"number":"B29","net":"ECB.core.PCIE30_PORT1_TX1N","x":7.475215,"y":-10.075161},
      #|{"number":"B30","net":"ECB.core.PCIE30_PORT1_TX0P","x":8.125201,"y":-10.075161},
      #|{"number":"B31","net":"ECB.core.PCIE30_PORT1_RX1N","x":8.775188,"y":-10.075161},
      #|{"number":"B32","net":"ECB.core.PCIE30_PORT1_RX0P","x":9.425175,"y":-10.075161},
      #|{"number":"B33","net":"ECB.core.GND","x":10.075161,"y":-10.075161},
      #|{"number":"B34","net":"ECB.core.NetR72_1","x":10.724894,"y":-10.075161},
      #|{"number":"C1","net":"ECB.core.DDR_CH0_DQ9_B","x":-10.724894,"y":-9.425175},
      #|{"number":"C2","net":"ECB.core.DDR_CH0_DQ10_B","x":-10.074907,"y":-9.425175},
      #|{"number":"C3","net":"ECB.core.GND","x":-9.424927,"y":-9.425182},
      #|{"number":"C4","net":"ECB.core.GND","x":-8.774941,"y":-9.425182},
      #|{"number":"C5","net":"ECB.core.GND","x":-8.125208,"y":-9.425182},
      #|{"number":"C6","net":"ECB.core.GND","x":-7.475222,"y":-9.425182},
      #|{"number":"C7","net":"ECB.core.GND","x":-6.824726,"y":-9.425182},
      #|{"number":"C8","net":"ECB.core.GND","x":-6.174994,"y":-9.425182},
      #|{"number":"C9","net":"ECB.core.GND","x":-5.525014,"y":-9.425175},
      #|{"number":"C10","net":"ECB.core.GND","x":-4.875027,"y":-9.425175},
      #|{"number":"C11","net":"ECB.core.GND","x":-4.224786,"y":-9.425175},
      #|{"number":"C12","net":"ECB.core.GND","x":-3.5748,"y":-9.425175},
      #|{"number":"C13","net":"ECB.core.GND","x":-2.924813,"y":-9.425175},
      #|{"number":"C14","net":"ECB.core.GND","x":-2.274826,"y":-9.425175},
      #|{"number":"C15","net":"ECB.core.GND","x":-1.624839,"y":-9.425175},
      #|{"number":"C16","net":"ECB.core.GND","x":-0.975107,"y":-9.425175},
      #|{"number":"C17","net":"ECB.core.GND","x":-0.325121,"y":-9.425175},
      #|{"number":"C18","net":"ECB.core.GND","x":0.325121,"y":-9.425175},
      #|{"number":"C19","net":"","x":0.975107,"y":-9.425175},
      #|{"number":"C20","net":"ECB.core.GND","x":1.625094,"y":-9.425175},
      #|{"number":"C21","net":"ECB.core.GND","x":2.275074,"y":-9.425182},
      #|{"number":"C22","net":"ECB.core.GND","x":2.925067,"y":-9.425175},
      #|{"number":"C23","net":"ECB.core.GND","x":3.5748,"y":-9.425175},
      #|{"number":"C24","net":"ECB.core.HDMI_TX1_HPD_M0","x":4.224786,"y":-9.425175},
      #|{"number":"C25","net":"ECB.core.GPIO1_A7","x":4.875275,"y":-9.425182},
      #|{"number":"C26","net":"ECB.core.GND","x":5.525262,"y":-9.425182},
      #|{"number":"C27","net":"ECB.core.GPIO1_B0","x":6.174987,"y":-9.425175},
      #|{"number":"C28","net":"ECB.core.GND","x":6.824973,"y":-9.425175},
      #|{"number":"C29","net":"ECB.core.PCIE30_PORT1_TX1P","x":7.475215,"y":-9.425175},
      #|{"number":"C30","net":"ECB.core.GND","x":8.125201,"y":-9.425175},
      #|{"number":"C31","net":"ECB.core.PCIE30_PORT1_RX1P","x":8.775188,"y":-9.425175},
      #|{"number":"C32","net":"ECB.core.GND","x":9.425175,"y":-9.425175},
      #|{"number":"C33","net":"ECB.core.PCIE30_PORT0_TX1P","x":10.075161,"y":-9.425175},
      #|{"number":"C34","net":"ECB.core.PCIE30_PORT0_TX1N","x":10.724894,"y":-9.425175},
      #|{"number":"D1","net":"ECB.core.DDR_CH0_DQ15_B","x":-10.724894,"y":-8.775188},
      #|{"number":"D2","net":"ECB.core.DDR_CH0_DQ8_B","x":-10.074914,"y":-8.775195},
      #|{"number":"D3","net":"ECB.core.GND","x":-9.424927,"y":-8.775195},
      #|{"number":"D4","net":"ECB.core.DDR_CH1_DM1_C","x":-8.774941,"y":-8.775195},
      #|{"number":"D5","net":"ECB.core.DDR_CH1_DQS1N_C","x":-8.125208,"y":-8.775195},
      #|{"number":"D7","net":"","x":-6.824726,"y":-8.775195},
      #|{"number":"D9","net":"ECB.core.DDR_CH1_DQS0N_C","x":-5.525007,"y":-8.775195},
      #|{"number":"D10","net":"","x":-4.875027,"y":-8.775188},
      #|{"number":"D11","net":"ECB.core.DDR_CH1_LP4/4X_CKE0_C","x":-4.224786,"y":-8.775188},
      #|{"number":"D13","net":"ECB.core.DDR_CH1_A3_C","x":-2.924813,"y":-8.775188},
      #|{"number":"D14","net":"","x":-2.274826,"y":-8.775188},
      #|{"number":"D16","net":"ECB.core.DDR_CH1_LP4/4X_CKE0_D","x":-0.975107,"y":-8.775188},
      #|{"number":"D17","net":"","x":-0.325121,"y":-8.775188},
      #|{"number":"D19","net":"ECB.core.DDR_CH1_LP4/4X_CS1_D","x":0.975107,"y":-8.775188},
      #|{"number":"D20","net":"ECB.core.DDR_CH1_DM0_D","x":1.625087,"y":-8.775195},
      #|{"number":"D21","net":"ECB.core.DDR_CH1_DQS1P_D","x":2.275081,"y":-8.775188},
      #|{"number":"D22","net":"ECB.core.DDR_CH1_DM1_D","x":2.925067,"y":-8.775188},
      #|{"number":"D23","net":"ECB.core.GND","x":3.5748,"y":-8.775188},
      #|{"number":"D24","net":"ECB.core.GND","x":4.224779,"y":-8.775195},
      #|{"number":"D25","net":"ECB.core.GPIO1_B1","x":4.875275,"y":-8.775195},
      #|{"number":"D26","net":"ECB.core.UART4_RX_M2","x":5.525262,"y":-8.775195},
      #|{"number":"D27","net":"ECB.core.UART4_TX_M2","x":6.174994,"y":-8.775195},
      #|{"number":"D28","net":"ECB.core.I2S0_SDI0","x":6.824973,"y":-8.775188},
      #|{"number":"D29","net":"ECB.core.GPIO1_C6","x":7.475222,"y":-8.775195},
      #|{"number":"D30","net":"ECB.core.I2S0_LRCK","x":8.125201,"y":-8.775188},
      #|{"number":"D31","net":"ECB.core.GND","x":8.775188,"y":-8.775188},
      #|{"number":"D32","net":"ECB.core.PCIE30_PORT0_TX0P","x":9.425175,"y":-8.775188},
      #|{"number":"D33","net":"ECB.core.PCIE30_PORT0_TX0N","x":10.075161,"y":-8.775188},
      #|{"number":"E1","net":"ECB.core.DDR_CH0_DQ13_B","x":-10.724901,"y":-8.125208},
      #|{"number":"E2","net":"ECB.core.DDR_CH0_DQ14_B","x":-10.074914,"y":-8.125208},
      #|{"number":"E3","net":"ECB.core.GND","x":-9.424927,"y":-8.125208},
      #|{"number":"E4","net":"ECB.core.DDR_CH0_DM1_B","x":-8.774941,"y":-8.125208},
      #|{"number":"E5","net":"ECB.core.DDR_CH1_DQS1P_C","x":-8.125208,"y":-8.125208},
      #|{"number":"E6","net":"ECB.core.GND","x":-7.475222,"y":-8.125208},
      #|{"number":"E7","net":"","x":-6.824726,"y":-8.125208},
      #|{"number":"E8","net":"ECB.core.GND","x":-6.174994,"y":-8.125208},
      #|{"number":"E9","net":"ECB.core.DDR_CH1_DQS0P_C","x":-5.525007,"y":-8.125208},
      #|{"number":"E10","net":"","x":-4.87502,"y":-8.125208},
      #|{"number":"E11","net":"ECB.core.DDR_CH1_LP4/4X_CKE1_C","x":-4.224786,"y":-8.125201},
      #|{"number":"E12","net":"ECB.core.GND","x":-3.5748,"y":-8.125201},
      #|{"number":"E13","net":"ECB.core.DDR_CH1_A2_C","x":-2.924813,"y":-8.125201},
      #|{"number":"E14","net":"ECB.core.DDR_CH1_A3_D","x":-2.274826,"y":-8.125201},
      #|{"number":"E16","net":"ECB.core.DDR_CH1_LP4/4X_CKE1_D","x":-0.975107,"y":-8.125201},
      #|{"number":"E17","net":"","x":-0.325121,"y":-8.125201},
      #|{"number":"E18","net":"ECB.core.GND","x":0.325121,"y":-8.125201},
      #|{"number":"E19","net":"ECB.core.DDR_CH1_LP4/4X_CS0_D","x":0.9751,"y":-8.125208},
      #|{"number":"E20","net":"ECB.core.GND","x":1.625094,"y":-8.125201},
      #|{"number":"E21","net":"ECB.core.DDR_CH1_DQS1N_D","x":2.275081,"y":-8.125201},
      #|{"number":"E22","net":"ECB.core.GND","x":2.92506,"y":-8.125208},
      #|{"number":"E23","net":"ECB.core.GND","x":3.574792,"y":-8.125208},
      #|{"number":"E24","net":"ECB.core.UART7_RX_M2","x":4.224779,"y":-8.125208},
      #|{"number":"E25","net":"ECB.core.UART7_TX_M2","x":4.875275,"y":-8.125208},
      #|{"number":"E26","net":"ECB.core.I2C5_SCL_M3","x":5.525262,"y":-8.125208},
      #|{"number":"E27","net":"ECB.core.I2C5_SDA_M3","x":6.174994,"y":-8.125208},
      #|{"number":"E28","net":"ECB.core.GPIO1_D3","x":6.824981,"y":-8.125208},
      #|{"number":"E29","net":"ECB.core.I2S0_SDO0","x":7.475215,"y":-8.125201},
      #|{"number":"E30","net":"ECB.core.GPIO1_C4","x":8.125208,"y":-8.125208},
      #|{"number":"E31","net":"ECB.core.I2S0_SCLK","x":8.775188,"y":-8.125201},
      #|{"number":"E32","net":"ECB.core.GND","x":9.425175,"y":-8.125201},
      #|{"number":"E33","net":"ECB.core.PCIE30_PORT0_REF_CLKP","x":10.075161,"y":-8.125201},
      #|{"number":"E34","net":"ECB.core.PCIE30_PORT0_REF_CLKN","x":10.724894,"y":-8.125201},
      #|{"number":"F1","net":"ECB.core.DDR_CH0_DQ4_B","x":-10.724901,"y":-7.475222},
      #|{"number":"F2","net":"ECB.core.DDR_CH0_DQ12_B","x":-10.074914,"y":-7.475222},
      #|{"number":"F3","net":"ECB.core.GND","x":-9.424927,"y":-7.475222},
      #|{"number":"F4","net":"ECB.core.DDR_CH0_DQS1N_B","x":-8.774941,"y":-7.475222},
      #|{"number":"F5","net":"ECB.core.DDR_CH0_DQS1P_B","x":-8.125208,"y":-7.475222},
      #|{"number":"F7","net":"ECB.core.GND","x":-6.824726,"y":-7.475222},
      #|{"number":"F8","net":"ECB.core.DDR_CH1_DM0_C","x":-6.174994,"y":-7.475222},
      #|{"number":"F9","net":"ECB.core.GND","x":-5.525007,"y":-7.475222},
      #|{"number":"F10","net":"ECB.core.GND","x":-4.87502,"y":-7.475222},
      #|{"number":"F11","net":"ECB.core.GND","x":-4.224779,"y":-7.475222},
      #|{"number":"F12","net":"ECB.core.DDR_CH1_A1_C","x":-3.5748,"y":-7.475215},
      #|{"number":"F13","net":"ECB.core.GND","x":-2.924813,"y":-7.475215},
      #|{"number":"F14","net":"ECB.core.GND","x":-2.274826,"y":-7.475215},
      #|{"number":"F15","net":"ECB.core.GND","x":-1.624839,"y":-7.475215},
      #|{"number":"F16","net":"ECB.core.GND","x":-0.975107,"y":-7.475215},
      #|{"number":"F18","net":"ECB.core.NetR48_2","x":0.325114,"y":-7.475222},
      #|{"number":"F19","net":"ECB.core.GND","x":0.975107,"y":-7.475215},
      #|{"number":"F20","net":"ECB.core.GND","x":1.625094,"y":-7.475215},
      #|{"number":"F21","net":"ECB.core.GND","x":2.275074,"y":-7.475222},
      #|{"number":"F22","net":"ECB.core.GND","x":2.92506,"y":-7.475222},
      #|{"number":"F23","net":"ECB.core.GND","x":3.574792,"y":-7.475222},
      #|{"number":"F24","net":"ECB.core.I2C8_SCL_M2","x":4.224779,"y":-7.475222},
      #|{"number":"F25","net":"ECB.core.I2C8_SDA_M2","x":4.875275,"y":-7.475222},
      #|{"number":"F26","net":"ECB.core.I2C7_SCL_M0","x":5.525262,"y":-7.475222},
      #|{"number":"F27","net":"ECB.core.I2C7_SDA_M0","x":6.174994,"y":-7.475222},
      #|{"number":"F28","net":"","x":6.824981,"y":-7.475222},
      #|{"number":"F30","net":"ECB.core.I2S0_MCLK","x":8.125201,"y":-7.475215},
      #|{"number":"F31","net":"ECB.core.GND","x":8.775195,"y":-7.475222},
      #|{"number":"F32","net":"ECB.core.PCIE30_PORT0_RX1P","x":9.425175,"y":-7.475215},
      #|{"number":"F33","net":"ECB.core.PCIE30_PORT0_RX1N","x":10.075161,"y":-7.475215},
      #|{"number":"G1","net":"ECB.core.DDR_CH0_DQ6_B","x":-10.724901,"y":-6.824981},
      #|{"number":"G2","net":"ECB.core.DDR_CH0_DQ5_B","x":-10.074914,"y":-6.824981},
      #|{"number":"G3","net":"ECB.core.GND","x":-9.424927,"y":-6.824981},
      #|{"number":"G4","net":"ECB.core.DDR_CH0_DM0_B","x":-8.774941,"y":-6.824981},
      #|{"number":"G6","net":"ECB.core.GND","x":-7.475222,"y":-6.824981},
      #|{"number":"G8","net":"ECB.core.NetR47_2","x":-6.174994,"y":-6.824981},
      #|{"number":"G9","net":"","x":-5.525007,"y":-6.824981},
      #|{"number":"G10","net":"ECB.core.GND","x":-4.87502,"y":-6.824981},
      #|{"number":"G11","net":"ECB.core.DDR_CH1_LP4/4X_CS0_C","x":-4.224779,"y":-6.824981},
      #|{"number":"G12","net":"ECB.core.DDR_CH1_A0_C","x":-3.574792,"y":-6.824981},
      #|{"number":"G13","net":"ECB.core.DDR_CH1_A2_D","x":-2.924813,"y":-6.824973},
      #|{"number":"G14","net":"ECB.core.DDR_CH1_A1_D","x":-2.274826,"y":-6.824973},
      #|{"number":"G15","net":"ECB.core.GND","x":-1.624839,"y":-6.824973},
      #|{"number":"G16","net":"ECB.core.DDR_CH1_DQS0N_D","x":-0.975107,"y":-6.824973},
      #|{"number":"G18","net":"","x":0.325121,"y":-6.824973},
      #|{"number":"G19","net":"ECB.core.GND","x":0.9751,"y":-6.824981},
      #|{"number":"G20","net":"ECB.core.VCC_1V8_S0","x":1.625087,"y":-6.824981},
      #|{"number":"G21","net":"ECB.core.GND","x":2.275074,"y":-6.824981},
      #|{"number":"G22","net":"ECB.core.GND","x":2.92506,"y":-6.824981},
      #|{"number":"G23","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":3.574792,"y":-6.824981},
      #|{"number":"G24","net":"ECB.core.VDD_0V75_S0","x":4.224779,"y":-6.824981},
      #|{"number":"G25","net":"ECB.core.GND","x":4.875275,"y":-6.824981},
      #|{"number":"G26","net":"ECB.core.GPIO1_D5","x":5.525262,"y":-6.824981},
      #|{"number":"G27","net":"ECB.core.GPIO1_C1","x":6.174994,"y":-6.824981},
      #|{"number":"G29","net":"ECB.core.GPIO1_C0","x":7.475222,"y":-6.824981},
      #|{"number":"G30","net":"","x":8.125208,"y":-6.824981},
      #|{"number":"G31","net":"","x":8.775188,"y":-6.824973},
      #|{"number":"G32","net":"ECB.core.GND","x":9.425175,"y":-6.824973},
      #|{"number":"G33","net":"ECB.core.PCIE30_PORT0_RX0P","x":10.075169,"y":-6.824981},
      #|{"number":"G34","net":"ECB.core.PCIE30_PORT0_RX0N","x":10.724901,"y":-6.824981},
      #|{"number":"H1","net":"ECB.core.DDR_CH0_DQ0_B","x":-10.724901,"y":-6.174994},
      #|{"number":"H2","net":"ECB.core.DDR_CH0_DQ7_B","x":-10.074914,"y":-6.174994},
      #|{"number":"H3","net":"ECB.core.GND","x":-9.424927,"y":-6.174994},
      #|{"number":"H4","net":"","x":-8.774941,"y":-6.174994},
      #|{"number":"H5","net":"","x":-8.125208,"y":-6.174994},
      #|{"number":"H6","net":"ECB.core.GND","x":-7.475222,"y":-6.174994},
      #|{"number":"H7","net":"ECB.core.NetR46_2","x":-6.824726,"y":-6.174994},
      #|{"number":"H9","net":"","x":-5.525007,"y":-6.174994},
      #|{"number":"H10","net":"ECB.core.GND","x":-4.87502,"y":-6.174994},
      #|{"number":"H11","net":"ECB.core.DDR_CH1_LP4/4X_CS1_C","x":-4.224779,"y":-6.174994},
      #|{"number":"H12","net":"ECB.core.GND","x":-3.574792,"y":-6.174994},
      #|{"number":"H13","net":"ECB.core.VDD2_DDR_S3","x":-2.924806,"y":-6.174994},
      #|{"number":"H14","net":"ECB.core.GND","x":-2.274826,"y":-6.174987},
      #|{"number":"H15","net":"ECB.core.DDR_CH1_A0_D","x":-1.624847,"y":-6.174994},
      #|{"number":"H16","net":"ECB.core.DDR_CH1_DQS0P_D","x":-0.975114,"y":-6.174994},
      #|{"number":"H18","net":"","x":0.325114,"y":-6.174994},
      #|{"number":"H19","net":"ECB.core.GND","x":0.9751,"y":-6.174994},
      #|{"number":"H20","net":"ECB.core.VCC_1V8_S0","x":1.625087,"y":-6.174994},
      #|{"number":"H21","net":"ECB.core.VCC_3V3_S0","x":2.275074,"y":-6.174994},
      #|{"number":"H22","net":"ECB.core.GND","x":2.92506,"y":-6.174994},
      #|{"number":"H23","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":3.574792,"y":-6.174994},
      #|{"number":"H24","net":"ECB.core.VDD_0V75_S0","x":4.224779,"y":-6.174994},
      #|{"number":"H25","net":"ECB.core.GND","x":4.875275,"y":-6.174994},
      #|{"number":"H26","net":"ECB.core.GND","x":5.525262,"y":-6.174994},
      #|{"number":"H28","net":"ECB.core.GND","x":6.824981,"y":-6.174994},
      #|{"number":"H29","net":"","x":7.475222,"y":-6.174994},
      #|{"number":"H30","net":"","x":8.125208,"y":-6.174994},
      #|{"number":"H31","net":"ECB.core.GND","x":8.775195,"y":-6.174994},
      #|{"number":"H32","net":"ECB.core.PCIE20_1_REFCLKP","x":9.425175,"y":-6.174987},
      #|{"number":"H33","net":"ECB.core.PCIE20_1_REFCLKN","x":10.075161,"y":-6.174987},
      #|{"number":"J1","net":"ECB.core.DDR_CH0_DQ2_B","x":-10.724901,"y":-5.525262},
      #|{"number":"J2","net":"ECB.core.DDR_CH0_DQ1_B","x":-10.074914,"y":-5.525262},
      #|{"number":"J3","net":"ECB.core.GND","x":-9.424927,"y":-5.525262},
      #|{"number":"J4","net":"ECB.core.GND","x":-8.774941,"y":-5.525262},
      #|{"number":"J5","net":"ECB.core.GND","x":-8.125208,"y":-5.525262},
      #|{"number":"J6","net":"ECB.core.GND","x":-7.475222,"y":-5.525262},
      #|{"number":"J7","net":"ECB.core.DDR_CH0_DQS0N_B","x":-6.824726,"y":-5.525262},
      #|{"number":"J8","net":"ECB.core.DDR_CH0_DQS0P_B","x":-6.174994,"y":-5.525262},
      #|{"number":"J10","net":"ECB.core.GND","x":-4.87502,"y":-5.525262},
      #|{"number":"J11","net":"ECB.core.GND","x":-4.224779,"y":-5.525262},
      #|{"number":"J12","net":"ECB.core.GND","x":-3.574792,"y":-5.525262},
      #|{"number":"J13","net":"ECB.core.GND","x":-2.924806,"y":-5.525262},
      #|{"number":"J14","net":"ECB.core.GND","x":-2.274819,"y":-5.525262},
      #|{"number":"J15","net":"ECB.core.GND","x":-1.624847,"y":-5.525262},
      #|{"number":"J16","net":"ECB.core.GND","x":-0.975114,"y":-5.525262},
      #|{"number":"J18","net":"ECB.core.GND","x":0.325114,"y":-5.525262},
      #|{"number":"J19","net":"ECB.core.GND","x":0.9751,"y":-5.525262},
      #|{"number":"J20","net":"ECB.core.GND","x":1.625087,"y":-5.525262},
      #|{"number":"J21","net":"ECB.core.GND","x":2.275074,"y":-5.525262},
      #|{"number":"J22","net":"ECB.core.GND","x":2.92506,"y":-5.525262},
      #|{"number":"J23","net":"ECB.core.GND","x":3.574792,"y":-5.525262},
      #|{"number":"J24","net":"ECB.core.GND","x":4.224779,"y":-5.525262},
      #|{"number":"J25","net":"ECB.core.GND","x":4.875275,"y":-5.525262},
      #|{"number":"J27","net":"ECB.core.GND","x":6.174994,"y":-5.525262},
      #|{"number":"J28","net":"ECB.core.GND","x":6.824981,"y":-5.525262},
      #|{"number":"J29","net":"ECB.core.GND","x":7.475222,"y":-5.525262},
      #|{"number":"J30","net":"","x":8.125208,"y":-5.525262},
      #|{"number":"J31","net":"","x":8.775195,"y":-5.525262},
      #|{"number":"J32","net":"ECB.core.GND","x":9.425182,"y":-5.525262},
      #|{"number":"J33","net":"ECB.core.PCIE20_1_RXP","x":10.075161,"y":-5.525255},
      #|{"number":"J34","net":"ECB.core.PCIE20_1_RXN","x":10.724894,"y":-5.525255},
      #|{"number":"K1","net":"ECB.core.DDR_CH0_A4_B","x":-10.724901,"y":-4.875275},
      #|{"number":"K2","net":"ECB.core.DDR_CH0_DQ3_B","x":-10.074914,"y":-4.875275},
      #|{"number":"K3","net":"ECB.core.GND","x":-9.424927,"y":-4.875275},
      #|{"number":"K4","net":"","x":-8.774941,"y":-4.875275},
      #|{"number":"K5","net":"","x":-8.125208,"y":-4.875275},
      #|{"number":"K6","net":"ECB.core.GND","x":-7.475222,"y":-4.875275},
      #|{"number":"K7","net":"","x":-6.824726,"y":-4.875275},
      #|{"number":"K8","net":"ECB.core.GND","x":-6.174994,"y":-4.875275},
      #|{"number":"K9","net":"ECB.core.GND","x":-5.525007,"y":-4.875275},
      #|{"number":"K11","net":"ECB.core.VDDQ_DDR","x":-4.224779,"y":-4.875275},
      #|{"number":"K12","net":"ECB.core.VDDQ_DDR","x":-3.574792,"y":-4.875275},
      #|{"number":"K13","net":"ECB.core.VDDQ_DDR","x":-2.924806,"y":-4.875275},
      #|{"number":"K14","net":"ECB.core.VDDQ_DDR","x":-2.274826,"y":-4.875282},
      #|{"number":"K15","net":"ECB.core.VDDQ_DDR","x":-1.624832,"y":-4.875275},
      #|{"number":"K16","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-0.975107,"y":-4.875268},
      #|{"number":"K18","net":"ECB.core.GND","x":0.325114,"y":-4.875275},
      #|{"number":"K19","net":"ECB.core.VDD_LOGIC_S0","x":0.9751,"y":-4.875275},
      #|{"number":"K20","net":"ECB.core.VDD_LOGIC_S0","x":1.625087,"y":-4.875275},
      #|{"number":"K21","net":"ECB.core.GND","x":2.275074,"y":-4.875275},
      #|{"number":"K22","net":"ECB.core.GND","x":2.92506,"y":-4.875275},
      #|{"number":"K23","net":"ECB.core.VDD_CPU_BIG1_S0","x":3.574792,"y":-4.875275},
      #|{"number":"K24","net":"ECB.core.VDD_CPU_BIG1_S0","x":4.224779,"y":-4.875275},
      #|{"number":"K26","net":"ECB.core.GND","x":5.525262,"y":-4.875275},
      #|{"number":"K27","net":"ECB.core.GND","x":6.174994,"y":-4.875275},
      #|{"number":"K28","net":"ECB.core.GND","x":6.824981,"y":-4.875275},
      #|{"number":"K29","net":"ECB.core.GPIO0_B2","x":7.475222,"y":-4.875275},
      #|{"number":"K30","net":"ECB.core.PMIC_SPI_CS_R","x":8.125208,"y":-4.875275},
      #|{"number":"K31","net":"ECB.core.GND","x":8.775195,"y":-4.875275},
      #|{"number":"K32","net":"ECB.core.GND","x":9.425182,"y":-4.875275},
      #|{"number":"K33","net":"ECB.core.PCIE20_1_TXP","x":10.075169,"y":-4.875275},
      #|{"number":"K34","net":"ECB.core.PCIE20_1_TXN","x":10.724894,"y":-4.875268},
      #|{"number":"L1","net":"ECB.core.GND","x":-10.724901,"y":-4.224779},
      #|{"number":"L2","net":"ECB.core.DDR_CH0_A5_B","x":-10.074914,"y":-4.224779},
      #|{"number":"L3","net":"ECB.core.GND","x":-9.424927,"y":-4.224779},
      #|{"number":"L4","net":"ECB.core.DDR_CH0_LP4/4X_CKE1_B","x":-8.774941,"y":-4.224779},
      #|{"number":"L5","net":"ECB.core.DDR_CH0_LP4/4X_CKE0_B","x":-8.125208,"y":-4.224779},
      #|{"number":"L6","net":"ECB.core.GND","x":-7.475222,"y":-4.224779},
      #|{"number":"L7","net":"ECB.core.DDR_CH0_LP4/4X_CS0_B","x":-6.824726,"y":-4.224779},
      #|{"number":"L8","net":"ECB.core.DDR_CH0_LP4/4X_CS1_B","x":-6.174994,"y":-4.224779},
      #|{"number":"L9","net":"ECB.core.GND","x":-5.525007,"y":-4.224779},
      #|{"number":"L10","net":"ECB.core.VDDQ_DDR","x":-4.87502,"y":-4.224779},
      #|{"number":"L11","net":"ECB.core.VDD_DDR_S0","x":-4.224779,"y":-4.224779},
      #|{"number":"L12","net":"ECB.core.VDD_DDR_S0","x":-3.5748,"y":-4.224786},
      #|{"number":"L13","net":"ECB.core.VDD_DDR_S0","x":-2.924806,"y":-4.224779},
      #|{"number":"L14","net":"ECB.core.VDD_DDR_S0","x":-2.274826,"y":-4.224786},
      #|{"number":"L15","net":"ECB.core.VDDA_DDR_PLL_S0","x":-1.624839,"y":-4.224786},
      #|{"number":"L16","net":"ECB.core.GND","x":-0.975107,"y":-4.224786},
      #|{"number":"L17","net":"ECB.core.VDD_DDR_S0","x":-0.325121,"y":-4.224786},
      #|{"number":"L18","net":"ECB.core.VDD_DDR_S0","x":0.325114,"y":-4.224779},
      #|{"number":"L19","net":"ECB.core.GND","x":0.9751,"y":-4.224779},
      #|{"number":"L20","net":"ECB.core.GND","x":1.625087,"y":-4.224779},
      #|{"number":"L21","net":"ECB.core.GND","x":2.275074,"y":-4.224779},
      #|{"number":"L22","net":"ECB.core.GND","x":2.92506,"y":-4.224779},
      #|{"number":"L23","net":"ECB.core.VDD_CPU_BIG1_S0","x":3.574792,"y":-4.224779},
      #|{"number":"L24","net":"ECB.core.VDD_CPU_BIG1_S0","x":4.224779,"y":-4.224779},
      #|{"number":"L25","net":"ECB.core.GND","x":4.875275,"y":-4.224779},
      #|{"number":"L26","net":"ECB.core.GND","x":5.525262,"y":-4.224779},
      #|{"number":"L27","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":6.174994,"y":-4.224779},
      #|{"number":"L28","net":"ECB.core.VDDA_0V85_S0","x":6.824981,"y":-4.224779},
      #|{"number":"L29","net":"ECB.core.PMIC_SPI_MOSI_R2","x":7.475222,"y":-4.224779},
      #|{"number":"L30","net":"ECB.core.RTC_INT","x":8.125208,"y":-4.224779},
      #|{"number":"L31","net":"ECB.core.GND","x":8.775195,"y":-4.224779},
      #|{"number":"L32","net":"ECB.core.PCIE20_0_REFCLKP","x":9.425175,"y":-4.224786},
      #|{"number":"L33","net":"ECB.core.PCIE20_0_REFCLKN","x":10.075161,"y":-4.224786},
      #|{"number":"M1","net":"ECB.core.DDR_CH0_CLKN_B","x":-10.724901,"y":-3.574792},
      #|{"number":"M2","net":"ECB.core.DDR_CH0_CLKP_B","x":-10.074914,"y":-3.574792},
      #|{"number":"M3","net":"ECB.core.GND","x":-9.424927,"y":-3.574792},
      #|{"number":"M5","net":"ECB.core.DDR_CH0_A1_B","x":-8.125208,"y":-3.574792},
      #|{"number":"M6","net":"ECB.core.GND","x":-7.475222,"y":-3.574792},
      #|{"number":"M7","net":"","x":-6.824726,"y":-3.574792},
      #|{"number":"M8","net":"ECB.core.DDR_CH0_A0_B","x":-6.174994,"y":-3.574792},
      #|{"number":"M9","net":"ECB.core.GND","x":-5.525007,"y":-3.574792},
      #|{"number":"M10","net":"ECB.core.VDDQ_DDR","x":-4.87502,"y":-3.574792},
      #|{"number":"M11","net":"ECB.core.GND","x":-4.224786,"y":-3.5748},
      #|{"number":"M12","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-3.574792,"y":-3.574792},
      #|{"number":"M13","net":"ECB.core.VDDQ_DDR","x":-2.924813,"y":-3.5748},
      #|{"number":"M14","net":"ECB.core.GND","x":-2.274826,"y":-3.5748},
      #|{"number":"M15","net":"ECB.core.GND","x":-1.624839,"y":-3.5748},
      #|{"number":"M16","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.975107,"y":-3.5748},
      #|{"number":"M17","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.325121,"y":-3.5748},
      #|{"number":"M18","net":"ECB.core.GND","x":0.325121,"y":-3.5748},
      #|{"number":"M19","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.9751,"y":-3.574792},
      #|{"number":"M20","net":"ECB.core.GND","x":1.625087,"y":-3.574792},
      #|{"number":"M21","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":2.275074,"y":-3.574792},
      #|{"number":"M22","net":"ECB.core.GND","x":2.92506,"y":-3.574792},
      #|{"number":"M23","net":"ECB.core.VDD_CPU_BIG1_S0","x":3.574792,"y":-3.574792},
      #|{"number":"M24","net":"ECB.core.VDD_CPU_BIG1_S0","x":4.224779,"y":-3.574792},
      #|{"number":"M25","net":"ECB.core.GND","x":4.875275,"y":-3.574792},
      #|{"number":"M26","net":"ECB.core.GND","x":5.525262,"y":-3.574792},
      #|{"number":"M27","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":6.174994,"y":-3.574792},
      #|{"number":"M28","net":"ECB.core.VDDA_0V85_S0","x":6.824981,"y":-3.574792},
      #|{"number":"M29","net":"ECB.core.GND","x":7.475222,"y":-3.574792},
      #|{"number":"M30","net":"ECB.core.PMIC_INT","x":8.125208,"y":-3.574792},
      #|{"number":"M31","net":"ECB.core.RESETn","x":8.775188,"y":-3.5748},
      #|{"number":"M32","net":"ECB.core.GND","x":9.425175,"y":-3.5748},
      #|{"number":"M33","net":"ECB.core.PCIE20_0_TXN","x":10.075169,"y":-3.574792},
      #|{"number":"M34","net":"ECB.core.PCIE20_0_TXP","x":10.724901,"y":-3.574792},
      #|{"number":"N1","net":"ECB.core.DDR_CH0_CLKN_A","x":-10.724901,"y":-2.92506},
      #|{"number":"N2","net":"ECB.core.DDR_CH0_CLKP_A","x":-10.074914,"y":-2.92506},
      #|{"number":"N3","net":"ECB.core.GND","x":-9.424927,"y":-2.92506},
      #|{"number":"N4","net":"ECB.core.DDR_CH0_A3_B","x":-8.774941,"y":-2.92506},
      #|{"number":"N5","net":"ECB.core.DDR_CH0_A2_B","x":-8.125208,"y":-2.92506},
      #|{"number":"N6","net":"ECB.core.GND","x":-7.475222,"y":-2.92506},
      #|{"number":"N7","net":"ECB.core.DDR_CH0_LP4/4X_CKE1_A","x":-6.824726,"y":-2.92506},
      #|{"number":"N8","net":"ECB.core.VDD2_DDR_S3","x":-6.174994,"y":-2.92506},
      #|{"number":"N9","net":"ECB.core.GND","x":-5.525007,"y":-2.92506},
      #|{"number":"N10","net":"ECB.core.VDDQ_DDR","x":-4.87502,"y":-2.92506},
      #|{"number":"N11","net":"ECB.core.GND","x":-4.224779,"y":-2.92506},
      #|{"number":"N12","net":"ECB.core.VDDA_DDR_PLL_S0","x":-3.574792,"y":-2.92506},
      #|{"number":"N13","net":"ECB.core.VDD_DDR_S0","x":-2.924813,"y":-2.925067},
      #|{"number":"N14","net":"ECB.core.GND","x":-2.274826,"y":-2.925067},
      #|{"number":"N15","net":"ECB.core.GND","x":-1.624839,"y":-2.925067},
      #|{"number":"N16","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.975107,"y":-2.925067},
      #|{"number":"N17","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.325121,"y":-2.925067},
      #|{"number":"N18","net":"ECB.core.GND","x":0.325121,"y":-2.925067},
      #|{"number":"N19","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.9751,"y":-2.92506},
      #|{"number":"N20","net":"ECB.core.GND","x":1.625087,"y":-2.92506},
      #|{"number":"N21","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":2.275074,"y":-2.92506},
      #|{"number":"N22","net":"ECB.core.GND","x":2.92506,"y":-2.92506},
      #|{"number":"N23","net":"ECB.core.VDD_CPU_BIG1_S0","x":3.574792,"y":-2.92506},
      #|{"number":"N24","net":"ECB.core.VDD_CPU_BIG1_S0","x":4.224779,"y":-2.92506},
      #|{"number":"N25","net":"ECB.core.GND","x":4.875275,"y":-2.92506},
      #|{"number":"N26","net":"ECB.core.GND","x":5.525262,"y":-2.92506},
      #|{"number":"N27","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":6.174994,"y":-2.92506},
      #|{"number":"N28","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":6.824981,"y":-2.92506},
      #|{"number":"N29","net":"ECB.core.GND","x":7.475222,"y":-2.92506},
      #|{"number":"N30","net":"ECB.core.PMIC_SPI_MOSI_R1","x":8.125208,"y":-2.92506},
      #|{"number":"N31","net":"ECB.core.PMIC_SPI_CLK_R","x":8.775188,"y":-2.925067},
      #|{"number":"N32","net":"ECB.core.GND","x":9.425175,"y":-2.925067},
      #|{"number":"N33","net":"ECB.core.PCIE20_0_RXP","x":10.075169,"y":-2.92506},
      #|{"number":"N34","net":"ECB.core.PCIE20_0_RXN","x":10.724901,"y":-2.92506},
      #|{"number":"P1","net":"ECB.core.GND","x":-10.724901,"y":-2.275074},
      #|{"number":"P2","net":"ECB.core.DDR_CH0_A5_A","x":-10.074914,"y":-2.275074},
      #|{"number":"P3","net":"ECB.core.GND","x":-9.424927,"y":-2.275074},
      #|{"number":"P4","net":"ECB.core.DDR_CH0_A2_A","x":-8.774941,"y":-2.275074},
      #|{"number":"P5","net":"ECB.core.DDR_CH0_A3_A","x":-8.125208,"y":-2.275074},
      #|{"number":"P6","net":"ECB.core.GND","x":-7.475222,"y":-2.275074},
      #|{"number":"P7","net":"ECB.core.DDR_CH0_LP4/4X_CKE0_A","x":-6.824726,"y":-2.275074},
      #|{"number":"P8","net":"ECB.core.GND","x":-6.174994,"y":-2.275074},
      #|{"number":"P9","net":"ECB.core.GND","x":-5.525007,"y":-2.275074},
      #|{"number":"P10","net":"ECB.core.VDDQ_DDR","x":-4.875027,"y":-2.275081},
      #|{"number":"P11","net":"ECB.core.GND","x":-4.224779,"y":-2.275074},
      #|{"number":"P12","net":"ECB.core.VDD_DDR_S0","x":-3.5748,"y":-2.275081},
      #|{"number":"P13","net":"ECB.core.VDD_DDR_S0","x":-2.924813,"y":-2.275081},
      #|{"number":"P14","net":"ECB.core.GND","x":-2.274826,"y":-2.275081},
      #|{"number":"P15","net":"ECB.core.GND","x":-1.624839,"y":-2.275081},
      #|{"number":"P16","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.975107,"y":-2.275081},
      #|{"number":"P17","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.325121,"y":-2.275081},
      #|{"number":"P18","net":"ECB.core.GND","x":0.325121,"y":-2.275081},
      #|{"number":"P19","net":"ECB.core.GND","x":0.975107,"y":-2.275081},
      #|{"number":"P20","net":"ECB.core.GND","x":1.625087,"y":-2.275074},
      #|{"number":"P21","net":"ECB.core.GND","x":2.275074,"y":-2.275074},
      #|{"number":"P22","net":"ECB.core.GND","x":2.92506,"y":-2.275074},
      #|{"number":"P23","net":"ECB.core.VDD_CPU_BIG1_S0","x":3.574792,"y":-2.275074},
      #|{"number":"P24","net":"ECB.core.VDD_CPU_BIG1_S0","x":4.224779,"y":-2.275074},
      #|{"number":"P25","net":"ECB.core.GND","x":4.875275,"y":-2.275074},
      #|{"number":"P26","net":"ECB.core.GND","x":5.525262,"y":-2.275074},
      #|{"number":"P27","net":"ECB.core.VDD_0V75_S3","x":6.174994,"y":-2.275074},
      #|{"number":"P28","net":"ECB.core.VCC_3V3_S3","x":6.824981,"y":-2.275074},
      #|{"number":"P29","net":"ECB.core.UART2_TX_M0_DEBUG","x":7.475222,"y":-2.275074},
      #|{"number":"P30","net":"ECB.core.PCIE30X1_0_PERSTN_M0","x":8.125201,"y":-2.275081},
      #|{"number":"P31","net":"ECB.core.SDMMC_DET","x":8.775188,"y":-2.275081},
      #|{"number":"P32","net":"ECB.core.NetR31_2","x":9.425182,"y":-2.275074},
      #|{"number":"P33","net":"ECB.core.GPIO0_A0","x":10.075161,"y":-2.275081},
      #|{"number":"P34","net":"ECB.core.GND","x":10.724894,"y":-2.275081},
      #|{"number":"R1","net":"ECB.core.DDR_CH0_A4_A","x":-10.724901,"y":-1.625087},
      #|{"number":"R2","net":"ECB.core.DDR_CH0_DQ3_A","x":-10.074914,"y":-1.625087},
      #|{"number":"R3","net":"ECB.core.GND","x":-9.424927,"y":-1.625087},
      #|{"number":"R5","net":"ECB.core.GND","x":-8.125208,"y":-1.625087},
      #|{"number":"R6","net":"ECB.core.DDR_CH0_LP4/4X_CS0_A","x":-7.475222,"y":-1.625087},
      #|{"number":"R7","net":"ECB.core.DDR_CH0_LP4/4X_CS1_A","x":-6.824726,"y":-1.625087},
      #|{"number":"R8","net":"ECB.core.GND","x":-6.174994,"y":-1.625087},
      #|{"number":"R9","net":"ECB.core.GND","x":-5.525014,"y":-1.625094},
      #|{"number":"R10","net":"ECB.core.VDDQ_DDR","x":-4.87502,"y":-1.625087},
      #|{"number":"R11","net":"ECB.core.GND","x":-4.224786,"y":-1.625094},
      #|{"number":"R12","net":"ECB.core.VDD_DDR_S0","x":-3.5748,"y":-1.625094},
      #|{"number":"R13","net":"ECB.core.GND","x":-2.924813,"y":-1.625094},
      #|{"number":"R14","net":"ECB.core.VDD_VDENC_S0","x":-2.274826,"y":-1.625094},
      #|{"number":"R15","net":"ECB.core.GND","x":-1.624839,"y":-1.625094},
      #|{"number":"R16","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.975107,"y":-1.625094},
      #|{"number":"R17","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.325121,"y":-1.625094},
      #|{"number":"R18","net":"ECB.core.GND","x":0.325121,"y":-1.625094},
      #|{"number":"R19","net":"ECB.core.GND","x":0.975107,"y":-1.625094},
      #|{"number":"R20","net":"ECB.core.GND","x":1.625094,"y":-1.625094},
      #|{"number":"R21","net":"ECB.core.GND","x":2.275074,"y":-1.625087},
      #|{"number":"R22","net":"ECB.core.GND","x":2.92506,"y":-1.625087},
      #|{"number":"R23","net":"ECB.core.GND","x":3.574792,"y":-1.625087},
      #|{"number":"R24","net":"ECB.core.GND","x":4.224779,"y":-1.625087},
      #|{"number":"R25","net":"ECB.core.GND","x":4.875275,"y":-1.625087},
      #|{"number":"R26","net":"ECB.core.GND","x":5.525262,"y":-1.625087},
      #|{"number":"R27","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":6.174994,"y":-1.625087},
      #|{"number":"R28","net":"ECB.core.GND","x":6.824981,"y":-1.625087},
      #|{"number":"R29","net":"ECB.core.UART2_RX_M0_DEBUG","x":7.475215,"y":-1.625094},
      #|{"number":"R30","net":"ECB.core.PCIE30X1_0_WAKEN_M0","x":8.125201,"y":-1.625094},
      #|{"number":"R31","net":"ECB.core.CPU_BIG0_VSEL","x":8.775195,"y":-1.625087},
      #|{"number":"R32","net":"ECB.core.PMIC_PWR_CTRL1_R","x":9.425175,"y":-1.625094},
      #|{"number":"R33","net":"ECB.core.GND","x":10.075161,"y":-1.625094},
      #|{"number":"R34","net":"ECB.core.NetC174_2","x":10.724894,"y":-1.625094},
      #|{"number":"T1","net":"ECB.core.DDR_CH0_DQ2_A","x":-10.724894,"y":-0.975107},
      #|{"number":"T2","net":"ECB.core.DDR_CH0_DQ1_A","x":-10.074914,"y":-0.9751},
      #|{"number":"T3","net":"ECB.core.GND","x":-9.424927,"y":-0.9751},
      #|{"number":"T4","net":"ECB.core.DDR_RESET","x":-8.774941,"y":-0.9751},
      #|{"number":"T5","net":"","x":-8.125208,"y":-0.9751},
      #|{"number":"T6","net":"ECB.core.GND","x":-7.475222,"y":-0.9751},
      #|{"number":"T7","net":"ECB.core.DDR_CH0_A0_A","x":-6.824733,"y":-0.975107},
      #|{"number":"T8","net":"ECB.core.DDR_CH0_A1_A","x":-6.175001,"y":-0.975107},
      #|{"number":"T9","net":"ECB.core.GND","x":-5.525007,"y":-0.9751},
      #|{"number":"T10","net":"ECB.core.VDDQ_DDR","x":-4.87502,"y":-0.9751},
      #|{"number":"T11","net":"ECB.core.GND","x":-4.224786,"y":-0.975107},
      #|{"number":"T12","net":"ECB.core.VDD_DDR_S0","x":-3.5748,"y":-0.975107},
      #|{"number":"T13","net":"ECB.core.GND","x":-2.924813,"y":-0.975107},
      #|{"number":"T14","net":"ECB.core.VDD_VDENC_S0","x":-2.274826,"y":-0.975107},
      #|{"number":"T15","net":"ECB.core.GND","x":-1.624839,"y":-0.975107},
      #|{"number":"T16","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.975107,"y":-0.975107},
      #|{"number":"T17","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.325121,"y":-0.975107},
      #|{"number":"T18","net":"ECB.core.GND","x":0.325121,"y":-0.975107},
      #|{"number":"T19","net":"ECB.core.GND","x":0.975107,"y":-0.975107},
      #|{"number":"T20","net":"ECB.core.GND","x":1.625094,"y":-0.975107},
      #|{"number":"T21","net":"ECB.core.VDD_CPU_LIT_S0","x":2.275081,"y":-0.975107},
      #|{"number":"T22","net":"ECB.core.VDD_CPU_LIT_S0","x":2.92506,"y":-0.9751},
      #|{"number":"T23","net":"ECB.core.GND","x":3.574792,"y":-0.9751},
      #|{"number":"T24","net":"ECB.core.GND","x":4.224779,"y":-0.9751},
      #|{"number":"T25","net":"ECB.core.GND","x":4.875275,"y":-0.9751},
      #|{"number":"T26","net":"ECB.core.GND","x":5.525262,"y":-0.9751},
      #|{"number":"T27","net":"ECB.core.GND","x":6.174994,"y":-0.9751},
      #|{"number":"T28","net":"ECB.core.GPIO0_B7","x":6.824981,"y":-0.9751},
      #|{"number":"T29","net":"ECB.core.GPIO0_C6","x":7.475215,"y":-0.975107},
      #|{"number":"T30","net":"ECB.core.PMIC_PWR_CTRL2_R","x":8.125208,"y":-0.9751},
      #|{"number":"T31","net":"ECB.core.PCIE30X1_0_CLKREQN_M0","x":8.775188,"y":-0.975107},
      #|{"number":"T32","net":"ECB.core.PMIC_PWR_CTRL3_R","x":9.425175,"y":-0.975107},
      #|{"number":"T33","net":"ECB.core.GND","x":10.075161,"y":-0.975107},
      #|{"number":"T34","net":"ECB.core.NetR29_1","x":10.724894,"y":-0.975107},
      #|{"number":"U1","net":"ECB.core.DDR_CH0_DQ0_A","x":-10.724894,"y":-0.325121},
      #|{"number":"U2","net":"ECB.core.DDR_CH0_DQ7_A","x":-10.074907,"y":-0.325121},
      #|{"number":"U3","net":"ECB.core.GND","x":-9.424927,"y":-0.325114},
      #|{"number":"U4","net":"ECB.core.DDR_CH0_DQS0N_A","x":-8.774941,"y":-0.325114},
      #|{"number":"U5","net":"ECB.core.DDR_CH0_DQS0P_A","x":-8.125201,"y":-0.325121},
      #|{"number":"U11","net":"ECB.core.VDD_DDR_S0","x":-4.224786,"y":-0.325121},
      #|{"number":"U12","net":"ECB.core.GND","x":-3.5748,"y":-0.325121},
      #|{"number":"U13","net":"ECB.core.GND","x":-2.924813,"y":-0.325121},
      #|{"number":"U14","net":"ECB.core.VDD_VDENC_S0","x":-2.274826,"y":-0.325121},
      #|{"number":"U15","net":"ECB.core.GND","x":-1.624839,"y":-0.325121},
      #|{"number":"U16","net":"ECB.core.GND","x":-0.975107,"y":-0.325121},
      #|{"number":"U17","net":"ECB.core.GND","x":-0.325121,"y":-0.325121},
      #|{"number":"U18","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.325121,"y":-0.325121},
      #|{"number":"U19","net":"ECB.core.GND","x":0.975107,"y":-0.325121},
      #|{"number":"U20","net":"ECB.core.GND","x":1.625094,"y":-0.325121},
      #|{"number":"U21","net":"ECB.core.VDD_CPU_LIT_S0","x":2.275081,"y":-0.325121},
      #|{"number":"U22","net":"ECB.core.VDD_CPU_LIT_S0","x":2.925067,"y":-0.325121},
      #|{"number":"U23","net":"ECB.core.GND","x":3.5748,"y":-0.325121},
      #|{"number":"U24","net":"ECB.core.GND","x":4.224779,"y":-0.325114},
      #|{"number":"U30","net":"ECB.core.GND","x":8.125201,"y":-0.325121},
      #|{"number":"U31","net":"ECB.core.GND","x":8.775188,"y":-0.325121},
      #|{"number":"U32","net":"ECB.core.NPU_VSEL","x":9.425175,"y":-0.325121},
      #|{"number":"U33","net":"ECB.core.GPIO0_D3","x":10.075161,"y":-0.325121},
      #|{"number":"U34","net":"ECB.core.GND","x":10.724894,"y":-0.325121},
      #|{"number":"V1","net":"ECB.core.DDR_CH0_DQ6_A","x":-10.724894,"y":0.325121},
      #|{"number":"V2","net":"ECB.core.DDR_CH0_DQ5_A","x":-10.074907,"y":0.325121},
      #|{"number":"V3","net":"ECB.core.GND","x":-9.42492,"y":0.325121},
      #|{"number":"V4","net":"ECB.core.GND","x":-8.774934,"y":0.325121},
      #|{"number":"V5","net":"ECB.core.GND","x":-8.125208,"y":0.325128},
      #|{"number":"V6","net":"","x":-7.475229,"y":0.325121},
      #|{"number":"V7","net":"","x":-6.824733,"y":0.325121},
      #|{"number":"V8","net":"ECB.core.GND","x":-6.175001,"y":0.325121},
      #|{"number":"V9","net":"ECB.core.GND","x":-5.525014,"y":0.325121},
      #|{"number":"V10","net":"ECB.core.GND","x":-4.875027,"y":0.325121},
      #|{"number":"V11","net":"ECB.core.GND","x":-4.224786,"y":0.325121},
      #|{"number":"V12","net":"ECB.core.VDD_VDENC_S0","x":-3.5748,"y":0.325121},
      #|{"number":"V13","net":"ECB.core.VDD_VDENC_S0","x":-2.924813,"y":0.325121},
      #|{"number":"V14","net":"ECB.core.VDD_VDENC_S0","x":-2.274826,"y":0.325121},
      #|{"number":"V15","net":"ECB.core.GND","x":-1.624839,"y":0.325121},
      #|{"number":"V16","net":"ECB.core.VDD_LOGIC_S0","x":-0.975107,"y":0.325121},
      #|{"number":"V17","net":"ECB.core.VDD_LOGIC_S0","x":-0.325121,"y":0.325121},
      #|{"number":"V18","net":"ECB.core.GND","x":0.325121,"y":0.325121},
      #|{"number":"V19","net":"ECB.core.GND","x":0.975107,"y":0.325121},
      #|{"number":"V20","net":"ECB.core.VDD_0V75_S0","x":1.625094,"y":0.325121},
      #|{"number":"V21","net":"ECB.core.VDD_CPU_LIT_S0","x":2.275081,"y":0.325121},
      #|{"number":"V22","net":"ECB.core.VDD_CPU_LIT_S0","x":2.925067,"y":0.325121},
      #|{"number":"V23","net":"ECB.core.GND","x":3.5748,"y":0.325121},
      #|{"number":"V24","net":"ECB.core.GND","x":4.224786,"y":0.325121},
      #|{"number":"V25","net":"ECB.core.GND","x":4.875268,"y":0.325121},
      #|{"number":"V26","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":5.525255,"y":0.325121},
      #|{"number":"V27","net":"ECB.core.GND","x":6.174987,"y":0.325121},
      #|{"number":"V28","net":"ECB.core.I2C1_SDA_M2","x":6.824981,"y":0.325128},
      #|{"number":"V29","net":"ECB.core.I2C1_SCL_M2","x":7.475215,"y":0.325121},
      #|{"number":"V30","net":"ECB.core.GND","x":8.125201,"y":0.325121},
      #|{"number":"V31","net":"ECB.core.GPIO0_C7","x":8.775188,"y":0.325121},
      #|{"number":"V32","net":"ECB.core.FSPI_D2_M0","x":9.425175,"y":0.325121},
      #|{"number":"V33","net":"ECB.core.EMMC_D7","x":10.075161,"y":0.325121},
      #|{"number":"V34","net":"ECB.core.EMMC_CLKOUT_R","x":10.724894,"y":0.325121},
      #|{"number":"W1","net":"ECB.core.DDR_CH0_DQ4_A","x":-10.724894,"y":0.975107},
      #|{"number":"W2","net":"ECB.core.GND","x":-10.074907,"y":0.975107},
      #|{"number":"W3","net":"ECB.core.GND","x":-9.42492,"y":0.975107},
      #|{"number":"W4","net":"","x":-8.774941,"y":0.9751},
      #|{"number":"W5","net":"","x":-8.125208,"y":0.9751},
      #|{"number":"W6","net":"ECB.core.GND","x":-7.475222,"y":0.975114},
      #|{"number":"W7","net":"ECB.core.GND","x":-6.824733,"y":0.975107},
      #|{"number":"W8","net":"ECB.core.NetR45_2","x":-6.175001,"y":0.975107},
      #|{"number":"W9","net":"ECB.core.GND","x":-5.525014,"y":0.975107},
      #|{"number":"W10","net":"ECB.core.GND","x":-4.875027,"y":0.975107},
      #|{"number":"W11","net":"ECB.core.GND","x":-4.224786,"y":0.975107},
      #|{"number":"W12","net":"ECB.core.GND","x":-3.5748,"y":0.975107},
      #|{"number":"W13","net":"ECB.core.VDD_VDENC_S0","x":-2.924813,"y":0.975107},
      #|{"number":"W14","net":"ECB.core.VDD_VDENC_S0","x":-2.274826,"y":0.975107},
      #|{"number":"W15","net":"ECB.core.GND","x":-1.624839,"y":0.975107},
      #|{"number":"W16","net":"ECB.core.GND","x":-0.975107,"y":0.975107},
      #|{"number":"W17","net":"ECB.core.GND","x":-0.325121,"y":0.975107},
      #|{"number":"W18","net":"ECB.core.GND","x":0.325121,"y":0.975107},
      #|{"number":"W19","net":"ECB.core.GND","x":0.975107,"y":0.975107},
      #|{"number":"W20","net":"ECB.core.GND","x":1.625094,"y":0.975107},
      #|{"number":"W21","net":"ECB.core.VDD_CPU_LIT_S0","x":2.275081,"y":0.975107},
      #|{"number":"W22","net":"ECB.core.VDD_CPU_LIT_S0","x":2.925067,"y":0.975107},
      #|{"number":"W23","net":"ECB.core.GND","x":3.5748,"y":0.975107},
      #|{"number":"W24","net":"ECB.core.GND","x":4.224786,"y":0.975107},
      #|{"number":"W25","net":"ECB.core.VCC_1V8_S0","x":4.875268,"y":0.975107},
      #|{"number":"W26","net":"ECB.core.VCC_3V3_S0","x":5.525262,"y":0.975114},
      #|{"number":"W27","net":"ECB.core.GND","x":6.174994,"y":0.975114},
      #|{"number":"W28","net":"ECB.core.CPU_BIG1_VSEL","x":6.824973,"y":0.975107},
      #|{"number":"W29","net":"ECB.core.I2C0_SDA_M2","x":7.475215,"y":0.975107},
      #|{"number":"W30","net":"ECB.core.I2C0_SCL_M2","x":8.125201,"y":0.975107},
      #|{"number":"W31","net":"","x":8.775188,"y":0.975107},
      #|{"number":"W32","net":"ECB.core.FSPI_CS0N_M0","x":9.425175,"y":0.975107},
      #|{"number":"W33","net":"ECB.core.FSPI_D1_M0","x":10.075161,"y":0.975107},
      #|{"number":"W34","net":"ECB.core.FSPI_CLK_M0","x":10.724894,"y":0.975107},
      #|{"number":"Y1","net":"ECB.core.DDR_CH0_DQ12_A","x":-10.724894,"y":1.624839},
      #|{"number":"Y2","net":"ECB.core.DDR_CH0_DQ13_A","x":-10.074907,"y":1.624839},
      #|{"number":"Y3","net":"ECB.core.GND","x":-9.42492,"y":1.624839},
      #|{"number":"Y4","net":"ECB.core.DDR_CH0_DM0_A","x":-8.774941,"y":1.624832},
      #|{"number":"Y5","net":"ECB.core.GND","x":-8.125208,"y":1.624832},
      #|{"number":"Y6","net":"ECB.core.GND","x":-7.475215,"y":1.624839},
      #|{"number":"Y7","net":"ECB.core.VCCIO_SD_S0","x":-6.824726,"y":1.624832},
      #|{"number":"Y8","net":"ECB.core.GND","x":-6.175001,"y":1.624839},
      #|{"number":"Y9","net":"ECB.core.GND","x":-5.525014,"y":1.624839},
      #|{"number":"Y10","net":"ECB.core.GND","x":-4.875027,"y":1.624839},
      #|{"number":"Y11","net":"ECB.core.GND","x":-4.224786,"y":1.624839},
      #|{"number":"Y12","net":"ECB.core.GND","x":-3.5748,"y":1.624839},
      #|{"number":"Y13","net":"ECB.core.GND","x":-2.924813,"y":1.624839},
      #|{"number":"Y14","net":"ECB.core.GND","x":-2.274826,"y":1.624839},
      #|{"number":"Y15","net":"ECB.core.GND","x":-1.624839,"y":1.624839},
      #|{"number":"Y16","net":"ECB.core.GND","x":-0.975107,"y":1.624839},
      #|{"number":"Y17","net":"ECB.core.GND","x":-0.325121,"y":1.624839},
      #|{"number":"Y18","net":"ECB.core.GND","x":0.325121,"y":1.624839},
      #|{"number":"Y19","net":"ECB.core.GND","x":0.975107,"y":1.624839},
      #|{"number":"Y20","net":"ECB.core.GND","x":1.625094,"y":1.624839},
      #|{"number":"Y21","net":"ECB.core.VDD_CPU_LIT_S0","x":2.275081,"y":1.624839},
      #|{"number":"Y22","net":"ECB.core.VDD_CPU_LIT_S0","x":2.925067,"y":1.624839},
      #|{"number":"Y23","net":"ECB.core.GND","x":3.5748,"y":1.624839},
      #|{"number":"Y24","net":"ECB.core.GND","x":4.224786,"y":1.624839},
      #|{"number":"Y26","net":"ECB.core.VCC_1V8_S0","x":5.525262,"y":1.624847},
      #|{"number":"Y27","net":"","x":6.174994,"y":1.624847},
      #|{"number":"Y28","net":"ECB.core.GND","x":6.824973,"y":1.624839},
      #|{"number":"Y29","net":"ECB.core.GPIO3_C0","x":7.475215,"y":1.624839},
      #|{"number":"Y30","net":"","x":8.125201,"y":1.624839},
      #|{"number":"Y31","net":"","x":8.775188,"y":1.624839},
      #|{"number":"Y32","net":"ECB.core.EMMC_D4","x":9.425175,"y":1.624839},
      #|{"number":"Y33","net":"ECB.core.FSPI_D0_M0","x":10.075161,"y":1.624839},
      #|{"number":"Y34","net":"ECB.core.EMMC_DATA_STROBE","x":10.724894,"y":1.624839}]}
      #|,
      #|{"id":"ECB.core.R127","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR127_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.UART2_TX_M0_DEBUG","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.Q1","value":"SS8050/Y1","footprint":"SOT-23-3_L2.9-W1.3-P1.90-LS2.4-TL","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.NetQ1_1","x":-1.23452,"y":-0.94996},
      #|{"number":"2","net":"ECB.core.GND","x":-1.23452,"y":0.94996},
      #|{"number":"3","net":"ECB.core.NetLED2_2","x":1.26484,"y":0}]}
      #|,
      #|{"id":"ECB.core.R1","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_DDR_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.L2","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL2_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.FB1","value":"120R@100MHz","footprint":"FB0402","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_BIG1_S0","x":-0.45,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":0.45,"y":0}]}
      #|,
      #|{"id":"ECB.core.R39","value":"2.2K","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.I2C1_SDA_M2","x":0.275,"y":0.00008}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_7 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.L11","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL11_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.R132","value":"0R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.TYPEC0_USB20_OTG_DM_R","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_OTG_DM","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R122","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.UART2_RX","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetR122_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R111","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXCLK_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_TXCLK","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.U9","value":"CXDB5CCAM-ML","footprint":"FBGA-200_L15.0-W10.0-BL_K4F6E3S4HM","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"","x":-6.710677,"y":4.214321},
      #|{"number":"A2","net":"","x":-6.710677,"y":3.414315},
      #|{"number":"A3","net":"ECB.core.GND","x":-6.710677,"y":2.614322},
      #|{"number":"A4","net":"ECB.core.VDD2_DDR_S3","x":-6.710677,"y":1.814316},
      #|{"number":"A5","net":"ECB.core.NetR85_2","x":-6.710677,"y":1.014323},
      #|{"number":"A8","net":"ECB.core.NetR86_2","x":-6.710677,"y":-1.385668},
      #|{"number":"A9","net":"ECB.core.VDD2_DDR_S3","x":-6.710677,"y":-2.185674},
      #|{"number":"A10","net":"ECB.core.GND","x":-6.710677,"y":-2.985666},
      #|{"number":"A11","net":"","x":-6.710677,"y":-3.785673},
      #|{"number":"A12","net":"","x":-6.710677,"y":-4.585665},
      #|{"number":"AA1","net":"","x":6.289298,"y":4.214321},
      #|{"number":"AA2","net":"ECB.core.DDR_CH0_DQ0_B","x":6.289298,"y":3.414315},
      #|{"number":"AA3","net":"ECB.core.VDDQ_DDR","x":6.289298,"y":2.614322},
      #|{"number":"AA4","net":"ECB.core.DDR_CH0_DQ7_B","x":6.289298,"y":1.814316},
      #|{"number":"AA5","net":"ECB.core.VDDQ_DDR","x":6.289298,"y":1.014323},
      #|{"number":"AA8","net":"ECB.core.VDDQ_DDR","x":6.289298,"y":-1.385668},
      #|{"number":"AA9","net":"ECB.core.DDR_CH0_DQ15_B","x":6.289298,"y":-2.185674},
      #|{"number":"AA10","net":"ECB.core.VDDQ_DDR","x":6.289298,"y":-2.985666},
      #|{"number":"AA11","net":"ECB.core.DDR_CH0_DQ8_B","x":6.289291,"y":-3.785666},
      #|{"number":"AA12","net":"","x":6.289298,"y":-4.585665},
      #|{"number":"AB1","net":"","x":6.939284,"y":4.214321},
      #|{"number":"AB2","net":"","x":6.939284,"y":3.414315},
      #|{"number":"AB3","net":"ECB.core.GND","x":6.939284,"y":2.614322},
      #|{"number":"AB4","net":"ECB.core.VDD2_DDR_S3","x":6.939277,"y":1.814323},
      #|{"number":"AB5","net":"ECB.core.GND","x":6.939284,"y":1.014323},
      #|{"number":"AB8","net":"ECB.core.GND","x":6.939284,"y":-1.385668},
      #|{"number":"AB9","net":"ECB.core.VDD2_DDR_S3","x":6.939284,"y":-2.185674},
      #|{"number":"AB10","net":"ECB.core.GND","x":6.939284,"y":-2.985666},
      #|{"number":"AB11","net":"","x":6.939284,"y":-3.785673},
      #|{"number":"AB12","net":"","x":6.939284,"y":-4.585665},
      #|{"number":"B1","net":"","x":-6.06069,"y":4.214321},
      #|{"number":"B2","net":"ECB.core.DDR_CH0_DQ0_A","x":-6.06069,"y":3.414315},
      #|{"number":"B3","net":"ECB.core.VDDQ_DDR","x":-6.06069,"y":2.614322},
      #|{"number":"B4","net":"ECB.core.DDR_CH0_DQ7_A","x":-6.060697,"y":1.814323},
      #|{"number":"B5","net":"ECB.core.VDDQ_DDR","x":-6.06069,"y":1.014323},
      #|{"number":"B8","net":"ECB.core.VDDQ_DDR","x":-6.060697,"y":-1.385675},
      #|{"number":"B9","net":"ECB.core.DDR_CH0_DQ15_A","x":-6.06069,"y":-2.185674},
      #|{"number":"B10","net":"ECB.core.VDDQ_DDR","x":-6.06069,"y":-2.985666},
      #|{"number":"B11","net":"ECB.core.DDR_CH0_DQ8_A","x":-6.06069,"y":-3.785673},
      #|{"number":"B12","net":"","x":-6.06069,"y":-4.585665},
      #|{"number":"C1","net":"ECB.core.GND","x":-5.410682,"y":4.214314},
      #|{"number":"C2","net":"ECB.core.DDR_CH0_DQ1_A","x":-5.410682,"y":3.414322},
      #|{"number":"C3","net":"ECB.core.DDR_CH0_DM0_A","x":-5.410675,"y":2.614322},
      #|{"number":"C4","net":"ECB.core.DDR_CH0_DQ6_A","x":-5.410682,"y":1.814323},
      #|{"number":"C5","net":"ECB.core.GND","x":-5.410675,"y":1.014323},
      #|{"number":"C8","net":"ECB.core.GND","x":-5.410682,"y":-1.385675},
      #|{"number":"C9","net":"ECB.core.DDR_CH0_DQ14_A","x":-5.410675,"y":-2.185674},
      #|{"number":"C10","net":"ECB.core.DDR_CH0_DM1_A","x":-5.410682,"y":-2.985674},
      #|{"number":"C11","net":"ECB.core.DDR_CH0_DQ9_A","x":-5.410682,"y":-3.785666},
      #|{"number":"C12","net":"ECB.core.GND","x":-5.410675,"y":-4.585665},
      #|{"number":"D1","net":"ECB.core.VDDQ_DDR","x":-4.760695,"y":4.214314},
      #|{"number":"D2","net":"ECB.core.GND","x":-4.760695,"y":3.414322},
      #|{"number":"D3","net":"ECB.core.DDR_CH0_DQS0P_A","x":-4.760688,"y":2.614322},
      #|{"number":"D4","net":"ECB.core.GND","x":-4.760695,"y":1.814323},
      #|{"number":"D5","net":"ECB.core.VDDQ_DDR","x":-4.760688,"y":1.014323},
      #|{"number":"D8","net":"ECB.core.VDDQ_DDR","x":-4.760695,"y":-1.385675},
      #|{"number":"D9","net":"ECB.core.GND","x":-4.760695,"y":-2.185667},
      #|{"number":"D10","net":"ECB.core.DDR_CH0_DQS1P_A","x":-4.760695,"y":-2.985674},
      #|{"number":"D11","net":"ECB.core.GND","x":-4.760695,"y":-3.785666},
      #|{"number":"D12","net":"ECB.core.VDDQ_DDR","x":-4.760695,"y":-4.585672},
      #|{"number":"E1","net":"ECB.core.GND","x":-4.11068,"y":4.214314},
      #|{"number":"E2","net":"ECB.core.DDR_CH0_DQ2_A","x":-4.11068,"y":3.414322},
      #|{"number":"E3","net":"ECB.core.DDR_CH0_DQS0N_A","x":-4.11068,"y":2.614315},
      #|{"number":"E4","net":"ECB.core.DDR_CH0_DQ5_A","x":-4.11068,"y":1.814323},
      #|{"number":"E5","net":"ECB.core.GND","x":-4.11068,"y":1.014316},
      #|{"number":"E8","net":"ECB.core.GND","x":-4.11068,"y":-1.385675},
      #|{"number":"E9","net":"ECB.core.DDR_CH0_DQ13_A","x":-4.11068,"y":-2.185667},
      #|{"number":"E10","net":"ECB.core.DDR_CH0_DQS1N_A","x":-4.110687,"y":-2.985666},
      #|{"number":"E11","net":"ECB.core.DDR_CH0_DQ10_A","x":-4.11068,"y":-3.785666},
      #|{"number":"E12","net":"ECB.core.GND","x":-4.110687,"y":-4.585665},
      #|{"number":"F1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-3.460694,"y":4.214314},
      #|{"number":"F2","net":"ECB.core.DDR_CH0_DQ3_A","x":-3.460694,"y":3.414322},
      #|{"number":"F3","net":"ECB.core.VDDQ_DDR","x":-3.460701,"y":2.614322},
      #|{"number":"F4","net":"ECB.core.DDR_CH0_DQ4_A","x":-3.460694,"y":1.814323},
      #|{"number":"F5","net":"ECB.core.VDD2_DDR_S3","x":-3.460701,"y":1.014323},
      #|{"number":"F8","net":"ECB.core.VDD2_DDR_S3","x":-3.460694,"y":-1.385675},
      #|{"number":"F9","net":"ECB.core.DDR_CH0_DQ12_A","x":-3.460694,"y":-2.185667},
      #|{"number":"F10","net":"ECB.core.VDDQ_DDR","x":-3.460694,"y":-2.985674},
      #|{"number":"F11","net":"ECB.core.DDR_CH0_DQ11_A","x":-3.460694,"y":-3.785666},
      #|{"number":"F12","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-3.460701,"y":-4.585665},
      #|{"number":"G1","net":"ECB.core.GND","x":-2.810686,"y":4.214321},
      #|{"number":"G2","net":"ECB.core.NetR83_2","x":-2.810686,"y":3.414315},
      #|{"number":"G3","net":"ECB.core.GND","x":-2.810686,"y":2.614322},
      #|{"number":"G4","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-2.810686,"y":1.814316},
      #|{"number":"G5","net":"ECB.core.GND","x":-2.810686,"y":1.014323},
      #|{"number":"G8","net":"ECB.core.GND","x":-2.810686,"y":-1.385668},
      #|{"number":"G9","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-2.810686,"y":-2.185674},
      #|{"number":"G10","net":"ECB.core.GND","x":-2.810686,"y":-2.985666},
      #|{"number":"G11","net":"","x":-2.810679,"y":-3.785666},
      #|{"number":"G12","net":"ECB.core.GND","x":-2.810686,"y":-4.585665},
      #|{"number":"H1","net":"ECB.core.VDD2_DDR_S3","x":-2.160699,"y":4.214321},
      #|{"number":"H2","net":"ECB.core.DDR_CH0_A0_A","x":-2.160699,"y":3.414315},
      #|{"number":"H3","net":"ECB.core.DDR_CH0_LP4/4X_CS1_A","x":-2.160699,"y":2.614322},
      #|{"number":"H4","net":"ECB.core.DDR_CH0_LP4/4X_CS0_A","x":-2.160699,"y":1.814316},
      #|{"number":"H5","net":"ECB.core.VDD2_DDR_S3","x":-2.160699,"y":1.014323},
      #|{"number":"H8","net":"ECB.core.VDD2_DDR_S3","x":-2.160699,"y":-1.385668},
      #|{"number":"H9","net":"ECB.core.DDR_CH0_A2_A","x":-2.160699,"y":-2.185674},
      #|{"number":"H10","net":"ECB.core.DDR_CH0_A3_A","x":-2.160699,"y":-2.985666},
      #|{"number":"H11","net":"ECB.core.DDR_CH0_A4_A","x":-2.160699,"y":-3.785673},
      #|{"number":"H12","net":"ECB.core.VDD2_DDR_S3","x":-2.160699,"y":-4.585665},
      #|{"number":"J1","net":"ECB.core.GND","x":-1.510684,"y":4.214321},
      #|{"number":"J2","net":"ECB.core.DDR_CH0_A1_A","x":-1.510691,"y":3.414322},
      #|{"number":"J3","net":"ECB.core.GND","x":-1.510684,"y":2.614322},
      #|{"number":"J4","net":"ECB.core.NetR87_2","x":-1.510691,"y":1.814323},
      #|{"number":"J5","net":"ECB.core.NetR89_2","x":-1.510684,"y":1.014323},
      #|{"number":"J8","net":"ECB.core.DDR_CH0_CLKP_A","x":-1.510691,"y":-1.385675},
      #|{"number":"J9","net":"ECB.core.DDR_CH0_CLKN_A","x":-1.510684,"y":-2.185674},
      #|{"number":"J10","net":"ECB.core.GND","x":-1.510691,"y":-2.985674},
      #|{"number":"J11","net":"ECB.core.DDR_CH0_A5_A","x":-1.510691,"y":-3.785666},
      #|{"number":"J12","net":"ECB.core.GND","x":-1.510684,"y":-4.585665},
      #|{"number":"K1","net":"ECB.core.VDD2_DDR_S3","x":-0.860705,"y":4.214314},
      #|{"number":"K2","net":"ECB.core.GND","x":-0.860697,"y":3.414315},
      #|{"number":"K3","net":"ECB.core.VDD2_DDR_S3","x":-0.860697,"y":2.614322},
      #|{"number":"K4","net":"ECB.core.GND","x":-0.860705,"y":1.814323},
      #|{"number":"K5","net":"","x":-0.860697,"y":1.014323},
      #|{"number":"K8","net":"","x":-0.860705,"y":-1.385675},
      #|{"number":"K9","net":"ECB.core.GND","x":-0.860705,"y":-2.185667},
      #|{"number":"K10","net":"ECB.core.VDD2_DDR_S3","x":-0.860697,"y":-2.985666},
      #|{"number":"K11","net":"ECB.core.GND","x":-0.860705,"y":-3.785666},
      #|{"number":"K12","net":"ECB.core.VDD2_DDR_S3","x":-0.860697,"y":-4.585665},
      #|{"number":"N1","net":"ECB.core.VDD2_DDR_S3","x":1.089305,"y":4.214321},
      #|{"number":"N2","net":"ECB.core.GND","x":1.089305,"y":3.414315},
      #|{"number":"N3","net":"ECB.core.VDD2_DDR_S3","x":1.089305,"y":2.614322},
      #|{"number":"N4","net":"ECB.core.GND","x":1.089305,"y":1.814316},
      #|{"number":"N5","net":"","x":1.089305,"y":1.014323},
      #|{"number":"N8","net":"","x":1.089305,"y":-1.385668},
      #|{"number":"N9","net":"ECB.core.GND","x":1.089305,"y":-2.185674},
      #|{"number":"N10","net":"ECB.core.VDD2_DDR_S3","x":1.089305,"y":-2.985666},
      #|{"number":"N11","net":"ECB.core.GND","x":1.089312,"y":-3.785666},
      #|{"number":"N12","net":"ECB.core.VDD2_DDR_S3","x":1.089305,"y":-4.585665},
      #|{"number":"P1","net":"ECB.core.GND","x":1.739292,"y":4.214321},
      #|{"number":"P2","net":"ECB.core.DDR_CH0_A1_B","x":1.739292,"y":3.414315},
      #|{"number":"P3","net":"ECB.core.GND","x":1.739292,"y":2.614322},
      #|{"number":"P4","net":"ECB.core.NetR88_2","x":1.739299,"y":1.814323},
      #|{"number":"P5","net":"ECB.core.NetR90_2","x":1.739292,"y":1.014323},
      #|{"number":"P8","net":"ECB.core.DDR_CH0_CLKP_B","x":1.739292,"y":-1.385668},
      #|{"number":"P9","net":"ECB.core.DDR_CH0_CLKN_B","x":1.739292,"y":-2.185674},
      #|{"number":"P10","net":"ECB.core.GND","x":1.739292,"y":-2.985666},
      #|{"number":"P11","net":"ECB.core.DDR_CH0_A5_B","x":1.739292,"y":-3.785673},
      #|{"number":"P12","net":"ECB.core.GND","x":1.739292,"y":-4.585665},
      #|{"number":"R1","net":"ECB.core.VDD2_DDR_S3","x":2.389307,"y":4.214321},
      #|{"number":"R2","net":"ECB.core.DDR_CH0_A0_B","x":2.389307,"y":3.414315},
      #|{"number":"R3","net":"ECB.core.DDR_CH0_LP4/4X_CS1_B","x":2.389307,"y":2.614322},
      #|{"number":"R4","net":"ECB.core.DDR_CH0_LP4/4X_CS0_B","x":2.389307,"y":1.814316},
      #|{"number":"R5","net":"ECB.core.VDD2_DDR_S3","x":2.389307,"y":1.014323},
      #|{"number":"R8","net":"ECB.core.VDD2_DDR_S3","x":2.389307,"y":-1.385668},
      #|{"number":"R9","net":"ECB.core.DDR_CH0_A2_B","x":2.389307,"y":-2.185674},
      #|{"number":"R10","net":"ECB.core.DDR_CH0_A3_B","x":2.389307,"y":-2.985666},
      #|{"number":"R11","net":"ECB.core.DDR_CH0_A4_B","x":2.3893,"y":-3.785666},
      #|{"number":"R12","net":"ECB.core.VDD2_DDR_S3","x":2.389307,"y":-4.585665},
      #|{"number":"T1","net":"ECB.core.GND","x":3.039286,"y":4.214314},
      #|{"number":"T2","net":"ECB.core.NetR84_2","x":3.039293,"y":3.414315},
      #|{"number":"T3","net":"ECB.core.GND","x":3.039293,"y":2.614322},
      #|{"number":"T4","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.039286,"y":1.814323},
      #|{"number":"T5","net":"ECB.core.GND","x":3.039293,"y":1.014323},
      #|{"number":"T8","net":"ECB.core.GND","x":3.039293,"y":-1.385668},
      #|{"number":"T9","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.039293,"y":-2.185674},
      #|{"number":"T10","net":"ECB.core.GND","x":3.039293,"y":-2.985666},
      #|{"number":"T11","net":"ECB.core.DDR_RESET","x":3.039286,"y":-3.785666},
      #|{"number":"T12","net":"ECB.core.GND","x":3.039293,"y":-4.585665},
      #|{"number":"U1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.689301,"y":4.214314},
      #|{"number":"U2","net":"ECB.core.DDR_CH0_DQ3_B","x":3.689301,"y":3.414322},
      #|{"number":"U3","net":"ECB.core.VDDQ_DDR","x":3.689301,"y":2.614315},
      #|{"number":"U4","net":"ECB.core.DDR_CH0_DQ4_B","x":3.689301,"y":1.814323},
      #|{"number":"U5","net":"ECB.core.VDD2_DDR_S3","x":3.689294,"y":1.014323},
      #|{"number":"U8","net":"ECB.core.VDD2_DDR_S3","x":3.689301,"y":-1.385675},
      #|{"number":"U9","net":"ECB.core.DDR_CH0_DQ12_B","x":3.689301,"y":-2.185667},
      #|{"number":"U10","net":"ECB.core.VDDQ_DDR","x":3.689301,"y":-2.985674},
      #|{"number":"U11","net":"ECB.core.DDR_CH0_DQ11_B","x":3.689301,"y":-3.785666},
      #|{"number":"U12","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.689308,"y":-4.585665},
      #|{"number":"V1","net":"ECB.core.GND","x":4.339288,"y":4.214314},
      #|{"number":"V2","net":"ECB.core.DDR_CH0_DQ2_B","x":4.339288,"y":3.414322},
      #|{"number":"V3","net":"ECB.core.DDR_CH0_DQS0N_B","x":4.339288,"y":2.614315},
      #|{"number":"V4","net":"ECB.core.DDR_CH0_DQ5_B","x":4.339288,"y":1.814323},
      #|{"number":"V5","net":"ECB.core.GND","x":4.339288,"y":1.014316},
      #|{"number":"V8","net":"ECB.core.GND","x":4.339288,"y":-1.385675},
      #|{"number":"V9","net":"ECB.core.DDR_CH0_DQ13_B","x":4.339288,"y":-2.185667},
      #|{"number":"V10","net":"ECB.core.DDR_CH0_DQS1N_B","x":4.339288,"y":-2.985674},
      #|{"number":"V11","net":"ECB.core.DDR_CH0_DQ10_B","x":4.339288,"y":-3.785666},
      #|{"number":"V12","net":"ECB.core.GND","x":4.339295,"y":-4.585665},
      #|{"number":"W1","net":"ECB.core.VDDQ_DDR","x":4.989296,"y":4.214321},
      #|{"number":"W2","net":"ECB.core.GND","x":4.989303,"y":3.414322},
      #|{"number":"W3","net":"ECB.core.DDR_CH0_DQS0P_B","x":4.989296,"y":2.614322},
      #|{"number":"W4","net":"ECB.core.GND","x":4.989303,"y":1.814323},
      #|{"number":"W5","net":"ECB.core.VDDQ_DDR","x":4.989296,"y":1.014323},
      #|{"number":"W8","net":"ECB.core.VDDQ_DDR","x":4.989303,"y":-1.385675},
      #|{"number":"W9","net":"ECB.core.GND","x":4.989296,"y":-2.185674},
      #|{"number":"W10","net":"ECB.core.DDR_CH0_DQS1P_B","x":4.989303,"y":-2.985674},
      #|{"number":"W11","net":"ECB.core.GND","x":4.989303,"y":-3.785666},
      #|{"number":"W12","net":"ECB.core.VDDQ_DDR","x":4.989296,"y":-4.585665},
      #|{"number":"Y1","net":"ECB.core.GND","x":5.63929,"y":4.214314},
      #|{"number":"Y2","net":"ECB.core.DDR_CH0_DQ1_B","x":5.639283,"y":3.414315},
      #|{"number":"Y3","net":"ECB.core.DDR_CH0_DM0_B","x":5.639283,"y":2.614322},
      #|{"number":"Y4","net":"ECB.core.DDR_CH0_DQ6_B","x":5.63929,"y":1.814323},
      #|{"number":"Y5","net":"ECB.core.GND","x":5.639283,"y":1.014323},
      #|{"number":"Y8","net":"ECB.core.GND","x":5.639283,"y":-1.385668},
      #|{"number":"Y9","net":"ECB.core.DDR_CH0_DQ14_B","x":5.639283,"y":-2.185674},
      #|{"number":"Y10","net":"ECB.core.DDR_CH0_DM1_B","x":5.639283,"y":-2.985666},
      #|{"number":"Y11","net":"ECB.core.DDR_CH0_DQ9_B","x":5.63929,"y":-3.785666},
      #|{"number":"Y12","net":"ECB.core.GND","x":5.639283,"y":-4.585665}]}
      #|,
      #|{"id":"ECB.core.R113","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXD1_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_TXD1","x":0.275,"y":0.00007}]}
      #|,
      #|{"id":"ECB.core.L5","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL5_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.R134","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_OTG_ID","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R43","value":"2.2K","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.I2C0_SDA_M2","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C88","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C7","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C16","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCCA_3V3_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U13","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.typec_dn","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.R41","value":"2.2K","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.I2C1_SCL_M2","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.R7","value":"20K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC42_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R9","value":"100K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC42_1","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_8 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.U12","value":"W25Q256JWEIQ_C2980994","footprint":"WSON-8_L8.0-W6.0-P1.27-TL-EP-1","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.FSPI_CS0N_M0","x":-3.75002,"y":-1.905},
      #|{"number":"2","net":"ECB.core.FSPI_D1_M0","x":-3.75,"y":-0.635},
      #|{"number":"3","net":"ECB.core.FSPI_D2_M0","x":-3.75,"y":0.635},
      #|{"number":"4","net":"ECB.core.GND","x":-3.75002,"y":1.905},
      #|{"number":"5","net":"ECB.core.FSPI_D0_M0","x":4.05001,"y":1.905},
      #|{"number":"6","net":"ECB.core.FSPI_CLK_M0_R","x":4.04999,"y":0.635},
      #|{"number":"7","net":"ECB.core.FSPI_D3_M0","x":4.04999,"y":-0.635},
      #|{"number":"8","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":4.05001,"y":-1.905},
      #|{"number":"9","net":"ECB.core.GND","x":0.15002,"y":0}]}
      #|,
      #|{"id":"ECB.core.C46","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.L1","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL1_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.R62","value":"100K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SARADC_IN0_BOOT","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R126","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.UART2_TX","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetR126_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.U11","value":"KLMBG2JETD-B041","footprint":"FBGA-153","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"","x":-3.25005,"y":3.25006},
      #|{"number":"A2","net":"","x":-3.25005,"y":2.74993},
      #|{"number":"A3","net":"ECB.core.FSPI_D0_M0","x":-3.25005,"y":2.25006},
      #|{"number":"A4","net":"ECB.core.FSPI_D1_M0","x":-3.25005,"y":1.74993},
      #|{"number":"A5","net":"ECB.core.FSPI_D2_M0","x":-3.25005,"y":1.25006},
      #|{"number":"A6","net":"ECB.core.GND","x":-3.25005,"y":0.74994},
      #|{"number":"A7","net":"","x":-3.25005,"y":0.25006},
      #|{"number":"A8","net":"","x":-3.25005,"y":-0.25006},
      #|{"number":"A9","net":"","x":-3.25005,"y":-0.74993},
      #|{"number":"A10","net":"","x":-3.25005,"y":-1.25006},
      #|{"number":"A11","net":"","x":-3.25005,"y":-1.74993},
      #|{"number":"A12","net":"","x":-3.25005,"y":-2.25006},
      #|{"number":"A13","net":"","x":-3.25005,"y":-2.74993},
      #|{"number":"A14","net":"","x":-3.25005,"y":-3.25006},
      #|{"number":"B1","net":"","x":-2.74993,"y":3.25006},
      #|{"number":"B2","net":"ECB.core.FSPI_D3_M0","x":-2.74993,"y":2.74993},
      #|{"number":"B3","net":"ECB.core.EMMC_D4","x":-2.74993,"y":2.25006},
      #|{"number":"B4","net":"ECB.core.EMMC_D5","x":-2.74993,"y":1.74993},
      #|{"number":"B5","net":"ECB.core.FSPI_CS0N_M0","x":-2.74993,"y":1.25006},
      #|{"number":"B6","net":"ECB.core.EMMC_D7","x":-2.74993,"y":0.74994},
      #|{"number":"B7","net":"","x":-2.74993,"y":0.25006},
      #|{"number":"B8","net":"","x":-2.74993,"y":-0.25006},
      #|{"number":"B9","net":"","x":-2.74993,"y":-0.74993},
      #|{"number":"B10","net":"","x":-2.74993,"y":-1.25006},
      #|{"number":"B11","net":"","x":-2.74993,"y":-1.74993},
      #|{"number":"B12","net":"","x":-2.74993,"y":-2.25006},
      #|{"number":"B13","net":"","x":-2.74993,"y":-2.74993},
      #|{"number":"B14","net":"","x":-2.74993,"y":-3.25006},
      #|{"number":"C1","net":"","x":-2.25006,"y":3.25006},
      #|{"number":"C2","net":"ECB.core.NetC393_2","x":-2.25006,"y":2.74993},
      #|{"number":"C3","net":"","x":-2.25006,"y":2.25006},
      #|{"number":"C4","net":"ECB.core.GND","x":-2.25006,"y":1.74993},
      #|{"number":"C5","net":"","x":-2.25006,"y":1.25006},
      #|{"number":"C6","net":"ECB.core.VCCIO_FLASH","x":-2.25006,"y":0.74994},
      #|{"number":"C7","net":"","x":-2.25006,"y":0.25006},
      #|{"number":"C8","net":"","x":-2.25006,"y":-0.25006},
      #|{"number":"C9","net":"","x":-2.25006,"y":-0.74993},
      #|{"number":"C10","net":"","x":-2.25006,"y":-1.25006},
      #|{"number":"C11","net":"","x":-2.25006,"y":-1.74993},
      #|{"number":"C12","net":"","x":-2.25006,"y":-2.25006},
      #|{"number":"C13","net":"","x":-2.25006,"y":-2.74993},
      #|{"number":"C14","net":"","x":-2.25006,"y":-3.25006},
      #|{"number":"D1","net":"","x":-1.74993,"y":3.25006},
      #|{"number":"D2","net":"","x":-1.74993,"y":2.74993},
      #|{"number":"D3","net":"","x":-1.74993,"y":2.25006},
      #|{"number":"D4","net":"","x":-1.74993,"y":1.74993},
      #|{"number":"D12","net":"","x":-1.74993,"y":-2.25006},
      #|{"number":"D13","net":"","x":-1.74993,"y":-2.74993},
      #|{"number":"D14","net":"","x":-1.74993,"y":-3.25006},
      #|{"number":"E1","net":"","x":-1.25006,"y":3.25006},
      #|{"number":"E2","net":"","x":-1.25006,"y":2.74993},
      #|{"number":"E3","net":"","x":-1.25006,"y":2.25006},
      #|{"number":"E5","net":"","x":-1.25006,"y":1.25006},
      #|{"number":"E6","net":"ECB.core.VCC3V3_FLASH","x":-1.25006,"y":0.74994},
      #|{"number":"E7","net":"ECB.core.GND","x":-1.25006,"y":0.25006},
      #|{"number":"E8","net":"","x":-1.25006,"y":-0.25006},
      #|{"number":"E9","net":"","x":-1.25006,"y":-0.74993},
      #|{"number":"E10","net":"","x":-1.25006,"y":-1.25006},
      #|{"number":"E12","net":"","x":-1.25006,"y":-2.25006},
      #|{"number":"E13","net":"","x":-1.25006,"y":-2.74993},
      #|{"number":"E14","net":"","x":-1.25006,"y":-3.25006},
      #|{"number":"F1","net":"","x":-0.74993,"y":3.25006},
      #|{"number":"F2","net":"","x":-0.74993,"y":2.74993},
      #|{"number":"F3","net":"","x":-0.74993,"y":2.25006},
      #|{"number":"F5","net":"ECB.core.VCC3V3_FLASH","x":-0.74993,"y":1.25006},
      #|{"number":"F10","net":"","x":-0.74993,"y":-1.25006},
      #|{"number":"F12","net":"","x":-0.74993,"y":-2.25006},
      #|{"number":"F13","net":"","x":-0.74993,"y":-2.74993},
      #|{"number":"F14","net":"","x":-0.74993,"y":-3.25006},
      #|{"number":"G1","net":"","x":-0.25006,"y":3.25006},
      #|{"number":"G2","net":"","x":-0.25006,"y":2.74993},
      #|{"number":"G3","net":"","x":-0.25006,"y":2.25006},
      #|{"number":"G5","net":"ECB.core.GND","x":-0.25006,"y":1.25006},
      #|{"number":"G10","net":"","x":-0.25006,"y":-1.25006},
      #|{"number":"G12","net":"","x":-0.25006,"y":-2.25006},
      #|{"number":"G13","net":"","x":-0.25006,"y":-2.74993},
      #|{"number":"G14","net":"","x":-0.25006,"y":-3.25006},
      #|{"number":"H1","net":"","x":0.25007,"y":3.25006},
      #|{"number":"H2","net":"","x":0.25007,"y":2.74993},
      #|{"number":"H3","net":"","x":0.25007,"y":2.25006},
      #|{"number":"H5","net":"ECB.core.NetR118_2","x":0.25007,"y":1.25006},
      #|{"number":"H10","net":"ECB.core.GND","x":0.25007,"y":-1.25006},
      #|{"number":"H12","net":"","x":0.25007,"y":-2.25006},
      #|{"number":"H13","net":"","x":0.25007,"y":-2.74993},
      #|{"number":"H14","net":"","x":0.25007,"y":-3.25006},
      #|{"number":"J1","net":"","x":0.74994,"y":3.25006},
      #|{"number":"J2","net":"","x":0.74994,"y":2.74993},
      #|{"number":"J3","net":"","x":0.74994,"y":2.25006},
      #|{"number":"J5","net":"ECB.core.GND","x":0.74994,"y":1.25006},
      #|{"number":"J10","net":"ECB.core.VCC3V3_FLASH","x":0.74994,"y":-1.25006},
      #|{"number":"J12","net":"","x":0.74994,"y":-2.25006},
      #|{"number":"J13","net":"","x":0.74994,"y":-2.74993},
      #|{"number":"J14","net":"","x":0.74994,"y":-3.25006},
      #|{"number":"K1","net":"","x":1.25006,"y":3.25006},
      #|{"number":"K2","net":"","x":1.25006,"y":2.74993},
      #|{"number":"K3","net":"","x":1.25006,"y":2.25006},
      #|{"number":"K5","net":"ECB.core.EMMC_RSTN","x":1.25006,"y":1.25006},
      #|{"number":"K6","net":"","x":1.25006,"y":0.74994},
      #|{"number":"K7","net":"","x":1.25006,"y":0.25006},
      #|{"number":"K8","net":"ECB.core.GND","x":1.25006,"y":-0.25006},
      #|{"number":"K9","net":"ECB.core.VCC3V3_FLASH","x":1.25006,"y":-0.74993},
      #|{"number":"K10","net":"","x":1.25006,"y":-1.25006},
      #|{"number":"K12","net":"","x":1.25006,"y":-2.25006},
      #|{"number":"K13","net":"","x":1.25006,"y":-2.74993},
      #|{"number":"K14","net":"","x":1.25006,"y":-3.25006},
      #|{"number":"L1","net":"","x":1.74994,"y":3.25006},
      #|{"number":"L2","net":"","x":1.74994,"y":2.74993},
      #|{"number":"L3","net":"","x":1.74994,"y":2.25006},
      #|{"number":"L12","net":"","x":1.74994,"y":-2.25006},
      #|{"number":"L13","net":"","x":1.74994,"y":-2.74993},
      #|{"number":"L14","net":"","x":1.74994,"y":-3.25006},
      #|{"number":"M1","net":"","x":2.25006,"y":3.25006},
      #|{"number":"M2","net":"","x":2.25006,"y":2.74993},
      #|{"number":"M3","net":"","x":2.25006,"y":2.25006},
      #|{"number":"M4","net":"ECB.core.VCCIO_FLASH","x":2.25006,"y":1.74993},
      #|{"number":"M5","net":"ECB.core.FSPI_CLK_M0","x":2.25006,"y":1.25006},
      #|{"number":"M6","net":"ECB.core.EMMC_CLKOUT","x":2.25006,"y":0.74994},
      #|{"number":"M7","net":"","x":2.25006,"y":0.25006},
      #|{"number":"M8","net":"","x":2.25006,"y":-0.25006},
      #|{"number":"M9","net":"","x":2.25006,"y":-0.74993},
      #|{"number":"M10","net":"","x":2.25006,"y":-1.25006},
      #|{"number":"M11","net":"","x":2.25006,"y":-1.74993},
      #|{"number":"M12","net":"","x":2.25006,"y":-2.25006},
      #|{"number":"M13","net":"","x":2.25006,"y":-2.74993},
      #|{"number":"M14","net":"","x":2.25006,"y":-3.25006},
      #|{"number":"N1","net":"","x":2.74993,"y":3.25006},
      #|{"number":"N2","net":"ECB.core.GND","x":2.74993,"y":2.74993},
      #|{"number":"N3","net":"","x":2.74993,"y":2.25006},
      #|{"number":"N4","net":"ECB.core.VCCIO_FLASH","x":2.74993,"y":1.74993},
      #|{"number":"N5","net":"ECB.core.GND","x":2.74993,"y":1.25006},
      #|{"number":"N6","net":"","x":2.74993,"y":0.74994},
      #|{"number":"N7","net":"","x":2.74993,"y":0.25006},
      #|{"number":"N8","net":"","x":2.74993,"y":-0.25006},
      #|{"number":"N9","net":"","x":2.74993,"y":-0.74993},
      #|{"number":"N10","net":"","x":2.74993,"y":-1.25006},
      #|{"number":"N11","net":"","x":2.74993,"y":-1.74993},
      #|{"number":"N12","net":"","x":2.74993,"y":-2.25006},
      #|{"number":"N13","net":"","x":2.74993,"y":-2.74993},
      #|{"number":"N14","net":"","x":2.74993,"y":-3.25006},
      #|{"number":"P1","net":"","x":3.25006,"y":3.25006},
      #|{"number":"P2","net":"","x":3.25006,"y":2.74993},
      #|{"number":"P3","net":"ECB.core.VCCIO_FLASH","x":3.25006,"y":2.25006},
      #|{"number":"P4","net":"ECB.core.GND","x":3.25006,"y":1.74993},
      #|{"number":"P5","net":"ECB.core.VCCIO_FLASH","x":3.25006,"y":1.25006},
      #|{"number":"P6","net":"ECB.core.GND","x":3.25006,"y":0.74994},
      #|{"number":"P7","net":"","x":3.25006,"y":0.25006},
      #|{"number":"P8","net":"","x":3.25006,"y":-0.25006},
      #|{"number":"P9","net":"","x":3.25006,"y":-0.74993},
      #|{"number":"P10","net":"","x":3.25006,"y":-1.25006},
      #|{"number":"P11","net":"","x":3.25006,"y":-1.74993},
      #|{"number":"P12","net":"","x":3.25006,"y":-2.25006},
      #|{"number":"P13","net":"","x":3.25006,"y":-2.74993},
      #|{"number":"P14","net":"","x":3.25006,"y":-3.25006}]}
      #|,
      #|{"id":"ECB.core.C35","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R129","value":"2.2R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.typec_dp","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.TYPEC0_USB20_OTG_DP_R","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.JP1","value":"CON-6P","footprint":"SH1.0-WT-7P","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"0","net":"","x":-4.3,"y":1.8},
      #|{"number":"0","net":"","x":4.3,"y":1.8},
      #|{"number":"1","net":"ECB.core.UART2_RX","x":3,"y":-1.79999},
      #|{"number":"2","net":"ECB.core.UART2_TX","x":2,"y":-1.79989},
      #|{"number":"3","net":"ECB.core.VCC_3V3_S3","x":1,"y":-1.79989},
      #|{"number":"4","net":"ECB.core.VCC4V0_SYS","x":0,"y":-1.79999},
      #|{"number":"5","net":"ECB.core.VCC4V0_SYS","x":-1,"y":-1.79989},
      #|{"number":"6","net":"ECB.core.GND","x":-1.99999,"y":-1.79989},
      #|{"number":"7","net":"ECB.core.GND","x":-3,"y":-1.79999}]}
      #|,
      #|{"id":"ECB.core.C31","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.U10","value":"CXDB5CCAM-ML","footprint":"FBGA-200_L15.0-W10.0-BL_K4F6E3S4HM","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"","x":-6.710691,"y":4.214321},
      #|{"number":"A2","net":"","x":-6.710684,"y":3.414322},
      #|{"number":"A3","net":"ECB.core.GND","x":-6.710691,"y":2.614322},
      #|{"number":"A4","net":"ECB.core.VDD2_DDR_S3","x":-6.710684,"y":1.814323},
      #|{"number":"A5","net":"ECB.core.NetR95_2","x":-6.710691,"y":1.014323},
      #|{"number":"A8","net":"ECB.core.NetR96_2","x":-6.710684,"y":-1.385675},
      #|{"number":"A9","net":"ECB.core.VDD2_DDR_S3","x":-6.710684,"y":-2.185667},
      #|{"number":"A10","net":"ECB.core.GND","x":-6.710684,"y":-2.985674},
      #|{"number":"A11","net":"","x":-6.710684,"y":-3.785666},
      #|{"number":"A12","net":"","x":-6.710691,"y":-4.585665},
      #|{"number":"AA1","net":"","x":6.289291,"y":4.214314},
      #|{"number":"AA2","net":"ECB.core.DDR_CH1_DQ0_D","x":6.289291,"y":3.414322},
      #|{"number":"AA3","net":"ECB.core.VDDQ_DDR","x":6.289283,"y":2.614322},
      #|{"number":"AA4","net":"ECB.core.DDR_CH1_DQ7_D","x":6.289291,"y":1.814323},
      #|{"number":"AA5","net":"ECB.core.VDDQ_DDR","x":6.289283,"y":1.014323},
      #|{"number":"AA8","net":"ECB.core.VDDQ_DDR","x":6.289283,"y":-1.385668},
      #|{"number":"AA9","net":"ECB.core.DDR_CH1_DQ15_D","x":6.289291,"y":-2.185667},
      #|{"number":"AA10","net":"ECB.core.VDDQ_DDR","x":6.289283,"y":-2.985666},
      #|{"number":"AA11","net":"ECB.core.DDR_CH1_DQ8_D","x":6.289291,"y":-3.785666},
      #|{"number":"AA12","net":"","x":6.289283,"y":-4.585665},
      #|{"number":"AB1","net":"","x":6.93927,"y":4.214321},
      #|{"number":"AB2","net":"","x":6.939277,"y":3.414322},
      #|{"number":"AB3","net":"ECB.core.GND","x":6.93927,"y":2.614322},
      #|{"number":"AB4","net":"ECB.core.VDD2_DDR_S3","x":6.939277,"y":1.814323},
      #|{"number":"AB5","net":"ECB.core.GND","x":6.93927,"y":1.014323},
      #|{"number":"AB8","net":"ECB.core.GND","x":6.939277,"y":-1.385675},
      #|{"number":"AB9","net":"ECB.core.VDD2_DDR_S3","x":6.93927,"y":-2.185674},
      #|{"number":"AB10","net":"ECB.core.GND","x":6.93927,"y":-2.985666},
      #|{"number":"AB11","net":"","x":6.939277,"y":-3.785666},
      #|{"number":"AB12","net":"","x":6.93927,"y":-4.585665},
      #|{"number":"B1","net":"","x":-6.060704,"y":4.214321},
      #|{"number":"B2","net":"ECB.core.DDR_CH1_DQ0_C","x":-6.060697,"y":3.414322},
      #|{"number":"B3","net":"ECB.core.VDDQ_DDR","x":-6.060704,"y":2.614322},
      #|{"number":"B4","net":"ECB.core.DDR_CH1_DQ7_C","x":-6.060697,"y":1.814323},
      #|{"number":"B5","net":"ECB.core.VDDQ_DDR","x":-6.060704,"y":1.014323},
      #|{"number":"B8","net":"ECB.core.VDDQ_DDR","x":-6.060697,"y":-1.385675},
      #|{"number":"B9","net":"ECB.core.DDR_CH1_DQ15_C","x":-6.060697,"y":-2.185667},
      #|{"number":"B10","net":"ECB.core.VDDQ_DDR","x":-6.060704,"y":-2.985666},
      #|{"number":"B11","net":"ECB.core.DDR_CH1_DQ8_C","x":-6.060697,"y":-3.785666},
      #|{"number":"B12","net":"","x":-6.060704,"y":-4.585665},
      #|{"number":"C1","net":"ECB.core.GND","x":-5.410689,"y":4.214321},
      #|{"number":"C2","net":"ECB.core.DDR_CH1_DQ1_C","x":-5.410689,"y":3.414315},
      #|{"number":"C3","net":"ECB.core.DDR_CH1_DM0_C","x":-5.410689,"y":2.614322},
      #|{"number":"C4","net":"ECB.core.DDR_CH1_DQ6_C","x":-5.410682,"y":1.814323},
      #|{"number":"C5","net":"ECB.core.GND","x":-5.410689,"y":1.014323},
      #|{"number":"C8","net":"ECB.core.GND","x":-5.410689,"y":-1.385668},
      #|{"number":"C9","net":"ECB.core.DDR_CH1_DQ14_C","x":-5.410689,"y":-2.185674},
      #|{"number":"C10","net":"ECB.core.DDR_CH1_DM1_C","x":-5.410689,"y":-2.985666},
      #|{"number":"C11","net":"ECB.core.DDR_CH1_DQ9_C","x":-5.410696,"y":-3.785666},
      #|{"number":"C12","net":"ECB.core.GND","x":-5.410689,"y":-4.585665},
      #|{"number":"D1","net":"ECB.core.VDDQ_DDR","x":-4.760702,"y":4.214321},
      #|{"number":"D2","net":"ECB.core.GND","x":-4.760702,"y":3.414315},
      #|{"number":"D3","net":"ECB.core.DDR_CH1_DQS0P_C","x":-4.760702,"y":2.614322},
      #|{"number":"D4","net":"ECB.core.GND","x":-4.76071,"y":1.814323},
      #|{"number":"D5","net":"ECB.core.VDDQ_DDR","x":-4.760702,"y":1.014323},
      #|{"number":"D8","net":"ECB.core.VDDQ_DDR","x":-4.760702,"y":-1.385668},
      #|{"number":"D9","net":"ECB.core.GND","x":-4.760702,"y":-2.185674},
      #|{"number":"D10","net":"ECB.core.DDR_CH1_DQS1P_C","x":-4.760702,"y":-2.985666},
      #|{"number":"D11","net":"ECB.core.GND","x":-4.760695,"y":-3.785666},
      #|{"number":"D12","net":"ECB.core.VDDQ_DDR","x":-4.760702,"y":-4.585665},
      #|{"number":"E1","net":"ECB.core.GND","x":-4.110695,"y":4.214314},
      #|{"number":"E2","net":"ECB.core.DDR_CH1_DQ2_C","x":-4.110695,"y":3.414322},
      #|{"number":"E3","net":"ECB.core.DDR_CH1_DQS0N_C","x":-4.110687,"y":2.614322},
      #|{"number":"E4","net":"ECB.core.DDR_CH1_DQ5_C","x":-4.110695,"y":1.814323},
      #|{"number":"E5","net":"ECB.core.GND","x":-4.110687,"y":1.014323},
      #|{"number":"E8","net":"ECB.core.GND","x":-4.110695,"y":-1.385675},
      #|{"number":"E9","net":"ECB.core.DDR_CH1_DQ13_C","x":-4.110695,"y":-2.185667},
      #|{"number":"E10","net":"ECB.core.DDR_CH1_DQS1N_C","x":-4.110687,"y":-2.985666},
      #|{"number":"E11","net":"ECB.core.DDR_CH1_DQ10_C","x":-4.110695,"y":-3.785666},
      #|{"number":"E12","net":"ECB.core.GND","x":-4.110687,"y":-4.585665},
      #|{"number":"F1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-3.460701,"y":4.214321},
      #|{"number":"F2","net":"ECB.core.DDR_CH1_DQ3_C","x":-3.460708,"y":3.414322},
      #|{"number":"F3","net":"ECB.core.VDDQ_DDR","x":-3.460701,"y":2.614322},
      #|{"number":"F4","net":"ECB.core.DDR_CH1_DQ4_C","x":-3.460708,"y":1.814323},
      #|{"number":"F5","net":"ECB.core.VDD2_DDR_S3","x":-3.460701,"y":1.014323},
      #|{"number":"F8","net":"ECB.core.VDD2_DDR_S3","x":-3.460708,"y":-1.385675},
      #|{"number":"F9","net":"ECB.core.DDR_CH1_DQ12_C","x":-3.460708,"y":-2.185667},
      #|{"number":"F10","net":"ECB.core.VDDQ_DDR","x":-3.460708,"y":-2.985674},
      #|{"number":"F11","net":"ECB.core.DDR_CH1_DQ11_C","x":-3.460708,"y":-3.785666},
      #|{"number":"F12","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-3.460701,"y":-4.585665},
      #|{"number":"G1","net":"ECB.core.GND","x":-2.810693,"y":4.214314},
      #|{"number":"G2","net":"ECB.core.NetR93_2","x":-2.810693,"y":3.414322},
      #|{"number":"G3","net":"ECB.core.GND","x":-2.8107,"y":2.614322},
      #|{"number":"G4","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-2.810693,"y":1.814323},
      #|{"number":"G5","net":"ECB.core.GND","x":-2.810693,"y":1.014331},
      #|{"number":"G8","net":"ECB.core.GND","x":-2.810693,"y":-1.385675},
      #|{"number":"G9","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-2.810693,"y":-2.185667},
      #|{"number":"G10","net":"ECB.core.GND","x":-2.810693,"y":-2.985674},
      #|{"number":"G11","net":"","x":-2.810693,"y":-3.785666},
      #|{"number":"G12","net":"ECB.core.GND","x":-2.8107,"y":-4.585665},
      #|{"number":"H1","net":"ECB.core.VDD2_DDR_S3","x":-2.160706,"y":4.214314},
      #|{"number":"H2","net":"ECB.core.DDR_CH1_A0_C","x":-2.160706,"y":3.414322},
      #|{"number":"H3","net":"ECB.core.DDR_CH1_LP4/4X_CS1_C","x":-2.160706,"y":2.614315},
      #|{"number":"H4","net":"ECB.core.DDR_CH1_LP4/4X_CS0_C","x":-2.160706,"y":1.814323},
      #|{"number":"H5","net":"ECB.core.VDD2_DDR_S3","x":-2.160713,"y":1.014323},
      #|{"number":"H8","net":"ECB.core.VDD2_DDR_S3","x":-2.160706,"y":-1.385675},
      #|{"number":"H9","net":"ECB.core.DDR_CH1_A2_C","x":-2.160706,"y":-2.185667},
      #|{"number":"H10","net":"ECB.core.DDR_CH1_A3_C","x":-2.160713,"y":-2.985666},
      #|{"number":"H11","net":"ECB.core.DDR_CH1_A4_C","x":-2.160706,"y":-3.785666},
      #|{"number":"H12","net":"ECB.core.VDD2_DDR_S3","x":-2.160713,"y":-4.585665},
      #|{"number":"J1","net":"ECB.core.GND","x":-1.510698,"y":4.214321},
      #|{"number":"J2","net":"ECB.core.DDR_CH1_A1_C","x":-1.510698,"y":3.414315},
      #|{"number":"J3","net":"ECB.core.GND","x":-1.510698,"y":2.614322},
      #|{"number":"J4","net":"ECB.core.NetR97_2","x":-1.510691,"y":1.814323},
      #|{"number":"J5","net":"ECB.core.NetR99_2","x":-1.510698,"y":1.014323},
      #|{"number":"J8","net":"ECB.core.DDR_CH1_CLKP_C","x":-1.510698,"y":-1.385668},
      #|{"number":"J9","net":"ECB.core.DDR_CH1_CLKN_C","x":-1.510691,"y":-2.185667},
      #|{"number":"J10","net":"ECB.core.GND","x":-1.510698,"y":-2.985666},
      #|{"number":"J11","net":"ECB.core.DDR_CH1_A5_C","x":-1.510691,"y":-3.785666},
      #|{"number":"J12","net":"ECB.core.GND","x":-1.510698,"y":-4.585665},
      #|{"number":"K1","net":"ECB.core.VDD2_DDR_S3","x":-0.860712,"y":4.214321},
      #|{"number":"K2","net":"ECB.core.GND","x":-0.860712,"y":3.414315},
      #|{"number":"K3","net":"ECB.core.VDD2_DDR_S3","x":-0.860712,"y":2.614322},
      #|{"number":"K4","net":"ECB.core.GND","x":-0.860712,"y":1.81433},
      #|{"number":"K5","net":"","x":-0.860712,"y":1.014323},
      #|{"number":"K8","net":"","x":-0.860712,"y":-1.385668},
      #|{"number":"K9","net":"ECB.core.GND","x":-0.860712,"y":-2.185674},
      #|{"number":"K10","net":"ECB.core.VDD2_DDR_S3","x":-0.860712,"y":-2.985666},
      #|{"number":"K11","net":"ECB.core.GND","x":-0.860705,"y":-3.785666},
      #|{"number":"K12","net":"ECB.core.VDD2_DDR_S3","x":-0.860712,"y":-4.585665},
      #|{"number":"N1","net":"ECB.core.VDD2_DDR_S3","x":1.089298,"y":4.214314},
      #|{"number":"N2","net":"ECB.core.GND","x":1.089298,"y":3.414322},
      #|{"number":"N3","net":"ECB.core.VDD2_DDR_S3","x":1.089305,"y":2.614322},
      #|{"number":"N4","net":"ECB.core.GND","x":1.089298,"y":1.814323},
      #|{"number":"N5","net":"","x":1.089305,"y":1.014323},
      #|{"number":"N8","net":"","x":1.089298,"y":-1.385675},
      #|{"number":"N9","net":"ECB.core.GND","x":1.089298,"y":-2.185667},
      #|{"number":"N10","net":"ECB.core.VDD2_DDR_S3","x":1.089298,"y":-2.985674},
      #|{"number":"N11","net":"ECB.core.GND","x":1.089298,"y":-3.785666},
      #|{"number":"N12","net":"ECB.core.VDD2_DDR_S3","x":1.089291,"y":-4.585665},
      #|{"number":"P1","net":"ECB.core.GND","x":1.739285,"y":4.214314},
      #|{"number":"P2","net":"ECB.core.DDR_CH1_A1_D","x":1.739285,"y":3.414322},
      #|{"number":"P3","net":"ECB.core.GND","x":1.739285,"y":2.614315},
      #|{"number":"P4","net":"ECB.core.NetR98_2","x":1.739285,"y":1.814323},
      #|{"number":"P5","net":"ECB.core.NetR100_2","x":1.739278,"y":1.014323},
      #|{"number":"P8","net":"ECB.core.DDR_CH1_CLKP_D","x":1.739285,"y":-1.385675},
      #|{"number":"P9","net":"ECB.core.DDR_CH1_CLKN_D","x":1.739285,"y":-2.185667},
      #|{"number":"P10","net":"ECB.core.GND","x":1.739285,"y":-2.985674},
      #|{"number":"P11","net":"ECB.core.DDR_CH1_A5_D","x":1.739285,"y":-3.785666},
      #|{"number":"P12","net":"ECB.core.GND","x":1.739285,"y":-4.585658},
      #|{"number":"R1","net":"ECB.core.VDD2_DDR_S3","x":2.3893,"y":4.214314},
      #|{"number":"R2","net":"ECB.core.DDR_CH1_A0_D","x":2.389293,"y":3.414315},
      #|{"number":"R3","net":"ECB.core.DDR_CH1_LP4/4X_CS1_D","x":2.389293,"y":2.614322},
      #|{"number":"R4","net":"ECB.core.DDR_CH1_LP4/4X_CS0_D","x":2.3893,"y":1.814323},
      #|{"number":"R5","net":"ECB.core.VDD2_DDR_S3","x":2.389293,"y":1.014323},
      #|{"number":"R8","net":"ECB.core.VDD2_DDR_S3","x":2.389293,"y":-1.385668},
      #|{"number":"R9","net":"ECB.core.DDR_CH1_A2_D","x":2.3893,"y":-2.185667},
      #|{"number":"R10","net":"ECB.core.DDR_CH1_A3_D","x":2.389293,"y":-2.985666},
      #|{"number":"R11","net":"ECB.core.DDR_CH1_A4_D","x":2.3893,"y":-3.785666},
      #|{"number":"R12","net":"ECB.core.VDD2_DDR_S3","x":2.389293,"y":-4.585665},
      #|{"number":"T1","net":"ECB.core.GND","x":3.039279,"y":4.214321},
      #|{"number":"T2","net":"ECB.core.NetR94_2","x":3.039286,"y":3.414322},
      #|{"number":"T3","net":"ECB.core.GND","x":3.039279,"y":2.614322},
      #|{"number":"T4","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.039286,"y":1.814323},
      #|{"number":"T5","net":"ECB.core.GND","x":3.039279,"y":1.014323},
      #|{"number":"T8","net":"ECB.core.GND","x":3.039279,"y":-1.385668},
      #|{"number":"T9","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.039279,"y":-2.185674},
      #|{"number":"T10","net":"ECB.core.GND","x":3.039279,"y":-2.985666},
      #|{"number":"T11","net":"ECB.core.DDR_RESET","x":3.039286,"y":-3.785666},
      #|{"number":"T12","net":"ECB.core.GND","x":3.039279,"y":-4.585665},
      #|{"number":"U1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.689294,"y":4.214321},
      #|{"number":"U2","net":"ECB.core.DDR_CH1_DQ3_D","x":3.689287,"y":3.414322},
      #|{"number":"U3","net":"ECB.core.VDDQ_DDR","x":3.689294,"y":2.614322},
      #|{"number":"U4","net":"ECB.core.DDR_CH1_DQ4_D","x":3.689287,"y":1.814323},
      #|{"number":"U5","net":"ECB.core.VDD2_DDR_S3","x":3.689294,"y":1.014323},
      #|{"number":"U8","net":"ECB.core.VDD2_DDR_S3","x":3.689294,"y":-1.385668},
      #|{"number":"U9","net":"ECB.core.DDR_CH1_DQ12_D","x":3.689294,"y":-2.185674},
      #|{"number":"U10","net":"ECB.core.VDDQ_DDR","x":3.689294,"y":-2.985666},
      #|{"number":"U11","net":"ECB.core.DDR_CH1_DQ11_D","x":3.689294,"y":-3.785673},
      #|{"number":"U12","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":3.689294,"y":-4.585665},
      #|{"number":"V1","net":"ECB.core.GND","x":4.339281,"y":4.214321},
      #|{"number":"V2","net":"ECB.core.DDR_CH1_DQ2_D","x":4.339281,"y":3.414315},
      #|{"number":"V3","net":"ECB.core.DDR_CH1_DQS0N_D","x":4.339281,"y":2.614322},
      #|{"number":"V4","net":"ECB.core.DDR_CH1_DQ5_D","x":4.339274,"y":1.814323},
      #|{"number":"V5","net":"ECB.core.GND","x":4.339281,"y":1.014323},
      #|{"number":"V8","net":"ECB.core.GND","x":4.339281,"y":-1.385668},
      #|{"number":"V9","net":"ECB.core.DDR_CH1_DQ13_D","x":4.339274,"y":-2.185667},
      #|{"number":"V10","net":"ECB.core.DDR_CH1_DQS1N_D","x":4.339281,"y":-2.985666},
      #|{"number":"V11","net":"ECB.core.DDR_CH1_DQ10_D","x":4.339274,"y":-3.785666},
      #|{"number":"V12","net":"ECB.core.GND","x":4.339281,"y":-4.585665},
      #|{"number":"W1","net":"ECB.core.VDDQ_DDR","x":4.989289,"y":4.214314},
      #|{"number":"W2","net":"ECB.core.GND","x":4.989289,"y":3.414322},
      #|{"number":"W3","net":"ECB.core.DDR_CH1_DQS0P_D","x":4.989296,"y":2.614322},
      #|{"number":"W4","net":"ECB.core.GND","x":4.989289,"y":1.814323},
      #|{"number":"W5","net":"ECB.core.VDDQ_DDR","x":4.989296,"y":1.014323},
      #|{"number":"W8","net":"ECB.core.VDDQ_DDR","x":4.989289,"y":-1.385675},
      #|{"number":"W9","net":"ECB.core.GND","x":4.989289,"y":-2.185667},
      #|{"number":"W10","net":"ECB.core.DDR_CH1_DQS1P_D","x":4.989289,"y":-2.985674},
      #|{"number":"W11","net":"ECB.core.GND","x":4.989289,"y":-3.785666},
      #|{"number":"W12","net":"ECB.core.VDDQ_DDR","x":4.989289,"y":-4.585658},
      #|{"number":"Y1","net":"ECB.core.GND","x":5.639276,"y":4.214314},
      #|{"number":"Y2","net":"ECB.core.DDR_CH1_DQ1_D","x":5.639276,"y":3.414322},
      #|{"number":"Y3","net":"ECB.core.DDR_CH1_DM0_D","x":5.639276,"y":2.614315},
      #|{"number":"Y4","net":"ECB.core.DDR_CH1_DQ6_D","x":5.639276,"y":1.814323},
      #|{"number":"Y5","net":"ECB.core.GND","x":5.639269,"y":1.014323},
      #|{"number":"Y8","net":"ECB.core.GND","x":5.639276,"y":-1.385675},
      #|{"number":"Y9","net":"ECB.core.DDR_CH1_DQ14_D","x":5.639276,"y":-2.185667},
      #|{"number":"Y10","net":"ECB.core.DDR_CH1_DM1_D","x":5.639283,"y":-2.985666},
      #|{"number":"Y11","net":"ECB.core.DDR_CH1_DQ9_D","x":5.639276,"y":-3.785666},
      #|{"number":"Y12","net":"ECB.core.GND","x":5.639283,"y":-4.585665}]}
      #|,
      #|{"id":"ECB.core.R112","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXD0_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_TXD0","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C30","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R139","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_CLK","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.L13","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL13_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C2","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.44998,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_9 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C84","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C75","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R50","value":"10K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetQ1_1","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R28","value":"120K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC92_1","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C172","value":"18pf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.NetC172_2","x":0.449974,"y":0}]}
      #|,
      #|{"id":"ECB.core.R3","value":"120K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC25_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C57","value":"22uf","footprint":"C0805_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":0.00008},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.94992,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C99","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R114","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_TXEN_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_TXEN","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C27","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.L9","value":"470nH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL9_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.R29","value":"22R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR29_1","x":-0.424999,"y":0},
      #|{"number":"2","net":"ECB.core.NetC172_2","x":0.424999,"y":0}]}
      #|,
      #|{"id":"ECB.core.C70","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.NetC70_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.AUTO_PWRON_EN","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R140","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_CMD","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.SW2","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.core.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.core.NetC401_2","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.core.C65","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_10 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C93","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C146","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R49","value":"1K","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GPIO1_C6","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetQ1_1","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.L6","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL6_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.C103","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R144","value":"NC","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_D1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.U24","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.R116","value":"0R","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GMAC0_MDC_R","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.GMAC0_MDC","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.C48","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.L12","value":"0.22uH","footprint":"L0805","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.core.NetL12_1","x":-0.95,"y":0.00004},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.95,"y":0.00004}]}
      #|,
      #|{"id":"ECB.core.USBC1","value":"ZX-TYPEC-WTM1628","footprint":"USB-C-SMD_ZX-TYPEC-WTM1628","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-2.88988,"y":-2.24922},
      #|{"number":"","net":"","x":2.88989,"y":-2.24922},
      #|{"number":"13","net":"ECB.core.GND","x":-5.11998,"y":-2.81731},
      #|{"number":"14","net":"ECB.core.GND","x":-5.11998,"y":1.11267},
      #|{"number":"15","net":"ECB.core.GND","x":5.11998,"y":-2.81729},
      #|{"number":"16","net":"ECB.core.GND","x":5.11998,"y":1.11267},
      #|{"number":"A1B12","net":"ECB.core.GND","x":-3.20002,"y":-3.39222},
      #|{"number":"A4B9","net":"","x":-2.40002,"y":-3.39222},
      #|{"number":"A5","net":"","x":-1.25001,"y":-3.39222},
      #|{"number":"A6","net":"ECB.core.typec_dp","x":-0.24999,"y":-3.39222},
      #|{"number":"A7","net":"ECB.core.typec_dn","x":0.25001,"y":-3.39222},
      #|{"number":"A8","net":"","x":1.25001,"y":-3.39222},
      #|{"number":"B1A12","net":"ECB.core.GND","x":3.20002,"y":-3.39222},
      #|{"number":"B4A9","net":"","x":2.4,"y":-3.39222},
      #|{"number":"B5","net":"","x":1.75001,"y":-3.39222},
      #|{"number":"B6","net":"ECB.core.typec_dp","x":0.75001,"y":-3.39222},
      #|{"number":"B7","net":"ECB.core.typec_dn","x":-0.75001,"y":-3.39222},
      #|{"number":"B8","net":"","x":-1.75001,"y":-3.39222}]}
      #|,
      #|{"id":"ECB.core.R44","value":"2.2K","footprint":"R0201_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S3","x":-0.275,"y":0.00008},
      #|{"number":"2","net":"ECB.core.I2C0_SCL_M2","x":0.275,"y":0.00008}]}
      #|,
      #|{"id":"ECB.core.U6","value":"RK860-2","footprint":"WLCSP-20_L2.0-W1.6-R5-C4-P0.40-TL","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"A1","net":"ECB.core.NPU_VSEL","x":-0.46999,"y":-0.80012},
      #|{"number":"A2","net":"ECB.core.BIG/NPU_EN","x":-0.06994,"y":-0.80012},
      #|{"number":"A3","net":"ECB.core.I2C1_SCL_M2","x":0.32986,"y":-0.80012},
      #|{"number":"A4","net":"ECB.core.VDD_NPU_S0","x":0.72991,"y":-0.80012},
      #|{"number":"B1","net":"ECB.core.I2C1_SDA_M2","x":-0.46999,"y":-0.40007},
      #|{"number":"B2","net":"ECB.core.GND","x":-0.06994,"y":-0.40007},
      #|{"number":"B3","net":"ECB.core.GND","x":0.32986,"y":-0.40007},
      #|{"number":"B4","net":"ECB.core.GND","x":0.72991,"y":-0.40007},
      #|{"number":"C1","net":"ECB.core.GND","x":-0.46999,"y":-0.00002},
      #|{"number":"C2","net":"ECB.core.GND","x":-0.06994,"y":-0.00002},
      #|{"number":"C3","net":"ECB.core.GND","x":0.32986,"y":-0.00002},
      #|{"number":"C4","net":"ECB.core.GND","x":0.72991,"y":-0.00002},
      #|{"number":"D1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.40003},
      #|{"number":"D2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.40003},
      #|{"number":"D3","net":"ECB.core.NetL13_1","x":0.32986,"y":0.40003},
      #|{"number":"D4","net":"ECB.core.NetL13_1","x":0.72991,"y":0.40003},
      #|{"number":"E1","net":"ECB.core.VCC4V0_SYS","x":-0.46999,"y":0.80008},
      #|{"number":"E2","net":"ECB.core.VCC4V0_SYS","x":-0.06994,"y":0.80008},
      #|{"number":"E3","net":"ECB.core.NetL13_1","x":0.32986,"y":0.80008},
      #|{"number":"E4","net":"ECB.core.NetL13_1","x":0.72991,"y":0.80008}]}
      #|,
      #|{"id":"ECB.core.R24","value":"100R","footprint":"R0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_BIG1_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C24","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Top","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C151","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.300004,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_11 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C117","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C294","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C226","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C345","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C311","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C337","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C392","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R13","value":"100K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_CS","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C139","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C367","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R94","value":"10K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD2_DDR_S3","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.NetR94_2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C227","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C131","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C335","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C197","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C400","value":"NC","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC400_2","x":0.44998,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_12 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C346","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C385","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC3V3_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R6","value":"25.5K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SARADC_IN3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C170","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C114","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C140","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.U22","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.NetC403_2","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.C19","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C210","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C92","value":"22pf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.NetC92_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C270","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C82","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_BIG1_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C208","value":"10uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R93","value":"10K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD2_DDR_S3","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR93_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C43","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_LOGIC_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C135","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_13 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C324","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.449974,"y":0}]}
      #|,
      #|{"id":"ECB.core.C160","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725004,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.C163","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C168","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C76","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C198","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C332","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C143","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725004,"y":0.000007},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725004,"y":0.000007}]}
      #|,
      #|{"id":"ECB.core.C111","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C85","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C320","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R55","value":"8.2K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR55_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C142","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725011,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.C156","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R26","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC102_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.EXT_PWR_EN","x":0.42501,"y":0}]}
      #|,
      #|{"id":"ECB.core.C138","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.449989,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_14 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C287","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C387","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC3V3_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C386","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC3V3_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C164","value":"22uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C9","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_DDR_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R133","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC400_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.SARADC_IN0_BOOT","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R32","value":"0R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_PWR_CTRL1_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_PWR_CTRL1","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C262","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C265","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C211","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C298","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C308","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R118","value":"0R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.EMMC_DATA_STROBE","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.NetR118_2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C149","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R42","value":"120K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.275,"y":-0.00009},
      #|{"number":"2","net":"ECB.core.PMIC_PWR_CTRL2","x":0.275,"y":-0.00009}]}
      #|,
      #|{"id":"ECB.core.C6","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_15 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.R31","value":"0R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.RESETn","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR31_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C222","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C161","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C155","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450024,"y":-0.000007},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.449982,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.C379","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C100","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R8","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_LOGIC_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C129","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C179","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C175","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C301","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C91","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C322","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.C157","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.BTB_1","value":"Component_1","footprint":"F_100PIN","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.core.VCC4V0_SYS","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.core.VCC4V0_SYS","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.core.VCC4V0_SYS","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.core.GND","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.core.GND","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.core.VCC_3V3_S3","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.core.VCC_3V3_S0","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.core.VCC_1V8_S0","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.core.GND","x":-2,"y":6.25},
      #|{"number":"14","net":"ECB.core.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.core.GND","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.core.GND","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.core.GND","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.core.GND","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.core.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.core.GND","x":-2,"y":2.75},
      #|{"number":"21","net":"","x":-2,"y":2.25},
      #|{"number":"22","net":"","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.core.GND","x":-2,"y":1.25},
      #|{"number":"24","net":"","x":-2,"y":0.75},
      #|{"number":"25","net":"","x":-2,"y":0.25},
      #|{"number":"26","net":"","x":-2,"y":-0.25},
      #|{"number":"27","net":"","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.core.GND","x":-2,"y":-1.25},
      #|{"number":"29","net":"","x":-2,"y":-1.75},
      #|{"number":"30","net":"","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.core.GND","x":-2,"y":-2.75},
      #|{"number":"32","net":"","x":-2,"y":-3.25},
      #|{"number":"33","net":"","x":-2,"y":-3.75},
      #|{"number":"34","net":"","x":-2,"y":-4.25},
      #|{"number":"35","net":"","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.core.GND","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.core.GMAC0_RXDV_CRS","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.core.GMAC0_RXCLK","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.core.GMAC0_RXD1","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.core.GMAC0_RXD0","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.core.GMAC0_RXD3","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.core.GMAC0_RXD2","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.core.GND","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.core.HDMI_TX1_SDA_M0","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.core.HDMI_TX1_SCL_M0","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.core.GPIO3_C0","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.core.I2C0_SCL_M2","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.core.UART2_RX_M0_DEBUG","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.core.PCIE30X1_0_CLKREQN_M0","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.core.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.core.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"ECB.core.GND","x":2,"y":-11.75},
      #|{"number":"53","net":"ECB.core.GPIO0_D3","x":2,"y":-11.25},
      #|{"number":"54","net":"ECB.core.GMAC0_MDIO","x":2,"y":-10.75},
      #|{"number":"55","net":"ECB.core.GMAC0_MDC","x":2,"y":-10.25},
      #|{"number":"56","net":"ECB.core.GND","x":2,"y":-9.75},
      #|{"number":"57","net":"ECB.core.GMAC0_TXD2","x":2,"y":-9.25},
      #|{"number":"58","net":"ECB.core.GMAC0_TXD3","x":2,"y":-8.75},
      #|{"number":"59","net":"ECB.core.GMAC0_TXD0","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.core.GMAC0_TXD1","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.core.GMAC0_TXCLK","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.core.GMAC0_TXEN","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.core.GMAC0_MCLKINOUT","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.core.GND","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.core.GPIO4_C6","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.core.GND","x":2,"y":-4.75},
      #|{"number":"67","net":"","x":2,"y":-4.25},
      #|{"number":"68","net":"","x":2,"y":-3.75},
      #|{"number":"69","net":"","x":2,"y":-3.25},
      #|{"number":"70","net":"","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.core.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"","x":2,"y":-1.75},
      #|{"number":"73","net":"","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.core.GND","x":2,"y":-0.75},
      #|{"number":"75","net":"","x":2,"y":-0.25},
      #|{"number":"76","net":"","x":2,"y":0.25},
      #|{"number":"77","net":"","x":2,"y":0.75},
      #|{"number":"78","net":"","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.core.GND","x":2,"y":1.75},
      #|{"number":"80","net":"","x":2,"y":2.25},
      #|{"number":"81","net":"","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.core.GND","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.core.EXT_PWR_EN","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.core.PWR_ON","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.core.RESETn","x":2,"y":4.75},
      #|{"number":"86","net":"ECB.core.AUTO_PWRON_EN","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.core.GND","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.core.GND","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.core.VCC_1V8_S0","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.core.VCC_3V3_S0","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.core.VCC_3V3_S3","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.core.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.core.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.core.VCC4V0_SYS","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.core.VCC4V0_SYS","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.core.VCC4V0_SYS","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.core.VCC4V0_SYS","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.core.VCC4V0_SYS","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.core.C358","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_16 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C145","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C209","value":"4.7uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C256","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450024,"y":-0.000007},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.449982,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.C234","value":"1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.SARADC_IN4","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.GND","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C64","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.PWR_ON","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R72","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR72_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C12","value":"47uf","footprint":"C0805_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.94992,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C176","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C350","value":"NC/1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.DDR_RESET","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C245","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetC244_2","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C112","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C42","value":"100pf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.NetC42_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C167","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C328","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.U23","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.C72","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_17 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C71","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_BIG0_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C148","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C281","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C338","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C171","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C47","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C62","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C325","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C53","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C181","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C393","value":"2.2uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.core.NetC393_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C128","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C216","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.U21","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.NetC402_2","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.R108","value":"NC","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.EMMC_DATA_STROBE","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C241","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_18 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C105","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725004,"y":0.000007},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.R88","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH0_LP4/4X_CKE0_B","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR88_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C55","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_VDENC_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R85","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR85_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R138","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC402_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.RESETn","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R37","value":"100K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_PWR_CTRL3_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_PWR_CTRL3","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R97","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH1_LP4/4X_CKE0_C","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR97_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R96","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR96_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R100","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH1_LP4/4X_CKE1_D","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR100_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C374","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C331","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R90","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH0_LP4/4X_CKE1_B","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR90_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C196","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R48","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR48_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C169","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C326","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_19 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C278","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C202","value":"4.7uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C239","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C383","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C310","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C293","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C177","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C396","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C305","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C22","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R11","value":"200K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC63_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R53","value":"22R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SDMMC_CLK_R","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.SDMMC_CLK","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.U17","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.core.NetC400_2","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.core.C207","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C272","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C215","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_20 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C28","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C395","value":"10pf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.EMMC_CLKOUT","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C391","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C363","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C356","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C327","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R19","value":"100K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.BIG/NPU_EN","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R98","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH1_LP4/4X_CKE0_D","x":-0.275001,"y":-0.000092},
      #|{"number":"2","net":"ECB.core.NetR98_2","x":0.275001,"y":-0.000092}]}
      #|,
      #|{"id":"ECB.core.R70","value":"8.2K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR70_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R83","value":"10K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD2_DDR_S3","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR83_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C232","value":"1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.SARADC_IN2","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.299997,"y":-0.000071}]}
      #|,
      #|{"id":"ECB.core.C61","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C253","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C190","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C266","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C158","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725004,"y":0.000007}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_21 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C348","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C361","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C347","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R107","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.424999,"y":0},
      #|{"number":"2","net":"ECB.core.EMMC_RSTN","x":0.424999,"y":0}]}
      #|,
      #|{"id":"ECB.core.C284","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R23","value":"3.4K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetR23_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C401","value":"NC","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC401_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R35","value":"22R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_SPI_CS_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_CS","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C378","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C366","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.C230","value":"1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.SARADC_IN0_BOOT","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.GND","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C344","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C203","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C110","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C178","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C263","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_22 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C376","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C375","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C343","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000071},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000071}]}
      #|,
      #|{"id":"ECB.core.C297","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R63","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.SARADC_IN2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C360","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C104","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725011,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.R14","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PMIC_INT","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C159","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725011,"y":0}]}
      #|,
      #|{"id":"ECB.core.R57","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR57_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C277","value":"10uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C240","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C218","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C130","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C388","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.449982,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.C116","value":"4.7uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_23 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C273","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R15","value":"NC 100K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_MOSI","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R2","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_GPU_S0","x":-0.42541,"y":0.00013},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.42538,"y":-0.00016}]}
      #|,
      #|{"id":"ECB.core.C38","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C136","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C316","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C307","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C66","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C242","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.NetC242_1","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R10","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_VDENC_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C340","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C341","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.44999,"y":0}]}
      #|,
      #|{"id":"ECB.core.C214","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R110","value":"NC","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.FSPI_D2_M0","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C229","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R86","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR86_2","x":0.275001,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_24 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C318","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C107","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C228","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C397","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C144","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_MEM_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.U2","value":"B5819WT","footprint":"SOD-523_L1.2-W0.8-LS1.6-RD","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.NetC70_1","x":-0.62979,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.67021,"y":0}]}
      #|,
      #|{"id":"ECB.core.C153","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C382","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C152","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C280","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C248","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDA_1V2_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C317","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C106","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.R33","value":"22R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_SPI_CLK_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_SPI_CLK","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C25","value":"100pf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.NetC25_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C319","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_25 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C187","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C306","value":"NC/1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.DDR_RESET","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C282","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":-0.000007},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.449982,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.C126","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C191","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C189","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C365","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C371","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C141","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725011,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.C56","value":"22uf","footprint":"C0805_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.94992,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C267","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R69","value":"8.2K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR69_1","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.GND","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C14","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C349","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R46","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.NetR46_2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C120","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725004,"y":0.000007},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725004,"y":0.000007}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_26 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.R61","value":"1K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.SARADC_IN2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C302","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.U20","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.42512,"y":0.00001},
      #|{"number":"2","net":"ECB.core.NetC401_2","x":0.42512,"y":0.00001}]}
      #|,
      #|{"id":"ECB.core.C123","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C334","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C102","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC102_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C257","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C150","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C212","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDA_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C309","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C124","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C221","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C372","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C223","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C195","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C77","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S0","x":0.44998,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_27 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C315","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C204","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C403","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC403_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C286","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":-0.000007},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R54","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR54_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.BTB_2","value":"Component_1","footprint":"F_100PIN","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.core.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.core.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.core.GND","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.core.GND","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.core.GND","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.core.GND","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.core.MIPI_DPHY0_RX_D3P","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.core.MIPI_DPHY0_RX_D3N","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.core.MIPI_DPHY0_RX_D2P","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.core.MIPI_DPHY0_RX_D2N","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.core.GND","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.core.MIPI_DPHY0_RX_CLKP","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.core.MIPI_DPHY0_RX_CLKN","x":-2,"y":6.25},
      #|{"number":"14","net":"ECB.core.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.core.MIPI_DPHY0_RX_D1N","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.core.MIPI_DPHY0_RX_D1P","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.core.MIPI_DPHY0_RX_D0N","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.core.MIPI_DPHY0_RX_D0P","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.core.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.core.MIPI_DPHY0_TX_D3N","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.core.MIPI_DPHY0_TX_D3P","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.core.MIPI_DPHY0_TX_D2N","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.core.MIPI_DPHY0_TX_D2P","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.core.GND","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.core.MIPI_DPHY0_TX_CLKN","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.core.MIPI_DPHY0_TX_CLKP","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.core.GND","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.core.MIPI_DPHY0_TX_D1N","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.core.MIPI_DPHY0_TX_D1P","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.core.MIPI_DPHY0_TX_D0N","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.core.MIPI_DPHY0_TX_D0P","x":-2,"y":-2.75},
      #|{"number":"32","net":"ECB.core.GND","x":-2,"y":-3.25},
      #|{"number":"33","net":"","x":-2,"y":-3.75},
      #|{"number":"34","net":"","x":-2,"y":-4.25},
      #|{"number":"35","net":"","x":-2,"y":-4.75},
      #|{"number":"36","net":"","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.core.GND","x":-2,"y":-5.75},
      #|{"number":"38","net":"","x":-2,"y":-6.25},
      #|{"number":"39","net":"","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.core.GND","x":-2,"y":-7.25},
      #|{"number":"41","net":"","x":-2,"y":-7.75},
      #|{"number":"42","net":"","x":-2,"y":-8.25},
      #|{"number":"43","net":"","x":-2,"y":-8.75},
      #|{"number":"44","net":"","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.core.GND","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.core.TYPEC0_SSTX2P","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.core.TYPEC0_SSTX2N","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.core.TYPEC0_SSRX2N","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.core.TYPEC0_SSRX2P","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.core.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.core.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"","x":2,"y":-11.75},
      #|{"number":"53","net":"","x":2,"y":-11.25},
      #|{"number":"54","net":"","x":2,"y":-10.75},
      #|{"number":"55","net":"","x":2,"y":-10.25},
      #|{"number":"56","net":"","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"","x":2,"y":-8.75},
      #|{"number":"59","net":"","x":2,"y":-8.25},
      #|{"number":"60","net":"","x":2,"y":-7.75},
      #|{"number":"61","net":"","x":2,"y":-7.25},
      #|{"number":"62","net":"","x":2,"y":-6.75},
      #|{"number":"63","net":"","x":2,"y":-6.25},
      #|{"number":"64","net":"","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.core.GPIO4_B1","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.core.HDMI_TX0_CEC_M0","x":2,"y":-4.75},
      #|{"number":"67","net":"","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.core.GND","x":2,"y":-3.75},
      #|{"number":"69","net":"","x":2,"y":-3.25},
      #|{"number":"70","net":"","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.core.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.core.PCIE30X4_CLKREQN_M1","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.core.PCIE30X2_CLKREQN_M1","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.core.PCIE30X2_WAKEN_M1","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.core.PCIE30X2_PERSTN_M1","x":2,"y":-0.25},
      #|{"number":"76","net":"","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.core.PCIE30X4_PERSTN_M1","x":2,"y":0.75},
      #|{"number":"78","net":"","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.core.HDMI_TX0_SCL_M0","x":2,"y":1.75},
      #|{"number":"80","net":"","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.core.GPIO4_A3","x":2,"y":2.75},
      #|{"number":"82","net":"","x":2,"y":3.25},
      #|{"number":"83","net":"","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.core.PCIE30X4_WAKEN_M1","x":2,"y":4.25},
      #|{"number":"85","net":"","x":2,"y":4.75},
      #|{"number":"86","net":"","x":2,"y":5.25},
      #|{"number":"87","net":"","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.core.HDMI_TX0_SDA_M0","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.core.GPIO3_A6","x":2,"y":6.75},
      #|{"number":"90","net":"","x":2,"y":7.25},
      #|{"number":"91","net":"","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.core.GND","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.core.GND","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.core.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.core.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.core.GND","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.core.GND","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.core.GND","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.core.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.core.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.core.R136","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC401_2","x":-0.42499,"y":0},
      #|{"number":"2","net":"ECB.core.RECOVERY_KEY","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C199","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C108","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C192","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R105","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.FSPI_D0_M0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C1","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C119","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725011,"y":0}]}
      #|,
      #|{"id":"ECB.core.C80","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC80_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C40","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R84","value":"10K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD2_DDR_S3","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR84_2","x":0.275001,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_28 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C299","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R45","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.NetR45_2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C260","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.HDMI_VDDA0V85_S0","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.BTB_4","value":"Component_1","footprint":"F_100PIN","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.core.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.core.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.core.GND","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.core.GND","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.core.TYPEC0_SSTX1P","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.core.TYPEC0_SSTX1N","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.core.TYPEC0_SSRX1N","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.core.TYPEC0_SSRX1P","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.core.GND","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.core.TYPEC1_SSTX2N","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.core.TYPEC1_SSTX2P","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.core.TYPEC1_SSRX2P","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.core.TYPEC1_SSRX2N","x":-2,"y":6.25},
      #|{"number":"14","net":"ECB.core.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.core.TYPEC1_SSTX1N","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.core.TYPEC1_SSTX1P","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.core.TYPEC1_SSRX1P","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.core.TYPEC1_SSRX1N","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.core.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.core.HDMI_TX1_D2P","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.core.HDMI_TX1_D2N","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.core.HDMI_TX1_D1P","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.core.HDMI_TX1_D1N","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.core.HDMI_TX1_D0P","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.core.HDMI_TX1_D0N","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.core.HDMI_TX1_D3P","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.core.HDMI_TX1_D3N","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.core.GND","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.core.HDMI_TX1_SBDP","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.core.HDMI_TX1_SBDN","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.core.GND","x":-2,"y":-2.75},
      #|{"number":"32","net":"ECB.core.HDMI_TX0_D2P","x":-2,"y":-3.25},
      #|{"number":"33","net":"ECB.core.HDMI_TX0_D2N","x":-2,"y":-3.75},
      #|{"number":"34","net":"ECB.core.HDMI_TX0_D1P","x":-2,"y":-4.25},
      #|{"number":"35","net":"ECB.core.HDMI_TX0_D1N","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.core.HDMI_TX0_D0P","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.core.HDMI_TX0_D0N","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.core.HDMI_TX0_D3P","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.core.HDMI_TX0_D3N","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.core.GND","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.core.HDMI_TX0_SBDP","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.core.HDMI_TX0_SBDN","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.core.GND","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.core.SDMMC_D2","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.core.SDMMC_D3","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.core.SDMMC_CMD","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.core.SDMMC_D0","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.core.SDMMC_D1","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.core.SDMMC_CLK","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.core.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.core.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"","x":2,"y":-11.75},
      #|{"number":"53","net":"","x":2,"y":-11.25},
      #|{"number":"54","net":"","x":2,"y":-10.75},
      #|{"number":"55","net":"","x":2,"y":-10.25},
      #|{"number":"56","net":"","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"","x":2,"y":-8.75},
      #|{"number":"59","net":"","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.core.GND","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.core.USB20_HOST0_DP","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.core.USB20_HOST0_DM","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.core.GND","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.core.USB20_HOST1_DP","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.core.USB20_HOST1_DM","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.core.GND","x":2,"y":-4.75},
      #|{"number":"67","net":"ECB.core.TYPEC1_USB20_VBUSDET","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.core.GND","x":2,"y":-3.75},
      #|{"number":"69","net":"ECB.core.TYPEC1_USB20_OTG_DP","x":2,"y":-3.25},
      #|{"number":"70","net":"ECB.core.TYPEC1_USB20_OTG_DM","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.core.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.core.TYPEC1_SBU1","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.core.TYPEC1_SBU2","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.core.TYPEC1_USB20_OTG_ID","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.core.GND","x":2,"y":-0.25},
      #|{"number":"76","net":"ECB.core.TYPEC0_USB20_OTG_DP","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.core.TYPEC0_USB20_OTG_DM","x":2,"y":0.75},
      #|{"number":"78","net":"ECB.core.GND","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.core.TYPEC0_USB20_OTG_ID","x":2,"y":1.75},
      #|{"number":"80","net":"ECB.core.TYPEC0_USB20_VBUSDET","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.core.TYPEC0_SBU1","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.core.TYPEC0_SBU2","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.core.GND","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.core.RECOVERY_KEY","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.core.SARADC_IN0_BOOT","x":2,"y":4.75001},
      #|{"number":"86","net":"ECB.core.SARADC_IN4","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.core.SARADC_IN3","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.core.GND","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.core.SARADC_IN2","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.core.GND","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.core.GND","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.core.GND","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.core.GND","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.core.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.core.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.core.GND","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.core.GND","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.core.GND","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.core.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.core.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.core.C342","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R142","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetC403_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.PWR_ON","x":0.42501,"y":0}]}
      #|,
      #|{"id":"ECB.core.C312","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R17","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.SARADC_IN3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C329","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C283","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R56","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR56_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C137","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C224","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C205","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDA_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C188","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000071},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000071}]}
      #|,
      #|{"id":"ECB.core.C300","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_29 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C295","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000071},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C402","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.NetC402_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C314","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C339","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C274","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C249","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDDA_1V2_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C220","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000071},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C165","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C354","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C244","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetC244_2","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C121","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725004,"y":-0.000007},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.725004,"y":-0.000007}]}
      #|,
      #|{"id":"ECB.core.R58","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR58_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C125","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R40","value":"120K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_PWR_CTRL3","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C303","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R16","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.RESETn","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_30 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C380","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C180","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C384","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C355","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C362","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C193","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C323","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C60","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC4V0_SYS","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C219","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDA_0V85_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R4","value":"100R","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDD_CPU_LIT_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C96","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C304","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C333","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C113","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C118","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C115","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG0_S0","x":0.300004,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_31 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C264","value":"4.7uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C182","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C237","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.AVDD1V8_DDR_PLL_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C162","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C225","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCCA_3V3_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C377","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C122","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C134","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C233","value":"1nf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.SARADC_IN3","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R73","value":"200R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR73_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C184","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R99","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH1_LP4/4X_CKE1_C","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR99_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R87","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH0_LP4/4X_CKE0_A","x":-0.274994,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.NetR87_2","x":0.275008,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C359","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C206","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C321","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_32 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C336","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R47","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.NetR47_2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C394","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.EMMC_RSTN","x":0.449982,"y":0.000007}]}
      #|,
      #|{"id":"ECB.core.C127","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R38","value":"100K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.PMIC_PWR_CTRL2_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.PMIC_PWR_CTRL2","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C373","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C217","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCCIO_SD_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C201","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.R95","value":"240R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VDDQ_DDR","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR95_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C357","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C213","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_DDR_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C351","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.724997,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.724997,"y":0}]}
      #|,
      #|{"id":"ECB.core.R89","value":"49.9R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.DDR_CH0_LP4/4X_CKE1_A","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.NetR89_2","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C186","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C296","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C364","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.300004,"y":-0.000078}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_33 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C252","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C95","value":"1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VDD_NPU_S0","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C166","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_NPU_S0","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.R103","value":"0R","footprint":"R0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCCIO_FLASH","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C78","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C59","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_VDENC_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C292","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VCC_3V3_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C50","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R119","value":"0R","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.FSPI_CLK_M0_R","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.FSPI_CLK_M0","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.R21","value":"1K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_1V8_S0","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.NetC80_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.C69","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_2V0_PLDO_S3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.R104","value":"0R","footprint":"R0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC_3V3_S0","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VCC3V3_FLASH","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C83","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_BIG1_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C368","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C185","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C183","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_34 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C313","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.3,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.3,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C109","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_GPU_S0","x":0.449989,"y":0}]}
      #|,
      #|{"id":"ECB.core.C44","value":"22uf","footprint":"C0805_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.95008,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.94992,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.core.C194","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C353","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45001,"y":0.000007},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.449982,"y":0.000007}]}
      #|,
      #|{"id":"ECB.core.C94","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VCC_1V1_NLDO_S3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C291","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VCC_1V8_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.BTB_3","value":"Component_1","footprint":"F_100PIN","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.core.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.core.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.core.GPIO0_A0","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.core.GPIO3_B2","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.core.GPIO3_D5","x":-2,"y":10.25},
      #|{"number":"6","net":"","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.core.HDMI_TX1_CEC_M0","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.core.GPIO2_C5","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.core.GND","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.core.GND","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.core.I2C1_SDA_M2","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.core.I2C0_SDA_M2","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.core.I2C1_SCL_M2","x":-2,"y":6.25},
      #|{"number":"14","net":"","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.core.GPIO0_C7","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.core.GPIO0_C6","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.core.PCIE30X1_0_WAKEN_M0","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.core.GPIO0_B7","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.core.GPIO0_B2","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.core.UART2_TX_M0_DEBUG","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.core.I2C8_SCL_M2","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.core.I2C8_SDA_M2","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.core.I2C7_SCL_M0","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.core.I2C5_SCL_M3","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.core.UART7_RX_M2","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.core.SDMMC_DET","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.core.PCIE30X1_0_PERSTN_M0","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.core.RTC_INT","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.core.GPIO1_D5","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.core.GPIO1_C1","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.core.I2C7_SDA_M0","x":-2,"y":-2.75},
      #|{"number":"32","net":"ECB.core.GPIO1_C0","x":-2,"y":-3.25},
      #|{"number":"33","net":"ECB.core.GND","x":-2,"y":-3.75},
      #|{"number":"34","net":"ECB.core.I2S0_MCLK","x":-2,"y":-4.25},
      #|{"number":"35","net":"ECB.core.GPIO1_C4","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.core.I2S0_SCLK","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.core.I2S0_SDO0","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.core.I2S0_LRCK","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.core.GPIO1_C6","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.core.GPIO1_D3","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.core.I2S0_SDI0","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.core.GPIO1_B0","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.core.UART4_TX_M2","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.core.I2C5_SDA_M3","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.core.UART4_RX_M2","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.core.GPIO1_A7","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.core.GPIO1_B1","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.core.HDMI_TX1_HPD_M0","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.core.UART7_TX_M2","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.core.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.core.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"ECB.core.I2C2_SDA_M4","x":2,"y":-11.75},
      #|{"number":"53","net":"ECB.core.I2C2_SCL_M4","x":2,"y":-11.25},
      #|{"number":"54","net":"ECB.core.GPIO1_A4","x":2,"y":-10.75},
      #|{"number":"55","net":"ECB.core.GPIO1_A2","x":2,"y":-10.25},
      #|{"number":"56","net":"ECB.core.HDMI_TX0_HPD_M0","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"ECB.core.GND","x":2,"y":-8.75},
      #|{"number":"59","net":"ECB.core.PCIE30_PORT1_REF_CLKN","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.core.PCIE30_PORT1_REF_CLKP","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.core.GND","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.core.PCIE30_PORT1_TX1P","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.core.PCIE30_PORT1_TX1N","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.core.PCIE30_PORT1_TX0P","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.core.PCIE30_PORT1_TX0N","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.core.PCIE30_PORT1_RX1P","x":2,"y":-4.75},
      #|{"number":"67","net":"ECB.core.PCIE30_PORT1_RX1N","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.core.PCIE30_PORT1_RX0P","x":2,"y":-3.75},
      #|{"number":"69","net":"ECB.core.PCIE30_PORT1_RX0N","x":2,"y":-3.25},
      #|{"number":"70","net":"ECB.core.GND","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.core.PCIE30_PORT0_TX1P","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.core.PCIE30_PORT0_TX1N","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.core.PCIE30_PORT0_TX0P","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.core.PCIE30_PORT0_TX0N","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.core.GND","x":2,"y":-0.25},
      #|{"number":"76","net":"ECB.core.PCIE30_PORT0_REF_CLKP","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.core.PCIE30_PORT0_REF_CLKN","x":2,"y":0.75},
      #|{"number":"78","net":"ECB.core.GND","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.core.PCIE30_PORT0_RX1P","x":2,"y":1.75},
      #|{"number":"80","net":"ECB.core.PCIE30_PORT0_RX1N","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.core.PCIE30_PORT0_RX0P","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.core.PCIE30_PORT0_RX0N","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.core.GND","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.core.PCIE20_1_REFCLKP","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.core.PCIE20_1_REFCLKN","x":2,"y":4.75},
      #|{"number":"86","net":"ECB.core.GND","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.core.PCIE20_1_RXP","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.core.PCIE20_1_RXN","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.core.PCIE20_1_TXP","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.core.PCIE20_1_TXN","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.core.GND","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.core.PCIE20_0_REFCLKP","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.core.PCIE20_0_REFCLKN","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.core.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.core.PCIE20_0_TXN","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.core.PCIE20_0_TXP","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.core.PCIE20_0_RXP","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.core.PCIE20_0_RXN","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.core.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.core.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.core.C370","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C352","value":"10uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.450017,"y":0},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.449974,"y":0}]}
      #|,
      #|{"id":"ECB.core.C390","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C285","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C369","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.29999,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C29","value":"22uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C49","value":"10uf","footprint":"C0603_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCC4V0_SYS","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.core.C154","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD_CPU_LIT_S0","x":0.299997,"y":-0.000085}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_35 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.core.C133","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.29999,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C381","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C389","value":"0.1uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.C200","value":"1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.VDD2_DDR_S3","x":0.299997,"y":-0.000085}]}
      #|,
      #|{"id":"ECB.core.C132","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDD_LOGIC_S0","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C330","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.300004,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.VDDQ_DDR","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C173","value":"0.1uf","footprint":"C0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.299997,"y":-0.000085},
      #|{"number":"2","net":"ECB.core.RESETn","x":0.300004,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.C279","value":"4.7uf","footprint":"C0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.core.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.core.VDD_0V75_S0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.core.R106","value":"10K","footprint":"R0402_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCCIO_FLASH","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.core.FSPI_CLK_M0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.core.R59","value":"8.2K","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.NetR59_1","x":-0.275001,"y":-0.000078},
      #|{"number":"2","net":"ECB.core.GND","x":0.275001,"y":-0.000078}]}
      #|,
      #|{"id":"ECB.core.R109","value":"NC","footprint":"R0201_L","side":"RK3588 core · Bottom","group":0,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.core.VCC1V8_PMU_DDR_S3","x":-0.275,"y":-0.00008},
      #|{"number":"2","net":"ECB.core.FSPI_D3_M0","x":0.275,"y":-0.00008}]}
      #|,
      #|{"id":"ECB.base.BOARD","value":"RK3588 carrier","footprint":"Board assembly","side":"RK3588 carrier","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"assembly","pins":[]}
      #|,
      #|{"id":"ECB.base.R132","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ1_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ1_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R343","value":"20K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC279_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR343_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R55","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXD3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD3_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C225","value":"NC","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC225_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_5V0_S0","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_36 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R131","value":"NC","footprint":"R0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ1_2","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.R375","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIP1_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIP1_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.C219","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC210_1","x":-0.89002,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.89001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C25","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC25_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L16","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC156_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.R4","value":"115K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC7_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC5V0_USB_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R118","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HP_BUTTON_DET","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C117","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC117_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC2N","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R10","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC16_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC20_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C112","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC112_1","x":-0.49987,"y":0.00001},
      #|{"number":"2","net":"ECB.base.MIC1P","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R327","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ11_2","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R277","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR276_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO0_B2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R376","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIN1_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIN1_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.D80","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetD80_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C160","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C130","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2EKEY_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_37 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.Q31","value":"SS8050","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ31_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetQ30_1","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.L7","value":"2.2uH","footprint":"L2520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetL7_1","x":-0.95885,"y":0},
      #|{"number":"2","net":"ECB.base.1V05_PHY1","x":0.95885,"y":0}]}
      #|,
      #|{"id":"ECB.base.R82","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_DM","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_USB20_OTG_DM","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.BTB_4","value":"Component_1","footprint":"F_100PIN","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.base.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.base.GND","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.base.GND","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.base.TYPEC0_SSTX1P","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.base.TYPEC0_SSTX1N","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.base.TYPEC0_SSRX1N","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.base.TYPEC0_SSRX1P","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.base.GND","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.base.TYPEC1_SSTX2N","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.base.TYPEC1_SSTX2P","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.base.TYPEC1_SSRX2P","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.base.TYPEC1_SSRX2N","x":-2,"y":6.25},
      #|{"number":"14","net":"ECB.base.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.base.TYPEC1_SSTX1N","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.base.TYPEC1_SSTX1P","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.base.TYPEC1_SSRX1P","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.base.TYPEC1_SSRX1N","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.base.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.base.HDMI_TX1_D2P","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.base.HDMI_TX1_D2N","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.base.HDMI_TX1_D1P","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.base.HDMI_TX1_D1N","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.base.HDMI_TX1_D0P","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.base.HDMI_TX1_D0N","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.base.HDMI_TX1_D3P","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.base.HDMI_TX1_D3N","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.base.GND","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.base.HDMI_TX1_SBDP","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.base.HDMI_TX1_SBDN","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.base.GND","x":-2,"y":-2.75},
      #|{"number":"32","net":"ECB.base.HDMI_TX0_D2P","x":-2,"y":-3.25},
      #|{"number":"33","net":"ECB.base.HDMI_TX0_D2N","x":-2,"y":-3.75},
      #|{"number":"34","net":"ECB.base.HDMI_TX0_D1P","x":-2,"y":-4.25},
      #|{"number":"35","net":"ECB.base.HDMI_TX0_D1N","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.base.HDMI_TX0_D0P","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.base.HDMI_TX0_D0N","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.base.HDMI_TX0_D3P","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.base.HDMI_TX0_D3N","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.base.GND","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.base.HDMI_TX0_SBDP","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.base.HDMI_TX0_SBDN","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.base.GND","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.base.SDMMC_D2","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.base.SDMMC_D3","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.base.SDMMC_CMD","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.base.SDMMC_D0","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.base.SDMMC_D1","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.base.SDMMC_CLK","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.base.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.base.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"","x":2,"y":-11.75},
      #|{"number":"53","net":"","x":2,"y":-11.25},
      #|{"number":"54","net":"","x":2,"y":-10.75},
      #|{"number":"55","net":"","x":2,"y":-10.25},
      #|{"number":"56","net":"","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"","x":2,"y":-8.75},
      #|{"number":"59","net":"","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.base.GND","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.base.USB20_HOST0_DP","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.base.USB20_HOST0_DM","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.base.GND","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.base.USB20_HOST1_DP","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.base.USB20_HOST1_DM","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.base.GND","x":2,"y":-4.75},
      #|{"number":"67","net":"ECB.base.TYPEC1_USB20_VBUSDET","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.base.GND","x":2,"y":-3.75},
      #|{"number":"69","net":"ECB.base.TYPEC1_USB20_OTG_DP","x":2,"y":-3.25},
      #|{"number":"70","net":"ECB.base.TYPEC1_USB20_OTG_DM","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.base.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.base.TYPEC1_SBU1","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.base.TYPEC1_SBU2","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.base.TYPEC1_USB20_OTG_ID","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.base.GND","x":2,"y":-0.25},
      #|{"number":"76","net":"ECB.base.TYPEC0_USB20_OTG_DP","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.base.TYPEC0_USB20_OTG_DM","x":2,"y":0.75},
      #|{"number":"78","net":"ECB.base.GND","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.base.TYPEC0_USB20_OTG_ID","x":2,"y":1.75},
      #|{"number":"80","net":"ECB.base.TYPEC0_USB20_VBUSDET","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.base.TYPEC0_SBU1","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.base.TYPEC0_SBU2","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.base.GND","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.base.RECOVERY_KEY","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.base.SARADC_IN0_BOOT","x":2,"y":4.75001},
      #|{"number":"86","net":"ECB.base.HP_BUTTON_DET","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.base.SARADC_IN3","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.base.GND","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.base.SARADC_IN2","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.base.GND","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.base.GND","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.base.GND","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.base.GND","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.base.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.base.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.base.GND","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.base.GND","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.base.GND","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.base.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.base.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.base.C149","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D3P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D3P_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R239","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIEx4_REF_CLKN_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIEx4_REF_CLKN","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C136","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D0N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D0N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R13","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR12_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC20_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R351","value":"1K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO3_D5","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR351_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R303","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.CTP0_RST","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R242","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_REF_CLKP_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_REF_CLKP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J5","value":"DC-044A-20A","footprint":"dc_in_th_3p_10r1x11r6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-1.77427,"y":1.30051},
      #|{"number":"1","net":"ECB.base.NetJ5_1","x":-2.82575,"y":4.95051},
      #|{"number":"2","net":"ECB.base.GND","x":4.42595,"y":1.30051},
      #|{"number":"3","net":"ECB.base.GND","x":4.42595,"y":-3.99801},
      #|{"number":"4","net":"ECB.base.NetF1_1","x":4.42595,"y":4.50091},
      #|{"number":"5","net":"ECB.base.NetJ5_1","x":-2.82575,"y":-4.84891}]}
      #|,
      #|{"id":"ECB.base.C116","value":"270pF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC116_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U1","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.2},
      #|{"number":"2","net":"ECB.base.NetC6_2","x":0,"y":1.2},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.2},
      #|{"number":"4","net":"ECB.base.NetC7_1","x":0.95001,"y":-1.19999},
      #|{"number":"5","net":"ECB.base.NetR6_1","x":0,"y":-1.19999},
      #|{"number":"6","net":"ECB.base.NetC6_1","x":-0.95001,"y":-1.19999}]}
      #|,
      #|{"id":"ECB.base.R78","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_USB20_OTG_ID","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R344","value":"20K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC299_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR344_2","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_38 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R301","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.CTP0_INT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U2","value":"MP8759GD-Z","footprint":"QFN12-2R00X3R00","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.6,"y":-0.5},
      #|{"number":"2","net":"ECB.base.GND","x":-0.6,"y":0.5},
      #|{"number":"3","net":"ECB.base.NetR15_2","x":-0.75001,"y":1.45001},
      #|{"number":"4","net":"","x":-0.25001,"y":1.45001},
      #|{"number":"5","net":"ECB.base.VCC4V0_SYS","x":0.25001,"y":1.45001},
      #|{"number":"6","net":"ECB.base.NetR14_2","x":0.75001,"y":1.45001},
      #|{"number":"7","net":"ECB.base.NetC16_2","x":0.6,"y":0},
      #|{"number":"8","net":"ECB.base.NetR8_1","x":0.9,"y":-0.5},
      #|{"number":"9","net":"ECB.base.NetC25_1","x":0.75001,"y":-1.45001},
      #|{"number":"10","net":"ECB.base.GND","x":0.25001,"y":-1.45001},
      #|{"number":"11","net":"ECB.base.NetR12_2","x":-0.25001,"y":-1.45001},
      #|{"number":"12","net":"ECB.base.NetC26_1","x":-0.75001,"y":-1.45001}]}
      #|,
      #|{"id":"ECB.base.R24","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.AUTO_PWRON_EN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC4V0_SYS","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C195","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.L3","value":"1.5uH","footprint":"L0518","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC16_2","x":-2.05001,"y":0},
      #|{"number":"2","net":"ECB.base.VCC4V0_SYS","x":2.05001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R278","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_D3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D3_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J8","value":"TYPE-C","footprint":"usb-c-smd_tyc-324g","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-3.39999,"y":-1.63},
      #|{"number":"","net":"","x":3.39999,"y":-1.63},
      #|{"number":"1","net":"ECB.base.NetJ8_1","x":-4.32001,"y":-2.98999},
      #|{"number":"1","net":"ECB.base.NetJ8_1","x":-4.06001,"y":-2.51},
      #|{"number":"2","net":"ECB.base.NetJ8_1","x":-4.32001,"y":1.56002},
      #|{"number":"3","net":"ECB.base.NetJ8_1","x":4.32001,"y":1.56002},
      #|{"number":"4","net":"ECB.base.NetJ8_1","x":4.06001,"y":-2.51},
      #|{"number":"4","net":"ECB.base.NetJ8_1","x":4.32001,"y":-2.98999},
      #|{"number":"A1","net":"ECB.base.GND","x":-2.62001,"y":-3.68},
      #|{"number":"A2","net":"ECB.base.TYPEC_SSTXP1","x":-2.12999,"y":-3.68},
      #|{"number":"A3","net":"ECB.base.TYPEC_SSTXN1","x":-1.62999,"y":-3.68},
      #|{"number":"A4","net":"ECB.base.VBUS5V0_TYPEC","x":-1.12999,"y":-3.68},
      #|{"number":"A5","net":"ECB.base.TYPEC_CC1","x":-0.61999,"y":-3.68},
      #|{"number":"A6","net":"ECB.base.TYPEC_DP","x":-0.11999,"y":-3.68},
      #|{"number":"A7","net":"ECB.base.TYPEC_DM","x":0.38001,"y":-3.68},
      #|{"number":"A8","net":"ECB.base.TYPEC_SUB1","x":0.88001,"y":-3.68},
      #|{"number":"A9","net":"ECB.base.VBUS5V0_TYPEC","x":1.37,"y":-3.68},
      #|{"number":"A10","net":"ECB.base.TYPEC_SSRXN2","x":1.87,"y":-3.68},
      #|{"number":"A11","net":"ECB.base.TYPEC_SSRXP2","x":2.37,"y":-3.68},
      #|{"number":"A12","net":"ECB.base.GND","x":2.88001,"y":-3.68},
      #|{"number":"B1","net":"ECB.base.GND","x":2.62999,"y":-2.34},
      #|{"number":"B2","net":"ECB.base.TYPEC_SSTXP2","x":2.12999,"y":-2.34},
      #|{"number":"B3","net":"ECB.base.TYPEC_SSTXN2","x":1.62999,"y":-2.34},
      #|{"number":"B4","net":"ECB.base.VBUS5V0_TYPEC","x":1.13,"y":-2.34},
      #|{"number":"B5","net":"ECB.base.TYPEC_CC2","x":0.61999,"y":-2.34},
      #|{"number":"B6","net":"ECB.base.TYPEC_DP","x":0.11999,"y":-2.34},
      #|{"number":"B7","net":"ECB.base.TYPEC_DM","x":-0.38001,"y":-2.34},
      #|{"number":"B8","net":"ECB.base.TYPEC_SUB2","x":-0.87,"y":-2.34},
      #|{"number":"B9","net":"ECB.base.VBUS5V0_TYPEC","x":-1.37,"y":-2.34},
      #|{"number":"B10","net":"ECB.base.TYPEC_SSRXN1","x":-1.87,"y":-2.34},
      #|{"number":"B11","net":"ECB.base.TYPEC_SSRXP1","x":-2.37,"y":-2.34},
      #|{"number":"B12","net":"ECB.base.GND","x":-2.88,"y":-2.34}]}
      #|,
      #|{"id":"ECB.base.R85","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSRXP1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSRX1P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C233","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.C292","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.SATA_5V0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C287","value":"47uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.ROUT1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC287_2","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C159","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C253","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC1_USB20_VBUSDET","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R54","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXD2","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD2_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L21","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC14_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.R379","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIP3_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIP3_PHY1_RJ45","x":0.27508,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_39 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R114","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC116_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC1P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R61","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_MDC","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C50","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C278","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC210_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R381","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.CORE_VCC_1V8_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U9","value":"RCLAMP0524P","footprint":"USON_10","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXN2","x":-0.99999,"y":0.4},
      #|{"number":"2","net":"ECB.base.TYPEC_SSTXP2","x":-0.5001,"y":0.4},
      #|{"number":"3","net":"ECB.base.GND","x":0,"y":0.4},
      #|{"number":"4","net":"ECB.base.TYPEC_SSRXP2","x":0.5001,"y":0.4},
      #|{"number":"5","net":"ECB.base.TYPEC_SSRXN2","x":1,"y":0.4},
      #|{"number":"6","net":"ECB.base.TYPEC_SSRXN2","x":1,"y":-0.4},
      #|{"number":"7","net":"ECB.base.TYPEC_SSRXP2","x":0.5001,"y":-0.4},
      #|{"number":"8","net":"ECB.base.GND","x":0,"y":-0.4},
      #|{"number":"9","net":"ECB.base.TYPEC_SSTXP2","x":-0.50009,"y":-0.4},
      #|{"number":"10","net":"ECB.base.TYPEC_SSTXN2","x":-0.99999,"y":-0.4}]}
      #|,
      #|{"id":"ECB.base.Y4","value":"25MHz","footprint":"3225","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC164_1","x":-1.15001,"y":0.75001},
      #|{"number":"2","net":"ECB.base.GND","x":1.15001,"y":0.75001},
      #|{"number":"3","net":"ECB.base.NetC165_1","x":1.15001,"y":-0.75001},
      #|{"number":"4","net":"ECB.base.GND","x":-1.15001,"y":-0.75001}]}
      #|,
      #|{"id":"ECB.base.U25","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.2},
      #|{"number":"2","net":"ECB.base.NetC156_2","x":0,"y":1.2},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.2},
      #|{"number":"4","net":"ECB.base.NetC157_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetR221_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC156_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.R280","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_CLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_CLK_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R325","value":"470R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ4_3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C114","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA1V8_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L19","value":"1K 100MHz","footprint":"L0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetL19_1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC301_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R67","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_MCLKINOUT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_MCLKINOUT_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q2","value":"SS8050","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ2_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetQ1_1","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.C250","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C193","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIEx4","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_40 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.L25","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC127_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.M2EKEY_3V3","x":1.7976,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.Q3","value":"WNM2016-3/TR","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC289_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.NetD79_2","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetQ3_3","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.R229","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.M2PCIE_REF_CLKN_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_REF_CLKN","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R86","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSRXN1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSRX1N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C146","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D1N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D1N_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R352","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR351_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L26","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC283_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.SATA_5V0","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.Y2","value":"25MHz","footprint":"3225","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC54_1","x":-1.15001,"y":0.75001},
      #|{"number":"2","net":"ECB.base.GND","x":1.15001,"y":0.75001},
      #|{"number":"3","net":"ECB.base.NetC55_1","x":1.15001,"y":-0.75001},
      #|{"number":"4","net":"ECB.base.GND","x":-1.15001,"y":-0.75001}]}
      #|,
      #|{"id":"ECB.base.L2","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC6_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.VCC5V0_USB_S0","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.C157","value":"NC","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC157_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R117","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC1N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R3","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.RTC_INT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R380","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIN3_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIN3_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.J7","value":"HY911130A","footprint":"HY911130A","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-5.80649,"y":-0.1},
      #|{"number":"","net":"","x":5.62351,"y":-0.1},
      #|{"number":"1","net":"ECB.base.NetC56_1","x":5.62861,"y":8.79},
      #|{"number":"2","net":"ECB.base.MDIP0_PHY1_RJ45","x":4.35861,"y":6.25},
      #|{"number":"3","net":"ECB.base.MDIN0_PHY1_RJ45","x":3.08861,"y":8.79},
      #|{"number":"4","net":"ECB.base.MDIP1_PHY1_RJ45","x":1.81861,"y":6.25},
      #|{"number":"5","net":"ECB.base.MDIP2_PHY1_RJ45","x":0.54861,"y":8.79},
      #|{"number":"6","net":"ECB.base.MDIN2_PHY1_RJ45","x":-0.72139,"y":6.25},
      #|{"number":"7","net":"ECB.base.MDIN1_PHY1_RJ45","x":-1.99139,"y":8.79},
      #|{"number":"8","net":"ECB.base.MDIP3_PHY1_RJ45","x":-3.26139,"y":6.25},
      #|{"number":"9","net":"ECB.base.MDIN3_PHY1_RJ45","x":-4.53139,"y":8.79},
      #|{"number":"10","net":"ECB.base.GND","x":-5.80139,"y":6.25},
      #|{"number":"11","net":"ECB.base.NetJ7_11","x":6.53361,"y":-5.00019},
      #|{"number":"12","net":"ECB.base.PHY1_LED2","x":3.99361,"y":-5.00019},
      #|{"number":"13","net":"ECB.base.NetJ7_13","x":-4.1766,"y":-5.00019},
      #|{"number":"14","net":"ECB.base.PHY1_LED1","x":-6.7166,"y":-5.00019},
      #|{"number":"15","net":"ECB.base.NetC57_1","x":7.6535,"y":2.95001},
      #|{"number":"16","net":"ECB.base.NetC57_1","x":-7.83649,"y":2.95001}]}
      #|,
      #|{"id":"ECB.base.D82","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC116_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q30","value":"SSM3J328R-LF","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ30_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.VCC_12V","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.VCC12V_PCIEx4","x":0,"y":-0.9271}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_41 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C290","value":"NC","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC290_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA_5V0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L20","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC224_2","x":-1.80259,"y":0.00249},
      #|{"number":"2","net":"ECB.base.VCC_5V0_S0","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.Q5","value":"SSM3J328R-LF","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ5_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.VCC_12V","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.SATA_12V","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.R306","value":"1K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_C0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC259_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C301","value":"1nF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC301_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C58","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC58_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R238","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIEx4_REF_CLKP_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIEx4_REF_CLKP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R322","value":"20K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC290_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R26","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.I2C2_SCL_M4","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R120","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC288_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO0_A0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J39","value":"SATA","footprint":"ssata_v","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GND","x":-3.81,"y":-0.95002},
      #|{"number":"2","net":"ECB.base.SATA30_0_TXP_R","x":-2.54,"y":0.04998},
      #|{"number":"3","net":"ECB.base.SATA30_0_TXN_R","x":-1.27,"y":0.04998},
      #|{"number":"4","net":"ECB.base.GND","x":0,"y":-0.95002},
      #|{"number":"5","net":"ECB.base.SATA30_0_RXN_R","x":1.27,"y":0.04998},
      #|{"number":"6","net":"ECB.base.SATA30_0_RXP_R","x":2.54,"y":0.04998},
      #|{"number":"7","net":"ECB.base.GND","x":3.81,"y":-0.95002},
      #|{"number":"S1","net":"ECB.base.GND","x":6.48,"y":-0.45002},
      #|{"number":"S2","net":"ECB.base.GND","x":-6.48,"y":-0.45002}]}
      #|,
      #|{"id":"ECB.base.BTB_1","value":"Component_1","footprint":"F_100PIN","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.base.VCC4V0_SYS","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.base.VCC4V0_SYS","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.base.VCC4V0_SYS","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.base.VCC4V0_SYS","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.base.GND","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.base.GND","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.base.CORE_VCC_3V3_S3","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.base.CORE_VCC_3V3_S0","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.base.CORE_VCCA_1V8_S0","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.base.CORE_VCC_1V8_S3","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.base.CORE_VCC_1V8_S0","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.base.GND","x":-2,"y":6.25},
      #|{"number":"14","net":"ECB.base.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.base.GND","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.base.GND","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.base.GND","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.base.GND","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.base.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.base.GND","x":-2,"y":2.75},
      #|{"number":"21","net":"","x":-2,"y":2.25},
      #|{"number":"22","net":"","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.base.GND","x":-2,"y":1.25},
      #|{"number":"24","net":"","x":-2,"y":0.75},
      #|{"number":"25","net":"","x":-2,"y":0.25},
      #|{"number":"26","net":"","x":-2,"y":-0.25},
      #|{"number":"27","net":"","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.base.GND","x":-2,"y":-1.25},
      #|{"number":"29","net":"","x":-2,"y":-1.75},
      #|{"number":"30","net":"","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.base.GND","x":-2,"y":-2.75},
      #|{"number":"32","net":"","x":-2,"y":-3.25},
      #|{"number":"33","net":"","x":-2,"y":-3.75},
      #|{"number":"34","net":"","x":-2,"y":-4.25},
      #|{"number":"35","net":"","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.base.GND","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.base.GMAC0_RXDV_CRS","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.base.GMAC0_RXCLK","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.base.GMAC0_RXD1","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.base.GMAC0_RXD0","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.base.GMAC0_RXD3","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.base.GMAC0_RXD2","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.base.GND","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.base.HDMI_TX1_SDA_M0","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.base.HDMI_TX1_SCL_M0","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.base.GMAC0_RSTn","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.base.I2C0_SCL_M2","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.base.UART2_RX_M0_DEBUG","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.base.PCIE30X1_0_CLKREQN_M0","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.base.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.base.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"ECB.base.GND","x":2,"y":-11.75},
      #|{"number":"53","net":"ECB.base.FUSB302_INT","x":2,"y":-11.25},
      #|{"number":"54","net":"ECB.base.GMAC0_MDIO","x":2,"y":-10.75},
      #|{"number":"55","net":"ECB.base.GMAC0_MDC","x":2,"y":-10.25},
      #|{"number":"56","net":"ECB.base.GND","x":2,"y":-9.75},
      #|{"number":"57","net":"ECB.base.GMAC0_TXD2","x":2,"y":-9.25},
      #|{"number":"58","net":"ECB.base.GMAC0_TXD3","x":2,"y":-8.75},
      #|{"number":"59","net":"ECB.base.GMAC0_TXD0","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.base.GMAC0_TXD1","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.base.GMAC0_TXCLK","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.base.GMAC0_TXEN","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.base.GMAC0_MCLKINOUT","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.base.GND","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.base.GPIO4_C6","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.base.GND","x":2,"y":-4.75},
      #|{"number":"67","net":"","x":2,"y":-4.25},
      #|{"number":"68","net":"","x":2,"y":-3.75},
      #|{"number":"69","net":"","x":2,"y":-3.25},
      #|{"number":"70","net":"","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.base.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"","x":2,"y":-1.75},
      #|{"number":"73","net":"","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.base.GND","x":2,"y":-0.75},
      #|{"number":"75","net":"","x":2,"y":-0.25},
      #|{"number":"76","net":"","x":2,"y":0.25},
      #|{"number":"77","net":"","x":2,"y":0.75},
      #|{"number":"78","net":"","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.base.GND","x":2,"y":1.75},
      #|{"number":"80","net":"","x":2,"y":2.25},
      #|{"number":"81","net":"","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.base.GND","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.base.EXT_PWR_EN","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.base.PWR_ON","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.base.RESETn","x":2,"y":4.75},
      #|{"number":"86","net":"ECB.base.AUTO_PWRON_EN","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.base.GND","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.base.GND","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.base.CORE_VCC_1V8_S0","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.base.CORE_VCC_1V8_S3","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.base.CORE_VCCA_1V8_S0","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.base.CORE_VCC_3V3_S0","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.base.CORE_VCC_3V3_S3","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.base.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.base.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.base.VCC4V0_SYS","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.base.VCC4V0_SYS","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.base.VCC4V0_SYS","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.base.VCC4V0_SYS","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.base.VCC4V0_SYS","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.base.R81","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_DP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_USB20_OTG_DP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.MR2","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.C12","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.J20","value":"AAA-PCI-161-K03","footprint":"PCIE_64PIN_1R00","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-5.115,"y":0},
      #|{"number":"","net":"","x":18.03499,"y":0},
      #|{"number":"A1","net":"ECB.base.GND","x":-16.76499,"y":-1.25001},
      #|{"number":"A2","net":"ECB.base.VCC12V_PCIEx4","x":-15.76499,"y":-3.25001},
      #|{"number":"A3","net":"ECB.base.VCC12V_PCIEx4","x":-14.76499,"y":-1.25001},
      #|{"number":"A4","net":"ECB.base.GND","x":-13.765,"y":-3.25001},
      #|{"number":"A5","net":"","x":-12.765,"y":-1.25001},
      #|{"number":"A6","net":"","x":-11.765,"y":-3.25001},
      #|{"number":"A7","net":"","x":-10.765,"y":-1.25001},
      #|{"number":"A8","net":"","x":-9.765,"y":-3.25001},
      #|{"number":"A9","net":"ECB.base.VCC3V3_PCIEx4","x":-8.76501,"y":-1.25001},
      #|{"number":"A10","net":"ECB.base.VCC3V3_PCIEx4","x":-7.76501,"y":-3.25001},
      #|{"number":"A11","net":"ECB.base.PCIE30X2_PERSTN_M1","x":-6.76501,"y":-1.25001},
      #|{"number":"A12","net":"ECB.base.GND","x":-3.76499,"y":-3.25001},
      #|{"number":"A13","net":"ECB.base.PCIEx4_REF_CLKP","x":-2.76499,"y":-1.25001},
      #|{"number":"A14","net":"ECB.base.PCIEx4_REF_CLKN","x":-1.76499,"y":-3.25001},
      #|{"number":"A15","net":"ECB.base.GND","x":-0.765,"y":-1.25001},
      #|{"number":"A16","net":"ECB.base.PCIE30_PORT1_RX0P","x":0.235,"y":-3.25001},
      #|{"number":"A17","net":"ECB.base.PCIE30_PORT1_RX0N","x":1.235,"y":-1.25001},
      #|{"number":"A18","net":"ECB.base.GND","x":2.235,"y":-3.25001},
      #|{"number":"A19","net":"","x":3.235,"y":-1.25001},
      #|{"number":"A20","net":"ECB.base.GND","x":4.23499,"y":-3.25001},
      #|{"number":"A21","net":"ECB.base.PCIE30_PORT1_RX1P","x":5.23499,"y":-1.25001},
      #|{"number":"A22","net":"ECB.base.PCIE30_PORT1_RX1N","x":6.23499,"y":-3.25001},
      #|{"number":"A23","net":"ECB.base.GND","x":7.23499,"y":-1.25001},
      #|{"number":"A24","net":"ECB.base.GND","x":8.23501,"y":-3.25001},
      #|{"number":"A25","net":"","x":9.23501,"y":-1.25001},
      #|{"number":"A26","net":"","x":10.23501,"y":-3.25001},
      #|{"number":"A27","net":"ECB.base.GND","x":11.235,"y":-1.25001},
      #|{"number":"A28","net":"ECB.base.GND","x":12.235,"y":-3.25001},
      #|{"number":"A29","net":"","x":13.235,"y":-1.25001},
      #|{"number":"A30","net":"","x":14.235,"y":-3.25001},
      #|{"number":"A31","net":"ECB.base.GND","x":15.235,"y":-1.25001},
      #|{"number":"A32","net":"","x":16.23499,"y":-3.25001},
      #|{"number":"B1","net":"ECB.base.VCC12V_PCIEx4","x":-16.76499,"y":1.25001},
      #|{"number":"B2","net":"ECB.base.VCC12V_PCIEx4","x":-15.76499,"y":3.25001},
      #|{"number":"B3","net":"ECB.base.VCC12V_PCIEx4","x":-14.76499,"y":1.25001},
      #|{"number":"B4","net":"ECB.base.GND","x":-13.765,"y":3.25001},
      #|{"number":"B5","net":"","x":-12.765,"y":1.25001},
      #|{"number":"B6","net":"","x":-11.765,"y":3.25001},
      #|{"number":"B7","net":"ECB.base.GND","x":-10.765,"y":1.25001},
      #|{"number":"B8","net":"ECB.base.VCC3V3_PCIEx4","x":-9.765,"y":3.25001},
      #|{"number":"B9","net":"","x":-8.76501,"y":1.25001},
      #|{"number":"B10","net":"ECB.base.VCC3V3_PCIEx4","x":-7.76501,"y":3.25001},
      #|{"number":"B11","net":"ECB.base.NetJ20_B11","x":-6.76501,"y":1.25001},
      #|{"number":"B12","net":"ECB.base.NetJ20_B12","x":-3.76499,"y":3.25001},
      #|{"number":"B13","net":"ECB.base.GND","x":-2.76499,"y":1.25001},
      #|{"number":"B14","net":"ECB.base.PCIE30_PORT1_TX0P_R","x":-1.76499,"y":3.25001},
      #|{"number":"B15","net":"ECB.base.PCIE30_PORT1_TX0N_R","x":-0.765,"y":1.25001},
      #|{"number":"B16","net":"ECB.base.GND","x":0.235,"y":3.25001},
      #|{"number":"B17","net":"ECB.base.NetJ20_B17","x":1.235,"y":1.25001},
      #|{"number":"B18","net":"ECB.base.GND","x":2.235,"y":3.25001},
      #|{"number":"B19","net":"ECB.base.PCIE30_PORT1_TX1P_R","x":3.235,"y":1.25001},
      #|{"number":"B20","net":"ECB.base.PCIE30_PORT1_TX1N_R","x":4.23499,"y":3.25001},
      #|{"number":"B21","net":"ECB.base.GND","x":5.23499,"y":1.25001},
      #|{"number":"B22","net":"ECB.base.GND","x":6.23499,"y":3.25001},
      #|{"number":"B23","net":"","x":7.23499,"y":1.25001},
      #|{"number":"B24","net":"","x":8.23501,"y":3.25001},
      #|{"number":"B25","net":"ECB.base.GND","x":9.23501,"y":1.25001},
      #|{"number":"B26","net":"ECB.base.GND","x":10.23501,"y":3.25001},
      #|{"number":"B27","net":"","x":11.235,"y":1.25001},
      #|{"number":"B28","net":"","x":12.235,"y":3.25001},
      #|{"number":"B29","net":"ECB.base.GND","x":13.235,"y":1.25001},
      #|{"number":"B30","net":"","x":14.235,"y":3.25001},
      #|{"number":"B31","net":"ECB.base.NetJ20_B17","x":15.235,"y":1.25001},
      #|{"number":"B32","net":"ECB.base.GND","x":16.23499,"y":3.25001}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_42 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C113","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC113_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC1N","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C162","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C148","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D0N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D0N_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C137","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D3P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D3P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R387","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC54_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR386_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J38","value":"XH-4A","footprint":"XH2p54-4p","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.SATA_5V0","x":-3.81,"y":-0.508},
      #|{"number":"2","net":"ECB.base.GND","x":-1.27,"y":-0.508},
      #|{"number":"3","net":"ECB.base.GND","x":1.27,"y":-0.508},
      #|{"number":"4","net":"ECB.base.SATA_12V","x":3.81,"y":-0.508}]}
      #|,
      #|{"id":"ECB.base.C139","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_SBDP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_eARC+","x":0.49987,"y":0.00001}]}
      #|,
      #|{"id":"ECB.base.C147","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D0P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D0P_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C196","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R230","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC165_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR230_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C131","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D2P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D2P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q32","value":"SS8050","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ32_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetQ5_1","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.R249","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC194_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC3V3_PCIEx4","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R386","value":"1M","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR386_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC55_1","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.J16","value":"HDMI-001C","footprint":"HDMI-SMD","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-10.0742,"y":2.0001},
      #|{"number":"","net":"","x":3.17571,"y":-1.5},
      #|{"number":"1","net":"ECB.base.HDMI_TX0_D2P_PORT","x":1.27579,"y":-0.49999},
      #|{"number":"2","net":"ECB.base.GND","x":0.70711,"y":0.5},
      #|{"number":"3","net":"ECB.base.HDMI_TX0_D2N_PORT","x":0.1208,"y":-0.5},
      #|{"number":"4","net":"ECB.base.HDMI_TX0_D1P_PORT","x":-0.4492,"y":0.5},
      #|{"number":"5","net":"ECB.base.GND","x":-1.03411,"y":-0.49999},
      #|{"number":"6","net":"ECB.base.HDMI_TX0_D1N_PORT","x":-1.6051,"y":0.50001},
      #|{"number":"7","net":"ECB.base.HDMI_TX0_D0P_PORT","x":-2.1891,"y":-0.5},
      #|{"number":"8","net":"ECB.base.GND","x":-2.76111,"y":0.5},
      #|{"number":"9","net":"ECB.base.HDMI_TX0_D0N_PORT","x":-3.34399,"y":-0.49999},
      #|{"number":"10","net":"ECB.base.HDMI_TX0_D3P_PORT","x":-3.91701,"y":0.5},
      #|{"number":"11","net":"ECB.base.GND","x":-4.49921,"y":-0.5},
      #|{"number":"12","net":"ECB.base.HDMI_TX0_D3N_PORT","x":-5.07299,"y":0.50001},
      #|{"number":"13","net":"ECB.base.HDMI_TX0_CEC_PORT","x":-5.65409,"y":-0.5},
      #|{"number":"14","net":"ECB.base.HDMI0_eARC+","x":-6.22889,"y":0.5},
      #|{"number":"15","net":"ECB.base.HDMI_TX0_SCL_PORT","x":-6.80931,"y":-0.5},
      #|{"number":"16","net":"ECB.base.HDMI_TX0_SDA_PORT","x":-7.3851,"y":0.50001},
      #|{"number":"17","net":"ECB.base.GND","x":-7.96399,"y":-0.5},
      #|{"number":"18","net":"ECB.base.HDMI0_5V","x":-8.54111,"y":0.5},
      #|{"number":"19","net":"ECB.base.HDMI0_eARC-","x":-9.11891,"y":-0.5},
      #|{"number":"G1","net":"ECB.base.NetJ16_G1","x":-10.0742,"y":-3.2501},
      #|{"number":"G2","net":"ECB.base.NetJ16_G1","x":-0.57409,"y":-3.25011},
      #|{"number":"G3","net":"ECB.base.NetJ16_G1","x":-6.9742,"y":3.25001},
      #|{"number":"G4","net":"ECB.base.NetJ16_G1","x":2.02611,"y":3.25001}]}
      #|,
      #|{"id":"ECB.base.U27","value":"TP5108E23E-33","footprint":"SOT23-5","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.95001,"y":1.25001},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":1.25001},
      #|{"number":"3","net":"ECB.base.NetR246_1","x":0.95001,"y":1.25001},
      #|{"number":"4","net":"ECB.base.NetC188_1","x":0.95001,"y":-1.25001},
      #|{"number":"5","net":"ECB.base.VCC3V3_PCIECLK","x":-0.95001,"y":-1.25001}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_43 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R341","value":"0R","footprint":"R0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC210_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R9","value":"510K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC26_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R25","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C2_SDA_M4","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R279","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_CMD","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_CMD_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.LED2","value":"红色","footprint":"LED0603_R","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetLED2_1","x":-0.76208,"y":0.00004},
      #|{"number":"2","net":"ECB.base.NetLED2_2","x":0.76192,"y":0.00004}]}
      #|,
      #|{"id":"ECB.base.R122","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ3_3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC122_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C82","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXP2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSTX2P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C218","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC210_1","x":-1.59994,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59995,"y":0}]}
      #|,
      #|{"id":"ECB.base.R243","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_REF_CLKN_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_REF_CLKN","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C152","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_SBDN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_eARC-","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C241","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC241_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R212","value":"0R","footprint":"R0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC311_1","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.speaker2+","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.R228","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.M2PCIE_REF_CLKP_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_REF_CLKP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R276","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR276_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C20","value":"NC","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC20_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC4V0_SYS","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R149","value":"20K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC1_USB20_VBUSDET","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_44 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C300","value":"1nF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC300_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R373","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIP0_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIP0_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.R272","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC232_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C120","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC120_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R150","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB30_OTG","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_USB20_VBUSDET","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R281","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_D0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D0_R","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.F1","value":"SMD1812P200TF16","footprint":"F1812","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetF1_1","x":-1.85334,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_12V","x":1.85334,"y":0}]}
      #|,
      #|{"id":"ECB.base.R56","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXCLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXCLK_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R251","value":"1K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR251_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO4_C6","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C135","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D0P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D0P_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R12","value":"43K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR12_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D57","value":"BAT54C","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.BAT_RTC","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.CORE_VCC_3V3_S3","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.VCC_RTC","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.BTB_3","value":"Component_1","footprint":"F_100PIN","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.base.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.base.GPIO0_A0","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.base.CTP0_INT","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.base.GPIO3_D5","x":-2,"y":10.25},
      #|{"number":"6","net":"","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.base.HDMI_TX1_CEC_M0","x":-2,"y":9.25},
      #|{"number":"8","net":"ECB.base.GPIO2_C5","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.base.GND","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.base.GND","x":-2,"y":7.75},
      #|{"number":"11","net":"ECB.base.I2C1_SDA_M2","x":-2,"y":7.25},
      #|{"number":"12","net":"ECB.base.I2C0_SDA_M2","x":-2,"y":6.75},
      #|{"number":"13","net":"ECB.base.I2C1_SCL_M2","x":-2,"y":6.25},
      #|{"number":"14","net":"","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.base.EARPHONE_CTL","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.base.GPIO0_C6","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.base.PCIE30X1_0_WAKEN_M0","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.base.GPIO0_B7","x":-2,"y":3.75},
      #|{"number":"19","net":"ECB.base.GPIO0_B2","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.base.UART2_TX_M0_DEBUG","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.base.I2C8_SCL_M2","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.base.I2C8_SDA_M2","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.base.I2C7_SCL_M0","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.base.I2C5_SCL_M3","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.base.UART7_RX_M2","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.base.SDMMC_DET","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.base.PCIE30X1_0_PERSTN_M0","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.base.RTC_INT","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.base.GPIO1_D5","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.base.GPIO1_C1","x":-2,"y":-2.25},
      #|{"number":"31","net":"ECB.base.I2C7_SDA_M0","x":-2,"y":-2.75},
      #|{"number":"32","net":"ECB.base.GPIO1_C0","x":-2,"y":-3.25},
      #|{"number":"33","net":"ECB.base.GND","x":-2,"y":-3.75},
      #|{"number":"34","net":"ECB.base.I2S0_MCLK","x":-2,"y":-4.25},
      #|{"number":"35","net":"ECB.base.FAN_CTRL","x":-2,"y":-4.75},
      #|{"number":"36","net":"ECB.base.I2S0_SCLK","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.base.I2S0_SDO0","x":-2,"y":-5.75},
      #|{"number":"38","net":"ECB.base.I2S0_LRCK","x":-2,"y":-6.25},
      #|{"number":"39","net":"ECB.base.GPIO1_C6","x":-2,"y":-6.75},
      #|{"number":"40","net":"ECB.base.GPIO1_D3","x":-2,"y":-7.25},
      #|{"number":"41","net":"ECB.base.I2S0_SDI0","x":-2,"y":-7.75},
      #|{"number":"42","net":"ECB.base.GPIO1_B0","x":-2,"y":-8.25},
      #|{"number":"43","net":"ECB.base.UART4_TX_M2","x":-2,"y":-8.75},
      #|{"number":"44","net":"ECB.base.I2C5_SDA_M3","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.base.UART4_RX_M2","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.base.GPIO1_A7","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.base.GPIO1_B1","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.base.HDMI_TX1_HPD_M0","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.base.UART7_TX_M2","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.base.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.base.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"ECB.base.I2C2_SDA_M4","x":2,"y":-11.75},
      #|{"number":"53","net":"ECB.base.I2C2_SCL_M4","x":2,"y":-11.25},
      #|{"number":"54","net":"ECB.base.GPIO1_A4","x":2,"y":-10.75},
      #|{"number":"55","net":"ECB.base.GPIO1_A2","x":2,"y":-10.25},
      #|{"number":"56","net":"ECB.base.HDMI_TX0_HPD_M0","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"ECB.base.GND","x":2,"y":-8.75},
      #|{"number":"59","net":"ECB.base.PCIE30_PORT1_REF_CLKN","x":2,"y":-8.25},
      #|{"number":"60","net":"ECB.base.PCIE30_PORT1_REF_CLKP","x":2,"y":-7.75},
      #|{"number":"61","net":"ECB.base.GND","x":2,"y":-7.25},
      #|{"number":"62","net":"ECB.base.PCIE30_PORT1_TX1P","x":2,"y":-6.75},
      #|{"number":"63","net":"ECB.base.PCIE30_PORT1_TX1N","x":2,"y":-6.25},
      #|{"number":"64","net":"ECB.base.PCIE30_PORT1_TX0P","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.base.PCIE30_PORT1_TX0N","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.base.PCIE30_PORT1_RX1P","x":2,"y":-4.75},
      #|{"number":"67","net":"ECB.base.PCIE30_PORT1_RX1N","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.base.PCIE30_PORT1_RX0P","x":2,"y":-3.75},
      #|{"number":"69","net":"ECB.base.PCIE30_PORT1_RX0N","x":2,"y":-3.25},
      #|{"number":"70","net":"ECB.base.GND","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.base.PCIE30_PORT0_TX1P","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.base.PCIE30_PORT0_TX1N","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.base.PCIE30_PORT0_TX0P","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.base.PCIE30_PORT0_TX0N","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.base.GND","x":2,"y":-0.25},
      #|{"number":"76","net":"ECB.base.PCIE30_PORT0_REF_CLKP","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.base.PCIE30_PORT0_REF_CLKN","x":2,"y":0.75},
      #|{"number":"78","net":"ECB.base.GND","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.base.PCIE30_PORT0_RX1P","x":2,"y":1.75},
      #|{"number":"80","net":"ECB.base.PCIE30_PORT0_RX1N","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.base.PCIE30_PORT0_RX0P","x":2,"y":2.75},
      #|{"number":"82","net":"ECB.base.PCIE30_PORT0_RX0N","x":2,"y":3.25},
      #|{"number":"83","net":"ECB.base.GND","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.base.PCIE20_1_REFCLKP","x":2,"y":4.25},
      #|{"number":"85","net":"ECB.base.PCIE20_1_REFCLKN","x":2,"y":4.75},
      #|{"number":"86","net":"ECB.base.GND","x":2,"y":5.25},
      #|{"number":"87","net":"ECB.base.PCIE20_1_RXP","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.base.PCIE20_1_RXN","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.base.PCIE20_1_TXP","x":2,"y":6.75},
      #|{"number":"90","net":"ECB.base.PCIE20_1_TXN","x":2,"y":7.25},
      #|{"number":"91","net":"ECB.base.GND","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.base.PCIE20_0_REFCLKP","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.base.PCIE20_0_REFCLKN","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.base.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.base.PCIE20_0_TXN","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.base.PCIE20_0_TXP","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.base.PCIE20_0_RXP","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.base.PCIE20_0_RXN","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.base.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.base.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.base.R22","value":"NC","footprint":"R0402_L","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.base.SARADC_IN2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.base.C249","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.LED1","value":"红色","footprint":"LED0603_R","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetLED1_1","x":-0.76208,"y":0.00004},
      #|{"number":"2","net":"ECB.base.GND","x":0.76192,"y":0.00004}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_45 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R52","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXD1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD1_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U42","value":"NS4110B","footprint":"SOP-8-EP-2R5X3R4","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetR345_2","x":-1.905,"y":2.59999},
      #|{"number":"2","net":"ECB.base.NetC302_1","x":-0.635,"y":2.59999},
      #|{"number":"3","net":"ECB.base.NetR344_2","x":0.635,"y":2.59999},
      #|{"number":"4","net":"ECB.base.NetR343_2","x":1.905,"y":2.59999},
      #|{"number":"5","net":"ECB.base.NetL19_1","x":1.905,"y":-2.6},
      #|{"number":"6","net":"ECB.base.NetC210_1","x":0.635,"y":-2.6},
      #|{"number":"7","net":"ECB.base.GND","x":-0.635,"y":-2.6},
      #|{"number":"8","net":"ECB.base.NetL27_1","x":-1.905,"y":-2.6},
      #|{"number":"9","net":"ECB.base.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R198","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetH3_4","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.UART7_RX_M2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R342","value":"NC","footprint":"R0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC210_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R123","value":"470R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ3_3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R57","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXDV_CRS","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXDV_CRS_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R63","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR63_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R138","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC128_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2EKEY_3V3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C240","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC240_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C111","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC111_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C143","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D2P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D2P_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C123","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA1V8_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C133","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D1P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D1P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C239","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC239_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C106","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC106_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R374","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIN0_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIN0_PHY1_RJ45","x":0.27508,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_46 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.L17","value":"3.3uH","footprint":"l4520","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetC179_2","x":-1.80258,"y":0.00249},
      #|{"number":"2","net":"ECB.base.VCC3V3_PCIEx4","x":1.79761,"y":0.00249}]}
      #|,
      #|{"id":"ECB.base.R14","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC25_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR14_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R115","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC111_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC116_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D79","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetD79_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C79","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXP1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSTX1P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R345","value":"1K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO3_D5","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetR345_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U43","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.2},
      #|{"number":"2","net":"ECB.base.NetC283_2","x":0,"y":1.2},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.2},
      #|{"number":"4","net":"ECB.base.NetC290_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetR317_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC283_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.H3","value":"HX PZ2.0-2x4P WT","footprint":"HDR-SMD_HX-PZ2.0-2X4P-WT","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.NetH3_1","x":-3,"y":1.60002},
      #|{"number":"2","net":"ECB.base.NetH3_2","x":-3,"y":-1.60005},
      #|{"number":"3","net":"ECB.base.NetH3_3","x":-1,"y":1.60002},
      #|{"number":"4","net":"ECB.base.NetH3_4","x":-1,"y":-1.60005},
      #|{"number":"5","net":"ECB.base.NetH3_5","x":1,"y":1.60002},
      #|{"number":"6","net":"ECB.base.VCC_3V3_S0","x":1,"y":-1.60005},
      #|{"number":"7","net":"ECB.base.GND","x":2.99999,"y":1.60002},
      #|{"number":"8","net":"ECB.base.VCC_5V0_S0","x":2.99999,"y":-1.60005}]}
      #|,
      #|{"id":"ECB.base.C138","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D3N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D3N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C115","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC115_1","x":-0.49987,"y":-0.00001},
      #|{"number":"2","net":"ECB.base.MIC2P","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U23","value":"D2315-3R3","footprint":"DFN1006-2L-BI","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.42512,"y":0},
      #|{"number":"2","net":"ECB.base.VCC4V0_SYS","x":0.42512,"y":0}]}
      #|,
      #|{"id":"ECB.base.R77","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_USB20_VBUSDET","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U16","value":"ES8388","footprint":"qfn28_0r45-4x4EP2R6X2R6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"","net":"","x":-2,"y":-1.35001},
      #|{"number":"2","net":"ECB.base.VCCA1V8_CODEC","x":-2,"y":-0.89989},
      #|{"number":"3","net":"ECB.base.VCCA1V8_CODEC","x":-2,"y":-0.45008},
      #|{"number":"4","net":"ECB.base.GND","x":-2,"y":0},
      #|{"number":"5","net":"ECB.base.I2S0_SCLK","x":-2,"y":0.45009},
      #|{"number":"6","net":"ECB.base.I2S0_SDO0","x":-2,"y":0.8999},
      #|{"number":"7","net":"ECB.base.I2S0_LRCK","x":-2,"y":1.35001},
      #|{"number":"8","net":"ECB.base.I2S0_SDI0","x":-1.35001,"y":2},
      #|{"number":"9","net":"","x":-0.8999,"y":2},
      #|{"number":"10","net":"ECB.base.NetC120_1","x":-0.45009,"y":2},
      #|{"number":"11","net":"ECB.base.ROUT1","x":0,"y":2},
      #|{"number":"12","net":"ECB.base.LOUT1","x":0.45009,"y":2},
      #|{"number":"13","net":"ECB.base.GND","x":0.89989,"y":2},
      #|{"number":"14","net":"ECB.base.ROUT2","x":1.35001,"y":2},
      #|{"number":"15","net":"ECB.base.LOUT2","x":1.99999,"y":1.35001},
      #|{"number":"16","net":"ECB.base.VCCA3V3_CODEC","x":1.99999,"y":0.8999},
      #|{"number":"17","net":"ECB.base.NetC106_1","x":1.99999,"y":0.45009},
      #|{"number":"18","net":"ECB.base.GND","x":2,"y":0},
      #|{"number":"19","net":"ECB.base.NetC119_1","x":1.99999,"y":-0.45008},
      #|{"number":"20","net":"ECB.base.NetC118_1","x":1.99999,"y":-0.89989},
      #|{"number":"21","net":"ECB.base.NetC117_1","x":1.99999,"y":-1.35001},
      #|{"number":"22","net":"ECB.base.NetC115_1","x":1.35001,"y":-1.99999},
      #|{"number":"23","net":"ECB.base.NetC113_1","x":0.89989,"y":-1.99999},
      #|{"number":"24","net":"ECB.base.NetC112_1","x":0.45009,"y":-1.99999},
      #|{"number":"25","net":"","x":0,"y":-1.99999},
      #|{"number":"26","net":"ECB.base.NetR121_2","x":-0.45009,"y":-1.99999},
      #|{"number":"27","net":"ECB.base.I2C7_SDA_M0","x":-0.8999,"y":-1.99999},
      #|{"number":"28","net":"ECB.base.I2C7_SCL_M0","x":-1.35001,"y":-1.99999},
      #|{"number":"29","net":"ECB.base.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R89","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSRXP2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSRX2P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J9","value":"USB3D0_USB2D0-A-D","footprint":"USB3D0-AF-18P","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB30_OTG","x":-3.50009,"y":-2.89946},
      #|{"number":"2","net":"ECB.base.USB30_DM","x":-1.00081,"y":-2.89946},
      #|{"number":"3","net":"ECB.base.USB30_DP","x":1.00081,"y":-2.89946},
      #|{"number":"4","net":"ECB.base.GND","x":3.5001,"y":-2.89946},
      #|{"number":"5","net":"ECB.base.USB30_RXN","x":4.0005,"y":-4.40055},
      #|{"number":"6","net":"ECB.base.USB30_RXP","x":1.99901,"y":-4.40055},
      #|{"number":"7","net":"ECB.base.GND","x":0,"y":-4.40055},
      #|{"number":"8","net":"ECB.base.USB30_TXN","x":-1.999,"y":-4.40055},
      #|{"number":"9","net":"ECB.base.USB30_TXP","x":-4.0005,"y":-4.40055},
      #|{"number":"10","net":"ECB.base.VCC5V0_USB20_HOST","x":-3.50009,"y":-6.09986},
      #|{"number":"11","net":"ECB.base.USB20_DM1","x":-1.00081,"y":-6.09986},
      #|{"number":"12","net":"ECB.base.USB20_DP1","x":1.00081,"y":-6.09986},
      #|{"number":"13","net":"ECB.base.GND","x":3.5001,"y":-6.09986},
      #|{"number":"14","net":"","x":4.0005,"y":-7.60095},
      #|{"number":"15","net":"","x":1.99901,"y":-7.60095},
      #|{"number":"16","net":"ECB.base.GND","x":0,"y":-7.60095},
      #|{"number":"17","net":"","x":-1.999,"y":-7.60095},
      #|{"number":"18","net":"","x":-4.0005,"y":-7.60095},
      #|{"number":"19","net":"ECB.base.NetJ9_19","x":6.57101,"y":-0.90046},
      #|{"number":"20","net":"ECB.base.NetJ9_19","x":6.57101,"y":-6.57985},
      #|{"number":"21","net":"ECB.base.NetJ9_19","x":-6.571,"y":-6.57985},
      #|{"number":"22","net":"ECB.base.NetJ9_19","x":-6.571,"y":-0.90046}]}
      #|,
      #|{"id":"ECB.base.R21","value":"NC","footprint":"R0402_L","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SARADC_IN3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.base.CORE_VCCA_1V8_S0","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_47 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.U17","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.19999},
      #|{"number":"2","net":"ECB.base.NetC127_2","x":0,"y":1.19999},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.19999},
      #|{"number":"4","net":"ECB.base.NetC128_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetR139_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC127_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.R222","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR221_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49986,"y":0}]}
      #|,
      #|{"id":"ECB.base.D59","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.BAT_RTC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R256","value":"1K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO4_C6","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ31_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U26","value":"RS2CG5705BLE","footprint":"TSSOP20","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-2.92499,"y":3},
      #|{"number":"2","net":"ECB.base.NetR226_2","x":-2.275,"y":3},
      #|{"number":"3","net":"ECB.base.NetR225_2","x":-1.62499,"y":3},
      #|{"number":"4","net":"ECB.base.NetR233_1","x":-0.97501,"y":3},
      #|{"number":"5","net":"ECB.base.NetC164_1","x":-0.32499,"y":3},
      #|{"number":"6","net":"ECB.base.NetR230_2","x":0.32499,"y":3},
      #|{"number":"7","net":"ECB.base.PDn","x":0.975,"y":3},
      #|{"number":"8","net":"ECB.base.OE","x":1.62499,"y":3},
      #|{"number":"9","net":"ECB.base.GND","x":2.275,"y":3},
      #|{"number":"10","net":"ECB.base.NetR234_1","x":2.92499,"y":3},
      #|{"number":"11","net":"ECB.base.PCIE30_PORT1_REF_CLKN_R","x":2.92499,"y":-2.99999},
      #|{"number":"12","net":"ECB.base.PCIE30_PORT1_REF_CLKP_R","x":2.275,"y":-2.99999},
      #|{"number":"13","net":"ECB.base.PCIEx4_REF_CLKN_R","x":1.62499,"y":-2.99999},
      #|{"number":"14","net":"ECB.base.PCIEx4_REF_CLKP_R","x":0.975,"y":-2.99999},
      #|{"number":"15","net":"ECB.base.NetC166_1","x":0.32499,"y":-2.99999},
      #|{"number":"16","net":"ECB.base.GND","x":-0.32499,"y":-2.99999},
      #|{"number":"17","net":"ECB.base.M2PCIE_REF_CLKN_R","x":-0.97501,"y":-2.99999},
      #|{"number":"18","net":"ECB.base.M2PCIE_REF_CLKP_R","x":-1.62499,"y":-2.99999},
      #|{"number":"19","net":"ECB.base.PCIE30_PORT0_REF_CLKN_R","x":-2.275,"y":-2.99999},
      #|{"number":"20","net":"ECB.base.PCIE30_PORT0_REF_CLKP_R","x":-2.92499,"y":-2.99999}]}
      #|,
      #|{"id":"ECB.base.R378","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIN2_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIN2_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.C180","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIEx4","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C150","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D3N","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D3N_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R282","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_D1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D1_R","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D23","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC3V3_SD_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U8","value":"RCLAMP0524P","footprint":"USON_10","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXN1","x":-1,"y":0.4},
      #|{"number":"2","net":"ECB.base.TYPEC_SSTXP1","x":-0.50011,"y":0.4},
      #|{"number":"3","net":"ECB.base.GND","x":0,"y":0.4},
      #|{"number":"4","net":"ECB.base.TYPEC_SSRXP1","x":0.5001,"y":0.4},
      #|{"number":"5","net":"ECB.base.TYPEC_SSRXN1","x":1,"y":0.4},
      #|{"number":"6","net":"ECB.base.TYPEC_SSRXN1","x":0.99999,"y":-0.4},
      #|{"number":"7","net":"ECB.base.TYPEC_SSRXP1","x":0.5001,"y":-0.4},
      #|{"number":"8","net":"ECB.base.GND","x":-0.00001,"y":-0.4},
      #|{"number":"9","net":"ECB.base.TYPEC_SSTXP1","x":-0.5001,"y":-0.4},
      #|{"number":"10","net":"ECB.base.TYPEC_SSTXN1","x":-1,"y":-0.4}]}
      #|,
      #|{"id":"ECB.base.R284","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_DET","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C228","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.C237","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_RTC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C145","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D1P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D1P_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C122","value":"47uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.LOUT1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC122_2","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_48 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.U31","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.2},
      #|{"number":"2","net":"ECB.base.NetC224_2","x":0,"y":1.2},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.2},
      #|{"number":"4","net":"ECB.base.NetC225_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetR65_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC224_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.C108","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA1V8_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R326","value":"300K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC289_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.EARPHONE_CTL","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.H2","value":"HX PZ2.0-2x4P WT","footprint":"HDR-SMD_HX-PZ2.0-2X4P-WT","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GPIO6_B1","x":-2.99999,"y":1.60002},
      #|{"number":"2","net":"ECB.base.GPIO6_A4","x":-2.99999,"y":-1.60005},
      #|{"number":"3","net":"ECB.base.NetH2_3","x":-0.99999,"y":1.60002},
      #|{"number":"4","net":"ECB.base.NetH2_4","x":-0.99999,"y":-1.60005},
      #|{"number":"5","net":"ECB.base.NetH2_5","x":1,"y":1.60002},
      #|{"number":"6","net":"ECB.base.NetH2_6","x":1,"y":-1.60005},
      #|{"number":"7","net":"ECB.base.NetH2_7","x":3,"y":1.60002},
      #|{"number":"8","net":"ECB.base.NetH2_8","x":3,"y":-1.60005}]}
      #|,
      #|{"id":"ECB.base.C59","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Y5","value":"32.768KHz","footprint":"3215","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC240_1","x":-1.00076,"y":0},
      #|{"number":"2","net":"ECB.base.NetC241_1","x":1.00076,"y":0}]}
      #|,
      #|{"id":"ECB.base.R328","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ20_B17","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C238","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.BAT_RTC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R210","value":"0R","footprint":"R0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC301_1","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.speaker1+","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.C299","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetC299_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C129","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2EKEY_3V3","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.H1","value":"HX PZ2.0-2x4P WT","footprint":"HDR-SMD_HX-PZ2.0-2X4P-WT","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GPIO6_A5","x":-2.99999,"y":1.60002},
      #|{"number":"2","net":"ECB.base.GPIO6_B2","x":-2.99999,"y":-1.60005},
      #|{"number":"3","net":"ECB.base.GPIO6_A6","x":-0.99999,"y":1.60002},
      #|{"number":"4","net":"ECB.base.GPIO6_B3","x":-0.99999,"y":-1.60005},
      #|{"number":"5","net":"ECB.base.GPIO6_A7","x":1,"y":1.60002},
      #|{"number":"6","net":"ECB.base.GPIO6_B6","x":1,"y":-1.60005},
      #|{"number":"7","net":"ECB.base.GPIO6_B0","x":3,"y":1.60002},
      #|{"number":"8","net":"ECB.base.GPIO6_B7","x":3,"y":-1.60005}]}
      #|,
      #|{"id":"ECB.base.R113","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC111_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA3V3_CODEC","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R377","value":"0R","footprint":"R0201","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.MDIP2_PHY1","x":-0.27508,"y":0},
      #|{"number":"2","net":"ECB.base.MDIP2_PHY1_RJ45","x":0.27508,"y":0}]}
      #|,
      #|{"id":"ECB.base.C140","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_SBDN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_eARC-","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C158","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_49 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C210","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC210_1","x":-1.59994,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59995,"y":0}]}
      #|,
      #|{"id":"ECB.base.C110","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA3V3_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C118","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC118_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R111","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetH2_6","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C5_SCL_M3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.MR6","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.MR5","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R213","value":"0R","footprint":"R0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC310_1","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.speaker2-","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.R194","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetH2_8","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C5_SDA_M3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J17","value":"HDMI-001C","footprint":"HDMI-SMD","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-10.0742,"y":2.00009},
      #|{"number":"","net":"","x":3.17571,"y":-1.5},
      #|{"number":"1","net":"ECB.base.HDMI_TX1_D2P_PORT","x":1.27579,"y":-0.5},
      #|{"number":"2","net":"ECB.base.GND","x":0.70711,"y":0.5},
      #|{"number":"3","net":"ECB.base.HDMI_TX1_D2N_PORT","x":0.1208,"y":-0.5},
      #|{"number":"4","net":"ECB.base.HDMI_TX1_D1P_PORT","x":-0.4492,"y":0.5},
      #|{"number":"5","net":"ECB.base.GND","x":-1.03411,"y":-0.5},
      #|{"number":"6","net":"ECB.base.HDMI_TX1_D1N_PORT","x":-1.6051,"y":0.5},
      #|{"number":"7","net":"ECB.base.HDMI_TX1_D0P_PORT","x":-2.1891,"y":-0.5},
      #|{"number":"8","net":"ECB.base.GND","x":-2.76111,"y":0.5},
      #|{"number":"9","net":"ECB.base.HDMI_TX1_D0N_PORT","x":-3.34399,"y":-0.5},
      #|{"number":"10","net":"ECB.base.HDMI_TX1_D3P_PORT","x":-3.91701,"y":0.5},
      #|{"number":"11","net":"ECB.base.GND","x":-4.4992,"y":-0.5},
      #|{"number":"12","net":"ECB.base.HDMI_TX1_D3N_PORT","x":-5.07299,"y":0.5},
      #|{"number":"13","net":"ECB.base.HDMI_TX1_CEC_PORT","x":-5.65409,"y":-0.5},
      #|{"number":"14","net":"ECB.base.HDMI1_eARC+","x":-6.22889,"y":0.5},
      #|{"number":"15","net":"ECB.base.HDMI_TX1_SCL_PORT","x":-6.80931,"y":-0.5},
      #|{"number":"16","net":"ECB.base.HDMI_TX1_SDA_PORT","x":-7.3851,"y":0.5},
      #|{"number":"17","net":"ECB.base.GND","x":-7.96399,"y":-0.5},
      #|{"number":"18","net":"ECB.base.HDMI1_5V","x":-8.54111,"y":0.5},
      #|{"number":"19","net":"ECB.base.HDMI1_eARC-","x":-9.1189,"y":-0.5},
      #|{"number":"G1","net":"ECB.base.NetJ17_G1","x":-10.0742,"y":-3.25011},
      #|{"number":"G2","net":"ECB.base.NetJ17_G1","x":-0.57409,"y":-3.25011},
      #|{"number":"G3","net":"ECB.base.NetJ17_G1","x":-6.9742,"y":3.25},
      #|{"number":"G4","net":"ECB.base.NetJ17_G1","x":2.02611,"y":3.25}]}
      #|,
      #|{"id":"ECB.base.C121","value":"NC","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HP_BUTTON_DET","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R196","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetH3_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.UART7_TX_M2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R51","value":"22R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXD0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD0_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q35","value":"SS8050","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ35_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetLED2_2","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.C144","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D2N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D2N_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R216","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_REF_CLKP_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_REF_CLKP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C83","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXN2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSTX2N","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_50 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R211","value":"0R","footprint":"R0805","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC300_1","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.speaker1-","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.U3","value":"RTL8211F","footprint":"qfp_40p_r","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.MDIP0_PHY1","x":-2.5001,"y":-1.8001},
      #|{"number":"2","net":"ECB.base.MDIN0_PHY1","x":-2.5001,"y":-1.4},
      #|{"number":"3","net":"ECB.base.1V05_AVDD_PHY1","x":-2.5001,"y":-1},
      #|{"number":"4","net":"ECB.base.MDIP1_PHY1","x":-2.5001,"y":-0.5999},
      #|{"number":"5","net":"ECB.base.MDIN1_PHY1","x":-2.5001,"y":-0.1999},
      #|{"number":"6","net":"ECB.base.MDIP2_PHY1","x":-2.5001,"y":0.19989},
      #|{"number":"7","net":"ECB.base.MDIN2_PHY1","x":-2.5001,"y":0.59989},
      #|{"number":"8","net":"ECB.base.1V05_AVDD_PHY1","x":-2.5001,"y":0.99999},
      #|{"number":"9","net":"ECB.base.MDIP3_PHY1","x":-2.5001,"y":1.39999},
      #|{"number":"10","net":"ECB.base.MDIN3_PHY1","x":-2.5001,"y":1.80009},
      #|{"number":"11","net":"ECB.base.3V3_AVDD_PHY1","x":-1.8001,"y":2.50009},
      #|{"number":"12","net":"ECB.base.NetC58_1","x":-1.4,"y":2.50009},
      #|{"number":"13","net":"ECB.base.GMAC0_MDC","x":-1,"y":2.50009},
      #|{"number":"14","net":"ECB.base.GMAC0_MDIO","x":-0.5999,"y":2.50009},
      #|{"number":"15","net":"ECB.base.GMAC0_TXD3","x":-0.1999,"y":2.50009},
      #|{"number":"16","net":"ECB.base.GMAC0_TXD2","x":0.1999,"y":2.50009},
      #|{"number":"17","net":"ECB.base.GMAC0_TXD1","x":0.5999,"y":2.50009},
      #|{"number":"18","net":"ECB.base.GMAC0_TXD0","x":1,"y":2.50009},
      #|{"number":"19","net":"ECB.base.GMAC0_TXEN","x":1.4,"y":2.50009},
      #|{"number":"20","net":"ECB.base.GMAC0_TXCLK","x":1.8001,"y":2.50009},
      #|{"number":"21","net":"ECB.base.1V05_DVDD_PHY1","x":2.5001,"y":1.80009},
      #|{"number":"22","net":"ECB.base.GMAC0_RXD3_R","x":2.5001,"y":1.39999},
      #|{"number":"23","net":"ECB.base.GMAC0_RXD2_R","x":2.5001,"y":0.99999},
      #|{"number":"24","net":"ECB.base.GMAC0_RXD1_R","x":2.5001,"y":0.59989},
      #|{"number":"25","net":"ECB.base.GMAC0_RXD0_R","x":2.5001,"y":0.19989},
      #|{"number":"26","net":"ECB.base.GMAC0_RXDV_CRS_R","x":2.5001,"y":-0.1999},
      #|{"number":"27","net":"ECB.base.GMAC0_RXCLK_R","x":2.5001,"y":-0.5999},
      #|{"number":"28","net":"ECB.base.1V8_DVDD_PHY1","x":2.5001,"y":-1},
      #|{"number":"29","net":"ECB.base.3V3_DVDD_PHY1","x":2.5001,"y":-1.4},
      #|{"number":"30","net":"ECB.base.NetL7_1","x":2.5001,"y":-1.8001},
      #|{"number":"31","net":"ECB.base.NetR63_2","x":1.8001,"y":-2.5001},
      #|{"number":"32","net":"ECB.base.NetR74_1","x":1.4,"y":-2.5001},
      #|{"number":"33","net":"ECB.base.PHY1_LED1","x":1,"y":-2.5001},
      #|{"number":"34","net":"ECB.base.PHY1_LED2","x":0.5999,"y":-2.5001},
      #|{"number":"35","net":"ECB.base.GMAC0_MCLKINOUT_R","x":0.1999,"y":-2.5001},
      #|{"number":"36","net":"ECB.base.NetC55_1","x":-0.1999,"y":-2.5001},
      #|{"number":"37","net":"ECB.base.NetR386_1","x":-0.5999,"y":-2.5001},
      #|{"number":"38","net":"ECB.base.1V05_AVDD_PHY1","x":-1,"y":-2.5001},
      #|{"number":"39","net":"ECB.base.NetR53_1","x":-1.4,"y":-2.5001},
      #|{"number":"40","net":"ECB.base.3V3_AVDD_PHY1","x":-1.8001,"y":-2.5001},
      #|{"number":"41","net":"ECB.base.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.L27","value":"1K 100MHz","footprint":"L0603","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetL27_1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC300_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R20","value":"NC","footprint":"R0402_L","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SARADC_IN2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.base.CORE_VCCA_1V8_S0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.base.R217","value":"33R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_REF_CLKN_R","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_REF_CLKN","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C109","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA3V3_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C134","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D1N","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D1N_PORT","x":0.49986,"y":0}]}
      #|,
      #|{"id":"ECB.base.C289","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC289_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R116","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC116_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HP_BUTTON_DET","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C107","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC106_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.J12","value":"A1501WV-2P","footprint":"zh1p5mm_th_2p","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.NetD15_1","x":-0.75009,"y":-0.65011},
      #|{"number":"2","net":"ECB.base.GND","x":0.75009,"y":-0.65011}]}
      #|,
      #|{"id":"ECB.base.U35","value":"BM8563EMA","footprint":"msop-8","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC240_1","x":-0.97501,"y":2.2},
      #|{"number":"2","net":"ECB.base.NetC241_1","x":-0.32499,"y":2.2},
      #|{"number":"3","net":"ECB.base.RTC_INT","x":0.32499,"y":2.19999},
      #|{"number":"4","net":"ECB.base.GND","x":0.975,"y":2.2},
      #|{"number":"5","net":"ECB.base.I2C0_SDA_M2","x":0.975,"y":-2.2},
      #|{"number":"6","net":"ECB.base.I2C0_SCL_M2","x":0.32499,"y":-2.2},
      #|{"number":"7","net":"ECB.base.NetR276_2","x":-0.32499,"y":-2.2},
      #|{"number":"8","net":"ECB.base.VCC_RTC","x":-0.97501,"y":-2.2}]}
      #|,
      #|{"id":"ECB.base.R23","value":"NC","footprint":"R0402_L","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.base.SARADC_IN3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.base.C312","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC312_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.BTB_2","value":"Component_1","footprint":"F_100PIN","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.GND","x":-2,"y":12.25},
      #|{"number":"2","net":"ECB.base.GND","x":-2,"y":11.75},
      #|{"number":"3","net":"ECB.base.GND","x":-2,"y":11.25},
      #|{"number":"4","net":"ECB.base.GND","x":-2,"y":10.75},
      #|{"number":"5","net":"ECB.base.GND","x":-2,"y":10.25},
      #|{"number":"6","net":"ECB.base.GND","x":-2,"y":9.75},
      #|{"number":"7","net":"ECB.base.MIPI_DPHY0_RX_D3P","x":-1.99999,"y":9.25},
      #|{"number":"8","net":"ECB.base.MIPI_DPHY0_RX_D3N","x":-2,"y":8.75},
      #|{"number":"9","net":"ECB.base.MIPI_DPHY0_RX_D2P","x":-2,"y":8.25},
      #|{"number":"10","net":"ECB.base.MIPI_DPHY0_RX_D2N","x":-1.99999,"y":7.75},
      #|{"number":"11","net":"ECB.base.GND","x":-1.99999,"y":7.25},
      #|{"number":"12","net":"ECB.base.MIPI_DPHY0_RX_CLKP","x":-1.99999,"y":6.75},
      #|{"number":"13","net":"ECB.base.MIPI_DPHY0_RX_CLKN","x":-2,"y":6.24999},
      #|{"number":"14","net":"ECB.base.GND","x":-2,"y":5.75},
      #|{"number":"15","net":"ECB.base.MIPI_DPHY0_RX_D1N","x":-2,"y":5.25},
      #|{"number":"16","net":"ECB.base.MIPI_DPHY0_RX_D1P","x":-2,"y":4.75},
      #|{"number":"17","net":"ECB.base.MIPI_DPHY0_RX_D0N","x":-2,"y":4.25},
      #|{"number":"18","net":"ECB.base.MIPI_DPHY0_RX_D0P","x":-2,"y":3.74999},
      #|{"number":"19","net":"ECB.base.GND","x":-2,"y":3.25},
      #|{"number":"20","net":"ECB.base.MIPI_DPHY0_TX_D3N","x":-2,"y":2.75},
      #|{"number":"21","net":"ECB.base.MIPI_DPHY0_TX_D3P","x":-2,"y":2.25},
      #|{"number":"22","net":"ECB.base.MIPI_DPHY0_TX_D2N","x":-2,"y":1.75},
      #|{"number":"23","net":"ECB.base.MIPI_DPHY0_TX_D2P","x":-2,"y":1.25},
      #|{"number":"24","net":"ECB.base.GND","x":-2,"y":0.75},
      #|{"number":"25","net":"ECB.base.MIPI_DPHY0_TX_CLKN","x":-2,"y":0.25},
      #|{"number":"26","net":"ECB.base.MIPI_DPHY0_TX_CLKP","x":-2,"y":-0.25},
      #|{"number":"27","net":"ECB.base.GND","x":-2,"y":-0.75},
      #|{"number":"28","net":"ECB.base.MIPI_DPHY0_TX_D1N","x":-2,"y":-1.25},
      #|{"number":"29","net":"ECB.base.MIPI_DPHY0_TX_D1P","x":-2,"y":-1.75},
      #|{"number":"30","net":"ECB.base.MIPI_DPHY0_TX_D0N","x":-2,"y":-2.25001},
      #|{"number":"31","net":"ECB.base.MIPI_DPHY0_TX_D0P","x":-1.99999,"y":-2.75},
      #|{"number":"32","net":"ECB.base.GND","x":-1.99999,"y":-3.25},
      #|{"number":"33","net":"","x":-1.99999,"y":-3.75},
      #|{"number":"34","net":"","x":-1.99999,"y":-4.25},
      #|{"number":"35","net":"","x":-2,"y":-4.75},
      #|{"number":"36","net":"","x":-2,"y":-5.25},
      #|{"number":"37","net":"ECB.base.GND","x":-2,"y":-5.75},
      #|{"number":"38","net":"","x":-2,"y":-6.25},
      #|{"number":"39","net":"","x":-2,"y":-6.75001},
      #|{"number":"40","net":"ECB.base.GND","x":-2,"y":-7.25001},
      #|{"number":"41","net":"","x":-2,"y":-7.75},
      #|{"number":"42","net":"","x":-2,"y":-8.25},
      #|{"number":"43","net":"","x":-2,"y":-8.75},
      #|{"number":"44","net":"","x":-2,"y":-9.25},
      #|{"number":"45","net":"ECB.base.GND","x":-2,"y":-9.75},
      #|{"number":"46","net":"ECB.base.TYPEC0_SSTX2P","x":-2,"y":-10.25},
      #|{"number":"47","net":"ECB.base.TYPEC0_SSTX2N","x":-2,"y":-10.75},
      #|{"number":"48","net":"ECB.base.TYPEC0_SSRX2N","x":-2,"y":-11.25},
      #|{"number":"49","net":"ECB.base.TYPEC0_SSRX2P","x":-2,"y":-11.75},
      #|{"number":"50","net":"ECB.base.GND","x":-2,"y":-12.25},
      #|{"number":"51","net":"ECB.base.GND","x":2,"y":-12.25},
      #|{"number":"52","net":"","x":2,"y":-11.75},
      #|{"number":"53","net":"","x":2,"y":-11.25},
      #|{"number":"54","net":"","x":2,"y":-10.75},
      #|{"number":"55","net":"","x":2,"y":-10.25},
      #|{"number":"56","net":"","x":2,"y":-9.75},
      #|{"number":"57","net":"","x":2,"y":-9.25},
      #|{"number":"58","net":"","x":2,"y":-8.75},
      #|{"number":"59","net":"","x":2,"y":-8.25},
      #|{"number":"60","net":"","x":2,"y":-7.75},
      #|{"number":"61","net":"","x":2,"y":-7.25},
      #|{"number":"62","net":"","x":2,"y":-6.75},
      #|{"number":"63","net":"","x":2,"y":-6.25},
      #|{"number":"64","net":"","x":2,"y":-5.75},
      #|{"number":"65","net":"ECB.base.GPIO4_B1","x":2,"y":-5.25},
      #|{"number":"66","net":"ECB.base.HDMI_TX0_CEC_M0","x":2,"y":-4.75},
      #|{"number":"67","net":"","x":2,"y":-4.25},
      #|{"number":"68","net":"ECB.base.GND","x":2,"y":-3.75},
      #|{"number":"69","net":"","x":2,"y":-3.25001},
      #|{"number":"70","net":"","x":2,"y":-2.75},
      #|{"number":"71","net":"ECB.base.GND","x":2,"y":-2.25},
      #|{"number":"72","net":"ECB.base.PCIE30X4_CLKREQN_M1","x":2,"y":-1.75},
      #|{"number":"73","net":"ECB.base.PCIE30X2_CLKREQN_M1","x":2,"y":-1.25},
      #|{"number":"74","net":"ECB.base.PCIE30X2_WAKEN_M1","x":2,"y":-0.75},
      #|{"number":"75","net":"ECB.base.PCIE30X2_PERSTN_M1","x":2,"y":-0.25},
      #|{"number":"76","net":"","x":2,"y":0.25},
      #|{"number":"77","net":"ECB.base.PCIE30X4_PERSTN_M1","x":2,"y":0.75},
      #|{"number":"78","net":"","x":2,"y":1.25},
      #|{"number":"79","net":"ECB.base.HDMI_TX0_SCL_M0","x":2,"y":1.75},
      #|{"number":"80","net":"","x":2,"y":2.25},
      #|{"number":"81","net":"ECB.base.GPIO4_A3","x":2,"y":2.75},
      #|{"number":"82","net":"","x":2,"y":3.25},
      #|{"number":"83","net":"","x":2,"y":3.75},
      #|{"number":"84","net":"ECB.base.PCIE30X4_WAKEN_M1","x":2,"y":4.25},
      #|{"number":"85","net":"","x":2,"y":4.75},
      #|{"number":"86","net":"","x":2,"y":5.25},
      #|{"number":"87","net":"","x":2,"y":5.75},
      #|{"number":"88","net":"ECB.base.HDMI_TX0_SDA_M0","x":2,"y":6.25},
      #|{"number":"89","net":"ECB.base.GPIO3_A6","x":2,"y":6.75},
      #|{"number":"90","net":"","x":2,"y":7.25},
      #|{"number":"91","net":"","x":2,"y":7.75},
      #|{"number":"92","net":"ECB.base.GND","x":2,"y":8.25},
      #|{"number":"93","net":"ECB.base.GND","x":2,"y":8.75},
      #|{"number":"94","net":"ECB.base.GND","x":2,"y":9.25},
      #|{"number":"95","net":"ECB.base.GND","x":2,"y":9.75},
      #|{"number":"96","net":"ECB.base.GND","x":2,"y":10.25},
      #|{"number":"97","net":"ECB.base.GND","x":2,"y":10.75},
      #|{"number":"98","net":"ECB.base.GND","x":2,"y":11.25},
      #|{"number":"99","net":"ECB.base.GND","x":2,"y":11.75},
      #|{"number":"100","net":"ECB.base.GND","x":2,"y":12.25}]}
      #|,
      #|{"id":"ECB.base.R283","value":"100R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_DET","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_DET_R","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_51 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C80","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSTXN1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSTX1N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R27","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C5_SCL_M3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R139","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR139_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q4","value":"WNM2016-3/TR","footprint":"SOT23","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC289_1","x":-0.9525,"y":1.1049},
      #|{"number":"2","net":"ECB.base.NetD80_2","x":0.9525,"y":1.1049},
      #|{"number":"3","net":"ECB.base.NetQ4_3","x":0,"y":-0.9271}]}
      #|,
      #|{"id":"ECB.base.C132","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D2N","x":-0.49986,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D2N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U32","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.19999},
      #|{"number":"2","net":"ECB.base.NetC14_2","x":0,"y":1.19999},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.19999},
      #|{"number":"4","net":"ECB.base.NetC232_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetC239_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC14_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.C161","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R119","value":"100K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC288_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C302","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC302_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R70","value":"NC","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC58_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D81","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC288_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U28","value":"ASP9135ZC-R","footprint":"SOT23_6","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.95001,"y":1.2},
      #|{"number":"2","net":"ECB.base.NetC179_2","x":0,"y":1.2},
      #|{"number":"3","net":"ECB.base.VCC_12V","x":0.95001,"y":1.2},
      #|{"number":"4","net":"ECB.base.NetC194_1","x":0.95001,"y":-1.2},
      #|{"number":"5","net":"ECB.base.NetR251_1","x":0,"y":-1.2},
      #|{"number":"6","net":"ECB.base.NetC179_1","x":-0.95001,"y":-1.2}]}
      #|,
      #|{"id":"ECB.base.J14","value":"FPC_0R5_30P_D","footprint":"FPC-30P-0P5","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_5V","x":-7.24974,"y":-2.73251},
      #|{"number":"2","net":"ECB.base.VDD_LCD0_5V","x":-6.74964,"y":-2.73251},
      #|{"number":"3","net":"ECB.base.VDD_LCD0_5V","x":-6.24975,"y":-2.73251},
      #|{"number":"4","net":"ECB.base.VDD_LCD0_3V3","x":-5.74964,"y":-2.73251},
      #|{"number":"5","net":"ECB.base.VDD_LCD0_3V3","x":-5.24975,"y":-2.73251},
      #|{"number":"6","net":"ECB.base.GND","x":-4.74965,"y":-2.73251},
      #|{"number":"7","net":"ECB.base.GND","x":-4.24975,"y":-2.73251},
      #|{"number":"8","net":"ECB.base.GND","x":-3.74965,"y":-2.73251},
      #|{"number":"9","net":"ECB.base.I2C2_SCL_M4","x":-3.24975,"y":-2.73251},
      #|{"number":"10","net":"ECB.base.I2C2_SDA_M4","x":-2.74965,"y":-2.73251},
      #|{"number":"11","net":"ECB.base.CTP0_INT","x":-2.24975,"y":-2.73251},
      #|{"number":"12","net":"ECB.base.CTP0_RST","x":-1.74965,"y":-2.73251},
      #|{"number":"13","net":"ECB.base.GPIO1_A2","x":-1.24976,"y":-2.73251},
      #|{"number":"14","net":"","x":-0.74965,"y":-2.73251},
      #|{"number":"15","net":"ECB.base.LCD0_RST","x":-0.24976,"y":-2.73251},
      #|{"number":"16","net":"ECB.base.GND","x":0.25034,"y":-2.73251},
      #|{"number":"17","net":"ECB.base.MIPI_DPHY0_TX_D2P","x":0.75024,"y":-2.73251},
      #|{"number":"18","net":"ECB.base.MIPI_DPHY0_TX_D2N","x":1.25034,"y":-2.73251},
      #|{"number":"19","net":"ECB.base.GND","x":1.75026,"y":-2.73251},
      #|{"number":"20","net":"ECB.base.MIPI_DPHY0_TX_D1P","x":2.25036,"y":-2.73251},
      #|{"number":"21","net":"ECB.base.MIPI_DPHY0_TX_D1N","x":2.75026,"y":-2.73251},
      #|{"number":"22","net":"ECB.base.GND","x":3.25036,"y":-2.73251},
      #|{"number":"23","net":"ECB.base.MIPI_DPHY0_TX_CLKP","x":3.75026,"y":-2.73251},
      #|{"number":"24","net":"ECB.base.MIPI_DPHY0_TX_CLKN","x":4.25036,"y":-2.73251},
      #|{"number":"25","net":"ECB.base.GND","x":4.75026,"y":-2.73251},
      #|{"number":"26","net":"ECB.base.MIPI_DPHY0_TX_D0P","x":5.25036,"y":-2.73251},
      #|{"number":"27","net":"ECB.base.MIPI_DPHY0_TX_D0N","x":5.75026,"y":-2.73251},
      #|{"number":"28","net":"ECB.base.GND","x":6.25036,"y":-2.73251},
      #|{"number":"29","net":"ECB.base.MIPI_DPHY0_TX_D3P","x":6.75015,"y":-2.73251},
      #|{"number":"30","net":"ECB.base.MIPI_DPHY0_TX_D3N","x":7.25035,"y":-2.73251},
      #|{"number":"31","net":"ECB.base.GND","x":9.40016,"y":-0.03249},
      #|{"number":"32","net":"ECB.base.GND","x":-9.39985,"y":-0.03249}]}
      #|,
      #|{"id":"ECB.base.C279","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.LOUT2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC279_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R124","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ4_3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetC287_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R346","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR345_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_52 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C294","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.P1","value":"MIC_POM","footprint":"MIC2-4R00-TM","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC126_1","x":-0.7,"y":0.55001},
      #|{"number":"2","net":"ECB.base.NetC126_2","x":0.7,"y":0.55001}]}
      #|,
      #|{"id":"ECB.base.R121","value":"10K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCCA1V8_CODEC","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetR121_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C119","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC119_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U4","value":"XL9535","footprint":"TSSOP24-0R65-7R80X4R40","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"","x":-2.95001,"y":-3.575},
      #|{"number":"2","net":"ECB.base.GND","x":-2.95001,"y":-2.92499},
      #|{"number":"3","net":"ECB.base.GND","x":-2.95001,"y":-2.275},
      #|{"number":"4","net":"ECB.base.CAM0_PWDN","x":-2.95001,"y":-1.62499},
      #|{"number":"5","net":"ECB.base.CAM0_nRST","x":-2.95001,"y":-0.97501},
      #|{"number":"6","net":"ECB.base.NetR38_1","x":-2.95001,"y":-0.32499},
      #|{"number":"7","net":"ECB.base.NetR39_1","x":-2.95001,"y":0.32499},
      #|{"number":"8","net":"ECB.base.GPIO6_A4","x":-2.95001,"y":0.975},
      #|{"number":"9","net":"ECB.base.GPIO6_A5","x":-2.95001,"y":1.62499},
      #|{"number":"10","net":"ECB.base.GPIO6_A6","x":-2.95001,"y":2.275},
      #|{"number":"11","net":"ECB.base.GPIO6_A7","x":-2.95001,"y":2.92499},
      #|{"number":"12","net":"ECB.base.GND","x":-2.95001,"y":3.575},
      #|{"number":"13","net":"ECB.base.GPIO6_B0","x":2.95001,"y":3.575},
      #|{"number":"14","net":"ECB.base.GPIO6_B1","x":2.95001,"y":2.92499},
      #|{"number":"15","net":"ECB.base.GPIO6_B2","x":2.95001,"y":2.275},
      #|{"number":"16","net":"ECB.base.GPIO6_B3","x":2.95001,"y":1.62499},
      #|{"number":"17","net":"ECB.base.CTP0_RST","x":2.95001,"y":0.975},
      #|{"number":"18","net":"ECB.base.LCD0_RST","x":2.95001,"y":0.32499},
      #|{"number":"19","net":"ECB.base.GPIO6_B6","x":2.95001,"y":-0.32499},
      #|{"number":"20","net":"ECB.base.GPIO6_B7","x":2.95001,"y":-0.97501},
      #|{"number":"21","net":"ECB.base.NetR43_2","x":2.95001,"y":-1.62499},
      #|{"number":"22","net":"ECB.base.I2C0_SCL_M2","x":2.95001,"y":-2.275},
      #|{"number":"23","net":"ECB.base.I2C0_SDA_M2","x":2.95001,"y":-2.92499},
      #|{"number":"24","net":"ECB.base.CORE_VCC_3V3_S3","x":2.95001,"y":-3.575}]}
      #|,
      #|{"id":"ECB.base.C288","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC288_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C151","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_SBDP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_eARC+","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J24","value":"TF_Card","footprint":"TFCARD","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-4.94995,"y":5.2468},
      #|{"number":"","net":"","x":3.05003,"y":5.2468},
      #|{"number":"1","net":"ECB.base.SDMMC_D2_R","x":2.24994,"y":-5.25331},
      #|{"number":"2","net":"ECB.base.SDMMC_D3_R","x":1.14984,"y":-5.25331},
      #|{"number":"3","net":"ECB.base.SDMMC_CMD_R","x":0.05004,"y":-5.25331},
      #|{"number":"4","net":"ECB.base.VCC3V3_SD_S3","x":-1.05006,"y":-5.25331},
      #|{"number":"5","net":"ECB.base.SDMMC_CLK_R","x":-2.15016,"y":-5.25331},
      #|{"number":"6","net":"ECB.base.GND","x":-3.24995,"y":-5.25331},
      #|{"number":"7","net":"ECB.base.SDMMC_D0_R","x":-4.34995,"y":-5.25331},
      #|{"number":"8","net":"ECB.base.SDMMC_D1_R","x":-5.45005,"y":-5.2533},
      #|{"number":"9","net":"ECB.base.SDMMC_DET_R","x":-6.55015,"y":-5.2533},
      #|{"number":"10","net":"ECB.base.GND","x":-7.75005,"y":-4.7532},
      #|{"number":"11","net":"ECB.base.GND","x":-7.75005,"y":4.8468},
      #|{"number":"12","net":"ECB.base.GND","x":7.75005,"y":4.8468},
      #|{"number":"13","net":"ECB.base.GND","x":6.84985,"y":-4.75321}]}
      #|,
      #|{"id":"ECB.base.R91","value":"0R","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SSRXN2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SSRX2N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R28","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C5_SDA_M3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C211","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Top","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC210_1","x":-1.59994,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59995,"y":0}]}
      #|,
      #|{"id":"ECB.base.R186","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D1N_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ21_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C85","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SBU2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C32","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R158","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ8_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D86","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_RXN_R","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_53 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R143","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB20_HOST1_DM","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.USB20_HOST1_DM_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R65","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR65_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.L12","value":"100R 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetJ8_1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R125","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCCA3V3_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC125_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C68","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C26","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC26_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U46","value":"NS4110B","footprint":"SOP-8-EP-2R5X3R4","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetR351_2","x":-1.905,"y":-2.59999},
      #|{"number":"2","net":"ECB.base.NetC312_1","x":-0.635,"y":-2.59999},
      #|{"number":"3","net":"ECB.base.NetR350_2","x":0.635,"y":-2.59999},
      #|{"number":"4","net":"ECB.base.NetR349_2","x":1.905,"y":-2.59999},
      #|{"number":"5","net":"ECB.base.NetL28_1","x":1.905,"y":2.6},
      #|{"number":"6","net":"ECB.base.NetC303_1","x":0.635,"y":2.6},
      #|{"number":"7","net":"ECB.base.GND","x":-0.635,"y":2.6},
      #|{"number":"8","net":"ECB.base.NetL29_1","x":-1.905,"y":2.6},
      #|{"number":"9","net":"ECB.base.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R234","value":"470R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR234_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R72","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PHY1_LED1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.MR4","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.C29","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_CAM0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R74","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR74_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.3V3_DVDD_PHY1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U7","value":"LPW5209AB5F","footprint":"SOT23-5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB30_OTG","x":-0.95001,"y":-1.25001},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":-1.25001},
      #|{"number":"3","net":"ECB.base.NetR99_1","x":0.95001,"y":-1.25001},
      #|{"number":"4","net":"ECB.base.NetC89_1","x":0.95001,"y":1.25001},
      #|{"number":"5","net":"ECB.base.VCC5V0_USB_S0","x":-0.95001,"y":1.25001}]}
      #|,
      #|{"id":"ECB.base.C61","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C305","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC303_1","x":-1.59994,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59995,"y":0}]}
      #|,
      #|{"id":"ECB.base.C232","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC232_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_54 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R349","value":"20K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC308_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR349_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C175","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_TX1N","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_TX1N_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C178","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_TX0P","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_TX0P_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D26","value":"1N5819W","footprint":"SOD-123","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.HDMI0_5V","x":1.7,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_5V0_S0","x":-1.69999,"y":0}]}
      #|,
      #|{"id":"ECB.base.C124","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCCA3V3_CODEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R175","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SDA_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C55","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC55_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R137","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO4_B1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ20_B17","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C4","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC4_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R36","value":"115K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC225_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_5V0_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R71","value":"1M","footprint":"R0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC57_1","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.C229","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R95","value":"3.4K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR95_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C235","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R153","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC142_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C57","value":"1nF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC57_1","x":-0.89002,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.89002,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_55 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.U40","value":"LPW5209AB5F","footprint":"SOT23-5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_3V3","x":-0.95001,"y":-1.25001},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":-1.25001},
      #|{"number":"3","net":"ECB.base.NetR309_1","x":0.95001,"y":-1.25001},
      #|{"number":"4","net":"ECB.base.NetC259_1","x":0.95001,"y":1.25001},
      #|{"number":"5","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.95001,"y":1.25001}]}
      #|,
      #|{"id":"ECB.base.D9","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_DM","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R176","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI1_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SDA_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D20","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_CMD_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C31","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D33","value":"1N5819W","footprint":"SOD-123","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.HDMI1_5V","x":1.7,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_5V0_S0","x":-1.69999,"y":0}]}
      #|,
      #|{"id":"ECB.base.R84","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB30_RXP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_SSRX1P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C260","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R321","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ32_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R195","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.UART4_TX_M2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH3_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C304","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC303_1","x":-1.59995,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59994,"y":0}]}
      #|,
      #|{"id":"ECB.base.D50","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D0N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C257","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D38","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_CEC_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C74","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VBUS5V0_TYPEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C293","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_56 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R68","value":"120R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_MCLKINOUT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R151","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SCL_M0","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q23","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_CEC_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX1_CEC_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R182","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D3N_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ19_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C198","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC12V_PCIEx4","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R245","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_REF_CLKP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C81","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R324","value":"NC","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB20_HOST_PWR_EN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC284_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R275","value":"22R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.SDMMC_D2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D2_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D34","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_eARC-","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R170","value":"27K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_CEC_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U33","value":"74LVC1G125GW","footprint":"SOT-353","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.65801,"y":-0.89989},
      #|{"number":"2","net":"ECB.base.UART2_TX_M0_DEBUG","x":-0.008,"y":-0.8999},
      #|{"number":"3","net":"ECB.base.GND","x":0.64201,"y":-0.89989},
      #|{"number":"4","net":"ECB.base.UART2_TX","x":0.64201,"y":0.8999},
      #|{"number":"5","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.65801,"y":0.8999}]}
      #|,
      #|{"id":"ECB.base.L11","value":"100R 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetJ9_19","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C227","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D14","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D3P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C194","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC194_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC3V3_PCIEx4","x":0.49988,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_57 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.U34","value":"74LVC1G125GW","footprint":"SOT-353","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.65801,"y":-0.89989},
      #|{"number":"2","net":"ECB.base.UART2_RX","x":-0.008,"y":-0.89989},
      #|{"number":"3","net":"ECB.base.GND","x":0.64201,"y":-0.89989},
      #|{"number":"4","net":"ECB.base.UART2_RX_M0_DEBUG","x":0.64201,"y":0.8999},
      #|{"number":"5","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.65801,"y":0.8999}]}
      #|,
      #|{"id":"ECB.base.MR3","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.C125","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC125_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R30","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C7_SDA_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C76","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.USB30_TXP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_SSTX1P","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U11","value":"RCLAMP0524P","footprint":"USON_10","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.USB20_DP1","x":-1,"y":-0.4},
      #|{"number":"2","net":"ECB.base.USB20_DM1","x":-0.5001,"y":-0.4},
      #|{"number":"3","net":"ECB.base.GND","x":0,"y":-0.4},
      #|{"number":"4","net":"ECB.base.USB30_TXN","x":0.5001,"y":-0.4},
      #|{"number":"5","net":"ECB.base.USB30_TXP","x":1,"y":-0.4},
      #|{"number":"6","net":"ECB.base.USB30_TXP","x":1,"y":0.4},
      #|{"number":"7","net":"ECB.base.USB30_TXN","x":0.5001,"y":0.4},
      #|{"number":"8","net":"ECB.base.GND","x":0,"y":0.4},
      #|{"number":"9","net":"ECB.base.USB20_DM1","x":-0.5001,"y":0.4},
      #|{"number":"10","net":"ECB.base.USB20_DP1","x":-1,"y":0.4}]}
      #|,
      #|{"id":"ECB.base.C91","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB30_OTG","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R334","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_C6","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ35_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R128","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetLED2_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C90","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB30_OTG","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U6","value":"LPW5209AB5F","footprint":"SOT23-5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VBUS5V0_TYPEC","x":-0.95001,"y":-1.25001},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":-1.25001},
      #|{"number":"3","net":"ECB.base.NetR95_1","x":0.95001,"y":-1.25001},
      #|{"number":"4","net":"ECB.base.NetC86_1","x":0.95001,"y":1.25001},
      #|{"number":"5","net":"ECB.base.VCC5V0_USB_S0","x":-0.95001,"y":1.25001}]}
      #|,
      #|{"id":"ECB.base.R179","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ17_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R39","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR39_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.USB20_HOST_PWR_EN","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R69","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC58_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D85","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_RXP_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J42","value":"PH-2A","footprint":"PH-1x2-2P0_l","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.NetC301_1","x":-1,"y":-0.6},
      #|{"number":"2","net":"ECB.base.NetC300_1","x":1,"y":-0.6}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_58 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C73","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C172","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R235","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC166_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q15","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SCL_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX1_SCL_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R285","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC3V3_SD_S3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C17","value":"10uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.D87","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_TXN_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R147","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.M2EKEY_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ13_55","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R320","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_D3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ32_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R94","value":"100K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO1_B1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R318","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR317_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO1_D3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C252","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_1_TXN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE20_1_TXN_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C224","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC224_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC224_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D25","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":-0.00001},
      #|{"number":"2","net":"ECB.base.UART2_D-","x":0.49987,"y":-0.00001}]}
      #|,
      #|{"id":"ECB.base.C167","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC166_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R185","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D2P_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ20_3","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_59 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R274","value":"30K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC232_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L28","value":"1K 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetL28_1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC311_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C153","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI1_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C156","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC156_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC156_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R110","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.I2C8_SCL_M2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH2_5","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R224","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PDn","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C163","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C262","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC259_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":-0.00001}]}
      #|,
      #|{"id":"ECB.base.C231","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q20","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ19_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ20_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.C71","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R11","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetLED1_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D88","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_TXP_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C169","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R165","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D1N_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ12_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R348","value":"NC","footprint":"R0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC303_1","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_60 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C53","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_PHY1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R250","value":"30K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC194_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R127","value":"0R","footprint":"R0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ1_2","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.R231","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.M2PCIE_REF_CLKN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R29","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C7_SCL_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R126","value":"1.1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC125_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC126_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D69","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D0P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C181","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C168","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C22","value":"47uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.R236","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ19_10","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C307","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC303_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R142","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB20_HOST1_DP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.USB20_HOST1_DP_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q12","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ10_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ12_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R33","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC89_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L14","value":"100R 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.CORE_VCCA_1V8_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA1V8_CODEC","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_61 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.Q8","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ8_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX0_HPD_M0","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.D15","value":"1N4148W","footprint":"SOD-123","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetD15_1","x":1.7,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":-1.7,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q11","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ10_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ11_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R93","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO4_A3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC86_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R191","value":"27K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_CEC_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R184","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D2N_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ20_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.SW3","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.base.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.base.NetC15_1","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.base.C78","value":"220pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_CC1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C236","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C282","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.SATA_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L29","value":"1K 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetL29_1","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC310_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R233","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR233_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R244","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_REF_CLKN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C3","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R197","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.UART4_RX_M2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH3_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R335","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ35_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_62 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R37","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VDD_CAM0_5V","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C28","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC28_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R309","value":"3.4K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR309_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C174","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":-0.00001},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R290","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR290_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.UART2_TX","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R73","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PHY1_LED2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.3V3_DVDD_PHY1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C30","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_CAM0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D5","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D3N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C72","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R154","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SDA_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q9","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ9_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ8_1","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.L1","value":"100R 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.NetJ5_1","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.base.R130","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC126_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC2P","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R187","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D1P_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ21_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C256","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D49","value":"1N5819W","footprint":"SOD-123","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetD49_1","x":1.69999,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":-1.7,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_63 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R220","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_REF_CLKP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C10","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_SD_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C164","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC164_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D35","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SDA_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C183","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q22","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ19_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ22_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R273","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC239_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.CORE_VCC_1V8_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R271","value":"20K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC225_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C284","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC284_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C179","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC179_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC179_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R99","value":"3.4K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR99_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C141","value":"1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.HDMI0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D67","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D3P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C166","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC166_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R144","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ13_52","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30X1_0_PERSTN_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L4","value":"NC","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA1V8_CODEC","x":0.8001,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_64 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R164","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D2P_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ11_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R58","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXD2","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R219","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_REF_CLKN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R31","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C8_SCL_M2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C56","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC56_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U10","value":"RCLAMP0524P","footprint":"USON_10","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.USB30_RXP","x":-1,"y":-0.4},
      #|{"number":"2","net":"ECB.base.USB30_RXN","x":-0.5001,"y":-0.4},
      #|{"number":"3","net":"ECB.base.GND","x":0,"y":-0.4},
      #|{"number":"4","net":"ECB.base.USB30_DP","x":0.5001,"y":-0.4},
      #|{"number":"5","net":"ECB.base.USB30_DM","x":1,"y":-0.4},
      #|{"number":"6","net":"ECB.base.USB30_DM","x":1,"y":0.4},
      #|{"number":"7","net":"ECB.base.USB30_DP","x":0.5001,"y":0.4},
      #|{"number":"8","net":"ECB.base.GND","x":0,"y":0.4},
      #|{"number":"9","net":"ECB.base.USB30_RXN","x":-0.5001,"y":0.4},
      #|{"number":"10","net":"ECB.base.USB30_RXP","x":-1,"y":0.4}]}
      #|,
      #|{"id":"ECB.base.R75","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V05_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.1V05_PHY1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C69","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R248","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30X2_CLKREQN_M1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ20_B12","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D7","value":"RB521S-30","footprint":"SOD523","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GMAC0_RSTn","x":-0.71,"y":0},
      #|{"number":"2","net":"ECB.base.NetC58_1","x":0.71001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R237","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ19_38","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R79","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB30_DM","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_USB20_OTG_DM","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R163","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D2N_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ11_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R62","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_MDIO","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D11","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_CC2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C87","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VBUS5V0_TYPEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_65 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C311","value":"1nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC311_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R257","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ31_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R6","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR6_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R247","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30X2_WAKEN_M1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ20_B11","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D2","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC4_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q19","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ19_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ19_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.J19","value":"M2_NGFF_M_KEY","footprint":"M2_NGFF_M_KEY","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-10.00001,"y":-1.43751},
      #|{"number":"","net":"","x":10.00001,"y":-1.43751},
      #|{"number":"1","net":"ECB.base.GND","x":-9.24989,"y":3.7624},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":-9.00001,"y":-3.68742},
      #|{"number":"3","net":"ECB.base.GND","x":-8.75,"y":3.7624},
      #|{"number":"4","net":"ECB.base.M2PCIE_3V3","x":-8.50011,"y":-3.68742},
      #|{"number":"5","net":"","x":-8.24989,"y":3.7624},
      #|{"number":"6","net":"","x":-8,"y":-3.68742},
      #|{"number":"7","net":"","x":-7.75,"y":3.7624},
      #|{"number":"8","net":"","x":-7.50011,"y":-3.68742},
      #|{"number":"9","net":"ECB.base.GND","x":-7.2499,"y":3.7624},
      #|{"number":"10","net":"ECB.base.NetJ19_10","x":-7.00001,"y":-3.68742},
      #|{"number":"11","net":"","x":-6.75,"y":3.7624},
      #|{"number":"12","net":"ECB.base.M2PCIE_3V3","x":-6.50008,"y":-3.68742},
      #|{"number":"13","net":"","x":-6.24989,"y":3.7624},
      #|{"number":"14","net":"ECB.base.M2PCIE_3V3","x":-5.99999,"y":-3.68742},
      #|{"number":"15","net":"ECB.base.GND","x":-5.7501,"y":3.7624},
      #|{"number":"16","net":"ECB.base.M2PCIE_3V3","x":-5.50009,"y":-3.68742},
      #|{"number":"17","net":"","x":-5.2499,"y":3.7624},
      #|{"number":"18","net":"ECB.base.M2PCIE_3V3","x":-5,"y":-3.68742},
      #|{"number":"19","net":"","x":-4.7501,"y":3.7624},
      #|{"number":"20","net":"","x":-4.50009,"y":-3.68742},
      #|{"number":"21","net":"ECB.base.GND","x":-4.2499,"y":3.7624},
      #|{"number":"22","net":"","x":-3.99999,"y":-3.68742},
      #|{"number":"23","net":"","x":-3.75011,"y":3.7624},
      #|{"number":"24","net":"","x":-3.50009,"y":-3.68742},
      #|{"number":"25","net":"","x":-3.2499,"y":3.7624},
      #|{"number":"26","net":"","x":-2.99999,"y":-3.68742},
      #|{"number":"27","net":"ECB.base.GND","x":-2.75011,"y":3.7624},
      #|{"number":"28","net":"","x":-2.49989,"y":-3.68742},
      #|{"number":"29","net":"ECB.base.PCIE30_PORT0_RX1N","x":-2.24991,"y":3.7624},
      #|{"number":"30","net":"","x":-1.99999,"y":-3.68742},
      #|{"number":"31","net":"ECB.base.PCIE30_PORT0_RX1P","x":-1.75011,"y":3.7624},
      #|{"number":"32","net":"","x":-1.4999,"y":-3.68742},
      #|{"number":"33","net":"ECB.base.GND","x":-1.24991,"y":3.7624},
      #|{"number":"34","net":"","x":-0.99999,"y":-3.68742},
      #|{"number":"35","net":"ECB.base.PCIE30_PORT0_TX1N_R","x":-0.75009,"y":3.7624},
      #|{"number":"36","net":"","x":-0.4999,"y":-3.68742},
      #|{"number":"37","net":"ECB.base.PCIE30_PORT0_TX1P_R","x":-0.24991,"y":3.7624},
      #|{"number":"38","net":"ECB.base.NetJ19_38","x":0,"y":-3.68741},
      #|{"number":"39","net":"ECB.base.GND","x":0.24991,"y":3.7624},
      #|{"number":"40","net":"","x":0.5001,"y":-3.68742},
      #|{"number":"41","net":"ECB.base.PCIE30_PORT0_RX0N","x":0.75009,"y":3.7624},
      #|{"number":"42","net":"","x":1,"y":-3.68742},
      #|{"number":"43","net":"ECB.base.PCIE30_PORT0_RX0P","x":1.24991,"y":3.7624},
      #|{"number":"44","net":"","x":1.5001,"y":-3.68742},
      #|{"number":"45","net":"ECB.base.GND","x":1.75011,"y":3.7624},
      #|{"number":"46","net":"","x":2,"y":-3.68742},
      #|{"number":"47","net":"ECB.base.PCIE30_PORT0_TX0N_R","x":2.24991,"y":3.7624},
      #|{"number":"48","net":"","x":2.5001,"y":-3.68742},
      #|{"number":"49","net":"ECB.base.PCIE30_PORT0_TX0P_R","x":2.75011,"y":3.7624},
      #|{"number":"50","net":"ECB.base.PCIE30X4_PERSTN_M1","x":3,"y":-3.68742},
      #|{"number":"51","net":"ECB.base.GND","x":3.2499,"y":3.7624},
      #|{"number":"52","net":"ECB.base.PCIE30X4_CLKREQN_M1","x":3.5001,"y":-3.68742},
      #|{"number":"53","net":"ECB.base.M2PCIE_REF_CLKN","x":3.75011,"y":3.7624},
      #|{"number":"54","net":"ECB.base.PCIE30X4_WAKEN_M1","x":3.99999,"y":-3.68742},
      #|{"number":"55","net":"ECB.base.M2PCIE_REF_CLKP","x":4.2499,"y":3.7624},
      #|{"number":"56","net":"","x":4.50009,"y":-3.68741},
      #|{"number":"57","net":"ECB.base.GND","x":4.75011,"y":3.7624},
      #|{"number":"58","net":"","x":4.99999,"y":-3.68741},
      #|{"number":"67","net":"","x":7.2499,"y":3.7624},
      #|{"number":"68","net":"","x":7.50012,"y":-3.68742},
      #|{"number":"69","net":"","x":7.74999,"y":3.7624},
      #|{"number":"70","net":"ECB.base.M2PCIE_3V3","x":8.00001,"y":-3.68742},
      #|{"number":"71","net":"ECB.base.GND","x":8.24989,"y":3.7624},
      #|{"number":"72","net":"ECB.base.M2PCIE_3V3","x":8.50011,"y":-3.68742},
      #|{"number":"73","net":"ECB.base.GND","x":8.75,"y":3.7624},
      #|{"number":"74","net":"ECB.base.M2PCIE_3V3","x":9.00001,"y":-3.68742},
      #|{"number":"75","net":"ECB.base.GND","x":9.24989,"y":3.7624},
      #|{"number":"76","net":"ECB.base.GND","x":10.34999,"y":3.0624},
      #|{"number":"77","net":"ECB.base.GND","x":-10.34999,"y":3.06241}]}
      #|,
      #|{"id":"ECB.base.R152","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI0_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SCL_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R15","value":"100K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC25_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR15_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q1","value":"SSM3J328R-LF","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ1_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.NetQ1_2","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ1_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R90","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB20_DP1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.USB20_HOST0_DP","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R1","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC4_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SARADC_IN0_BOOT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R66","value":"510R","footprint":"R0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ7_13","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C197","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC12V_PCIEx4","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C310","value":"1nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC310_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R172","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SCL_M0","x":0.49988,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_66 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.SW5","value":"MST22D18G2","footprint":"SW-SMD_MST22D18G2","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.base.speaker1+","x":-2.49987,"y":2.85001},
      #|{"number":"2","net":"ECB.base.NetSPK1_1","x":0,"y":2.85001},
      #|{"number":"3","net":"ECB.base.speaker2+","x":2.49987,"y":2.85001},
      #|{"number":"4","net":"ECB.base.speaker1-","x":-2.49987,"y":-2.85001},
      #|{"number":"5","net":"ECB.base.NetSPK1_2","x":0,"y":-2.84975},
      #|{"number":"6","net":"ECB.base.speaker2-","x":2.49987,"y":-2.85001}]}
      #|,
      #|{"id":"ECB.base.C63","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D24","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.UART2_D+","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C177","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_TX0N","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_TX0N_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D17","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D1_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R8","value":"3.3R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR8_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetC16_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C126","value":"100pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC126_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC126_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.SW4","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.base.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.base.NetC28_1","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.base.C189","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_TX0P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_TX0P_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C230","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.R157","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_HPD_M0","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R188","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D0N_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ22_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C291","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.SATA_5V0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R49","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD1","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R96","value":"NC","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB30_OTG_PWR_EN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC89_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C6","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC6_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC6_2","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_67 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R146","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ13_56","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO0_C6","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C1","value":"10uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R255","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ30_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C54","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC54_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C170","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D71","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D1P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R40","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetH2_4","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO1_D5","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D68","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D0N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R16","value":"100K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC26_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D10","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_CC1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R308","value":"3.4K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR308_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R141","value":"30K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC128_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R32","value":"2.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.I2C8_SDA_M2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R19","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC28_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PWR_ON","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q13","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ10_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ13_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R98","value":"NC","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_68 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R136","value":"1.1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC126_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C5","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC5_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q10","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ10_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ10_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.J13","value":"M2_NGFF_E_KEY","footprint":"M2_NGFF_E_KEY","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-10.00001,"y":1.97497},
      #|{"number":"","net":"","x":10,"y":1.97497},
      #|{"number":"1","net":"ECB.base.GND","x":9.24999,"y":-3.30002},
      #|{"number":"2","net":"ECB.base.M2EKEY_3V3","x":9.00001,"y":4.24998},
      #|{"number":"3","net":"ECB.base.USB20_HOST1_DP_R","x":8.74999,"y":-3.30002},
      #|{"number":"4","net":"ECB.base.M2EKEY_3V3","x":8.50001,"y":4.24998},
      #|{"number":"5","net":"ECB.base.USB20_HOST1_DM_R","x":8.24999,"y":-3.30002},
      #|{"number":"6","net":"","x":8.00001,"y":4.24998},
      #|{"number":"7","net":"ECB.base.GND","x":7.75,"y":-3.30002},
      #|{"number":"8","net":"","x":7.50001,"y":4.24998},
      #|{"number":"9","net":"","x":7.25,"y":-3.30002},
      #|{"number":"10","net":"","x":7.00001,"y":4.24998},
      #|{"number":"11","net":"","x":6.75,"y":-3.30002},
      #|{"number":"12","net":"","x":6.50001,"y":4.24998},
      #|{"number":"13","net":"","x":6.25,"y":-3.30002},
      #|{"number":"14","net":"","x":5.99999,"y":4.24998},
      #|{"number":"15","net":"","x":5.75,"y":-3.30002},
      #|{"number":"16","net":"","x":5.49999,"y":4.24998},
      #|{"number":"17","net":"","x":5.25,"y":-3.30002},
      #|{"number":"18","net":"ECB.base.GND","x":4.99999,"y":4.24998},
      #|{"number":"19","net":"","x":4.75,"y":-3.30002},
      #|{"number":"20","net":"","x":4.49999,"y":4.24998},
      #|{"number":"21","net":"","x":4.25,"y":-3.30002},
      #|{"number":"22","net":"","x":3.99999,"y":4.24998},
      #|{"number":"23","net":"","x":3.75001,"y":-3.30002},
      #|{"number":"32","net":"","x":1.49999,"y":4.24998},
      #|{"number":"33","net":"ECB.base.GND","x":1.25001,"y":-3.30002},
      #|{"number":"34","net":"","x":0.99999,"y":4.24998},
      #|{"number":"35","net":"ECB.base.PCIE20_1_TXP_R","x":0.75001,"y":-3.30002},
      #|{"number":"36","net":"","x":0.49999,"y":4.24998},
      #|{"number":"37","net":"ECB.base.PCIE20_1_TXN_R","x":0.25001,"y":-3.30002},
      #|{"number":"38","net":"","x":0,"y":4.24998},
      #|{"number":"39","net":"ECB.base.GND","x":-0.25001,"y":-3.30002},
      #|{"number":"40","net":"","x":-0.5,"y":4.24998},
      #|{"number":"41","net":"ECB.base.PCIE20_1_RXP","x":-0.75001,"y":-3.30002},
      #|{"number":"42","net":"","x":-1,"y":4.24998},
      #|{"number":"43","net":"ECB.base.PCIE20_1_RXN","x":-1.25001,"y":-3.30002},
      #|{"number":"44","net":"","x":-1.5,"y":4.24998},
      #|{"number":"45","net":"ECB.base.GND","x":-1.75001,"y":-3.30002},
      #|{"number":"46","net":"","x":-2,"y":4.24998},
      #|{"number":"47","net":"ECB.base.PCIE20_1_REFCLKP","x":-2.25001,"y":-3.30002},
      #|{"number":"48","net":"","x":-2.5,"y":4.24998},
      #|{"number":"49","net":"ECB.base.PCIE20_1_REFCLKN","x":-2.75001,"y":-3.30002},
      #|{"number":"50","net":"","x":-3,"y":4.24998},
      #|{"number":"51","net":"ECB.base.GND","x":-3.25001,"y":-3.30002},
      #|{"number":"52","net":"ECB.base.NetJ13_52","x":-3.5,"y":4.24998},
      #|{"number":"53","net":"ECB.base.NetJ13_53","x":-3.75001,"y":-3.30002},
      #|{"number":"54","net":"","x":-3.99999,"y":4.24998},
      #|{"number":"55","net":"ECB.base.NetJ13_55","x":-4.25001,"y":-3.30002},
      #|{"number":"56","net":"ECB.base.NetJ13_56","x":-4.49999,"y":4.24998},
      #|{"number":"57","net":"ECB.base.GND","x":-4.75001,"y":-3.30002},
      #|{"number":"58","net":"","x":-4.99999,"y":4.24998},
      #|{"number":"59","net":"","x":-5.25,"y":-3.30002},
      #|{"number":"60","net":"","x":-5.49999,"y":4.24998},
      #|{"number":"61","net":"","x":-5.75,"y":-3.30002},
      #|{"number":"62","net":"","x":-5.99999,"y":4.24998},
      #|{"number":"63","net":"ECB.base.GND","x":-6.25,"y":-3.30002},
      #|{"number":"64","net":"","x":-6.50001,"y":4.24998},
      #|{"number":"65","net":"","x":-6.75,"y":-3.30002},
      #|{"number":"66","net":"","x":-7.00001,"y":4.24998},
      #|{"number":"67","net":"","x":-7.25,"y":-3.30002},
      #|{"number":"68","net":"","x":-7.50002,"y":4.24998},
      #|{"number":"69","net":"ECB.base.GND","x":-7.75,"y":-3.30002},
      #|{"number":"70","net":"","x":-8.00001,"y":4.24998},
      #|{"number":"71","net":"","x":-8.25,"y":-3.30002},
      #|{"number":"72","net":"ECB.base.M2EKEY_3V3","x":-8.50001,"y":4.24998},
      #|{"number":"73","net":"","x":-8.75,"y":-3.30002},
      #|{"number":"74","net":"ECB.base.M2EKEY_3V3","x":-9.00001,"y":4.24998},
      #|{"number":"75","net":"ECB.base.GND","x":-9.25,"y":-3.30002},
      #|{"number":"76","net":"ECB.base.GND","x":10.34999,"y":-2.52502},
      #|{"number":"77","net":"ECB.base.GND","x":-10.34999,"y":-2.52502}]}
      #|,
      #|{"id":"ECB.base.R145","value":"22R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30X1_0_CLKREQN_M0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ13_53","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D4","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC15_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C86","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC86_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D73","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D2P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R354","value":"27K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetD49_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_CEC_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C297","value":"10nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_0_RXN","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_RXN_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C21","value":"47uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.C23","value":"22uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.R159","value":"1.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ9_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_eARC-","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U48","value":"LPW5209AB5F","footprint":"SOT23-5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB20_HOST","x":-0.95001,"y":-1.25001},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":-1.25001},
      #|{"number":"3","net":"ECB.base.NetR323_1","x":0.95001,"y":-1.25001},
      #|{"number":"4","net":"ECB.base.NetC284_1","x":0.95001,"y":1.25001},
      #|{"number":"5","net":"ECB.base.VCC5V0_USB_S0","x":-0.95001,"y":1.25001}]}
      #|,
      #|{"id":"ECB.base.R382","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D12","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_SUB1","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_69 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C188","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC188_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C142","value":"100pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC142_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SDA_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R161","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D3N_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ10_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C60","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D16","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49986,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_DET_R","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q6","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SCL_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX0_SCL_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.C64","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.SW1","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.base.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.base.NetC4_1","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.base.R192","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ19_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R319","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ5_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R87","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.FUSB302_INT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C173","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R225","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR225_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C192","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_TX1N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_TX1N_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C11","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R223","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.OE","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_70 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C296","value":"10nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_0_TXN","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_TXN_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R232","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.M2PCIE_REF_CLKP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.L5","value":"NC","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA3V3_CODEC","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C70","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C285","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB20_HOST","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.CR1","value":"1220","footprint":"CR1220_A","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"0","net":"","x":-3.6,"y":0},
      #|{"number":"0","net":"","x":3.9,"y":0},
      #|{"number":"1","net":"ECB.base.BAT_RTC","x":9.652,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":-8.4582,"y":0}]}
      #|,
      #|{"id":"ECB.base.C14","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC14_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC14_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C24","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D30","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_eARC+","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q7","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC142_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SDA_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX0_SDA_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.Q16","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetC154_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SDA_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX1_SDA_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.D83","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC126_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C128","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC128_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2EKEY_3V3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R53","value":"2.49K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR53_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C88","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VBUS5V0_TYPEC","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R38","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR38_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.USB30_OTG_PWR_EN","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_71 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.D13","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_SUB2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D51","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D0P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R174","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_1V8_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC154_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R43","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR43_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C303","value":"47uF","footprint":"C1206","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC303_1","x":-1.59995,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":1.59994,"y":0}]}
      #|,
      #|{"id":"ECB.base.R112","value":"4.7R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC106_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA3V3_CODEC","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D39","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_5V","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R92","value":"100K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO1_B0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C77","value":"220pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_CC2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C89","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC89_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C281","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.SATA_12V","x":-0.89001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.89002,"y":0}]}
      #|,
      #|{"id":"ECB.base.C19","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C176","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT0_TX1P","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT0_TX1P_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C185","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R80","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB30_DP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_USB20_OTG_DP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C9","value":"10uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_SD_S3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_72 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.R241","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIEx4_REF_CLKP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C280","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.SATA_12V","x":-0.89001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.89002,"y":0}]}
      #|,
      #|{"id":"ECB.base.D22","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D2_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R35","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO3_A6","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH2_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.MR1","value":"MARK1.6","footprint":"Mark 1","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"mechanical","pins":[{"number":"Mark","net":"","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R178","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_HPD_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R189","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D0P_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ22_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C298","value":"10nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_0_RXP","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_RXP_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R133","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.FAN_CTRL","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ2_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D6","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC28_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D28","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SDA_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R166","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D1P_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ12_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R17","value":"7.5K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR12_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R171","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ10_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C13","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C261","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_3V3","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_73 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.D53","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D1P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C65","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_AVDD_PHY1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q17","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ17_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX1_HPD_M0","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.L15","value":"100R 100MHz","footprint":"L0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.VCCA3V3_CODEC","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C234","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q18","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ18_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ17_1","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R160","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ9_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C15","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC15_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C283","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC283_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC283_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R347","value":"0R","footprint":"R0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.NetC303_1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.J43","value":"PH-2A","footprint":"PH-1x2-2P0_l","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.NetC311_1","x":-1,"y":-0.6},
      #|{"number":"2","net":"ECB.base.NetC310_1","x":1,"y":-0.6}]}
      #|,
      #|{"id":"ECB.base.C16","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC16_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC16_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R218","value":"100K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC157_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.M2PCIE_3V3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C18","value":"10uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C186","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R180","value":"1.2K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ18_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_eARC-","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_74 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C306","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC303_1","x":-0.89001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.89002,"y":0}]}
      #|,
      #|{"id":"ECB.base.R83","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB30_RXN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_SSRX1N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q21","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetQ19_1","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.GND","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.NetQ21_3","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.C51","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R252","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR251_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C154","value":"100pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC154_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SDA_M0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R156","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ16_G1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C187","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R97","value":"NC","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D31","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_CEC_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.U39","value":"LPW5209AB5F","footprint":"SOT23-5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VDD_LCD0_5V","x":-0.95001,"y":-1.25002},
      #|{"number":"2","net":"ECB.base.GND","x":0,"y":-1.25002},
      #|{"number":"3","net":"ECB.base.NetR308_1","x":0.95002,"y":-1.25001},
      #|{"number":"4","net":"ECB.base.NetC259_1","x":0.95001,"y":1.25},
      #|{"number":"5","net":"ECB.base.VCC_5V0_S0","x":-0.95001,"y":1.25001}]}
      #|,
      #|{"id":"ECB.base.R155","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI0_5V","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SDA_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D19","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_CLK_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R135","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ2_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U18","value":"CH340E","footprint":"MSOP-10_L3.0-W3.0-P0.50-LS5.0-BL","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.UART2_D+","x":456.0349,"y":-344.85715},
      #|{"number":"2","net":"ECB.base.UART2_D-","x":456.5349,"y":-344.85715},
      #|{"number":"3","net":"ECB.base.GND","x":457.0349,"y":-344.85715},
      #|{"number":"4","net":"","x":457.5349,"y":-344.85715},
      #|{"number":"5","net":"","x":458.0349,"y":-344.85715},
      #|{"number":"6","net":"","x":458.0349,"y":-340.63714},
      #|{"number":"7","net":"ECB.base.VCC_3V3_S0","x":457.5349,"y":-340.63714},
      #|{"number":"8","net":"ECB.base.NetR291_1","x":457.0349,"y":-340.63714},
      #|{"number":"9","net":"ECB.base.NetR290_1","x":456.5349,"y":-340.63714},
      #|{"number":"10","net":"ECB.base.VCC_3V3_S0","x":456.0349,"y":-340.63714}]}
      #|,
      #|{"id":"ECB.base.D32","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_5V","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_75 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C182","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R60","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXDV_CRS","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.U5","value":"FUSB302BMPX","footprint":"WQFN14-0R50-2R5X2R5EP1R45X1R45","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.TYPEC_CC2","x":-1.21,"y":0.5},
      #|{"number":"2","net":"ECB.base.VBUS5V0_TYPEC","x":-1.21,"y":0},
      #|{"number":"3","net":"ECB.base.CORE_VCC_3V3_S3","x":-1.21,"y":-0.49999},
      #|{"number":"4","net":"ECB.base.CORE_VCC_3V3_S3","x":-0.75001,"y":-1.21},
      #|{"number":"5","net":"ECB.base.FUSB302_INT","x":-0.25001,"y":-1.21},
      #|{"number":"6","net":"ECB.base.I2C1_SCL_M2","x":0.25002,"y":-1.21},
      #|{"number":"7","net":"ECB.base.I2C1_SDA_M2","x":0.75001,"y":-1.21},
      #|{"number":"8","net":"ECB.base.GND","x":1.21001,"y":-0.49999},
      #|{"number":"9","net":"ECB.base.GND","x":1.21001,"y":0},
      #|{"number":"10","net":"ECB.base.TYPEC_CC1","x":1.21001,"y":0.5},
      #|{"number":"11","net":"ECB.base.TYPEC_CC1","x":0.75001,"y":1.21001},
      #|{"number":"12","net":"ECB.base.VCC5V0_USB_S0","x":0.25002,"y":1.21001},
      #|{"number":"13","net":"ECB.base.VCC5V0_USB_S0","x":-0.25001,"y":1.21001},
      #|{"number":"14","net":"ECB.base.TYPEC_CC2","x":-0.75001,"y":1.21001},
      #|{"number":"15","net":"ECB.base.GND","x":0,"y":0}]}
      #|,
      #|{"id":"ECB.base.R193","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.I2C8_SDA_M2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH2_7","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R48","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD0","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R226","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC3V3_PCIECLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR226_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C295","value":"10nF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_0_TXP","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.SATA30_0_TXP_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R199","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_C1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetH3_5","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R291","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR291_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.UART2_RX","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R134","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC126_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.MIC2N","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C7","value":"NC","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC7_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC5V0_USB_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D21","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D3_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R76","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V05_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.1V05_AVDD_PHY1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R183","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX1_D3P_PORT","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ19_3","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R240","value":"49.9R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIEx4_REF_CLKN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C36","value":"10uf","footprint":"C0603_L","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_76 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C35","value":"100nf","footprint":"C0603_L","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.72501,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.base.R168","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D0P_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ13_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R316","value":"115K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC290_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SATA_5V0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R227","value":"30K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC157_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R190","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_A7","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ19_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C184","value":"4.7uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R7","value":"20K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC7_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R350","value":"20K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC309_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetR350_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D37","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI1_eARC+","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R2","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC5_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.RECOVERY_KEY","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R177","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ17_G1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C8","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB_S0","x":-0.75,"y":0.00001},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0.00001}]}
      #|,
      #|{"id":"ECB.base.R64","value":"510R","footprint":"R0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetJ7_11","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.3V3_DVDD_PHY1","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.C27","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC4V0_SYS","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R169","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GPIO1_A4","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ10_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R59","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.GMAC0_RXCLK","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_77 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C171","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.M2PCIE_3V3","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D27","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI0_eARC-","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D72","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D2N_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D3","value":"D2315-3R3","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC5_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D54","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D2N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R5","value":"100R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetC15_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.RESETn","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R173","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI1_5V","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SCL_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C52","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_PHY1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R50","value":"4.7K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.1V8_DVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GMAC0_RXD3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D66","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D3N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C127","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC127_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC127_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C165","value":"18pF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC165_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D78","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC126_2","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C84","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.TYPEC_SUB1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC0_SBU1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R18","value":"NC","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR14_2","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C309","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC309_2","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_78 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.J11","value":"PJ-393","footprint":"audio_smd_7p_6r0x8r8","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":0,"y":-3.62499},
      #|{"number":"","net":"","x":0,"y":3.375},
      #|{"number":"1","net":"ECB.base.NetC116_1","x":3.4498,"y":-3.12471},
      #|{"number":"2","net":"ECB.base.NetJ11_2","x":3.4498,"y":-0.22479},
      #|{"number":"3","net":"ECB.base.NetD80_2","x":3.4498,"y":2.6751},
      #|{"number":"4","net":"ECB.base.NetD79_2","x":-3.45011,"y":2.9751},
      #|{"number":"6","net":"ECB.base.NetC288_1","x":-3.45011,"y":-2.12499},
      #|{"number":"7","net":"","x":-3.45011,"y":0.77491},
      #|{"number":"8","net":"","x":3.4498,"y":4.875}]}
      #|,
      #|{"id":"ECB.base.R34","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.VCC_3V3_S0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetC284_1","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D70","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_D1N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R167","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D0N_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ13_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D36","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX1_SCL_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C62","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.1V05_AVDD_PHY1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C259","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.NetC259_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C66","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R181","value":"47K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ18_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C190","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_TX0N","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_TX0N_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R246","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR246_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R383","value":"0R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.3V3_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_3V3_S0","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.Q14","value":"2SK3018","footprint":"SOT23","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.9525,"y":-1.1049},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_CEC_M0","x":0.9525,"y":-1.1049},
      #|{"number":"3","net":"ECB.base.HDMI_TX0_CEC_PORT","x":0,"y":0.9271}]}
      #|,
      #|{"id":"ECB.base.R148","value":"22R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.PCIE30X1_0_WAKEN_M0","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetJ13_55","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D8","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC_DP","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C251","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE20_1_TXP","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE20_1_TXP_R","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_79 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.D29","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_SCL_PORT","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.D65","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D2P_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C308","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.ROUT2","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.NetC308_2","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C286","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC5V0_USB20_HOST","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R221","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR221_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO2_C5","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.SW2","value":"GT-TC029B-H020-L1N","footprint":"SW-SMD_L3.9-W2.9-P4.15-LS5.0","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"switch","pins":[{"number":"1","net":"ECB.base.GND","x":-2.25009,"y":0},
      #|{"number":"2","net":"ECB.base.NetC5_1","x":2.25008,"y":0}]}
      #|,
      #|{"id":"ECB.base.SPK1","value":"FS1508MB0810-H8.0","footprint":"BEEP-TH_BD15.0-P10.20-D1.2","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.NetSPK1_1","x":-5.09999,"y":0},
      #|{"number":"2","net":"ECB.base.NetSPK1_2","x":5.09999,"y":0}]}
      #|,
      #|{"id":"ECB.base.R140","value":"1K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR139_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GPIO0_B7","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C75","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.USB30_TXN","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.TYPEC1_SSTX1N","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.D52","value":"D1250-5R5C","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.HDMI_TX0_D1N_PORT","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.C67","value":"0.1uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.3V3_AVDD_PHY1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R162","value":"499R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.HDMI_TX0_D3P_PORT","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.NetQ10_3","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R323","value":"3.4K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR323_1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.C191","value":"0.22uF","footprint":"C0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.PCIE30_PORT1_TX1P","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.PCIE30_PORT1_TX1P_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.R88","value":"2.2R","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.USB20_DM1","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.USB20_HOST0_DM","x":0.49988,"y":0}]}
      #|,
      #|{"id":"ECB.base.R317","value":"10K","footprint":"R0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetR317_1","x":-0.49988,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.49987,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_80 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.base.C226","value":"22uF","footprint":"C0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_5V0_S0","x":-0.75,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.75,"y":0}]}
      #|,
      #|{"id":"ECB.base.D1","value":"SMAJ13CA","footprint":"SMA_CA","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-2.2,"y":0},
      #|{"number":"2","net":"ECB.base.VCC_12V","x":2.19999,"y":0}]}
      #|,
      #|{"id":"ECB.base.R129","value":"0R","footprint":"R0805","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.base.NetQ1_3","x":1.016,"y":0},
      #|{"number":"2","net":"ECB.base.NetD15_1","x":-1.016,"y":0}]}
      #|,
      #|{"id":"ECB.base.C2","value":"10uF","footprint":"C0603","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.base.VCC_12V","x":-0.8001,"y":0},
      #|{"number":"2","net":"ECB.base.GND","x":0.8001,"y":0}]}
      #|,
      #|{"id":"ECB.base.D18","value":"D2315-5R0B","footprint":"esd0402","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.base.GND","x":-0.49987,"y":0},
      #|{"number":"2","net":"ECB.base.SDMMC_D0_R","x":0.49987,"y":0}]}
      #|,
      #|{"id":"ECB.base.J1","value":"FPC_0P5_24P_D","footprint":"fpc_24p_0p5","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.base.VDD_CAM0_5V","x":-5.75,"y":-2.70101},
      #|{"number":"2","net":"ECB.base.VDD_CAM0_5V","x":-5.25,"y":-2.70101},
      #|{"number":"3","net":"ECB.base.VDD_CAM0_5V","x":-4.75,"y":-2.70101},
      #|{"number":"4","net":"ECB.base.GND","x":-4.25,"y":-2.70101},
      #|{"number":"5","net":"ECB.base.I2C0_SDA_M2","x":-3.75,"y":-2.70101},
      #|{"number":"6","net":"ECB.base.I2C0_SCL_M2","x":-3.25001,"y":-2.70101},
      #|{"number":"7","net":"ECB.base.MIPI_DPHY0_RX_D1P","x":-2.75001,"y":-2.70101},
      #|{"number":"8","net":"ECB.base.MIPI_DPHY0_RX_D1N","x":-2.25001,"y":-2.70101},
      #|{"number":"9","net":"ECB.base.MIPI_DPHY0_RX_CLKP","x":-1.75001,"y":-2.70101},
      #|{"number":"10","net":"ECB.base.MIPI_DPHY0_RX_CLKN","x":-1.25001,"y":-2.70101},
      #|{"number":"11","net":"ECB.base.MIPI_DPHY0_RX_D0P","x":-0.75001,"y":-2.70101},
      #|{"number":"12","net":"ECB.base.MIPI_DPHY0_RX_D0N","x":-0.25001,"y":-2.70101},
      #|{"number":"13","net":"","x":0.25001,"y":-2.70101},
      #|{"number":"14","net":"","x":0.75001,"y":-2.70101},
      #|{"number":"15","net":"ECB.base.CAM0_PWDN","x":1.25001,"y":-2.70101},
      #|{"number":"16","net":"ECB.base.MIPI_DPHY0_RX_D2P","x":1.75001,"y":-2.70101},
      #|{"number":"17","net":"ECB.base.MIPI_DPHY0_RX_D2N","x":2.25001,"y":-2.70101},
      #|{"number":"18","net":"ECB.base.GND","x":2.75001,"y":-2.70101},
      #|{"number":"19","net":"ECB.base.MIPI_DPHY0_RX_D3P","x":3.25001,"y":-2.70101},
      #|{"number":"20","net":"ECB.base.MIPI_DPHY0_RX_D3N","x":3.75001,"y":-2.70101},
      #|{"number":"21","net":"ECB.base.GND","x":4.25,"y":-2.70101},
      #|{"number":"22","net":"ECB.base.CAM0_nRST","x":4.75,"y":-2.70101},
      #|{"number":"23","net":"ECB.base.GND","x":5.25,"y":-2.70101},
      #|{"number":"24","net":"ECB.base.GND","x":5.75,"y":-2.70101},
      #|{"number":"25","net":"ECB.base.GND","x":7.45,"y":0.00099},
      #|{"number":"26","net":"ECB.base.GND","x":-7.45,"y":0.00099}]}
      #|,
      #|{"id":"ECB.base.USBC1","value":"ZX-TYPEC-WTM1628","footprint":"USB-C-SMD_ZX-TYPEC-WTM1628","side":"RK3588 carrier · Bottom","group":1,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"","net":"","x":-2.88989,"y":2.24922},
      #|{"number":"","net":"","x":2.88988,"y":2.24922},
      #|{"number":"13","net":"ECB.base.GND","x":-5.11998,"y":2.81732},
      #|{"number":"14","net":"ECB.base.GND","x":-5.11998,"y":-1.11267},
      #|{"number":"15","net":"ECB.base.GND","x":5.11998,"y":2.81729},
      #|{"number":"16","net":"ECB.base.GND","x":5.11998,"y":-1.11267},
      #|{"number":"A1B12","net":"ECB.base.GND","x":-3.20002,"y":3.39222},
      #|{"number":"A4B9","net":"","x":-2.40002,"y":3.39222},
      #|{"number":"A5","net":"","x":-1.25001,"y":3.39222},
      #|{"number":"A6","net":"ECB.base.UART2_D+","x":-0.24999,"y":3.39222},
      #|{"number":"A7","net":"ECB.base.UART2_D-","x":0.25001,"y":3.39222},
      #|{"number":"A8","net":"","x":1.25001,"y":3.39222},
      #|{"number":"B1A12","net":"ECB.base.GND","x":3.20002,"y":3.39222},
      #|{"number":"B4A9","net":"","x":2.39999,"y":3.39222},
      #|{"number":"B5","net":"","x":1.75001,"y":3.39222},
      #|{"number":"B6","net":"ECB.base.UART2_D+","x":0.75001,"y":3.39222},
      #|{"number":"B7","net":"ECB.base.UART2_D-","x":-0.75001,"y":3.39222},
      #|{"number":"B8","net":"","x":-1.75001,"y":3.39222}]}
      #|,
      #|{"id":"ECB.lcd.BOARD","value":"5.5-inch MIPI adapter","footprint":"Board assembly","side":"5.5-inch MIPI adapter","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"assembly","pins":[]}
      #|,
      #|{"id":"ECB.lcd.C11","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R11","value":"47K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.LCD_BL_PWM","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C13","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.BOARD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R5","value":"100R","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.TP_SCL","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetJP1_3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C10","value":"22uf","footprint":"C0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R6","value":"100R","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.TP_SDA","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetJP1_4","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C6","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.LEDK","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.L1","value":"10uH","footprint":"L-SMD-0420","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.lcd.VCC_5V0","x":-1.75,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetD1_1","x":1.75,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_81 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.lcd.R14","value":"1K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetR14_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C8","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R12","value":"0R","footprint":"R0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.EXT_3V3","x":-0.72499,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.72501,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R4","value":"4.7K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetJP1_3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R2","value":"4.7K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetJP1_5","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R7","value":"0R","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.TP_INT","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetJP1_5","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.FPC1","value":"FPC-0.5FX-30PWBH15","footprint":"FPC-SMD_30P-P0.50_FPC-0.5FX-30PWBH15","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.lcd.VCC_5V0","x":-7.25007,"y":-2.22101},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":-6.74995,"y":-2.22101},
      #|{"number":"3","net":"ECB.lcd.VCC_5V0","x":-6.25008,"y":-2.22101},
      #|{"number":"4","net":"ECB.lcd.EXT_3V3","x":-5.74995,"y":-2.22101},
      #|{"number":"5","net":"ECB.lcd.EXT_3V3","x":-5.25008,"y":-2.22101},
      #|{"number":"6","net":"ECB.lcd.GND","x":-4.74995,"y":-2.22101},
      #|{"number":"7","net":"ECB.lcd.GND","x":-4.25008,"y":-2.22101},
      #|{"number":"8","net":"ECB.lcd.GND","x":-3.74995,"y":-2.22101},
      #|{"number":"9","net":"ECB.lcd.TP_SCL","x":-3.25008,"y":-2.22101},
      #|{"number":"10","net":"ECB.lcd.TP_SDA","x":-2.74996,"y":-2.22101},
      #|{"number":"11","net":"ECB.lcd.TP_INT","x":-2.25008,"y":-2.22101},
      #|{"number":"12","net":"ECB.lcd.TP_RST","x":-1.74996,"y":-2.22101},
      #|{"number":"13","net":"ECB.lcd.LCD_BL_PWM","x":-1.25009,"y":-2.22101},
      #|{"number":"14","net":"ECB.lcd.LCD_TE","x":-0.74996,"y":-2.22101},
      #|{"number":"15","net":"ECB.lcd.LCD_RESET","x":-0.25009,"y":-2.22101},
      #|{"number":"16","net":"ECB.lcd.GND","x":0.25004,"y":-2.22101},
      #|{"number":"17","net":"ECB.lcd.MIPI_DSI_DP2","x":0.74991,"y":-2.22101},
      #|{"number":"18","net":"ECB.lcd.MIPI_DSI_DN2","x":1.25004,"y":-2.22101},
      #|{"number":"19","net":"ECB.lcd.GND","x":1.74991,"y":-2.22101},
      #|{"number":"20","net":"ECB.lcd.MIPI_DSI_DP1","x":2.25003,"y":-2.22101},
      #|{"number":"21","net":"ECB.lcd.MIPI_DSI_DN1","x":2.74991,"y":-2.22101},
      #|{"number":"22","net":"ECB.lcd.GND","x":3.25003,"y":-2.22101},
      #|{"number":"23","net":"ECB.lcd.MIPI_DSI_CLKP","x":3.7499,"y":-2.22101},
      #|{"number":"24","net":"ECB.lcd.MIPI_DSI_CLKN","x":4.25003,"y":-2.22101},
      #|{"number":"25","net":"ECB.lcd.GND","x":4.7499,"y":-2.22101},
      #|{"number":"26","net":"ECB.lcd.MIPI_DSI_DP0","x":5.25003,"y":-2.22101},
      #|{"number":"27","net":"ECB.lcd.MIPI_DSI_DN0","x":5.7499,"y":-2.22101},
      #|{"number":"28","net":"ECB.lcd.GND","x":6.25003,"y":-2.22101},
      #|{"number":"29","net":"ECB.lcd.MIPI_DSI_DP3","x":6.7499,"y":-2.22101},
      #|{"number":"30","net":"ECB.lcd.MIPI_DSI_DN3","x":7.25002,"y":-2.22101},
      #|{"number":"31","net":"ECB.lcd.GND","x":9.20999,"y":0.40898},
      #|{"number":"32","net":"ECB.lcd.GND","x":-9.20999,"y":0.40898}]}
      #|,
      #|{"id":"ECB.lcd.R8","value":"0R","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.TP_RST","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetC2_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.L2","value":"3.3uH","footprint":"L-SMD-0420","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.lcd.NetC9_1","x":-1.75,"y":0},
      #|{"number":"2","net":"ECB.lcd.BOARD_3V3","x":1.75,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C5","value":"1uf 50V","footprint":"C0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.lcd.LEDA","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C4","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C3","value":"10uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_5V0","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C1","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R10","value":"7.5R","footprint":"R0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.lcd.LEDK","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.U2","value":"CPC2123ST-A2","footprint":"SOT-23-6_L2.9-W1.6-P0.95-LS2.8-BR","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.lcd.NetD1_1","x":1.35011,"y":0.89929},
      #|{"number":"2","net":"ECB.lcd.GND","x":1.35011,"y":-0.05062},
      #|{"number":"3","net":"ECB.lcd.LEDK","x":1.35011,"y":-1.00053},
      #|{"number":"4","net":"ECB.lcd.LCD_BL_PWM","x":-1.35011,"y":-1.00053},
      #|{"number":"5","net":"ECB.lcd.NetR9_1","x":-1.35011,"y":-0.05062},
      #|{"number":"6","net":"ECB.lcd.VCC_5V0","x":-1.35011,"y":0.89929}]}
      #|,
      #|{"id":"ECB.lcd.U1","value":"FH26-25S-0.3SHW","footprint":"CONN-25PIN-FH26-25S-0.3SHW","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-3.59994,"y":0.93748},
      #|{"number":"2","net":"ECB.lcd.LCD_RESET","x":-3.29997,"y":-1.93754},
      #|{"number":"3","net":"ECB.lcd.LCD_TE","x":-2.99999,"y":0.93748},
      #|{"number":"4","net":"ECB.lcd.VCC_3V3","x":-2.70002,"y":-1.93754},
      #|{"number":"5","net":"ECB.lcd.GND","x":-2.40005,"y":0.93748},
      #|{"number":"6","net":"ECB.lcd.GND","x":-2.10007,"y":-1.93754},
      #|{"number":"7","net":"ECB.lcd.MIPI_DSI_DP3","x":-1.8001,"y":0.93748},
      #|{"number":"8","net":"ECB.lcd.MIPI_DSI_DN3","x":-1.50012,"y":-1.93754},
      #|{"number":"9","net":"ECB.lcd.GND","x":-1.1999,"y":0.93748},
      #|{"number":"10","net":"ECB.lcd.MIPI_DSI_DP2","x":-0.89992,"y":-1.93754},
      #|{"number":"11","net":"ECB.lcd.MIPI_DSI_DN2","x":-0.59995,"y":0.93748},
      #|{"number":"12","net":"ECB.lcd.GND","x":-0.29997,"y":-1.93754},
      #|{"number":"13","net":"ECB.lcd.MIPI_DSI_DP1","x":0,"y":0.93748},
      #|{"number":"14","net":"ECB.lcd.MIPI_DSI_DN1","x":0.29997,"y":-1.93754},
      #|{"number":"15","net":"ECB.lcd.GND","x":0.59995,"y":0.93748},
      #|{"number":"16","net":"ECB.lcd.MIPI_DSI_DP0","x":0.89992,"y":-1.93754},
      #|{"number":"17","net":"ECB.lcd.MIPI_DSI_DN0","x":1.1999,"y":0.93748},
      #|{"number":"18","net":"ECB.lcd.GND","x":1.50012,"y":-1.93754},
      #|{"number":"19","net":"ECB.lcd.MIPI_DSI_CLKP","x":1.8001,"y":0.93748},
      #|{"number":"20","net":"ECB.lcd.MIPI_DSI_CLKN","x":2.10007,"y":-1.93754},
      #|{"number":"21","net":"ECB.lcd.GND","x":2.40005,"y":0.93748},
      #|{"number":"22","net":"ECB.lcd.VCC_3V3","x":2.70002,"y":-1.93754},
      #|{"number":"23","net":"ECB.lcd.LEDA","x":2.99999,"y":0.93748},
      #|{"number":"24","net":"ECB.lcd.LEDK","x":3.29997,"y":-1.93754},
      #|{"number":"25","net":"ECB.lcd.GND","x":3.59994,"y":0.93748},
      #|{"number":"26","net":"ECB.lcd.GND","x":4.29997,"y":0.56258},
      #|{"number":"27","net":"ECB.lcd.GND","x":-4.29997,"y":0.56258}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_82 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.lcd.D1","value":"MBRA160T3G","footprint":"SMA","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.lcd.NetD1_1","x":-2.3,"y":0},
      #|{"number":"2","net":"ECB.lcd.LEDA","x":2.3,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C9","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.NetC9_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetC9_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C7","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C12","value":"22uf","footprint":"C0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.lcd.BOARD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R3","value":"4.7K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetJP1_4","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R15","value":"100K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.BOARD_3V3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetC14_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.U3","value":"TP6327GS6","footprint":"SOT23_6","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.67101,"y":1.17349},
      #|{"number":"2","net":"ECB.lcd.NetC9_1","x":0.27895,"y":1.17349},
      #|{"number":"3","net":"ECB.lcd.VCC_5V0","x":1.22891,"y":1.17349},
      #|{"number":"4","net":"ECB.lcd.NetC14_2","x":1.22891,"y":-1.2263},
      #|{"number":"5","net":"ECB.lcd.NetR14_1","x":0.27895,"y":-1.2263},
      #|{"number":"6","net":"ECB.lcd.NetC9_2","x":-0.67101,"y":-1.2263}]}
      #|,
      #|{"id":"ECB.lcd.R9","value":"47K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetR9_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.LEDA","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C14","value":"NC","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.BOARD_3V3","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetC14_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.JP1","value":"CON-6P","footprint":"FPC0.5-WT-6P","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"0","net":"ECB.lcd.GND","x":-2.9,"y":0},
      #|{"number":"0","net":"ECB.lcd.GND","x":2.9,"y":0},
      #|{"number":"1","net":"ECB.lcd.GND","x":-1.25,"y":2.497},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":-0.75,"y":2.497},
      #|{"number":"3","net":"ECB.lcd.NetJP1_3","x":-0.25,"y":2.497},
      #|{"number":"4","net":"ECB.lcd.NetJP1_4","x":0.25,"y":2.497},
      #|{"number":"5","net":"ECB.lcd.NetJP1_5","x":0.75,"y":2.497},
      #|{"number":"6","net":"ECB.lcd.NetC2_2","x":1.25,"y":2.497}]}
      #|,
      #|{"id":"ECB.lcd.R16","value":"30K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetC14_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.GND","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R1","value":"4.7K","footprint":"R0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.NetC2_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.C2","value":"0.1uf","footprint":"C0402_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.lcd.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.lcd.NetC2_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.lcd.R13","value":"NC","footprint":"R0603_L","side":"5.5-inch MIPI adapter · Top","group":2,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.lcd.BOARD_3V3","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.lcd.VCC_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.BOARD","value":"IMX415 camera","footprint":"Board assembly","side":"IMX415 camera","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"assembly","pins":[]}
      #|,
      #|{"id":"ECB.camera.C39","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_83 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.U3","value":"XC6221A282MR-G","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.VDD_3V3","x":1.29995,"y":0.94993},
      #|{"number":"2","net":"ECB.camera.GND","x":1.3,"y":-0.00003},
      #|{"number":"3","net":"ECB.camera.NetC37_2","x":1.30005,"y":-0.94999},
      #|{"number":"4","net":"ECB.camera.NetC38_2","x":-1.29995,"y":-0.95014},
      #|{"number":"5","net":"ECB.camera.2V8","x":-1.30005,"y":0.94978}]}
      #|,
      #|{"id":"ECB.camera.U4","value":"XC6221A182MR-G","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.VDD_3V3","x":1.29994,"y":0.94994},
      #|{"number":"2","net":"ECB.camera.GND","x":1.29999,"y":-0.00002},
      #|{"number":"3","net":"ECB.camera.NetC43_2","x":1.30005,"y":-0.94998},
      #|{"number":"4","net":"ECB.camera.NetC44_2","x":-1.29995,"y":-0.95013},
      #|{"number":"5","net":"ECB.camera.DOVDD_1V8","x":-1.30005,"y":0.94979}]}
      #|,
      #|{"id":"ECB.camera.R1","value":"0R","footprint":"R0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.NetR1_1","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetR1_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.Q2","value":"2SK3018","footprint":"SOT-23-3_L2.9-W1.3-P1.90-LS2.4-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.DOVDD_1V8","x":431.59647,"y":422.5138},
      #|{"number":"2","net":"ECB.camera.IMX415_I2C_SCL","x":431.59647,"y":420.61378},
      #|{"number":"3","net":"ECB.camera.I2C_SCL","x":429.59658,"y":421.56379}]}
      #|,
      #|{"id":"ECB.camera.U2","value":"MT3520B","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.NetC25_2","x":1.29995,"y":0.94993},
      #|{"number":"2","net":"ECB.camera.GND","x":1.3,"y":-0.00003},
      #|{"number":"3","net":"ECB.camera.NetL1_1","x":1.30005,"y":-0.94999},
      #|{"number":"4","net":"ECB.camera.VDD_5V","x":-1.29994,"y":-0.95014},
      #|{"number":"5","net":"ECB.camera.NetC26_2","x":-1.30005,"y":0.94978}]}
      #|,
      #|{"id":"ECB.camera.C48","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44999,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C41","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C17","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.72499,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_5V","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C42","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.U1","value":"IMX415-AAQR-C","footprint":"BGA-110_L12.0-W9.3-BL_IMX415-AAQR-C","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.GND","x":-4.81071,"y":3.49329},
      #|{"number":"2","net":"ECB.camera.GND","x":-4.81071,"y":-3.80672},
      #|{"number":"3","net":"ECB.camera.GND","x":5.03931,"y":-3.80672},
      #|{"number":"4","net":"ECB.camera.GND","x":5.03931,"y":3.49329},
      #|{"number":"A3","net":"ECB.camera.DVDD_1V2","x":-5.08569,"y":2.24328},
      #|{"number":"A4","net":"ECB.camera.DOVDD_1V8","x":-5.08569,"y":1.44328},
      #|{"number":"A5","net":"ECB.camera.DOVDD_1V8","x":-5.08569,"y":0.64328},
      #|{"number":"A6","net":"ECB.camera.DVDD_1V2","x":-5.08569,"y":-0.15672},
      #|{"number":"A7","net":"ECB.camera.DVDD_1V2","x":-5.08569,"y":-0.95672},
      #|{"number":"A8","net":"","x":-5.08569,"y":-1.75671},
      #|{"number":"A9","net":"ECB.camera.NetC27_1","x":-5.08569,"y":-2.55671},
      #|{"number":"B3","net":"ECB.camera.GND","x":-4.28569,"y":2.24328},
      #|{"number":"B4","net":"ECB.camera.GND","x":-4.28569,"y":1.44328},
      #|{"number":"B5","net":"ECB.camera.GND","x":-4.28569,"y":0.64328},
      #|{"number":"B6","net":"ECB.camera.GND","x":-4.28569,"y":-0.15672},
      #|{"number":"B7","net":"ECB.camera.GND","x":-4.28569,"y":-0.95672},
      #|{"number":"B8","net":"","x":-4.28569,"y":-1.75671},
      #|{"number":"B9","net":"ECB.camera.GND","x":-4.28569,"y":-2.55671},
      #|{"number":"C1","net":"ECB.camera.DVDD_1V2","x":-3.48569,"y":3.84327},
      #|{"number":"C2","net":"ECB.camera.GND","x":-3.48569,"y":3.04328},
      #|{"number":"C3","net":"","x":-3.48569,"y":2.24328},
      #|{"number":"C4","net":"","x":-3.48569,"y":1.44328},
      #|{"number":"C5","net":"","x":-3.48569,"y":0.64328},
      #|{"number":"C6","net":"","x":-3.48569,"y":-0.15672},
      #|{"number":"C7","net":"","x":-3.48569,"y":-0.95672},
      #|{"number":"C8","net":"","x":-3.48569,"y":-1.75671},
      #|{"number":"C9","net":"","x":-3.48569,"y":-2.55671},
      #|{"number":"C10","net":"ECB.camera.GND","x":-3.48569,"y":-3.35671},
      #|{"number":"C11","net":"ECB.camera.NetC28_1","x":-3.48569,"y":-4.15671},
      #|{"number":"D1","net":"ECB.camera.GND","x":-2.68569,"y":3.84327},
      #|{"number":"D2","net":"ECB.camera.GND","x":-2.68569,"y":3.04328},
      #|{"number":"D3","net":"","x":-2.68569,"y":2.24328},
      #|{"number":"D4","net":"ECB.camera.GND","x":-2.68569,"y":1.44328},
      #|{"number":"D5","net":"ECB.camera.GND","x":-2.68569,"y":0.64328},
      #|{"number":"D6","net":"ECB.camera.GND","x":-2.68569,"y":-0.15672},
      #|{"number":"D7","net":"ECB.camera.GND","x":-2.68569,"y":-0.95672},
      #|{"number":"D8","net":"ECB.camera.GND","x":-2.68569,"y":-1.75671},
      #|{"number":"D9","net":"","x":-2.68569,"y":-2.55671},
      #|{"number":"D10","net":"ECB.camera.GND","x":-2.68569,"y":-3.35671},
      #|{"number":"D11","net":"ECB.camera.NetC29_1","x":-2.68569,"y":-4.15671},
      #|{"number":"E1","net":"ECB.camera.MIPI_CSI_D2N","x":-1.8857,"y":3.84327},
      #|{"number":"E2","net":"ECB.camera.MIPI_CSI_D2P","x":-1.8857,"y":3.04328},
      #|{"number":"E3","net":"","x":-1.88585,"y":2.24328},
      #|{"number":"E4","net":"ECB.camera.AVDD_2V8","x":-1.88585,"y":1.44328},
      #|{"number":"E5","net":"ECB.camera.AVDD_2V8","x":-1.88585,"y":0.64328},
      #|{"number":"E6","net":"ECB.camera.AVDD_2V8","x":-1.88585,"y":-0.15672},
      #|{"number":"E7","net":"ECB.camera.AVDD_2V8","x":-1.88585,"y":-0.95672},
      #|{"number":"E8","net":"ECB.camera.AVDD_2V8","x":-1.88585,"y":-1.75671},
      #|{"number":"E9","net":"","x":-1.88585,"y":-2.55671},
      #|{"number":"E10","net":"","x":-1.8857,"y":-3.35671},
      #|{"number":"E11","net":"","x":-1.8857,"y":-4.15671},
      #|{"number":"F1","net":"ECB.camera.MIPI_CSI_D0N","x":-1.0857,"y":3.84327},
      #|{"number":"F2","net":"ECB.camera.MIPI_CSI_D0P","x":-1.0857,"y":3.04328},
      #|{"number":"F10","net":"ECB.camera.GND","x":-1.0857,"y":-3.35671},
      #|{"number":"F11","net":"ECB.camera.DVDD_1V2","x":-1.0857,"y":-4.15671},
      #|{"number":"G1","net":"ECB.camera.GND","x":-0.2857,"y":3.84327},
      #|{"number":"G2","net":"ECB.camera.GND","x":-0.2857,"y":3.04328},
      #|{"number":"G10","net":"","x":-0.2857,"y":-3.35671},
      #|{"number":"G11","net":"ECB.camera.DOVDD_1V8","x":-0.2857,"y":-4.15671},
      #|{"number":"H1","net":"ECB.camera.MIPI_CSI_CLKN","x":0.5143,"y":3.84327},
      #|{"number":"H2","net":"ECB.camera.MIPI_CSI_CLKP","x":0.5143,"y":3.04328},
      #|{"number":"H10","net":"ECB.camera.NetR2_2","x":0.5143,"y":-3.35671},
      #|{"number":"H11","net":"ECB.camera.NetC30_2","x":0.5143,"y":-4.15671},
      #|{"number":"J1","net":"ECB.camera.GND","x":1.3143,"y":3.84327},
      #|{"number":"J2","net":"ECB.camera.GND","x":1.3143,"y":3.04328},
      #|{"number":"J10","net":"ECB.camera.NetR3_2","x":1.3143,"y":-3.35671},
      #|{"number":"J11","net":"ECB.camera.IMX415_I2C_SDA","x":1.3143,"y":-4.15671},
      #|{"number":"K1","net":"ECB.camera.MIPI_CSI_D1N","x":2.1143,"y":3.84327},
      #|{"number":"K2","net":"ECB.camera.MIPI_CSI_D1P","x":2.1143,"y":3.04328},
      #|{"number":"K3","net":"","x":2.11445,"y":2.24328},
      #|{"number":"K4","net":"","x":2.11445,"y":1.44328},
      #|{"number":"K5","net":"ECB.camera.AVDD_2V8","x":2.11445,"y":0.64328},
      #|{"number":"K6","net":"","x":2.11445,"y":-0.15672},
      #|{"number":"K7","net":"ECB.camera.AVDD_2V8","x":2.11445,"y":-0.95672},
      #|{"number":"K8","net":"ECB.camera.AVDD_2V8","x":2.11445,"y":-1.75671},
      #|{"number":"K9","net":"","x":2.11445,"y":-2.55671},
      #|{"number":"K10","net":"ECB.camera.IMX415_I2C_SCL","x":2.1143,"y":-3.35671},
      #|{"number":"K11","net":"","x":2.1143,"y":-4.15671},
      #|{"number":"L1","net":"ECB.camera.MIPI_CSI_D3N","x":2.91429,"y":3.84327},
      #|{"number":"L2","net":"ECB.camera.MIPI_CSI_D3P","x":2.91429,"y":3.04328},
      #|{"number":"L3","net":"","x":2.91429,"y":2.24328},
      #|{"number":"L4","net":"","x":2.91429,"y":1.44328},
      #|{"number":"L5","net":"ECB.camera.GND","x":2.91429,"y":0.64328},
      #|{"number":"L6","net":"","x":2.91429,"y":-0.15672},
      #|{"number":"L7","net":"ECB.camera.GND","x":2.91429,"y":-0.95672},
      #|{"number":"L8","net":"ECB.camera.GND","x":2.91429,"y":-1.75671},
      #|{"number":"L9","net":"","x":2.91429,"y":-2.55671},
      #|{"number":"L10","net":"","x":2.91429,"y":-3.35671},
      #|{"number":"L11","net":"","x":2.91429,"y":-4.15671},
      #|{"number":"M1","net":"ECB.camera.GND","x":3.71429,"y":3.84327},
      #|{"number":"M2","net":"ECB.camera.GND","x":3.71429,"y":3.04328},
      #|{"number":"M3","net":"","x":3.71429,"y":2.24328},
      #|{"number":"M4","net":"","x":3.71429,"y":1.44328},
      #|{"number":"M5","net":"","x":3.71429,"y":0.64328},
      #|{"number":"M6","net":"","x":3.71429,"y":-0.15672},
      #|{"number":"M7","net":"","x":3.71429,"y":-0.95672},
      #|{"number":"M8","net":"","x":3.71429,"y":-1.75671},
      #|{"number":"M9","net":"","x":3.71429,"y":-2.55671},
      #|{"number":"M10","net":"ECB.camera.GND","x":3.71429,"y":-3.35671},
      #|{"number":"M11","net":"ECB.camera.NetR1_2","x":3.71429,"y":-4.15671},
      #|{"number":"N3","net":"ECB.camera.GND","x":4.51429,"y":2.24328},
      #|{"number":"N4","net":"ECB.camera.GND","x":4.51429,"y":1.44328},
      #|{"number":"N5","net":"ECB.camera.GND","x":4.51429,"y":0.64328},
      #|{"number":"N6","net":"ECB.camera.GND","x":4.51429,"y":-0.15672},
      #|{"number":"N7","net":"ECB.camera.GND","x":4.51429,"y":-0.95672},
      #|{"number":"N8","net":"ECB.camera.GND","x":4.51429,"y":-1.75671},
      #|{"number":"N9","net":"ECB.camera.GND","x":4.51429,"y":-2.55671},
      #|{"number":"P3","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":2.24328},
      #|{"number":"P4","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":1.44328},
      #|{"number":"P5","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":0.64328},
      #|{"number":"P6","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":-0.15672},
      #|{"number":"P7","net":"ECB.camera.DOVDD_1V8","x":5.31429,"y":-0.95672},
      #|{"number":"P8","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":-1.75671},
      #|{"number":"P9","net":"ECB.camera.DVDD_1V2","x":5.31429,"y":-2.55671}]}
      #|,
      #|{"id":"ECB.camera.FPC1","value":"ZX-0.5FPC-2H-HFJ24P","footprint":"FPC-SMD_24P-P0.50_ZX-0.5FPC-2H-HFJ24P","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"connector","pins":[{"number":"1","net":"ECB.camera.VDD_5V","x":5.75,"y":-2.15155},
      #|{"number":"2","net":"ECB.camera.VDD_5V","x":5.25,"y":-2.15155},
      #|{"number":"3","net":"ECB.camera.VDD_5V","x":4.75,"y":-2.15155},
      #|{"number":"4","net":"ECB.camera.GND","x":4.25,"y":-2.15155},
      #|{"number":"5","net":"ECB.camera.I2C_SDA","x":3.75,"y":-2.15155},
      #|{"number":"6","net":"ECB.camera.I2C_SCL","x":3.25001,"y":-2.15155},
      #|{"number":"7","net":"ECB.camera.MIPI_CSI_D1P","x":2.75001,"y":-2.15155},
      #|{"number":"8","net":"ECB.camera.MIPI_CSI_D1N","x":2.25001,"y":-2.15155},
      #|{"number":"9","net":"ECB.camera.MIPI_CSI_CLKP","x":1.75001,"y":-2.15155},
      #|{"number":"10","net":"ECB.camera.MIPI_CSI_CLKN","x":1.25001,"y":-2.15155},
      #|{"number":"11","net":"ECB.camera.MIPI_CSI_D0P","x":0.75001,"y":-2.15155},
      #|{"number":"12","net":"ECB.camera.MIPI_CSI_D0N","x":0.25001,"y":-2.15155},
      #|{"number":"13","net":"","x":-0.24999,"y":-2.15155},
      #|{"number":"14","net":"","x":-0.74999,"y":-2.15155},
      #|{"number":"15","net":"ECB.camera.PWDN","x":-1.24999,"y":-2.15155},
      #|{"number":"16","net":"ECB.camera.MIPI_CSI_D2P","x":-1.74998,"y":-2.15155},
      #|{"number":"17","net":"ECB.camera.MIPI_CSI_D2N","x":-2.24998,"y":-2.15155},
      #|{"number":"18","net":"ECB.camera.GND","x":-2.74998,"y":-2.15155},
      #|{"number":"19","net":"ECB.camera.MIPI_CSI_D3P","x":-3.24998,"y":-2.15155},
      #|{"number":"20","net":"ECB.camera.MIPI_CSI_D3N","x":-3.74998,"y":-2.15155},
      #|{"number":"21","net":"ECB.camera.GND","x":-4.24998,"y":-2.15155},
      #|{"number":"22","net":"ECB.camera.RSTn","x":-4.74998,"y":-2.15155},
      #|{"number":"23","net":"ECB.camera.GND","x":-5.24998,"y":-2.15155},
      #|{"number":"24","net":"ECB.camera.GND","x":-5.74998,"y":-2.15155},
      #|{"number":"25","net":"ECB.camera.GND","x":-7.44997,"y":0.94842},
      #|{"number":"26","net":"ECB.camera.GND","x":7.44997,"y":0.9485}]}
      #|,
      #|{"id":"ECB.camera.C33","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.2V8","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C19","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R6","value":"44.2K","footprint":"R0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC26_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C44","value":"NC","footprint":"C0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC44_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.L1","value":"2.2uH","footprint":"NR2520","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.camera.NetL1_1","x":-0.825,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_3V3","x":0.825,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_84 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.Q1","value":"2SK3018","footprint":"SOT-23-3_L2.9-W1.3-P1.90-LS2.4-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.DOVDD_1V8","x":431.59647,"y":422.5138},
      #|{"number":"2","net":"ECB.camera.IMX415_I2C_SDA","x":431.59647,"y":420.61378},
      #|{"number":"3","net":"ECB.camera.I2C_SDA","x":429.59658,"y":421.56379}]}
      #|,
      #|{"id":"ECB.camera.C26","value":"22pf","footprint":"C0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.AVDD_3V3","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC26_2","x":0.44999,"y":0}]}
      #|,
      #|{"id":"ECB.camera.U5","value":"XC6221A182MR-G","footprint":"SOT-23-5_L3.0-W1.7-P0.95-LS2.8-BR","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.VDD_3V3","x":1.29994,"y":0.94993},
      #|{"number":"2","net":"ECB.camera.GND","x":1.29999,"y":-0.00003},
      #|{"number":"3","net":"ECB.camera.NetC49_2","x":1.30005,"y":-0.94999},
      #|{"number":"4","net":"ECB.camera.NetC50_2","x":-1.29995,"y":-0.95014},
      #|{"number":"5","net":"ECB.camera.DVDD_1V2","x":-1.30005,"y":0.94978}]}
      #|,
      #|{"id":"ECB.camera.X1","value":"80M","footprint":"OSC-3225-4P","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"","x":-1.05,"y":0.85},
      #|{"number":"2","net":"ECB.camera.GND","x":1.05,"y":0.85},
      #|{"number":"3","net":"ECB.camera.NetR1_1","x":1.05,"y":-0.85},
      #|{"number":"4","net":"ECB.camera.DOVDD_1V8","x":-1.05,"y":-0.85}]}
      #|,
      #|{"id":"ECB.camera.C31","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C21","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R4","value":"10K","footprint":"R0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.NetC25_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_5V","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R18","value":"10K","footprint":"R0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.IMX415_RESET","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R17","value":"10K","footprint":"R0402_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.RSTn","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.D1","value":"RB521S30","footprint":"SOD-323","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"semiconductor","pins":[{"number":"1","net":"ECB.camera.IMX415_RESET","x":-1.4,"y":0},
      #|{"number":"2","net":"ECB.camera.RSTn","x":1.4,"y":0}]}
      #|,
      #|{"id":"ECB.camera.FB3","value":"100R@100MHz","footprint":"FB0603","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.camera.2V8","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C45","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C47","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Top","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C12","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C2","value":"1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C3","value":"1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_85 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.C32","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C11","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C18","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_5V","x":0.44999,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C36","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C15","value":"4.7uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R5","value":"200K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.NetC26_2","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R16","value":"NC","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.PWDN","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC49_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C50","value":"NC","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC50_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R8","value":"1K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.DOVDD_1V8","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC37_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C25","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC25_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C49","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC49_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C46","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C23","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C38","value":"NC","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC38_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C1","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C6","value":"1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_86 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.FB2","value":"100R@100MHz","footprint":"FB0603","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.GND","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C16","value":"4.7uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C22","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C24","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C27","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.NetC27_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R12","value":"4.7K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.IMX415_I2C_SDA","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C34","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.2V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R3","value":"10K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetR3_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C9","value":"1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C29","value":"4.7uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.NetC29_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C5","value":"10nf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C37","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC37_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C28","value":"10uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.NetC28_1","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.GND","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C43","value":"1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC43_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R15","value":"1K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.VDD_3V3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC49_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R9","value":"1K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.VDD_3V3","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC43_2","x":0.42501,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_87 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.C30","value":"NC","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC30_2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C20","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C40","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C13","value":"10nf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45001,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.44999,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C10","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R10","value":"4.7K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.I2C_SDA","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R14","value":"NC","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.PWDN","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC43_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C4","value":"4.7uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R11","value":"4.7K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.I2C_SCL","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C7","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C14","value":"4.7uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.FB1","value":"100R@100MHz","footprint":"FB0603","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"inductor","pins":[{"number":"1","net":"ECB.camera.AVDD_3V3","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.VDD_3V3","x":0.725,"y":0}]}
      #|,
      #|{"id":"ECB.camera.C8","value":"0.1uf","footprint":"C0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.45002,"y":0},
      #|{"number":"2","net":"ECB.camera.DVDD_1V2","x":0.44998,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R2","value":"10K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetR2_2","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R13","value":"4.7K","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.IMX415_I2C_SCL","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.DOVDD_1V8","x":0.425,"y":0}]}
      #|,
      #|{"id":"ECB.camera.R7","value":"100R","footprint":"R0402_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"resistor","pins":[{"number":"1","net":"ECB.camera.IMX415_RESET","x":-0.425,"y":0},
      #|{"number":"2","net":"ECB.camera.NetC30_2","x":0.425,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_chunk_88 : Array[HardwareComponent] = try! @json.from_json(
  @json.parse(
    (
      #|[
      #|{"id":"ECB.camera.C35","value":"22uf","footprint":"C0603_L","side":"IMX415 camera · Bottom","group":3,"source":"ECB PCB source · SuperPixelElectronics","kind":"capacitor","pins":[{"number":"1","net":"ECB.camera.GND","x":-0.725,"y":0},
      #|{"number":"2","net":"ECB.camera.AVDD_2V8","x":0.725,"y":0}]}
      #|]
    ),
  ),
)

///|
let ecb_component_data : Array[HardwareComponent] = [
  ..ecb_chunk_0, ..ecb_chunk_1, ..ecb_chunk_2, ..ecb_chunk_3, ..ecb_chunk_4, ..ecb_chunk_5,
  ..ecb_chunk_6, ..ecb_chunk_7, ..ecb_chunk_8, ..ecb_chunk_9, ..ecb_chunk_10, ..ecb_chunk_11,
  ..ecb_chunk_12, ..ecb_chunk_13, ..ecb_chunk_14, ..ecb_chunk_15, ..ecb_chunk_16,
  ..ecb_chunk_17, ..ecb_chunk_18, ..ecb_chunk_19, ..ecb_chunk_20, ..ecb_chunk_21,
  ..ecb_chunk_22, ..ecb_chunk_23, ..ecb_chunk_24, ..ecb_chunk_25, ..ecb_chunk_26,
  ..ecb_chunk_27, ..ecb_chunk_28, ..ecb_chunk_29, ..ecb_chunk_30, ..ecb_chunk_31,
  ..ecb_chunk_32, ..ecb_chunk_33, ..ecb_chunk_34, ..ecb_chunk_35, ..ecb_chunk_36,
  ..ecb_chunk_37, ..ecb_chunk_38, ..ecb_chunk_39, ..ecb_chunk_40, ..ecb_chunk_41,
  ..ecb_chunk_42, ..ecb_chunk_43, ..ecb_chunk_44, ..ecb_chunk_45, ..ecb_chunk_46,
  ..ecb_chunk_47, ..ecb_chunk_48, ..ecb_chunk_49, ..ecb_chunk_50, ..ecb_chunk_51,
  ..ecb_chunk_52, ..ecb_chunk_53, ..ecb_chunk_54, ..ecb_chunk_55, ..ecb_chunk_56,
  ..ecb_chunk_57, ..ecb_chunk_58, ..ecb_chunk_59, ..ecb_chunk_60, ..ecb_chunk_61,
  ..ecb_chunk_62, ..ecb_chunk_63, ..ecb_chunk_64, ..ecb_chunk_65, ..ecb_chunk_66,
  ..ecb_chunk_67, ..ecb_chunk_68, ..ecb_chunk_69, ..ecb_chunk_70, ..ecb_chunk_71,
  ..ecb_chunk_72, ..ecb_chunk_73, ..ecb_chunk_74, ..ecb_chunk_75, ..ecb_chunk_76,
  ..ecb_chunk_77, ..ecb_chunk_78, ..ecb_chunk_79, ..ecb_chunk_80, ..ecb_chunk_81,
  ..ecb_chunk_82, ..ecb_chunk_83, ..ecb_chunk_84, ..ecb_chunk_85, ..ecb_chunk_86,
  ..ecb_chunk_87, ..ecb_chunk_88,
]

///|
pub fn ecb_components() -> Array[HardwareComponent] {
  ecb_component_data
}
