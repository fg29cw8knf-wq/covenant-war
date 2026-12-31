import {S} from './common.mjs';
export const box=[-.2,.62,-.32,.17,1,.32];
// one curl of neck wool behind the horn picked up the horn's blue
export const paint=(x,y,z,nx,ny,nz,c)=>{if(x>.165)return null;const k=S((c[2]-c[0]-6)/22);if(k<=0)return null;const l=Math.min(215,.35*c[0]+.35*c[1]+.3*c[2]+18);return[l*1.0,l*.95,l*.91,k*S((.165-x)/.012)]};
