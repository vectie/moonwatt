import { libraryPreviews } from './board-previews.js';
import * as MoonRend from './moonrend-v1.mjs';
const { OrbitControls, RoundedBoxGeometry } = MoonRend;
import { createElfBoard } from './elf-board.js';
import { createEcbKit } from './ecb-kit.js';
import { createConnectedBoard } from './connected-board.js';
import { electronics } from './electronics-materials.js';
import { componentBody } from './component-geometry.js';

const colors = { pcb: 0x177a68, dark: 0x222c3b, metal: 0xbfc8ce, gold: 0xc7a151, blue: 0x365fd6, cream: 0xf1f3f3 };
const wireColors = [0x5274db, 0xd2864b, 0x7f68c0, 0x319a83, 0xc6586a];
const material = (color, metalness = 0, roughness = .48) => new MoonRend.MeshStandardMaterial({ color, metalness, roughness });
const dark = electronics.ic, metal = electronics.metal, gold = electronics.gold;
const bodyMat = material(colors.cream, .25, .4), accent = material(colors.blue, .45);

function box(parent, w, h, d, x, y, z, mat, round = .04) {
  const mesh = new MoonRend.Mesh(round ? new RoundedBoxGeometry(w, h, d, 2, Math.min(round, w / 4, h / 4, d / 4)) : new MoonRend.BoxGeometry(w, h, d), mat);
  mesh.position.set(x, y, z); mesh.castShadow = true; mesh.receiveShadow = true; parent.add(mesh); return mesh;
}
function cylinder(parent, r, h, x, y, z, mat, r2 = r) {
  const mesh = new MoonRend.Mesh(new MoonRend.CylinderGeometry(r, r2, h, 20), mat);
  mesh.position.set(x, y, z); mesh.castShadow = true; parent.add(mesh); return mesh;
}
function label(parent, text, x, y, z, scale = 1, color = '#e7faf3', horizontal = true) {
  const canvas = document.createElement('canvas'); canvas.width = 512; canvas.height = 96;
  const ctx = canvas.getContext('2d'); ctx.font = '600 36px system-ui'; ctx.fillStyle = color; ctx.textAlign = 'center'; ctx.fillText(text, 256, 63);
  const texture = new MoonRend.CanvasTexture(canvas);
  const mesh = new MoonRend.Mesh(new MoonRend.PlaneGeometry(2.8 * scale, .525 * scale), new MoonRend.MeshBasicMaterial({ map: texture, transparent: true, depthWrite: false, side: MoonRend.DoubleSide }));
  if (horizontal) mesh.rotation.x = -Math.PI / 2;
  mesh.position.set(x, y, z); parent.add(mesh); return mesh;
}
function trace(parent, points, color = 0x55a18a) {
  const curve = new MoonRend.CatmullRomCurve3(points.map(p => new MoonRend.Vector3(...p)), false, 'catmullrom', .02);
  const mesh = new MoonRend.Mesh(new MoonRend.TubeGeometry(curve, 12, .012, 4, false), material(color, .35)); parent.add(mesh);
}
function group(parent, index, parts) { const g = new MoonRend.Group(); g.userData.part = index; parent.add(g); parts[index] = g; return g; }


function fitModels(models, camera, direction, minimum=5, margin=1.12) {
  const bounds = new MoonRend.Box3();
  models.forEach(model => bounds.union(new MoonRend.Box3().setFromObject(model)));
  const target = bounds.getCenter(new MoonRend.Vector3());
  const right = new MoonRend.Vector3().crossVectors(camera.up, direction).normalize();
  const up = new MoonRend.Vector3().crossVectors(direction, right).normalize();
  const tan = Math.tan(MoonRend.MathUtils.degToRad(camera.fov / 2));
  let distance = minimum;
  for (const x of [bounds.min.x, bounds.max.x]) for (const y of [bounds.min.y, bounds.max.y]) for (const z of [bounds.min.z, bounds.max.z]) {
    const p = new MoonRend.Vector3(x,y,z).sub(target);
    distance = Math.max(distance, Math.abs(p.dot(right)) * margin / (tan * camera.aspect) + p.dot(direction), Math.abs(p.dot(up)) * margin / tan + p.dot(direction));
  }
  return { target, position: target.clone().addScaledVector(direction, distance) };
}

function boardModel(kind, pins, nodeId, pickables, endpoints) {
  if (kind === 'elf') return createElfBoard({ box, cylinder, label, trace, material, group, dark, metal, gold }, pins, pickables, endpoints);
  const root = new MoonRend.Group(), parts = [];
  const narrow = ['nano', 'pico', 'stm32', 'esp32', 'nodemcu', 't1-feather'].includes(kind);
  const pi = kind === 'pi4', mega = kind === 'mega';
  const w = narrow ? 1.55 : mega ? 4.2 : 3.1;
  const d = narrow ? 3.1 : 2.65;
  const pcb = material(pi || kind === 'pico' ? 0x24785b : kind === 'stm32' ? 0x24649f : ['esp32', 'nodemcu'].includes(kind) ? 0x273943 : 0x167b90, .12);
  box(root, w, .11, d, 0, .1, 0, pcb);
  for (const x of [-w / 2 + .18, w / 2 - .18]) for (const z of [-d / 2 + .18, d / 2 - .18]) {
    const ring = new MoonRend.Mesh(new MoonRend.TorusGeometry(.085, .027, 8, 16), gold); ring.rotation.x = Math.PI / 2; ring.position.set(x, .165, z); root.add(ring);
    cylinder(root, .06, .016, x, .17, z, dark);
  }
  for (let i = 0; i < 18; i++) {
    const x = -w * .38 + i * w * .04, z = .45 + (i % 3) * .12;
    trace(root, [[x, .161, d * .39], [x, .161, z], [x + .18, .161, z - .18], [.1, .161, z - .18]]);
  }
  const chip = group(root, 0, parts);
  {
    box(chip, narrow ? .76 : .62, .17, narrow ? .82 : 1.3, 0, .26, .02, dark);
    for (let i = 0; i < 12; i++) for (const s of [-1, 1]) box(chip, .14, .035, .035, s * (narrow ? .44 : .37), .25, -.52 + i * .1, metal, 0);
    label(chip, ['esp32', 'nodemcu'].includes(kind) ? 'ESPRESSIF' : pi ? 'BCM2711' : ['pico', 't1-feather'].includes(kind) ? 'RP2040' : 'ATMEL', 0, .36, 0, .34);
    if (['esp32', 'nodemcu'].includes(kind)) box(chip, 1.15, .17, 1.24, 0, .28, -.65, metal);
  }
  const usb = group(root, 1, parts);
  box(usb, narrow ? .65 : .75, .4, .65, narrow ? 0 : -w / 2 + .15, .35, -d / 2 + .24, metal);
  box(usb, narrow ? .43 : .55, .2, .08, narrow ? 0 : -w / 2 + .15, .35, -d / 2 - .1, dark);
  if (pi) {
    box(usb, .85, .65, .75, -w / 2 + .3, .45, d / 2 - .5, metal);
    box(usb, .62, .33, .08, -w / 2 + .3, .46, d / 2 - .08, dark);
  }
  const regulator = group(root, 2, parts);
  box(regulator, .36, .19, .38, -w * .24, .27, d * .21, dark);
  for (let i = 0; i < 2; i++) cylinder(regulator, .12, .3, -w * .3 + i * .3, .32, d * .32, metal);
  const headers = [group(root, 3, parts), group(root, 4, parts), group(root, 5, parts)];
  {
    for (const s of [-1, 1]) {
      const hg = headers[s < 0 ? 0 : 1];
      box(hg, .15, .18, d * .7, s * (w / 2 - .16), .25, .1, dark);
      for (let i = 0; i < (mega ? 16 : 12); i++) cylinder(hg, .025, .08, s * (w / 2 - .16), .37, -d * .3 + i * d * .055, gold);
    }
    label(root, kind.toUpperCase(), 0, .18, d * .37, narrow ? .4 : .65);
  }
  const reset = group(root, 6, parts); box(reset, .23, .12, .23, w * .25, .23, -d * .33, metal); cylinder(reset, .06, .07, w * .25, .33, -d * .33, dark);
  const clock = group(root, 7, parts); box(clock, .24, .12, .4, w * .21, .23, d * .22, metal);
  for (let i = 0; i < 20; i++) {
    box(root, .06, .035, .12, -.45 + (i % 5) * .22, .185, .55 + Math.floor(i / 5) * .12, i % 3 ? dark : material(0xbbaa89), .01);
  }
  const led = material(0x45cba1); led.emissive.set(0x0a6b45); cylinder(root, .04, .035, w * .2, .19, -.6, led);
  const pinGroup = new MoonRend.Group(); root.add(pinGroup);
  pins.forEach((pin, i) => {
    const x = i % 2 ? w / 2 - .12 : -w / 2 + .12;
    const z = -d * .34 + Math.floor(i / 2) * d * .084;
    const p = cylinder(pinGroup, .065, .08, x, .53, z, material(pin.role === 'ground' ? 0x344154 : pin.role === 'power' ? 0xde8656 : 0x6c92f2, .5));
    p.userData.pin = pin.id; pickables.push(p); endpoints[pin.id] = { object: p };
  });
  root.userData.parts = parts;
  root.userData.led = led;
  root.userData.pinGroup = pinGroup;
  root.userData.labelText = kind.toUpperCase();
  return root;
}

function moduleModel(node, pins, pickables, endpoints) {
  const root = new MoonRend.Group();
  const servo = node.kind === 'sts' || node.kind === 'servo';
  const battery = node.kind === 'battery' || node.kind === 'servo-power';
  const consoleSwitch = ['t1-enable', 't1-grip', 't1-pause'].includes(node.kind);
  const passive=['resistor','capacitor'].includes(node.kind);
  const consoleResistor = {'t1-pullup': '10 kΩ', 't1-series': '1 kΩ', 't1-pulldown': '100 kΩ'}[node.kind];
  if (consoleResistor) {
    componentBody({box,label},root,{id:node.id,kind:'resistor',width:12,depth:5,height:3,text:''}).position.y=.2;
    label(root, consoleResistor, 0, .34, 0, .19, '#8c9bad');
  } else if(passive) {
    const id=`NODE.${node.id}`;
    componentBody({box,label},root,{id,kind:node.kind,width:12,depth:5,height:3,text:''}).position.y=.2;
    root.userData.component=id;
    root.userData.valueLabel=label(root,node.kind==='resistor'?'1K':'1uF',0,.34,0,.19,'#8c9bad');
    root.userData.renderedValue=node.kind==='resistor'?'1K':'1uF';
  } else if (servo) {
    box(root, 1.25, .8, 1.28, 0, .5, 0, material(node.kind === 'sts' ? 0x3d5262 : 0x3378c1, .4));
    box(root, 1.55, .13, .32, 0, .6, 0, dark);
    cylinder(root, .36, .16, 0, .98, 0, metal);
    const arm = box(root, 1.1, .08, .18, .22, 1.1, 0, bodyMat); root.userData.servoArm = arm;
    label(root, node.id === 'pan' ? 'ID 7 · PAN' : node.id === 'tilt' ? 'ID 8 · TILT' : 'SG90', 0, .93, .48, .48);
  } else if (battery) {
    box(root, 1.7, .65, 1.05, 0, .4, 0, material(0x283340));
    box(root, 1.62, .07, .25, 0, .77, 0, material(0xf2a246));
    label(root, node.kind === 'servo-power' ? 'SERVO POWER' : 'EXTERNAL POWER', 0, .81, .1, .53);
  } else {
    box(root, node.kind === 'interface' ? 1.9 : 1.3, .09, 1.25, 0, .15, 0, material(node.kind === 'interface' ? 0x217960 : 0x216e86));
    if (node.kind === 'led' || node.kind === 'rgb') {
      const led = material(0xd95751, .15, .2); led.transparent = true; led.opacity = .9; led.emissive = new MoonRend.Color(0x290000);
      const bulb = new MoonRend.Mesh(new MoonRend.SphereGeometry(.23, 20, 12), led); bulb.position.set(0, .5, 0); root.add(bulb); root.userData.led = led;
      for (const x of [-.08, .08]) cylinder(root, .02, .26, x, .3, 0, metal);
      box(root, .36, .08, .12, -.27, .24, .34, material(0xc4a877));
    } else if (node.kind === 'pot') { cylinder(root, .33, .28, 0, .35, 0, metal); cylinder(root, .16, .4, 0, .6, 0, dark); }
    else if (node.kind === 't1-stick') {
      box(root, .8, .3, .8, 0, .34, 0, metal);
      cylinder(root, .13, .38, 0, .59, 0, dark);
      cylinder(root, .39, .15, 0, .82, 0, dark);
    }
    else if (node.kind === 'ultrasonic') { for (const x of [-.36, .36]) { cylinder(root, .26, .35, x, .4, 0, metal); cylinder(root, .2, .02, x, .59, 0, dark); } }
    else if (node.kind === 'oled') { box(root, 1.05, .1, .7, 0, .27, 0, dark); label(root, '23°C  55%', 0, .34, 0, .4, '#75dcff'); }
    else if (node.kind === 'button' || consoleSwitch) { box(root, .65, .2, .65, 0, .3, 0, metal); cylinder(root, .24, .2, 0, .5, 0, material(node.kind === 't1-pause' ? 0xe9b148 : 0xde7457)); }
    else if (node.kind === 'motor') { cylinder(root, .32, 1, 0, .6, 0, material(0xe9b148)); const wheel = cylinder(root, .6, .23, .58, .6, 0, dark); wheel.rotation.z = Math.PI / 2; }
    else {
      box(root, .54, .16, .4, -.27, .29, 0, dark);
      if (node.kind === 'interface') { box(root, .54, .16, .4, .44, .29, 0, dark); label(root, 'U1 126', -.36, .39, 0, .24); label(root, 'U2 125', .44, .39, 0, .24); }
      for (let i = 0; i < 5; i++) box(root, .12, .05, .075, -.65 + i * .28, .23, .4, material(0xc2a77b), .01);
    }
  }
  pins.forEach((pin, i) => {
    const p = cylinder(root, passive?.045:.07, .13, passive?(i? .31:-.31):-.55 + i * 1.1 / Math.max(1, pins.length - 1), .32, passive?0:.66, material(pin.role === 'ground' ? 0x333c4f : pin.role === 'external' || pin.label === 'VMOTOR' ? 0xd8874a : 0x7396ef, .6));
    p.userData.pin = pin.id; pickables.push(p); endpoints[pin.id] = { object: p };
  });
  root.userData.labelText = node.kind === 'interface' ? 'AUTO HALF-DUPLEX' : node.kind === 'sts' ? (node.id === 'pan' ? 'PAN / ID 7' : 'TILT / ID 8') : node.kind.replace('-', ' ').toUpperCase();
  return root;
}

function robotModel(id) {
  const root = new MoonRend.Group(), parts = [], limbs = [];
  const g = i => group(root, i, parts);
  if (id === 'go2') {
    box(g(0), 2.7, .8, 1.15, 0, 1.7, 0, material(0xc4bba0, .35));
    box(g(1), 1.1, .13, .85, -.25, 2.17, 0, dark);
    for (let i = 0; i < 4; i++) {
      const leg = i < 2 ? (parts[2] || g(2)) : (parts[3] || g(3));
      const pivot = new MoonRend.Group(); pivot.position.set(i % 2 ? 1 : -1, 1.65, i < 2 ? -.55 : .55); leg.add(pivot); limbs.push(pivot);
      cylinder(pivot, .23, .34, 0, 0, 0, dark); box(pivot, .2, .7, .23, 0, -.4, 0, bodyMat); box(pivot, .16, .65, .17, .15, -1, 0, dark); cylinder(pivot, .14, .18, .16, -1.37, 0, dark);
    }
    cylinder(g(4), .23, .2, 1.1, 1.9, .25, accent);
    cylinder(g(5), .28, .28, .92, 2.35, 0, dark);
    box(g(6), .8, .08, .55, -.5, 2.28, 0, accent);
    box(g(7), .45, .08, .24, -1.1, .17, .55, dark);
  } else if (id === 'vector') {
    box(g(0), 2.15, .65, 1.45, 0, .55, 0, bodyMat);
    box(g(1), 1.1, .12, .9, 0, .95, 0, accent);
    const tracks = g(2); for (const z of [-.88, .88]) box(tracks, 2.4, .6, .35, 0, .4, z, dark, .14);
    box(g(3), .2, 1, 1.3, -1.1, .8, 0, dark);
    box(g(4), 1.5, 1, 1.3, .35, 1.5, 0, bodyMat, .15);
    box(g(5), .08, .65, .95, -.45, 1.55, 0, dark);
    const camera = g(6); for (const z of [-.25, .25]) box(camera, .02, .2, .15, -.5, 1.6, z, material(0x4cf7de));
    box(g(7), .7, .05, .45, .2, 2.05, 0, metal);
  } else if (id === 'stretch') {
    box(g(0), 2.5, .55, 2.1, 0, .4, 0, material(0xe4c336));
    box(g(1), 1.2, .15, 1, 0, .8, 0, dark);
    box(g(2), .4, 2.6, .4, .35, 2, 0, bodyMat);
    const arm = g(3); box(arm, 1.7, .25, .32, -.42, 3.25, 0, bodyMat); box(arm, .25, 1.25, .32, -1.1, 2.75, 0, bodyMat); limbs.push(arm);
    cylinder(g(4), .22, .3, -1.1, 2, 0, dark);
    box(g(5), .75, .12, .75, -1.1, 1.75, 0, material(0x303944));
    box(g(6), .5, .3, .3, .35, 3.5, 0, dark);
    box(g(7), .7, .4, .6, .35, 1, 0, dark);
  } else {
    const neo = id === 'neo', micro = id === 'microduck', atlas = id.startsWith('atlas');
    const shell = material(neo ? 0xa69a8c : atlas ? 0x575c60 : micro ? 0xf2c75b : 0xe6e9eb, .32);
    box(g(0), 1.15, .45, .65, 0, 1.85, 0, dark, .12);
    box(g(1), .65, .48, .2, 0, 2.35, .45, accent);
    for (let i = 0; i < 2; i++) {
      const leg = g(i + 2); const pivot = new MoonRend.Group(); pivot.position.set(i ? .35 : -.35, 1.7, 0); leg.add(pivot); limbs.push(pivot);
      cylinder(pivot, .21, .32, 0, 0, 0, metal);
      box(pivot, .36, .65, .37, 0, -.4, 0, shell, .1);
      cylinder(pivot, .18, .38, 0, -.78, 0, dark);
      box(pivot, .3, .65, .3, 0, -1.12, 0, shell, .09);
      box(pivot, .43, .19, .75, 0, -1.52, -.13, dark, .08);
    }
    const torso = g(4);
    box(torso, 1.25, .9, .65, 0, 2.55, 0, shell, .18);
    box(torso, .77, .38, .06, 0, 2.7, -.36, dark, .09);
    label(torso, micro ? 'MICRODUCK' : id.toUpperCase(), 0, 2.58, -.4, .28, '#c3d1e5', false);
    for (let i = 0; i < 2; i++) {
      const arm = g(i + 5); const pivot = new MoonRend.Group(); pivot.position.set(i ? .82 : -.82, 2.85, 0); arm.add(pivot); limbs.push(pivot);
      cylinder(pivot, .2, .32, 0, 0, 0, dark);
      box(pivot, .29, .65, .3, 0, -.38, 0, shell, .09);
      cylinder(pivot, .15, .3, 0, -.78, 0, metal);
      box(pivot, .25, .54, .27, 0, -1.05, -.02, shell, .09);
      box(pivot, .24, .25, .22, 0, -1.42, -.02, dark, .06);
    }
    const head = g(7);
    cylinder(head, .16, .2, 0, 3.12, 0, metal);
    box(head, micro ? .95 : .64, .5, .54, 0, 3.48, 0, shell, .15);
    box(head, .53, .18, .08, 0, 3.5, -.28, dark, .05);
    for (const x of [-.14, .14]) box(head, .09, .05, .015, x, 3.5, -.33, material(0x608aff), .01);
  }
  root.userData.parts = parts; root.userData.limbs = limbs; return root;
}

// Imports without an associated assembly expose only known footprint origins.
// The markers have a fixed screen-scale convention, never guessed bodies.
function placementModel(records) {
  const root = new MoonRend.Group(), components = Object.create(null);
  const layer = new MoonRend.Group();
  root.add(layer);
  root.userData.parts = [layer];
  root.userData.components = components;
  const bounds = new MoonRend.Box3();
  for (const p of records) bounds.expandByPoint(new MoonRend.Vector3(p.x, p.y, 0));
  const center = bounds.getCenter(new MoonRend.Vector3()), span = bounds.getSize(new MoonRend.Vector3());
  const scale = 4 / Math.max(span.x, span.y, 1);
  for (const p of records) {
    const dot = cylinder(layer, .045, .045, (p.x-center.x)*scale, .03, (p.y-center.y)*scale, accent);
    dot.userData.component = p.ref;
    components[p.ref] = dot;
  }
  return root;
}

function buildDevice(id) {
  return createConnectedBoard({box, cylinder, label, group}, id);
}

export function startViewport() {
  const previews = libraryPreviews(MoonRend, id => id === 'elf'
    ? boardModel('elf', [], 'preview', [], {}) : buildDevice(id), fitModels);
  let host, renderer, scene, camera, controls, content, data, signature = '', raycaster = new MoonRend.Raycaster();
  let pickables = [], endpoints = {}, models = [], targets = [], labelSprites = [], lastTime = 0, phase = 0;
  let resizeObserver;
  let forceCamera = false, savedView, dirty = true, lastPose = '';
  const viewKey = state => JSON.stringify([state.source, state.board, state.device_board,
    state.fit, state.camera, state.camera === 'component' ? state.hardware_id : '']);
  let selectionLayer, pinLabel, marker;
  const projected = new MoonRend.Vector3();
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  // An idle CAD view can contain several million triangles. Repaint it only
  // when its contents or camera change. Damping and animation request more
  // frames until they settle.
  let framePending = false;
  function invalidate() {
    if (framePending) return;
    framePending = true;
    requestAnimationFrame(frame);
  }
  reduced.addEventListener('change',invalidate);
  document.addEventListener('visibilitychange',invalidate);
  const dispose = object => object.traverse(o => { o.userData.disposed = true; o.geometry?.dispose(); if (o.material?.map) { o.material.map.dispose(); o.material.dispose(); } });

  function attach(next) {
    if (host === next) return;
    if (data?.page === 'desk' && controls) {
      savedView = {key:viewKey(data), position:camera.position.clone(), target:controls.target.clone()};
    }
    resizeObserver?.disconnect(); controls?.dispose(); renderer?.dispose(); if (scene) dispose(scene);
    host = next; signature = ''; data = undefined; renderer = null; marker = null;
    if (!host) {
      controls = scene = content = pinLabel = selectionLayer = null;
      pickables = []; endpoints = {}; models = []; targets = []; labelSprites = [];
      return;
    }
    scene = new MoonRend.Scene();
    camera = new MoonRend.PerspectiveCamera(38, 1, .1, 100);
    try { renderer = new MoonRend.WebGLRenderer({ antialias: true, alpha: true }); }
    catch { host.textContent = '3D view unavailable. Use the pin map and parts list to continue.'; return; }
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2)); renderer.shadowMap.enabled = true; renderer.shadowMap.type = MoonRend.PCFSoftShadowMap;
    renderer.outputColorSpace = MoonRend.SRGBColorSpace; renderer.setClearColor(0x000000, 0); host.appendChild(renderer.domElement);
    renderer.toneMapping = MoonRend.ACESFilmicToneMapping; renderer.toneMappingExposure = 1;
    controls = new OrbitControls(camera, renderer.domElement); controls.enableDamping = true; controls.maxPolarAngle = Math.PI * .88; controls.minDistance = 3; controls.maxDistance = 28;
    controls.addEventListener('change',invalidate);
    renderer.domElement.addEventListener('webglcontextrestored',() => { dirty = true; invalidate(); });
    scene.add(new MoonRend.HemisphereLight(0xffffff, 0x78898b, 2.8));
    const sun = new MoonRend.DirectionalLight(0xffffff, 3.5); sun.position.set(-5, 10, 4); sun.castShadow = true;
    sun.shadow.mapSize.set(1024, 1024); Object.assign(sun.shadow.camera, { left: -12, right: 12, top: 12, bottom: -12 }); sun.shadow.bias = -.001; scene.add(sun);
    const fill = new MoonRend.DirectionalLight(0xa5bdff, 1.2); fill.position.set(4, 6, -8); scene.add(fill);
    const under = new MoonRend.DirectionalLight(0xc8dfff, 2.4); under.position.set(0,-8,4); under.visible = false; scene.add(under); scene.userData.under = under;
    const floor = new MoonRend.Mesh(new MoonRend.PlaneGeometry(80, 80), new MoonRend.ShadowMaterial({ opacity: .13 })); floor.rotation.x = -Math.PI / 2; floor.position.y = -.03; floor.receiveShadow = true; scene.add(floor);
    const grid = new MoonRend.GridHelper(60, 120, 0xc8d2dc, 0xdce2e8); grid.material.transparent = true; grid.material.opacity = .23; grid.material.depthWrite = false; scene.add(grid); scene.userData.grid = grid; scene.userData.floor = floor;
    content = new MoonRend.Group(); scene.add(content);
    selectionLayer = new MoonRend.Group(); scene.add(selectionLayer);
    resizeObserver = new ResizeObserver(() => {
      if (!host || !renderer) return;
      const { width, height } = host.getBoundingClientRect(), ratio = width / Math.max(1,height);
      const changed = Math.abs(camera.aspect-ratio) > .001;
      dirty = true;
      renderer.setSize(width,height,false); camera.aspect = ratio; camera.updateProjectionMatrix();
      invalidate();
      if (changed && ['workbench','kit','desk'].includes(data?.page)) { forceCamera = true; signature = ''; update(); }
    }); resizeObserver.observe(host);
    pinLabel = document.createElement('span');
    pinLabel.className = 'mw-marker'; pinLabel.hidden = true; host.appendChild(pinLabel);
    let down;
    const tooltip = document.createElement('div'); tooltip.className = 'viewport-tooltip'; tooltip.hidden = true; host.appendChild(tooltip);
    const loading = document.createElement('div'); loading.className = 'viewport-load'; loading.hidden = true;
    loading.setAttribute('role', 'status'); host.appendChild(loading); scene.userData.loading = loading;
    function hitTarget() {
      return raycaster.intersectObjects(pickables,true).find(hit=>{
        for(let o=hit.object;o;o=o.parent) if(!o.visible) return false;
        return true;
      });
    }
    function componentOf(object) { for(let o=object;o;o=o.parent) if(o.userData.component) return o.userData.component; }
    renderer.domElement.addEventListener('pointermove', e => {
      if (e.buttons) { tooltip.hidden = true; return; }
      const rect = renderer.domElement.getBoundingClientRect();
      raycaster.setFromCamera(new MoonRend.Vector2((e.clientX - rect.left) / rect.width * 2 - 1, -(e.clientY - rect.top) / rect.height * 2 + 1), camera);
      const hit = hitTarget();
      const name = hit && (hit.object.userData.land || hit.object.userData.pin || componentOf(hit.object));
      tooltip.hidden = !name; tooltip.textContent = name || '';
      tooltip.style.left = `${Math.min(e.clientX - rect.left + 12, rect.width - 120)}px`; tooltip.style.top = `${e.clientY - rect.top - 35}px`;
      renderer.domElement.style.cursor = hit ? 'pointer' : 'grab';
    });
    renderer.domElement.addEventListener('pointerleave', () => { tooltip.hidden = true; });
    renderer.domElement.addEventListener('pointerdown', e => { down = [e.clientX, e.clientY]; });
    renderer.domElement.addEventListener('pointerup', e => {
      if (!down || Math.hypot(e.clientX - down[0], e.clientY - down[1]) > 7) return;
      const rect = renderer.domElement.getBoundingClientRect();
      raycaster.setFromCamera(new MoonRend.Vector2((e.clientX - rect.left) / rect.width * 2 - 1, -(e.clientY - rect.top) / rect.height * 2 + 1), camera);
      const hit = hitTarget(); if (!hit) return;
      let object = hit.object;
      const component=data.page==='desk' ? (object.userData.land || componentOf(object)) : componentOf(object);
      if (object.userData.pin && data.page==='workbench') document.getElementById(`pin-${object.userData.pin}`)?.click();
      else if(component && !['assemble','quiz'].includes(data.page)) {
        const input=document.getElementById('component-pick');
        if(input){input.value=component;input.dispatchEvent(new Event('input',{bubbles:true}));}
      } else { while (object && object.userData.part === undefined) object = object.parent; if (object) document.getElementById(`part-${object.userData.part}`)?.click(); }
    });
  }

  function update() {
    previews();
    const next = document.getElementById('viewport'); if (next !== host) attach(next);
    if (!host || !renderer) return;
    let incoming; try { incoming = JSON.parse(host.dataset.scene); } catch { return; }
    if (host.dataset.scene === signature) return;
    invalidate();
    dirty = true;
    const old = data; data = incoming; signature = host.dataset.scene;
    const structural = !old || old.source !== data.source || old.workspace !== data.workspace || old.page !== data.page || old.board !== data.board || old.robot !== data.robot || old.device_board !== data.device_board || JSON.stringify(old.nodes) !== JSON.stringify(data.nodes) || JSON.stringify(old.wires) !== JSON.stringify(data.wires);
    if (structural) {
      dispose(content); content.clear(); pickables = []; endpoints = {}; models = []; labelSprites = []; targets = [];
      if (data.workspace === 'robots') {
        const robot = robotModel(data.robot); content.add(robot); models.push(robot);
        robot.rotation.y = Math.PI - .3;
        robot.userData.parts.forEach(g => { if (g) pickables.push(g); });
      } else if (data.page !== 'workbench') {
        let board;
        if (data.board === 'placements') board = placementModel(data.placements);
        else if (data.page === 'devices' || data.board === 'device') board = buildDevice(data.device_board);
        else if (data.page === 'kit') board = createEcbKit({box,cylinder,label,group});
        else board = boardModel(data.board, data.explore_pins, 'hero', pickables, endpoints);
        content.add(board);
        models.push(board);
        // Part exploration uses component picking; workbench uses pin picking.
        pickables = [...board.userData.parts.filter(Boolean),...(board.userData.components?.PCB?[board.userData.components.PCB]:[])];
      } else {
        const count = data.nodes.length;
        data.nodes.forEach((node, i) => {
          const isBoard = ['uno', 'nano', 'mega', 'esp32', 'nodemcu', 'pico', 'stm32', 'pi4', 'elf', 't1-feather'].includes(node.kind);
          const model = isBoard ? boardModel(node.kind, data.pins[i], node.id, pickables, endpoints) : moduleModel(node, data.pins[i], pickables, endpoints);
          const x = count <= 2 ? (i === 0 ? -1.4 : 1.65) : i === 0 ? (node.kind === 'elf' ? -3.5 : -3) : i === 1 ? .1 : 2.9 + Math.floor((i - 2) / 3) * 2.4;
          const z = i < 2 ? .1 : [-1.85, .25, 2.25][(i - 2) % 3];
          model.position.set(x, 0, z); model.userData.nodeKind = node.kind; content.add(model); models.push(model);
          if(model.userData.elfCad) pickables.push(...model.userData.parts,model.userData.components.PCB);
          if(model.userData.component) pickables.push(model);
          const name = label(content, model.userData.labelText, x, .035, z + (isBoard ? 2.3 : 1), isBoard ? .9 : .65, '#63748a'); labelSprites.push(name);
        });
        content.updateMatrixWorld(true);
        data.wires.forEach((wire, i) => {
          const a = endpoints[wire.a]?.object.getWorldPosition(new MoonRend.Vector3()), b = endpoints[wire.b]?.object.getWorldPosition(new MoonRend.Vector3()); if (!a || !b) return;
          const mid = a.clone().lerp(b, .5); mid.y += .5 + (i % 4) * .16;
          const curve = new MoonRend.CatmullRomCurve3([a, a.clone().add(new MoonRend.Vector3(0, .25, 0)), mid, b.clone().add(new MoonRend.Vector3(0, .25, 0)), b]);
          const mesh = new MoonRend.Mesh(new MoonRend.TubeGeometry(curve, 35, .027, 8, false), material(wireColors[i % wireColors.length], .15)); content.add(mesh);
        });
      }
      models.forEach(model => model.userData.parts?.forEach((g, index) => { if (g) { g.userData.base = g.position.clone(); targets.push({ g, index }); } }));
    }
    models.forEach(model=>{if(model.userData.updateLayout?.(data))forceCamera=true;});
    if(['kit','devices'].includes(data.page)&&old?.explode!==data.explode)forceCamera=true;
    const desk = data.page === 'desk';
    if (savedView && (!desk || viewKey(data) !== savedView.key)) savedView = null;
    const restore = !old || forceCamera ? savedView : null;
    if (old && old.zoom !== data.zoom) savedView = null;
    if (structural || !old || old.fit !== data.fit || old.camera !== data.camera || forceCamera || (data.camera==='component'&&old.hardware_id!==data.hardware_id)) {
      forceCamera = false;
      const bench = data.workspace === 'circuits' && data.page === 'workbench', robot = data.workspace === 'robots';
      const elf = data.workspace === 'circuits' && (bench ? data.nodes.some(n => n.kind === 'elf') : data.board === 'elf');
      const target = robot ? new MoonRend.Vector3(0, 1.7, 0) : new MoonRend.Vector3(bench ? .3 : 0, elf ? .15 : 0, elf ? -1.6 : 0);
      controls.target.copy(target);
      const size = bench ? Math.max(12, Math.ceil(data.nodes.length / 5) * 5 + 8) : robot ? 7.3 : elf ? 9.6 : 7.9;
      const directions = { top: [0, size * 1.35, .01], bottom: [0, -size * 1.35, .01], side: [size * 1.2, size * .15, 0], front: [0, size * (robot ? .08 : .65), size], back: [0, size * (robot ? .08 : .65), -size], iso: [size * .52, size * (robot ? .3 : .95), size * .75] };
      const direction = new MoonRend.Vector3(...(directions[data.camera] || directions.iso));
      if (desk && data.camera==='iso') direction.set(.16,1,.46);
      if (desk && data.camera==='component') direction.set(0, data.side === 'back' ? -1 : 1, .04);
      controls.maxPolarAngle = desk ? Math.PI : Math.PI * .88;
      controls.maxDistance = bench ? 60 : 28;
      controls.minDistance=.12;
      const focus=models.map(m=>m.userData.components?.[data.hardware_id] || (m.userData.component===data.hardware_id?m:null)).find(Boolean);
      camera.near=data.camera==='component'?.005:.1; camera.updateProjectionMatrix();
      if (restore) {
        controls.target.copy(restore.target);
        camera.position.copy(restore.position);
        camera.lookAt(controls.target);
      } else if(data.camera==='component'&&focus&&!new MoonRend.Box3().setFromObject(focus).isEmpty()) {
        const fit=fitModels([focus],camera,direction.normalize(),.45);
        controls.target.copy(fit.target);camera.position.copy(fit.position);camera.lookAt(fit.target);
      } else if (desk && models.length) {
        const model = models[0];
        // Only the carrier and mounted core occupy the board view.
        const visible = model.userData.elfCad ? [model.userData.components.PCB,...model.userData.parts.slice(0,7)] : models;
        // Keep the near edge and header pins clear of the camera controls.
        const margin = data.device_board === 's3' ? 1.38 : data.camera !== 'iso' ? 1.21 : host.clientWidth < 550 ? 1.1 : 1.13;
        const fit = fitModels(visible,camera,direction.normalize(),1,margin);
        controls.target.copy(fit.target); camera.position.copy(fit.position); camera.lookAt(fit.target);
      } else if ((bench||['kit','devices'].includes(data.page)) && models.length) {
        const margin=data.page==='devices'?(data.device_board==='s3'&&host.clientWidth<500?1.55:1.3):1.12;
        const fit = fitModels(models,camera,direction.normalize(),5,margin);
        controls.target.copy(fit.target); camera.position.copy(fit.position); camera.lookAt(fit.target);
      } else { camera.position.copy(target).add(direction); camera.lookAt(target); }
      controls.update();
    }
    if (desk && !restore && (!old || old.zoom !== data.zoom) && (!old || old.fit === data.fit)) {
      camera.position.sub(controls.target).multiplyScalar(Math.pow(.8,data.zoom-(old?.zoom || 0))).add(controls.target);
      controls.update();
    }
    labelSprites.forEach(l => l.visible = data.labels);
    const waiting = models.some(m => (m.userData.elfCad||m.userData.kit) && !m.userData.cadLoaded);
    const failed = models.some(m => m.userData.cadError);
    scene.userData.loading.hidden = !waiting;
    scene.userData.loading.textContent = failed ? 'The hardware model could not load. Reload to retry.' : 'Loading source hardware models…';
    models.forEach(m => { if (m.userData.elfCad||m.userData.kit) m.visible = !!m.userData.cadLoaded; });
    const fromBelow = data.camera === 'bottom' || (desk && data.side === 'back');
    scene.userData.floor.visible = !fromBelow; scene.userData.grid.visible = !fromBelow;
    scene.userData.under.visible = fromBelow;
    if (desk) scene.userData.grid.visible = false;
    for (const [id, pin] of Object.entries(endpoints)) pin.object.scale.setScalar(id === data.selected ? 1.7 : 1);
    targets.forEach(({g,index}) => {
      g.visible = data.page !== 'assemble' || index < data.assembly;
      g.traverse(o => { if (o.isMesh) {
        if (!o.userData.originalMaterial) o.userData.originalMaterial = o.material;
        if (index === data.part) { o.material = o.userData.highlight ||= material(0x688ff4, .2); } else { o.material = o.userData.originalMaterial; }
      } });
      g.position.copy(g.userData.base);
      if (data.explode && data.page !== 'assemble') {
        if(g.parent?.userData.kit){if(index===0)g.position.y+=1.6;}
        else if (g.parent?.userData.elfCad) {
          // Lift the SOM clear of the carrier and separate its real connector groups.
          g.position.y += index === 0 ? 1.65 : index === 7 ? .3 : .35;
          if (index === 1) g.position.x -= .4;
          if (index === 6) g.position.x += .4;
        } else { g.position.y += .25 + index * .19; g.position.x += (index % 2 ? 1 : -1) * index * .05; }
      }
    });
    // Assembly shows a translucent footprint for the next group.
    targets.forEach(({g,index}) => { if (data.page === 'assemble' && index === data.assembly) { g.visible = true; g.traverse(o => { if (o.isMesh) { o.material = o.userData.ghost ||= new MoonRend.MeshStandardMaterial({ color: 0x6690ef, transparent: true, opacity: .2, wireframe: true }); } }); } });
    const edits=new Map((data.hardware_edits||[]).map(e=>[e.id,e]));
    models.forEach(model=>{
      if (desk && model.userData.elfCad) model.userData.parts[7].visible = false;
      if(model.userData.elfCad && data.page!=='assemble') model.userData.parts[0].visible=data.core_visible!==false;
      if(model.userData.elfCad) model.userData.pinGroup.visible=edits.get('P26')?.enabled!==false;
      for(const [id,object] of Object.entries(model.userData.components||{})) object.visible=edits.get(id)?.enabled!==false;
      model.userData.updateLinks?.(data);
      if(model.userData.component) {
        const edit=edits.get(model.userData.component); model.visible=edit?.enabled!==false;
        const value=edit?.value||(model.userData.nodeKind==='resistor'?'1K':'1uF');
        if(value!==model.userData.renderedValue && model.userData.valueLabel) {
          const old=model.userData.valueLabel;old.geometry.dispose();old.material.map.dispose();old.material.dispose();model.remove(old);
          model.userData.valueLabel=label(model,value,0,.34,0,.19,'#8c9bad');model.userData.renderedValue=value;
        }
        if(model.userData.valueLabel)model.userData.valueLabel.visible=data.labels;
      }
    });
    selectionLayer.traverse(o=>{o.geometry?.dispose();if(o.material&&o.material!==electronics.gold)o.material.dispose();}); selectionLayer.clear();
    marker = null; pinLabel.hidden = true;
    const members=new Set(data.hardware_members||[]);
    function outline(object,color) {
      const bounds=new MoonRend.Box3().setFromObject(object); if(bounds.isEmpty())return;
      const helper=new MoonRend.Box3Helper(bounds.expandByScalar(.008),color);
      helper.material.depthTest=false; helper.material.transparent=true; helper.material.opacity=.85; selectionLayer.add(helper);
    }
    for(const model of models) {
      model.updateWorldMatrix(true,true);
      if (desk && !waiting && data.hardware_id) {
        const ref = data.hardware_id;
        const pad = data.pin && ref + ':' + data.pin;
        const pin = ref==='P26' ? endpoints['hero.P'+data.pin]?.object : null;
        marker = pin?.getWorldPosition(new MoonRend.Vector3()) || (pad && model.userData.padPosition?.(pad));
        const pinMatched = !!marker;
        if (!marker && model.userData.components[ref]) {
          const box = new MoonRend.Box3().setFromObject(model.userData.components[ref]);
          if (!box.isEmpty()) marker = box.getCenter(new MoonRend.Vector3());
        }
        pinLabel.textContent = pinMatched ? pad : ref;
        pinLabel.classList.toggle('mw-focus', data.camera === 'component');
        const selected = model.userData.components?.[ref];
        if (selected && ref !== 'PCB' && selected.visible) outline(selected, 0xffb31a);
      }
      for(const [id,object] of Object.entries(model.userData.components||{})) {
        if(id===data.hardware_id && !desk && !['assemble','quiz'].includes(data.page)) outline(object,0x5278da);
        else if(members.has(id)&&object.visible) outline(object,0xbd8a35);
      }
      if(model.userData.component===data.hardware_id) outline(model,0x5278da);
      else if(members.has(model.userData.component)) outline(model,0xbd8a35);
      if(model.userData.padPosition) {
        if(data.hardware_net) {
          const points=(data.hardware_nets||[data.hardware_net]).flatMap(net=>model.userData.netPads(net)).map(p=>model.userData.padPosition(p)).filter(Boolean);
          if(points.length) {
            const dots=new MoonRend.InstancedMesh(new MoonRend.SphereGeometry(.022,8,6),new MoonRend.MeshBasicMaterial({color:0xe9b958,depthTest:false}),points.length);
            points.forEach((p,i)=>dots.setMatrixAt(i,new MoonRend.Matrix4().makeTranslation(p.x,p.y,p.z))); selectionLayer.add(dots);
          }
        }
        for(const jumper of data.hardware_jumpers||[]) {
          const a=model.userData.padPosition(jumper.a),b=model.userData.padPosition(jumper.b); if(!a||!b)continue;
          const middle=a.clone().lerp(b,.5);middle.y+=.35;
          const curve=new MoonRend.CatmullRomCurve3([a,middle,b]);selectionLayer.add(new MoonRend.Mesh(new MoonRend.TubeGeometry(curve,24,.018,6,false),electronics.gold));
        }
      }
    }
  }

  function frame(time) {
    framePending = false;
    if (!host?.isConnected) { if (host) attach(null); return; }
    const dt = Math.min((time - lastTime) / 1000, .05); lastTime = time;
    if (document.hidden || !renderer || !data) return;
    phase += dt;
    controls.autoRotate = !!data.rotate && !reduced.matches; controls.autoRotateSpeed = 1.2; controls.update(dt);
    if (!reduced.matches && (controls.autoRotate ||
        (data.running && data.mission === 1) ||
        (data.workspace === 'robots' && data.page === 'drive' && data.drive !== 'idle'))) invalidate();
    if (data.page === 'desk') {
      const a = camera.position, b = controls.target;
      const pose = [a.x,a.y,a.z,b.x,b.y,b.z].join(',');
      if (!dirty && lastPose === pose) return;
      if (!dirty && lastPose !== pose) savedView = null;
      dirty = false;
      lastPose = pose;
    }
    if (!reduced.matches) models.forEach(model => {
      if (model.userData.led) {
        let brightness = .02;
        if (data.running) {
          if ([2,7].includes(data.mission)) brightness = data.value > 50 ? 1 : .02;
          else if (data.mission === 3) brightness = data.value / 100;
          else if (data.mission === 6) brightness = data.value < 40 ? 1 : .02;
          else if (data.mission === 1) brightness = Math.sin(phase * Math.PI * 2) > 0 ? 1 : .02;
          else if (data.mission === 10) brightness = data.value / 100;
        }
        model.userData.led.emissive.setRGB(brightness * .8, brightness * .12, brightness * .05);
      }
      if (model.userData.servoArm) model.userData.servoArm.rotation.y = data.running && data.nodes?.some(n => n.kind === 'pot') ? (data.value / 100 - .5) * Math.PI : 0;
      if (data.workspace === 'robots') {
        const moving = data.page === 'drive' && data.drive !== 'idle';
        const speed = data.drive === 'run' ? 9 : 5;
        model.position.set(data.motion?.x || 0, data.motion?.height || 0, data.motion?.z || 0);
        model.rotation.z = moving && data.drive === 'flip' ? Math.sin(phase * 2) * Math.PI : 0;
        model.userData.limbs?.forEach((limb,i) => { limb.rotation.x = moving ? Math.sin(phase * speed + (i % 2) * Math.PI) * (data.drive === 'punch' || data.drive === 'kungfu' ? i > 1 ? 1.2 : .1 : .4) : 0; });
      }
    });
    if (marker) {
      camera.updateMatrixWorld();
      projected.copy(marker).project(camera);
      const x = (1+projected.x)*host.clientWidth*.5, y = (1-projected.y)*host.clientHeight*.5;
      pinLabel.hidden = Math.abs(projected.z)>1 || Math.abs(projected.x)>1 || Math.abs(projected.y)>1;
      pinLabel.style.transform = 'translate('+x+'px,'+y+'px)';
      pinLabel.classList.toggle('mw-above', y > host.clientHeight-120 || (data.camera==='component' && y>75 && y<host.clientHeight/2));
      pinLabel.classList.toggle('mw-inward', x>host.clientWidth-105);
    }
    renderer.render(scene, camera);
  }
  let pending = false;
  document.addEventListener('elf-cad-status', () => { forceCamera = ['workbench','kit','desk'].includes(data?.page)||data?.camera==='component'; signature = ''; update(); });
  new MutationObserver(() => { if (!pending) { pending = true; queueMicrotask(() => { pending = false; update(); }); } }).observe(document.getElementById('app'), { subtree: true, childList: true, attributes: true, attributeFilter: ['data-scene'] });
  update();
}
