import {S,mix} from './common.mjs';
export const bones=[['Abdomen','0_Left_Limb_0',[.06,.38,0]]];
export const skin=(x,y,z,w)=>{const a=Math.abs(z),B='0_Left_Limb_0';
 if(x>.3&&a<.125)return{[B]:1};                                                 // face, fangs and feelers with the head
 const e=Math.hypot((x+.225)/.285,(y-.455)/.265,z/.25);let leg=0;for(const k in w)if(!/^(0_Left_Limb_0|Root)$/.test(k))leg+=w[k];
 const inside=e<1.06&&!(y<.43&&a>.11&&x>-.26&&leg>.25)&&!(y<.4&&a>.2);
 if(inside)return mix({[B]:1},{Abdomen:1},S((.09-x)/.08));
 if(w.Root){const o={...w};o[B]=(o[B]??0)+o.Root;delete o.Root;return o}return w};
