"""person.py: moves for creatures that stand like people (Tripo's two-legged bones). Each has a way of fighting and carrying itself."""
from engine import *
SG={'L':-1,'R':1}
class Person:
    def __init__(q,name,sp):
        q.name=name; q.sp=sp; q.r=r=Rig(f'/home/claude/moves/src/{name}.glb'); P=r.pos; q.h=sp.get('heavy',.5); q.hipz=P['Hip'][2]
        q.foot={s:P[f'{s}_Foot'].copy() for s in 'LR'}; q.th=np.linalg.norm(P['L_Calf']-P['L_Thigh']); q.ca=np.linalg.norm(P['L_Foot']-P['L_Calf']); q.L=P['L_Thigh'][1]-P['L_Foot'][1]; q.ank=P['L_Foot'][1]; q.piv=P['Hip'].copy(); q.piv[2]=q.hipz
        q.reach=q.th+q.ca; q.S1=lambda drop:2*.9*np.sqrt(max(q.reach**2-(q.L-drop)**2,1e-4)); q.toe={}
        for s in 'LR':
            v=r.V[r.held([f'{s}_Foot',f'{s}_ToeBase'],.5)]; lo=v[v[:,1]<.03]; q.toe[s]=(np.array([np.percentile(lo[:,0],95)-q.foot[s][0],-q.foot[s][1],0]),np.array([np.percentile(lo[:,0],5)-q.foot[s][0],-q.foot[s][1],0]))
        q.low={}
        for s in 'LR':
            v=r.V[r.held([f'{s}_Foot',f'{s}_ToeBase'],.5)]-q.foot[s]; q.low[s]=-np.percentile(qrot(qaa(Z,-74.),v)[:,1],1)
        q.legm=r.held([b for s in 'LR' for b in r.below(f'{s}_Thigh')],.3)
    def pose(q,c,*a,**k):
        up=q._pose(c,*a,**k)
        if up is not None: q._pose(c,*a,**k,_up=up)
        return c
    def _pose(q,c,d=(0,0,0),lean=0,yaw=0,roll=0,sp=0,sy=0,sr=0,neck=0,nyaw=0,nroll=0,L=(0,0,0),R=(0,0,0),hL=0,hR=0,hold=None,plant=None,feet={},paw={},fyaw={},w=1.,fist=0,at=None,keep=True,_up=0.):
        """lean/sp: forwards; neck: up; L/R arms: (swing forwards, out from the side, bend of the elbow)"""
        S=q.sp; c.R={}; c.M={}; c.log=[]; A=np.asarray; d=(d[0],A(d[1])+_up,d[2]); r=q.r
        c.body('BoneRoot',q.piv if at is None else at,d,-A(lean),yaw,roll)
        for b,k in (('Waist',.3),('Spine01',.35),('Spine02',.35)): c.rot(b,Z,-A(sp)*k); c.rot(b,Y,A(sy)*k); c.rot(b,X,A(sr)*k)
        for b,k in (('NeckTwist01',.4),('Head',.6)): c.rot(b,Z,A(neck)*k); c.rot(b,Y,A(nyaw)*k); c.rot(b,X,A(nroll)*k)
        for s,(sw,ra,el),hh in (('L',L,hL),('R',R,hR)):
            b0=S.get('arm'+s,S.get('arm',(0,0,0))); g=SG[s]
            c.rot(f'{s}_Clavicle',X,-g*np.clip(A(ra)+b0[1],-30,120)*.18); c.rot(f'{s}_Clavicle',Z,np.clip(A(sw),0,180)*.10)
            c.rot(f'{s}_Upperarm',X,-g*(A(ra)+b0[1])*.85); c.rot(f'{s}_Upperarm',Z,(A(sw)+b0[0])*.92); c.rot(f'{s}_Forearm',Z,A(el)+b0[2]); c.rot(f'{s}_Hand',Z,hh)
            if np.abs(fist).max()>0 and s in S.get('fists','LR'):
                for f in ('Index','Mid','Ring','Pinky'):
                    for i in (1,2,3): c.rot(f'{s}_{f}{i}',X,-g*A(fist)*.45*-1 if S.get('palmdown') else A(0)*c.t); c.rot(f'{s}_{f}{i}',Z,A(fist)*(0 if S.get('palmdown') else .5))
        for s in 'LR':
            pp=np.broadcast_to(A(paw.get(s,0.),float),(c.n,)); fw,hl=q.toe[s]; pv=np.where(pp[:,None]<0,fw,hl); t=q.foot[s]+np.broadcast_to(A(feet.get(s,(0,0,0)),float),(c.n,3))+pv-qrot(qaa(Z,pp),pv)
            c.leg([f'{s}_Thigh',f'{s}_Calf'],f'{s}_Foot',t,pitch=pp,yaw=fyaw.get(s,0.),weight=w,bias=[16,-30])
        if hold is not None or plant is not None:
            if plant is not None:
                c.fk(); c.R.pop('R_Upperarm',0); c.R.pop('R_Forearm',0); c.leg(['R_Upperarm','R_Forearm'],'R_Hand',r.pos['R_Hand']+np.broadcast_to(A(plant,float),(c.n,3)),bias=[-14,30],pitch=(hold or (0,0,0))[0],yaw=(hold or (0,0,0))[1],roll=(hold or (0,0,0))[2])
            else:
                c.fk(); hp,hy,hr=[np.broadcast_to(A(v,float),(c.n,)) for v in hold]; c.R['R_Hand']=qmul(qinv(c.Wq['R_Forearm']),qmul(qaa(Y,hy),qmul(qaa(Z,hp),qaa(X,hr))))
        if S.get('extra'): S['extra'](q,c)
        if keep and isinstance(_up,float):
            lo=c.verts(~q.legm,step=6)[...,1].min(1); need=np.maximum(.004-lo,0)
            if need.max()>.006: g_=np.exp(-.5*(np.arange(-5,6)/2.)**2); g_/=g_.sum(); n5=np.max([np.roll(np.pad(need,5,mode='edge'),i)[5:-5] for i in(-2,-1,0,1,2)],0); return np.convolve(np.pad(n5,5,mode='edge'),g_,'valid')
        for ch in S.get('soft',[]): c.soft(ch,*S.get('softk',(.2,.3)))
    def gait(q,c,S,D,H,curl,off=(0,.5)):
        F,P={},{}
        for s,p in zip('LR',off):
            u=(c.t/c.dur+p)%1.; st=u<D; v=np.clip((u-D)/(1-D),0,1); m=-S/D*(1-D); x=np.where(st,S/2-S*u/D,-S/2*(2*v**3-3*v**2+1)+m*(v**3-2*v**2+v)+S/2*(-2*v**3+3*v**2)+m*(v**3-v**2)); y=np.where(st,0,H*np.sin(np.pi*v**.8)**1.1)
            F[s]=np.stack([x,y,0*x],1); P[s]=np.where(st,14*(1-smooth(u/D/.16))-smooth((u/D-.68)/.32)*curl*.8,-curl*.8*(1-smooth(v/.55))+14*smooth((v-.6)/.4))
        return F,P
    def kneel(q,c,g,both=True,fwd='L'):   # g 0..1: down on the knees (or one knee)
        dy=-(q.L-(q.th+.030-0*q.ank))*g; dy=dy-q.ank*g*.0; F,P={},{}
        dn=-(q.foot['L'][1]+q.L-(q.th*.97+.055+q.sp.get('knee',.04)))*g+0*g
        for s in 'LR':
            if both or s!=fwd: pv=q.toe[s][0]; co=pv-qrot(qaa(Z,-74*g),pv); F[s]=np.stack([-(q.ca*.90)*g,(q.low[s]-q.ank+.004)*g,0*g],1)-co*g[:,None]; P[s]=-74*g
            else: F[s]=np.stack([q.th*.92*g,0*g,0*g],1); P[s]=0*g
        return dn,F,P
    def clips(q):
        h=q.h; L=q.L; T=1+.45*h; S=q.sp; out=[]; st=S.get('style','brawl'); knight=st=='knight'
        C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]
        def step(c,t0,t1,dx=0,dz=0,H=.05,back=None):
            u=np.clip((c.t-t0)/(t1-t0),0,1); s=smooth(u); y=H*np.sin(np.pi*u)
            if back: v=np.clip((c.t-back[0])/(back[1]-back[0]),0,1); s=s-smooth(v); y=y+H*.8*np.sin(np.pi*v)
            return np.stack([dx*s,y,dz*s],1)
        V=lambda c,*v:np.stack([np.broadcast_to(x,(c.n,)) for x in v],1)
        stf=dict(plant=(0,0,0),hold=(0,0,0)) if knight else {}
        carry=lambda c,p=0,y=0,r=0:dict(hold=(p,y,r)) if knight else {}
        # idle
        c=C('idle',4.0,True); b=c.w(2); q.pose(c,(0,-.006*(1+b)-.004,c.w(1,0,.012+.008*h)),roll=c.w(1,.2,.7),sp=1.2*b+1,sy=1.5*c.w(1,.6),neck=1.6*c.w(2,.9)-1,nyaw=6*c.w(1,.4)+2*c.w(3,1),nroll=1.5*c.w(1,1.4),L=(3*c.w(1,2.2)+1.5*c.w(2,.6),1.5*c.w(2,1.),6+2.5*c.w(2,.4)),R=(3*c.w(1,.2)+1.5*c.w(2,.3),1.5*c.w(2,1.),6+2.5*c.w(2,.1)),fist=8+4*c.w(1,.7),**stf)
        # walk
        c=C('walk',1.08*T,True); F,P=q.gait(c,min(.72*L,q.S1(.05*L)),.62,.10*L,34); a=c.w(2,.4); y=c.w(1,1.57)
        q.pose(c,(0,-.045*L+.018*L*a,c.w(1,0.1,-.018-.02*h)),lean=2+1.5*h,roll=c.w(1,.2,-(1.5+2.2*h)),yaw=4*y,sp=2+1.2*c.w(2,1.2),sy=-(8+3*h)*y,sr=c.w(1,.2,(1.+1.5*h)),neck=1+1.2*c.w(2,2.2),nyaw=3.5*y,L=(-(17+4*h)*y,2,14-7*y),R=((9 if knight else 17+4*h)*y,2,14+7*y),feet=F,paw=P,fist=14,**(dict(hold=(-3*y,0,0),plant=V(c,.06*y,.045+.012*a,.0)) if knight else {}))
        # run
        c=C('run',.62*T,True); F,P=q.gait(c,min(1.1*L,q.S1(.10*L)*1.12),.42,.26*L,62-20*h); a=c.w(2,-.9); y=c.w(1,1.57)
        q.pose(c,(0,-.10*L+.055*L*a,c.w(1,.1,-.014)),lean=12+3*h,roll=c.w(1,.2,-2.5*h-1),yaw=6*y,sp=6+2*a,sy=-13*y,neck=10+2*c.w(2,.6),nyaw=6*y,L=(-(34-6*h)*y+4,6,52-14*y),R=((12 if knight else 34-6*h)*y+4,6,(40 if knight else 52)+14*y),feet=F,paw=P,fist=40,**carry(c,-38+4*a,0,-6))
        # attacks
        def slam(n):
            c=C(n,1.6+.2*h); k=c.k; s=.72+.08*h; d=c.dur
            q.pose(c,(k((0,0),(s-.3,-.05),(s,.10*L*2.2),(s+.3,.09*L*2.2),(d,0)),k((0,0),(.22,-.10*L),(s-.22,.01),(s,-.30*L),(s+.1,-.33*L),(s+.45,-.28*L),(d,0)),0),lean=k((0,0),(s-.22,-9),(s,16),(s+.12,18),(s+.45,14),(d,0)),sp=k((0,0),(.2,8),(s-.2,-16),(s,34),(s+.1,38),(s+.45,30),(d,0)),neck=k((0,0),(.2,-8),(s-.2,16),(s,-4),(s+.14,14),(s+.45,10),(d,0)),
                L=(k((0,0),(.2,-14),(s-.2,158),(s-.1,160),(s,44),(s+.1,30),(s+.45,28),(d,0)),k((0,0),(s-.2,-6),(s,-14),(s+.45,-12),(d,0)),k((0,0),(.25,30),(s-.2,58),(s-.08,46),(s,8),(s+.45,10),(d,0))),R=(k((0,0),(.2,-14),(s-.2,158),(s-.1,160),(s,44),(s+.1,30),(s+.45,28),(d,0)),k((0,0),(s-.2,-6),(s,-14),(s+.45,-12),(d,0)),k((0,0),(.25,30),(s-.2,58),(s-.08,46),(s,8),(s+.45,10),(d,0))),
                feet={'R':step(c,s-.26,s-.02,.44*L,0,.16*L,(d-.5,d-.12))},paw={'L':k((0,0),(s-.12,0),(s,-26),(s+.45,-24),(d-.3,0))},fist=k((0,0),(.3,60),(s+.4,60),(d,0)))
        def punch(n):
            c=C(n,1.15+.2*h); k=c.k; s=.40+.08*h; d=c.dur
            q.pose(c,(k((0,0),(s-.14,-.05),(s,.09),(s+.14,.08),(d,0)),k((0,0),(s-.12,-.08*L),(s,-.12*L),(s+.2,-.10*L),(d,0)),0),lean=k((0,0),(s-.12,-4),(s,9),(s+.15,8),(d,0)),yaw=k((0,0),(s-.12,-16),(s,20),(s+.14,22),(d,0)),sy=k((0,0),(s-.12,-26),(s,26),(s+.12,30),(s+.35,14),(d,0)),neck=k((0,0),(s,4),(d,0)),nyaw=k((0,0),(s-.12,34),(s,-36),(s+.14,-40),(d,0)),
                R=(k((0,0),(s-.14,-46),(s-.05,-10),(s,82),(s+.1,92),(s+.28,60),(d,0)),k((0,0),(s-.14,22),(s,-10),(s+.2,-14),(d,0)),k((0,0),(s-.14,96),(s-.05,80),(s,6),(s+.1,4),(s+.35,40),(d,0))),L=(k((0,0),(s-.12,40),(s,-26),(s+.2,-22),(d,0)),k((0,0),(s-.12,4),(s,14),(d,0)),k((0,0),(s-.12,70),(s,64),(d,0))),
                feet={'L':step(c,s-.2,s-.03,.40*L,0,.10*L,(d-.42,d-.1))},paw={'R':k((0,0),(s-.1,0),(s,-32),(s+.3,-26),(d-.2,0))},fist=k((0,0),(.15,62),(s+.4,60),(d,0)))
        def lash(n):       # one long arm whipped across
            c=C(n,1.3); k=c.k; s=.48; d=c.dur
            q.pose(c,(k((0,0),(s-.16,-.04),(s,.07),(s+.2,.06),(d,0)),k((0,0),(s-.16,-.06*L),(s,-.14*L),(s+.25,-.11*L),(d,0)),0),lean=k((0,0),(s-.14,-5),(s,8),(s+.25,6),(d,0)),yaw=k((0,0),(s-.16,-20),(s+.02,24),(s+.2,28),(d,0)),sy=k((0,0),(s-.14,-30),(s+.02,30),(s+.18,36),(d,0)),nyaw=k((0,0),(s-.16,40),(s+.02,-42),(s+.2,-48),(d,0)),neck=k((0,0),(s,3),(d,0)),
                R=(k((0,0),(s-.15,30),(s-.02,58),(s+.12,74),(s+.3,50),(d,0)),k((0,0),(s-.15,92),(s-.03,50),(s+.05,-18),(s+.2,-34),(d,0)),k((0,0),(s-.15,74),(s-.03,50),(s+.04,2),(s+.3,22),(d,0))),L=(k((0,0),(s-.1,22),(s+.05,-20),(d,0)),k((0,0),(s,16),(d,0)),k((0,0),(s,34),(d,0))),
                feet={'L':step(c,s-.22,s-.04,.34*L,-.03,.10*L,(d-.4,d-.1))},paw={'R':k((0,0),(s-.1,0),(s,-28),(s+.3,-20),(d-.25,0))},fist=k((0,0),(s-.1,30),(s+.05,4),(d,0)))
        def raise_(n):      # hands drawn up from the ground, and what grows with them
            c=C(n,2.2); k=c.k; g=k((0,0),(.5,1),(.8,1),(1.35,0)); u=k((.75,0),(1.35,1),(1.7,1),(2.2,0)); tr=np.sin(2*np.pi*11*c.t)*k((.8,0),(1.0,1),(1.3,1),(1.4,0))
            q.pose(c,(.02*g,-.30*L*g-.02*L*u,0),lean=12*g-5*u,sp=26*g-12*u,neck=-8*g+18*u,L=(38*g+112*u,8*g+30*u,14*g+26*u+1.2*tr),R=(38*g+112*u,8*g+30*u,14*g+26*u-1.2*tr),fist=50*g*(1-u))
        def grasp(n):       # reaching out with both hands and closing them
            c=C(n,1.7); k=c.k; s=.6
            q.pose(c,(k((0,0),(.3,-.04),(s,.09),(1.1,.07),(1.7,0)),k((0,0),(.3,-.05*L),(s,-.16*L),(1.1,-.14*L),(1.7,0)),0),lean=k((0,0),(.3,-6),(s,12),(1.1,9),(1.7,0)),sp=k((0,0),(.3,-8),(s,14),(1.1,8),(1.7,0)),neck=k((0,0),(s,-2),(1.1,6),(1.7,0)),**{a:(k((0,0),(.3,20),(s,84),(.85,88),(1.15,62),(1.7,0)),k((0,0),(.3,46),(s,22),(.8,-22),(1.15,-20),(1.7,0)),k((0,0),(.3,62),(s,4),(.85,26),(1.15,70),(1.7,0))) for a in 'LR'},feet={'R':step(c,.34,.56,.36*L,0,.12*L,(1.25,1.55))},paw={'L':k((0,0),(.45,0),(s,-22),(1.1,-18),(1.4,0))},fist=k((0,0),(.3,0),(s,0),(.9,70),(1.2,70),(1.7,0)))
        def halberd(n,big=False):
            c=C(n,1.75 if big else 1.35); k=c.k; s=.82 if big else .50; d=c.dur; hop=.10*k((s-.36,0),(s-.16,1),(s,0)) if big else 0*c.t
            tilt=k((0,0),(s-.22,34 if not big else 44),(s-.1,30 if not big else 40),(s,-74),(s+.08,-86),(s+.35,-80),(d,0)); 
            q.pose(c,(k((0,0),(s-.18,-.05),(s,.10),(s+.3,.09),(d,0)),k((0,0),(s-.42,-.14*L),(s-.18,.02),(s,-.20*L),(s+.3,-.17*L),(d,0))+hop,0),lean=k((0,0),(s-.16,-7),(s,12),(s+.3,9),(d,0)),yaw=k((0,0),(s-.16,-18),(s,14),(s+.3,10),(d,0)),sy=k((0,0),(s-.16,-20),(s,18),(s+.3,12),(d,0)),sp=k((0,0),(s-.16,-10),(s,18),(s+.3,12),(d,0)),neck=k((0,0),(s-.16,6),(s,2),(d,0)),nyaw=k((0,0),(s-.16,30),(s,-24),(d,0)),
                R=(k((0,0),(s-.18,112 if not big else 140),(s-.08,108 if not big else 138),(s,58),(s+.08,46),(s+.35,44),(d,0)),k((0,0),(s-.18,16),(s,-12),(s+.35,-8),(d,0)),k((0,0),(s-.18,58),(s-.06,46),(s,4),(s+.35,12),(d,0))),L=(k((0,0),(s-.18,96 if big else 48),(s,30 if big else -30),(s+.35,26 if big else -22),(d,0)),k((0,0),(s-.18,-14 if big else 6),(s,-10 if big else 26),(d,0)),k((0,0),(s-.18,66),(s,20),(d,0))),
                hold=(tilt,k((0,0),(s-.18,-14),(s,6),(d,0)),k((0,0),(s-.18,-14),(s,0),(d,0))),feet={'L':step(c,s-.24,s-.02,.42*L,0,.14*L,(d-.42,d-.1))+V(c,0,hop,0),'R':V(c,0,hop,0)},paw={'R':k((0,0),(s-.1,0),(s,-30),(s+.35,-24),(d-.3,0))})
        for f,n in S['attacks']: {'slam':slam,'punch':punch,'lash':lash,'raise':raise_,'grasp':grasp,'halberd':halberd,'judge':lambda n:halberd(n,True)}[f](n)
        # stomp
        c=C('stomp',1.3+.15*h); k=c.k; s=.62; u=k((0,0),(.2,.1),(.42,1),(.52,1),(s,0)); q.pose(c,(k((0,0),(.4,-.02),(s,.03),(c.dur,0)),k((0,0),(.4,.0),(s,-.14*L),(s+.1,-.10*L),(c.dur,0)),k((0,0),(.38,-.05),(.5,-.05),(s,-.01),(c.dur,0))),roll=k((0,0),(.4,-6),(s,3),(s+.2,0)),lean=k((0,0),(.4,-6),(s,10),(s+.25,5),(c.dur,0)),sp=k((0,0),(.4,-5),(s,14),(s+.2,5),(c.dur,0)),neck=k((0,0),(s,-6),(s+.2,8),(c.dur,0)),L=(k((0,0),(.4,30),(s,-16),(c.dur,0)),k((0,0),(.4,26),(s,34),(c.dur,0)),k((0,0),(.4,50),(s,30),(c.dur,0))),R=(k((0,0),(.4,-20),(s,-10),(c.dur,0)),k((0,0),(.4,30),(s,32),(c.dur,0)),k((0,0),(.4,40),(s,30),(c.dur,0))),feet={'R':V(c,.16*L*k((0,0),(.42,1),(s,1),(.9,1),(1.15,0)),.46*L*u+.06*L*k((.9,0),(1.02,1),(1.15,0)),0)},paw={'R':-26*u},fist=k((0,0),(.3,50),(s+.3,45),(c.dur,0)),**(dict(hold=(0,0,-8*u),plant=V(c,0,0,.0)) if knight else {}))
        # hit
        c=C('hit',.72+.12*h); k=c.k; a=1.2-.45*h
        q.pose(c,(k((0,0),(.09,-.07*a),(.22,-.06*a),(c.dur,0)),k((0,0),(.1,-.05*L),(.25,-.11*L*a),(c.dur,0)),k((0,0),(.12,.02),(c.dur,0))),lean=k((0,0),(.09,-9*a),(.28,4),(c.dur,0)),yaw=k((0,0),(.1,-10*a),(c.dur,0)),sp=k((0,0),(.08,-13*a),(.26,12*a),(c.dur,0)),sy=k((0,0),(.1,-14*a),(.35,-4),(c.dur,0)),neck=k((0,0),(.07,20*a),(.24,-14*a),(.45,2),(c.dur,0)),nyaw=k((0,0),(.09,-18*a),(.3,-6),(c.dur,0)),
            L=(k((0,0),(.1,34*a),(.3,14),(c.dur,0)),k((0,0),(.1,30*a),(.3,10),(c.dur,0)),k((0,0),(.12,40),(c.dur,0))),R=(k((0,0),(.1,24*a),(.3,10),(c.dur,0)),k((0,0),(.1,(12 if knight else 36)*a),(.3,8),(c.dur,0)),k((0,0),(.12,40),(c.dur,0))),feet={'R':step(c,.04,.2,-.24*L*a,.02,.08*L,(.42,.66))},**carry(c,k((0,0),(.1,14),(c.dur,0)),0,k((0,0),(.1,-10),(c.dur,0))))
        # guard
        c=C('guard',2.4,True); b=c.w(1); o={'R':V(c,-.16*L,0,.05*L),'L':V(c,.22*L,0,-.05*L)}
        if knight: q.pose(c,(-.01,-.16*L-.008*b,0),lean=4,yaw=-16,sp=4+.8*b,sy=-6,neck=1,nyaw=20+2*c.w(2),R=(52+1.5*b,14,64),L=(50+1.5*b,-18,72),hold=(-12+b,0,-34),feet=o)
        else: q.pose(c,(-.02,-.17*L-.010*b,0),lean=6,yaw=-8,sp=10+b,neck=-2,nyaw=8+2*c.w(2),L=(66+2*b,2-8,98+2*c.w(1,.5)),R=(58+2*b,2-6,98+2*c.w(1,.2)),feet=o,fist=62)
        # defeat: back a step, the knees go, and it folds down over them
        c=C('defeat',2.5); k=c.k; g=k((0,0),(.35,.0),(.8,1),(2.5,1)); dn,F,P=q.kneel(c,g); 
        jolt=k((.78,0),(.86,1),(1.0,0)); tl=k((0,0),(.8,-6),(1.5,-37),(1.65,-34),(2.5,-35)); r_=q.r.pos['R_Hand'][1]-.004; F['R']=F['R']+step(c,.06,.24,-.18*L,.02,.07*L,(.34,.6))
        q.pose(c,(k((0,0),(.14,-.06),(.5,-.03),(.85,.02),(1.5,.05)),dn-.012*jolt+k((0,0),(1.0,0),(1.5,-.12*L*S.get('slump',1.)),(2.5,-.12*L*S.get('slump',1.))),0),lean=k((0,0),(.12,-10),(.5,-2),(.86,3),(1.45,14),(2.5,15)),sp=k((0,0),(.11,-14),(.5,8),(.84,-2),(.94,12),(1.5,40),(1.65,37),(2.5,39)),sy=k((0,0),(.12,-12),(1.5,7)),sr=k((0,0),(1.0,0),(1.6,7)),neck=k((0,0),(.09,22),(.5,-12),(.82,12),(.95,-14),(1.5,-34),(2.5,-36)),nroll=k((0,0),(1.0,0),(1.7,9)),
            L=(k((0,0),(.12,34),(.5,8),(.86,-8),(1.5,36),(2.5,38)),k((0,0),(.12,34),(.6,12),(.88,18),(1.5,-2)),k((0,0),(.14,40),(.6,10),(1.5,8))),R=(k((0,0),(.12,28),(.5,6),(.86,-8),(1.5,34),(2.5,36)),k((0,0),(.12,20 if knight else 38),(.6,8),(.88,16),(1.5,-2)),k((0,0),(.14,40),(.6,10),(1.5,8))),feet=F,paw=P,fist=k((0,0),(1.0,10),(1.6,24)),**(dict(plant=V(c,k((0,0),(.8,.08),(1.6,.13)),r_*(np.cos(np.radians(tl))-1),0),hold=(tl,0,0)) if knight else {}))
        # rest: down on one knee, breathing
        c=C('rest',4.4,True); b=c.w(1); dn,F,P=q.kneel(c,np.ones(c.n),both=False); q.pose(c,(.01,dn-.004*(1+b),0),lean=5,sp=14+1.6*b,neck=-20+1.5*c.w(1,.6),nroll=2,L=(36 if not knight else 26,-5,26),R=(16+b,4,20) if not knight else (0,0,0),feet=F,paw=P,fist=30,**(dict(plant=V(c,.10,.004,0),hold=(0,0,0)) if knight else {}))
        # spawn: from the knee, up, and open
        c=C('spawn',2.0); k=c.k; g=k((0,1),(.4,1),(1.0,0)); dn,F,P=q.kneel(c,g,both=False); F['R']=F['R']+V(c,0,.12*L*k((.55,0),(.78,1),(1.0,0)),0); F['L']=F['L']+V(c,0,.05*L*k((.75,0),(.88,1),(1.02,0)),0); o=k((.7,0),(1.15,1),(1.45,.9),(2.0,0))
        q.pose(c,(0,dn,0),lean=k((0,8),(.4,8),(1.05,-3),(1.4,-2),(2.0,0)),sp=k((0,30),(.4,30),(1.05,-11),(1.45,-9),(2.0,0)),neck=k((0,-34),(.45,-34),(1.1,14),(1.45,10),(2.0,0)),L=(k((0,40),(.4,40),(1.1,-12),(2.0,0)),36*o,40*o+k((0,30),(.8,0))),R=(k((0,30),(.4,30),(1.1,-12),(2.0,0)),(6 if knight else 36)*o,40*o+k((0,30),(.8,0))),feet=F,paw=P,fist=60*o,**(dict(plant=V(c,.05*k((0,1),(.5,1),(1.1,0)),.0,0),hold=(0,0,0)) if knight else {}))
        # victory
        c=C('victory',2.6); k=c.k; d=2.6
        if knight: q.pose(c,(0,k((0,0),(.3,-.10*L),(.7,.01),(2.0,.01),(d,0)),0),sp=k((0,0),(.3,7),(.7,-8),(2.0,-7),(d,0)),neck=k((0,0),(.3,-8),(.75,16),(2.0,14),(d,0)),yaw=k((0,0),(.7,-6),(2.0,-6),(d,0)),R=(k((0,0),(.3,20),(.72,132),(.95,126),(1.15,134),(2.0,130),(d,0)),k((0,0),(.72,22),(2.0,22),(d,0)),k((0,0),(.3,50),(.72,14),(2.0,16),(d,0))),L=(k((0,0),(.7,-6),(2.0,-6),(d,0)),k((0,0),(.7,20),(2.0,20),(d,0)),k((0,0),(.7,30),(2.0,30),(d,0))),hold=(k((0,0),(.3,6),(.72,-4),(d,0)),0,k((0,0),(.72,8),(2.0,8),(d,0))))
        elif st=='golem':
            bt=lambda t0:k((t0-.12,0),(t0,1),(t0+.16,0)); lf=bt(.62)+bt(1.06); rt=bt(.84)+bt(1.28); up=k((1.4,0),(1.75,1),(2.2,1),(d,0)); g=k((0,0),(.35,1),(1.35,1),(1.55,0)); q.pose(c,(0,-.07*L*g-.02*L*(lf+rt)+.01*up,0),lean=-3*g-4*up,sp=-4*g-9*up+4*(lf+rt),sy=7*(rt-lf),neck=8*g+18*up,L=(44*g+150*up-26*lf,-16*g+8*up,104*g+16*lf+14*up),R=(44*g+150*up-26*rt,-16*g+8*up,104*g+16*rt+14*up),fist=62*np.clip(g+up,0,1),feet={'L':V(c,0,0,-.06*L*k((0,0),(.3,1),(2.2,1),(d,0))),'R':V(c,0,0,.06*L*k((0,0),(.3,1),(2.2,1),(d,0)))})
        elif st=='tree': u=k((0,0),(.8,1),(1.9,1),(d,0)); sw=np.sin(2*np.pi*.9*(c.t-.6))*u; q.pose(c,(0,.0*u,.012*sw),roll=1.5*sw,sr=3*sw,sp=-10*u,neck=14*u,L=(24*u,86*u+4*sw,30*u),R=(24*u,86*u-4*sw,30*u),fist=-6*u)
        else:
            hop=np.maximum(0,np.sin(2*np.pi*(c.t-.3)/.52))*((c.t>.3)&(c.t<1.86)); sq=np.maximum(0,-np.sin(2*np.pi*(c.t-.3)/.52))*((c.t>.3)&(c.t<2.0)); u=k((0,0),(.35,1),(1.9,1),(d,0)); al=np.sin(2*np.pi*(c.t-.3)/1.04)*u; q.pose(c,(0,.17*L*hop-.13*L*sq-.05*L*k((0,0),(.2,1),(.35,0)),0),yaw=8*al,sp=-4*u+6*sq,neck=8*u,L=(118*u+22*al,18*u,44*u-10*al),R=(118*u-22*al,18*u,44*u+10*al),fist=60*u,feet={s:V(c,0,.17*L*hop,0) for s in 'LR'},paw={s:-24*hop for s in 'LR'})
        # roar
        c=C('roar',2.4); k=c.k; o=k((.55,0),(.95,1),(1.65,1),(2.4,0)); g=k((0,0),(.5,1),(.9,0)); tr=np.sin(2*np.pi*12*c.t)*o; q.pose(c,(0,-.14*L*g-.07*L*o,0),lean=8*g-2*o,sp=20*g-13*o,neck=-18*g+20*o+.8*tr,L=(26*g-22*o,-4*g+44*o,40*g+46*o+tr),R=(26*g-22*o,(-4*g+44*o) if not knight else 4*o,40*g+46*o-tr),fist=60*np.clip(o+g,0,1),feet={'L':step(c,.6,.82,0,-.09*L,.08*L,(1.85,2.1)),'R':step(c,.66,.88,0,.09*L,.08*L,(1.95,2.2))},**(dict(plant=(0,0,0),hold=(0,0,0)) if knight else {}))
        # looks, dodges, bow, leap
        c=C('alert',1.7); k=c.k; u=k((0,0),(.2,1),(1.3,1),(1.7,0)); q.pose(c,(0,-.07*L*u,0),sp=-3*u,sy=k((0,0),(.35,0),(.55,10),(.9,10),(1.05,-10),(1.35,-10),(1.7,0)),neck=5*u,nyaw=k((0,0),(.3,0),(.48,26),(.88,26),(1.02,-26),(1.32,-26),(1.7,0)),L=(16*u,8*u,34*u),R=(16*u,8*u,34*u),fist=40*u,**stf)
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.7); k=c.k; g=k((0,0),(.38,1),(1.2,1),(1.7,0)); q.pose(c,(0,0,-.012*sd*g),yaw=3*sd*g,sy=12*sd*g,nyaw=38*sd*k((0,0),(.34,1.06),(.5,1),(1.18,1),(1.65,0)),neck=2*g,nroll=-3*sd*g,**stf)
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.85+.1*h); k=c.k; jz=-sd*.42*L*k((0,0),(.12,-.05),(.36,1),(.54,1),(c.dur,0)); air=k((0,0),(.1,-.4),(.24,1),(.36,0),(.45,-.5),(.6,0)); mv=V(c,0,.10*L*np.maximum(air,0),jz); q.pose(c,(0,.10*L*air-.05*L*k((0,0),(.3,1),(c.dur,0)),jz),roll=-sd*8*k((0,0),(.12,-.7),(.28,1),(.45,-.4),(c.dur,0)),sr=sd*9*k((0,0),(.28,1),(.5,0)),sp=8*k((0,0),(.3,1),(c.dur,0)),L=(12*k((0,0),(.3,1),(c.dur,0)),(34 if sd<0 else 18)*k((0,0),(.26,1),(c.dur,0)),24*k((0,0),(.3,1),(c.dur,0))),R=(12*k((0,0),(.3,1),(c.dur,0)),(6 if knight else 34 if sd>0 else 18)*k((0,0),(.26,1),(c.dur,0)),24*k((0,0),(.3,1),(c.dur,0))),feet={'L':mv,'R':mv},**carry(c))
        c=C('bow',1.9); k=c.k; g=k((0,0),(.55,1),(1.2,1),(1.9,0)); q.pose(c,(-.025*g,-.03*L*g,0),lean=6*g,sp=30*g,neck=-18*g,L=(48*g,-20*g,84*g),R=(-8*g,16*g,10*g),fist=0*g,**stf)
        c=C('pounce',1.3+.1*h); k=c.k; hh=(.46-.18*h)*L; g=k((0,0),(.27,-1),(.38,0),(.62,1),(.88,0),(.98,-.8),(c.dur,0)); lift=np.maximum(g,0)*hh; dy=np.where(g<0,g*.26*L,g*hh)
        ov=k((0,0),(.27,-24),(.5,140),(.7,146),(.88,40),(1.0,30),(c.dur,0)); 
        q.pose(c,(k((0,0),(.27,-.04),(.4,.03),(.88,.03),(c.dur,0)),dy,0),lean=k((0,0),(.27,14),(.45,6),(.7,0),(.88,14),(1.0,14),(c.dur,0)),sp=k((0,0),(.27,18),(.5,-12),(.7,-10),(.88,24),(1.0,24),(c.dur,0)),neck=k((0,0),(.27,-4),(.5,10),(.9,4),(c.dur,0)),L=(ov*(.55 if knight else 1),k((0,0),(.5,6),(.9,-8),(c.dur,0)),k((0,0),(.27,30),(.6,44),(.88,8),(c.dur,0))),R=(ov*(.8 if knight else 1),k((0,0),(.5,6),(.9,-8),(c.dur,0)),k((0,0),(.27,30),(.6,44),(.88,8),(c.dur,0))),feet={'L':V(c,L*k((0,0),(.38,0),(.55,.10),(.88,.24),(1.05,.2),(1.24,0)),lift+L*.26*k((.38,0),(.6,1),(.88,0)),0),'R':V(c,L*k((0,0),(.38,0),(.52,-.34),(.88,-.12),(1.05,-.1),(1.24,0)),lift+L*.20*k((.38,0),(.6,1),(.88,0)),0)},paw={'L':-20*k((.36,0),(.5,1),(.86,0)),'R':-46*k((.34,0),(.48,1),(.86,0))},fist=k((0,0),(.3,60),(1.0,55),(c.dur,0)),**(dict(hold=(k((0,0),(.27,8),(.6,34),(.7,34),(.88,-66),(1.02,-72),(c.dur,0)),0,0)) if knight else {}))
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
PEOPLE={
 'gilded_sentinel':dict(heavy=.35,knee=.065,style='knight',attacks=[('halberd','attack'),('judge','judgement')],slump=.6),
 'elderbark':dict(heavy=1.,knee=.075,style='tree',attacks=[('slam','attack'),('grasp','grasp')]),
 'quarry_golem':dict(heavy=1.,style='golem',attacks=[('punch','attack'),('slam','slam')]),
 'thornwarden':dict(heavy=.6,style='brawl',attacks=[('lash','attack'),('raise','wild_growth'),('punch','punch')]),
}
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or PEOPLE:
        t=time.time(); q=Person(n,PEOPLE[n]); print(n,'leg',round(q.L,3)); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
