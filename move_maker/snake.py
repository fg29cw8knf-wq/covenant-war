"""snake.py: moves for long bodies: the Riptide Serpent and the Plague Asp on the ground, the Deepmaw Leviathan swimming in the air."""
from engine import *
class Snake:
    def __init__(q,name,sp): q.name=name; q.sp=sp; q.r=Rig(f'/home/claude/moves/src/{name}.glb'); q.piv=np.array(sp['piv'],float)
    def pose(q,c,d=(0,0,0),pitch=0,yaw=0,roll=0,low=0,mid=0,top=0,ny=0,hy=0,hr=0,jaw=0,wave=(8,1,0.),lift=0,curl=0,fly=1.,floor=1.,lag=.8):
        """neck in three parts, + lifts it back, - throws it forward; wave: (size, times round, turn) running down the body"""
        S=q.sp; A=np.asarray; c.R={}; c.M={}; c.log=[]; c.body('Root',q.piv,(d[0],A(d[1])+S.get('high',0)*A(fly),d[2]),pitch,yaw,roll)
        for key,v in (('low',low),('mid',mid),('top',top)):
            n=len(S[key])
            for b in S[key]: c.rot(b,Z,A(v)/n)
        N=S['low']+S['mid']; 
        for i,b in enumerate(N): c.rot(b,Y,A(ny)/len(N))
        for b in S['top']: c.rot(b,Y,A(hy)/len(S['top'])); c.rot(b,X,A(hr)/len(S['top']))
        if S.get('jaw'): c.rot(S['jaw'],Z,-np.abs(A(jaw))*S.get('jawk',1.)+S.get('jaw0',0))
        am,cy,tn=wave; T=S['tail']; n=len(T)
        for i,b in enumerate(T):
            g=(.35+.95*i/n); c.rot(b,Y,A(am)*g*np.sin(2*np.pi*cy*c.t/c.dur-i*S.get('pack',.8))+A(tn)/n); 
            if S.get('swim'): c.rot(b,Z,A(lift)/n+A(am)*.18*np.sin(2*np.pi*cy*c.t/c.dur*1.-i*.7+1))
            else: m_=S.get('liftn',4); c.rot(b,Z,A(lift)*S.get('liftk',1.)*(i>=n-m_)/m_)
        if S.get('extra'): S['extra'](q,c)
        for ch,k in S.get('soft',[]): c.soft(ch,*k)
        if not S.get('swim') and np.max(floor)>0: c.floor('Root',floor,step=5,soften=1.5)
        return c
    def clips(q):
        S=q.sp; out=[]; sw=S.get('swim',False); C=lambda n,d,loop=False:(out.append(Clip(q.r,n,d,loop)),out[-1])[1]; w=S.get('w',9); u=S.get('neckk',1.); tall=S.get('tall',1.)
        c=C('idle',4.0,True); b=c.w(2); q.pose(c,(.008*c.w(1),(.012 if sw else 0)*c.w(1,.3),.012*c.w(1,.4)*(2 if sw else 1)),pitch=(1.6*c.w(1,.9) if sw else 0),roll=(3*c.w(1,.2) if sw else 0),low=u*(3*c.w(1,.2)),mid=u*(-4*c.w(1,.7)+1.5*b),top=u*(3*c.w(1,1.1)+1.2*c.w(2,.4)),ny=u*8*c.w(1,.5),hy=u*(-5*c.w(1,.7)+4*c.w(2,1)),hr=u*3*c.w(1,1.2),jaw=3+3*c.w(2,.2),wave=(w,1 if not sw else 2,0),lift=4*c.w(1))
        c=C('walk',1.6,True); q.pose(c,(0,(.012 if sw else 0)*c.w(1),.02*c.w(1,.6)),yaw=4*c.w(1,.2),low=u*(-9+2*c.w(2)),mid=u*(4+2*c.w(2,.6)),top=u*4,ny=u*8*c.w(1,-.6),hy=u*-6*c.w(1,-.4),wave=(w*1.8,1,0),roll=(4*c.w(1) if sw else 0))
        c=C('run',.9,True); q.pose(c,(0,(.012 if sw else 0)*c.w(1),.03*c.w(1,.6)),yaw=6*c.w(1,.2),low=u*(-26*tall+3*c.w(2)),mid=u*(12*tall+3*c.w(2,.6)),top=u*(12*tall),ny=u*11*c.w(1,-.6),hy=u*-9*c.w(1,-.4),jaw=10,wave=(w*2.5,1,0),roll=(6*c.w(1) if sw else 0),pitch=(-4+2*c.w(1,.5) if sw else 0))
        def strike(n,snap=1):
            c=C(n,1.25); k=c.k; s=.50; q.pose(c,(k((0,0),(s-.14,-.07),(s,.16),(s+.12,.15),(1.25,0)),k((0,0),(s-.14,.03 if sw else 0),(s,-.01),(1.25,0)),0),pitch=k((0,0),(s-.14,10),(s,-7),(1.25,0)) if sw else 0,low=u*k((0,0),(s-.14,30),(s,-44*tall),(s+.14,-40*tall),(1.25,0)),mid=u*k((0,0),(s-.14,16),(s,-14*tall),(s+.14,-10*tall),(1.25,0)),top=u*k((0,0),(s-.14,-34),(s,42*tall),(s+.14,36*tall),(1.25,0)),ny=u*k((0,0),(s-.14,-8),(s,3),(1.25,0)),hr=k((0,0),(s,0),(s+.06,12),(s+.13,-12),(s+.2,8),(s+.32,0)),jaw=k((0,0),(s-.22,10),(s-.05,44),(s+.02,40),(s+.06,2),(s+.4,4),(1.25,3)),wave=(w*k((0,1),(s-.14,1.8),(s,.3),(1.25,1)),1,0),lift=k((0,0),(s-.14,-10),(s+.05,12),(1.25,0)))
        strike('attack')
        c=C('tail_lash',1.45); k=c.k; s=.62; q.pose(c,(k((0,0),(.35,.02),(s,-.03),(1.45,0)),(k((0,0),(.35,.05),(s,-.02),(1.45,0)) if sw else 0),0),yaw=k((0,0),(.36,34),(s,-52),(s+.12,-58),(1.05,-18),(1.45,0)),low=u*k((0,0),(.36,-8),(s,8),(1.45,0)),top=u*k((0,0),(.36,6),(s,-4),(1.45,0)),ny=u*k((0,0),(.36,-22),(s,34),(1.0,14),(1.45,0)),wave=(w*.6,1,k((0,0),(.38,-64),(s+.03,96),(s+.16,104),(1.05,20),(1.45,0))),lift=k((0,0),(.36,-26),(s,-14),(s+.2,4),(1.45,0)),roll=(k((0,0),(.36,-14),(s,18),(1.45,0)) if sw else 0))
        c=C('surge',2.1); k=c.k; o=k((0,0),(.6,1),(1.5,1),(2.1,0)); r_=np.sin(2*np.pi*c.t/.7)*o
        if sw: q.pose(c,(0,.06*o,0),roll=k((0,0),(.35,-20),(1.35,380),(1.7,356),(2.1,360)),pitch=8*o,mid=4*o,jaw=k((0,0),(.6,30),(1.4,30),(2.1,0)),wave=(w*(1+1.8*o),3,0),lift=-20*o)
        else: q.pose(c,(0,0,.03*r_),low=u*14*o,mid=u*10*o,top=u*-16*o,ny=u*24*r_,hy=u*-14*r_,hr=u*8*r_,jaw=k((0,0),(.6,34),(1.5,30),(2.1,3)),wave=(w*(1+1.6*o),3,0),lift=-20*o)
        c=C('hit',.8); k=c.k; q.pose(c,(k((0,0),(.1,-.09),(.3,-.05),(.8,0)),(k((0,0),(.12,-.03),(.8,0)) if sw else 0),0),pitch=(k((0,0),(.1,12),(.35,-5),(.8,0)) if sw else 0),low=u*k((0,0),(.1,20),(.3,-12),(.8,0)),mid=u*k((0,0),(.1,20),(.32,-12),(.8,0)),top=u*k((0,0),(.09,22),(.28,-18),(.8,0)),ny=u*k((0,0),(.12,-24),(.4,-6),(.8,0)),hr=u*k((0,0),(.12,-16),(.8,0)),jaw=k((0,3),(.08,38),(.3,18),(.8,3)),wave=(w*k((0,1),(.15,2.4),(.8,1)),1,0),lift=k((0,0),(.15,-20),(.8,0)))
        c=C('guard',2.4,True); q.pose(c,(-.04,-.01*c.w(1) if sw else 0,0),yaw=(14 if not sw else 0),low=u*(20+1.5*c.w(1)),mid=u*(-4+2*c.w(1,.5)),top=u*(-22+1.5*c.w(1,.9)),ny=u*(-12+3*c.w(1,.4)),jaw=S.get('snarl',8)+3*c.w(2),wave=(w*.6,1,(44 if not sw else 24)),lift=-6)
        c=C('defeat',2.4); k=c.k; fl=S.get('fall',(-74,-34,46)); q.pose(c,(k((0,0),(.12,-.06),(.7,0),(1.3,.03)),(k((0,0),(.4,.04),(1.2,-S.get('high',0)-S.get('sink',0)),(1.32,-S.get('high',0)-S.get('sink',0)+.012),(1.45,-S.get('high',0)-S.get('sink',0))) if sw else 0),0),pitch=(k((0,0),(.12,10),(.7,-7),(1.2,0)) if sw else 0),roll=(k((0,0),(.3,10),(.7,-14),(1.25,S.get('fallr',38))) if sw else k((0,0),(1.0,0),(1.4,4))),low=u*k((0,0),(.12,20),(.45,4),(.65,14),(1.15,fl[0]),(1.28,fl[0]+4),(1.4,fl[0])),mid=u*k((0,0),(.12,22),(.5,-10),(.8,8),(1.2,fl[1]),(1.4,fl[1])),top=u*k((0,0),(.1,24),(.5,-14),(.85,10),(1.2,fl[2]),(1.5,fl[2]-4)),ny=u*k((0,0),(.15,-24),(.5,16),(.8,-10),(1.25,16),(2.4,18)),hr=u*k((0,0),(.9,0),(1.35,20)),jaw=k((0,3),(.1,38),(.6,16),(1.2,24),(1.5,10)),wave=(w*k((0,1),(.2,2.2),(1.0,1.),(1.6,.12),(2.4,0)),2,k((0,0),(1.4,26))),lift=k((0,0),(.2,-20),(1.2,0)))
        c=C('victory',2.5); k=c.k; o=k((0,0),(.4,1),(1.9,1),(2.5,0)); r_=np.sin(2*np.pi*c.t/.83)*o; q.pose(c,(0,(.06*o if sw else 0),.03*r_),pitch=(9*o if sw else 0),roll=(10*r_ if sw else 0),low=u*12*o,mid=u*12*o,top=u*(-10*o+k((.7,0),(1.1,26),(1.7,24),(2.2,0))),ny=u*18*r_,hy=u*-10*r_,hr=u*6*r_,jaw=k((0,3),(.8,6),(1.1,40),(1.7,36),(2.2,3)),wave=(w*(1+o),3,0),lift=-24*o)
        c=C('spawn',2.0); k=c.k; g=k((0,1),(.3,1),(.95,0)); o=k((.6,0),(1.05,1),(1.4,.8),(2.0,0)); q.pose(c,(0,(-.10*g if sw else 0),0),pitch=(-12*g+6*o if sw else 0),yaw=(k((0,-40),(.3,-38),(1.05,6),(2.0,0)) if sw else k((0,-24),(.3,-24),(1.0,4),(2.0,0))),low=u*(fl[0]*.8*g+12*o),mid=u*(fl[1]*g+12*o),top=u*(fl[2]*.9*g-8*o),ny=u*(30*g+10*np.sin(2*np.pi*(c.t-.6)/.7)*o),jaw=k((0,0),(.8,4),(1.1,38),(1.5,26),(2.0,3)),wave=(w*(.4+1.5*o+.6*(1-g)*(1-o)),2,90*g),lift=-12*o)
        c=C('rest',4.6,True); q.pose(c,(0,(-.045+.008*c.w(1) if sw else 0),0),low=u*(fl[0]*.62+2*c.w(1)),mid=u*(fl[1]*.5+1.5*c.w(1,.5)),top=u*(fl[2]*.72+2*c.w(1,.8)),ny=u*22,hr=4,jaw=2+2*c.w(1),wave=(w*.35,1,70 if not sw else 26),lift=2)
        c=C('roar',2.2); k=c.k; g=k((0,0),(.42,1),(.7,0)); o=k((.5,0),(.85,1),(1.5,1),(2.2,0)); tr=np.sin(2*np.pi*13*c.t)*o; q.pose(c,(-.04*g+.05*o,0,0),pitch=(-6*g+8*o if sw else 0),low=u*(18*g-20*o),mid=u*(-10*g+8*o+.8*tr),top=u*(-22*g+22*o+.8*tr),ny=u*8*np.sin(2*np.pi*c.t/1.1)*o,jaw=6*g+44*o,wave=(w*(1+.8*o),2,0),lift=-14*o)
        c=C('alert',1.7); k=c.k; o=k((0,0),(.18,1),(1.3,1),(1.7,0)); y=k((0,0),(.42,0),(.58,1),(.92,1),(1.08,-1),(1.35,-1),(1.7,0)); q.pose(c,(0,.02*o if sw else 0,0),pitch=(4*o if sw else 0),low=u*12*o,mid=u*8*o,top=u*-14*o,ny=u*14*y,hy=u*18*y,yaw=(10*y if sw else 0),wave=(w*(1-.5*o),1,0))
        for sd,n in ((1,'look_left'),(-1,'look_right')):
            c=C(n,1.7); k=c.k; g=k((0,0),(.38,1),(1.2,1),(1.7,0)); q.pose(c,(0,0,0),yaw=(18*sd*g if sw else 0),ny=u*30*sd*g,hy=u*18*sd*g,hr=u*-6*sd*g,low=4*g,top=-4*g,roll=(6*sd*g if sw else 0),wave=(w,1,-24*sd*g))
        for sd,n in ((1,'dodge_left'),(-1,'dodge_right')):
            c=C(n,.85); k=c.k; g=k((0,0),(.12,-.08),(.36,1),(.5,1),(.85,0)); v=k((0,0),(.12,-.4),(.27,1),(.45,-.4),(.85,0)); q.pose(c,(0,(.03*g if sw else 0),-sd*.17*g),roll=(-sd*22*v if sw else 0),low=u*10*g,mid=u*-6*g,ny=-sd*u*16*v,hy=sd*u*12*v,wave=(w*(1+1.4*np.abs(v)),1,sd*40*v))
        c=C('pounce',1.25); k=c.k; q.pose(c,(k((0,0),(.28,-.09),(.4,.0),(.86,.06),(1.25,0)),(k((0,0),(.28,-.03),(.6,.05),(1.25,0)) if sw else .16*k((.34,0),(.60,1),(.86,0))),0),pitch=k((0,0),(.28,-3),(.45,14),(.62,2),(.84,-13),(.96,0),(1.25,0)),low=u*k((0,0),(.28,28),(.5,-34*tall),(.84,-38*tall),(1.25,0)),mid=u*k((0,0),(.28,14),(.5,-6),(.84,-10),(1.25,0)),top=u*k((0,0),(.28,-30),(.5,30*tall),(.84,36*tall),(1.25,0)),jaw=k((0,3),(.4,12),(.74,46),(.86,40),(.92,2),(1.25,3)),wave=(w*k((0,1),(.28,2.2),(.6,1.2),(1.25,1)),2,0),lift=k((0,0),(.28,-8),(.6,-16),(1.25,0)),floor=k((0,1),(.34,1),(.42,0),(.80,0),(.88,1),(1.25,1)))
        c=C('bow',1.8); k=c.k; g=k((0,0),(.5,1),(1.15,1),(1.8,0)); q.pose(c,(0,0,0),pitch=(-10*g if sw else 0),low=u*-24*tall*g,mid=u*-12*tall*g,top=u*-16*g)
        return out
    def make(q):
        cl=q.clips()
        for c in cl: c.fk()
        write(q.r,cl,f'/home/claude/moves/out/{q.name}.glb'); return cl
sk=(.16,.26,0.,.8,.85)
SNAKES={
 'riptide_serpent':dict(piv=(.35,.06,0),low=['bone_2','bone_3','Head_0'],mid=['Head_1','Head_2'],top=['Head_3'],tail=[f'Tail_{i}' for i in range(0,9)],w=9,snarl=0,fall=(-88,-30,58),soft=[(['bone_8','bone_9','bone_10'],sk),(['bone_11','bone_12','bone_13'],sk),(['Head_4','Head_5','Head_6'],sk),(['bone_17','bone_18','bone_19'],sk),(['bone_20','bone_21','bone_22'],sk),(['bone_36','bone_37','bone_38','bone_39'],sk)]),
 'plague_asp':dict(piv=(.37,.05,0),low=['Tail_1','Tail_2','Tail_3'],mid=['Tail_4','Head_0','Head_1','Head_2'],top=['Head_4','Head_5'],jaw=['bone_13'],jaw0=4,jawk=.55,tail=['bone_15','bone_16','bone_17','bone_18'],pack=1.1,liftn=2,liftk=.45,w=11,snarl=16,fall=(-70,-60,70)),
 'deepmaw':dict(swim=True,piv=(0,.13,0),high=.16,low=['bone_3'],mid=['Tail_0'],top=['bone_15'],jaw=['bone_5'],jawk=.55,tail=[f'Spine_{i}' for i in range(1,8)]+['bone_41','bone_42'],w=8,neckk=.42,tall=.6,sink=0.,fallr=26,fall=(-14,-8,0),soft=[([f'bone_{i}' for i in r_],sk) for r_ in (range(43,46),range(46,49),range(49,52),range(52,56),range(56,58),range(58,61),range(61,63))]),
}
if __name__=='__main__':
    import sys,time
    for n in sys.argv[1:] or SNAKES:
        t=time.time(); q=Snake(n,SNAKES[n]); cl=q.make(); b=check(q.r,cl); print(n,len(cl),'moves,',b,'to look at,',round(time.time()-t),'s')
