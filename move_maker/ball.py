"""ball.py: moves for round little creatures on two short feet: Pebblit, and Somnowl the sleepy owl."""
from engine import *
class Ball:
    def __init__(q,name,sp):
        q.name=name; q.sp=sp; q.r=Rig(f'/home/claude/moves/src/{name}.glb'); q.foot={s:q.r.pos[sp['foot'][s][-1]].copy() for s in 'LR'}; q.piv=np.array(sp['piv'],float); q.fm=q.r.held([b for s in 'LR' for b in q.r.below(sp['foot'][s][0])],.3)
        q.toe=sp.get('toe',.10)
    def pose(q,c,*a,**k):
        up=q._pose(c,*a,**k)
        if up is not None: q._pose(c,*a,**k,_up=up)
        return c
    def _pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,head=0,hyaw=0,hroll=0,L=(0,0,0),R=(0,0,0),feet={},paw={},at=None,keep=True,free=0.,_up=0.):
        S=q.sp; A=np.asarray; c.R={}; c.M={}; c.log=[]; d=(d[0],A(d[1])+_up,d[2]); c.body('Root',q.piv if at is None else at,d,pitch,yaw,roll)
        if S.get('head'): c.rot(S['head'],Z,np.clip(head,-22,22)); c.rot(S['head'],Y,np.clip(hyaw,-26,26)); c.rot(S['head'],X,np.clip(hroll,-20,20))
        for s,(up,fw,cu) in (('L',L),('R',R)):
            g=1 if s=='L' else -1; b=S['arm'][s]; mx=S.get('armmax',180); c.rot(b[0],X,g*np.clip(up,-mx,mx)); c.rot(b[0],Y,-g*np.clip(fw,-mx,mx))
            for x in b[1:]: c.rot(x,X,g*A(cu))
        for s in 'LR':
            ch=S['foot'][s]; p=np.broadcast_to(A(paw.get(s,0.),float),(c.n,)); pv=np.where(p[:,None]<0,np.array([q.toe,-q.foot[s][1],0]),np.array([-q.toe*.6,-q.foot[s][1],0])); t=q.foot[s]+np.broadcast_to(A(feet.get(s,(0,0,0)),float),(c.n,3))+pv-qrot(qaa(Z,p),pv)
            if len(ch)>1: c.stub(ch[:-1],ch[-1],t,paws=S.get('paws',{}).get(s),pitch=p,weight=1-A(free))
            else:
                c.fk(); b=ch[0]; pr=q.r.par[b]; w=np.broadcast_to(1-A(free),(c.n,)); c.move(b,qrot(qinv(c.Wq[pr]),(t-c.P[b])*w[:,None])); c.R[b]=qslerp0(qmul(qinv(c.Wq[pr]),qaa(Z,p)),w)
        if S.get('extra'): S['extra'](q,c)
        if keep and isinstance(_up,float):
            lo=c.verts(~q.fm,step=6)[...,1].min(1); need=np.maximum(.004-lo,0)
            if need.max()>.006: g_=np.exp(-.5*(np.arange(-5,6)/2.)**2); g_/=g_.sum(); n5=np.max([np.roll(np.pad(need,5,mode='edge'),i)[5:-5] for i in(-2,-1,0,1,2)],0); return np.convolve(np.pad(n5,5,mode='edge'),g_,'valid')
        for ch,k in S.get('soft',[]): c.soft(ch,*k)
    def clips(q):
        S=q.sp; out=[]; H=S.get('hop',.12); owl=S.get('owl',False); B=S.get('bell',.06)     # B: how far the body can sink
        C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]; V=lambda c,*v:np.stack([np.broadcast_to(x,(c.n,)) for x in v],1); a0=S.get('up',0)
        slow=1.25 if owl else 1.
        c=C('idle',4.0,True); b=c.w(2); 
        if owl: nod=np.maximum(0,np.sin(2*np.pi*c.t/4.-1.2))**3; q.pose(c,(0,-.010*(1+b)/2-.012*nod,c.w(1,0,.008)),pitch=-3*nod+.5*b,roll=1.6*c.w(1,.2),head=-13*nod+1.5*c.w(2,.8),hroll=5*c.w(1,.9),hyaw=5*c.w(1,.1),L=(3+3*c.w(2,.6),0,0),R=(3+3*c.w(2,.6),0,0))
        else: q.pose(c,(0,-.010-.010*b,c.w(1,0,.010)),pitch=1.2*c.w(2,.6),roll=3*c.w(1,.2),yaw=5*c.w(1,.7),L=(6*c.w(2,.4),5*c.w(1,.3),0),R=(6*c.w(2,.7),5*c.w(1,.9),0))
        for n,d,S_,HH,cyc in (('walk',.95*slow,.13,.05,.0),('run',.5*slow,.20,.07,.5)):
            c=C(n,d,True); F,P={},{}; run=n=='run'; D=.55 if not run else .42
            for s,p in zip('LR',(0,.5)): u=(c.t/c.dur+p)%1.; st=u<D; v=np.clip((u-D)/(1-D),0,1); x=np.where(st,S_/2-S_*u/D,-S_/2+S_*smooth(v)); F[s]=V(c,x,np.where(st,0,HH*np.sin(np.pi*v)),0); P[s]=np.where(st,0,-26*np.sin(np.pi*v))
            q.pose(c,(0,-.012+(.012+.03*run)*c.w(2,.6),c.w(1,.2,-.016)),pitch=-(4+7*run)+1.5*c.w(2,.4),roll=c.w(1,.2,-(9 if not run else 7)),yaw=6*c.w(1,1.5),head=3*c.w(2,1.),hroll=4*c.w(1,.6),hyaw=-4*c.w(1,1.5),L=((14 if run else 5)+9*c.w(2,.9),-(16+12*run)*c.w(1,1.57),0),R=((14 if run else 5)+9*c.w(2,.9),(16+12*run)*c.w(1,1.57),0),feet=F,paw=P)
        def hopf(c,t0,t1,h): u=np.clip((c.t-t0)/(t1-t0),0,1); return h*4*u*(1-u)
        c=C('attack',1.15); k=c.k; s=.46; hp=hopf(c,.24,s,H*.9); q.pose(c,(k((0,0),(.2,-.05),(s,.13),(s+.14,.12),(1.15,0)),k((0,0),(.2,-B),(.27,0),(s,-.01),(s+.07,-B),(s+.2,-B*.3),(1.15,0))+hp,0),pitch=k((0,0),(.2,12),(s,-22),(s+.1,-26),(s+.35,-4),(1.15,0)),head=k((0,0),(.2,10),(s,-14),(s+.4,0)),L=(k((0,0),(.2,48),(s,4),(s+.3,10),(1.15,0)),k((0,0),(.2,-24),(s,52),(s+.2,40),(1.15,0)),0),R=(k((0,0),(.2,48),(s,4),(s+.3,10),(1.15,0)),k((0,0),(.2,-24),(s,52),(s+.2,40),(1.15,0)),0),feet={s_:V(c,k((0,0),(.24,0),(s,.10),(.8,.10),(1.05,0)),hp+.03*k((.8,0),(.92,1),(1.05,0)),0) for s_ in 'LR'},paw={s_:-24*k((.24,0),(.34,1),(s,0)) for s_ in 'LR'})
        if not owl:
            c=C('rock_toss',1.35); k=c.k; s=.62; q.pose(c,(k((0,0),(.36,-.05),(s,.06),(s+.2,.05),(1.35,0)),k((0,0),(.36,-B*.6),(s-.08,.0),(s,-B*.7),(1.35,0)),0),pitch=k((0,0),(.36,13),(s,-17),(s+.2,-12),(1.35,0)),yaw=k((0,0),(.36,-26),(s,16),(s+.2,18),(1.35,0)),R=(k((0,0),(.36,84),(s-.05,70),(s+.06,2),(1.35,0)),k((0,0),(.36,-34),(s,30),(s+.1,62),(s+.35,30),(1.35,0)),0),L=(k((0,0),(.36,22),(s,8),(1.35,0)),k((0,0),(.36,46),(s,-24),(1.35,0)),0),feet={'L':V(c,.07*k((.4,0),(.56,1),(1.0,1),(1.2,0)),.04*k((.4,0),(.48,1),(.56,0))+.03*k((1.0,0),(1.1,1),(1.2,0)),0)})
            c=C('rollout',1.7); k=c.k; tuck=k((0,0),(.3,1),(1.25,1),(1.5,0)); ang=k((0,0),(.25,14),(.4,-20),(1.25,-720),(1.32,-734),(1.5,-714),(1.7,-720)); q.pose(c,(k((0,0),(.25,-.05),(1.7,0)),0,0),pitch=ang,at=np.array([0,.36,0]),free=smooth(tuck*1.6),L=(-10*tuck,40*tuck,0),R=(-10*tuck,40*tuck,0),keep=False); c.floor('Root',smooth((c.t-.12)/.15)*(1-smooth((c.t-1.45)/.2)),soften=1.5)
        else:
            c=C('lullaby',2.8); k=c.k; o=k((0,0),(.6,1),(2.1,1),(2.8,0)); sw=np.sin(2*np.pi*c.t/1.4)*o; q.pose(c,(0,.012*np.abs(sw),.014*sw),pitch=3*o,roll=6*sw,hroll=11*sw,head=6*o,L=(18*o+5*np.sin(2*np.pi*c.t/.7)*o,0,0),R=(18*o+5*np.sin(2*np.pi*c.t/.7+1)*o,0,0))
            c=C('gaze',2.0); k=c.k; o=k((0,0),(.5,1),(1.5,1),(2.0,0)); q.pose(c,(.04*o,-.03*o,0),pitch=-7*o,head=12*o,hroll=k((0,0),(.5,-16),(1.0,14),(1.5,-8),(2.0,0)),L=(20*o,0,0),R=(20*o,0,0))
        c=C('hit',.75); k=c.k; q.pose(c,(k((0,0),(.09,-.08),(.75,0)),k((0,0),(.09,.02),(.22,-B*.8),(.75,0)),0),pitch=k((0,0),(.09,21),(.25,-9),(.45,3),(.75,0)),roll=k((0,0),(.1,9),(.3,-4),(.75,0)),yaw=k((0,0),(.1,-10),(.75,0)),head=k((0,0),(.08,16),(.25,-14),(.75,0)),hyaw=k((0,0),(.1,-14),(.75,0)),L=(k((0,0),(.1,54),(.4,16),(.75,0)),k((0,0),(.1,24),(.75,0)),0),R=(k((0,0),(.1,54),(.4,16),(.75,0)),k((0,0),(.1,24),(.75,0)),0),feet={'R':V(c,-.05*k((0,0),(.18,1),(.45,1),(.65,0)),.03*k((0,0),(.09,1),(.18,0))+.03*k((.45,0),(.55,1),(.65,0)),0)},paw={'L':12*k((0,0),(.1,1),(.25,0))})
        c=C('guard',2.4,True); b=c.w(1); q.pose(c,(-.02,-B*.8-.004*b,0),pitch=-6+.6*b,head=-6+b,yaw=1.5*c.w(2),L=(10+2*b,58+2*c.w(2,.3),0),R=(10+2*b,58+2*c.w(2,.3),0),feet={'L':V(c,.03,0,-.02),'R':V(c,-.03,0,.02)})
        c=C('defeat',2.2); k=c.k; r_=k((0,0),(.15,-8),(.35,9),(.55,-12),(.8,40),(1.05,97),(1.2,88),(1.36,95),(1.5,92)) if not owl else k((0,0),(.2,-5),(.5,5),(.9,-4),(1.3,7),(1.7,7)); q.pose(c,(k((0,0),(.12,-.05),(.5,0)),k((0,0),(.15,.01),(.5,-B*.5),(1.0,-B)) if owl else 0,k((0,0),(.6,0),(1.05,.16)) if not owl else 0),pitch=k((0,0),(.1,16),(.4,-6),(.8,3),(1.2,-13 if owl else 0)),roll=r_,head=k((0,0),(.1,14),(.5,-6),(1.3,-22)),hroll=k((0,0),(.9,0),(1.5,14)),at=np.array([0,.36,0]) if not owl else None,free=smooth((c.t-.6)/.35) if not owl else 0.,L=(k((0,0),(.1,60),(.5,12),(1.0,40),(1.5,-6)),k((0,0),(.1,20),(1.2,0)),0),R=(k((0,0),(.1,60),(.5,12),(1.0,4),(1.5,2)),k((0,0),(.1,20),(1.2,16)),0),keep=owl)
        if not owl: c.floor('Root',smooth((c.t-.6)/.2),soften=1.5)
        c=C('victory',2.4); k=c.k; hs=sum(hopf(c,a,a+.34,H*1.25) for a in (.2,.66,1.12)) if not owl else sum(hopf(c,a,a+.36,H*.8) for a in (.35,.95)); sq=sum(k((a-.1,0),(a-.02,1),(a+.06,0)) for a in ((.2,.66,1.12,1.52) if not owl else (.35,.95,1.36))); u=k((0,0),(.25,1),(1.7,1),(2.4,0)); tw=k((0,0),(1.12,0),(1.46,360),(2.4,360)) if not owl else 0; q.pose(c,(0,hs-B*.7*sq,0),pitch=4*u+3*np.sin(2*np.pi*c.t/.46)*u,yaw=tw,roll=5*np.sin(2*np.pi*c.t/.92)*u,head=9*u,hroll=8*np.sin(2*np.pi*c.t/1.2)*u,L=((62 if not owl else 24)*u+14*np.sin(2*np.pi*c.t/.3)*u,0,0),R=((62 if not owl else 24)*u+14*np.sin(2*np.pi*c.t/.3+.8)*u,0,0),feet={s_:V(c,0,hs,0) for s_ in 'LR'} if owl else {s_:qrot(qaa(Y,np.broadcast_to(tw,(c.n,))),np.broadcast_to(q.foot[s_]*np.array([1,0,1]),(c.n,3)))-q.foot[s_]*np.array([1,0,1])+V(c,0,hs,0) for s_ in 'LR'},paw={s_:-22*np.clip(hs/H,0,1) for s_ in 'LR'})
        c=C('spawn',1.7); k=c.k; hp=hopf(c,.48,.86,H*1.1); q.pose(c,(0,k((0,-B),(.4,-B*1.05),(.52,0),(.86,0),(.94,-B*.8),(1.15,.01),(1.7,0))+hp,0),pitch=k((0,-8),(.4,-9),(.6,8),(1.0,-4),(1.3,2),(1.7,0)),roll=k((0,0),(1.0,0),(1.1,-6),(1.24,6),(1.38,-3),(1.7,0)),head=k((0,-20),(.4,-20),(.7,14),(1.7,0)),L=(k((0,-6),(.4,-6),(.66,66),(1.2,30),(1.7,0)),k((0,34),(.4,34),(.6,0)),0),R=(k((0,-6),(.4,-6),(.66,66),(1.2,30),(1.7,0)),k((0,34),(.4,34),(.6,0)),0),feet={s_:V(c,0,hp,0) for s_ in 'LR'},paw={s_:-24*np.clip(hp/H,0,1) for s_ in 'LR'})
        c=C('rest',4.4,True); b=c.w(1); q.pose(c,(0,-B*1.0+.006*b,0),pitch=-5+b,roll=3,head=-18+1.6*c.w(1,.4),hroll=9,L=(-3+1.5*b,10,0),R=(-3+1.5*b,10,0))
        c=C('roar',1.9); k=c.k; o=k((.4,0),(.65,1),(1.25,1),(1.9,0)); g=k((0,0),(.35,1),(.6,0)); tr=np.sin(2*np.pi*13*c.t)*o; q.pose(c,(0,-B*g+.01*o,0),pitch=-9*g+9*o+.8*tr,head=-12*g+16*o,L=(8*g+58*o+3*tr,24*g-12*o,0),R=(8*g+58*o-3*tr,24*g-12*o,0))
        c=C('alert',1.5); k=c.k; hp=hopf(c,.08,.30,H*.4); o=k((0,0),(.15,1),(1.1,1),(1.5,0)); q.pose(c,(0,hp,0),pitch=5*o,yaw=k((0,0),(.4,0),(.58,14),(.8,14),(.95,-14),(1.2,-14),(1.5,0)),hyaw=k((0,0),(.4,0),(.55,16),(.8,16),(.95,-16),(1.2,-16),(1.5,0)),head=8*o,L=(30*o,0,0),R=(30*o,0,0),feet={s_:V(c,0,hp,0) for s_ in 'LR'})
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.5); k=c.k; g=k((0,0),(.32,1),(1.05,1),(1.5,0)); q.pose(c,(0,-.006*g,0),yaw=(14 if owl else 26)*sd*g,hyaw=24*sd*g,roll=-4*sd*g,hroll=-9*sd*g,L=(8*g,0,0),R=(8*g,0,0))
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.8); k=c.k; hp=hopf(c,.12,.36,H*.7); jz=-sd*.17*k((0,0),(.12,-.06),(.36,1),(.5,1),(.8,0)); lf=hp+hopf(c,.52,.72,H*.3); q.pose(c,(0,lf-B*.6*k((.36,0),(.43,1),(.52,0)),jz),roll=-sd*14*k((0,0),(.1,-.5),(.26,1),(.42,-.4),(.8,0)),L=(26*k((0,0),(.25,1),(.8,0)),0,0),R=(26*k((0,0),(.25,1),(.8,0)),0,0),feet={s_:V(c,0,lf,jz) for s_ in 'LR'})
        c=C('pounce',1.2); k=c.k; hp=hopf(c,.32,.80,H*1.7); q.pose(c,(k((0,0),(.25,-.03),(.4,.02),(1.2,0)),k((0,0),(.25,-B),(.34,0),(.8,0),(.88,-B),(1.2,0))+hp,0),pitch=k((0,0),(.25,-8),(.42,14),(.76,-20),(.9,-14),(1.2,0)),head=k((0,0),(.25,-10),(.5,10),(.85,-12),(1.2,0)),L=(k((0,0),(.25,-4),(.5,62),(.78,40),(1.2,0)),0,0),R=(k((0,0),(.25,-4),(.5,62),(.78,40),(1.2,0)),0,0),feet={s_:V(c,.05*k((.3,0),(.8,1),(.95,1),(1.1,0)),hp+.05*k((.34,0),(.55,1),(.8,0)),0) for s_ in 'LR'},paw={s_:-34*k((.3,0),(.44,1),(.8,0)) for s_ in 'LR'})
        c=C('bow',1.6); k=c.k; g=k((0,0),(.45,1),(1.0,1),(1.6,0)); q.pose(c,(-.02*g,-.012*g,0),pitch=-22*g,head=-16*g,L=(-4*g,42*g,0),R=(10*g,-18*g,0))
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
BALLS={
 'pebblit':dict(piv=(0,.14,0),foot={'L':['bone_19','bone_20'],'R':['bone_22','bone_23']},arm={'L':['bone_15'],'R':['bone_17']},hop=.13,bell=.055),
 'somnowl':dict(owl=True,piv=(0,.12,0),head='Head_1',foot={'L':['Leg_L'],'R':['Leg_R']},arm={'L':['Wing_L'],'R':['Wing_R']},armmax=22,hop=.09,bell=.045,soft=[(['Hair_Back'],(.14,.22,0.,.8,.85)),(['Curl_L'],(.12,.2,0.,.8,.85)),(['Curl_R'],(.12,.2,0.,.8,.85))]),
}
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or BALLS:
        t=time.time(); q=Ball(n,BALLS[n]); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
