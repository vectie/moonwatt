///|
/// Published part identities only. A catalog entry does not certify the land
/// pattern, fitted board, DC bias, sourcing availability or an RF match.
#derive(Eq, ToJson)
pub(all) struct Offer {
  mpn : String
  rating : String
  url : String
}

///|
let catalog : Map[String, Offer] = {
  "0201/470R": {
    mpn: "RC0201FR-07470RL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0201FR-07470RL/5280549",
  },
  "0201/2.2M": {
    mpn: "RC0201FR-072M2L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0201FR-072M2L/5917068",
  },
  "0201/0R": {
    mpn: "RC0201JR-070RL",
    rating: "Jumper",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0201JR-070RL/1948898",
  },
  "0402/22R": {
    mpn: "RC0402FR-0722RL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0722RL/729509",
  },
  "0402/100K": {
    mpn: "RC0402FR-07100KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-07100KL/729473",
  },
  "0402/2.2K": {
    mpn: "RC0402FR-072K2L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-072K2L/726553",
  },
  "0402/33R": {
    mpn: "RC0402FR-0733RL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0733RL/726593",
  },
  "0402/0R": {
    mpn: "RC0402JR-070RL",
    rating: "Jumper",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402JR-070RL/726406",
  },
  "0402/47K": {
    mpn: "RC0402FR-0747KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0747KL/729563",
  },
  "0402/20K": {
    mpn: "RC0402FR-0720KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0720KL/726557",
  },
  "0402/1K": {
    mpn: "RC0402FR-071KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-071KL/726513",
  },
  "0402/5.1K": {
    mpn: "RC0402FR-075K1L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-075K1L/726624",
  },
  "0402/2.49K": {
    mpn: "RC0402FR-072K49L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-072K49L/2827582",
  },
  "0402/1.8K": {
    mpn: "RC0402FR-071K8L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-071K8L/726520",
  },
  "0402/2.2Ω": {
    mpn: "RC0402FR-072R2L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-072R2L/1037147",
  },
  "0402/1.2K": {
    mpn: "RC0402FR-071K2L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-071K2L/729464",
  },
  "0402/150K": {
    mpn: "RC0402FR-07150KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-07150KL/729489",
  },
  "0402/200K": {
    mpn: "RC0402FR-07200KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-07200KL/729505",
  },
  "0402/27K": {
    mpn: "RC0402FR-0727KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0727KL/726574",
  },
  "0402/44.2K": {
    mpn: "RC0402FR-0744K2L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0744K2L/5281023",
  },
  "0402/10K": {
    mpn: "RC0402FR-0710KL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-0710KL/726523",
  },
  "0402/4.7K": {
    mpn: "RC0402FR-074K7L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-074K7L/2828199",
  },
  "0402/330R": {
    mpn: "RC0402FR-07330RL",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0402FR-07330RL/726594",
  },
  "0603/3.65M": {
    mpn: "RC0603FR-073M65L",
    rating: "1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RC0603FR-073M65L/5918338",
  },
  // Viking AR02 ordering codes. Confirm availability before release.
  "0402/36k 0.1%": {
    mpn: "AR02BTC3602",
    rating: "0.1% 25ppm/K · series code",
    url: "https://www.viking.com.tw/Templates/att/AR_REV_E3-171110.pdf?lng=en#page=1",
  },
  "0402/54k 0.1%": {
    mpn: "AR02BTC5402",
    rating: "0.1% 25ppm/K · series code",
    url: "https://www.viking.com.tw/Templates/att/AR_REV_E3-171110.pdf?lng=en#page=1",
  },
  "0402/22nF": {
    mpn: "C0402C223K4RACTU",
    rating: "16V X7R 10%",
    url: "https://yageogroup.com/download/specsheet/C0402C223K4RACTU#page=1",
  },
  "0402/15k 0.1%": {
    mpn: "RT0402BRD0715KL",
    rating: "0.1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RT0402BRD0715KL/5252416",
  },
  "0402/10k 0.1%": {
    mpn: "RT0402BRD0710KL",
    rating: "0.1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RT0402BRD0710KL/5138794",
  },
  "0402/18000R": {
    mpn: "RT0402BRD0718KL",
    rating: "0.1%",
    url: "https://www.digikey.com/en/products/detail/yageo/RT0402BRD0718KL/1069077",
  },
  "0402/36000R": {
    mpn: "RT0402BRD0736KL",
    rating: "0.1%",
    url: "https://www.yageogroup.com/component-documentation/download/specsheet/RT0402BRD0736KL#page=1",
  },
  "0402/162000R": {
    mpn: "RT0402BRD07162KL",
    rating: "0.1%",
    url: "https://canada.newark.com/yageo/rt0402brd07162kl/chip-res-smd-162k-0-1-63mw/dp/58AK3635",
  },
  "0201/100nF": {
    mpn: "GRM033R61A104KE15D",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM033R61A104KE15D/2269163",
  },
  "0201/220nF": {
    mpn: "GRM033R60J224KE90D",
    rating: "6.3V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM033R60J224KE90D/7602069",
  },
  "0201/1uF": {
    mpn: "GRM033R61A105ME15D",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM033R61A105ME15D/5877389",
  },
  "0402/12pF": {
    mpn: "GRM1555C1H120JA01D",
    rating: "50V C0G",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H120JA01D/3721281",
  },
  "0402/22pF": {
    mpn: "GRM1555C1H220JA01D",
    rating: "50V C0G",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H220JA01D/3175200",
  },
  "0402/30pF": {
    mpn: "GRM1555C1H300JA01D",
    rating: "50V C0G",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H300JA01D/3693845",
  },
  "0402/100pF": {
    mpn: "GRM1555C1H101JA01D",
    rating: "50V C0G",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H101JA01D/3693829",
  },
  "0402/220pF": {
    mpn: "GRM1555C1H221JA01D",
    rating: "50V C0G",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM1555C1H221JA01D/587204",
  },
  "0402/100nF": {
    mpn: "GRM155R71E104KE14D",
    rating: "25V X7R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM155R71E104KE14D/4905173",
  },
  "0402/220nF": {
    mpn: "CL05A224KA5NNNC",
    rating: "25V X5R",
    url: "https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL05A224KA5NNNC/3887113",
  },
  "0402/470nF": {
    mpn: "GRM155R61A474KE15D",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM155R61A474KE15D/702805",
  },
  "0402/1uF": {
    mpn: "GRM155R61A105KE15D",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics-north-america/GRM155R61A105KE15D/490-3890-1-ND/965932",
  },
  "0402/4.7uF": {
    mpn: "CL05A475MP7NRB8",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL05A475MP7NRB8/5961303",
  },
  "0603/100nF": {
    mpn: "GRM188R71H104KA93D",
    rating: "50V X7R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics-north-america/GRM188R71H104KA93D/490-1519-1-ND/587854",
  },
  "0603/1uF": {
    mpn: "GRM188R61E105KA12D",
    rating: "25V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM188R61E105KA12D/965911",
  },
  "0603/10uF": {
    mpn: "GRM188R61A106KE69D",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM188R61A106KE69D/5027559",
  },
  "0603/22uF": {
    mpn: "GRM188R60J226MEA0D",
    rating: "6.3V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM188R60J226MEA0D/4280542",
  },
  "0805/1uF@low": {
    mpn: "MSASE219SB7105KTNA01",
    rating: "16V X7R 10% 0.95mm max",
    url: "https://ds.yuden.co.jp/TYCOMPAS/ap/sm/detail?pn=MSASE219SB7105KTNA01&u=M",
  },
  "0805/10uF": {
    mpn: "GRM21BR61A106KE19L",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM21BR61A106KE19L/586719",
  },
  "0805/22uF": {
    mpn: "GRM21BR61A226ME44L",
    rating: "10V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM21BR61A226ME44L/4905527",
  },
  "0805/22uF@12": {
    mpn: "GRM21BR61E226ME44L",
    rating: "25V X5R",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/GRM21BR61E226ME44L/4905535",
  },
  "0805/22uF@low": {
    mpn: "CL21A226KPCLRNC",
    rating: "10V X5R 0.95mm max",
    url: "https://www.digikey.com/en/products/detail/samsung-electro-mechanics/CL21A226KPCLRNC/5961270",
  },
  "0805/47uF": {
    mpn: "CL21A476MQCLRNC",
    rating: "6.3V X5R 0.95mm max",
    url: "https://media.digikey.com/pdf/Data%20Sheets/Samsung%20PDFs/CL21A476MQCLRNC_Spec.pdf#page=1",
  },
  "0402/2nH": {
    mpn: "LQG15HS2N0S02D",
    rating: "900mA 100mΩ max",
    url: "https://www.digikey.com/en/products/detail/murata-electronics/LQG15HS2N0S02D/1795312",
  },
  "XO3225/16 MHz": {
    mpn: "ASE-16.000MHZ-L-C-T",
    rating: "3.3V CMOS ±50ppm",
    url: "https://www.digikey.com/en/products/detail/abracon-llc/ASE-16-000MHZ-L-C-T/16358543",
  },
  "XO3225/50 MHz": {
    mpn: "ASE-50.000MHZ-L-C-T",
    rating: "3.3V CMOS ±50ppm",
    url: "https://www.digikey.com/en/products/detail/abracon-llc/ASE-50-000MHZ-L-C-T/1236894",
  },
  "XTAL3225/40 MHz": {
    mpn: "ABM8-40.000MHZ-10-1-U-T",
    rating: "CL 10pF ±10ppm",
    url: "https://www.digikey.com/en/products/detail/abracon-llc/ABM8-40-000MHZ-10-1-U-T/1236999",
  },
  "Coax/External antenna": {
    mpn: "U.FL-R-SMT-1(10)",
    rating: "U.FL 50Ω",
    url: "https://www.digikey.com/en/products/detail/hirose-electric-co-ltd/U-FL-R-SMT-1-10/2391570",
  },
}

///|
/// Maximum body thickness (µm) for screened MLCC choices.
/// Other package heights have not been screened. See the URLs above.
let screened_heights : Map[String, Int32] = {
  "MSASE219SB7105KTNA01": 950,
  "C0402C223K4RACTU": 550,
  "GRM21BR61E226ME44L": 1450,
  "GRM21BR61A226ME44L": 1450,
  "CL21A226KPCLRNC": 950,
  "CL21A476MQCLRNC": 950,
}
