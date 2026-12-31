import {NodeIO,VertexLayout} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).setVertexLayout(VertexLayout.SEPARATE);const d=await io.read(process.argv[2]);
for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives())for(const s of p.listSemantics()){const a=p.getAttribute(s);if(s.startsWith('JOINTS')||s.startsWith('WEIGHTS'))continue;if(!(a.getArray() instanceof Float32Array)){const n=a.getElementSize(),o=new Float32Array(a.getCount()*n);for(let i=0;i<a.getCount();i++)o.set(a.getElement(i,[]),i*n);a.setNormalized(false);a.setArray(o)}}
for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives()){const a=p.getAttribute('WEIGHTS_0');if(!(a.getArray() instanceof Float32Array)){const o=new Float32Array(a.getCount()*4);for(let i=0;i<a.getCount();i++)o.set(a.getElement(i,[]),i*4);a.setNormalized(false);a.setArray(o)}}
await io.write(process.argv[3],d);
