import os,subprocess
from PIL import Image,ImageDraw,ImageFont
F='/home/claude/moves/film/'; S=420; TOP=70; W,H=S*2,TOP+S*3
P=[['emberwisp','ashen_drake','riptide_serpent','deepmaw','pebblit','boulderox'],['burrowmole','brassback','ironhide','lantern_moth','shieldhound','blightrat'],['plague_asp','gilded_sentinel','bloomsprite','elderbark','hearth_salamander','mirewidow'],['mossling','quarry_golem','somnowl','sparkkit','stormcaller','thornwarden'],['thought_eater','thunder_ram','voltlynx']]
N={'deepmaw':'Deepmaw Leviathan','ironhide':'Ironhide Warbeetle','stormcaller':'Stormcaller Heron'}
C=ImageFont.truetype('/tmp/Cinzel-Bold.ttf',30); T=ImageFont.truetype('/tmp/SourceSans3-SemiBold.ttf',22)
out='/home/claude/pack/The 27 creatures moving.mp4'
ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','24','-i','-','-c:v','libx264','-crf','25','-preset','medium','-pix_fmt','yuv420p','-movflags','+faststart',out],stdin=subprocess.PIPE)
tot=0
for pi,pg in enumerate(P):
    fr={n:sorted(x for x in os.listdir(F+n) if x.endswith('.jpg')) for n in pg}; m=max(len(v) for v in fr.values()); base=Image.new('RGB',(W,H),(11,9,24)); d=ImageDraw.Draw(base); d.text((W//2,18),'The Covenant War: new creatures',font=C,fill=(247,223,160),anchor='ma')
    for f in range(m+6):
        im=base.copy(); d=ImageDraw.Draw(im)
        for i,n in enumerate(pg):
            x=(i%2)*S if not(len(pg)==3 and i==2) else S//2; y=TOP+(i//2)*S; im.paste(Image.open(F+n+'/'+fr[n][min(f,len(fr[n])-1)]),(x,y)); d.text((x+S//2,y+S-34),N.get(n,n.replace('_',' ').title()),font=T,fill=(226,216,240),anchor='ma')
        for k in (0,1,2): d.line((0,TOP+k*S,W,TOP+k*S),fill=(40,34,66))
        if f<8: im=Image.blend(Image.new('RGB',(W,H),(11,9,24)),im,(f+1)/9)
        ff.stdin.write(im.tobytes()); tot+=1
ff.stdin.close(); ff.wait(); print(tot/24,'s',os.path.getsize(out)/1e6,'MB')
