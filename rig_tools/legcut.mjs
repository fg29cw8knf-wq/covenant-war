// legcut.mjs in out plan.json : take the planned triangles off and cap the holes with a small dome in the skin colour at the edge
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';import fs from 'fs';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,pf]=process.argv;const d=await io.read(a);const plan=JSON.parse(fs.readFileSync(pf));
const p=d.getRoot().listMeshes()[0].listPrimitives()[0];const I=p.getIndices().getArray();const ni=[];for(const t of plan.keep)ni.push(I[t*3],I[t*3+1],I[t*3+2]);
const sem=p.listSemantics(),at={};for(const s of sem){const x=p.getAttribute(s);at[s]={x,n:x.getElementSize(),v:[]};for(let i=0;i<x.getCount();i++)at[s].v.push(x.getElement(i,[]))}
const add=o=>{for(const s of sem)at[s].v.push(o[s]);return at[sem[0]].v.length-1};const get=i=>Object.fromEntries(sem.map(s=>[s,[...at[s].v[i]]]));
for(const L of plan.loops){const q=L.map(get);const c=[0,1,2].map(k=>q.reduce((s,v)=>s+v.POSITION[k],0)/q.length);let n=[0,0,0];for(let i=0;i<q.length;i++){const u=q[i].POSITION.map((v,k)=>v-c[k]),w=q[(i+1)%q.length].POSITION.map((v,k)=>v-c[k]);n[0]+=u[1]*w[2]-u[2]*w[1];n[1]+=u[2]*w[0]-u[0]*w[2];n[2]+=u[0]*w[1]-u[1]*w[0]}
 const l=Math.hypot(...n)||1;n=n.map(v=>v/l);const r=Math.sqrt(l/2/Math.PI);const uv=q[0].TEXCOORD_0;console.log('cap',L.length,'at',c.map(v=>v.toFixed(3)).join(' '),'faces',n.map(v=>v.toFixed(2)).join(' '),'radius',r.toFixed(3));
 const ring=(f,h)=>q.map(v=>{const g=get(L[0]);const e=v.POSITION.map((x,k)=>x-c[k]);const el=Math.hypot(...e)||1;const m=n.map((x,k)=>x*(1-f*.7)+e[k]/el*f*.7),ml=Math.hypot(...m);return add({...g,...v,POSITION:e.map((x,k)=>c[k]+x*f+n[k]*h*r),NORMAL:m.map(x=>x/ml),TEXCOORD_0:[...uv]})});
 const R=[ring(1,0),ring(.8,.22),ring(.45,.36)];const top=add({...q[0],POSITION:c.map((x,k)=>x+n[k]*.42*r),NORMAL:n,TEXCOORD_0:[...uv]});const m=q.length;
 for(let k=0;k<2;k++)for(let i=0;i<m;i++){const j=(i+1)%m;ni.push(R[k][i],R[k][j],R[k+1][j],R[k][i],R[k+1][j],R[k+1][i])}for(let i=0;i<m;i++)ni.push(R[2][i],R[2][(i+1)%m],top)}
const map=new Map(),order=[];for(let i=0;i<ni.length;i++){let k=map.get(ni[i]);if(k===undefined){k=order.length;map.set(ni[i],k);order.push(ni[i])}ni[i]=k}for(const s of sem)at[s].v=order.map(i=>at[s].v[i]);   // drop points nothing uses
for(const s of sem){const C=at[s].x.getArray().constructor;at[s].x.setArray(new C(at[s].v.flat()))}
p.getIndices().setArray(new Uint32Array(ni));await io.write(out,d);console.log('triangles',ni.length/3);
