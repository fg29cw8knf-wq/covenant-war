"""python3 patch_gaps.py in.glb out.glb [--dry]: covers gaps you can see into the body through.
Looks from all round for places where the first thing met is the inside of the far wall, finds where the ray went in,
and lays a copy of the skin beside it just under the gap, with that skin's paint, light and bones."""
import sys,json,struct,numpy as np,trimesh
sys.path.insert(0,'/home/claude/cw/tools'); import rig_character as rc
from trimesh.ray.ray_pyembree import RayMeshIntersector
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
def dirs(n):
    i=np.arange(n)+.5;a,b=np.arccos(1-2*i/n),np.pi*(1+5**.5)*i;return np.c_[np.cos(b)*np.sin(a),np.cos(a),np.sin(b)*np.sin(a)]
def load(f):
    j,b=rc.load(f);p=j['meshes'][0]['primitives'][0];A={k:rc.acc(j,b,i) for k,i in p['attributes'].items()};return j,b,p,A,rc.acc(j,b,p['indices']).astype(np.int64).reshape(-1,3)
def gaps(V,F,nd=90,step=.004,deep=.05):
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);ar=np.linalg.norm(fn,axis=1)/2;fn/=np.maximum(2*ar[:,None],1e-12)
    _,w=np.unique(np.round(V,5),axis=0,return_inverse=True);w=w.ravel();q=w[F];n=w.max()+1
    l=connected_components(coo_matrix((np.ones(2*len(q)),(np.r_[q[:,0],q[:,1]],np.r_[q[:,1],q[:,2]])),shape=(n,n)),directed=False)[1][q[:,0]];big=np.bincount(l)>=800
    R=RayMeshIntersector(trimesh.Trimesh(V,F,process=False));mid=(V.min(0)+V.max(0))/2;rad=np.linalg.norm(V-mid,axis=1).max()
    rng=np.random.default_rng(1);k=np.maximum((ar/2e-5).astype(int),1);t=np.repeat(np.arange(len(F)),np.minimum(k,40));r=rng.random((len(t),2));f=r.sum(1)>1;r[f]=1-r[f]
    S=V[F[t,0]]+(V[F[t,1]]-V[F[t,0]])*r[:,:1]+(V[F[t,2]]-V[F[t,0]])*r[:,1:];keep=big[l[t]];S,t=S[keep],t[keep];T=cKDTree(S)
    out=[]
    for d in dirs(nd):
        u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]);u/=np.linalg.norm(u);v=np.cross(u,d);g=np.arange(-rad,rad,step);X,Y=np.meshgrid(g,g);O=mid+d*rad*1.5+X.ravel()[:,None]*u+Y.ravel()[:,None]*v
        tri,ray,at=R.intersects_id(O,np.tile(-d,(len(O),1)),return_locations=True,multiple_hits=False)
        b=(fn[tri]@d<-.05)&big[l[tri]];
        for h,o in zip(at[b],O[ray[b]]):
            L=np.linalg.norm(h-o);s=np.arange(max(L-.6,0),L-deep,.003)
            if not len(s): continue
            pts=o-d*s[:,None];D,I=T.query(pts,distance_upper_bound=.016);ok=np.isfinite(D)
            if not ok.any(): continue
            z=np.nonzero(ok)[0];z=z[(fn[t[I[z]]]@d)>.45]
            if len(z): i=z[D[z].argmin()];out.append(np.r_[pts[i],t[I[i]],d])
    return np.array(out).reshape(-1,7),fn,ar,l,big
if __name__=='__main__':
    a,out=sys.argv[1:3];j,b,p,A,F=load(a);V=A['POSITION'].astype(float)
    H,fn,ar,l,big=gaps(V,F);print('see-through rays',len(H))
    if '--dry' in sys.argv or not len(H): 
        if len(H): print(np.round(H[np.random.default_rng(0).choice(len(H),min(8,len(H)),False),:3],2).tolist())
        sys.exit()
    P=H[:,:3];pr=cKDTree(P).query_pairs(.009,output_type='ndarray');c=connected_components(coo_matrix((np.ones(len(pr)),(pr[:,0],pr[:,1])),shape=(len(P),)*2),directed=False)[1]
    ce=V[F].mean(1);T=cKDTree(ce);NV={k:[] for k in A};NF=[];n0=len(V);made=0
    box=[float(x) for x in next((q[4:] for q in sys.argv if q.startswith('box=')),'-9,-9,-9,9,9,9').split(',')];ang=np.arange(8)*np.pi/4
    for k in range(c.max()+1):
        g=c==k;q=P[g]
        if len(q)<4 or len(np.unique(H[g][:,4:].round(3),axis=0))<3: continue
        m=np.median(q,0)
        if (m<box[:3]).any() or (m>box[3:]).any(): continue
        nn=fn[H[g][:,3].astype(int)].mean(0);nn/=np.linalg.norm(nn);e=q-m;e-=np.outer(e@nn,nn);r=np.clip(np.percentile(np.linalg.norm(e,axis=1),95)+.004,.006,.04)
        near=np.array(T.query_ball_point(m,max(.04,r*2)));near=near[big[l[near]]] if len(near) else near;near=near[fn[near]@nn>.6] if len(near) else near
        if len(near)<4:
            near=np.array(T.query_ball_point(m,.09));near=near[big[l[near]]];near=near[fn[near]@nn>.2]
            if len(near)<4: print('left',m.round(2));continue
        u=np.cross(nn,[0,1,0] if abs(nn[1])<.9 else [1,0,0]);u/=np.linalg.norm(u);v=np.cross(nn,u)
        # (the skin's level under each point of the patch, from the skin round it: the lower side of it)
        S=np.vstack([V[F[near]].reshape(-1,3),ce[near]]);h=(S-m)@nn;sx,sy=(S-m)@u,(S-m)@v
        def at(x,y): d2=(sx-x)**2+(sy-y)**2;o=np.argsort(d2)[:14];return np.average(h[o],weights=1/(d2[o]+1e-5))-.0022
        pts=[m+nn*at(0,0)]+[m+u*r*np.cos(t)+v*r*np.sin(t)+nn*at(r*np.cos(t),r*np.sin(t)) for t in ang]
        good=near[ar[near]>=np.median(ar[near])];sk=good[np.linalg.norm(ce[good]-m,axis=1).argmin()];uv=A['TEXCOORD_0'][F[sk]].astype(float);uc=uv.mean(0)
        ri=min(np.linalg.norm(uv-uc,axis=1))*.45
        for key,X in A.items():
            if key=='POSITION': x=np.array(pts).astype(X.dtype)
            elif key=='NORMAL': x=np.tile(nn,(9,1)).astype(X.dtype)
            elif key.startswith('TEXCOORD'): x=np.vstack([uc]+[uc+ri*np.array([np.cos(t),np.sin(t)]) for t in ang]).astype(X.dtype)
            else: x=np.repeat(X[F[sk]][:1],9,0)
            NV[key].append(x)
        NF+=[[n0,n0+1+i,n0+1+(i+1)%8] for i in range(8)];n0+=9;made+=1
    print('patched',made);raw=open(a,'rb').read();n=struct.unpack_from('<I',raw,12)[0];bins=bytearray(raw[28+n:28+n+struct.unpack_from('<I',raw,20+n)[0]])
    def put(Y,tg):
        while len(bins)%4: bins.append(0)
        j['bufferViews'].append({'buffer':0,'byteOffset':len(bins),'byteLength':Y.nbytes,'target':tg});bins.extend(Y.tobytes());return len(j['bufferViews'])-1
    for key,ai in list(p['attributes'].items()):
        ac=j['accessors'][ai];Y=np.concatenate([A[key]]+NV[key]).astype(A[key].dtype);na={'bufferView':put(Y,34962),'componentType':ac['componentType'],'count':len(Y),'type':ac['type']}
        if ac.get('normalized'): na['normalized']=True
        if key=='POSITION': na['min']=Y.min(0).tolist();na['max']=Y.max(0).tolist()
        j['accessors'].append(na);p['attributes'][key]=len(j['accessors'])-1
    NF=np.array(NF,int).reshape(-1,3);G=np.vstack([F,NF]).astype(np.uint32).ravel();j['accessors'].append({'bufferView':put(G,34963),'componentType':5125,'count':len(G),'type':'SCALAR'});p['indices']=len(j['accessors'])-1
    j['buffers']=[{'byteLength':len(bins)}];js=json.dumps(j,separators=(',',':')).encode();js+=b' '*(-len(js)%4);bins+=b'\0'*(-len(bins)%4)
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bins))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bins),0x004E4942)+bytes(bins))
