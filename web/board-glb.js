import { BufferGeometry, BufferAttribute, Color, DoubleSide, Group, Mesh, MeshStandardMaterial } from './moonrend-v1.mjs';

// The five local CAD exports contain a GLB v2 scene, quantized signed XYZ
// attributes and unsigned triangle indices. No external buffers or textures.
const boardNames = new Set(['elf-carrier', 'ecb-base', 'ecb-core', 'ecb-lcd', 'ecb-camera']);
const requireBoard = valid => { if (!valid) throw new Error('Unsupported or damaged board geometry'); };

export async function loadBoard(id) {
  requireBoard(boardNames.has(id));
  const response = await fetch('/models/' + id + '.glb', { redirect: 'error' });
  if (!response.ok) throw new Error('Could not read local board geometry');
  return decodeBoard(await response.arrayBuffer());
}

export async function decodeBoard(buffer) {
  requireBoard(buffer.byteLength >= 28 && buffer.byteLength <= 16 * 1024 * 1024);
  const header = new DataView(buffer);
  const word = offset => header.getUint32(offset, true);
  requireBoard(word(0) === 0x46546c67 && word(4) === 2 && word(8) === buffer.byteLength && word(16) === 0x4e4f534a);
  const binaryStart = 28 + word(12);
  requireBoard(binaryStart <= buffer.byteLength && word(binaryStart - 4) === 0x004e4942 &&
    word(binaryStart - 8) === buffer.byteLength - binaryStart);
  const doc = JSON.parse(new TextDecoder('utf-8',{fatal:true}).decode(new Uint8Array(buffer,20,word(12))));
  requireBoard(doc.asset.version === '2.0' && !doc.images && !doc.buffers.some(b => b.uri) &&
    doc.nodes.length <= 4096 && doc.bufferViews.reduce((sum,b) => sum+b.byteLength,0) <= 64 * 1024 * 1024);
  const { MeshoptDecoder } = await import('meshoptimizer/decoder');
  await MeshoptDecoder.ready;
  const decoded = new Map(), attributes = new Map();
  function attribute(index, scalar) {
    if (attributes.has(index)) return attributes.get(index);
    const accessor = doc.accessors[index], view = doc.bufferViews[accessor.bufferView];
    const packed = view.extensions?.EXT_meshopt_compression;
    requireBoard(packed?.buffer === 0 && packed.mode === (scalar ? 'TRIANGLES' : 'ATTRIBUTES') &&
      !packed.filter && packed.count * packed.byteStride === view.byteLength && view.byteLength > 0);
    const stride = packed.byteStride, offset = accessor.byteOffset || 0, count = accessor.count;
    requireBoard(Number.isInteger(count) && count > 0 && offset >= 0 && offset + count * stride <= view.byteLength);
    let bytes = decoded.get(view);
    if (!bytes) {
      const source = new Uint8Array(buffer,binaryStart + (packed.byteOffset || 0),packed.byteLength);
      bytes = new Uint8Array(view.byteLength);
      MeshoptDecoder.decodeGltfBuffer(bytes,packed.count,stride,source,packed.mode);
      decoded.set(view,bytes);
    }
    let result;
    if (scalar) {
      requireBoard(accessor.type === 'SCALAR' && count % 3 === 0 &&
        ((stride === 2 && accessor.componentType === 5123) || (stride === 4 && accessor.componentType === 5125)));
      const Indices = stride === 2 ? Uint16Array : Uint32Array;
      result = new BufferAttribute(new Uint32Array(new Indices(bytes.buffer,offset,count)),1);
    } else {
      requireBoard(accessor.type === 'VEC3' && accessor.componentType === 5122 && accessor.normalized && stride === 8);
      const xyz = new Float32Array(count*3), quantized = new Int16Array(bytes.buffer,offset,count*4);
      for (let i=0; i<count; i++) for (let j=0; j<3; j++)
        xyz[i*3+j] = Math.max(-1, quantized[i*4+j]/32767);
      result = new BufferAttribute(xyz,3);
    }
    attributes.set(index,result);
    return result;
  }

  const materials = doc.materials.map(({name,pbrMetallicRoughness: pbr}) => {
    const [r,g,b] = pbr?.baseColorFactor || [1,1,1];
    return new MeshStandardMaterial({name,color:new Color(r,g,b),side:DoubleSide});
  });
  const meshes = doc.meshes.map(mesh => mesh.primitives.map(primitive => {
    requireBoard((primitive.mode ?? 4) === 4 && materials[primitive.material]);
    const positions = attribute(primitive.attributes.POSITION,false);
    const normals = attribute(primitive.attributes.NORMAL,false);
    const indices = attribute(primitive.indices,true);
    requireBoard(normals.count === positions.count && indices.array.every(i => i < positions.count));
    const geometry = new BufferGeometry().setAttribute('position',positions).setAttribute('normal',normals).setIndex(indices);
    return {geometry, material:materials[primitive.material]};
  }));
  const visited = new Set();
  function attach(parent, index, depth) {
    const node = doc.nodes[index];
    requireBoard(node && !visited.has(index) && depth < 64 && !node.matrix);
    visited.add(index);
    const group = new Group();
    group.name = node.name || '';
    if (node.translation) group.position.fromArray(node.translation);
    if (node.rotation) group.quaternion.set(...node.rotation).normalize();
    if (node.scale) group.scale.fromArray(node.scale);
    parent.add(group);
    if (node.mesh !== undefined)
      for (const {geometry,material} of meshes[node.mesh]) group.add(new Mesh(geometry,material));
    for (const child of node.children || []) attach(group,child,depth+1);
  }
  const scene = new Group();
  for (const root of doc.scenes[doc.scene || 0].nodes) attach(scene,root,0);
  return scene;
}
