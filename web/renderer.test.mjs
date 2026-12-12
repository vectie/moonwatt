import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import * as M from './moonrend-v1.mjs';
import { decodeBoard, loadBoard } from './board-glb.js';

test('MoonRend preserves the original compressed board meshes and component identities', async () => {
  const counts = {
    'elf-carrier': [1378, 1672854], 'ecb-camera': [424, 295726],
    'ecb-core': [2421, 2792657], 'ecb-base': [65, 1539454], 'ecb-lcd': [199, 304590],
  };
  for (const [name, expected] of Object.entries(counts)) {
    const bytes = await readFile(new URL('../public/models/'+name+'.glb',import.meta.url));
    const board = await decodeBoard(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset+bytes.byteLength));
    const model = board.clone(true);
    let meshes=0, triangles=0;
    model.traverse(o => {
      if (!o.isMesh) return;
      meshes++;
      triangles += o.geometry.index.count/3;
      assert.ok(o.material.name.startsWith('mat_'));
    });
    assert.deepEqual([meshes,triangles],expected);
    if (name === 'elf-carrier') {
      const connector = model.getObjectByName('P26');
      assert.ok(connector);
      const original = board.getObjectByName('P26').position.clone();
      connector.applyMatrix4(new M.Matrix4().makeScale(40,40,40));
      assert.ok(connector.position.distanceTo(original.multiplyScalar(40)) < 1e-6);
    }
  }
});

test('CAD decoder fails closed on invalid containers and unknown models', async () => {
  await assert.rejects(decodeBoard(new ArrayBuffer(32)), /damaged board/);
  await assert.rejects(loadBoard('../unknown'), /damaged board/);
});

test('Board extrusion leaves the hole open on both faces', () => {
  const outline = new M.Shape();
  outline.moveTo(-2,-1).lineTo(2,-1).lineTo(2,1).lineTo(-2,1).closePath();
  outline.holes.push(new M.Path().absarc(0,0,.5,0,Math.PI*2,true));
  const g = new M.ExtrudeGeometry(outline,{depth:.1,curveSegments:32,bevelEnabled:false});
  const p=g.attributes.position, indices=g.index.array;
  let area=0;
  for(let i=0;i<indices.length;i+=3) {
    const [a,b,c] = indices.subarray(i,i+3);
    const cross=(p.getX(b)-p.getX(a))*(p.getY(c)-p.getY(a))-(p.getX(c)-p.getX(a))*(p.getY(b)-p.getY(a));
    area+=Math.abs(cross)/2;
  }
  assert.ok(Math.abs(area-2*(8-Math.PI*.25))<.003);
});

test('Cable, pad ring and rounded chips have finite vertices and consistent face winding', () => {
  const path = new M.CatmullRomCurve3([new M.Vector3(),new M.Vector3(0,1,0),new M.Vector3(2,1,0)]);
  for (const g of [new M.TubeGeometry(path,32,.01,6),new M.RoundedBoxGeometry(2,1,.2,2,.05),new M.TorusGeometry(.3,.05,8,16)]) {
    const {position,normal} = g.attributes;
    assert.ok(position.array.every(Number.isFinite));
    const indices = g.index.array;
    const vertex = i => new M.Vector3().fromBufferAttribute(position,i);
    for (let i=0; i<indices.length; i+=3) {
      const [a,b,c] = indices.subarray(i,i+3);
      const face = vertex(b).sub(vertex(a)).cross(vertex(c).sub(vertex(a)));
      assert.ok(face.dot(new M.Vector3().fromBufferAttribute(normal,a)) > 0);
    }
  }
});
