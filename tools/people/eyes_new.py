# eyes_new.py name... : each eyeball gets its own patch of the texture and a painted eye; writes ppl/<n>_eyes.json + png for eyeput.mjs
import sys,json,numpy as np; sys.path.insert(0,'/home/claude/render/ppl')
from balls import *
from scipy import ndimage as nd
SEED['p_tam'][1]=(-19,860.5); SEED['p_tilly'][1]=(-27,892)
IRIS={'p_tam':((122,100,70),None),'p_nell2':((84,48,26),None),'p_tilly':((112,142,150),(176,140,80)),'p_hob':((74,48,30),None),'p_ned':((98,58,32),None),'p_corin_mam':((104,76,50),None),'p_dask':((92,60,38),None),'p_wren':((112,68,38),None)}
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def rects(used,k,ar):
    """k biggest empty rectangles of about that shape, apart from each other"""
    out=[]; S=np.pad(np.cumsum(np.cumsum(used.astype(np.int32),0),1),((1,0),(1,0)))
    used=used.copy()
    while len(out)<k:
        S=np.pad(np.cumsum(np.cumsum(used.astype(np.int32),0),1),((1,0),(1,0))); lo,hi=10,400; best=None
        while lo<=hi:
            h=(lo+hi)//2; w=int(h*ar); q=S[h:,w:]-S[:-h,w:]-S[h:,:-w]+S[:-h,:-w]; z=np.argwhere(q==0)
            if len(z): best=(int(z[0][1]),int(z[0][0]),w,h); lo=h+1
            else: hi=h-1
        out.append(best); x,y,w,h=best; used[y:y+h,x:x+w]=True
    return out
for n in sys.argv[1:]:
    f=f'/home/claude/render/newm/{n}.glb'; j,P,I,J,W,U=load(f); T=tex(f,j); P=P.astype(float); I=I.astype(int); H,Wd=T.shape[:2]
    im=Image.new('L',(Wd,H),0); d=ImageDraw.Draw(im); uv=U.astype(float)%1*[Wd,H]
    for t in I: d.polygon([tuple(uv[k]) for k in t],fill=255,outline=255)
    used=nd.binary_dilation(np.asarray(im)>0,iterations=4); used[:3]=used[-3:]=True; used[:,:3]=used[:,-3:]=True
    E=[]
    for s in SEED[n]:
        s=(s[0]/1000,s[1]/1000); F_=faces(P,I,s,38); q=P[np.unique(I[F_])]; S=.00004; z0,z1,y0,y1=q[:,2].min()-.0006,q[:,2].max()+.0006,q[:,1].min()-.0006,q[:,1].max()+.0006
        _,Z=project(P,I,U.astype(float),T,z0,z1,y0,y1,S); vis=[k for k in F_ if (lambda A_: ((A_>-1)&(np.abs(A_-Z)<1e-5)).sum()>12)(project(P,I[[k]],U.astype(float),T,z0,z1,y0,y1,S)[1])]; q=P[np.unique(I[vis])]; z0,z1,y0,y1=q[:,2].min()-.0003,q[:,2].max()+.0003,q[:,1].min()-.0003,q[:,1].max()+.0003; _,Z=project(P,I,U.astype(float),T,z0,z1,y0,y1,S); _,Zb=project(P,I[F_],U.astype(float),T,z0,z1,y0,y1,S); m=(Zb>-1)&(np.abs(Zb-Z)<1e-5); m=nd.binary_closing(m,iterations=3); E.append((F_,z0,z1,y0,y1,S,m))
    ar=np.mean([(e[2]-e[1])/(e[4]-e[3]) for e in E]); R=rects(used,2,ar); J_=[]
    for e,(x,y,w,h) in zip(E,R):
        F_,z0,z1,y0,y1,S,m=e; pad=3; w0,h0=w-2*pad,h-2*pad; sc=min(w0/(z1-z0),h0/(y1-y0)); K=5   # texels a metre; drawn five times over
        cols=np.nonzero(m.any(0))[0]; a,b=z0+cols[0]*S,z0+cols[-1]*S; wv=b-a; zc=(a+b)/2; top=np.array([y1-np.nonzero(m[:,c])[0][0]*S if m[:,c].any() else np.nan for c in range(m.shape[1])]); bot=np.array([y1-np.nonzero(m[:,c])[0][-1]*S if m[:,c].any() else np.nan for c in range(m.shape[1])]); g=~np.isnan(top); zz=z0+np.arange(m.shape[1])*S
        ci=int((zc-z0)/S); hv=np.nanmedian(top[ci-8:ci+9]-bot[ci-8:ci+9]); r=min(max(.2*wv,.54*hv),.24*wv); yb=np.nanmedian(bot[ci-8:ci+9]); cy=yb+min(hv*.5+.10*r,.93*r)
        if n=='p_tilly': r=.00465; zc=np.sign(zc)*.0266; cy=.8934
        gx,gy=np.meshgrid((np.arange(w*K)+.5)/K,(np.arange(h*K)+.5)/K); z=z0+(gx-pad)/sc; Y=y1-(gy-pad)/sc   # texture x runs with z
        tp=np.interp(z,zz[g],nd.gaussian_filter1d(top[g],6)); bt=np.interp(z,zz[g],nd.gaussian_filter1d(bot[g],6)); out=np.sign(zc)
        u=(z-(a+b)/2)/(wv/2)*out       # +1 at the outer corner, -1 by the nose
        C=np.ones(z.shape+(3,))*np.array([214,203,192.]); C=C*(1-.30*ss(np.abs(u),.55,1.05))[...,None]; pink=ss(-u,.72,1.0)[...,None]; C=C*(1-pink*.55)+np.array([176,112,98.])*pink*.55
        rng=np.random.default_rng(5); dy,dz=(Y-cy)/r,(z-zc)/r; D=np.hypot(dy,dz); an=np.arctan2(dy,dz)
        fib=.90+.09*np.sin(an*29+2*np.sin(an*5))+.07*np.sin(an*53+1.3)+.05*np.sin(an*17+D*6); ir,ring=IRIS[n]; col=np.array(ir,float)*(1.12*fib*(1-.66*ss(D,.74,1.0))*(1+.34*np.clip(-dy,0,1)))[...,None]
        if ring: k=(ss(D,.30,.44)*(1-ss(D,.50,.74)))[...,None]*.75; col=col*(1-k)+np.array(ring,float)*fib[...,None]*k
        pu=ss(D,.47,.40)[...,None] if not ring else ss(D,.42,.35)[...,None]; pu=1-np.clip(1-pu,0,1); col=col*(1-pu)+9*pu
        k=(1-ss(D,.95,1.06))[...,None]; C=C*(1-k)+col*k
        lid=1-.52*(1-ss(tp-Y,0,.0013))-.14*(1-ss(Y-bt,0,.0005)); C=C*np.clip(lid,.3,1)[...,None]       # the upper lid's shadow
        # one catchlight, the same side in both eyes (up and to her right as she looks at you), and a faint one opposite
        h1=(1-ss(np.hypot((dy-.34)*1.0,(dz-.34)),.15,.24))[...,None]*.93; C=C*(1-h1)+np.array([248,246,240.])*h1; h2=(1-ss(np.hypot(dy+.42,dz+.36),.05,.26))[...,None]*.20; C=C*(1-h2)+230*h2
        C=C.reshape(h,K,w,K,3).mean((1,3)).clip(0,255).astype('u1'); i=len(J_); Image.fromarray(C).save(f'/home/claude/render/ppl/{n}_eye{i}.png')
        J_.append(dict(faces=[int(v) for v in F_],x=x,y=y,w=w,h=h,z0=z0,y1=y1,sc=sc,pad=pad)); print(n,'RL'[i],'faces',len(F_),'opening %.1f x %.1f mm'%(wv*1000,hv*1000),'iris r %.2f at z %.1f y %.1f'%(r*1000,zc*1000,cy*1000),'patch',(x,y,w,h),'texels across iris %.0f'%(2*r*sc))
    json.dump(J_,open(f'/home/claude/render/ppl/{n}_eyes.json','w'))
