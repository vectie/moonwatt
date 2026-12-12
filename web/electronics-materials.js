import * as MoonRend from './moonrend-v1.mjs';

const pbr = (color, metalness=0, roughness=.5) => new MoonRend.MeshStandardMaterial({color,metalness,roughness});
// Shared physical finishes for CAD and constructed components. Text labels use
// transparent glyph maps; no board or component photograph is used as a surface.
export const electronics = {
  pcb:pbr(0x08689e,.08,.56), edge:pbr(0x294b53,0,.85),
  ic:pbr(0x20272d,.06,.66), resistor:pbr(0x30343a,.04,.6),
  ceramic:pbr(0xaa9270,.05,.65), metal:pbr(0xa5afb8,.62,.35),
  silver:pbr(0xc2c6c9,.68,.35), gold:pbr(0xb7974e,.65,.38),
  plastic:pbr(0xd1d0c0,.02,.6), silk:pbr(0xe2e9e5,0,.85),
  led:pbr(0x48ad78,.05,.45),
};

const silver = new Set([1,2,7,10,13,14,18,20,24,25,28,30,34,36,38]);
const ceramic = new Set([3,8,11,15,19,27,31,33]);
export function cadFinish(material) {
  const index=Number(material.name.replace('mat_',''));
  if(index===43||index===44) return electronics.pcb;
  if(index===45) return electronics.edge;
  if(index===39||index===40||index===0) return electronics.gold;
  if(index===41||index===42) return electronics.silk;
  if(index===4||index===29) return electronics.plastic;
  if(index===16||index===17) return electronics.led;
  if(silver.has(index)) return electronics.metal;
  if(ceramic.has(index)) return electronics.ceramic;
  return electronics.ic;
}
