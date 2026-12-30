// strands follow their root: node rootskin.mjs in.glb out.glb coreRadius "x0,x1,y0,y1" bone,bone (chain bones that make the core)
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,R,boxS,chainS]=process.argv;const d=await io.read(a);const box=boxS.split(',').map(Number),chain=chainS.split(',');
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const J=node.getSkin().listJoints(),nm=J.map(j=>j.getName().replace('tripo::',''));const C=chain.map(c=>nm.indexOf(c)),Q=C.map(i=>J[i].getWorldTranslation());
const ds=(p,u,v)=>{const w=v.map((x,i)=>x-u[i]),l=w.reduce((s,x)=>s+x*x,0);let t=l?w.reduce((s,x,i)=>s+(p[i]-u[i])*x,0)/l:0;t=Math.max(0,Math.min(1,t));return Math.hypot(...p.map((x,i)=>x-u[i]-t*w[i]))};
for(const p of node.getMesh().listPrimitives()){const A=p.getAttribute('POSITION').getArray(),n=A.length/3,idx=p.getIndices().getArray(),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0');
 const map=new Map(),w=new Int32Array(n),rep=[];for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k)){map.set(k,map.size);rep.push(i)}w[i]=map.get(k)}
 const N=map.size,nb=Array.from({length:N},()=>new Set());for(let i=0;i<idx.length;i+=3){const t=[w[idx[i]],w[idx[i+1]],w[idx[i+2]]];for(const x of t)for(const y of t)if(x!==y)nb[x].add(y)}
 const P=rep.map(i=>[A[i*3],A[i*3+1],A[i*3+2]]);const core=P.map(q=>{let m=9;for(let k=0;k+1<Q.length;k++)m=Math.min(m,ds(q,Q[k],Q[k+1]));return m<+R});const inb=P.map(q=>q[0]>box[0]&&q[0]<box[1]&&q[1]>box[2]&&q[1]<box[3]);
 const D=new Float64Array(N).fill(1e9),S=new Int32Array(N).fill(-1);const h=[];const push=(v,x)=>{let i=h.length;h.push([v,x]);while(i&&h[(i-1)>>1][1]>x){const q=(i-1)>>1;[h[i],h[q]]=[h[q],h[i]];i=q}},pop=()=>{const t=h[0],e=h.pop();if(h.length){h[0]=e;let i=0;for(;;){let l=2*i+1,m=i;if(l<h.length&&h[l][1]<h[m][1])m=l;if(l+1<h.length&&h[l+1][1]<h[m][1])m=l+1;if(m===i)break;[h[i],h[m]]=[h[m],h[i]];i=m}}return t};
 for(let v=0;v<N;v++)if(core[v]){D[v]=0;S[v]=v;push(v,0)}
 while(h.length){const [v,x]=pop();if(x>D[v])continue;for(const u of nb[v]){const e=x+Math.hypot(...P[u].map((q,i)=>q-P[v][i]));if(e<D[u]){D[u]=e;S[u]=S[v];push(u,e)}}}
 const G=rep.map(i=>[JA.getElement(i,[]),WA.getElement(i,[])]);let c=0;const lone=[];
 // loose pieces with no path to the core take the weights of the nearest core vertex to their closest point
 for(let v=0;v<N;v++)if(S[v]<0&&inb[v])lone.push(v);
 if(lone.length){const f=new Map();const seen=new Set();for(const s of lone){if(seen.has(s))continue;const q=[s],g=[];seen.add(s);while(q.length){const v=q.pop();g.push(v);for(const u of nb[v])if(!seen.has(u)){seen.add(u);q.push(u)}}let b=[9,-1];for(const v of g)for(let u=0;u<N;u++)if(S[u]>=0){const e=Math.hypot(P[u][0]-P[v][0],P[u][1]-P[v][1],P[u][2]-P[v][2]);if(e<b[0])b=[e,u]}for(const v of g)S[v]=S[b[1]]}console.log('loose verts',lone.length)}
 const src=new Int32Array(N);for(let v=0;v<N;v++)src[v]=(inb[v]&&!core[v]&&S[v]>=0)?S[v]:v;for(let i=0;i<n;i++){const v=w[i];if(src[v]!==v)c++;const [j,q]=G[src[v]];JA.setElement(i,j);WA.setElement(i,q)}console.log('re-rooted',c)}
await io.write(out,d);
