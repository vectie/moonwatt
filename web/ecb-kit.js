import * as MoonRend from './moonrend-v1.mjs';
import { loadBoard } from './board-glb.js';
import kit from './ecb-kit.json';
import { electronics as m } from './electronics-materials.js';
import { componentBody } from './component-geometry.js';

const cache=new Map(), s=.04;
const positions={base:[0,0,0],core:[-4.15,.35,-3.6],lcd:[-4.9,0,2.2],camera:[4.1,.1,-.8]};
function load(id) {
  if(!cache.has(id))cache.set(id,loadBoard(`ecb-${id}`).catch(e=>{cache.delete(id);throw e;}));
  return cache.get(id);
}
function finish(mat,ref='') {
  const {r,g,b}=mat.color,hi=Math.max(r,g,b),lo=Math.min(r,g,b);
  if(g>r*1.3&&g>b*1.2)return m.pcb;
  if(hi<.09)return m.ic;
  if(hi>.9&&lo>.9)return m.silk;
  if(hi-lo<.08)return hi>.18?m.metal:m.ic;
  if(ref.startsWith('C'))return m.ceramic;
  if(r>g*1.2&&b<r*.7)return ref.startsWith('J')?m.metal:m.gold;
  return hi>.4?m.plastic:m.ic;
}
const placed=(p,b)=>Math.abs(Number(p.at[1])-b.center[0])<=b.width/2+1&&Math.abs(Number(p.at[2])-b.center[1])<=b.height/2+1;

// Some Altium files retain unplaced footprints far outside the board. Keep
// their metadata, but trim their non-board copper from the visual export.
function cropCopper(object,board) {
  object.updateWorldMatrix(true,true);
  const lo=[(board.center[0]-board.width/2-2)/1000,(board.center[1]-board.height/2-2)/1000];
  const hi=[(board.center[0]+board.width/2+2)/1000,(board.center[1]+board.height/2+2)/1000];
  object.traverse(o=>{
    if(!o.isMesh)return;
    const source=o.geometry,p=source.attributes.position,idx=source.index;
    const inside=new Uint8Array(p.count),v=new MoonRend.Vector3();
    let retained=0;
    for(let i=0;i<p.count;i++){
      v.fromBufferAttribute(p,i).applyMatrix4(o.matrixWorld);
      inside[i]=v.x>=lo[0]&&v.x<=hi[0]&&v.z>=lo[1]&&v.z<=hi[1];
      retained+=inside[i];
    }
    if(retained===p.count)return;
    // Compact orphaned vertices as well as indices. Otherwise bounds derived
    // from all positions still include off-board copper and break camera fit.
    const remap=new Int32Array(p.count).fill(-1),kept=new Uint32Array(idx.count);
    let count=0,next=0;
    for(let i=0;i<idx.count;i+=3){
      const a=idx.getX(i),b=idx.getX(i+1),c=idx.getX(i+2);
      if(inside[a]||inside[b]||inside[c]){
        for(let j=i;j<i+3;j++){
          const old=idx.getX(j);
          if(remap[old]===-1)remap[old]=next++;
          kept[count++]=remap[old];
        }
      }
    }
    const g=new MoonRend.BufferGeometry();
    for(const [name,attr] of Object.entries(source.attributes)){
      const stride=attr.itemSize,values=new Float32Array(next*stride);
      for(let i=0;i<p.count;i++)if(remap[i]!==-1)
        for(let k=0;k<stride;k++)values[remap[i]*stride+k]=attr.array[i*stride+k];
      g.setAttribute(name,new MoonRend.BufferAttribute(values,stride));
    }
    g.setIndex(new MoonRend.BufferAttribute(kept.slice(0,count),1));
    o.geometry=g;
  });
}

function fallback(h,parent,p,id) {
  const g=new MoonRend.Group();g.userData.component=id;parent.add(g);
  g.rotation.y=Number(p.at[3]||0)*Math.PI/180;
  const bottom=p.layer==='B.Cu';g.position.y=bottom?-.004:.065;if(bottom)g.rotation.x=Math.PI;
  const pads=p.pads.filter(p=>p.number),xs=pads.map(p=>Number(p.at[1])),zs=pads.map(p=>Number(p.at[2]));
  const w=Math.max(.6,(Math.max(...xs,0)-Math.min(...xs,0))),d=Math.max(.4,(Math.max(...zs,0)-Math.min(...zs,0)));
  if(/^(BTB|FPC|J|H|USBC)/.test(p.ref)){
    const metal=/USB|HDMI|SATA|NGFF|HY911|DC-/.test(p.footprint+' '+p.value);
    const height=/HY911/.test(p.value)?12:/USB|HDMI/.test(p.footprint)?5:/BTB/.test(p.ref)?2.5:2;
    h.box(g,(w+1)*s,height*s,(d+1)*s,0,height*s/2,0,metal?m.metal:m.plastic,.008);
    h.box(g,w*.85*s,.018,d*.62*s,0,height*s+.005,0,m.ic,.003);
  }else if(p.ref.startsWith('SW')){
    h.box(g,.12,.045,.10,0,.023,0,m.metal,.005);h.cylinder(g,.026,.025,0,.057,0,m.ic);
  }else if(!p.ref.startsWith('MR')){
    const passive=/^[RCL]/.test(p.ref),kind=p.ref.startsWith('R')?'resistor':p.ref.startsWith('C')?'capacitor':p.ref.startsWith('L')?'inductor':'qfn';
    componentBody(h,g,{id,kind,width:passive?Math.max(.6,w):Math.max(1.2,w*.9),depth:passive?Math.max(.4,d):Math.max(1.2,d*.9),height:passive?.6:1.4,text:p.ref==='U1'&&p.value.includes('IMX415')?'IMX415':''});
  }
  return g;
}

export function createEcbKit(h) {
  const root=new MoonRend.Group(),registry=Object.create(null),boards=new Map(),byId=new Map();
  root.userData.kit=true;root.userData.components=registry;
  root.userData.parts=kit.boards.map((b,i)=>{
    const g=h.group(root,i,[]);g.position.fromArray(positions[b.id]);boards.set(b.id,g);
    for(const p of b.parts)byId.set(`ECB.${b.id}.${p.ref}`,{p,b,g});
    h.label(g,b.title,0,.02,b.height*s/2+.35,.48,'#697b91');
    return g;
  });
  root.userData.padPosition=endpoint=>{
    const [id,n]=endpoint.split(':'),c=byId.get(id);if(!c||!placed(c.p,c.b))return null;
    const pad=c.p.pads.find(p=>p.number===n);if(!pad)return null;
    const angle=Number(c.p.at[3]||0)*Math.PI/180,px=Number(pad.at[1]),py=Number(pad.at[2]);
    const x=Number(c.p.at[1])+px*Math.cos(angle)+py*Math.sin(angle),z=Number(c.p.at[2])-px*Math.sin(angle)+py*Math.cos(angle);
    c.g.updateWorldMatrix(true,false);
    return c.g.localToWorld(new MoonRend.Vector3((c.b.center[0]-x)*s,c.p.layer==='B.Cu'?-.005:.067,(c.b.center[1]-z)*s));
  };
  root.userData.netPads=net=>{
    const result=[];
    for(const [id,c] of byId)for(const pad of c.p.pads)if(pad.net&&net===`ECB.${c.b.id}.${pad.net}`&&pad.number)result.push(`${id}:${pad.number}`);
    return result;
  };
  const cableLayer=new MoonRend.Group();root.add(cableLayer);
  let linkSignature='';
  const clearCables=()=>{cableLayer.traverse(o=>{o.geometry?.dispose();o.material?.dispose();});cableLayer.clear();};
  root.userData.updateLayout=data=>{
    const edits=new Map((data.hardware_edits||[]).map(e=>[e.id,e]));
    const stacked=[1,2,3,4].every(i=>(data.kit_links||[]).includes(`btb${i}`)&&edits.get(`ECB.core.BTB_${i}`)?.enabled!==false&&edits.get(`ECB.base.BTB_${i}`)?.enabled!==false);
    const changed=root.userData.stacked!==stacked;
    root.userData.stacked=stacked;
    const core=boards.get('core');
    // All four source connector centers have exactly this common XY offset.
    const at=stacked?[-8.76916*s,.28,-11.26562*s]:positions.core;
    core.userData.base=new MoonRend.Vector3(...at);core.position.copy(core.userData.base);
    if(data.explode)core.position.y+=1.6;
    if(changed){clearCables();linkSignature='';}
    return changed;
  };
  root.userData.updateLinks=data=>{
    root.updateWorldMatrix(true,true);
    const signature=JSON.stringify([data.kit_links,data.hardware_edits,data.hardware_nets,data.explode]);
    if(signature===linkSignature)return;linkSignature=signature;
    clearCables();
    const active=new Set(data.kit_links||[]),nets=new Set(data.hardware_nets||[]),edits=new Map((data.hardware_edits||[]).map(e=>[e.id,e]));
    for(const link of kit.links){
      if(!active.has(link.id)||edits.get(link.a)?.enabled===false||edits.get(link.b)?.enabled===false)continue;
      if(link.pins===100&&root.userData.stacked&&!data.explode)continue;
      const a=root.userData.padPosition(`${link.a}:1`),b=root.userData.padPosition(`${link.b}:1`);if(!a||!b)continue;
      const middle=a.clone().lerp(b,.5);middle.y+=.6;
      const curve=new MoonRend.CatmullRomCurve3([a,middle,b]);
      const cable=new MoonRend.Mesh(new MoonRend.TubeGeometry(curve,24,link.pins===100?.055:.075,6,false),new MoonRend.MeshStandardMaterial({color:link.pins===100?0x617488:0xb69a62,roughness:.6}));cableLayer.add(cable);
      let drawn=0;
      for(let i=1;i<=link.pins&&drawn<24;i++){
        const pa=byId.get(link.a)?.p.pads.find(p=>p.number===String(i)),pb=byId.get(link.b)?.p.pads.find(p=>p.number===String(i));
        if(!pa?.net||!pb?.net||(!nets.has(`ECB.${byId.get(link.a).b.id}.${pa.net}`)&&!nets.has(`ECB.${byId.get(link.b).b.id}.${pb.net}`)))continue;
        const start=root.userData.padPosition(`${link.a}:${i}`),end=root.userData.padPosition(`${link.b}:${i}`),mid=start.clone().lerp(end,.5);mid.y+=.67+drawn*.003;
        cableLayer.add(new MoonRend.Mesh(new MoonRend.TubeGeometry(new MoonRend.CatmullRomCurve3([start,mid,end]),20,.012,5,false),new MoonRend.MeshBasicMaterial({color:0xe2b24e})));drawn++;
      }
    }
  };
  Promise.all(kit.boards.map(async board=>{
    const source=await load(board.id);if(root.userData.disposed)return;
    const copy=source.clone(true),parent=copy.children.length===1?copy.children[0]:copy,g=boards.get(board.id);
    const pcb=new MoonRend.Group();g.add(pcb);registry[`ECB.${board.id}.BOARD`]=pcb;pcb.userData.component=`ECB.${board.id}.BOARD`;
    const refs=new Map(board.parts.map(p=>[p.ref,p]));
    const transform=new MoonRend.Matrix4().makeTranslation(board.center[0]*s,0,board.center[1]*s).multiply(new MoonRend.Matrix4().makeRotationY(Math.PI)).multiply(new MoonRend.Matrix4().makeScale(40,40,40));
    for(const child of [...parent.children]){
      const p=refs.get(child.name),id=`ECB.${board.id}.${child.name}`;
      if(p&&!placed(p,board))continue;
      if(!p)cropCopper(child,board);
      child.traverse(o=>{if(o.isMesh){o.material=Array.isArray(o.material)?o.material.map(mat=>finish(mat,child.name)):finish(o.material,child.name);o.receiveShadow=true;}});
      child.applyMatrix4(transform);
      if(p){
        if(!registry[id]){const c=new MoonRend.Group();c.userData.component=id;registry[id]=c;g.add(c);}
        registry[id].add(child);
      }else pcb.add(child);
    }
    for(const p of board.parts){
      const id=`ECB.${board.id}.${p.ref}`;if(registry[id]||!placed(p,board))continue;
      const c=fallback(h,g,p,id);c.position.x=(board.center[0]-Number(p.at[1]))*s;c.position.z=(board.center[1]-Number(p.at[2]))*s;registry[id]=c;
    }
  })).then(()=>{
    if(root.userData.disposed)return;root.userData.cadLoaded=true;
    document.dispatchEvent(new CustomEvent('elf-cad-status',{detail:'ECB kit loaded'}));
  }).catch(error=>{root.userData.cadError=true;console.error('ECB CAD:',error);document.dispatchEvent(new CustomEvent('elf-cad-status'));});
  return root;
}
