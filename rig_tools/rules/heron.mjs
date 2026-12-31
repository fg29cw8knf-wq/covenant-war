import {S,mix} from './common.mjs';
export const bones=[];for(const [s,z] of [['L',-.052],['R',.05]]){bones.push([`Leg_${s}_Hip`,'bone_79',[-.066,.37,z]],[`Leg_${s}_Knee`,`Leg_${s}_Hip`,[-.066,.283,z]],[`Leg_${s}_Ankle`,`Leg_${s}_Knee`,[-.066,.05,z]])}
const wing={L:['bone_47','bone_48','bone_49'],R:['bone_65','bone_66','bone_67']};
const neck=k=>/^(Head_|Spine_[01]$|bone_4[34]$)/.test(k);
export const skin=(x,y,z,w)=>{const s=z<0?'L':'R',a=Math.abs(z),r=Math.hypot(x+.066,a-.051);
 let b=mix(mix({bone_79:1},{Spine_0:1},S((y-.42)/.09)),{Spine_1:1},S((y-.53)/.08));                         // body, by height
 if(y>.6){const o={};let t=0;for(const k in w)if(neck(k)){o[k]=w[k];t+=w[k]}if(t>.05){for(const k in o)o[k]/=t;b=mix(b,o,S((y-.6)/.05)*(1-S((a-.06)/.05)))}}
 const W=wing[s];b=mix(b,mix(mix({[W[0]]:1},{[W[1]]:1},S((a-.19)/.09)),{[W[2]]:1},S((a-.29)/.09)),S((a-.095)/.085)*S((y-.2)/.05));   // wings, by distance out
 const rad=y<.15?1:S((.04-r)/.014),up=S((.375-y)/.05);const k1=S((.305-y)/.045),k2=S((.085-y)/.04),L={[`Leg_${s}_Hip`]:1-k1,[`Leg_${s}_Knee`]:k1*(1-k2),[`Leg_${s}_Ankle`]:k2};
 return mix(b,L,y<.15?1:rad*up)};
