import sys,numpy as np
sys.path.insert(0,'/home/claude/cw/tools'); import rig_character as rc
from scipy.cluster.hierarchy import fcluster,linkage
for m in sys.argv[1:]:
    j,b=rc.load(m);p=j['meshes'][0]['primitives'][0]['attributes'];V=rc.acc(j,b,p['POSITION']).astype(float);f=V[V[:,1]<.03*np.ptp(V[:,1])]
    c=fcluster(linkage(f[:,[0,2]][::max(1,len(f)//3000)],'single'),.03,'distance');print(m.split('/')[-1],'feet',c.max())
