import sys,numpy as np
sys.path.insert(0,'/home/claude/cw/tools'); import rig_character as rc
# dom.py model x0,y0,z0,x1,y1,z1 ... : which bones carry each box
j,b=rc.load(sys.argv[1]);p=j['meshes'][0]['primitives'][0]['attributes'];V=rc.acc(j,b,p['POSITION']).astype(float);J=rc.acc(j,b,p['JOINTS_0']).astype(int);W=rc.acc(j,b,p['WEIGHTS_0']).astype(float)
if W.max()>1.5: W=W/W.sum(1,keepdims=True)
nm=[j['nodes'][i]['name'].replace('tripo::','') for i in j['skins'][0]['joints']]
for q in sys.argv[2:]:
    c=[float(x) for x in q.split(',')];m=((V>=c[:3])&(V<=c[3:])).all(1);t=np.zeros(len(nm));np.add.at(t,J[m].ravel(),W[m].ravel());o=np.argsort(-t)[:7];print(q,m.sum(),' '.join(f'{nm[i]}:{t[i]/max(m.sum(),1):.2f}' for i in o if t[i]>0))
