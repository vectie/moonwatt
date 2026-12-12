import * as MoonRend from './moonrend-v1.mjs';
import { loadBoard } from './board-glb.js';
import placements from './elf-placements.json';
import { coreModule, antennaPanel } from './elf-accessories.js';
import { cadFinish, electronics } from './electronics-materials.js';
import { componentBody } from './component-geometry.js';

// Carrier: Altium ELF 2 V1.2.PcbDoc → KiCad 10.0.8 → GLB.
// One scene unit = 25 mm; rotate the engineering view to match board.jpg.
const scale = .04, center = [148.501105, 105.0036], deck = .13;
const xy = (x, y) => [(center[0] - x) * scale, (center[1] - y) * scale];
// A footprint origin can be several millimetres from its actual land.
function padXY(component, pad) {
  const angle = Number(component.at[3] || 0) * Math.PI / 180;
  const px = Number(pad.at[1]), py = Number(pad.at[2]);
  return xy(
    Number(component.at[1]) + px * Math.cos(angle) + py * Math.sin(angle),
    Number(component.at[2]) - px * Math.sin(angle) + py * Math.cos(angle)
  );
}
const byRef = Object.fromEntries(placements.map(p => [p.ref, p]));
let carrierPromise;
function carrier() {
  return carrierPromise ||= loadBoard('elf-carrier').then(scene => {
      scene.traverse(o => {
        if (!o.isMesh) return;
        o.material=Array.isArray(o.material)?o.material.map(cadFinish):cadFinish(o.material);
      });
      return scene;
    });
}

function partFor(ref) {
  if (['P13', 'P8', 'P22'].includes(ref)) return 1;
  if (ref === 'P26') return 3;
  if (ref === 'P28') return 4;
  if (['P1', 'P2', 'P3', 'P4', 'P14', 'P15', 'P16'].includes(ref)) return 5;
  if (/^K[123]$/.test(ref) || ['P5', 'P7', 'P10', 'P17', 'P18'].includes(ref)) return 6;
  return 2;
}

export function createElfBoard(h, pins, pickables, endpoints) {
  const { box, cylinder, material, group, dark, metal, gold } = h;
  const root = new MoonRend.Group(), parts = Array.from({length:8},(_,i)=>group(root,i,[]));
  root.userData.parts = parts;
  root.userData.components = Object.create(null);
  const registry=root.userData.components, pcb=new MoonRend.Group(); pcb.userData.component='PCB'; root.add(pcb); registry.PCB=pcb;
  root.userData.padPosition=endpoint=>{
    const [ref,number]=endpoint.split(':'), boundary=/^CORE\.J[1-4]$/.test(ref);
    const c=byRef[boundary?ref.replace('CORE.J','P'):ref], pad=c?.pads.find(p=>p.number===number);
    if(!pad) return null;
    const [sx,sz]=padXY(c,pad);
    if(boundary) {
      return parts[0].localToWorld(new MoonRend.Vector3(sx-.08,.183,sz+.08));
    }
    root.updateWorldMatrix(true,false);
    return root.localToWorld(new MoonRend.Vector3(sx,c.layer==='B.Cu'?deck-.015:deck+.028,sz));
  };
  root.userData.netPads=net=>placements.flatMap(c=>c.pads.filter(p=>p.net===net&&p.number).flatMap(p=>
    /^P[1-4]$/.test(c.ref)?[`${c.ref}:${p.number}`,`${c.ref.replace('P','CORE.J')}:${p.number}`]:[`${c.ref}:${p.number}`]));
  root.userData.labelText = 'ELF 2 V1.2 / CAD CARRIER';
  root.userData.elfCad = true;
  coreModule(h,parts[0]); antennaPanel(h,parts[7]);
  const inferred=new MoonRend.Group(); parts[0].add(inferred);
  const inferredMaterial=new MoonRend.LineBasicMaterial({color:0xda9b32,depthTest:false});
  const cpu=registry['CORE.RK3588'];
  for(const id of ['CORE.RAM1','CORE.RAM2','CORE.EMMC','CORE.PMIC']) {
    const target=registry[id]; if(!cpu||!target)continue;
    const a=cpu.position.clone(), b=target.position.clone(); a.y=.49;b.y=.49;
    const dashes=[], length=a.distanceTo(b);
    for(let start=0; start<length; start+=.095) {
      dashes.push(a.clone().lerp(b,start/length),a.clone().lerp(b,Math.min((start+.055)/length,1)));
    }
    const line=new MoonRend.LineSegments(new MoonRend.BufferGeometry().setFromPoints(dashes),inferredMaterial);
    line.userData.endpoints=['CORE.RK3588',id];
    line.renderOrder=8;inferred.add(line);
  }
  root.userData.updateLinks=data=>{
    inferred.visible=!!data.elf_hypothesis;
    const removed=new Set((data.hardware_edits||[]).filter(e=>!e.enabled).map(e=>e.id));
    for(const line of inferred.children)line.visible=line.userData.endpoints.every(id=>!removed.has(id));
  };

  // Missing STEP bodies use their real footprint center, side and rotation.
  for (const p of placements.filter(p => p.models.length===0)) {
    const hole = p.footprint.includes('HOLE') && p.pads.length > 0;
    const [x,z] = hole ? padXY(p,p.pads[0]) : xy(Number(p.at[1]),Number(p.at[2]));
    const g = new MoonRend.Group(); g.position.set(x,deck+.025,z); g.rotation.y=Number(p.at[3]||0)*Math.PI/180;
    if(p.layer==='B.Cu') { g.position.y=deck-.015; g.rotation.x=Math.PI; }
    parts[partFor(p.ref)].add(g);
    g.userData.component=p.ref; registry[p.ref]=g;
    if(hole) {
      const pad=p.pads[0], outer=Number(pad.size[1]||3.2)*scale/2, inner=Number(pad.drill[1]||2)*scale/2;
      const ring=new MoonRend.Mesh(new MoonRend.TorusGeometry((outer+inner)/2,Math.max(.002,(outer-inner)/2),6,24),gold);
      ring.rotation.x=-Math.PI/2; g.add(ring);
    } else if (/^P[1234]$/.test(p.ref)) {
      box(g,.88,.052,.12,0,.026,0,electronics.plastic,.003);
      box(g,.82,.023,.045,0,.058,0,dark,.002);
      for(let n=0;n<50;n++) for(const s of [-1,1]) box(g,.006,.006,.022,-.392+n*.016,.059,s*.04,gold,0);
    } else if (/^K[123]$/.test(p.ref)) {
      box(g,.18,.06,.16,0,.03,0,metal,.006); cylinder(g,.045,.035,0,.077,0,electronics.plastic);
    } else if (p.ref==='P17'||p.ref==='P18') {
      const hdmi=p.ref==='P17', w=hdmi?.59:.35, d=hdmi?.5:.32;
      box(g,w,.17,d,0,.085,0,metal,.014);
      box(g,w*.79,.10,.012,0,.08,d*.51,dark,.009);
      box(g,w*.62,.024,.022,0,.08,d*.54,electronics.ic,.003);
    } else if (p.ref.startsWith('P')) {
      const xs=p.pads.map(p=>Number(p.at[1])), zs=p.pads.map(p=>Number(p.at[2]));
      const w=Math.max(3,Math.max(...xs)-Math.min(...xs)+2)*scale;
      const d=Math.max(3,Math.max(...zs)-Math.min(...zs)+2)*scale;
      box(g,w,.10,d,0,.05,0,electronics.plastic,.004);
      box(g,w*.78,.04,d*.55,0,.10,0,electronics.ic,.002);
    } else if(!p.ref.startsWith('M')) {
      const tiny=/0201/.test(p.footprint), ic=/^[UQ]/.test(p.ref);
      const xs=p.pads.map(p=>Number(p.at[1])), zs=p.pads.map(p=>Number(p.at[2]));
      const width=ic?Math.max(1.2,Math.max(...xs)-Math.min(...xs)):tiny?.6:1;
      const depth=ic?Math.max(1.2,Math.max(...zs)-Math.min(...zs)):tiny?.3:.5;
      componentBody(h,g,{id:p.ref,kind:ic?'qfn':p.ref.startsWith('C')?'capacitor':'resistor',width,depth,height:ic?1:tiny?.3:.5});
    }
  }

  const pinGroup = new MoonRend.Group(); parts[3].add(pinGroup); root.userData.pinGroup=pinGroup;
  const header=byRef.P26;
  for(const pin of pins) {
    const pad=header.pads.find(p=>p.number===pin.label.replace('P','')); if(!pad) continue;
    const [x,z]=padXY(header,pad);
    const dot=cylinder(pinGroup,.035,.025,x,deck+.39,z,material(pin.role==='ground'?0x596776:pin.role==='power'?0xe2a462:0x8ba7fa,.4));
    dot.userData.pin=pin.id; dot.userData.land='P26:'+pad.number; pickables.push(dot); endpoints[pin.id]={object:dot};
  }

  carrier().then(source => {
    if(root.userData.disposed) return;
    const copy=source.clone(true), parent=copy.getObjectByName('P26')?.parent;
    if(!parent) throw new Error('CAD reference nodes missing');
    const transform=new MoonRend.Matrix4().makeTranslation(center[0]*scale,deck,center[1]*scale)
      .multiply(new MoonRend.Matrix4().makeRotationY(Math.PI)).multiply(new MoonRend.Matrix4().makeScale(40,40,40));
    for(const child of [...parent.children]) {
      child.applyMatrix4(transform);
      child.traverse(o=>{if(o.isMesh){
        o.receiveShadow=true; o.castShadow=/^P\d+$/.test(child.name);
        if(['P13','P8','P22','P5','P10','P11','P9','P24'].includes(child.name)) {
          const steel=m=>(m===electronics.gold||m===electronics.ceramic)?electronics.metal:m;
          o.material=Array.isArray(o.material)?o.material.map(steel):steel(o.material);
        }
      }});
      if(byRef[child.name]) { child.userData.component=child.name; registry[child.name]=child; parts[partFor(child.name)].add(child); }
      else pcb.add(child);
    }
    root.userData.cadLoaded=true;
    document.dispatchEvent(new CustomEvent('elf-cad-status',{detail:'Carrier loaded from ELF V1.2 PCB source'}));
  }).catch(error=>{
    carrierPromise=undefined;
    root.userData.cadError=true;
    console.error('ELF CAD model:',error);
    document.dispatchEvent(new CustomEvent('elf-cad-status',{detail:'Carrier model could not load. Reload to retry.'}));
  });
  return root;
}
