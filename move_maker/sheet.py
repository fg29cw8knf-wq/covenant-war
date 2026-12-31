"""sheet.py name out.jpg clip[,clip...] [rot] [cols] [zoom]: a row of moments from each move, on a floor with a shadow"""
import sys,os; sys.path.insert(0,'/home/claude/render'); os.chdir('/home/claude/render')
from lib import *; from PIL import ImageDraw
import shutil
n,out,cl=sys.argv[1:4]; rot=float(sys.argv[4]) if len(sys.argv)>4 else -35; cols=int(sys.argv[5]) if len(sys.argv)>5 else 8; zoom=float(sys.argv[6]) if len(sys.argv)>6 else 1
shutil.copy(f'/home/claude/moves/out/{n}.glb',f'/home/claude/new/_mv_{n}.glb'); serve(); S=230
with sync_playwright() as p:
    b,pg=page(p); inf=pg.evaluate('o=>setup(o)',{'w':S*2,'h':S*2,'fov':26,'env':.6,'key':2.2,'rim':1.2,'plain':1,'models':[{'url':f'/newm/_mv_{n}.glb','h':1.6 if zoom>=1 else 1.6}]})[0]; D=dict(inf['clips']); L=list(D) if cl=='all' else cl.split(',')
    W=Image.new('RGB',(S*cols,S*len(L))); d=ImageDraw.Draw(W); sz=inf['size']; far=max(sz[0],sz[1],sz[2]); z=(5.2*max(far/1.6,1))/zoom
    for j,c in enumerate(L):
        for i in range(cols):
            t=max(D[c]*i/(cols-1)-.012,0); x=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':rot,'clip':c,'t':t}],'cam':[0,sz[1]*.62+.35*z/5,z],'at':[0,sz[1]*.46,0]})).convert('RGB').resize((S,S),Image.LANCZOS); W.paste(x,(i*S,j*S)); d.text((i*S+4,j*S+3),f'{c if i==0 else ""} {t:.2f}',fill=(20,20,30))
    b.close()
W.save(out,quality=84)
