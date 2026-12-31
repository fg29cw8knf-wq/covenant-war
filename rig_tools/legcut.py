# legcut.py in.glb plan.json CUT : plan which triangles go (the spare leg out to CUT along the skin) and the holes to cap
import sys,json; A=sys.argv; sys.argv=[A[0],A[1]]
exec(open('legoff.py').read().split("if __name__")[0]); CUT=float(A[3])
gone=np.zeros(N,bool); path=[]
for s in (1,-1):
    f=np.argmin(np.linalg.norm(Q-[.36,0,s*.335],axis=1)); D=dijkstra(G,directed=False,indices=f); g=D<CUT; gone|=g; path.append(Q[g])
_,lab=connected_components(G,directed=False); sz=np.bincount(lab); big=np.argmax(sz)
from scipy.spatial import cKDTree
leg=cKDTree(np.concatenate(path)); rest=cKDTree(Q[(lab==big)&~gone]); loose=0
for k in np.where((np.arange(len(sz))!=big))[0]:
    q=Q[lab==k]; a=leg.query(q)[0]; b=rest.query(q)[0]
    if np.median(a)<np.median(b) and np.median(a)<.03 and np.abs(q[:,2]).min()>.09: gone[lab==k]=True; loose+=1
drop=gone[T].any(1)&((lab[T[:,0]]==big)|gone[T].all(1)); keep=~drop
# edges left open by the cut
from collections import defaultdict
def edges(t): 
    m={}
    for tri,orig in zip(T[t],I[t]):
        for a in range(3): m[(tri[a],tri[(a+1)%3])]=(orig[a],orig[(a+1)%3])
    return m
K=edges(keep); X=edges(drop); nxt={}
for (a,b),(oa,ob) in K.items():
    if (b,a) not in K and (b,a) in X: nxt.setdefault(b,[]).append((a,ob))   # walk the hole the other way round
loops=[]
while nxt:
    s=next(iter(nxt)); L=[]; c=s
    while c in nxt:
        a,o=nxt[c].pop(); 
        if not nxt[c]: del nxt[c]
        L.append(int(o)); c=a
        if c==s: break
    loops.append(L)
print('triangles off',int(drop.sum()),'loose bits off',loose,'holes',[(len(l),P[l].mean(0).round(3).tolist(),np.ptp(P[l],axis=0).round(3).tolist()) for l in loops])
json.dump({'keep':np.where(keep)[0].tolist(),'loops':[l for l in loops if len(l)>2]},open(A[2],'w'))
