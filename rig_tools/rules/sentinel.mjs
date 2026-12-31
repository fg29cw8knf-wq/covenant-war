import {S} from './common.mjs';
// cloak and skirt points that Tripo tied to an arm go to the hips and the leg beside them
const seg=(p,a,b)=>{const d=b.map((v,i)=>v-a[i]),l=d.reduce((s,v)=>s+v*v,0);let t=d.reduce((s,v,i)=>s+v*(p[i]-a[i]),0)/l;t=Math.min(1,Math.max(0,t));return Math.hypot(...a.map((v,i)=>v+d[i]*t-p[i]))};
const L=[[0,.71,-.15],[.01,.62,-.21],[.07,.53,-.27],[.09,.47,-.285],[.105,.455,-.28]],R=[[0,.71,.02],[.01,.62,.09],[.09,.56,.15],[.11,.52,.15]];
const near=(p,A)=>Math.min(...A.slice(1).map((b,i)=>seg(p,A[i],b)));
export const skin=(x,y,z,w)=>{if(y>.66)return w;const o={};let cut=0;for(const k in w){const s=k[0],arm=/^[LR]_(Clav|Upper|Fore|Hand|Elbow|Pinky|Ring|Mid|Index|Thumb)/.test(k);const staff=s==='R'&&Math.abs(z-.15)<.075&&Math.abs(x-.09)<.07;
  const lim=s==='L'?.052:.05;const f=arm&&!staff?S((near([x,y,z],s==='L'?L:R)-lim)/.018):0;if(f>0)cut+=w[k]*f;if(w[k]*(1-f)>1e-4)o[k]=w[k]*(1-f)}
 if(cut<1e-3)return w;const leg=z<-.06?'L_Thigh':'R_Thigh',t=S((.50-y)/.3)*.55;o.Pelvis=(o.Pelvis??0)+cut*(1-t);o[leg]=(o[leg]??0)+cut*t;return o};
