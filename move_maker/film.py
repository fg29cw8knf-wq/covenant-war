"""film.py name outdir [size]: each creature's turn on a dark stage, frame by frame: arrives, looks, attacks, second attack, wins or falls"""
import sys,os,json,base64; sys.path.insert(0,'/home/claude/render'); os.chdir('/home/claude/render')
from playwright.sync_api import sync_playwright
from lib import *; import shutil
n,od=sys.argv[1:3]; S=int(sys.argv[3]) if len(sys.argv)>3 else 520; os.makedirs(od,exist_ok=True)
SECOND={'ashen_drake':'breath','emberwisp':'burst','lantern_moth':'burst','bloomsprite':'burst','pebblit':'rollout','somnowl':'lullaby','gilded_sentinel':'judgement','elderbark':'grasp','quarry_golem':'slam','thornwarden':'wild_growth','riptide_serpent':'surge','plague_asp':'surge','deepmaw':'surge','mirewidow':'web_cast','ironhide':'fortress','stormcaller':'lightning','thought_eater':'roar','sparkkit':'pounce','voltlynx':'pounce','shieldhound':'pounce','blightrat':'bite'}
seq=[('spawn',1),('attack',1),(SECOND.get(n,'slam'),1),('victory',1),('defeat',1)]
shutil.copy(f'/home/claude/moves/out/{n}.glb',f'/home/claude/new/_mv_{n}.glb'); serve(); FP=24; f=0
with sync_playwright() as p:
    b,pg=page(p); inf=pg.evaluate('o=>setup(o)',{'w':S,'h':S,'fov':26,'env':.6,'key':2.8,'rim':2.2,'stage':1,'floor':7 if n in('deepmaw','blightrat','hearth_salamander') else 4.6,'fogA':30 if n in('deepmaw','blightrat','hearth_salamander') else 9,'fogB':60 if n in('deepmaw','blightrat','hearth_salamander') else 20,'models':[{'url':f'/newm/_mv_{n}.glb','h':1.6}]})[0]; D=dict(inf['clips']); sz=inf['size']; far=max(sz); z=4.9*max(far/1.6,1)*(.80 if n in('deepmaw','blightrat','hearth_salamander') else 1)*(1.08 if n in('riptide_serpent','plague_asp') else 1); L=[]
    for c,r in seq:
        if c not in D: print('no',c); continue
        T=D[c]*r; m=int(T*FP)
        for i in range(m): L.append((c,(i/FP)%max(D[c]-.004,.01)))
    L+= [('defeat',D['defeat']-.02)]*10
    for i,(c,t) in enumerate(L):
        rot=-38+7*__import__('math').sin(i/len(L)*6.28); x=pg.evaluate('o=>draw(o)',{'jpg':1,'models':[{'rot':rot,'clip':c,'t':t}],'cam':[0,sz[1]*.62+.42*z/6,z],'at':[0,sz[1]*.47,0]}); open(f'{od}/{i:04d}.jpg','wb').write(base64.b64decode(x.split(',')[1]))
    b.close()
print(n,len(L))
