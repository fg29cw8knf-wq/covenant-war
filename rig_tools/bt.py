# bt.py model out.jpg height 'Bone:axis:deg,...' ... : one row of four looks for each set of bends
from bend import *
import sys
serve(); cams=[-90,-45,0,125]; S=480; n,out,h=sys.argv[1:4]; ax={'X':X,'Y':Y,'Z':Z}
R=[[]]+[[[a.split(':')[0],ax[a.split(':')[1]],float(a.split(':')[2])] for a in r.split(',')] for r in sys.argv[4:]]
W=Image.new('RGB',(S*4,S*len(R)),(40,38,52))
with sync_playwright() as p:
    b,pg=page(p)
    for j,L in enumerate(R):
        pg.evaluate('o=>setup(o)',{'w':S*2,'h':S*2,'fov':22,'env':.6,'key':1.7,'rim':1.4,'models':[{'url':f'/newm/{n}.glb','h':float(h)}]})
        m=pg.evaluate('([L])=>bend(0,L)',[L]) if L else None
        if m: print('missing',m)
        for i,r in enumerate(cams): x=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':r}],'cam':[0,1.3,6.2],'at':[0,1,0]})).resize((S,S),Image.LANCZOS); W.paste(x,(i*S,j*S),x)
    b.close()
W.save(out,quality=86)
