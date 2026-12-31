# closeup.py out.jpg model:height rot,x,y,fov ... : a close look at one spot
from bend import *
import sys
serve(); n,h=sys.argv[2].split(':'); L=[[float(x) for x in q.split(',')] for q in sys.argv[3:]]; S=700; W=Image.new('RGB',(S*len(L),S),(40,38,52))
with sync_playwright() as p:
    b,pg=page(p)
    for i,(r,x,y,f) in enumerate(L):
        pg.evaluate('o=>setup(o)',{'w':S,'h':S,'fov':f,'env':.6,'key':1.7,'rim':1.4,'models':[{'url':f'/newm/{n}.glb','h':float(h)}]})
        a=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':r}],'cam':[x,y,6],'at':[x,y,0]})); W.paste(a,(i*S,0),a)
    b.close()
W.save(sys.argv[1],quality=88)
