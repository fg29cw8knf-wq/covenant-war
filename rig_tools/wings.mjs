// wings.mjs in out: gives a two-legged rig (Tripo "biped") its own wing bones, for a creature with wings on its back.
// Wing_L/R at the root, Wing_L/R_Top (outer half of the upper wing), Wing_L/R_Low (the lower wing). Skirt pieces to the hips, head pieces to the head.
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out]=process.argv;const d=await io.read(a);
const node=d.getRoot().listNodes().find(n=>n.getSkin()&&n.getMesh()),skin=node.getSkin(),J=skin.listJoints(),nm=J.map(j=>j.getName().replace('tripo::','')),ix=s=>{const i=nm.indexOf(s);if(i<0)throw Error(s);return i};
const inv=m=>{const o=new Array(16),[a,b,c,e,f,g,h,i,j]=[m[0],m[1],m[2],m[4],m[5],m[6],m[8],m[9],m[10]],D=a*(f*j-g*i)-e*(b*j-c*i)+h*(b*g-c*f);
 const r=[(f*j-g*i)/D,(c*i-b*j)/D,(b*g-c*f)/D,(g*h-e*j)/D,(a*j-c*h)/D,(c*e-a*g)/D,(e*i-f*h)/D,(b*h-a*i)/D,(a*f-b*e)/D];
 o[0]=r[0];o[1]=r[1];o[2]=r[2];o[3]=0;o[4]=r[3];o[5]=r[4];o[6]=r[5];o[7]=0;o[8]=r[6];o[9]=r[7];o[10]=r[8];o[11]=0;for(let k=0;k<3;k++)o[12+k]=-(o[k]*m[12]+o[4+k]*m[13]+o[8+k]*m[14]);o[15]=1;return o};
const mul=(p,q)=>{const o=new Array(16).fill(0);for(let c=0;c<4;c++)for(let r=0;r<4;r++)for(let k=0;k<4;k++)o[c*4+r]+=p[k*4+r]*q[c*4+k];return o};
const ib=[...skin.getInverseBindMatrices().getArray()];const W=[];
const add=(name,par,pos)=>{const pw=(par.w??par.getWorldMatrix()),w=[1,0,0,0,0,1,0,0,0,0,1,0,...pos,1],n=d.createNode(name).setMatrix(mul(inv(pw),w));(par.n??par).addChild(n);skin.addJoint(n);nm.push(name);ib.push(1,0,0,0,0,1,0,0,0,0,1,0,-pos[0],-pos[1],-pos[2],1);return{n,w,i:nm.length-1}};
const sp=J[ix('Spine02')],B={};for(const [s,z] of [['L',-1],['R',1]]){const r=add('Wing_'+s,sp,[.035,.55,.035*z]);const t=add(`Wing_${s}_Top`,r,[-.07,.71,.22*z]);const l=add(`Wing_${s}_Low`,r,[.01,.52,.09*z]);B[z]={r:r.i,t:t.i,l:l.i}}
skin.setInverseBindMatrices(d.createAccessor().setType('MAT4').setArray(new Float32Array(ib)).setBuffer(d.getRoot().listBuffers()[0]));
const S=t=>{t=Math.max(0,Math.min(1,t));return t*t*(3-2*t)};const cnt={};
for(const p of node.getMesh().listPrimitives()){
 let JA=p.getAttribute('JOINTS_0');const P=p.getAttribute('POSITION'),A=P.getArray(),n=P.getCount(),idx=p.getIndices().getArray(),WA=p.getAttribute('WEIGHTS_0');
 const map=new Map(),w=new Int32Array(n);for(let i=0;i<n;i++){const k=[0,1,2].map(j=>Math.round(A[i*3+j]*1e5)).join();if(!map.has(k))map.set(k,map.size);w[i]=map.get(k)}
 const comp=(ok)=>{const f=Int32Array.from({length:map.size},(_,i)=>i),F=x=>{while(f[x]!==x)x=f[x]=f[f[x]];return x};for(let i=0;i<idx.length;i+=3){const t=[idx[i],idx[i+1],idx[i+2]];for(let k=0;k<3;k++){const u=t[k],v=t[(k+1)%3];if(ok(u)&&ok(v))f[F(w[u])]=F(w[v])}}const C=new Map();for(let i=0;i<n;i++){if(!ok(i))continue;const r=F(w[i]);let o=C.get(r);if(!o)C.set(r,o={v:[],lo:[9,9,9],hi:[-9,-9,-9]});o.v.push(i);for(let j=0;j<3;j++){const q=A[i*3+j];o.lo[j]=Math.min(o.lo[j],q);o.hi[j]=Math.max(o.hi[j],q)}}return[...C.values()]};
 const set=(i,s)=>{s=s.filter(x=>x[1]>.002).sort((x,y)=>y[1]-x[1]).slice(0,4);const t=s.reduce((x,y)=>x+y[1],0);while(s.length<4)s.push([0,0]);JA.setElement(i,s.map(x=>x[0]));WA.setElement(i,s.map(x=>x[1]/t))};
 const wing=(i,full)=>{const [x,y,z]=P.getElement(i,[]),q=Math.abs(z),b=B[z<0?-1:1],body=full?0:1-S((q-.03)/.045),up=S((y-(.55+.07*(q-.03))+.012)/.024),o=S((Math.hypot(q-.03,y-.55)-.14)/.16);
  set(i,[[ix('Spine02'),body],[b.t,(1-body)*up*o],[b.r,(1-body)*(up*(1-o)+(1-up)*(1-S((q-.05)/.06)))],[b.l,(1-body)*(1-up)*S((q-.05)/.06)]])};
 const all=comp(()=>true),big=Math.max(...all.map(o=>o.v.length));
 for(const o of all){if(o.v.length===big)continue;const [lx,ly,lz]=o.lo,[hx,hy,hz]=o.hi,side=lz+hz<0?'L_':'R_';let k;
  if(hx<-.02&&ly>.4&&Math.max(-lz,hz)>.2){k='drops';for(const i of o.v)wing(i,true)}
  else{let b=ly>.52?'Head':hy<.26?side+'Calf':hy<.505&&ly<.40?'Pelvis':'Spine01';k=b;for(const i of o.v)set(i,[[ix(b),1]])}cnt[k]=(cnt[k]??0)+1}
 for(const z of [-1,1])for(const o of comp(i=>A[i*3+2]*z>.035&&A[i*3]<.064&&A[i*3+1]>.39)){if(Math.max(...o.hi.map(Math.abs))<.4||o.v.length<500||Math.max(-o.lo[2],o.hi[2])<.4)continue;cnt['wing '+z]=o.v.length;for(const i of o.v)wing(i,false)}
}
// nothing in the head follows an arm or a finger
for(const p of node.getMesh().listPrimitives()){const P=p.getAttribute('POSITION'),JA=p.getAttribute('JOINTS_0'),WA=p.getAttribute('WEIGHTS_0'),h=ix('Head');let c=0;
 for(let i=0;i<P.getCount();i++){if(P.getElement(i,[])[1]<.545)continue;const j=JA.getElement(i,[]),w=WA.getElement(i,[]);let g=0;const o=[];for(let k=0;k<4;k++)if(w[k]>0){if(/^[LR]_(?!Eye)/.test(nm[j[k]]))g+=w[k];else o.push([j[k],w[k]])}if(!g)continue;c++;const e=o.find(x=>x[0]===h);if(e)e[1]+=g;else o.push([h,g]);while(o.length<4)o.push([0,0]);const t=o.reduce((x,y)=>x+y[1],0);JA.setElement(i,o.map(x=>x[0]));WA.setElement(i,o.map(x=>x[1]/t))}cnt['freed from arms']=c}
console.log(cnt);await io.write(out,d);
