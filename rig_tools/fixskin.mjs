import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,ratioS='2.2',slackS='.05',iterS='6',killS='']=process.argv;const d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const J=node.getSkin().listJoints();const nm=J.map(j=>j.getName().replace('tripo::',''));
const JP=J.map(j=>j.getWorldTranslation());const ji=new Map(J.map((j,i)=>[j,i]));
const seg=J.map((j,i)=>{const c=j.listChildren().filter(k=>ji.has(k)).map(k=>JP[ji.get(k)]);return c.length?c.map(q=>[JP[i],q]):[[JP[i],JP[i]]]});
const ds=(p,[u,v])=>{const w=[v[0]-u[0],v[1]-u[1],v[2]-u[2]],l=w[0]**2+w[1]**2+w[2]**2;let t=l?((p[0]-u[0])*w[0]+(p[1]-u[1])*w[1]+(p[2]-u[2])*w[2])/l:0;t=Math.max(0,Math.min(1,t));return Math.hypot(p[0]-u[0]-t*w[0],p[1]-u[1]-t*w[1],p[2]-u[2]-t*w[2])};
for(const p of node.getMesh().listPrimitives()){
 const P=p.getAttribute('POSITION'),A=P.getArray(),n=P.getCount(),I=p.getIndices(),idx=I.getArray(),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0');console.log('sets',p.listSemantics().filter(s=>/JOINTS|WEIGHTS/.test(s)).join());
 const map=new Map(),w=new Int32Array(n),rep=[];for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k)){map.set(k,map.size);rep.push(i)}w[i]=map.get(k)}
 const N=map.size,nb=Array.from({length:N},()=>new Set());const f=Int32Array.from({length:N},(_,i)=>i),F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};
 for(let i=0;i<idx.length;i+=3){const t=[w[idx[i]],w[idx[i+1]],w[idx[i+2]]];for(const x of t)for(const y of t)if(x!==y)nb[x].add(y);f[F(t[0])]=F(t[1]);f[F(t[1])]=F(t[2])}
 if(killS){const kill=killS.split(',').map(Number);const c=new Map();for(let i=0;i<idx.length;i+=3){const r=F(w[idx[i]]);c.set(r,(c.get(r)??0)+1)}const keep=[];let k=0;for(let i=0;i<idx.length;i+=3)if(kill.includes(c.get(F(w[idx[i]]))))k++;else keep.push(idx[i],idx[i+1],idx[i+2]);I.setArray(new Uint32Array(keep));console.log('removed loose tris',k)}
 let W=rep.map(i=>{const j=JA.getElement(i,[]),q=WA.getElement(i,[]);const m=new Map();for(let k=0;k<4;k++)if(q[k]>0)m.set(j[k],(m.get(j[k])??0)+q[k]);return m});
 const pos=rep.map(i=>[A[i*3],A[i*3+1],A[i*3+2]]);const dist=pos.map(q=>seg.map(s=>Math.min(...s.map(e=>ds(q,e)))));
 const stat=new Map();let bad=0;const flag=new Uint8Array(N);
 W=W.map((m,v)=>{const D=dist[v],mn=Math.min(...D);let drop=0;const o=new Map();for(const [b,x] of m){if(D[b]>mn*+ratioS+ +slackS){drop+=x;stat.set(nm[b],(stat.get(nm[b])??0)+x)}else o.set(b,x)}if(drop>.02){bad++;flag[v]=1}if(!o.size||drop>.6){return o.size&&drop<.9?o:new Map()}return o});
 const norm=m=>{let s=0;for(const x of m.values())s+=x;if(s>0)for(const [k,x] of m)m.set(k,x/s);return m};W.forEach(norm);
 console.log('verts',N,'with far weights',bad,'worst',[...stat].sort((x,y)=>y[1]-x[1]).slice(0,14).map(([k,x])=>k+':'+x.toFixed(0)).join(' '));
 const avg=(v)=>{const o=new Map();let c=0;for(const u of nb[v]){if(!W[u].size)continue;c++;for(const [b,x] of W[u])o.set(b,(o.get(b)??0)+x)}return c?norm(o):null};
 let empty=[];for(let r=0;r<200;r++){empty=[];for(let v=0;v<N;v++)if(!W[v].size)empty.push(v);if(!empty.length)break;const s=empty.map(v=>[v,avg(v)]).filter(x=>x[1]);if(!s.length)break;for(const [v,m] of s)W[v]=m}
 for(const v of empty){const D=dist[v];W[v]=new Map([[D.indexOf(Math.min(...D)),1]])}
 const l1=(x,y)=>{let s=0;for(const [b,q] of x)s+=Math.abs(q-(y.get(b)??0));for(const [b,q] of y)if(!x.has(b))s+=q;return s};
 let fixed=0;for(let r=0;r<+iterS;r++){const nx=W.map((m,v)=>{const g=avg(v);if(!g)return m;const e=l1(m,g);if(e<.35&&!flag[v])return m;const t=e>.8?.9:.5,o=new Map();for(const [b,x] of m)o.set(b,x*(1-t));for(const [b,x] of g)o.set(b,(o.get(b)??0)+x*t);fixed++;return o});W=nx}
 console.log('smoothed',fixed);
 for(let i=0;i<n;i++){const s=[...W[w[i]]].sort((x,y)=>y[1]-x[1]).slice(0,4);while(s.length<4)s.push([0,0]);const t=s.reduce((x,y)=>x+y[1],0)||1;JA.setElement(i,s.map(x=>x[0]));WA.setElement(i,s.map(x=>x[1]/t))}
}
await io.write(out,d);
