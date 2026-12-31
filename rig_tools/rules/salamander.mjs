import {S,mix,move,share} from './common.mjs';
const limb=k=>/Limb/.test(k)||/^bone_(15|18|20|25|26|33|35|36|37|42|43|44)$/.test(k)||k==='Spine_1';
const front=k=>/^(Head_|bone_(7|8|9|10|11|12|28|45|46|47|48|49|50|53|54|55|56|58|59|60|61)$)/.test(k);
// the front of the body is one piece on Spine_0, and the whole head another on Head_0, easing into each other behind the eyes
export const skin=(x,y,z,w)=>{if(x<.02)return w;const l=share(w,limb);let o=move(w,front,'Spine_0');if(l>.5&&!(x>.36&&Math.abs(z)<.17))return o;const t=S((x-.25)/.11);return t>0?mix(o,{Head_0:1},t*(1-(x>.36&&Math.abs(z)<.17?0:l))):o};
