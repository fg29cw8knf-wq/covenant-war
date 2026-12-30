import sys,json
from lib import *
Z=[0,0,1];X=[1,0,0];Y=[0,1,0]
def run(url,poses,out,h=2,cams=None,clay=False):
    cams=cams or [(0,'side'),(-60,'34'),(-90,'front'),(120,'back')]
    W=Image.new('RGB',(700*len(cams),700*len(poses)),(40,38,52))
    with sync_playwright() as p:
        b,pg=page(p)
        pg.evaluate('o=>setup(o)',{'w':700,'h':700,'fov':24,'env':.9,'clay':clay,'models':[{'url':url,'h':h}]})
        for j,ps in enumerate(poses):
            m=pg.evaluate('([L])=>bend(0,L)',[ps]); 
            if m: print('missing',m)
            for i,(r,_) in enumerate(cams):
                x=img(pg.evaluate('o=>draw(o)',{'models':[{'rot':r}],'cam':[0,1.4,8.2],'at':[0,1.0,0]})); W.paste(x,(i*700,j*700),x)
        b.close()
    W.save(out,quality=90)
if __name__=='__main__':
    serve()
    drake=[[],
     [['Head_0',Z,-12],['Head_1',Z,-12],['Head_2',Z,-12],['Head_3',Z,-15],['bone_46',X,-30],['bone_59',X,30],['bone_48',X,-20],['bone_61',X,20],['0_Left_Limb_1',Z,35],['0_Left_Limb_2',Z,-45],['1_Left_Limb_1',Z,-25],['1_Left_Limb_2',Z,30],['Tail_0',Y,12],['Tail_1',Y,14],['Tail_2',Y,16],['Tail_3',Y,18],['Tail_4',Y,20]],
     [['Head_0',Z,18],['Head_1',Z,12],['Head_2',Z,8],['Head_3',Y,30],['bone_46',X,35],['bone_59',X,-35],['0_Right_Limb_0',Z,40],['0_Right_Limb_1',Z,-55],['Spine_1',Y,12],['Tail_0',Z,-12],['Tail_1',Z,-14],['Tail_2',Z,-14]]]
    run('/newm/'+(sys.argv[1] if len(sys.argv)>1 else 'ashen_drake.glb'),drake,'bend_drake.jpg')
