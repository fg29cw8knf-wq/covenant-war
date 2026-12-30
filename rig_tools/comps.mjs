import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,minS]=process.argv;const d=await io.read(a);
for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives()){
 const P=p.getAttribute('POSITION'),I=p.getIndices(),n=P.getCount(),A=P.getArray(),idx=I.getArray();
 const map=new Map(),w=new Int32Array(n);for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k))map.set(k,map.size);w[i]=map.get(k)}
 const f=Int32Array.from({length:map.size},(_,i)=>i);const F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};
 for(let i=0;i<idx.length;i+=3){f[F(w[idx[i]])]=F(w[idx[i+1]]);f[F(w[idx[i+1]])]=F(w[idx[i+2]])}
 const c=new Map();for(let i=0;i<idx.length;i+=3){const r=F(w[idx[i]]);let o=c.get(r);if(!o)c.set(r,o={t:0,lo:[9,9,9],hi:[-9,-9,-9]});o.t++;for(let k=0;k<3;k++)for(let j=0;j<3;j++){const v=A[idx[i+k]*3+j];o.lo[j]=Math.min(o.lo[j],v);o.hi[j]=Math.max(o.hi[j],v)}}
 const s=[...c.entries()].sort((x,y)=>y[1].t-x[1].t);console.log('components',s.length);
 for(const [r,o] of s.slice(0,45))console.log(o.t,o.lo.map(v=>v.toFixed(3)).join(' '),'|',o.hi.map(v=>v.toFixed(3)).join(' '));
 if(out){const kill=new Set(s.filter(([r,o])=>o.t<+minS).map(x=>x[0]));const keep=[];let k=0;for(let i=0;i<idx.length;i+=3)if(!kill.has(F(w[idx[i]])))keep.push(idx[i],idx[i+1],idx[i+2]);else k++;I.setArray(new Uint32Array(keep));console.log('removed tris',k,'pieces',kill.size)}
}
if(out)await io.write(out,d);
for(const s of d.getRoot().listSkins())console.log(s.listJoints().map(j=>j.getName()+'@'+j.getWorldTranslation().map(v=>v.toFixed(2)).join(',')).join('  '));
