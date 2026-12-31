"""engine.py: moves for a boned creature, made from code. The creature faces +x, y is up, its left is -z.
Turns are written about the creature's own axes at rest and carried along by whatever is above the bone:
  +Z lifts the nose / swings a leg forward, +Y turns to the left, +X rolls to the right.
Legs are placed by where the foot should be (legs()), soft things (tails, ears, hair) trail behind by a spring (soft())."""
import json,struct,math,numpy as np
from scipy.interpolate import PchipInterpolator
FPS=30
X,Y,Z=np.eye(3)
def qmul(a,b):
    ax,ay,az,aw=np.moveaxis(np.asarray(a,float),-1,0); bx,by,bz,bw=np.moveaxis(np.asarray(b,float),-1,0)
    return np.stack([aw*bx+ax*bw+ay*bz-az*by,aw*by-ax*bz+ay*bw+az*bx,aw*bz+ax*by-ay*bx+az*bw,aw*bw-ax*bx-ay*by-az*bz],-1)
def qinv(q): return np.asarray(q)*np.array([-1,-1,-1,1.])
def qrot(q,v):
    q=np.asarray(q,float); v=np.asarray(v,float); u=q[...,:3]; w=q[...,3:]; t=2*np.cross(u,v); return v+w*t+np.cross(u,t)
def qaa(ax,deg):
    ax=np.asarray(ax,float); h=np.radians(np.asarray(deg,float))/2; return np.concatenate([ax*np.sin(h)[...,None],np.cos(h)[...,None]],-1)
def qbetween(a,b):
    a=a/np.linalg.norm(a,axis=-1,keepdims=True); b=b/np.linalg.norm(b,axis=-1,keepdims=True); w=1+np.sum(a*b,-1,keepdims=True); q=np.concatenate([np.cross(a,b),np.maximum(w,1e-9)],-1); return q/np.linalg.norm(q,axis=-1,keepdims=True)
def qslerp0(q,k):   # part of the way from no turn at all
    q=np.where(q[...,3:]<0,-q,q); a=np.arccos(np.clip(q[...,3],-1,1)); s=np.sin(a); f=np.where(s<1e-6,k,np.sin(a*k)/np.where(s<1e-6,1,s)); return np.concatenate([q[...,:3]*np.asarray(f)[...,None],np.cos(a*k)[...,None]],-1)
def m2q(m):
    m=np.asarray(m)[:3,:3]; t=np.trace(m)
    if t>0: s=math.sqrt(t+1)*2; return np.array([(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,s/4])
    i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=math.sqrt(1+m[i,i]-m[j,j]-m[k,k])*2; q=np.zeros(4); q[i]=s/4; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s; q[3]=(m[k,j]-m[j,k])/s; return q
def smooth(x): x=np.clip(x,0,1); return x*x*(3-2*x)

class Rig:
    def __init__(s,path):
        b=open(path,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; s.j=j=json.loads(b[20:20+n]); o=20+n+8; s.bin=b[o:o+j['buffers'][0]['byteLength']]
        N=j['nodes']; par=[-1]*len(N)
        for i,nd in enumerate(N):
            for c in nd.get('children',[]): par[c]=i
        def loc(nd):
            if 'matrix' in nd: return np.array(nd['matrix'],float).reshape(4,4).T
            m=np.eye(4); q=np.array(nd.get('rotation',[0,0,0,1.])); m[:3,:3]=np.stack([qrot(q,e) for e in np.eye(3)],1)*np.array(nd.get('scale',[1,1,1.])); m[:3,3]=nd.get('translation',[0,0,0]); return m
        W=[None]*len(N)
        def wm(i):
            if W[i] is None: W[i]=(wm(par[i]) if par[i]>=0 else np.eye(4))@loc(N[i])
            return W[i]
        J=j['skins'][0]['joints']; s.node={N[i]['name'].replace('tripo::',''):i for i in J}; s.full={k:N[i]['name'] for k,i in s.node.items()}; nm={i:k for k,i in s.node.items()}
        s.par={k:nm.get(par[i]) for k,i in s.node.items()}; s.pw={k:wm(par[i]) if par[i]>=0 else np.eye(4) for k,i in s.node.items()}
        s.wq={}; s.pos={}; s.scl={}
        for k,i in s.node.items(): m=wm(i); c=np.linalg.norm(m[:3,:3],axis=0); s.scl[k]=c; s.wq[k]=m2q(m[:3,:3]/c); s.pos[k]=m[:3,3].copy()
        s.order=[]; 
        def go(k):
            s.order.append(k)
            for c in s.node:
                if s.par[c]==k: go(c)
        for k in s.node:
            if s.par[k] is None: go(k)
        P=j['meshes'][0]['primitives'][0]; s.V=s.acc(P['attributes']['POSITION']).astype(float); jj=s.acc(P['attributes']['JOINTS_0']).astype(int); ww=s.acc(P['attributes']['WEIGHTS_0']).astype(float)
        if ww.max()>2: ww=ww/(255 if ww.max()<256 else 65535)
        s.JN=[nm[i] for i in J]; s.vj=jj; s.vw=ww/np.maximum(ww.sum(1,keepdims=True),1e-9)
        mesh=[i for i,nd in enumerate(N) if 'mesh' in nd][0]
        # (a skinned mesh ignores its own node: its points are where the bind matrices put them)
        ib=s.acc(j['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1); k=s.JN[0]; m=wm(s.node[k])@ib[0]; s.V=s.V@m[:3,:3].T+m[:3,3]
        s.lo=s.V.min(0); s.hi=s.V.max(0)
    def acc(s,i):
        a=s.j['accessors'][i]; v=s.j['bufferViews'][a['bufferView']]; t={5126:'f4',5125:'u4',5123:'u2',5121:'u1'}[a['componentType']]; c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); w=c*np.dtype(t).itemsize; st=v.get('byteStride') or w
        if st==w: return np.frombuffer(s.bin,t,c*a['count'],o).reshape(-1,c)
        r=np.frombuffer(s.bin,'u1',st*(a['count']-1)+w,o); ix=np.arange(a['count'])[:,None]*st+np.arange(w); return r[ix].copy().view(t).reshape(-1,c)
    def kids(s,k): return [c for c in s.node if s.par[c]==k]
    def below(s,k): return [k]+[x for c in s.kids(k) for x in s.below(c)]
    def held(s,bones,least=.5):
        B=set(bones); m=np.array([n in B for n in s.JN]); return (s.vw*m[s.vj]).sum(1)>least

class Clip:
    def __init__(s,rig,name,dur,loop=False):
        s.r=rig; s.name=name; s.n=int(round(dur*FPS))+1; s.dur=(s.n-1)/FPS; s.loop=loop; s.t=np.arange(s.n)/FPS; s.R={}; s.M={}; s.log=[]
    def k(s,*pts,at=0.):       # a value through keyed points, eased, never past them
        p=np.array(pts,float); 
        if len(p)==1: return np.full(s.n,p[0,1])
        return PchipInterpolator(p[:,0],p[:,1],extrapolate=False)(np.clip(s.t-at,p[0,0],p[-1,0]))
    def w(s,cycles=1,ph=0.,amp=1.): return amp*np.sin(2*np.pi*(cycles*s.t/s.dur)+ph)    # a wave that fits the loop
    def rot(s,b,ax,deg):
        if isinstance(b,(list,tuple)):   # shared along a chain
            for q in b: s.rot(q,ax,np.asarray(deg)/len(b))
            return
        q=qaa(ax,np.broadcast_to(deg,(s.n,))); s.R[b]=qmul(q,s.R[b]) if b in s.R else q
    def setq(s,b,q): s.R[b]=q
    def move(s,b,v): s.M[b]=s.M.get(b,0)+np.broadcast_to(np.asarray(v,float),(s.n,3))
    def body(s,root,piv,d=(0,0,0),pitch=0,yaw=0,roll=0):   # the whole creature, turned about a point inside it
        q=qmul(qaa(Y,np.broadcast_to(yaw,(s.n,))),qmul(qaa(Z,np.broadcast_to(pitch,(s.n,))),qaa(X,np.broadcast_to(roll,(s.n,)))))
        d=np.stack([np.broadcast_to(c,(s.n,)) for c in d],-1); r0=s.r.pos[root]; p=np.asarray(piv,float); s.R[root]=q; s.M[root]=p+d-r0-qrot(q,np.broadcast_to(p-r0,(s.n,3)))
    def fk(s,only=None):
        Wq,P={},{}
        for b in s.r.order:
            p=s.r.par[b]; I=np.broadcast_to(np.array([0,0,0,1.]),(s.n,4))
            pq,pp=(Wq[p],P[p]) if p else (I,np.zeros((s.n,3))); off=s.r.pos[b]-(s.r.pos[p] if p else 0)
            P[b]=pp+qrot(pq,np.broadcast_to(off,(s.n,3))+s.M.get(b,0)); Wq[b]=qmul(pq,s.R[b]) if b in s.R else pq
        s.Wq,s.P=Wq,P; return Wq,P
    def leg(s,chain,end,target,paws=(),pitch=0.,yaw=0.,roll=0.,weight=1.,side=True,bias=None,stiff=None,flat=1.,hinge=Z,fold=False,seed=.12):
        """Put `end` at `target` (n,3) by bending `chain`; the paw keeps `pitch` to the ground. weight fades it out."""
        H=np.asarray(hinge,float); O=np.cross(Y,H); s.fk(); r=s.r; root=chain[0]; p=r.par[root]; pq=s.Wq[p]; hp=s.P[root]; off=[r.pos[b]-r.pos[a] for a,b in zip(chain,chain[1:]+[end])]
        ax=[Z]*len(chain)+([X,Y] if side else []); m=len(ax); th=np.zeros((s.n,m)); b0=np.zeros(m) if bias is None else np.array(list(bias)+[0]*(m-len(bias)),float)
        st=np.array(stiff if stiff is not None else [1.]*len(chain)+([1.,3.] if side else [])); 
        base=[s.R.get(b) for b in chain]
        def end_at(th,f=1.):
            q=pq if f==1. else qslerp0(pq,f); pos=hp if f==1. else r.pos[root]+(hp-r.pos[root])*f
            for i,b in enumerate(chain):
                l=qaa(H,th[:,i])
                if i==0 and side: l=qmul(qaa(Y,th[:,-1]),qmul(qaa(O,th[:,-2]),l))
                if base[i] is not None: l=qmul(l,base[i] if f==1. else qslerp0(base[i],f))
                q=qmul(q,l); pos=pos+qrot(q,np.broadcast_to(off[i],(s.n,3)))
            return pos
        lam=2e-7; T=np.broadcast_to(target,(s.n,3)); Rl=sum(np.linalg.norm(o) for o in off); v=T-hp; dl=np.linalg.norm(v,axis=1,keepdims=True); k0=.965*Rl; k1=.03*Rl; T=hp+v/np.maximum(dl,1e-6)*np.where(dl>k0,k0+k1*(1-np.exp(-(dl-k0)/k1)),dl)   # never quite straight: past its reach the heel comes up instead
        # worked out from the standing pose outwards, a step at a time, so the joint always keeps the bend it stands with
        e_=r.pos[end]; th=th+(b0*seed if len(chain)==2 else 0); rd=np.linalg.norm(e_-r.pos[root]); comp=np.clip(1-np.linalg.norm(T-hp,axis=1,keepdims=True)/rd,0,.6); bb=b0*seed if len(chain)==2 else (b0/max(np.abs(b0).max(),1e-6)*comp*115 if fold else 0*b0); lm=2.5e-6 if fold else lam      # a leg with three bends folds in its natural zigzag
        for st_ in range(1,15):
            f=min(1.,st_/12); Tf=e_+(T-e_)*f
            for it in range(3 if f<1 else 8):
                e0=end_at(th,f); e=Tf-e0; Jc=np.stack([(end_at(th+np.eye(m)[i]*.5,f)-e0)/.5 for i in range(m)],-1)
                A_=np.einsum('tki,tkj->tij',Jc,Jc)+np.diag((lm if f==1. else max(lm,1e-6))*st); g=np.einsum('tki,tk->ti',Jc,e)-lm*st*(th-bb*f); d=np.linalg.solve(A_,g[...,None])[...,0]; th=th+np.clip(d,-12,12)
            if f==1.: break
        s.miss=np.linalg.norm(T-end_at(th),axis=1); w=np.broadcast_to(weight,(s.n,)); 
        for i,b in enumerate(chain):
            l=qaa(H,th[:,i])
            if i==0 and side: l=qmul(qaa(Y,th[:,-1]),qmul(qaa(O,th[:,-2]),l))
            l=qslerp0(l,w); s.R[b]=qmul(l,base[i]) if base[i] is not None else l
        s.fk(); pp=r.par[end]; want=qmul(qaa(Y,np.broadcast_to(yaw,(s.n,))),qmul(qaa(Z,np.broadcast_to(pitch,(s.n,))),qaa(X,np.broadcast_to(roll,(s.n,)))))
        l=qslerp0(qmul(qinv(s.Wq[pp]),want),w*flat)
        for b in (paws or [end]): s.R[b]=l
        s.log.append((end,float((s.miss*w).max()),np.abs(th*w[:,None]).max(0).round())); return th
    def stub(s,chain,end,target,paws=(),pitch=0.,weight=1.):
        """A short thick leg: it swings from the hip and gives in its length, no knee to bend."""
        s.fk(); r=s.r; root=chain[0]; p=r.par[root]; pq=s.Wq[p]; hp=s.P[root]; T=np.broadcast_to(target,(s.n,3)); w=np.broadcast_to(weight,(s.n,)); d0=np.broadcast_to(r.pos[end]-r.pos[root],(s.n,3)); q=qslerp0(qbetween(qrot(pq,d0),T-hp),w); s.R[root]=qmul(qmul(qinv(pq),q),pq); s.fk()
        gap=(T-s.P[end])*w[:,None]; L=chain[1:]+[end]
        for b in L: s.move(b,qrot(qinv(s.Wq[r.par[b]]),gap/len(L)))
        s.fk(); want=qaa(Z,np.broadcast_to(pitch,(s.n,))); l=qslerp0(qmul(qinv(s.Wq[r.par[end]]),want),w)
        for b in (paws or [end]): s.R[b]=l
    def soft(s,chain,stiff=.12,drag=.35,grav=0.,follow=1.,carry=.88):
        """The chain trails behind what it hangs from: a spring towards the pose it was given. Loops are run round three times."""
        r=s.r; tips=[r.pos[b] for b in chain[1:]]+[r.pos[chain[-1]]+(r.pos[chain[-1]]-r.pos[r.par[chain[-1]]])*.8]
        s.fk(); base={b:s.R.get(b,np.broadcast_to(np.array([0,0,0,1.]),(s.n,4))).copy() for b in chain}; sub=3; loops=3 if s.loop else 1; n=s.n-1 if s.loop else s.n; cur=prv=None; out={b:np.zeros((s.n,4)) for b in chain}
        p=r.par[chain[0]]; pq,pp=s.Wq[p],s.P[p]; first=True; last=[None]*len(chain)   # carry: how much of the body's own travel the chain simply goes along with
        for lp in range(loops):
            for f in range(n):
                f2=(f+1)%n if s.loop else min(f+1,s.n-1)
                for u in range(sub):
                    a=u/sub; q=pq[f]*(1-a)+pq[f2]*a; q=q/np.linalg.norm(q); pos=pp[f]*(1-a)+pp[f2]*a; par=p
                    if first: cur=[None]*len(chain); prv=[None]*len(chain)
                    for i,b in enumerate(chain):
                        pos=pos+qrot(q,r.pos[b]-r.pos[par]+(s.M[b][f] if b in s.M else 0)); bq=qmul(q,base[b][f]*(1-a)+base[b][f2]*a); bq=bq/np.linalg.norm(bq); d=tips[i]-r.pos[b]; L=np.linalg.norm(d); aim=pos+qrot(bq,d)
                        if cur[i] is None: cur[i]=aim.copy(); prv[i]=aim.copy()
                        
                        if last[i] is not None: sh=(pos-last[i])*carry; cur[i]=cur[i]+sh; prv[i]=prv[i]+sh
                        last[i]=pos.copy(); v=(cur[i]-prv[i])*(1-drag); nx=cur[i]+v+(aim-cur[i])*stiff+np.array([0,-grav*L,0]); nx=pos+(nx-pos)/np.linalg.norm(nx-pos)*L; prv[i]=cur[i]; cur[i]=nx
                        dq=qbetween(aim-pos,nx-pos); dq=qslerp0(dq,follow); nq=qmul(dq,bq)
                        if u==0: out[b][f]=qmul(qinv(q),nq)
                        q=nq; par=b
                    first=False
        if s.loop:
            for b in chain: out[b][-1]=out[b][0]
        for b in chain:
            o=out[b]; 
            for i in range(1,s.n):
                if np.dot(o[i],o[i-1])<0: o[i]=-o[i]
            s.R[b]=o
    def verts(s,mask=None,step=1):
        s.fk(); ix=np.arange(len(s.r.V)) if mask is None else np.where(mask)[0]; ix=ix[::step]; V=s.r.V[ix]; o=np.zeros((s.n,len(ix),3)); names=s.r.JN
        for k in range(4):
            jj=s.r.vj[ix,k]; ww=s.r.vw[ix,k]
            for u in np.unique(jj[ww>0]):
                m=(jj==u)&(ww>0); b=names[u]; o[:,m]+=ww[m][None,:,None]*(s.P[b][:,None]+qrot(s.Wq[b][:,None],np.broadcast_to(V[m]-s.r.pos[b],(s.n,m.sum(),3))))
        return o
    def floor(s,root,when=1.,step=7,at=0.,soften=2,mask=None):
        """Lift or drop the whole creature so its lowest point is on the ground (for falling and lying down)."""
        lo=s.verts(mask,step=step if mask is None else 3)[...,1].min(1)-at; k=np.broadcast_to(when,(s.n,))
        if soften: 
            g=np.exp(-.5*(np.arange(-6,7)/soften)**2); g/=g.sum(); lo=np.convolve(np.pad(lo,6,mode='edge'),g,'valid')
        s.move(root,np.stack([0*lo,-lo*k,0*lo],-1))

def write(rig,clips,out):
    """The creature again, unchanged, with these moves inside it. Every clip keys every bone that any clip turns."""
    j=json.loads(json.dumps(rig.j)); j.pop('animations',None); B=bytearray(rig.bin); BV=j['bufferViews']; AC=j['accessors']
    def put(a,typ,mm=False):
        while len(B)%4: B.append(0)
        a=np.asarray(a,'<f4'); BV.append({'buffer':0,'byteOffset':len(B),'byteLength':a.nbytes}); B.extend(a.tobytes()); d={'bufferView':len(BV)-1,'componentType':5126,'count':len(a),'type':typ}
        if mm: d['min']=[float(a.min())]; d['max']=[float(a.max())]
        AC.append(d); return len(AC)-1
    used=sorted({b for c in clips for b in c.R},key=rig.order.index); mv=sorted({b for c in clips for b in c.M},key=rig.order.index); A=[]
    for c in clips:
        c.fk(); ti=put(c.t,'SCALAR',True); S=[]; Ch=[]
        for b in used:
            p=rig.par[b]; w=qmul(c.Wq[b],rig.wq[b]); pw=qmul(c.Wq[p],rig.wq[p]) if p else np.broadcast_to(m2q(rig.pw[b][:3,:3]/np.linalg.norm(rig.pw[b][:3,:3],axis=0)),(c.n,4)); q=qmul(qinv(pw),w); q=q/np.linalg.norm(q,axis=1,keepdims=True)
            for i in range(1,len(q)):
                if np.dot(q[i],q[i-1])<0: q[i]=-q[i]
            S.append({'input':ti,'output':put(q,'VEC4'),'interpolation':'LINEAR'}); Ch.append({'sampler':len(S)-1,'target':{'node':rig.node[b],'path':'rotation'}})
        for b in mv:
            p=rig.par[b]
            if p: v=qrot(qinv(qmul(c.Wq[p],rig.wq[p])),c.P[b]-c.P[p])/rig.scl[p]
            else: v=(np.concatenate([c.P[b],np.ones((c.n,1))],1)@np.linalg.inv(rig.pw[b]).T)[:,:3]
            S.append({'input':ti,'output':put(v,'VEC3'),'interpolation':'LINEAR'}); Ch.append({'sampler':len(S)-1,'target':{'node':rig.node[b],'path':'translation'}})
        A.append({'name':c.name,'samplers':S,'channels':Ch})
    j['animations']=A; j['buffers']=[{'byteLength':len(B)}]
    for i in rig.node.values():
        nd=j['nodes'][i]
        if 'matrix' in nd: raise SystemExit('a joint placed by a matrix: '+nd['name'])
    js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*(-len(js)%4)
    while len(B)%4: B.append(0)
    open(out,'wb').write(struct.pack('<4sII',b'glTF',2,12+8+len(js)+8+len(B))+struct.pack('<I4s',len(js),b'JSON')+js+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))

def check(rig,clips,feet=None):
    """What the eye might miss: through the floor, a loop that doesn't close, a joint that jumps."""
    bad=0
    for c in clips:
        y=c.verts(step=9)[...,1].min(1); N=[]; J=[]
        if y.min()<-.026: N.append(f'floor {y.min():.3f} at {c.t[y.argmin()]:.2f}s')
        if c.loop:
            g=max(np.degrees(2*np.arccos(np.clip(abs((c.R[b][0]*c.R[b][-1]).sum()),0,1))) for b in c.R)
            if g>1.5: N.append(f'loop gap {g:.1f} deg')
        for b,q in c.R.items():
            a=np.degrees(2*np.arccos(np.clip(np.abs((q[1:]*q[:-1]).sum(1)),0,1)))
            if a.max()>45: J.append((a.max(),f'{b} jumps {a.max():.0f} at {c.t[a.argmax()]:.2f}s'))
        J.sort(reverse=True); N+=[x for _,x in J[:2]]
        m=[f'{e} short {x:.3f}' for e,x,_ in c.log if x>.03]; N+=m[:2]
        print(f'{c.name:14s}{c.dur:5.2f}s low {y.min():+.3f}',('! '+'; '.join(N)) if N else 'ok'); bad+=bool(N)
    return bad
