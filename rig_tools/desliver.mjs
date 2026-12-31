// desliver.mjs in out [longer=.1] [thinner=.05]: takes out stray needle faces (long, and far thinner than they are long)
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,o,Ls='.1',Rs='.05']=process.argv;const d=await io.read(a);let k=0;
for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives()){const P=p.getAttribute('POSITION').getArray(),I=p.getIndices(),x=I.getArray(),keep=[];
 const g=(i,j)=>Math.hypot(P[i*3]-P[j*3],P[i*3+1]-P[j*3+1],P[i*3+2]-P[j*3+2]);
 for(let i=0;i<x.length;i+=3){const [u,v,w]=[x[i],x[i+1],x[i+2]],e=[g(u,v),g(v,w),g(w,u)],L=Math.max(...e),s=(e[0]+e[1]+e[2])/2,A=Math.sqrt(Math.max(s*(s-e[0])*(s-e[1])*(s-e[2]),0));if(L>+Ls&&2*A/L<L*+Rs)k++;else keep.push(u,v,w)}I.setArray(new Uint32Array(keep))}
console.log('needles out',k);await io.write(o,d);
