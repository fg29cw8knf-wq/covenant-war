# finds each eyeball's faces: flood from a seed over edges that don't crease
import sys,numpy as np; sys.path.insert(0,'/home/claude/render/ppl')
from eyemap import *
SEED={'p_tam':[(18,861),(-21,862)],'p_nell2':[(13,907),(-29,907)],'p_tilly':[(28,894),(-22,895)],'p_hob':[(19,877),(-21,877)],'p_ned':[(31,938.5),(-10,938)],'p_corin_mam':[(21,923.5),(-18,924)],'p_dask':[(19,919),(-18,919)],'p_wren':[(19,917.5),(-20,918)]}
def faces(P,I,seed,ang=32,rad=.02):
    _,w=np.unique(np.round(P,5),axis=0,return_inverse=True); w=w.ravel(); t=P[I]; N=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12); c=t.mean(1)
    near=np.nonzero((np.hypot(c[:,2]-seed[0],c[:,1]-seed[1])<rad)&(c[:,0]>0))[0]
    from collections import defaultdict
    E=defaultdict(list)
    for k in near:
        a=w[I[k]]
        for u,v in ((a[0],a[1]),(a[1],a[2]),(a[2],a[0])): E[(min(u,v),max(u,v))].append(k)
    nb=defaultdict(list)
    for e,l in E.items():
        for a in l:
            for b in l:
                if a!=b: nb[a].append(b)
    # seed: the frontmost face under the point, the eyeball being the hindmost of what faces us there
    best=None
    for k in near:
        q=t[k]; a=q[:,2]; b=q[:,1]; ar=(a[1]-a[0])*(b[2]-b[0])-(a[2]-a[0])*(b[1]-b[0])
        if abs(ar)<1e-12 or N[k,0]<.2: continue
        l1=((seed[0]-a[0])*(b[2]-b[0])-(a[2]-a[0])*(seed[1]-b[0]))/ar; l2=((a[1]-a[0])*(seed[1]-b[0])-(seed[0]-a[0])*(b[1]-b[0]))/ar
        if min(l1,l2,1-l1-l2)<-1e-6: continue
        x=(1-l1-l2)*q[0,0]+l1*q[1,0]+l2*q[2,0]
        if best is None or x>best[0]: best=(x,k)
    if best is None: return []
    S={best[1]}; Q=[best[1]]; ca=np.cos(np.radians(ang))
    while Q:
        k=Q.pop()
        for b in nb[k]:
            if b not in S and N[k]@N[b]>ca and N[b,0]>.35: S.add(b); Q.append(b)
    return sorted(S)
if __name__=='__main__':
    rows=[]
    for n in sys.argv[3:]:
        j,P,I,J,W,U=load(f'/home/claude/render/newm/{n}.glb'); P=P.astype(float); I=I.astype(int); T=tex(f'/home/claude/render/newm/{n}.glb',j); im=[]
        for s in SEED[n]:
            s=(s[0]/1000,s[1]/1000); S=.00003; H=.0135; C,Z=project(P,I,U.astype(float),T,s[0]-H,s[0]+H,s[1]-H*.7,s[1]+H*.7,S); F_=faces(P,I,s,float(sys.argv[2])); _,Zb=project(P,I[F_],U.astype(float),T,s[0]-H,s[0]+H,s[1]-H*.7,s[1]+H*.7,S)
            g=np.gradient(Z); L=np.clip(.55-(g[0]*.5+g[1]*.35)/S,0,1); L[Z<-1]=0; L=np.repeat((L*255).astype('u1')[...,None],3,2); m=(Zb>-1)&(np.abs(Zb-Z)<1e-5); Q=C.copy(); Q[m]=(Q[m]*.4+np.array([0,150,40])).clip(0,255); L[m]=(L[m]*.6+np.array([0,90,0])).clip(0,255)
            b=np.argwhere(m); print(n,s,len(F_),'z',(s[0]-H+b[:,1].min()*S).round(4),(s[0]-H+b[:,1].max()*S).round(4),'y',(s[1]+H*.7-b[:,0].max()*S).round(4),(s[1]+H*.7-b[:,0].min()*S).round(4)) if len(b) else print(n,'none')
            for a in (C,L): im.append(Image.fromarray(a[:,::-1]).resize((480,336),Image.LANCZOS))
        R=Image.new('RGB',(1920,338)); [R.paste(q,(i*480,0)) for i,q in enumerate(im)]; rows.append(R)
    W=Image.new('RGB',(1920,338*len(rows))); [W.paste(r,(0,i*338)) for i,r in enumerate(rows)]; W.save(sys.argv[1],quality=90)
