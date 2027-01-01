import sys,json,struct,numpy as np
def load(f):
    b=open(f,'rb').read(); n=struct.unpack_from('<I',b,12)[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; dt={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
        o=v.get('byteOffset',0)+a.get('byteOffset',0); s=v.get('byteStride'); sz=np.dtype(dt).itemsize*k
        if s and s!=sz: return np.stack([np.frombuffer(bn,dt,k,o+s*q) for q in range(a['count'])])
        return np.frombuffer(bn,dt,a['count']*k,o).reshape(-1,k)
    p=j['meshes'][0]['primitives'][0]; return j,acc(p['attributes']['POSITION']),acc(p['indices']).ravel().reshape(-1,3),acc(p['attributes']['JOINTS_0']),acc(p['attributes']['WEIGHTS_0']),acc(p['attributes']['TEXCOORD_0'])
def comps(P,I):
    _,w=np.unique(np.round(P,5),axis=0,return_inverse=True); w=w.ravel(); from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    E=np.r_[I[:,:2],I[:,1:]]; n=w.max()+1; k,l=cc(coo_matrix((np.ones(len(E)),(w[E[:,0]],w[E[:,1]])),(n,n)),directed=False); return l[w]
if __name__=='__main__':
    for f in sys.argv[1:]:
        j,P,I,J,W,U=load(f); c=comps(P,I); print(f,'box',P.min(0).round(3),P.max(0).round(3)); t=c[I[:,0]]
        for k in sorted(set(t),key=lambda k:-(t==k).sum())[:60]:
            m=np.unique(I[t==k]); print(' ',(t==k).sum(),P[m].min(0).round(3),P[m].max(0).round(3))
