"""hover.py: moves for creatures that never touch the ground: Emberwisp, Lantern Moth and Bloomsprite."""
from engine import *
def kit(c):
    return c.k,(lambda *v:np.stack([np.broadcast_to(x,(c.n,)) for x in v],1))
class Hover:
    def __init__(q,name,sp): q.name=name; q.sp=sp; q.r=Rig(f'/home/claude/moves/src/{name}.glb'); q.piv=np.array(sp['piv'],float)
    def pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,sp=0,head=0,hyaw=0,hroll=0,L=(0,0,0),R=(0,0,0),flap=None,legs=(0,0),calm=1.,fly=1.):
        """d is from the hovering height; fly 0 brings it down to where it stood; arms: (up, forwards, bend)"""
        S=q.sp; A=np.asarray; c.R={}; c.M={}; c.log=[]; hy=S['high']*A(fly); c.body(S['root'],q.piv,(d[0],A(d[1])+hy,d[2]),pitch,yaw,roll)
        for b in S.get('head',[]): n=len(S['head']); c.rot(b,Z,A(head)/n); c.rot(b,Y,A(hyaw)/n); c.rot(b,X,A(hroll)/n)
        for b,k in S.get('spine',[]): c.rot(b,Z,A(sp)*k)
        for s,(up,fw,be) in (('L',L),('R',R)):
            if s not in S.get('arm',{}): continue
            g=1 if s=='L' else -1; b=S['arm'][s]; u0,f0,b0=S.get('arm0',(0,0,0)); c.rot(b[0],X,g*(A(up)+u0)); c.rot(b[0],Y,-g*(A(fw)+f0))
            for x in b[1:2]: c.rot(x,Y,-g*(A(be)+b0))
        F=flap if flap is not None else S['flap']; fr,am,bi=F[:3]; sw=F[3] if len(F)>3 else 0; cyc=max(1,round(fr*c.dur)); ph=2*np.pi*cyc*c.t/c.dur
        for s in 'LR':
            if s not in S.get('wing',{}): continue
            g=1 if s=='L' else -1; W=S['wing'][s]; c.rot(W[0],X,g*(A(bi)+A(am)*np.sin(ph))); c.rot(W[0],Y,g*(A(am)*.28*np.cos(ph)-A(sw)))
            for i,(b,k,lag) in enumerate(W[1]): c.rot(b,X,g*A(am)*k*np.sin(ph-lag))
        if S.get('legs'):
            for s in 'LR': o=.6 if s=='L' else 1.; c.rot(f'{s}_Thigh',Z,A(legs[0])*o+(3*np.sin(2*np.pi*max(1,round(c.dur/2))*c.t/c.dur+(0 if s=='L' else 1.6)))); c.rot(f'{s}_Calf',Z,-A(legs[1])*(1.2-.3*o)); c.rot(f'{s}_Foot',Z,-14-.2*A(legs[1]))
        if S.get('flick'):       # flames never hold still
            for i,ch in enumerate(S['flick']):
                a=(i*2.399)%6.28; n1,n2=(max(1,round(f*c.dur)) for f in (1.3+.17*(i%4),2.6+.3*(i%3)))
                for j,b in enumerate(ch): c.rot(b,X,A(calm)*(5+2.5*j)*np.sin(2*np.pi*n1*c.t/c.dur+a-j*.8)); c.rot(b,Z,A(calm)*((4+2*j)*np.sin(2*np.pi*n2*c.t/c.dur+a*1.7-j*.7)))
        for ch,k in S.get('soft',[]): c.soft(ch,*k)
        return c
    def clips(q):
        S=q.sp; out=[]; f0,a0,b0=S['flap'][:3]; C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]; hi=S['high']; ft=S.get('fast',1.8); wide=S.get('wide',1.)
        for n,d,dr in (('idle',4.0,0.),('hover_sway',3.2,1.)):
            c=C(n,d,True); q.pose(c,(.012*c.w(1,.6),.018*c.w(2),(.02+.05*dr)*c.w(1)),pitch=1.5*c.w(2,.8),roll=-(2+7*dr)*c.w(1,.35),yaw=(4+6*dr)*c.w(1,1.1),sp=6*c.w(1,.2)+3*c.w(2,.6),head=3*c.w(2,1.3),hyaw=6*c.w(1,.1),hroll=3*c.w(1,.9),L=(5*c.w(2,.4),6*c.w(1,.3),8+6*c.w(2,.8)),R=(5*c.w(2,.7),6*c.w(1,1.2),8+6*c.w(2,1.2)),legs=(6+4*c.w(1,.4),16+6*c.w(1,.8)))
        for n,d,ln in (('walk',1.6,9),('run',.8,24)):
            c=C(n,d,True); k=ln/24; q.pose(c,(0,(.012+.012*k)*c.w(1),.01*c.w(1,.8)),pitch=-ln+2*c.w(1,.5),roll=3*c.w(1,.2),sp=-(10+22*k)+7*c.w(1,.9),head=.75*ln,L=(-14*k+6*c.w(1,.3),-26*k,12),R=(-14*k+6*c.w(1,.8),-26*k,12),flap=(f0*(1.1+.5*k),a0*1.1,b0+3,12*k),legs=(-(10+18*k),24+14*k),calm=1+.5*k)
        c=C('attack',1.2); k=c.k; s=.46; q.pose(c,(k((0,0),(s-.14,-.09),(s,.13),(s+.2,.10),(1.2,0)),k((0,0),(s-.14,.05),(s,-.03),(1.2,0)),0),pitch=k((0,0),(s-.14,17),(s,-22),(s+.18,-14),(1.2,0)),yaw=k((0,0),(s-.14,-12),(s,9),(1.2,0)),sp=k((0,0),(s-.14,-26),(s,30),(s+.25,14),(1.2,0)),head=k((0,0),(s-.14,-8),(s,14),(1.2,0)),
            L=(k((0,0),(s-.14,58),(s,6),(s+.3,2),(1.2,0)),k((0,0),(s-.14,-42),(s,78),(s+.16,70),(1.2,0)),k((0,0),(s-.14,46),(s,0),(1.2,8))),R=(k((0,0),(s-.14,58),(s,6),(s+.3,2),(1.2,0)),k((0,0),(s-.14,-42),(s,78),(s+.16,70),(1.2,0)),k((0,0),(s-.14,46),(s,0),(1.2,8))),flap=(f0*1.4,a0*k((0,1),(s,1.35),(1.2,1)),b0+k((0,0),(s-.14,24*wide),(s+.02,-20*wide),(1.2,0)),k((0,0),(s-.14,-10),(s,22),(1.2,0))),legs=(k((0,6),(s-.14,34),(s,-24),(1.2,6)),k((0,16),(s-.14,50),(s,8),(1.2,16))),calm=k((0,1),(s,2.2),(1.2,1)))
        c=C('burst',1.7); k=c.k; g=k((0,0),(.5,1),(.66,0)); o=k((.52,0),(.72,1),(1.15,.9),(1.7,0)); q.pose(c,(0,-.05*g+.07*o,0),yaw=k((0,0),(.45,-24),(.95,340),(1.2,366),(1.7,360)),pitch=-9*g+7*o,sp=26*g-14*o,head=-14*g+14*o,L=(-22*g+34*o,64*g-10*o,66*g+4*(1-g)),R=(-22*g+34*o,64*g-10*o,66*g+4*(1-g)),flap=(f0*1.3,a0*(1-.5*g+.3*o),b0-26*g*wide+18*o*wide,26*g-6*o),legs=(34*g-6*o+6,60*g+10),calm=1+1.8*o)
        c=C('cast',1.9); k=c.k; o=k((0,0),(.55,1),(1.3,1),(1.9,0)); cr=2*np.pi*c.t/.95; q.pose(c,(.02*o,.02*np.sin(cr)*o,0),pitch=-3*o,sp=8*o,head=-6*o+4*np.sin(cr)*o,hroll=5*np.sin(cr*.5)*o,L=((8+16*np.sin(cr))*o,(58+10*np.cos(cr))*o,28*o),R=((8+16*np.sin(cr+np.pi))*o,(58+10*np.cos(cr+np.pi))*o,28*o),flap=(f0,a0*.8,b0+8*o),calm=1+.8*o)
        c=C('hit',.75); k=c.k; q.pose(c,(k((0,0),(.1,-.14),(.3,-.10),(.75,0)),k((0,0),(.1,.02),(.32,-.05),(.75,0)),k((0,0),(.12,.03),(.75,0))),pitch=k((0,0),(.1,26),(.32,-6),(.55,3),(.75,0)),roll=k((0,0),(.1,11),(.35,-5),(.75,0)),yaw=k((0,0),(.12,-16),(.75,0)),sp=k((0,0),(.1,34),(.35,-14),(.75,0)),head=k((0,0),(.08,-16),(.3,10),(.75,0)),L=(k((0,0),(.1,30),(.4,-14),(.75,0)),k((0,0),(.1,46),(.75,0)),0),R=(k((0,0),(.1,30),(.4,-14),(.75,0)),k((0,0),(.1,46),(.75,0)),0),flap=(f0*1.6,a0*k((0,1),(.12,.4),(.4,1.3),(.75,1)),b0+k((0,0),(.1,26*wide),(.3,-8),(.75,0)),k((0,0),(.1,20),(.75,0))),legs=(k((0,6),(.1,40),(.75,6)),k((0,16),(.1,30),(.75,16))),calm=k((0,1),(.12,.3),(.75,1)))
        c=C('guard',2.4,True); q.pose(c,(-.03,-.03+.010*c.w(1),0),pitch=-7+c.w(1,.4),sp=22+3*c.w(1,.5),head=-8+c.w(1,.9),L=(6+2*c.w(1),76,52+3*c.w(2)),R=(-6+2*c.w(1,.5),76,52+3*c.w(2,.4)),flap=(f0,a0*.35,b0-12*wide,30*S.get('wrap',1.)),legs=(34,58),calm=.7)
        c=C('defeat',2.4); k=c.k; dn=k((0,1),(.3,1.1),(.7,.75),(.9,.8),(1.35,0),(2.4,0)); fin=k((0,0),(.7,0),(1.3,1)); q.pose(c,(k((0,0),(.12,-.09),(.6,-.02)),0,k((0,0),(.35,.03),(.65,-.03),(1.3,.02))),fly=dn,pitch=k((0,0),(.12,22),(.45,-8),(.8,6),(1.35,-S.get('fallp',40)),(1.5,-S.get('fallp',40)+4),(2.4,-S.get('fallp',40))),roll=k((0,0),(.14,10),(.4,-14),(.72,12),(1.35,S.get('fallr',14))),yaw=k((0,0),(.7,-10),(1.35,8)),sp=k((0,0),(.12,28),(.8,-6),(1.4,S.get('falls',18))),head=k((0,0),(.1,-12),(.5,8),(1.4,-20)),L=(k((0,0),(.12,30),(.7,14),(1.4,-34)),k((0,0),(.12,40),(1.4,10)),k((0,8),(1.4,20))),R=(k((0,0),(.12,30),(.7,14),(1.4,-34)),k((0,0),(.12,40),(1.4,10)),k((0,8),(1.4,20))),flap=(f0*1.2,a0*k((0,1),(.2,.6),(.5,1.4),(.9,.7),(1.35,.05),(2.4,0)),b0+k((0,0),(.12,20),(.9,6),(1.45,-S.get('droop',22)*wide),(2.4,-S.get('droop',22)*wide)),k((0,0),(1.4,8))),legs=(k((0,6),(.12,30),(1.4,24)),k((0,16),(1.4,50))),calm=k((0,1),(.7,.8),(1.6,.15),(2.4,.08)))
        c.floor(S['root'],smooth((c.t-.95)/.3),soften=1.5)
        c=C('victory',2.4); k=c.k; o=k((0,0),(.3,1),(1.8,1),(2.4,0)); q.pose(c,(.05*np.sin(2*np.pi*c.t/1.2)*o,.10*o+.03*np.sin(2*np.pi*c.t/.6)*o,.05*np.cos(2*np.pi*c.t/1.2)*o),yaw=k((0,0),(.3,-14),(1.25,372),(1.7,358),(2.4,360)),pitch=6*o,roll=6*np.sin(2*np.pi*c.t/1.2)*o,sp=-14*o+10*np.sin(2*np.pi*c.t/.6)*o,head=12*o,L=((54+12*np.sin(2*np.pi*c.t/.4))*o,6*o,14*o),R=((54+12*np.sin(2*np.pi*c.t/.4+1))*o,6*o,14*o),flap=(f0*1.35,a0*1.2,b0+8*o),legs=(6-14*o,16+30*o),calm=1+.9*o)
        c=C('spawn',1.9); k=c.k; rs=k((0,0),(.25,0),(.95,1.25),(1.25,.95),(1.9,1)); o=k((.4,0),(.95,1),(1.3,.8),(1.9,0)); g=k((0,1),(.3,1),(.85,0)); q.pose(c,(0,0,0),fly=rs,yaw=k((0,-230),(.25,-222),(1.0,12),(1.3,-4),(1.9,0)),pitch=-14*g+6*o,sp=44*g-10*o,head=-22*g+12*o,L=(-20*g+42*o,60*g,60*g),R=(-20*g+42*o,60*g,60*g),flap=(f0*1.4,a0*k((0,.15),(.35,.4),(.8,1.4),(1.9,1)),b0-24*g*wide+12*o*wide,24*g),legs=(6+40*g-10*o,16+60*g),calm=k((0,.3),(.8,2.),(1.9,1)))
        c=C('rest',4.4,True); q.pose(c,(0,.010*c.w(1),.01*c.w(1,1)),fly=S.get('restfly',.35),pitch=-5+c.w(1,.3),roll=3*c.w(1,.6),sp=26+3*c.w(1,.5),head=-16+2*c.w(1,.7),hroll=5,L=(-18+2*c.w(1),40,34),R=(-18+2*c.w(1,.4),40,34),flap=(max(.5,f0*.4),a0*.45,b0-8*wide,6),legs=(26,48),calm=.45)
        c=C('flare',1.9); k=c.k; g=k((0,0),(.42,1),(.62,0)); o=k((.45,0),(.72,1),(1.3,1),(1.9,0)); tr=np.sin(2*np.pi*12*c.t)*o; q.pose(c,(0,-.05*g+.04*o,0),pitch=-10*g+9*o+.7*tr,sp=24*g-12*o,head=-14*g+15*o+.6*tr,L=(-14*g+36*o+2*tr,50*g-14*o,44*g),R=(-14*g+36*o-2*tr,50*g-14*o,44*g),flap=(f0*1.5,a0*(1-.4*g+.4*o),b0-16*g*wide+16*o*wide,18*g-8*o),legs=(30*g,50*g+10),calm=1+2.4*o)
        c=C('alert',1.5); k=c.k; o=k((0,0),(.16,1),(1.1,1),(1.5,0)); y=k((0,0),(.4,0),(.55,1),(.8,1),(.95,-1),(1.2,-1),(1.5,0)); q.pose(c,(0,.05*o,0),pitch=5*o,yaw=12*y,sp=-10*o,head=8*o,hyaw=16*y,L=(20*o,10*o,12*o),R=(20*o,10*o,12*o),flap=(f0*1.4,a0*.8,b0+8*o))
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.6); k=c.k; g=k((0,0),(.35,1),(1.1,1),(1.6,0)); q.pose(c,(0,.008*g,-.02*sd*g),yaw=(16 if S.get('head') else 28)*sd*g,hyaw=24*sd*g,roll=5*sd*g,hroll=-6*sd*g,sp=6*g)
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.8); k=c.k; g=k((0,0),(.12,-.08),(.34,1),(.48,1),(.8,0)); v=k((0,0),(.12,-.3),(.24,1),(.42,-.35),(.8,0)); q.pose(c,(0,.03*g,-sd*.24*g),roll=-sd*26*v,yaw=-sd*10*v,sp=14*v,L=(20*g,-10*v,10),R=(20*g,-10*v,10),flap=(f0*1.8,a0*1.2,b0),legs=(6+10*g,16+20*g))
        c=C('pounce',1.2); k=c.k; q.pose(c,(k((0,0),(.28,-.10),(.4,.0),(.85,.05),(1.2,0)),k((0,0),(.28,.06),(.6,-.02),(.85,-.04),(1.2,0)),0),pitch=k((0,0),(.28,18),(.45,-42),(.75,-38),(.92,6),(1.2,0)),sp=k((0,0),(.28,28),(.5,-34),(.8,-26),(.95,22),(1.2,0)),head=k((0,0),(.28,-8),(.5,28),(.8,24),(1.2,0)),L=(k((0,0),(.28,40),(.5,-10),(.8,10),(1.2,0)),k((0,0),(.28,-30),(.5,-36),(.8,70),(.95,60),(1.2,0)),k((0,8),(.28,40),(.8,0),(1.2,8))),R=(k((0,0),(.28,40),(.5,-10),(.8,10),(1.2,0)),k((0,0),(.28,-30),(.5,-36),(.8,70),(.95,60),(1.2,0)),k((0,8),(.28,40),(.8,0),(1.2,8))),flap=(f0*1.9,a0*1.25,b0,k((0,0),(.28,-8),(.5,22),(.85,10),(1.2,0))),legs=(k((0,6),(.28,30),(.5,-32),(.9,20),(1.2,6)),k((0,16),(.5,10),(.9,40),(1.2,16))),calm=1.7)
        c=C('bow',1.7); k=c.k; g=k((0,0),(.5,1),(1.05,1),(1.7,0)); q.pose(c,(0,-.03*g,0),pitch=-20*g,sp=18*g,head=-14*g,L=(-16*g,58*g,40*g),R=(18*g,-24*g,8),legs=(6+24*g,16+34*g))
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
fl=lambda a,b:[f'bone_{i}' for i in range(a,b+1)]
HOVER={
 'emberwisp':dict(root='Root',piv=(.05,.45,0),high=.11,flap=(1.,0,0),spine=[('Spine_0',.2),('bone_3',.35),('bone_4',.45)],arm={'L':['bone_13','bone_14','bone_15'],'R':['bone_16','bone_17','bone_18']},flick=[fl(29,32),['bone_33'],['bone_34'],fl(35,39),fl(40,43),fl(44,47),fl(48,49),['bone_50'],fl(51,53),fl(54,58),fl(59,60),['Tail_0','Tail_1','Tail_2']],soft=[(['bone_3','bone_4','Tail_0','Tail_1','Tail_2','Tail_3'],(.16,.24,0.,.8,.8))],fallp=58,falls=24,fallr=22),
 'lantern_moth':dict(root='Root',piv=(.0,.35,0),high=.12,flap=(2.,26,4),wide=1.,head=['Head_1','Head_2'],spine=[('Spine_0',.5),('Spine_1',.5)],wing={'L':('bone_38',[('bone_39',.22,.6),('bone_40',.28,1.1),('bone_41',.24,1.6),('bone_42',.12,.5)]),'R':('bone_34',[('bone_35',.22,.6),('bone_36',.28,1.1),('bone_37',.24,1.6)])},soft=[([f'Head_{i}' for i in range(3,11)],(.14,.22,0.,.8,.8)),(fl(4,10),(.14,.22,0.,.8,.8)),(fl(26,33),(.14,.25,0.,.6,.8)),(fl(20,25),(.14,.25,0.,.6,.8))],fallp=16,fallr=10,falls=10,droop=26,wrap=.9,restfly=.25),
 'bloomsprite':dict(root='BoneRoot',piv=(.09,.42,0),high=.10,flap=(4.,22,0),wide=.8,head=['NeckTwist01','Head'],spine=[('Waist',-.3),('Spine01',-.3)],legs=True,arm={'L':['L_Upperarm','L_Forearm'],'R':['R_Upperarm','R_Forearm']},arm0=(-38,18,18),wing={'L':('Wing_L',[('Wing_L_Top',.30,.7),('Wing_L_Low',.34,1.1)]),'R':('Wing_R',[('Wing_R_Top',.30,.7),('Wing_R_Low',.34,1.1)])},fallp=62,fallr=16,falls=8,droop=18,wrap=.7,restfly=.2),
}
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or HOVER:
        t=time.time(); q=Hover(n,HOVER[n]); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
