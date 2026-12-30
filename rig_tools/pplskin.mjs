// people: things hung on a belt move as one piece; a skirt's layers share one set of weights so they can't cut through each other
// node pplskin.mjs in out '{"hang":{"y":[.33,.61],"zmax":.17,"max":2000,"thigh":.35},"skirt":{"top":.57,"bot":.45,"tris":[2760,2592],"max":.95}}'
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,o]=process.argv;const O=JSON.parse(o),d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const nm=node.getSkin().listJoints().map(j=>j.getName().replace('tripo::',''));const B=s=>nm.indexOf(s);const PE=B('Pelvis'),LT=B('L_Thigh'),RT=B('R_Thigh');
const ss=(x,a,b)=>{let t=(x-a)/(b-a);t=Math.max(0,Math.min(1,t));return t*t*(3-2*t)};
for(const p of node.getMesh().listPrimitives()){const A=p.getAttribute('POSITION').getArray(),n=A.length/3,idx=p.getIndices().getArray(),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0');
 const map=new Map(),w=new Int32Array(n);for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k))map.set(k,map.size);w[i]=map.get(k)}
 const f=Int32Array.from({length:map.size},(_,i)=>i),F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};for(let i=0;i<idx.length;i+=3){f[F(w[idx[i]])]=F(w[idx[i+1]]);f[F(w[idx[i+1]])]=F(w[idx[i+2]])}
 const C=new Map();for(let i=0;i<idx.length;i+=3){const r=F(w[idx[i]]);if(!C.has(r))C.set(r,{t:0,lo:[9,9,9],hi:[-9,-9,-9]});C.get(r).t++}for(let i=0;i<n;i++){const c=C.get(F(w[i]));if(c)for(let k=0;k<3;k++){c.lo[k]=Math.min(c.lo[k],A[i*3+k]);c.hi[k]=Math.max(c.hi[k],A[i*3+k])}}
 let h=0,s=0,hc=new Set();const set=(i,m)=>{m=m.filter(x=>x[1]>0);while(m.length<4)m.push([0,0]);const t=m.reduce((q,x)=>q+x[1],0);JA.setElement(i,m.map(x=>x[0]));WA.setElement(i,m.map(x=>x[1]/t))};
 for(let i=0;i<n;i++){const r=F(w[i]),c=C.get(r);if(!c)continue;const y=A[i*3+1],z=A[i*3+2];
  if(O.skirt&&(O.skirt.tris.includes(c.t))){const S=O.skirt;if(y<S.top+.02){const t=S.max*ss(y,S.top,S.bot),l=1-ss(z,-S.mid,S.mid);const m=[[PE,1-t],[LT,t*l],[RT,t*(1-l)]];const b=ss(y,S.top+.02,S.top-.01);if(b>=1)set(i,m);else{const j=JA.getElement(i,[]),q=WA.getElement(i,[]);const M=new Map();j.forEach((x,k)=>M.set(x,(M.get(x)??0)+q[k]*(1-b)));m.forEach(([x,v])=>M.set(x,(M.get(x)??0)+v*b));set(i,[...M].sort((x,y)=>y[1]-x[1]).slice(0,4))}s++}continue}
  const H=O.hang,cy=(c.lo[1]+c.hi[1])/2,cz=(c.lo[2]+c.hi[2])/2;if(H&&c.t<H.max&&cy>H.y[0]&&cy<H.y[1]&&c.lo[1]>H.y[0]-.05&&Math.max(-c.lo[2],c.hi[2])<H.zmax&&!(H.skip??[]).includes(c.t)){const t=H.thigh*ss(Math.abs(cz),.01,.05);set(i,[[PE,1-t],[cz<0?LT:RT,t]]);h++;hc.add(r)}}
 console.log('hung',h,'verts in',hc.size,'pieces; skirt',s)}
await io.write(out,d);
