import {S} from './common.mjs';
export const box=[-.12,.2,-.42,.14,.45,.42];
// inside of the hands: bark, where Tripo left the picture's grey background
export const paint=(x,y,z,nx,ny,nz,c)=>{if(Math.abs(z)<.2)return null;const mx=Math.max(...c),mn=Math.min(...c),s=(c[0]-c[2]);if(y>.40&&mx>150)return null;const k=S((38-s)/22)*S((mx-40)/30);if(k<=0)return null;const g=.8+.25*Math.sin(y*260+Math.sin(x*140)*2)*Math.sin(z*90+x*60);return[112*g,78*g,52*g,k]};
