// node eyeput.mjs in out eyes.json : gives each eyeball's faces their own painted patch of the texture (smooth, wet, never metal)
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';import sharp from 'sharp';import fs from 'fs';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);const [,,a,out,jf]=process.argv;const E=JSON.parse(fs.readFileSync(jf)),d=await io.read(a);const p=d.getRoot().listMeshes()[0].listPrimitives()[0],m=p.getMaterial();
const A=new Map(p.listSemantics().map(s=>[s,{at:p.getAttribute(s),v:[...p.getAttribute(s).getArray()],k:p.getAttribute(s).getElementSize()}]));let N=p.getAttribute('POSITION').getCount();const I=p.getIndices().getArray().slice();
const ct=m.getBaseColorTexture(),[W,H]=ct.getSize();const P=A.get('POSITION').v;
for(const e of E){const q=new Map();for(const f of e.faces)for(let k=0;k<3;k++){const i=I[f*3+k];if(!q.has(i)){for(const [s,o] of A){const v=o.v.slice(i*o.k,i*o.k+o.k);if(s==='TEXCOORD_0'){const cl=(x,a,b)=>Math.max(a,Math.min(b,x));v[0]=(e.x+cl(e.pad+(P[i*3+2]-e.z0)*e.sc,1.5,e.w-1.5))/W;v[1]=(e.y+cl(e.pad+(e.y1-P[i*3+1])*e.sc,1.5,e.h-1.5))/H}o.v.push(...v)}q.set(i,N++)}I[f*3+k]=q.get(i)}}
for(const [s,o] of A){const T=o.at.getArray().constructor;o.at.setArray(s==='TEXCOORD_0'?new Float32Array(o.v):new T(o.v));if(s==='TEXCOORD_0')o.at.setNormalized(false)}p.getIndices().setArray(new Uint32Array(I));
const put=async(t,make,jpg)=>{const s=await Promise.all(E.map(async(e,i)=>({input:await make(e,i),left:e.x,top:e.y})));let x=sharp(Buffer.from(t.getImage())).removeAlpha().composite(s);t.setImage(new Uint8Array(await (jpg?x.jpeg({quality:97,chromaSubsampling:'4:4:4'}):x.png()).toBuffer())).setMimeType(jpg?'image/jpeg':'image/png')};
const flat=(e,c)=>sharp({create:{width:e.w,height:e.h,channels:3,background:c}}).png().toBuffer();
await put(ct,(e,i)=>fs.promises.readFile(jf.replace('_eyes.json',`_eye${i}.png`)),true);const sm=m.getMetallicRoughnessTexture(),nt=m.getNormalTexture();
if(String(sm.getSize())!==String([W,H])||String(nt.getSize())!==String([W,H]))throw Error('maps differ in size '+sm.getSize()+' '+nt.getSize());
await put(sm,e=>flat(e,{r:255,g:72,b:0}),false);await put(nt,e=>flat(e,{r:128,g:128,b:255}),true);await io.write(out,d);console.log('eyes put in',out.split('/').pop());
