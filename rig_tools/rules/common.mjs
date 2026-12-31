export const S=(t)=>{t=Math.min(1,Math.max(0,t));return t*t*(3-2*t)};
export const mix=(a,b,t)=>{const o={};for(const k in a)o[k]=(o[k]??0)+a[k]*(1-t);for(const k in b)o[k]=(o[k]??0)+b[k]*t;return o};
export const move=(w,from,to)=>{const o={};let hit=0;for(const k in w){const n=from(k)?(hit=1,to):k;o[n]=(o[n]??0)+w[k]}return hit?o:w};
export const share=(w,f)=>{let a=0,b=0;for(const k in w){b+=w[k];if(f(k))a+=w[k]}return a/(b||1)};
