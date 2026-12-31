import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);
for(const f of process.argv.slice(2)){const d=await io.read(f);const s=d.getRoot().listSkins()[0];const J=new Set(s.listJoints());const nm=j=>j.getName().replace('tripo::','');let o=[];
const walk=(j,k)=>{const t=j.getWorldTranslation().map(x=>x.toFixed(2)).join(' ');o.push('  '.repeat(0)+nm(j)+'<'+(k||'-')+' ('+t+')');for(const c of j.listChildren())if(J.has(c))walk(c,nm(j))};
for(const j of J){const p=j.getParentNode?.();if(!p||!J.has(p))walk(j,'')}
console.log('\n##',f.split('/').pop(),o.length);console.log(o.join(' | '))}
