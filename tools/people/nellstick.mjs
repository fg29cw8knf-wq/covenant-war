// Old Nell's stick came with two legs: the back one goes, the handle is closed over, and the whole stick rides in her right hand
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out]=process.argv;const d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const nm=node.getSkin().listJoints().map(j=>j.getName().replace('tripo::',''));const H=nm.indexOf('R_Hand');if(H<0)throw Error('no hand');
const p=node.getMesh().listPrimitives()[0],pos=p.getAttribute('POSITION'),P=pos.getArray(),n=P.length/3,I=[...p.getIndices().getArray()];
const map=new Map(),w=new Int32Array(n);for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(P[i*3+j]*1e5)).join();if(!map.has(k))map.set(k,map.size);w[i]=map.get(k)}
const f=Int32Array.from({length:map.size},(_,i)=>i),F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};for(let i=0;i<I.length;i+=3){f[F(w[I[i]])]=F(w[I[i+1]]);f[F(w[I[i+1]])]=F(w[I[i+2]])}
let st=-1;for(let i=0;i<n;i++)if(P[i*3+1]<.01&&P[i*3+2]>.15)st=F(w[i]);
const CUT=+(process.argv[4]??.535),keep=[],drop=[];for(let i=0;i<I.length;i+=3){const t=[I[i],I[i+1],I[i+2]];if(F(w[t[0]])===st&&t.some(v=>P[v*3]<.06&&P[v*3+1]<CUT))drop.push(t);else keep.push(t)}
// rim of the hole: edges of the kept faces whose other side was dropped
const E=new Map();for(const t of drop)for(let k=0;k<3;k++)E.set(w[t[k]]+'_'+w[t[(k+1)%3]],1);
const rim=[];for(const t of keep)if(F(w[t[0]])===st)for(let k=0;k<3;k++){const u=t[k],v=t[(k+1)%3];if(E.has(w[v]+'_'+w[u]))rim.push([u,v])}
const c=[0,0,0];for(const [u] of rim)for(let k=0;k<3;k++)c[k]+=P[u*3+k]/rim.length;
console.log('stick faces dropped',drop.length,'rim',rim.length,'middle',c.map(x=>x.toFixed(3)),'rim y',Math.min(...rim.map(e=>P[e[0]*3+1])).toFixed(3),Math.max(...rim.map(e=>P[e[0]*3+1])).toFixed(3));
// cap: a low dome, its paint taken from the rim
const A=new Map(p.listSemantics().map(s=>[s,{at:p.getAttribute(s),v:[...p.getAttribute(s).getArray()],k:p.getAttribute(s).getElementSize()}]));let N=n;const q=new Map();
const add=(i,g)=>{for(const [s,o] of A){const e=Array.from(o.v.slice(i*o.k,i*o.k+o.k));g(s,e);o.v.push(...e)}return N++};
const top=c[1]-.0035;const mid=i=>{return add(i,(s,e)=>{if(s==='POSITION'){e[0]=c[0];e[1]=top;e[2]=c[2]}if(s==='NORMAL'){e[0]=0;e[1]=-1;e[2]=0}})};
for(const [u,v] of rim){const m=mid(u);const r=x=>{if(!q.has(x))q.set(x,add(x,(s,e)=>{if(s==='NORMAL'){e[1]-=1;const L=Math.hypot(...e.slice(0,3))||1;for(let k=0;k<3;k++)e[k]/=L}}));return q.get(x)};keep.push([r(v),r(u),m])}
for(const [s,o] of A){const T=o.at.getArray().constructor;o.at.setArray(new T(o.v))}p.getIndices().setArray(new Uint32Array(keep.flat()));
const J=p.getAttribute('JOINTS_0'),W=p.getAttribute('WEIGHTS_0');let k=0;for(let i=0;i<N;i++){const e=p.getAttribute('POSITION').getElement(i,[]);const own=i<n?F(w[i])===st:true;if(own){J.setElement(i,[H,0,0,0]);W.setElement(i,[1,0,0,0]);k++}}
console.log('stick points to the hand',k);await io.write(out,d);
