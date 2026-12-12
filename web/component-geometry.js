import * as MoonRend from './moonrend-v1.mjs';
import { electronics as m } from './electronics-materials.js';

// All dimensions passed to this factory are millimetres. Component instances
// retain their reference ID independently of their assembly group.
export function componentBody(h, parent, {id,kind,width,depth,height,text=''}) {
  const {box,label}=h, s=.04;
  const root=new MoonRend.Group(); root.name=id; root.userData.component=id; parent.add(root);
  const w=width*s,d=depth*s,t=height*s;
  if(kind==='resistor'||kind==='capacitor') {
    box(root,w*.7,t,d,0,t/2,0,kind==='capacitor'?m.ceramic:m.resistor,.002);
    for(const sign of [-1,1]) box(root,w*.19,t*.96,d*1.02,sign*w*.405,t/2,0,m.metal,.001);
  } else if(kind==='inductor') {
    box(root,w,t,d,0,t/2,0,m.resistor,.008);
    box(root,w*.91,t*.12,d*.91,0,t*.98,0,m.metal,.005);
    for(const sign of [-1,1]) box(root,w*.15,.012,d*.75,sign*w*.45,.008,0,m.metal,.001);
  } else if(kind==='crystal') {
    box(root,w,t,d,0,t/2,0,m.metal,.009);
    box(root,w*.87,t*.2,d*.85,0,t,0,m.silver,.006);
  } else {
    box(root,w,t,d,0,t/2,0,m.ic,.008);
    if(kind==='soc') {
      box(root,w*.93,t*.3,d*.93,0,t*.99,0,m.silver,.008);
      label(root,'Rockchip',0,t*1.16,-d*.19,.24,'#3b4145');
      label(root,'RK3588',0,t*1.16,d*.02,.19,'#3b4145');
    } else if(kind==='qfn') {
      const count=Math.max(4,Math.round(width/0.55));
      for(let i=0;i<count;i++) for(const side of [-1,1]) {
        const pos=-w*.42+i*w*.84/(count-1);
        box(root,.012,.01,.018,pos,.004,side*d*.49,m.metal,.001);
        box(root,.018,.01,.012,side*w*.49,.004,pos*d/w,m.metal,.001);
      }
    }
    if(text&&kind!=='soc') label(root,text,0,t+.003,0,Math.min(.17,width*.012),'#a8b1b7');
  }
  if(text&&kind==='inductor') label(root,text,0,t*1.06,0,.075,'#51565b');
  root.traverse(o=>{if(o.isMesh){o.castShadow=true;o.receiveShadow=true;}});
  return root;
}
