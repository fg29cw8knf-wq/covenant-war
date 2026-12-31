"""quad.py: moves for four-legged creatures. A creature is a line in QUADS: which bone is which, how heavy it is, how it fights."""
from engine import *
class Quad:
    def __init__(q,name,sp):
        q.name=name; q.sp=sp; q.r=r=Rig(f'/home/claude/moves/src/{name}.glb'); q.h=sp.get('heavy',.5); q.root=sp.get('root','Root'); q.legs={k:sp[k] for k in ('FL','FR','BL','BR')}
        P=r.pos; q.foot={k:P[l[1]].copy() for k,l in q.legs.items()}; q.hip={k:P[l[0][0]].copy() for k,l in q.legs.items()}
        q.L=float(np.mean([q.hip[k][1] for k in q.legs])); f=(q.hip['FL']+q.hip['FR'])/2; b=(q.hip['BL']+q.hip['BR'])/2; q.fx,q.bx=f[0],b[0]; q.piv=np.array([(f[0]+b[0])/2,(f[1]+b[1])/2,0]); q.len=f[0]-b[0]
        legb={x for l in q.legs.values() for x in r.below(l[0][0])}; tail=set(x for t in sp.get('tail',[])[:1] for x in r.below(t)); hd=set(r.below(sp['neck'][0])) if sp.get('neck') else set()
        tor=~r.held(legb|tail|(hd-legb),.4); mid=tor&(r.V[:,0]>b[0]-.05)&(r.V[:,0]<f[0]+.05); q.belly=float(np.percentile(r.V[mid][:,1],1)); q.bodymask=~r.held(legb,.3); q.reach={}
        for k,l in q.legs.items(): ch=l[0]+[l[1]]; q.reach[k]=sum(np.linalg.norm(P[b]-P[a]) for a,b in zip(ch,ch[1:]))
        q.S1=lambda drop: 2*.9*min(np.sqrt(max(q.reach[k]**2-(q.hip[k][1]-q.foot[k][1]-drop)**2,1e-4)) for k in q.legs)     # the longest stride its legs can make, the body that much lower
        q.toe={}
        for k,l in q.legs.items():
            m=r.held(r.below(l[1]) ,.5)&(r.V[:,1]<q.foot[k][1]*1.1); v=r.V[m] if m.sum()>20 else r.V[r.held(r.below(l[0][-1]),.5)&(r.V[:,1]<.05)]; lo_=v[v[:,1]<v[:,1].min()+.03]; q.toe[k]=(np.array([np.percentile(lo_[:,0],96)-q.foot[k][0],lo_[:,1].min()-q.foot[k][1],0]),np.array([np.percentile(lo_[:,0],4)-q.foot[k][0],lo_[:,1].min()-q.foot[k][1],0]))
        q.footmask=r.held(legb,.6)&(r.V[:,1]<.06)
    def pose(q,c,*a,**k):
        up=q._pose(c,*a,**k)
        if up is not None: q._pose(c,*a,**k,_up=up)
        return c
    def _pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,sp=0,sy=0,neck=0,nyaw=0,nroll=0,head=0,hyaw=0,hroll=0,jaw=0,tail=0,tyaw=0,feet={},paw={},w=1.,wag=0,wc=2,ear=0,at=None,out=0.,soft=True,_up=0.):
        """d: shift; pitch/yaw/roll of the body; sp/sy: bend of the back; neck/head turns; feet: where each foot goes from where it stands; w: how much the feet hold the ground"""
        c.R={}; c.M={}; c.log=[]; d=(d[0],np.asarray(d[1])+_up,d[2]); feet={k_:np.array(v_) for k_,v_ in feet.items()}
        S=q.sp; lim=S.get('headmax',60); a_=np.asarray
        if not S.get('head'): neck=a_(neck)+head; nyaw=a_(nyaw)+hyaw; nroll=a_(nroll)+hroll
        if not S.get('neck'): pitch=a_(pitch)+S.get('face',.42)*neck; yaw=a_(yaw)+S.get('face',.42)*nyaw; roll=a_(roll)+S.get('face',.42)*nroll
        elif lim<25: ov=lambda v:a_(v)-np.clip(v,-lim,lim); pitch=a_(pitch)+.3*ov(neck); yaw=a_(yaw)+.4*ov(nyaw)     # what the head can't do, the body does
        c.body(q.root,q.piv if at is None else at,d,pitch,yaw,roll)
        if S.get('spine'): c.rot(S['spine'],Z,sp); c.rot(S['spine'],Y,sy)
        g=lambda v:np.clip(v,-lim,lim)
        if S.get('neck'): c.rot(S['neck'],Z,g(neck)); c.rot(S['neck'],Y,g(nyaw)); c.rot(S['neck'],X,g(nroll))
        if S.get('head'): c.rot(S['head'],Z,g(head)); c.rot(S['head'],Y,g(hyaw)); c.rot(S['head'],X,g(hroll))
        if S.get('jaw'): c.rot(S['jaw'],Z,-np.abs(np.asarray(jaw))*S.get('jawk',1.)+S.get('jaw0',0))
        T=S.get('tail',[])
        for i,b in enumerate(T):
            c.rot(b,Z,np.asarray(tail)/len(T)); c.rot(b,Y,np.asarray(tyaw)/len(T)+(np.asarray(wag)/len(T)*np.sin(2*np.pi*wc*c.t/c.dur-i*.7)))
        for k,(ch,end,paws) in q.legs.items():
            t=q.foot[k]+np.asarray(feet.get(k,np.zeros((c.n,3))),float)*S.get('step',{}).get(k,1.); t=np.broadcast_to(t,(c.n,3)).copy(); t[:,2]+=np.sign(q.foot[k][2])*out
            pp_=np.broadcast_to(np.asarray(paw.get(k,0.),float),(c.n,)); fw,hl=q.toe[k]; pv=np.where(pp_[:,None]<0,fw,hl); t+=(pv-qrot(qaa(Z,pp_),pv))*S.get('toe',1.)     # it rolls over the toe, or the heel
            fr=k[0]=='F'; bi=S.get('biasF' if fr else 'biasB') or ([14,-26,8] if fr else [10,-14,8])
            if k in S.get('stub',()): c.stub(ch,end,t,paws,paw.get(k,0.),weight=w if not isinstance(w,dict) else w.get(k,1.))
            elif S.get('sprawl'): sg=np.sign(q.foot[k][2]); c.leg(ch,end,t,paws,paw.get(k,0.),weight=w if not isinstance(w,dict) else w.get(k,1.),hinge=X,stiff=[1.]*len(ch)+[2.,.4],bias=[sg*v for v in (4,-8,4)][:len(ch)])
            else: c.leg(ch,end,t,paws,paw.get(k,0.),weight=w if not isinstance(w,dict) else w.get(k,1.),bias=bi[:len(ch)],fold=k in S.get('fold3',()))
        if S.get('extra'): S['extra'](q,c)
        if isinstance(_up,float) and c.name not in('defeat','rest'):      # the body and tail keep off the floor
            lo=c.verts(q.bodymask,step=5)[...,1].min(1); need=np.maximum(.004-lo,0)
            if need.max()>.004: g_=np.exp(-.5*(np.arange(-5,6)/2.)**2); g_/=g_.sum(); n5=np.max([np.roll(np.pad(need,5,mode='edge'),i_)[5:-5] for i_ in(-2,-1,0,1,2)],0); return np.convolve(np.pad(n5,5,mode='edge'),g_,'valid')
        if soft:
            if T: c.soft(T,*S.get('tailsoft',(.22,.38)))
            for ch in S.get('soft',[]): c.soft(ch,*S.get('softk',(.2,.3)))
    # ---- walking about
    def cycle(q,c,ph,S,D,H,curl=35,cyc=1):
        F,Pw={},{}
        for k,p in ph.items():
            u=(cyc*c.t/c.dur+p)%1.; st=u<D; x=np.where(st,S/2-S*u/D,0); v=np.clip((u-D)/(1-D),0,1); m=-S/D*(1-D); h00=2*v**3-3*v**2+1; h10=v**3-2*v**2+v; h01=-2*v**3+3*v**2; h11=v**3-v**2
            x=np.where(st,x,-S/2*h00+m*h10+S/2*h01+m*h11); y=np.where(st,0,H*np.sin(np.pi*v**.85)**1.15); cu=np.where(st,-smooth((u/D-.82)/.18)*curl*.35,-curl*np.sin(np.pi*np.clip(v*1.15,0,1))-(1-smooth(v/.25))*curl*.35+8*np.sin(np.pi*np.clip((v-.7)/.3,0,1)))
            F[k]=np.stack([x,y,0*x],1); Pw[k]=cu
        return F,Pw
    def clips(q):
        h=q.h; L=q.L; T=1+.35*h; out=[]; S=q.sp; bite=S.get('attack','ram'); lo=q.belly
        C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]
        def ft(c,**k): return {a:np.stack([np.broadcast_to(v,(c.n,)) for v in b],1) for a,b in k.items()}
        def step(c,t0,t1,dx=0,dz=0,H=.05,back=None):   # a foot picked up and put down somewhere else
            u=np.clip((c.t-t0)/(t1-t0),0,1); s=smooth(u); y=H*np.sin(np.pi*u); 
            if back: v=np.clip((c.t-back[0])/(back[1]-back[0]),0,1); s=s-smooth(v); y=y+H*.8*np.sin(np.pi*v)
            return dx*s,y,dz*s
        # idle: breathing, the weight going from side to side, a look about, the tail
        c=C('idle',4.0,True); b=c.w(2); q.pose(c,(0,-.007*L/.4*(1+b)/2,c.w(1,amp=.012*(1+.4*h))),pitch=.5*b,roll=c.w(1,.3,.9),sp=1.2*b,neck=2.2*c.w(2,.8)+1.2*c.w(1,2),nyaw=5*c.w(1,.5)+2.5*c.w(3,1),head=1.6*c.w(2,1.4),hyaw=5*c.w(1,.1)+2*c.w(3,.4),hroll=2*c.w(1,1.2),jaw=S.get('pant',0)*(1+c.w(8))/2,wag=S.get('wag',16),wc=2,tail=2*c.w(2))
        # walk
        d=1.05*T; c=C('walk',d,True); sw=.035*L+.03*L*h; F,Pw=q.cycle(c,{'BL':0,'FL':.75,'BR':.5,'FR':.25},min(.62*L,q.S1(sw*.6)),.64,.13*L,32-12*h); a=c.w(2,.6)
        q.pose(c,(0,-sw-.014*L*a,c.w(1,-.5,.022*L*(1+h))),pitch=.9*c.w(2,2),roll=c.w(1,-.9,1.6+1.4*h),yaw=c.w(1,.5,1.6),sp=.8*a,sy=c.w(1,2.2,4.5-2*h),neck=-3+3.2*c.w(2,2.6),nyaw=-c.w(1,2.0,2.4),head=1.5*c.w(2,3.4),feet=F,paw=Pw,wag=14,wc=1)
        # trot
        d=.7*T; c=C('trot',d,True); sw=.05*L; F,Pw=q.cycle(c,{'BL':0,'FR':0.02,'BR':.5,'FL':.52},min(.8*L,q.S1(sw*.6)*1.1),.46,.2*L,45-15*h); a=c.w(2,-.9)
        q.pose(c,(0,-sw+.03*L*a,0),pitch=1.2*c.w(2,.2),roll=c.w(1,.5,1.2+h),sp=1.5*a,sy=c.w(1,1.8,3),neck=2-3*c.w(2,-.2),head=2*c.w(2,.4),feet=F,paw=Pw,tail=-8,wag=12,wc=2)
        # run: a gallop, the back opening and closing; heavy ones charge with the head down
        d=.5*T+.06; c=C('run',d,True); F,Pw=q.cycle(c,{'BL':0,'BR':.88,'FL':.45,'FR':.33},min((1.15-.25*h)*L,q.S1(.07*L)*1.1),.36,.26*L,62-26*h); 
        bn=S.get('hop',1.); q.pose(c,(0,bn*(.045+.02*(1-h))*L*c.w(1,-1.3)-.07*L*(2-bn if bn>1 else 1)+(.05*L*bn if bn>1 else 0),0),pitch=(6-2.6*h)*c.w(1,1.9),roll=c.w(1,.4,1.5),sp=(13-9*h)*c.w(1,.5),neck=-6-14*h-(5-1*h)*c.w(1,2.1),head=3+8*h+4*c.w(1,2.8),feet=F,paw=Pw,tail=-14-8*(1-h),wag=6,wc=1,jaw=S.get('runjaw',0))
        # attack
        c=C('bite' if bite=='claw' else 'attack',1.15+.15*h); k=c.k; s=.40+.06*h      # s: the moment it lands
        if bite=='ram':
            q.pose(c,(k((0,0),(s-.14,-.075*T),(s-.05,-.05),(s,.13),(s+.12,.115),(c.dur,0)),k((0,0),(s-.14,-.07*L*2),(s,-.05*L),(s+.06,.0),(s+.2,-.05*L),(c.dur,0)),0),pitch=k((0,0),(s-.14,-6),(s,4.5),(s+.08,6),(s+.3,1),(c.dur,0)),sp=k((0,0),(s-.14,-5),(s,5),(s+.25,1),(c.dur,0)),
              neck=k((0,0),(s-.26,8),(s-.10,-30),(s-.03,-26),(s+.05,20),(s+.18,16),(s+.45,-3),(c.dur,0)),head=k((0,0),(s-.26,4),(s-.10,-18),(s-.02,-16),(s+.06,12),(s+.2,9),(c.dur,0)),nroll=k((0,0),(s,0),(s+.07,7),(s+.3,0)),
              feet=ft(c,FL=step(c,s-.13,s+.01,.24*L,0,.13*L,(s+.34,s+.56)),FR=step(c,s-.17,s-.03,.16*L,0,.13*L,(s+.44,s+.66))),paw={'BL':k((0,0),(s-.1,0),(s,-22),(s+.2,-10),(s+.4,0)),'BR':k((0,0),(s-.1,0),(s,-22),(s+.2,-10),(s+.4,0))},tail=k((0,0),(s-.12,-16),(s+.04,14),(c.dur,0)))
        else:
            q.pose(c,(k((0,0),(s-.13,-.085),(s,.15),(s+.1,.14),(c.dur,0)),k((0,0),(s-.13,-.13*L),(s-.03,.02),(s+.05,-.05*L),(c.dur,0)),0),pitch=k((0,0),(s-.13,5),(s,-5),(s+.1,-4),(c.dur,0)),sp=k((0,0),(s-.13,-7),(s,7),(s+.2,2),(c.dur,0)),
              neck=k((0,0),(s-.13,20),(s-.02,-12),(s+.05,-16),(s+.18,-10),(s+.4,4),(c.dur,0)),head=k((0,0),(s-.13,12),(s-.03,6),(s+.05,-14),(s+.14,-6),(c.dur,0)),nroll=k((0,0),(s,-3),(s+.08,10),(s+.16,-8),(s+.24,6),(s+.4,0)),nyaw=k((0,0),(s+.05,0),(s+.11,9),(s+.19,-8),(s+.32,0)),
              jaw=k((0,0),(s-.16,26),(s-.04,34),(s+.03,2),(s+.3,3),(s+.5,9),(c.dur,0)),feet=ft(c,FL=step(c,s-.13,s+.01,.34*L,0,.2*L,(s+.3,s+.5)),FR=step(c,s-.16,s-.02,.22*L,0,.2*L,(s+.4,s+.6))),paw={'BL':k((0,0),(s-.1,0),(s,-30),(s+.2,-12),(s+.4,0)),'BR':k((0,0),(s-.1,0),(s,-30),(s+.2,-12),(s+.4,0))},tail=k((0,0),(s-.12,-20),(s+.04,16),(c.dur,0)),ear=k((0,0),(s,1),(c.dur,0)))
        # slam: up on the hind legs and down with everything
        c=C('slam',1.55+.2*h); k=c.k; s=.86+.1*h; up=22+8*(1-h); hp=np.array([q.bx,q.hip['BL'][1],0]); P_=k((0,0),(.2,-5),(.5,up*.8),(s-.16,up),(s,-6),(s+.09,2.5),(s+.22,-1),(c.dur,0)); air=smooth((P_-1)/9)*(c.t<s)
        rise=2*q.len*np.sin(np.radians(np.maximum(P_,0))/2)*2*.55
        fold=lambda k_:np.stack([.05*L*air+.12*L*k((0,0),(s-.3,0),(s-.12,1),(s,0)),np.maximum(q.len*np.sin(np.radians(np.maximum(P_,0)))*.98+.10*L*air,0),0*air],1)
        q.pose(c,(k((0,0),(.2,-.03),(.5,-.05),(s,.04),(c.dur,0)),k((0,0),(.2,-.1*L),(.5,-.03*L),(s-.1,.02*L),(s,-.1*L),(s+.1,.01),(s+.22,-.03*L),(c.dur,0)),0),pitch=P_,at=hp,sp=k((0,0),(.2,-3),(.5,6),(s-.1,7),(s,-6),(s+.3,0)),neck=k((0,0),(.2,-10),(.55,10),(s-.14,14),(s,-14),(s+.12,6),(c.dur,0)),head=k((0,0),(.5,6),(s-.1,8),(s,-8),(s+.2,2),(c.dur,0)),jaw=k((0,0),(.4,6),(s-.1,28),(s+.1,18),(s+.4,0)),feet={'FL':fold('FL'),'FR':fold('FR')},paw={'FL':-40*air,'FR':-40*air},tail=k((0,0),(.5,14),(s-.1,16),(s+.05,-14),(c.dur,0)))
        # hit
        c=C('hit',.7+.1*h); k=c.k; a=1.25-.5*h
        q.pose(c,(k((0,0),(.09,-.085*a),(.2,-.07*a),(c.dur,0)),k((0,0),(.09,-.03*L),(.2,-.09*L*a),(c.dur,0)),k((0,0),(.1,.03*a),(.25,.02*a),(c.dur,0))),pitch=k((0,0),(.08,5*a),(.22,-2),(c.dur,0)),roll=k((0,0),(.1,7*a),(.26,3),(.42,-1.5),(c.dur,0)),yaw=k((0,0),(.1,-4*a),(c.dur,0)),sy=k((0,0),(.1,-6*a),(.4,0)),neck=k((0,0),(.07,20*a),(.2,-9*a),(.42,2),(c.dur,0)),nyaw=k((0,0),(.09,-20*a),(.25,-12*a),(c.dur,0)),head=k((0,0),(.08,12*a),(.22,-8),(c.dur,0)),hroll=k((0,0),(.1,-12*a),(.3,-4),(c.dur,0)),jaw=k((0,0),(.07,24),(.25,14),(.5,0)),feet=ft(c,FR=step(c,.03,.17,-.12*L*a,.02,.1*L,(.4,.6)),BR=step(c,.06,.22,-.1*L*a,.025,.08*L,(.44,.64))),tail=k((0,0),(.1,-24),(.3,8),(c.dur,0)),tyaw=k((0,0),(.12,20),(.35,-8),(c.dur,0)))
        # defeat
        if S.get('fall','belly')=='belly':
            c=C('defeat',2.1+.2*h); k=c.k; dn=-(lo-.012)
            q.pose(c,(k((0,0),(.18,-.05),(.6,.0),(1.05,.05),(c.dur,.055)),k((0,0),(.18,-.03*L),(.55,dn*.45),(.68,dn*.5),(1.05,dn),(1.15,dn*.97),(1.26,dn)),k((0,0),(.5,.02),(1.1,.04))),pitch=k((0,0),(.15,4),(.55,-13),(.75,-12),(1.05,1),(1.15,-1),(1.3,0)),roll=k((0,0),(.2,-5),(.6,4),(1.05,8),(1.2,6),(1.4,7)),neck=k((0,0),(.14,18),(.5,-10),(.9,4),(1.1,-16),(1.35,-13),(1.9,-S.get('lay',20))),nyaw=k((0,0),(.2,-14),(.7,8),(1.3,12),(1.9,15)),head=k((0,0),(.15,8),(.6,-12),(1.1,-6),(1.3,-12),(1.9,-10+S.get('layh',0))),hroll=k((0,0),(1.0,0),(1.6,12)),jaw=k((0,0),(.15,22),(.7,10),(1.2,14),(2.0,6)),
              feet=ft(c,FL=(k((0,0),(.35,0),(.62,-.22*L),(1.05,.30*L)),k((0,0),(.35,0),(.5,.05*L),(.62,0)),k((0,0),(1.05,-.10*L))),FR=(k((0,0),(.4,0),(.68,-.30*L),(1.1,.12*L)),k((0,0),(.4,0),(.55,.05*L),(.7,0)),k((0,0),(1.05,.12*L))),BL=(k((0,0),(.7,0),(1.05,.25*L)),0*c.t,k((0,0),(1.05,-.14*L))),BR=(k((0,0),(.7,0),(1.05,.34*L)),0*c.t,k((0,0),(1.05,.14*L)))),paw={'FL':k((0,0),(.35,0),(.6,-35),(1.0,-4)),'FR':k((0,0),(.4,0),(.65,-40),(1.05,-4))},tail=k((0,0),(.2,-15),(.8,10),(1.3,16)),tyaw=k((0,0),(1.3,18)))
            c.floor(q.root,smooth((c.t-.42)/.14))
        else:
            c=C('defeat',2.0); k=c.k; W=k((0,1),(.45,1),(.8,.15),(1.0,0)); R_=k((0,0),(.2,-7),(.42,4),(.7,38),(.95,80),(1.03,86),(1.12,82),(1.3,84))
            q.pose(c,(k((0,0),(.15,-.06),(.5,-.02),(1.0,.02)),k((0,0),(.15,-.03*L),(.45,-.2*L),(.7,-.35*L),(1.0,-.5*L)),k((0,0),(.5,.03),(1.0,.12))),pitch=k((0,0),(.15,6),(.45,-9),(.9,-2),(1.2,0)),roll=R_,sp=k((0,0),(.15,-5),(.6,6),(1.2,10)),neck=k((0,0),(.13,24),(.5,-18),(.95,10),(1.15,-8),(1.7,-10)),nyaw=k((0,0),(.14,-16),(.6,6),(.98,-16),(1.12,8),(1.3,3)),head=k((0,0),(.13,12),(.5,-14),(1.0,6),(1.2,-8)),jaw=k((0,0),(.13,26),(.6,12),(1.1,16),(1.8,8)),
              feet=ft(c,FL=step(c,.12,.32,.1*L,.05*L,.1*L),BL=step(c,.2,.4,.06*L,.06*L,.1*L)),w=W,tail=k((0,0),(.2,-18),(.8,10),(1.2,4)),tyaw=k((0,0),(.9,20),(1.15,-10),(1.4,0)))
            rel=1-W                                                             # the legs go loose as it falls
            for n,(f1,f2) in {'FL':(24,-34),'FR':(8,-20),'BL':(-14,16),'BR':(2,14)}.items(): ch=q.legs[n][0]; c.rot(ch[0],Z,f1*rel); c.rot(ch[1],Z,f2*rel); c.rot(ch[0],X,(20 if n[1]=='R' else -9)*rel)
            mk=smooth((c.t-.85)/.25); a0=c.verts(step=5)[...,1].min(1); b0_=c.verts(q.bodymask,step=3)[...,1].min(1); lo_=a0*(1-mk)+np.minimum(b0_,a0+.03)*mk; g_=np.exp(-.5*(np.arange(-6,7)/1.5)**2); g_/=g_.sum(); lo_=np.convolve(np.pad(lo_,6,mode='edge'),g_,'valid')*smooth((c.t-.35)/.2); c.move(q.root,np.stack([0*lo_,-lo_,0*lo_],-1)); c.fk(); print(q.name,'body off the floor at the end',round(float(c.verts(q.bodymask,step=3)[-1,:,1].min()),3))
        # victory
        c=C('victory',2.5); k=c.k
        if h>.6:   # two stamps, then the head thrown up
            q.pose(c,(k((0,0),(.3,-.02),(.9,-.02),(1.4,-.035),(2.1,-.02),(2.5,0)),k((0,0),(.3,.02*L),(.42,-.07*L),(.55,0),(.8,.02*L),(.92,-.07*L),(1.1,0),(1.35,-.05*L),(2.1,-.02*L),(2.5,0)),k((0,0),(.25,.03),(.45,0),(.75,-.03),(.95,0))),pitch=k((0,0),(.28,4),(.42,-3),(.55,0),(.78,4),(.92,-3),(1.1,0),(1.5,5),(2.0,5),(2.5,0)),roll=k((0,0),(.28,4),(.45,0),(.78,-4),(.95,0)),neck=k((0,0),(.28,6),(.42,-10),(.78,6),(.92,-10),(1.15,-14),(1.5,24),(2.0,22),(2.5,0)),head=k((0,0),(1.15,-8),(1.5,14),(2.0,12),(2.5,0)),nroll=k((0,0),(1.4,0),(1.58,-7),(1.76,7),(1.94,-5),(2.15,0)),nyaw=k((0,0),(1.4,0),(1.58,8),(1.76,-8),(1.94,6),(2.15,0)),jaw=k((0,0),(1.2,0),(1.5,30),(1.95,28),(2.3,0)),
              feet={'FL':np.stack([.06*L*k((0,0),(.28,1),(.42,0)),.34*L*k((0,0),(.12,.2),(.28,1),(.34,.9),(.42,0)),0*c.t],1),'FR':np.stack([.06*L*k((.5,0),(.78,1),(.92,0)),.34*L*k((.5,0),(.62,.2),(.78,1),(.84,.9),(.92,0)),0*c.t],1)},paw={'FL':-30*k((0,0),(.28,1),(.42,0)),'FR':-30*k((.5,0),(.78,1),(.92,0))},wag=26,wc=4,tail=k((0,0),(1.5,-14),(2.5,0)))
        else:      # a bounce on the front feet, then the head back
            hop=k((0,0),(.12,-.4),(.3,1),(.46,-.3),(.58,-.3),(.76,1),(.92,-.35),(1.1,0)); up_=np.maximum(hop,0)
            q.pose(c,(k((0,0),(1.4,-.03),(2.1,-.03),(2.5,0)),.12*L*hop*S.get('hop',1.),0),pitch=9*np.maximum(hop,0)-3*np.maximum(-hop,0)+k((0,0),(1.1,0),(1.5,6),(2.1,6),(2.5,0)),at=np.array([q.bx,q.hip['BL'][1],0]),yaw=k((0,0),(.3,6),(.52,0),(.76,-6),(1.0,0)),neck=k((0,0),(.12,-10),(.3,12),(.5,-8),(.76,12),(1.0,-10),(1.5,26),(2.1,24),(2.5,0)),head=k((0,0),(1.0,-6),(1.5,16),(2.1,14),(2.5,0)),jaw=k((0,0),(.3,12),(1.1,5),(1.45,28),(2.0,28),(2.4,0)),nyaw=k((0,0),(1.3,0),(1.7,-6),(2.1,5),(2.5,0)),
              feet={**{f:np.stack([.05*L*up_,.42*L*up_,0*c.t],1) for f in ('FL','FR')},**({f:np.stack([0*c.t,.10*L*S['hop']*up_,0*c.t],1) for f in ('BL','BR')} if S.get('hop',1.)>1 else {})},paw={f:-42*up_ for f in ('FL','FR')},wag=40,wc=6,tail=k((0,0),(.3,-16),(2.0,-16),(2.5,0)))
        # spawn: down low with the head tucked, then up and a shake of the head
        c=C('spawn',1.8); k=c.k; low=-(lo*.72)
        q.pose(c,(k((0,-.03),(.35,-.03),(.75,.01),(1.8,0)),k((0,low),(.3,low),(.68,.03*L),(.82,-.05*L),(1.0,.0),(1.8,0)),0),pitch=k((0,-4),(.35,-5),(.66,7),(.84,-2),(1.05,0)),sp=k((0,8),(.3,8),(.7,-5),(1.0,0)),neck=k((0,-34),(.35,-34),(.75,18),(.95,-4),(1.2,6),(1.8,0)),head=k((0,-20),(.35,-20),(.8,12),(1.0,-4),(1.8,0)),nroll=k((0,0),(.9,0),(1.03,-9),(1.17,9),(1.31,-6),(1.5,0)),nyaw=k((0,0),(.9,0),(1.03,10),(1.17,-10),(1.31,7),(1.5,0)),jaw=k((0,0),(.5,0),(.75,26),(1.2,20),(1.6,0)),out=0,feet=ft(c,FL=(k((0,.16*L),(.45,.16*L),(.66,0)),.12*L*k((.42,0),(.55,1),(.68,0)),0*c.t),FR=(k((0,.05*L),(.48,.05*L),(.7,0)),.12*L*k((.45,0),(.58,1),(.72,0)),0*c.t)),tail=k((0,20),(.4,20),(.8,-18),(1.3,0)),wag=k((0,0),(.9,0),(1.3,22),(1.8,0)),wc=3)
        # guard: braced, low, behind its head
        c=C('guard',2.4,True); b=c.w(1); q.pose(c,(-.045,-.17*L-.012*L*b,0),pitch=-2.5+.4*b,sp=-2+.8*b,neck=-(12+8*h)+1.5*c.w(1,.6),head=-8+c.w(1,1.1),hyaw=2*c.w(2,.3),nroll=1.2*c.w(1,.2),out=.07*L,feet=ft(c,FL=(.10*L+0*c.t,0*c.t,0*c.t),FR=(.02*L+0*c.t,0*c.t,0*c.t),BL=(-.08*L+0*c.t,0*c.t,0*c.t),BR=(-.02*L+0*c.t,0*c.t,0*c.t)),jaw=S.get('snarl',0)*(1+.3*c.w(2)),wag=8,wc=1,tail=-6)
        # rest: lying down
        c=C('rest',4.2,True); b=c.w(1); dn=-(lo-.01); fold=S.get('fold',1.)
        q.pose(c,(0,dn+.004*(1+b),0),pitch=.3*b,roll=2.5,sp=.8*b,neck=-(S.get('lay',20)*.7)+1.2*c.w(1,.7),nyaw=6+1.5*c.w(1,2),head=-4+.8*S.get('layh',0)+c.w(1,1.2),hroll=3,out=.06*L,feet=ft(c,FL=(.42*L*fold+0*c.t,0*c.t,0*c.t),FR=(.30*L*fold+0*c.t,0*c.t,0*c.t),BL=(.34*L*fold+0*c.t,0*c.t,0*c.t),BR=(.38*L*fold+0*c.t,0*c.t,0*c.t)),wag=7,wc=1,tyaw=16,tail=8)
        c.floor(q.root,1.)
        # roar
        c=C('roar',2.4); k=c.k; tr=np.sin(2*np.pi*13*c.t)*k((0,0),(.75,0),(.9,1),(1.6,1),(1.8,0))
        q.pose(c,(k((0,0),(.45,-.06),(.8,.05),(1.7,.045),(2.4,0)),k((0,0),(.45,-.12*L),(.8,.0),(1.7,-.02*L),(2.4,0)),0),pitch=k((0,0),(.45,-4),(.8,4),(1.7,3.5),(2.4,0)),sp=k((0,0),(.45,-6),(.8,5),(1.7,4),(2.4,0)),neck=k((0,0),(.45,-20),(.82,16),(1.65,12),(2.4,0))+.7*tr,head=k((0,0),(.45,-14),(.82,14),(1.65,12),(2.4,0))+.6*tr,nyaw=k((0,0),(.8,-6),(1.25,7),(1.7,-3),(2.4,0)),jaw=k((0,0),(.5,4),(.8,34),(1.6,32),(1.95,4),(2.4,0)),feet=ft(c,FL=step(c,.55,.78,.16*L,0,.1*L,(1.85,2.1)),FR=step(c,.6,.83,.05*L,.03*L,.1*L,(1.95,2.2))),tail=k((0,0),(.45,-10),(.85,-22),(1.7,-18),(2.4,0)),wag=12,wc=3)
        # alert, looks, tail
        c=C('alert',1.7); k=c.k; q.pose(c,(k((0,0),(.18,.02),(1.4,.02),(1.7,0)),k((0,0),(.18,.02*L),(1.4,.015*L),(1.7,0)),0),pitch=k((0,0),(.18,2.5),(1.4,2),(1.7,0)),neck=k((0,0),(.16,15),(.3,12),(1.4,12),(1.7,0)),head=k((0,0),(.16,-6),(1.4,-5),(1.7,0)),hyaw=k((0,0),(.35,0),(.5,-13),(.85,-13),(1.0,11),(1.35,11),(1.7,0)),tail=k((0,0),(.2,-20),(1.4,-16),(1.7,0)))
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.6); k=c.k; g=k((0,0),(.35,1),(1.15,1),(1.6,0)); q.pose(c,(0,-.01*L*g,-.012*sd*g),roll=1.5*sd*g,sy=5*sd*g,nyaw=22*sd*k((0,0),(.38,1.06),(.5,1),(1.15,1),(1.6,0)),neck=4*g,hyaw=20*sd*k((0,0),(.3,1.1),(.45,1),(1.12,1),(1.55,0)),hroll=-5*sd*g,tyaw=-14*sd*g)
        c=C('tail_swish',1.6,True); q.pose(c,(0,0,c.w(2,.4,.006)),roll=c.w(2,.2,.8),nyaw=3*c.w(1),wag=46,wc=2,tail=-6)
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.75+.1*h); k=c.k; jz=-sd*.55*L*k((0,0),(.12,-.06),(.34,1),(.5,1),(c.dur,0)); air=k((0,0),(.1,-.35),(.23,1),(.34,0),(.42,-.4),(.56,0)); mv=np.stack([0*c.t,.12*L*np.maximum(air,0),jz],1)
            q.pose(c,(0,.10*L*air,jz),roll=-sd*7*k((0,0),(.12,-1),(.26,1),(.42,-.5),(c.dur,0)),nroll=sd*8*k((0,0),(.26,1),(.5,0)),nyaw=-sd*6*k((0,0),(.3,1),(c.dur,0)),neck=-6*k((0,0),(.3,1),(c.dur,0)),feet={f:mv for f in q.legs},tyaw=sd*24*k((0,0),(.2,1),(.45,-.6),(c.dur,0)))
        c=C('shake',1.5); k=c.k; e=k((0,0),(.3,.0),(.42,1),(1.05,1),(1.3,0)); w_=np.sin(2*np.pi*6.2*(c.t-.3)); w2=np.sin(2*np.pi*6.2*(c.t-.3)-1.1); q.pose(c,(0,-.05*L*k((0,0),(.3,1),(1.1,1),(1.5,0)),0),roll=(6-2.5*h)*e*w2,neck=-12*k((0,0),(.3,1),(1.1,1),(1.5,0)),nroll=(14-6*h)*e*w_,hroll=(16-7*h)*e*np.sin(2*np.pi*6.2*(c.t-.3)+.7),out=.05*L*k((0,0),(.3,1),(1.1,1),(1.5,0)),tyaw=20*e*np.sin(2*np.pi*6.2*(c.t-.3)-2.4))
        c=C('paw_ground',1.6); k=c.k; F=np.zeros((c.n,3)); pw=0*c.t
        for i in range(2):
            u=np.clip((c.t-.25-.5*i)/.5,0,1); F[:,0]+=L*(.24*smooth(u/.32)-.44*smooth((u-.36)/.34)+.20*smooth((u-.72)/.28))*(u>0); F[:,1]+=L*.20*np.sin(np.pi*np.clip(u/.36,0,1))+L*.12*np.sin(np.pi*np.clip((u-.72)/.28,0,1)); pw+=-34*np.sin(np.pi*np.clip(u/.36,0,1))-30*np.sin(np.pi*np.clip((u-.45)/.5,0,1))
        F[:,0]-=np.linspace(0,1,c.n)*0; q.pose(c,(k((0,0),(.25,-.03),(1.3,-.03),(1.6,0)),k((0,0),(.25,-.07*L),(1.3,-.07*L),(1.6,0)),k((0,0),(.22,.035),(1.3,.035),(1.6,0))),pitch=k((0,0),(.25,-3),(1.3,-3),(1.6,0)),neck=k((0,0),(.25,-18),(.6,-22),(.8,-17),(1.1,-22),(1.6,0)),head=k((0,0),(.25,-8),(1.3,-8),(1.6,0)),feet={'FL':F},paw={'FL':pw},tail=-8,wag=20,wc=3,jaw=S.get('snarl',0))
        # the leap across the Circle (the game plays the part in the air, 0.36 to 0.86)
        c=C('pounce',1.28); k=c.k; g=k((0,0),(.26,-1),(.36,0),(.6,1),(.86,0),(.96,-.7),(1.28,0)); hh=(.55-.25*h)*L; A=np.clip((c.t-.36)/.5,0,1); ai=((c.t>.36)&(c.t<.86))*np.sin(np.pi*A)
        pt=k((0,0),(.26,-4),(.40,13),(.6,4),(.80,-13),(.88,-8),(.98,2),(1.28,0)); lift=np.maximum(g,0)*hh
        ff=np.stack([L*k((0,0),(.3,0),(.42,.10),(.55,.05),(.80,.42),(.88,.22),(1.02,.18),(1.2,0)),lift+L*(.42-.1*h)*k((0,0),(.31,0),(.45,1),(.62,.9),(.78,.30),(.87,0)),0*c.t],1); bf=np.stack([L*k((0,0),(.36,0),(.5,-.52),(.66,-.25),(.88,.18),(.98,.1),(1.2,0)),lift+L*k((0,0),(.38,0),(.5,.10),(.68,.34),(.86,.06),(.93,0)),0*c.t],1)
        q.pose(c,(k((0,0),(.26,-.05),(.36,.03),(.86,.03),(1.28,0)),np.where(g<0,g*.22*L,g*hh),0),pitch=pt,sp=k((0,0),(.26,-8),(.42,9),(.62,3),(.84,-9),(1.0,2),(1.28,0))*(1.1-.8*h),neck=k((0,0),(.26,-10),(.42,10),(.84,8),(.98,-10),(1.28,0)),head=k((0,0),(.26,4),(.84,-6),(1.28,0)),jaw=k((0,0),(.4,4),(.75,30),(.86,3),(1.1,0)),feet={'FL':ff,'FR':ff*np.array([.86,1,1]),'BL':bf,'BR':bf*np.array([.88,1,1])},paw={'FL':-46*ai*(1-A),'FR':-40*ai*(1-A),'BL':-50*ai*(1-.7*A),'BR':-46*ai*(1-.7*A)},tail=k((0,0),(.26,8),(.45,-20),(.8,-8),(.95,14),(1.28,0)))
        if bite=='claw' or S.get('claw'):
            c=C('claw' if bite!='claw' else 'attack',1.2); k=c.k; s=.44; P_=k((0,0),(s-.14,9),(s,-5),(s+.12,-4),(c.dur,0)); 
            fr=np.stack([L*k((0,0),(s-.16,.02),(s-.05,.30),(s+.03,.62),(s+.14,.40),(s+.34,.22),(s+.55,0)),L*k((0,0),(s-.2,.72),(s-.07,1.0),(s,.55),(s+.05,.16),(s+.14,.02),(s+.36,.10),(s+.5,.06),(s+.55,0)),L*k((0,0),(s-.16,.16),(s-.05,.10),(s+.05,-.38),(s+.16,-.30),(s+.55,0))],1)
            q.pose(c,(k((0,0),(s-.14,-.055),(s,.10),(s+.12,.09),(c.dur,0)),k((0,0),(s-.14,.02*L),(s+.02,-.12*L),(s+.2,-.09*L),(c.dur,0)),k((0,0),(s-.14,-.03),(s,.0),(c.dur,0))),pitch=P_,at=np.array([q.bx,q.hip['BL'][1],0]),yaw=k((0,0),(s-.12,-7),(s+.05,9),(s+.2,7),(c.dur,0)),roll=k((0,0),(s-.12,-5),(s+.05,6),(c.dur,0)),sy=k((0,0),(s-.12,-6),(s+.05,8),(c.dur,0)),neck=k((0,0),(s-.12,8),(s+.04,-8),(c.dur,0)),nyaw=k((0,0),(s-.12,7),(s+.05,-8),(c.dur,0)),jaw=k((0,0),(s-.12,18),(s+.05,26),(s+.3,8),(c.dur,0)),
              feet={'FR':fr,'FL':np.stack([L*k((0,0),(s-.1,0),(s,.10),(s+.4,.10),(s+.55,0)),L*.05*k((s-.1,0),(s-.05,1),(s,0))+L*.05*k((s+.4,0),(s+.47,1),(s+.55,0)),0*c.t],1)},paw={'FR':k((0,0),(s-.16,-55),(s-.04,-20),(s+.04,14),(s+.14,0),(s+.42,-20),(s+.55,0))},tail=k((0,0),(s-.12,-14),(s+.06,12),(c.dur,0)),tyaw=k((0,0),(s-.12,18),(s+.06,-22),(c.dur,0)))
        if S.get('more'): S['more'](q,C,step,ft)
        # bow
        c=C('bow',1.7); k=c.k; g=k((0,0),(.45,1),(1.1,1),(1.7,0)); q.pose(c,(-.03*g,-.16*L*g,0),pitch=-9*g,at=np.array([q.bx,q.hip['BL'][1],0]),neck=-16*k((0,0),(.5,1),(1.1,1),(1.7,0)),head=-14*k((0,0),(.55,1),(1.1,1),(1.7,0)),feet=ft(c,FL=step(c,.1,.36,.2*L,0,.08*L,(1.2,1.5))),tail=-10*g)
        return out
    def make(q,out=None):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,out or f'/home/claude/moves/out/{q.name}.glb'); return cl
leg=lambda *b,paws=None:(list(b[:-1]),b[-1],paws)
A=lambda *n:[f'{i}_Left_Limb_{j}' for i,j in n]; 
L_=lambda i,*j,**k:leg(*[f'{i}_Left_Limb_{x}' for x in j],**k); R_=lambda i,*j,**k:leg(*[f'{i}_Right_Limb_{x}' for x in j],**k)
def gate(c,on,off,ramp=.25): return smooth((c.t-on)/ramp)*(1-smooth((c.t-off)/ramp))
# ---- the Ashen Drake's wings
def drake(q,c):
    k=c.k; n=c.name; d=c.dur; up=fold=curl=0*c.t; sw=0*c.t      # up: the whole wing lifted; fold: drawn back along the body; curl: the outer half
    if n in('idle','alert','look_left','look_right','tail_swish','bow','paw_ground'): up=3+3*np.sin(2*np.pi*2*c.t/d+.5) if c.loop else 3+0*c.t; curl=3*np.sin(2*np.pi*2*c.t/d-.4) if c.loop else 0*c.t
    if n in('walk','trot'): up=c.w(2,1,3.5); fold=4+0*c.t; curl=c.w(2,.2,4)
    if n=='run': up=c.w(1,.6,7)-4; fold=16+0*c.t; curl=c.w(1,-.3,7)
    if n=='attack': up=k((0,0),(.3,30),(.42,-16),(.6,-8),(d,0)); curl=k((0,0),(.33,10),(.48,-22),(.7,-8),(d,0))
    if n=='slam': up=k((0,0),(.2,-8),(.62,40),(.78,42),(.95,-24),(1.1,-10),(d,0)); curl=k((0,0),(.6,8),(.8,16),(1.0,-26),(1.3,0))
    if n=='hit': up=k((0,0),(.1,24),(.3,4),(d,0)); curl=k((0,0),(.14,-16),(.4,4),(d,0))
    if n=='defeat': up=k((0,0),(.18,24),(.6,2),(1.1,-6),(1.3,-22),(d,-25)); curl=k((0,0),(.25,-18),(1.1,8),(1.5,-10)); fold=k((0,0),(1.2,0),(1.8,-8))
    if n=='victory': up=k((0,0),(.2,30),(.42,-14),(.66,34),(.9,-12),(1.4,32),(2.0,30),(d,0)); curl=k((0,0),(.3,10),(.5,-22),(.76,12),(1.0,-20),(1.45,6),(2.0,6),(d,0))
    if n=='spawn': up=k((0,-20),(.35,-20),(.75,42),(1.05,20),(1.3,8),(d,0)); fold=k((0,24),(.35,24),(.7,-4),(1.0,0)); curl=k((0,-24),(.4,-24),(.85,14),(1.2,0))
    if n=='guard': up=10+2*c.w(1); fold=-14+0*c.t; curl=-14+2*c.w(1,.5)
    if n=='rest': up=-14+1.2*c.w(1); fold=14+0*c.t; curl=-6+0*c.t
    if n=='roar' or n=='breath': up=k((0,0),(.45,-10),(.85,34),(d-.6,30),(d,0)); curl=k((0,0),(.5,-14),(.95,10),(d-.6,8),(d,0))
    if n=='shake': up=8*gate(c,.2,1.05)*np.sin(2*np.pi*6.2*c.t); curl=10*gate(c,.2,1.05)*np.sin(2*np.pi*6.2*c.t-1)
    if n.startswith('dodge'): up=k((0,0),(.14,20),(.32,-14),(d,0)); curl=k((0,0),(.18,8),(.4,-16),(d,0))
    if n=='pounce': up=k((0,0),(.26,34),(.5,-26),(.68,22),(.9,-10),(d,0)); curl=k((0,0),(.3,14),(.55,-26),(.75,12),(.95,-12),(d,0))
    if n=='fly': up=6+34*np.cos(2*np.pi*c.t/d); curl=20*np.cos(2*np.pi*c.t/d-1.1); sw=8*np.sin(2*np.pi*c.t/d)
    if n=='glide': up=8+2.5*c.w(1); curl=-4+3*c.w(2,.6)
    if n=='take_off': up=k((0,0),(.3,40),(.55,-32),(.85,42),(1.12,-30),(1.4,40),(d,40)); curl=k((0,0),(.35,18),(.62,-26),(.92,20),(1.2,-24),(1.45,14),(d,12))
    if n=='wing_storm': up=k((0,0),(.3,-10),(.6,46),(.8,-34),(1.0,40),(1.2,-34),(1.45,20),(d,0)); curl=k((0,0),(.6,16),(.86,-30),(1.06,16),(1.28,-28),(d,0)); sw=k((0,0),(.6,-14),(.8,20),(1.0,-12),(1.2,20),(d,0))
    for sg,b in ((1,45),(-1,58)):
        c.rot(f'bone_{b}',X,sg*np.asarray(up)*.45); c.rot(f'bone_{b}',Y,sg*(np.asarray(sw)-np.asarray(fold)*.4)); c.rot(f'bone_{b+1}',X,sg*np.asarray(up)*.55); c.rot(f'bone_{b+2}',X,sg*np.asarray(curl)*.35); c.rot(f'bone_{b+2}',Y,-sg*np.asarray(fold)*.35); c.rot(f'bone_{b+3}',X,sg*np.asarray(curl)*.65)
        for f in (4,7,10): c.rot(f'bone_{b+f}',X,sg*np.asarray(curl)*.3)
def drake_more(q,C,step,ft):
    L=q.L; hang={f:(-46 if f[0]=='F' else -52) for f in q.legs}
    def tuck(c,amt=1.,sway=0): return {f:np.stack([(-.10 if f[0]=='F' else -.42)*L*amt+0*c.t,(.34 if f[0]=='F' else .26)*L*amt+sway*(1 if f[1]=='L' else -1)*.03*L+0*c.t,0*c.t],1) for f in q.legs}
    def air(c,h,**kw): F=tuck(c,sway=c.w(1,.5) if c.loop else 0); b=np.asarray(h); return dict(feet={f:F[f]+np.stack([0*c.t,b+0*c.t,0*c.t],1) for f in F},paw=hang,**kw)
    c=C('fly',.8,True); h=.34+.035*np.cos(2*np.pi*c.t/c.dur+2.6); q.pose(c,(0,h,0),pitch=2+2.2*c.w(1,1.2),neck=-10-3*c.w(1,1.8),head=2*c.w(1,2.4),tail=-6-7*c.w(1,.6),sp=2*c.w(1,.8),**air(c,h))
    c=C('glide',2.4,True); h=.34+.012*c.w(1); q.pose(c,(0,h,0),pitch=-1+c.w(1,.5),roll=4*c.w(1,.2),neck=-8,nyaw=5*c.w(1,.9),head=2,tail=-6,tyaw=8*c.w(1,-.5),**air(c,h))
    c=C('take_off',1.7); k=c.k; h=k((0,0),(.32,-.22*L),(.5,.06),(.8,.16),(1.05,.26),(1.7,.34)); a=smooth((c.t-.46)/.3); F=tuck(c); q.pose(c,(0,h,0),pitch=k((0,0),(.3,-5),(.55,14),(1.1,9),(1.7,2)),neck=k((0,0),(.3,-12),(.6,10),(1.7,-10)),tail=k((0,0),(.3,8),(.6,-18),(1.7,-6)),feet={f:F[f]*a[:,None]+np.stack([0*c.t,np.maximum(h,0)*a,0*c.t],1) for f in F},paw={f:hang[f]*a for f in F})
    c=C('breath',2.3); k=c.k; q.pose(c,(k((0,0),(.55,-.07),(.85,.06),(1.7,.05),(2.3,0)),k((0,0),(.55,-.05*L),(.85,-.10*L),(1.7,-.08*L),(2.3,0)),0),pitch=k((0,0),(.55,6),(.85,-3),(1.7,-2),(2.3,0)),sp=k((0,0),(.55,6),(.85,-3),(2.0,0)),neck=k((0,0),(.55,38),(.7,36),(.86,-34),(1.65,-30),(2.3,0)),head=k((0,0),(.55,-16),(.72,-14),(.88,22),(1.65,18),(2.3,0)),nyaw=k((0,0),(.8,0),(1.0,-15),(1.55,17),(1.8,8),(2.3,0))+1.2*np.sin(2*np.pi*14*c.t)*gate(c,.85,1.55),feet=ft(c,FL=step(c,.62,.84,.22*L,0,.1*L,(1.75,2.0)),FR=step(c,.66,.88,.10*L,0,.1*L,(1.85,2.1))),tail=k((0,0),(.55,12),(.9,-14),(1.7,-10),(2.3,0)))
    c=C('wing_storm',1.8); k=c.k; q.pose(c,(k((0,0),(.6,-.04),(.8,.03),(1.0,-.02),(1.2,.03),(1.8,0)),k((0,0),(.35,-.12*L),(.6,.03*L),(.82,-.06*L),(1.0,.03*L),(1.22,-.06*L),(1.8,0)),0),pitch=k((0,0),(.6,8),(.82,3),(1.0,8),(1.22,2),(1.8,0)),neck=k((0,0),(.35,-14),(.6,14),(1.2,8),(1.8,0)),head=k((0,0),(.6,8),(1.2,4),(1.8,0)),tail=k((0,0),(.6,-12),(1.8,0)))
# ---- the Thought Eater's trunk and ears
def eater(q,c):
    T=[f'Head_{i}' for i in range(4,11)]; k=c.k; n=c.name; d=c.dur; lp=c.loop; cu=0*c.t; ya=0*c.t      # cu: + curls the raised trunk back over, - lets it down
    if lp: cu=-8+7*c.w(1,.3)+4*c.w(2,1.4); ya=9*c.w(1,1.2)
    if n=='run': cu=-14+9*c.w(1,.6); ya=0*c.t
    if n=='rest': cu=-46+4*c.w(1,.4); ya=10+5*c.w(1,1)
    if n=='guard': cu=26+3*c.w(1); ya=0*c.t
    if n=='attack': cu=k((0,0),(.3,40),(.47,-52),(.62,-40),(d,0))
    if n=='slam': cu=k((0,0),(.5,34),(.8,38),(1.0,-34),(d,0))
    if n=='hit': cu=k((0,0),(.1,-40),(.35,16),(d,0)); ya=k((0,0),(.12,30),(.4,-10),(d,0))
    if n=='defeat': cu=k((0,0),(.2,24),(.8,-20),(1.2,-52),(d,-60)); ya=k((0,0),(1.2,10),(d,24))
    if n in('victory','roar'): cu=k((0,0),(.45,-36),(.85,20),(d-.5,16),(d,0))+3*np.sin(2*np.pi*9*c.t)*gate(c,.9,d-.7)
    if n=='spawn': cu=k((0,-60),(.35,-60),(.8,24),(1.2,-10),(d,0))
    if n=='mind_drain': cu=k((0,0),(.5,30),(.9,-70),(1.9,-64),(2.4,0)); ya=5*np.sin(2*np.pi*1.5*c.t)*gate(c,.9,1.8)
    for i,b in enumerate(T): c.rot(b,Z,np.asarray(cu)/len(T)*(.6+.12*i)); c.rot(b,Y,np.asarray(ya)/len(T))
    e=(10*c.w(3,.4) if lp else 14*np.sin(2*np.pi*2.2*c.t)*k((0,0),(.3,1),(d-.3,1),(d,0)))
    c.rot('bone_28',Y,-e); c.rot('bone_29',Y,e)
def eater_more(q,C,step,ft):
    L=q.L; c=C('mind_drain',2.4); k=c.k; q.pose(c,(k((0,0),(.5,-.05),(.95,.05),(1.9,.045),(2.4,0)),k((0,0),(.5,.01),(.95,-.05*L),(1.9,-.05*L),(2.4,0)),0),pitch=k((0,0),(.5,4),(.95,-2),(2.4,0)),neck=k((0,0),(.5,14),(.95,-6),(1.9,-5),(2.4,0)),head=k((0,0),(.5,6),(.95,-3),(2.4,0)),feet=ft(c,FL=step(c,.65,.9,.2*L,0,.1*L,(1.95,2.2))),tail=k((0,0),(.6,-14),(2.4,0)))
def lynx(q,c): pass
def ram(q,c): pass
QUADS={
 'boulderox':dict(heavy=1.,attack='ram',spine=['Spine_1','Spine_2'],neck=['Spine_3'],head=['Head_0'],headmax=30,tail=['bone_28','bone_29','bone_30','bone_31'],FL=L_(0,0,1,2),FR=R_(0,1,2,3),BL=L_(1,0,1,2),BR=R_(1,1,2,3),wag=22),
 'shieldhound':dict(heavy=.45,attack='bite',spine=['Spine_0'],neck=['Head_0','Head_1'],head=['Head_2'],headmax=45,tail=['bone_32','Tail_0','Tail_1','bone_35','bone_36'],FL=L_(0,0,1,2),FR=R_(0,0,1,2),BL=L_(1,0,1,2,3),BR=leg('bone_26','1_Right_Limb_0','1_Right_Limb_1','1_Right_Limb_2'),fall='side',wag=26),
 'burrowmole':dict(heavy=.7,attack='claw',spine=['0_Left_Limb_1'],neck=['Head_1'],headmax=12,FL=leg('bone_14','bone_15','bone_16'),FR=leg('bone_26','bone_27','bone_28'),BL=leg('bone_2','bone_3','bone_4'),BR=R_(0,1,2,3),stub=('BL','BR'),step={'BL':.5,'BR':.5},lay=8),
 'brassback':dict(heavy=1.,attack='ram',neck=['Head_0'],head=['Head_1'],headmax=26,FL=leg('bone_3','0_Left_Limb_0','0_Left_Limb_1','0_Left_Limb_2',paws=['0_Left_Limb_2','bone_7','bone_8']),FR=leg('bone_22','0_Right_Limb_0','bone_24',paws=['bone_24','0_Right_Limb_1']),BL=L_(1,0,1,2,3,paws=['1_Left_Limb_3','bone_13','bone_14','bone_15']),BR=leg('Spine_0','1_Right_Limb_0','1_Right_Limb_1','1_Right_Limb_2',paws=['1_Right_Limb_2','bone_19','bone_20']),stub=('FL','FR','BL','BR'),lay=12),
 'blightrat':dict(heavy=.1,attack='bite',spine=['Spine_0','Spine_1'],neck=['Head_0'],jaw=['bone_35'],jaw0=7,jawk=.8,headmax=40,tail=['Tail_0','Tail_1','Tail_2','Tail_3'],FL=L_(0,1,2,3,4),FR=R_(0,1,2,3,4),BL=L_(1,0,1,2,3),BR=R_(1,0,1,2,3),fall='side',wag=34,lay=10,snarl=9),
 'mossling':dict(heavy=.35,attack='ram',FL=L_(0,0,1,2),FR=R_(0,0,1,2),BL=L_(1,0,1,2),BR=R_(1,0,1,2),soft=[['bone_13','bone_14','bone_15']],hop=3.2,softk=(.16,.24,0.,.8,.8),stub=('FL','FR','BL','BR'),lay=8),
 'voltlynx':dict(heavy=.15,attack='claw',spine=['Spine_1','Head_0'],neck=['Head_1'],jaw=['bone_7'],jaw0=4,jawk=.6,headmax=38,tail=['bone_48','bone_49','bone_50','bone_51'],FL=L_(0,0,1,2),FR=R_(0,0,1,2),BL=L_(1,0,1,2,3),BR=R_(1,0,1,2,3),fall='side',wag=30,snarl=6,fold3=('BL','BR')),
 'thunder_ram':dict(heavy=.6,attack='ram',spine=['Spine_1','Spine_2'],neck=['Head_0'],head=['Head_1'],headmax=24,tail=['bone_27','bone_28','bone_29','bone_30'],FL=leg('Spine_3','0_Left_Limb_0','0_Left_Limb_1','0_Left_Limb_2'),FR=leg('bone_7','0_Right_Limb_0','0_Right_Limb_1','0_Right_Limb_2'),BL=leg('bone_17','1_Left_Limb_0','1_Left_Limb_1','1_Left_Limb_2'),BR=leg('bone_22','1_Right_Limb_0','1_Right_Limb_1','1_Right_Limb_2'),wag=14),
 'sparkkit':dict(heavy=0.,attack='bite',spine=['Spine_1','Spine_2'],neck=['Head_0'],head=['Head_1'],jaw=['bone_21'],headmax=40,tail=['bone_62','Tail_0','Tail_1','Tail_2','Tail_3'],FL=L_(0,0,1,2),FR=R_(0,0,1,2),BL=L_(1,0,1,2,3),BR=R_(1,0,1,2,3),fall='side',wag=34),
 'thought_eater':dict(heavy=.75,attack='ram',spine=['Spine_1','Spine_2'],neck=['Head_0','Head_1'],head=['Head_2'],headmax=26,tail=['bone_4','1_Right_Limb_0','1_Right_Limb_1','1_Right_Limb_2','1_Right_Limb_3'],FL=L_(0,0,1,2,3),FR=R_(0,0,1,2,3),BL=L_(1,0,1,2),BR=leg('bone_1','bone_2','bone_3'),extra=eater,more=eater_more,wag=30),
 'hearth_salamander':dict(heavy=.8,attack='ram',sprawl=True,neck=['Head_0'],headmax=11,tail=['bone_2','bone_3','bone_4','Tail_0'],FL=L_(0,0,1,2,3),FR=leg('Spine_1','0_Right_Limb_0','0_Right_Limb_1','0_Right_Limb_2'),BL=L_(1,0,1,2,3),BR=leg('bone_37','1_Right_Limb_0','1_Right_Limb_1','1_Right_Limb_2'),wag=40,lay=6),
 'ashen_drake':dict(heavy=.45,attack='bite',spine=['Spine_1','Spine_2'],neck=['Head_0','Head_1','Head_2','Head_3'],head=['Head_4'],headmax=120,tail=['Tail_0','Tail_1','Tail_2','Tail_3','Tail_4'],FL=L_(0,1,2,3),FR=R_(0,0,1,2),BL=L_(1,0,1,2,3),BR=R_(1,0,1,2,3),extra=drake,more=drake_more,wag=34,lay=104,layh=42),
}
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or QUADS:
        t=time.time(); q=Quad(n,QUADS[n]); print(n,'leg',round(q.L,3),'belly',round(q.belly,3)); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
