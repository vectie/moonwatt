import * as MoonRend from './moonrend-v1.mjs';
import coreParts from './elf-core-parts.json';
import placements from './elf-placements.json';
import { componentBody } from './component-geometry.js';
import { electronics as m } from './electronics-materials.js';

function plate(parent,w,d,thickness,holes,color,y) {
  const shape=new MoonRend.Shape();
  shape.moveTo(-w/2,-d/2); shape.lineTo(w/2,-d/2); shape.lineTo(w/2,d/2); shape.lineTo(-w/2,d/2); shape.closePath();
  for(const [x,z,r] of holes) { const hole=new MoonRend.Path(); hole.absarc(x,-z,r,0,Math.PI*2,true); shape.holes.push(hole); }
  const mesh=new MoonRend.Mesh(new MoonRend.ExtrudeGeometry(shape,{depth:thickness,bevelEnabled:false,curveSegments:20}),color);
  mesh.rotation.x=-Math.PI/2; mesh.position.y=y; mesh.castShadow=true; mesh.receiveShadow=true; parent.add(mesh);
}

// Full mesh reconstruction. Dimensions of small parts are approximate; the
// carrier source does not supply the module's own CAD or internal netlist.
export function coreModule(h,parent) {
  const {box,label}=h, registry=parent.parent.userData.components;
  parent.position.set(.08,0,-.08);
  const board=new MoonRend.Group(); board.userData.component='CORE.BOARD'; parent.add(board); registry['CORE.BOARD']=board;
  plate(board,2,2.72,.064,[[-.89,-1.25,.044],[.89,-1.25,.044],[-.89,1.25,.044],[.89,1.25,.044]],m.pcb,.22);
  for(const x of [-.89,.89]) for(const z of [-1.25,1.25]) {
    const ring=new MoonRend.Mesh(new MoonRend.TorusGeometry(.06,.014,6,24),m.gold); ring.rotation.x=-Math.PI/2; ring.position.set(x,.286,z); board.add(ring);
  }
  for(const [ref,kind,x,z,width,depth,height,rotation,text] of coreParts) {
    const id=`CORE.${ref}`, body=componentBody(h,parent,{id,kind,width,depth,height,text});
    body.position.set(x*.04,.285,z*.04); body.rotation.y=rotation*Math.PI/180; registry[id]=body;
    if(width>5) {
      const outline=new MoonRend.LineLoop(new MoonRend.BufferGeometry().setFromPoints([
        new MoonRend.Vector3(-width*.021,0,-depth*.021),new MoonRend.Vector3(width*.021,0,-depth*.021),
        new MoonRend.Vector3(width*.021,0,depth*.021),new MoonRend.Vector3(-width*.021,0,depth*.021),
      ]),new MoonRend.LineBasicMaterial({color:0xdce8e5}));
      outline.position.copy(body.position); outline.position.y=.2855; outline.rotation.y=body.rotation.y; board.add(outline);
    }
  }
  label(board,'FORLINX',-.84,.287,.05,.16,'#dce8e5').rotateZ(Math.PI/2);
  label(board,'FET3588-C',-.84,.287,.5,.11,'#dce8e5').rotateZ(Math.PI/2);
  label(board,'RoHS',-.8,.287,-.76,.1,'#dce8e5').rotateZ(Math.PI/2);
  // Logical boundary meshes align with our carrier P1–P4. Carrier numbering
  // is not a claim about the unavailable Forlinx SOM connector designators.
  for(let index=1;index<=4;index++) {
    const source=placements.find(p=>p.ref===`P${index}`);
    const id=`CORE.J${index}`, connector=new MoonRend.Group(); connector.userData.component=id;
    const x=(148.501105-Number(source.at[1]))*.04-parent.position.x;
    const z=(105.0036-Number(source.at[2]))*.04-parent.position.z;
    connector.position.set(x,.193,z); connector.rotation.y=Number(source.at[3])*Math.PI/180;
    parent.add(connector); registry[id]=connector;
    box(connector,.82,.054,.12,0,0,0,m.ic,.003);
    for(let i=0;i<50;i++) for(const s of [-1,1]) box(connector,.006,.018,.022,-.392+i*.016,-.01,s*.04,m.gold,0);
  }
}

export function antennaPanel(h,parent) {
  const {cylinder,label}=h, registry=parent.parent.userData.components;
  plate(parent,4.5,.64,.064,[[-2.1,0,.07],[.2,0,.07],[2.1,0,.07]],m.pcb,.12);
  parent.position.z=-3.2;
  for(let i=0;i<6;i++) {
    const x=-1.95+i*.76, connector=new MoonRend.Group(); connector.position.set(x,.28,0); parent.add(connector);
    const id=`ANT.SMA${i+1}`; connector.userData.component=id; registry[id]=connector;
    cylinder(connector,.09,.19,0,.02,.02,m.gold);
    const barrel=cylinder(connector,.075,.38,0,.04,-.18,m.gold); barrel.rotation.x=Math.PI/2;
    const nut=new MoonRend.Mesh(new MoonRend.CylinderGeometry(.115,.115,.075,6),m.gold); nut.rotation.x=Math.PI/2; nut.position.set(0,.04,-.13); connector.add(nut);
    for(let j=0;j<7;j++) { const r=new MoonRend.Mesh(new MoonRend.TorusGeometry(.078,.009,5,20),m.gold); r.position.set(0,.04,-.21-j*.025); connector.add(r); }
    if(i===2||i===3) {
      const antenna=new MoonRend.Group(); antenna.position.set(0,.04,-.42); antenna.rotation.y=i===2?-.13:.06; connector.add(antenna);
      const base=cylinder(antenna,.12,.39,0,0,-.14,m.ic); base.rotation.x=Math.PI/2;
      const stalk=cylinder(antenna,.075,1.55,0,0,-1.1,m.ic,.1); stalk.rotation.x=Math.PI/2;
      for(let j=0;j<12;j++) { const r=new MoonRend.Mesh(new MoonRend.TorusGeometry(.122,.006,4,20),m.ic); r.position.set(0,0,-.08-j*.019); antenna.add(r); }
    }
    const end=new MoonRend.Vector3(i<3?-.9:.9,.27,2.25+(i%3)*.22);
    const curve=new MoonRend.CatmullRomCurve3([new MoonRend.Vector3(x,.2,.17),new MoonRend.Vector3(x+(i%2?.22:-.14),.08,.54),new MoonRend.Vector3(end.x+(i%2?.5:-.4),.09,1.7),end]);
    connector.add(new MoonRend.Mesh(new MoonRend.TubeGeometry(curve,36,.009,6,false),m.ic)); cylinder(connector,.025,.025,end.x,end.y,end.z,m.gold);
    // Cable points are expressed in panel coordinates, while the connector is translated.
    const cable=connector.children[connector.children.length-2]; cable.position.x=-x; cable.position.y=-.28;
    const terminal=connector.children[connector.children.length-1]; terminal.position.x-=x; terminal.position.y-=.28;
  }
  label(parent,'FORLINX · FIT-ANT-1.0',.4,.19,.21,.15,'#dce8e5');
}
