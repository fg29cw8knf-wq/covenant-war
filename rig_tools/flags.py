import sys,struct,json,numpy as np
sys.path.insert(0,'/home/claude/cw/tools'); import rig_character as rc
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
# flags.py in out: the faces of the two banners that look at each other were never in a picture, so each gets a copy of its own outer face
a,o=sys.argv[1:3];j,b=rc.load(a);b=bytearray(b);p=j['meshes'][0]['primitives'][0];A={k:rc.acc(j,b,i) for k,i in p['attributes'].items()};V=A['POSITION'].astype(float);F=rc.acc(j,b,p['indices']).astype(int).reshape(-1,3)
_,w=np.unique(V.round(5),axis=0,return_inverse=True);w=w.ravel();q=w[F];l=connected_components(coo_matrix((np.ones(2*len(q)),(np.r_[q[:,0],q[:,1]],np.r_[q[:,1],q[:,2]])),shape=(w.max()+1,)*2),directed=False)[1][q[:,0]]
fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);fn/=np.maximum(np.linalg.norm(fn,axis=1,keepdims=True),1e-12);NV={k:[] for k in A};NF=[];n0=len(V);kill=np.zeros(len(F),bool)
for c in np.unique(l):
    f=np.nonzero(l==c)[0];P=V[F[f]].reshape(-1,3);lo,hi=P.min(0),P.max(0)
    if not(lo[1]>.65 and hi[0]<-.15 and lo[0]>-.3 and hi[2]-lo[2]<.012 and hi[1]-lo[1]>.15): continue
    s=np.sign(lo[2]+hi[2]);out=f[fn[f,2]*s>.3];kill[f[fn[f,2]*s<-.3]]=True;u,r=np.unique(F[out],return_inverse=True);r=r.reshape(-1,3)
    zi=V[F[f[fn[f,2]*s<-.3]]].reshape(-1,3)[:,2].mean()
    for k,X in A.items():
        x=X[u].copy()
        if k=='POSITION': x[:,2]=zi
        if k=='NORMAL': x=x*np.array([1,1,-1],x.dtype)
        NV[k].append(x)
    NF.append(r[:,::-1]+n0);n0+=len(u);print('banner',len(out),'faces copied, inner at z',zi.round(3))
F=np.vstack([F[~kill]]+NF).astype(np.uint32)
def put(x,target):
    while len(b)%4: b.append(0)
    off=len(b);b.extend(x.tobytes());j['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':x.nbytes,'target':target});return len(j['bufferViews'])-1
for k,i in p['attributes'].items():
    old=j['accessors'][i];X=np.vstack([A[k]]+NV[k]);e={x:old[x] for x in ('componentType','type','normalized') if x in old};X=X.astype(A[k].dtype);e.update(bufferView=put(X,34962),count=len(X))
    if k=='POSITION': e.update(min=X.min(0).tolist(),max=X.max(0).tolist())
    if X.dtype in (np.uint8,np.int8) and X.shape[1]%4 or X.dtype in (np.uint16,) and X.shape[1]%2: raise SystemExit('odd stride '+k)
    j['accessors'].append(e);p['attributes'][k]=len(j['accessors'])-1
G=F.ravel();j['accessors'].append({'bufferView':put(G,34963),'componentType':5125,'count':len(G),'type':'SCALAR'});p['indices']=len(j['accessors'])-1
while len(b)%4: b.append(0)
j['buffers'][0]['byteLength']=len(b);J=json.dumps(j,separators=(',',':')).encode();J+=b' '*(-len(J)%4)
open(o,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(b))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(b),0x004E4942)+bytes(b))
