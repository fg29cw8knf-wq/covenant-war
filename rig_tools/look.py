# look.py out.jpg model... : four sides of each, big
from bend import *
import sys
serve(); cams=[-90,-50,0,125]; S=640; out=sys.argv[1]; M=sys.argv[2:]
W=Image.new('RGB',(S*4,S*len(M)),(40,38,52))
with sync_playwright() as p:
    b,pg=page(p)
    for j,n in enumerate(M):
        pg.evaluate('o=>setup(o)',{'w':S*2,'h':S*2,'fov':22,'env':.6,'key':1.7,'rim':1.4,'models':[{'url':f'/newm/{n}.glb','h':2}]})
        for i,r in enumerate(cams):
            a=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':r}],'cam':[0,1.6,8.6],'at':[0,1,0]})); bb=a.getbbox(); a=a.crop(bb); f=min((S-30)/a.width,(S-30)/a.height); a=a.resize((int(a.width*f),int(a.height*f)),Image.LANCZOS); W.paste(a,(i*S+(S-a.width)//2,j*S+(S-a.height)//2),a)
    b.close()
W.resize((S*4*3//4,S*len(M)*3//4),Image.LANCZOS).save(out,quality=87)
