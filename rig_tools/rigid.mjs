// node rigid.mjs in.glb out.glb [stiff=0.2] [Bone@x0,y0,z0,x1,y1,z1 ...]
// What's held or worn moves as one: every loose piece inside a box goes to that bone alone, and every
// other loose piece smaller than `stiff` across (m, on Tripo's 1 m model) takes one set of weights, its own average.
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,...R]=process.argv;const d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const nm=node.getSkin().listJoints().map(j=>j.getName().replace('tripo::',''));
const stiff=+(R.find(r=>r.startsWith('stiff='))??'stiff=0.2').slice(6);const rules=R.filter(r=>r.includes('@')).map(r=>{const [b,q]=r.split('@');const i=nm.indexOf(b);if(i<0)throw Error('no bone '+b);return{b,i,q:q.split(',').map(Number),n:0}});let av=0;
for(const p of node.getMesh().listPrimitives()){
 const P=p.getAttribute('POSITION'),A=P.getArray(),n=P.getCount(),idx=p.getIndices().getArray(),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0');
 const map=new Map(),w=new Int32Array(n);for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k))map.set(k,map.size);w[i]=map.get(k)}
 const f=Int32Array.from({length:map.size},(_,i)=>i),F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};
 for(let i=0;i<idx.length;i+=3){f[F(w[idx[i]])]=F(w[idx[i+1]]);f[F(w[idx[i+1]])]=F(w[idx[i+2]])}
 const C=new Map();for(let i=0;i<n;i++){const r=F(w[i]);let o=C.get(r);if(!o)C.set(r,o={v:[],lo:[9,9,9],hi:[-9,-9,-9]});o.v.push(i);for(let j=0;j<3;j++){const q=A[i*3+j];o.lo[j]=Math.min(o.lo[j],q);o.hi[j]=Math.max(o.hi[j],q)}}
 const big=Math.max(...[...C.values()].map(o=>o.v.length));
 for(const o of C.values()){let s;const ru=rules.find(r=>o.lo.every((x,j)=>x>=r.q[j]-1e-3)&&o.hi.every((x,j)=>x<=r.q[j+3]+1e-3));
  if(ru){s=[[ru.i,1]];ru.n++}else{if(o.v.length===big||Math.hypot(...o.hi.map((x,j)=>x-o.lo[j]))>stiff)continue;const m=new Map();for(const i of o.v){const j=JA.getElement(i,[]),q=WA.getElement(i,[]);for(let k=0;k<4;k++)m.set(j[k],(m.get(j[k])??0)+q[k])}s=[...m].sort((x,y)=>y[1]-x[1]).slice(0,4);av++}
  while(s.length<4)s.push([0,0]);const t=s.reduce((x,y)=>x+y[1],0)||1;for(const i of o.v){JA.setElement(i,s.map(x=>x[0]));WA.setElement(i,s.map(x=>x[1]/t))}}
}
console.log(out.split('/').pop(),'averaged',av,rules.map(r=>r.b+':'+r.n).join(' '));await io.write(out,d);
