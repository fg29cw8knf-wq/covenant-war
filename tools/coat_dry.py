# Bram's coat without the White Sky's snow (Gary, 18 December 2026: "make the
# coat without the snow"). Writes a copy of bram_coat_atlas.png with the white
# flecks on the coat's own patches filled from the fabric round them; the
# patches are found from the model itself (which part of him each sits on), so
# his white hair and beard, in the same atlas, are left alone.
#   godot --headless --path . --script res://tools/coat_dry_dump.gd   (writes /tmp/coatuv/mesh.json)
#   python3 tools/coat_dry.py assets/models/characters/bram_coat_atlas_dry.png
import json, numpy as np, cv2, sys
d=json.load(open('/tmp/coatuv/mesh.json'))
m=d['meshes'][0]
v=np.array(m['v']); uv=np.array(m['uv']); tri=np.array(m['i']).reshape(-1,3)
c=v[tri].mean(1); x,y,z=c[:,0],c[:,1],c[:,2]
beard=(z>0.02)&(np.abs(x)<0.13)&(y>1.33)
tail=(z<-0.05)&(np.abs(x)<0.08)&(y>1.55)
coat=(y>0.9)&(y<1.62)&~beard&~tail
S=4096
pts=(uv[tri]*S).astype(np.int32)
zone=np.zeros((S,S),np.uint8); other=np.zeros((S,S),np.uint8)
for k in np.nonzero(coat)[0]: cv2.fillConvexPoly(zone, pts[k], 255)
for k in np.nonzero(~coat)[0]: cv2.fillConvexPoly(other, pts[k], 255)
zone[other>0]=0
# the islands' padding round their edges too (sampled at the seams), but not
# into another island's
zone=cv2.dilate(zone,np.ones((9,9),np.uint8))
zone[other>0]=0
im=cv2.imread('assets/models/characters/bram_coat_atlas.png')
hsv=cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
V=hsv[...,2].astype(np.float32)/255; Sa=hsv[...,1].astype(np.float32)/255
snow=((V>0.34)&(Sa<0.36)&(zone>0)).astype(np.uint8)
snow=cv2.dilate(snow,np.ones((5,5),np.uint8)); snow[zone==0]=0
keep=((zone>0)&(snow==0)).astype(np.float32)
f=im.astype(np.float32)
fill=np.zeros_like(f); have=np.zeros(f.shape[:2],np.float32)
# coarse to fine: every snow pixel gets the fabric colour from the nearest
# non-snow coat pixels, at the smallest radius that reaches some
for r in [401, 201, 101, 51, 25]:
    num=cv2.blur(f*keep[...,None],(r,r)); den=cv2.blur(keep,(r,r))
    ok=den>0.02
    fill[ok]=num[ok]/den[ok][...,None]
    have[ok]=1
lum=cv2.cvtColor(im,cv2.COLOR_BGR2GRAY).astype(np.float32)
rng=np.random.default_rng(7)
noise=cv2.GaussianBlur(rng.normal(0,1,(S,S)).astype(np.float32),(0,0),1.2)
fill=np.clip(fill*(1.0+0.05*noise)[...,None],0,255)
sm=cv2.GaussianBlur(snow.astype(np.float32),(0,0),1.5)[...,None]*have[...,None]
out=(f*(1-sm)+fill*sm).astype(np.uint8)
cv2.imwrite(sys.argv[1],out)
print('zone', (zone>0).mean(), 'snow', snow.mean(), 'unfilled', ((snow>0)&(have==0)).sum())
a=cv2.resize(im,(1024,1024)); b=cv2.resize(out,(1024,1024))
cv2.imwrite('/tmp/coat_cmp6.jpg', np.hstack([a[0:768,0:768], b[0:768,0:768]]))
