from PIL import Image, ImageDraw, ImageFont, ImageEnhance
import math
im=Image.open('/tmp/mapcheck/plan.png').convert('RGB')
im=im.point(lambda v:int(255*((v/255)**0.62)))
im=ImageEnhance.Brightness(im).enhance(1.25)
W,H=im.size; S=H/40.0
def P(x,z): return (W/2+x*S, H/2+z*S)
d=ImageDraw.Draw(im,'RGBA')
F=lambda n:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',n)
f=F(24); fs=F(20); fb=F(30)
def tag(x,z,text,dx=0,dy=0,font=f,fill=(255,255,255),dot=None):
    px,py=P(x,z); tx,ty=px+dx,py+dy
    if dot and (abs(dx)>40 or abs(dy)>40):
        d.line([px,py,tx,ty],fill=(255,255,255,170),width=2)
    if dot: d.ellipse([px-7,py-7,px+7,py+7],fill=dot,outline=(0,0,0))
    bb=d.textbbox((tx,ty),text,font=font,anchor='mm')
    d.rectangle([bb[0]-7,bb[1]-5,bb[2]+7,bb[3]+5],fill=(0,0,0,195))
    d.text((tx,ty),text,font=font,fill=fill,anchor='mm')
def arrow(pts,col,width=5,dash=False):
    q=[P(*p) for p in pts]
    for a,b in zip(q,q[1:]):
        if dash:
            L=math.hypot(b[0]-a[0],b[1]-a[1]); n=max(1,int(L/22))
            for i in range(n):
                t0=i/n; t1=(i+.55)/n
                d.line([a[0]+(b[0]-a[0])*t0,a[1]+(b[1]-a[1])*t0,a[0]+(b[0]-a[0])*t1,a[1]+(b[1]-a[1])*t1],fill=col,width=width)
        else: d.line([a,b],fill=col,width=width)
    a,b=q[-2],q[-1]; ang=math.atan2(b[1]-a[1],b[0]-a[0])
    for s in (-.45,.45):
        d.line([b,(b[0]-22*math.cos(ang+s),b[1]-22*math.sin(ang+s))],fill=col,width=width)
def ring(x,z):
    px,py=P(x,z)
    for r,a in ((26,70),(17,120),(9,230)):
        d.ellipse([px-r,py-r,px+r,py+r],outline=(255,90,60,a),width=4)
BLUE=(120,200,255,255); ORANGE=(255,170,60,255); YEL=(235,235,120,255)
arrow([(-0.8,4.6),(-3.6,5.6),(-6.0,7.4)],BLUE)                    # the boys run west, Sprout on to the well
arrow([(-6.0,7.4),(-8.2,6.8)],(120,200,255,255),width=3,dash=True) # thrown back
arrow([(-3.0,6.1),(2.4,1.9),(7.6,-2.0)],ORANGE)                   # Corin back to the cart
arrow([(8.6,-3.2),(14.8,-10.6),(21.0,-16.4)],ORANGE,dash=True)    # the lane (the game, after the film)
arrow([(6.3,5.2),(0.6,4.9)],YEL,width=4)                          # Bram to the boys
ring(-3.0,1.2); tag(-3.0,1.2,'Sigil lands (shot 30)',-200,-40,font=fs,fill=(255,170,150),dot=(255,80,50))
ring(-5.0,7.2); tag(-5.0,7.2,'the last Sigil (shot 37)',40,215,font=fs,fill=(255,170,150),dot=(255,80,50))
tag(0,0,'GREAT LANTERN',0,-52,font=fb)
tag(-6,4,'well',-75,-30)
tag(-24,6,'THE INN',10,0,font=fb)
tag(9,-5,"Tam's hay cart (Tilly)",150,-52,dot=(255,220,90))
tag(7.5,6,'striped stall',80,74)
tag(7.5,6,'(Bram, end of part 2)',80,104,font=fs,fill=(230,230,150))
tag(-4,-8.5,'striped bread stall',40,-70)
tag(-9.6,-8.2,'merchant cart',-150,-60,dot=(255,255,255))
tag(-12.3,-2.6,'merchant cart',-150,-50,dot=(255,255,255))
px,py=P(-0.3,4.65); d.ellipse([px-7,py-7,px+7,py+7],fill=(255,170,60),outline=(0,0,0))
tag(-0.8,4.6,'Sprout (blue dot) and Corin (orange dot) start here',330,190,font=fs,fill=(170,220,255),dot=(120,200,255))
tag(-6.0,7.4,'Sprout stops here',-190,120,font=fs,fill=(170,220,255),dot=(120,200,255))
tag(-8.2,6.8,'thrown to here',-190,-40,font=fs,fill=(170,220,255),dot=(120,200,255))
tag(19.5,-15.0,'lane to the mill',70,-52,font=fs,fill=(255,200,130))
tag(15.39,-17.09,'roof burns',-20,60,font=fs,fill=(255,150,90))
tag(20.67,7.52,'roof burns',0,0,font=fs,fill=(255,150,90))
tag(-4.78,19.2,'roof burns (the cottage just off this edge)',0,0,font=fs,fill=(255,150,90))
d.rectangle([30,30,330,150],fill=(0,0,0,195))
d.text((50,44),'N up.  West is left.',font=fs,fill=(255,255,255))
d.line([50,118,50+10*S,118],fill=(255,255,255),width=5); d.text((50,82),'10 metres',font=fs,fill=(255,255,255))
d.rectangle([W-560,H-150,W-20,H-20],fill=(0,0,0,195))
d.line([W-540,H-122,W-480,H-122],fill=(120,200,255),width=5); d.text((W-465,H-136),'the boys run for the inn',font=fs,fill=(255,255,255))
d.line([W-540,H-86,W-480,H-86],fill=(255,170,60),width=5); d.text((W-465,H-100),'Corin goes back for Tilly',font=fs,fill=(255,255,255))
d.line([W-540,H-50,W-480,H-50],fill=(235,235,120),width=4); d.text((W-465,H-64),'Bram pushes through to Sprout',font=fs,fill=(255,255,255))
im.save('Ashford green plan.jpg',quality=90)
