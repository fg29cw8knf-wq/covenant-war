import {S} from './common.mjs';
export const box=[-.6,.24,-.05,-.425,.40,.05];
export const paint=(x,y,z,nx,ny,nz,c)=>{if(x>-.425||(x>-.455&&y>.355))return null;const l=.3*c[0]+.59*c[1]+.11*c[2];const k=S((78-l)/30);if(k<=0)return null;const g=.9+.15*Math.sin(y*300+z*120);return[196*g,92*g,178*g,k]};
