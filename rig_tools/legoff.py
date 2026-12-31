# legoff.py in.glb : measure along the surface from the spare feet, to see where that leg meets the body
import json,struct,sys,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra,connected_components
def load(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=20+n+8
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t={5126:'f4',5125:'u4',5123:'u2',5121:'u1'}[a['componentType']]; c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
        s=v.get('byteStride'); st=o+v.get('byteOffset',0)+a.get('byteOffset',0); w=c*np.dtype(t).itemsize
        if s and s!=w: return np.stack([np.frombuffer(b,t,c,st+k*s) for k in range(a['count'])])
        return np.frombuffer(b,t,c*a['count'],st).reshape(-1,c)
    p=j['meshes'][0]['primitives'][0]; return acc(p['attributes']['POSITION']).astype(float),acc(p['indices']).reshape(-1,3)
P,I=load(sys.argv[1]); K=np.round(P*4000).astype(int); _,inv=np.unique(K,axis=0,return_inverse=True); inv=inv.ravel(); T=inv[I]; N=inv.max()+1; Q=np.zeros((N,3)); Q[inv]=P
e=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); d=np.linalg.norm(Q[e[:,0]]-Q[e[:,1]],axis=1)+1e-6
G=coo_matrix((d,(e[:,0],e[:,1])),shape=(N,N)).tocsr()
if __name__=='__main__':
    low=Q[:,1]<.03
    from scipy.cluster.hierarchy import fcluster,linkage
    L=np.where(low)[0]; c=fcluster(linkage(Q[L][:,[0,2]],'single'),.03,'distance')
    for k in range(1,c.max()+1): print('foot',Q[L[c==k]].mean(0).round(3))
    for s in (1,-1):
        f=np.argmin(np.linalg.norm(Q-[.36,0,s*.335],axis=1)); D=dijkstra(G,directed=False,indices=f)
        print('from',Q[f].round(3))
        for a in np.arange(.0,.8,.04):
            r=(D>=a)&(D<a+.04); q=Q[r]
            if len(q): print(f'{a:.2f}',len(q),q.mean(0).round(3),'x',q[:,0].min().round(3),q[:,0].max().round(3),'y',q[:,1].min().round(3),q[:,1].max().round(3),'z',q[:,2].min().round(3),q[:,2].max().round(3))
