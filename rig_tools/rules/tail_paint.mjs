import {S} from './common.mjs';
export const box=[-.45,.56,-.03,-.1,1,.03];
// the leading edge of the bolt tail is gold, not black
export const paint=(x,y,z,nx,ny,nz,c)=>{const l=.3*c[0]+.59*c[1]+.11*c[2],gold=c[0]-c[2];if(Math.abs(z)>.028||Math.abs(nz)>.93)return null;const k=S((.026-Math.abs(z))/.012)*Math.max(S((150-l)/70),S((90-gold)/70));if(k<=0)return null;const g=.86+.2*Math.sin(y*310+x*90)*Math.sin(y*133);return[242*g,176*g,70*g,k]};
