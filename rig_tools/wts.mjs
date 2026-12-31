// wts.mjs in x0 x1 y0 y1 z0 z1 : which bones hold the points inside a box (model's own units), and which loose pieces they belong to
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,f,...b]=process.argv;const B=b.map(Number);const d=await io.read(f);const J=d.getRoot().listSkins()[0].listJoints().map(j=>j.getName());
for(const m of d.getRoot().listMeshes())for(const p of m.listPrimitives()){const P=p.getAttribute('POSITION').getArray(),j=p.getAttribute('JOINTS_0').getArray(),w=p.getAttribute('WEIGHTS_0'),W=w.getArray(),I=p.getIndices().getArray(),n=P.length/3;
 const par=Int32Array.from({length:n},(_,i)=>i),find=i=>{while(par[i]!==i)i=par[i]=par[par[i]];return i};const key=new Map();
 for(let i=0;i<n;i++){const k=[0,1,2].map(q=>Math.round(P[i*3+q]*20000)).join();if(key.has(k))par[find(i)]=find(key.get(k));else key.set(k,i)}
 for(let i=0;i<I.length;i+=3){par[find(I[i])]=find(I[i+1]);par[find(I[i+1])]=find(I[i+2])}
 const c={},s={},tot={};for(let i=0;i<n;i++)tot[find(i)]=(tot[find(i)]||0)+1;let k=0;
 for(let i=0;i<n;i++){if([0,1,2].every(q=>P[i*3+q]>=B[q*2]&&P[i*3+q]<=B[q*2+1])){k++;let g=0;for(let q=1;q<4;q++)if(W[i*4+q]>W[i*4+g])g=q;c[J[j[i*4+g]]]=(c[J[j[i*4+g]]]||0)+1;s[find(i)]=(s[find(i)]||0)+1}}
 console.log(k,'points',JSON.stringify(c));console.log('pieces (in box/whole)',Object.entries(s).sort((a,b)=>b[1]-a[1]).slice(0,12).map(([q,v])=>`${q}:${v}/${tot[q]}`).join(' '))}
