"""bugs.py: moves for the many-legged (Mirewidow, eight; Ironhide, six) and for the Stormcaller Heron on its two long ones."""
from engine import *
from hover import kit
class Bug:
    def __init__(q,name,sp):
        q.name=name; q.sp=sp; q.r=r=Rig(f'/home/claude/moves/src/{name}.glb'); q.piv=np.array(sp['piv'],float); q.legs=sp['legs']; q.foot={k:r.pos[v[1]].copy() for k,v in q.legs.items()}; q.hinge={}
        for k,v in q.legs.items(): a=q.foot[k]-r.pos[v[0][0]]; a[1]=0; a/=np.linalg.norm(a); q.hinge[k]=np.cross(a,Y); q.hinge[k]/=np.linalg.norm(q.hinge[k])
        q.bs={}      # each knee keeps the bend it stands with
        for k,(ch,end) in q.legs.items():
            a=r.pos[ch[1]]-r.pos[ch[0]]; b_=r.pos[end]-r.pos[ch[-1]]; s_=np.dot(np.cross(a,b_),q.hinge[k]); q.bs[k]=np.array([-6,12]) if s_>0 else np.array([6,-12])
        lb={b for v in q.legs.values() for b in r.below(v[0][0])}; q.bm=~r.held(lb,.3); v=r.V[q.bm]; q.belly=float(np.percentile(v[(abs(v[:,0]-q.piv[0])<.2)&(abs(v[:,2])<.12)][:,1],1)); q.keys=list(q.legs)
        q.rad={k:q.foot[k]*np.array([1,0,1])-q.piv*np.array([1,0,1]) for k in q.keys}; q.rad={k:v/np.linalg.norm(v) for k,v in q.rad.items()}
    def pose(q,c,*a,**k):
        up=q._pose(c,*a,**k)
        if up is not None: q._pose(c,*a,**k,_up=up)
        return c
    def _pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,head=0,hyaw=0,rear=0,feet={},out=0.,w=1.,at=None,keep=True,banner=6,_up=0.):
        S=q.sp; A=np.asarray; c.R={}; c.M={}; c.log=[]; c.body(S.get('root','Root'),q.piv if at is None else at,(d[0],A(d[1])+_up,d[2]),pitch,yaw,roll)
        if S.get('head'): c.rot(S['head'],Z,np.clip(head,-24,24)); c.rot(S['head'],Y,np.clip(hyaw,-22,22))
        if S.get('rear'): c.rot(S['rear'],Z,-np.clip(rear,-16,16))
        for k,(ch,end) in q.legs.items():
            t=q.foot[k]+np.broadcast_to(A(feet.get(k,(0,0,0)),float),(c.n,3))+q.rad[k]*np.broadcast_to(A(out),(c.n,))[:,None]
            c.leg(ch,end,t,weight=w,hinge=q.hinge[k],stiff=[1.]*len(ch)+[2.5,.35],bias=q.bs[k] if len(ch)==2 else S.get('bias',[-6,10,-6,0])[:len(ch)],flat=S.get('flat',.5),seed=S.get('seed',.12))
        for i,b in enumerate(S.get('banner',[])): c.rot(b,Y,A(banner)*np.sin(2*np.pi*max(1,round(c.dur*.75))*c.t/c.dur+i*.9)); c.rot(b,X,A(banner)*.35*np.sin(2*np.pi*max(1,round(c.dur*1.2))*c.t/c.dur+i))
        if keep and isinstance(_up,float):
            lo=c.verts(q.bm,step=5)[...,1].min(1); need=np.maximum(.004-lo,0)
            if need.max()>.006: g_=np.exp(-.5*(np.arange(-5,6)/2.)**2); g_/=g_.sum(); n5=np.max([np.roll(np.pad(need,5,mode='edge'),i)[5:-5] for i in(-2,-1,0,1,2)],0); return np.convolve(np.pad(n5,5,mode='edge'),g_,'valid')
    def gait(q,c,S_,D,H,cyc=1):
        F={}
        for k in q.keys:
            u=(cyc*c.t/c.dur+q.sp['phase'][k])%1.; st=u<D; v=np.clip((u-D)/(1-D),0,1); F[k]=np.stack([np.where(st,S_/2-S_*u/D,-S_/2+S_*smooth(v)),np.where(st,0,H*np.sin(np.pi*v)),0*u],1)
        return F
    def clips(q):
        S=q.sp; out=[]; h=S.get('heavy',.5); B=q.belly; front=S['front']; C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]; T=1+.3*h; sp_=S.get('spider',False)
        def V(c,*v): return np.stack([np.broadcast_to(x,(c.n,)) for x in v],1)
        def tap(c,k,t0,t1,H=.05,dx=0.): u=np.clip((c.t-t0)/(t1-t0),0,1); return V(c,dx*np.sin(np.pi*u),H*np.sin(np.pi*u),0)
        c=C('idle',4.0,True); b=c.w(2); q.pose(c,(.006*c.w(1,.4),-.006*(1+b),.010*c.w(1)),pitch=.8*c.w(1,.8),roll=1.2*c.w(1,.3),yaw=1.5*c.w(1,1.2),head=2.5*c.w(2,.6),hyaw=5*c.w(1,.2),rear=3+3*c.w(2,.9),feet={front[0]:tap(c,0,1.0,1.4,.05,.03),front[1]:tap(c,0,1.25,1.65,.05,.03)} if sp_ else {})
        for n,d,s_,D,H in (('walk',1.0*T,.15,.58,.055),('run',.5*T,.21,.50,.07)):
            c=C(n,d,True); r_=n=='run'; q.pose(c,(0,(-.02 if r_ else -.008)+.010*c.w(2,.5),.006*c.w(1,.4)),pitch=(-2-2*h if r_ else 0)+1.2*c.w(2,.9),roll=1.8*c.w(1,.3),yaw=2.2*c.w(1,1.1),head=(-6 if r_ else 0)+2*c.w(2,1.2),rear=4*c.w(2,1.4),feet=q.gait(c,s_,D,H),banner=16 if r_ else 9)
        F2=lambda c,a:{k:a for k in front}
        if sp_:
            c=C('attack',1.25); k=c.k; s=.52; u=k((0,0),(.2,.7),(.34,1),(s-.06,1),(s,0)); fx=k((0,0),(.34,.02),(s,.13),(.85,.13),(1.1,0)); q.pose(c,(k((0,0),(.32,-.07),(s,.12),(s+.15,.11),(1.25,0)),k((0,0),(.32,.05),(s,-.05),(s+.2,-.04),(1.25,0)),0),pitch=k((0,0),(.32,17),(s,-10),(s+.15,-8),(1.25,0)),rear=k((0,0),(.32,-8),(s+.05,12),(1.25,0)),feet={front[0]:V(c,fx,.24*u+.04*k((.85,0),(.97,1),(1.1,0)),0),front[1]:V(c,fx,.24*u+.04*k((.88,0),(1.,1),(1.12,0)),0)})
            c=C('web_cast',1.7); k=c.k; q.pose(c,(k((0,0),(.45,.05),(.7,-.03),(1.2,-.02),(1.7,0)),k((0,0),(.45,-.03),(.7,.05),(1.2,.05),(1.7,0)),0),pitch=k((0,0),(.45,-9),(.7,8),(1.2,7),(1.7,0)),rear=k((0,0),(.4,-15),(.62,16),(1.2,14),(1.7,0)),feet={front[0]:V(c,.08*k((.55,0),(.8,1),(1.2,1),(1.5,0)),.13*k((.5,0),(.75,1),(1.2,.9),(1.5,0)),0),front[1]:V(c,.08*k((.6,0),(.85,1),(1.2,1),(1.5,0)),.13*k((.55,0),(.8,1),(1.2,.9),(1.5,0)),0)})
        else:
            c=C('attack',1.3); k=c.k; s=.50; q.pose(c,(k((0,0),(s-.14,-.08),(s,.13),(s+.12,.12),(1.3,0)),k((0,0),(s-.14,-.05),(s,-.02),(s+.1,.0),(1.3,0)),0),pitch=k((0,0),(s-.12,-6),(s,3),(s+.08,9),(s+.35,2),(1.3,0)),head=k((0,0),(s-.1,-20),(s-.02,-16),(s+.07,20),(s+.3,8),(1.3,0)),feet={**F2(c,V(c,.10*k((0,0),(s-.14,0),(s,1),(.95,1),(1.18,0)),.05*k((s-.14,0),(s-.07,1),(s,0))+.04*k((.95,0),(1.06,1),(1.18,0)),0))},banner=k((0,6),(s,24),(1.3,6)))
            c=C('fortress',2.0); k=c.k; o=k((0,0),(.35,1),(1.4,1),(2.0,0)); q.pose(c,(0,-(B-.012)*o,0),pitch=-2*o,roll=1.4*np.sin(2*np.pi*11*c.t)*k((.33,0),(.38,1),(.62,0)),head=-22*o,out=.035*o,banner=5)
        c=C('slam',1.6); k=c.k; s=.86; P_=k((0,0),(.18,-4),(.52,17),(s-.14,18),(s,-5),(s+.1,2),(1.6,0)); rr=np.array([S['back'],q.piv[1],0]); lift=.16*k((.2,0),(.5,1),(s-.12,1.05),(s,0)); q.pose(c,(k((0,0),(.5,-.03),(s,.03),(1.6,0)),k((0,0),(.18,-.04),(.5,.0),(s,-.05),(s+.12,.0),(1.6,0)),0),pitch=P_,at=rr,head=k((0,0),(.5,12),(s,-14),(s+.2,4),(1.6,0)),rear=k((0,0),(.5,-10),(s,12),(1.6,0)),feet={k_:V(c,.03*k((.2,0),(.5,1),(s,0)),lift*(1. if k_ in front else .62),0) for k_ in q.keys if q.foot[k_][0]>S['back']+S.get('up_from',.25)},banner=k((0,6),(s,26),(1.6,6)))
        c=C('hit',.75); k=c.k; q.pose(c,(k((0,0),(.09,-.09),(.3,-.06),(.75,0)),k((0,0),(.1,-.01),(.25,-.05),(.75,0)),k((0,0),(.1,.025),(.75,0))),pitch=k((0,0),(.09,11),(.28,-5),(.75,0)),roll=k((0,0),(.1,7),(.3,-3),(.75,0)),yaw=k((0,0),(.1,-7),(.75,0)),head=k((0,0),(.08,20),(.28,-12),(.75,0)),rear=k((0,0),(.12,14),(.4,-6),(.75,0)),feet={k_:V(c,-.07*k((.02+.03*i,0),(.18+.03*i,1),(.4,1),(.62,0)),.035*k((.02+.03*i,0),(.1+.03*i,1),(.18+.03*i,0))+.03*k((.4,0),(.51,1),(.62,0)),0) for i,k_ in enumerate(q.keys) if i%2==0},banner=k((0,6),(.12,26),(.75,6)))
        c=C('guard',2.4,True); b=c.w(1)
        if sp_: q.pose(c,(-.03,.0-.008*b,0),pitch=8+.8*b,rear=8,feet={front[0]:V(c,.05,.17+.015*c.w(1,.4),0),front[1]:V(c,.05,.17+.015*c.w(1,1.2),0)},out=.015)
        else: q.pose(c,(-.02,-(B-.03)*.62-.005*b,0),pitch=-3+.4*b,head=-17+b,out=.03,banner=4)
        c=C('defeat',2.3); k=c.k; f1=k((0,0),(.5,0),(1.0,1)); q.pose(c,(k((0,0),(.12,-.07),(.5,.01),(1.0,.03)),k((0,0),(.15,-.02),(.42,.01),(.72,-(B-.012)*.55),(.8,-(B-.012)*.5),(1.08,-(B-.012)),(1.17,-(B-.012)*.94),(1.27,-(B-.012))),k((0,0),(.5,.02),(1.1,.03))),pitch=k((0,0),(.12,9),(.45,-4),(.74,-9),(1.08,-2),(1.4,-3)),roll=k((0,0),(.2,-6),(.5,6),(.8,-7),(1.1,S.get('fallr',7)),(1.3,S.get('fallr',7)-2)),yaw=k((0,0),(.5,-6),(1.1,8)),head=k((0,0),(.1,20),(.5,-8),(1.1,-14),(1.5,-23)),rear=k((0,0),(.12,-14),(1.1,10),(1.3,14)),feet={k_:-q.rad[k_]*(f1*(.09 if sp_ else .02))[:,None] if sp_ else q.rad[k_]*(f1*.05)[:,None] for k_ in q.keys},banner=k((0,6),(.3,18),(1.2,10),(1.8,.5),(2.3,0)))
        c=C('victory',2.4); k=c.k; o=k((0,0),(.35,1),(1.8,1),(2.4,0)); bt=np.abs(np.sin(2*np.pi*(c.t-.2)/.92))*o; al=np.sin(2*np.pi*(c.t-.2)/.92)*o; q.pose(c,(0,.03*bt,0),pitch=(10 if sp_ else 7)*o,at=np.array([S['back'],q.piv[1],0]),yaw=7*al,head=20*o,rear=-12*o+5*al,feet={front[0]:V(c,.05*o,(.16+.05*al)*o,0),front[1]:V(c,.05*o,(.16-.05*al)*o,0)},banner=6+16*o)
        c=C('spawn',1.9); k=c.k; g=k((0,1),(.3,1),(.95,0)); o=k((.6,0),(1.0,1),(1.4,.4),(1.9,0)); q.pose(c,(0,-(B-.012)*g+.03*o,0),pitch=-3*g+6*o,head=-22*g+18*o,rear=12*g-8*o,feet={k_:-q.rad[k_]*(.10*g)[:,None]+V(c,0,.05*k((.35+.04*i,0),(.55+.04*i,1),(.78+.04*i,0)),0) for i,k_ in enumerate(q.keys)},banner=k((0,1),(.7,4),(1.1,20),(1.9,6)))
        c=C('rest',4.4,True); b=c.w(1); q.pose(c,(0,-(B-.014)+.004*(1+b),0),pitch=-1+.5*b,roll=1.5,head=-14+1.5*c.w(1,.5),rear=8+2*c.w(1,.8),out=.02 if not sp_ else -.03,banner=3)
        c=C('roar',2.0); k=c.k; g=k((0,0),(.38,1),(.62,0)); o=k((.45,0),(.75,1),(1.4,1),(2.0,0)); tr=np.sin(2*np.pi*14*c.t)*o; q.pose(c,(-.03*g+.03*o,-.05*g+.02*o,0),pitch=-6*g+9*o+.5*tr,head=-18*g+20*o+.6*tr,rear=10*g-12*o+1.5*tr,feet={k_:V(c,.03*o,(.13+.02*np.sin(2*np.pi*3*c.t+i*3.1))*o,0) for i,k_ in enumerate(front)},banner=6+14*o)
        c=C('alert',1.6); k=c.k; o=k((0,0),(.18,1),(1.2,1),(1.6,0)); y=k((0,0),(.4,0),(.55,1),(.85,1),(1.0,-1),(1.25,-1),(1.6,0)); q.pose(c,(0,.03*o,0),pitch=4*o,yaw=7*y,head=8*o,hyaw=18*y,rear=-8*o)
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.6); k=c.k; g=k((0,0),(.36,1),(1.12,1),(1.6,0)); q.pose(c,(0,0,0),yaw=(14 if sp_ else 7)*sd*g,hyaw=20*sd*g,roll=-2*sd*g,rear=4*g)
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.8+.1*h); k=c.k; jz=-sd*.20*k((0,0),(.1,-.05),(.34,1),(.5,1),(c.dur,0)); air=k((0,0),(.1,-.5),(.22,1),(.34,0),(.42,-.5),(.56,0)); q.pose(c,(0,.05*air,jz),roll=-sd*8*k((0,0),(.1,-.5),(.24,1),(.4,-.5),(c.dur,0)),rear=6*air,feet={k_:V(c,0,.05*np.maximum(air,0),jz) for k_ in q.keys},banner=14)
        c=C('pounce',1.25); k=c.k; g=k((0,0),(.27,-1),(.38,0),(.62,1),(.86,0),(.96,-.8),(1.25,0)); hh=.20-.09*h; dy=np.where(g<0,g*.09,g*hh); up=np.maximum(g,0); q.pose(c,(k((0,0),(.27,-.05),(.4,.03),(.88,.05),(1.25,0)),dy,0),pitch=k((0,0),(.27,-5),(.45,14),(.62,4),(.84,-12),(.98,3),(1.25,0)),head=k((0,0),(.27,-14),(.6,16),(.9,-12),(1.25,0)),rear=k((0,0),(.27,8),(.5,-12),(.9,12),(1.25,0)),feet={k_:V(c,(.10 if k_ in front else 0)*k((.36,0),(.6,1),(.95,1),(1.15,0)),up*hh+(.10 if k_ in front else .03)*k((.36,0),(.58,1),(.86,0)),0)-q.rad[k_]*(.05*up)[:,None] for k_ in q.keys},banner=16)
        c=C('bow',1.7); k=c.k; g=k((0,0),(.5,1),(1.1,1),(1.7,0)); q.pose(c,(-.02*g,-.05*g,0),pitch=-10*g,head=-20*g,rear=-8*g)
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
B_=lambda *n:[f'bone_{i}' for i in n]
BUGS={
 'mirewidow':dict(spider=True,heavy=0.,piv=(.10,.37,0),rear=['Abdomen'],front=('L1','R1'),back=-.10,up_from=.18,bias=[-4,8,-6,0],flat=.35,
   legs={'L1':(B_(2,3,4),'bone_5'),'L2':([f'0_Left_Limb_{i}' for i in(1,2,3,4)],'0_Left_Limb_5'),'L3':(B_(11,12,13),'bone_14'),'L4':(B_(15,16,17,18),'bone_19'),'R1':(B_(20,21,22),'bone_23'),'R2':(B_(24,25,26,27),'bone_28'),'R3':(B_(29,30,31),'bone_32'),'R4':(['Spine_0']+B_(34,35,36),'bone_37')},
   phase={'L1':0,'L2':.5,'L3':.06,'L4':.56,'R1':.5,'R2':0,'R3':.56,'R4':.06}),
 'ironhide':dict(heavy=1.,piv=(-.05,.38,0),head=['bone_18'],front=('L1','R1'),back=-.28,up_from=.30,banner=['bone_31','bone_40'],flat=1.,seed=.5,
   legs={'L1':(B_(15,16),'bone_17'),'L2':(B_(9,10),'bone_11'),'L3':(B_(12,13),'bone_14'),'R1':(B_(19,20),'bone_21'),'R2':(B_(2,3),'bone_4'),'R3':(['0_Left_Limb_1','0_Left_Limb_2'],'0_Left_Limb_3')},
   phase={'L1':0,'L2':.5,'L3':.04,'R1':.5,'R2':0,'R3':.54}),
}
# ---- the heron
class Heron:
    def __init__(q): q.name='stormcaller'; q.r=r=Rig('/home/claude/moves/src/stormcaller.glb'); q.foot={s:r.pos[f'Leg_{s}_Ankle'].copy() for s in 'LR'}; q.piv=np.array([-.05,.42,0]); q.L=.32
    def pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,low=0,high=0,nyaw=0,hyaw=0,hroll=0,up=0,fwd=0,tip=0,feet={},paw={},w=1.,at=None,flick=1.):
        A=np.asarray; c.R={}; c.M={}; c.log=[]; r=q.r; c.body('Root',q.piv if at is None else at,(d[0],A(d[1])-.018,d[2]),pitch,yaw,roll)
        for b in ('Head_0','Head_1'): c.rot(b,Z,A(low)/2); c.rot(b,Y,A(nyaw)/2)
        for b in ('Head_2','Head_3'): c.rot(b,Z,A(high)/2); c.rot(b,Y,A(hyaw)/2); c.rot(b,X,A(hroll)/2)
        for sg,b in ((1,(47,48,49)),(-1,(65,66,67))):
            for x,k in zip(b,(.5,.3,.2)): c.rot(f'bone_{x}',X,sg*A(up)*k); c.rot(f'bone_{x}',Y,-sg*A(fwd)*k)
            c.rot(f'bone_{b[2]}',X,sg*A(tip)*.6); c.rot(f'bone_{b[1]}',X,sg*A(tip)*.4)
        for s in 'LR':
            p=np.broadcast_to(A(paw.get(s,0.),float),(c.n,)); pv=np.where(p[:,None]<0,np.array([.09,-.05,0]),np.array([-.02,-.05,0])); t=q.foot[s]+np.broadcast_to(A(feet.get(s,(0,0,0)),float),(c.n,3))+pv-qrot(qaa(Z,p),pv); c.leg([f'Leg_{s}_Hip',f'Leg_{s}_Knee'],f'Leg_{s}_Ankle',t,pitch=p,weight=w,bias=[-16,30],seed=1.)     # a bird's knee bends backwards
        return c
    def clips(q):
        out=[]; L=q.L; C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]; r0=-38   # the wings hang half folded at rest
        def V(c,*v): return np.stack([np.broadcast_to(x,(c.n,)) for x in v],1)
        F0=dict(up=-34,fwd=-26,tip=-14); W=lambda up=0,fwd=0,tip=0:dict(up=-34+np.asarray(up),fwd=-26+np.asarray(fwd),tip=-14+np.asarray(tip))
        c=C('idle',4.0,True); b=c.w(2); q.pose(c,(.004*c.w(1),-.006*(1+b),.012*c.w(1,.3)),pitch=.8*c.w(1,.8),roll=1.2*c.w(1,.3),low=3*c.w(1,.2)+1.5*b,high=-3*c.w(1,.5)-1*c.w(2,.5),nyaw=7*c.w(1,.6),hyaw=9*c.w(1,1.1)+4*c.w(3,.2),hroll=3*c.w(1,.9),**W(2.5*c.w(2,.5),1.5*c.w(1),2*c.w(2,.1)))
        def gait(c,S_,D,H,curl):
            F,P={},{}
            for s,p in zip('LR',(0,.5)): u=(c.t/c.dur+p)%1.; st=u<D; v=np.clip((u-D)/(1-D),0,1); F[s]=V(c,np.where(st,S_/2-S_*u/D,-S_/2+S_*smooth(v)),np.where(st,0,H*np.sin(np.pi*v**.8)),0); P[s]=np.where(st,-smooth((u/D-.75)/.25)*26,-26*(1-smooth(v/.4))-curl*np.sin(np.pi*v)*(1-v*.4))
            return F,P
        c=C('walk',1.25,True); F,P=gait(c,.20,.62,.09,46); j=c.w(2,-.4); q.pose(c,(.004*j,-.012+.006*c.w(2,.5),.008*c.w(1,.2)),yaw=2.5*c.w(1,1.5),roll=-2*c.w(1,.2),low=-7*j,high=9*j,feet=F,paw=P,**W(2*c.w(2,.9),0,2*c.w(2,.4)))
        c=C('run',.6,True); F,P=gait(c,.27,.42,.13,60); q.pose(c,(0,-.03+.016*c.w(2,-.8),0),pitch=-12+2*c.w(2,.3),yaw=3*c.w(1,1.5),low=-14+4*c.w(2,.6),high=22-4*c.w(2,.9),feet=F,paw=P,up=6+16*c.w(1,.5),fwd=-30,tip=12*c.w(1,-.5))
        def spear(n):
            c=C(n,1.15); k=c.k; s=.46; q.pose(c,(k((0,0),(s-.13,-.05),(s,.09),(s+.12,.08),(1.15,0)),k((0,0),(s-.13,-.02),(s,-.07),(s+.15,-.06),(1.15,0)),0),pitch=k((0,0),(s-.13,8),(s,-27),(s+.14,-24),(1.15,0)),low=k((0,0),(s-.13,36),(s,-42),(s+.12,-38),(1.15,0)),high=k((0,0),(s-.13,-38),(s,48),(s+.12,44),(1.15,0)),hroll=k((0,0),(s+.04,0),(s+.1,9),(s+.17,-8),(s+.3,0)),up=k((0,-34),(s-.1,6),(s,34),(s+.2,20),(1.15,-34)),fwd=k((0,-26),(s,-40),(1.15,-26)),tip=k((0,-14),(s,14),(1.15,-14)),feet={'R':V(c,.13*k((s-.16,0),(s,1),(.8,1),(1.05,0)),.05*k((s-.16,0),(s-.08,1),(s,0))+.05*k((.8,0),(.92,1),(1.05,0)),0)},paw={'L':k((0,0),(s-.08,0),(s,-20),(.8,-14),(1.0,0))})
        spear('attack')
        c=C('lightning',2.0); k=c.k; o=k((0,0),(.6,1),(.95,1),(1.12,0)); f=k((.95,0),(1.12,1),(1.45,.8),(2.0,0)); tr=np.sin(2*np.pi*14*c.t)*k((.35,0),(.6,1),(.95,1),(1.0,0)); base=1-np.clip(o+f,0,1); q.pose(c,(-.03*o+.05*f,.015*o-.05*f,0),pitch=8*o-14*f,low=14*o-16*f,high=16*o+4*f+tr,up=-34*base+62*o-22*f+1.5*tr,fwd=-26*base-18*o+58*f,tip=-14*base+22*o-16*f+2*tr,feet={'R':V(c,.10*k((.92,0),(1.1,1),(1.5,1),(1.8,0)),.05*k((.92,0),(1.0,1),(1.1,0))+.05*k((1.5,0),(1.65,1),(1.8,0)),0)})
        c=C('hit',.75); k=c.k; q.pose(c,(k((0,0),(.09,-.07),(.3,-.04),(.75,0)),k((0,0),(.1,-.01),(.28,-.05),(.75,0)),0),pitch=k((0,0),(.09,13),(.3,-6),(.75,0)),yaw=k((0,0),(.1,-9),(.75,0)),roll=k((0,0),(.1,6),(.35,-2),(.75,0)),low=k((0,0),(.09,26),(.3,-14),(.75,0)),high=k((0,0),(.08,20),(.28,-16),(.75,0)),nyaw=k((0,0),(.1,-20),(.75,0)),up=k((0,-34),(.11,32),(.35,-6),(.75,-34)),fwd=k((0,-26),(.11,-4),(.75,-26)),tip=k((0,-14),(.12,20),(.4,-20),(.75,-14)),feet={'R':V(c,-.11*k((.03,0),(.18,1),(.42,1),(.64,0)),.05*k((.03,0),(.1,1),(.18,0))+.04*k((.42,0),(.53,1),(.64,0)),0)})
        c=C('guard',2.4,True); b=c.w(1); q.pose(c,(-.02,-.05-.006*b,0),pitch=-4+.6*b,low=22+1.5*b,high=-26-1.5*c.w(1,.5),up=-6+2*b,fwd=50+2*c.w(1,.6),tip=-22+2*c.w(1,.2),feet={'L':V(c,.04,0,-.015),'R':V(c,-.05,0,.015)})
        c=C('defeat',2.4); k=c.k; q.pose(c,(k((0,0),(.12,-.05),(.6,.0),(1.2,.02)),k((0,0),(.15,-.01),(.45,-.03),(.75,-.10),(.85,-.09),(1.2,-.155),(1.3,-.147),(1.4,-.155)),k((0,0),(.5,.02),(1.2,.01))),pitch=k((0,0),(.12,12),(.5,-8),(.8,4),(1.2,-34),(1.5,-38)),roll=k((0,0),(.2,-7),(.5,8),(.85,-6),(1.3,9)),yaw=k((0,0),(.6,-8),(1.3,6)),low=k((0,0),(.12,28),(.5,-12),(.85,16),(1.25,-66),(1.4,-60),(1.7,-66)),high=k((0,0),(.1,20),(.5,-14),(.9,10),(1.25,-20),(1.7,-14)),nyaw=k((0,0),(.15,-18),(.6,14),(1.4,26)),up=k((0,-34),(.12,34),(.4,2),(.6,26),(.95,-4),(1.3,-30),(1.7,-34)),fwd=k((0,-26),(.12,-4),(1.3,-8),(1.8,-14)),tip=k((0,-14),(.15,16),(.45,-18),(.65,14),(1.3,-10),(1.8,-16)),feet={'L':V(c,.10*k((.6,0),(1.15,1)),0,-.03*k((.6,0),(1.1,1))),'R':V(c,-.03*k((.6,0),(1.15,1)),0,.03*k((.6,0),(1.1,1)))},paw={'R':-34*k((.6,0),(1.1,1)),'L':0}); c.floor('Root',smooth((c.t-.7)/.35))
        c=C('victory',2.5); k=c.k; o=k((0,0),(.4,1),(1.9,1),(2.5,0)); fl=np.sin(2*np.pi*(c.t-.3)/.42)*k((.3,0),(.5,1),(1.6,1),(1.9,0)); hop=.05*np.maximum(0,-fl)*o; q.pose(c,(0,.012*o+hop,0),pitch=9*o,low=8*o,high=k((0,0),(.5,-6),(.95,34),(1.8,32),(2.5,0)),hroll=6*np.sin(2*np.pi*c.t/.8)*o,up=-34+60*o+26*fl,fwd=-26+6*o,tip=-14+22*o+16*np.sin(2*np.pi*(c.t-.3)/.42-1)*o,feet={s:V(c,0,hop,0) for s in 'LR'},paw={s:-26*np.clip(hop/.05,0,1) for s in 'LR'})
        c=C('spawn',1.9); k=c.k; g=k((0,1),(.32,1),(.95,0)); o=k((.5,0),(1.0,1),(1.35,.7),(1.9,0)); q.pose(c,(0,-.15*g+.01*o,0),pitch=-6*g+6*o,low=30*g+6*o,high=-62*g+14*o,up=-34-16*g+74*o,fwd=-26+66*g-6*o,tip=-14-12*g+26*o,feet={'L':V(c,.03*g,0,0),'R':V(c,-.03*g,0,0)})
        c=C('rest',4.4,True); b=c.w(1); q.pose(c,(0,-.010+.004*b,-.045),roll=0,pitch=1+.4*b,low=34+1.5*b,high=-52-1.5*c.w(1,.4),hroll=4,hyaw=8,feet={'R':V(c,.045,.15+.004*b,-.035)},paw={'R':-64},up=-44+1.5*b,fwd=-34,tip=-20)
        c=C('roar',2.0); k=c.k; g=k((0,0),(.38,1),(.62,0)); o=k((.45,0),(.75,1),(1.4,1),(2.0,0)); tr=np.sin(2*np.pi*13*c.t)*o; q.pose(c,(-.03*g+.03*o,-.05*g,0),pitch=-6*g+3*o,low=22*g-14*o,high=-24*g+36*o+tr,up=-34-6*g+62*o+1.5*tr,fwd=-26+12*g,tip=-14+18*o+2*tr)
        c=C('alert',1.6); k=c.k; o=k((0,0),(.16,1),(1.2,1),(1.6,0)); y=k((0,0),(.36,0),(.46,1),(.8,1),(.92,-1),(1.2,-1),(1.6,0)); q.pose(c,(0,.012*o,0),low=10*o,high=-8*o,nyaw=16*y,hyaw=26*y,hroll=8*y,**W(8*o,0,6*o))
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.6); k=c.k; g=k((0,0),(.28,1),(1.12,1),(1.5,0)); q.pose(c,(0,0,-.008*sd*g),yaw=3*sd*g,nyaw=24*sd*g,hyaw=30*sd*k((0,0),(.2,1.08),(.3,1),(1.1,1),(1.35,0)),hroll=-9*sd*g,**W())
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.85); k=c.k; jz=-sd*.20*k((0,0),(.12,-.06),(.38,1),(.54,1),(.85,0)); air=k((0,0),(.1,-.5),(.25,1),(.38,0),(.46,-.5),(.6,0)); q.pose(c,(0,.07*air,jz),roll=-sd*12*k((0,0),(.12,-.5),(.27,1),(.45,-.3),(.85,0)),low=10*k((0,0),(.3,1),(.85,0)),high=-10*k((0,0),(.3,1),(.85,0)),up=-34+70*k((0,0),(.2,1),(.4,.25),(.85,0)),fwd=-26,tip=-14+24*k((0,0),(.25,1),(.45,-.4),(.85,0)),feet={s:V(c,0,.07*np.maximum(air,0),jz) for s in 'LR'},paw={s:-34*np.maximum(air,0) for s in 'LR'})
        def air_(c,h): return dict(feet={'L':V(c,-.16,h+.06,0),'R':V(c,-.14,h+.05,0)},paw={'L':-74,'R':-70})
        c=C('fly',.95,True); h=.22+.03*np.cos(2*np.pi*c.t/c.dur+2.6); q.pose(c,(0,h,0),pitch=-20+2*c.w(1,1.),low=-14+3*c.w(1,1.6),high=26-3*c.w(1,1.8),up=6+40*np.cos(2*np.pi*c.t/c.dur),fwd=8*c.w(1),tip=24*np.cos(2*np.pi*c.t/c.dur-1.2),**air_(c,h))
        c=C('pounce',1.25); k=c.k; g=k((0,0),(.27,-1),(.38,0),(.62,1),(.86,0),(.97,-.8),(1.25,0)); dy=np.where(g<0,g*.09,g*.17); up=np.maximum(g,0)*.17; q.pose(c,(k((0,0),(.27,-.04),(.42,.02),(.88,.04),(1.25,0)),dy,0),pitch=k((0,0),(.27,-4),(.48,10),(.7,-6),(.86,-24),(1.0,-14),(1.25,0)),low=k((0,0),(.27,26),(.6,14),(.86,-36),(1.0,-28),(1.25,0)),high=k((0,0),(.27,-30),(.6,-14),(.86,40),(1.0,32),(1.25,0)),up=k((0,-34),(.27,40),(.46,-30),(.64,42),(.86,6),(1.25,-34)),fwd=k((0,-26),(.6,0),(1.25,-26)),tip=k((0,-14),(.3,16),(.5,-26),(.7,20),(.9,-12),(1.25,-14)),feet={'L':V(c,.12*k((.4,0),(.66,-.3),(.86,1),(1.0,1),(1.2,0)),up+.06*k((.4,0),(.6,1),(.86,0)),0),'R':V(c,.09*k((.4,0),(.66,-.4),(.86,1),(1.0,1),(1.2,0)),up+.05*k((.4,0),(.6,1),(.86,0)),0)},paw={s:-46*k((.36,0),(.5,1),(.82,0)) for s in 'LR'})
        c=C('bow',1.8); k=c.k; g=k((0,0),(.5,1),(1.15,1),(1.8,0)); q.pose(c,(-.01*g,-.02*g,0),pitch=-16*g,low=-26*g,high=-20*g,up=-34+50*g,fwd=-26-10*g,tip=-14+16*g)
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or list(BUGS)+['stormcaller']:
        t=time.time(); q=Heron() if n=='stormcaller' else Bug(n,BUGS[n]); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
