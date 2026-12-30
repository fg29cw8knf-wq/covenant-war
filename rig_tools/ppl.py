from bend import *
import sys
serve()
P=[[]] if False else [[],
 [['L_Upperarm',X,60],['R_Upperarm',X,-60],['L_Forearm',Y,-70],['L_Thigh',Z,45],['L_Calf',Z,-60],['Spine01',Y,15],['Head',Y,20]],
 [['R_Upperarm',Y,60],['R_Forearm',Y,50],['L_Upperarm',X,-35],['R_Upperarm',X,35],['R_Thigh',Z,60],['R_Calf',Z,-85],['Spine01',Z,-20],['Head',Z,-15],['Waist',Y,-15]]]
n=sys.argv[1]; old=sys.argv[2]
cams=[(-90,'front'),(-50,'34'),(0,'side'),(90,'back')]
W=Image.new('RGB',(520*4,640*4),(40,38,52))
with sync_playwright() as p:
    b,pg=page(p)
    def row(u,q,j,dr=0,clip=None):
        pg.evaluate('o=>setup(o)',{'w':520,'h':640,'fov':24,'env':.7,'key':1.7,'rim':1.4,'models':[{'url':u,'h':2,'clip':clip}]})
        if q:
            m=pg.evaluate('([L])=>bend(0,L)',[q])
            if m: print('missing',m)
        for i,(r,_) in enumerate(cams): x=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':r+dr}],'cam':[0,1.3,5.9],'at':[0,1.0,0]})); W.paste(x,(i*520,j*640),x)
    row(f'/models/characters/{old}.glb',None,0,90)
    for j,q in enumerate(P): row(f'/newm/{n}.glb',q,j+1)
    b.close()
W.save(f'p_{n}.jpg',quality=88)
