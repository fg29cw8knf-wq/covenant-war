import {S,mix} from './common.mjs';
export const bones=[['Leg_L','Root',[.04,.10,-.11]],['Leg_R','Root',[.04,.10,.11]],['Wing_L','Head_0',[.0,.40,-.19]],['Wing_R','Head_0',[.0,.40,.19]],['Hair_Back','Head_1',[-.05,.64,0]],['Curl_L','Head_1',[-.05,.78,-.13]],['Curl_R','Head_1',[-.05,.78,.13]]];
export const skin=(x,y,z)=>{const s=z<0?'L':'R',a=Math.abs(z);let b={Head_0:1};
 b=mix(b,{[`Wing_${s}`]:1},S((a-.17)/.13)*S((y-.12)/.08)*(1-S((y-.38)/.06)));
 let h={Head_1:1};h=mix(h,{Hair_Back:1},.85*S((-.06-x)/.2)*(1-.6*S((y-.78)/.08)));h=mix(h,{[`Curl_${s}`]:1},S((y-.80)/.1)*S((a-.03)/.05));
 b=mix(b,h,S((y-.40+.05*S((x-.05)/.1))/.065));const ft=S((x-.005)/.03)*(1-S((y-.062)/.03))*(1-S((Math.abs(a-.085)-.075)/.02));return mix(b,{[`Leg_${s}`]:1},ft)};
