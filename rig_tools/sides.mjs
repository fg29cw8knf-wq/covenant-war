// node sides.mjs in.glb out.glb leftBones rightBones  (comma lists; left is z<0): a vertex on one side never follows the other side's limb
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,L,R]=process.argv;const d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh());const J=node.getSkin().listJoints(),nm=J.map(j=>j.getName().replace('tripo::','')),JP=J.map(j=>j.getWorldTranslation());
const S=[L,R].map(s=>new Set(s.split(',').map(b=>{const i=nm.indexOf(b);if(i<0)throw Error(b);return i})));let c=0;
for(const p of node.getMesh().listPrimitives()){const P=p.getAttribute('POSITION'),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0');
 for(let i=0;i<P.getCount();i++){const q=P.getElement(i,[]);if(Math.abs(q[2])<.004)continue;const bad=S[q[2]<0?1:0],ok=S[q[2]<0?0:1];const j=JA.getElement(i,[]),w=WA.getElement(i,[]);let g=0;const o=[];for(let k=0;k<4;k++){if(w[k]>0&&bad.has(j[k]))g+=w[k];else o.push([j[k],w[k]])}
  if(g<.01)continue;c++;let b=-1,m=9;for(const k of ok){const e=Math.hypot(...JP[k].map((x,t)=>x-q[t]));if(e<m){m=e;b=k}}
  const h=o.find(x=>x[0]===b);if(h)h[1]+=g;else o.push([b,g]);o.sort((x,y)=>y[1]-x[1]);while(o.length<4)o.push([0,0]);o.length=4;const t=o.reduce((x,y)=>x+y[1],0);JA.setElement(i,o.map(x=>x[0]));WA.setElement(i,o.map(x=>x[1]/t))}}
console.log('crossed over',c);await io.write(out,d);
