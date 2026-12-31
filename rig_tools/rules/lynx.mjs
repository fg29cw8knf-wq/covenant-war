import {move} from './common.mjs';
const face=k=>/^(Head_2|Head_3|bone_8|bone_9|bone_10|bone_11|bone_12|bone_13|bone_14)$/.test(k);
export const skin=(x,y,z,w)=>move(w,face,'Head_1');
