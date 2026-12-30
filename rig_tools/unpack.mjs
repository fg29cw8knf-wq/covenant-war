import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';import {MeshoptDecoder} from 'meshoptimizer';import {dequantize} from '@gltf-transform/functions';
await MeshoptDecoder.ready;const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
const [,,a,b]=process.argv;const d=await io.read(a);await d.transform(dequantize());for(const e of d.getRoot().listExtensionsUsed())if(/meshopt|quantization/i.test(e.extensionName))e.dispose();
let t=0;for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives())t+=(p.getIndices()?.getCount()??p.getAttribute('POSITION').getCount())/3;
console.log(b,'tris',t,'bones',d.getRoot().listSkins().map(s=>s.listJoints().length),'anims',d.getRoot().listAnimations().length,'tex',d.getRoot().listTextures().map(x=>x.getName()+' '+x.getMimeType()+' '+x.getSize()),'mat',d.getRoot().listMaterials().map(m=>[!!m.getBaseColorTexture(),!!m.getNormalTexture(),!!m.getMetallicRoughnessTexture(),m.getMetallicFactor(),m.getRoughnessFactor()]));
await io.write(b,d);
