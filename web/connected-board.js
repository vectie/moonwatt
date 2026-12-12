import * as MoonRend from './moonrend-v1.mjs';
import prx from './prx100-board.json';
import s3 from './s3-board.json';
import { electronics as m } from './electronics-materials.js';
import { componentBody } from './component-geometry.js';

// These meshes are reconstructed geometry. Only the PRX100 schematic netlist
// and photo-matched S3 header labels are source connectivity. No ECB geometry.
const scale=.04;
function makePlate(parent,w,d,material,holes) {
  const shape=new MoonRend.Shape();const r=.11;
  shape.moveTo(-w/2+r,-d/2);shape.lineTo(w/2-r,-d/2);shape.quadraticCurveTo(w/2,-d/2,w/2,-d/2+r);
  shape.lineTo(w/2,d/2-r);shape.quadraticCurveTo(w/2,d/2,w/2-r,d/2);shape.lineTo(-w/2+r,d/2);
  shape.quadraticCurveTo(-w/2,d/2,-w/2,d/2-r);shape.lineTo(-w/2,-d/2+r);shape.quadraticCurveTo(-w/2,-d/2,-w/2+r,-d/2);
  for(const [x,z]of holes){const path=new MoonRend.Path();path.absarc(x,-z,.075,0,Math.PI*2,true);shape.holes.push(path);}
  const board=new MoonRend.Mesh(new MoonRend.ExtrudeGeometry(shape,{depth:.064,bevelEnabled:false,curveSegments:16}),material);
  board.rotation.x=-Math.PI/2;parent.add(board);board.receiveShadow=true;board.castShadow=true;
}

function body(h,parent,p) {
  const {box,cylinder,label}=h,[wm,dm,hm]=p.size,w=wm*scale,d=dm*scale,t=hm*scale;
  const id=p.component.id,g=new MoonRend.Group();g.userData.component=id;parent.add(g);
  const type=p.body;
  if(['resistor','capacitor','inductor','crystal','qfn','semiconductor'].includes(type)) {
    componentBody(h,g,{id,kind:type==='semiconductor'?'qfn':type,width:wm,depth:dm,height:hm,text:p.label});
  } else if(type==='bga'||type==='qfp') {
    box(g,w,t,d,0,t/2,0,m.ic,.01);
    cylinder(g,.018,.003,-w*.4,t+.003,-d*.4,m.silk);
    if(type==='qfp')for(let i=0;i<20;i++)for(const sign of[-1,1]){
      box(g,.014,.012,.035,(i/19-.5)*w*.9,.015,sign*d*.53,m.metal,0);
      box(g,.035,.012,.014,sign*w*.53,.015,(i/19-.5)*d*.9,m.metal,0);
    }
    label(g,p.label,0,t+.005,0,wm>20?.27:.15,'#9aa5ab');
    if(id==='PRX100.U7'){label(g,'ARTIX-7',0,t+.005,-d*.28,.25,'#9aa5ab');label(g,'XILINX',0,t+.005,d*.25,.15,'#9aa5ab');}
  } else if(['usb_a','usb_b','usb_c','hdmi','ethernet'].includes(type)) {
    box(g,w,t,d,0,t/2,0,m.metal,.014);
    const face=type==='usb_a'||type==='ethernet'?'side':'front';
    box(g,face==='side'?.006:w*.83,t*.69,face==='side'?d*.85:.008,face==='side'?w*.505:0,t*.48,face==='side'?0:d*.505,m.ic,.008);
    if(type==='usb_c') {box(g,w*.64,.025,.06,0,t*.5,d*.51,m.plastic,.003);for(let i=0;i<12;i++)box(g,.008,.008,.055,(i-5.5)*w*.045,t*.55,d*.52,m.gold,0);}
    if(type==='ethernet')for(const z of[-d*.32,d*.32])box(g,.025,.04,.06,w*.51,t*.75,z,m.gold,.003);
    if(type==='usb_a')box(g,.02,t*.22,d*.7,w*.515,t*.47,0,m.plastic,.002);
    if(type==='hdmi')box(g,w*.6,.02,.02,0,t*.5,d*.52,m.gold,.002);
  } else if(type==='header'||type==='pmod'||type==='slot') {
    box(g,w,t,d,0,t/2,0,m.ic,.006);
    if(type==='slot')box(g,w*.37,.008,d*.92,0,t+.001,0,m.ic,.002);
    else if(type==='header') {
      const n=p.component.pins.length,one=id.startsWith('S3.');
      for(let i=0;i<n;i++) {
        const x=one?0:(w>d?(Math.floor(i/2)-(n/2-1)/2)*.1016:(i%2-.5)*.1016);
        const z=one?(i-(n-1)/2)*.1016:(w>d?(i%2-.5)*.1016:(Math.floor(i/2)-(n/2-1)/2)*.1016);
        cylinder(g,.019,.01,x,t+.006,z,m.gold);box(g,.016,.12,.016,x,-.025,z,m.gold,0);
      }
    } else {
      const rows=w>d?6:2,cols=w>d?2:6;
      for(let i=0;i<rows;i++)for(let j=0;j<cols;j++)box(g,.018,.06,.018,(i-(rows-1)/2)*.1016,t*.4,(j-(cols-1)/2)*.1016,m.gold,0);
    }
  } else if(type==='button') {
    box(g,w,t*.55,d,0,t*.27,0,m.metal,.01);cylinder(g,Math.min(w,d)*.27,t*.55,0,t*.7,0,m.plastic);
  } else if(type==='slide'||type==='power_switch') {
    box(g,w,t,d,0,t/2,0,m.metal,.01);box(g,w*.7,.015,d*.8,0,t+.005,0,m.ic,.002);
    const knob=box(g,w*.56,.07,d*.35,0,t+.035,d*.2,m.ic,.005);g.userData.knob=knob;
  } else if(type==='led'||type==='rgb') {
    const glow=new MoonRend.MeshStandardMaterial({color:type==='rgb'?0xeeeeeb:0xb6c59a,emissive:0x000000,roughness:.33});
    box(g,w,t,d,0,t/2,0,glow,.009);g.userData.glow=glow;
    if(type==='rgb')cylinder(g,w*.32,.008,0,t+.006,0,m.silver);
  } else if(type==='segment') {
    box(g,w,t,d,0,t/2,0,m.plastic,.01);
    const digits=[];
    for(let n=0;n<6;n++){
      const digit=new MoonRend.Group();digit.position.x=(n-2.5)*w/6;digit.position.y=t+.008;g.add(digit);
      const mat=new MoonRend.MeshStandardMaterial({color:0x35151b,emissive:0x000000,roughness:.35});
      const bits=[];const dw=w/7.8,dh=d*.73;
      for(const [x,z,horiz]of[[0,-dh/2,true],[dw/2,-dh/4,false],[dw/2,dh/4,false],[0,dh/2,true],[-dw/2,dh/4,false],[-dw/2,-dh/4,false],[0,0,true]]){
        const segment=box(digit,horiz?dw*.8:dw*.13,.006,horiz?dw*.13:dh*.36,x,0,z,mat.clone(),.004);bits.push(segment.material);
      }
      digits.push(bits);
    }
    g.userData.digits=digits;
  } else if(type==='barrel') {
    box(g,w,t*.7,d*.9,0,t*.35,0,m.ic,.01);
    const shell=cylinder(g,w*.4,d,0,t*.6,0,m.ic);shell.rotation.x=Math.PI/2;
    const hole=cylinder(g,w*.26,.007,0,t*.6,-d*.51,m.silver);hole.rotation.x=Math.PI/2;
    const dark=cylinder(g,w*.2,.009,0,t*.6,-d*.52,m.ic);dark.rotation.x=Math.PI/2;
  } else if(type==='buzzer') {
    box(g,w,t*.7,d,0,t*.35,0,m.ic,.015);cylinder(g,Math.min(w,d)*.35,t*.3,0,t*.85,0,m.ic);
    if(type==='buzzer')cylinder(g,.022,.004,0,t*1.005,0,m.metal);
  } else if(type==='sot223') {
    box(g,w,t,d*.65,0,t/2,0,m.ic,.004);box(g,w*.85,.016,d*.45,0,.005,-d*.4,m.metal,.003);
    for(let i=0;i<3;i++)box(g,w*.18,.012,d*.35,(i-1)*w*.3,.01,d*.42,m.metal,0);
  } else if(type==='s3module') {
    box(g,w,.04,d,0,.02,0,m.pcb,.01);
    box(g,w*.89,t*.8,d*.72,0,t*.4,d*.12,m.metal,.009);
    label(g,'S3-N16R8',0,t*.81,d*.01,.19,'#42484b');label(g,'WiFi + BT',0,t*.81,d*.23,.12,'#42484b');
    for(let i=0;i<5;i++){
      box(g,.016,.004,d*.22,-w*.38+i*w*.18,.043,-d*.37,m.gold,0);
      if(i<4)box(g,w*.18,.004,.016,-w*.29+i*w*.18,.043,-d*(i%2?.27:.47),m.gold,0);
    }
    for(let i=0;i<14;i++)for(const sign of[-1,1])box(g,.03,.025,.025,sign*w*.51,.025,(i-6.5)*.055+d*.12,m.gold,0);
  } else if(type==='mount') {
    const ring=new MoonRend.Mesh(new MoonRend.TorusGeometry(w*.4,w*.09,8,24),m.gold);ring.rotation.x=-Math.PI/2;g.add(ring);
  } else if(type==='pot') {
    box(g,w,t*.5,d,0,t*.25,0,m.plastic,.005);cylinder(g,w*.35,t*.4,0,t*.65,0,m.metal);box(g,w*.5,.004,.012,0,t*.86,0,m.ic,0);
  } else if(type==='rf') {
    cylinder(g,w*.43,t*.5,0,t*.25,0,m.gold);cylinder(g,w*.3,t*.5,0,t*.7,0,m.metal);cylinder(g,w*.12,.006,0,t*.96,0,m.ic);
  } else {componentBody(h,g,{id,kind:'qfn',width:wm,depth:dm,height:hm});}
  g.position.set(p.at[0]*scale,p.bottom?-.025:.066,p.at[1]*scale);if(p.bottom)g.rotation.x=Math.PI;
  if(id.startsWith('PRX100.')&&['usb_b','hdmi'].includes(type))g.rotation.y=Math.PI;
  return g;
}

export function createConnectedBoard(h,id) {
  const data=id==='s3'?s3:prx,root=new MoonRend.Group(),registry=Object.create(null),byId=new Map();
  root.userData.components=registry;root.userData.parts=Array.from({length:8},(_,i)=>h.group(root,i,[]));
  const pcb=new MoonRend.Group();root.add(pcb);
  const w=data.width*scale,d=data.height*scale;
  const holes=id==='s3'?[]:[[-w/2+.2,-d/2+.2],[w/2-.2,-d/2+.2],[-w/2+.2,d/2-.2],[w/2-.2,d/2-.2],[-w*.33,d*.48],[w*.08,d*.25]];
  makePlate(pcb,w,d,id==='s3'?new MoonRend.MeshStandardMaterial({color:0x111a20,roughness:.5}):m.pcb,holes);
  for(const [x,z]of holes){const ring=new MoonRend.Mesh(new MoonRend.TorusGeometry(.1,.024,8,24),m.gold);ring.rotation.x=-Math.PI/2;ring.position.set(x,.071,z);pcb.add(ring);}
  for(const part of data.parts){const g=body(h,root.userData.parts[part.component.group],part);registry[part.component.id]=g;byId.set(part.component.id,part);}
  if(id==='s3')for(const part of data.parts.filter(p=>['S3.J1','S3.J3'].includes(p.component.id))){
    const side=part.at[0]<0?-1:1;
    for(const pin of part.component.pins){
      const text=pin.net.replace('S3.','').replace('VCC_3V3','3V3').replace('VCC_5V','5V').replace('GPIO43','TX').replace('GPIO44','RX').replace('GPIO','').replace('EN','RST');
      h.label(pcb,text,(part.at[0]-side*2.5)*scale,.069,(part.at[1]+pin.y)*scale,.035,'#dce8e5');
    }
  }
  h.label(pcb,id==='s3'?'ESP32-S3':'PRX100-DDR',id==='s3'?0:-w*.22,.069,id==='s3'?.95:d*.05,id==='s3'?.12:.22,'#dce8e5');
  // Source-net membership is exact where available; endpoints are drawing positions.
  root.userData.padPosition=endpoint=>{
    const [ref,n]=endpoint.split(':'),part=byId.get(ref),g=registry[ref];if(!part||!g)return null;
    const pin=part.component.pins.find(p=>p.number===n);if(!pin)return null;
    return g.localToWorld(new MoonRend.Vector3(pin.x*scale,.003,pin.y*scale));
  };
  root.userData.netPads=net=>data.parts.flatMap(p=>p.component.pins.filter(pin=>pin.net&&pin.net===net).map(pin=>`${p.component.id}:${pin.number}`));
  const patterns=[0x3f,0x06,0x5b,0x4f,0x66,0x6d,0x7d,0x07,0x7f,0x6f];
  root.userData.updateLinks=state=>{
    const output=state.device_output||0;
    for(let i=0;i<8;i++){
      const led=registry[`PRX100.LED${i}`],knob=registry[`PRX100.SW${i}`]?.userData.knob;
      if(led?.userData.glow)led.userData.glow.emissive.setHex((output&(1<<i))?0x32c840:0);
      if(knob)knob.position.z=((state.device_mode==='switches'?state.device_value:output)&(1<<i))?-.06:.06;
    }
    const digits=registry['PRX100.SEG1']?.userData.digits;
    if(digits){const text=String(output).padStart(6,'0');for(let n=0;n<6;n++)for(let bit=0;bit<7;bit++){
      const on=state.device_ready!==false&&(patterns[Number(text[n])]&(1<<bit))!==0;digits[n][bit].color.setHex(on?0x992331:0x35151b);digits[n][bit].emissive.setHex(on?0xb91924:0);
    }}
    const rgb=registry['S3.RGB']?.userData.glow;
    if(rgb){rgb.color.setRGB(output&1?1:.12,output&2?1:.12,output&4?1:.12);rgb.emissive.setRGB(output&1?.7:0,output&2?.7:0,output&4?.7:0);}
  };
  if(id==='s3')root.scale.setScalar(2);
  root.userData.labelText=data.title;
  return root;
}
