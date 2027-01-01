// bake.mjs in out: a still model's own size and place put into its points (the props tool reads the points alone), stood on the floor and centred
import {NodeIO,VertexLayout} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';import {transformMesh} from '@gltf-transform/functions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).setVertexLayout(VertexLayout.SEPARATE);const [,,a,o]=process.argv;const d=await io.read(a);
for(const n of d.getRoot().listNodes()){const m=n.getMesh();if(!m)continue;transformMesh(m,n.getWorldMatrix());n.setMatrix([1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]);for(let p=n.getParentNode?.();p;p=p.getParentNode())p.setMatrix([1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]);
 for(const p of m.listPrimitives()){const A=p.getAttribute('POSITION'),x=A.getArray();const lo=[9,9,9],hi=[-9,-9,-9];for(let i=0;i<x.length;i++){lo[i%3]=Math.min(lo[i%3],x[i]);hi[i%3]=Math.max(hi[i%3],x[i])}const c=[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2];for(let i=0;i<x.length;i++)x[i]-=c[i%3];A.setArray(x);console.log(o.split('/').pop(),hi.map((h,i)=>(h-lo[i]).toFixed(3)).join(' '),'nodes',d.getRoot().listNodes().length)}}
await io.write(o,d);
