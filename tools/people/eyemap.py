# eyemap.py out.jpg name... : the eyes' own paint, straight on, with a ruler (z across, y up), and the relief beside it
import sys,io,json,struct,numpy as np
sys.path.insert(0,'/home/claude/render/ppl'); from parts import load
from PIL import Image,ImageDraw,ImageFont
Image.MAX_IMAGE_PIXELS=None
F=ImageFont.truetype('/tmp/SourceSans3-SemiBold.ttf',15)
def tex(f,j,key=None):
    b=open(f,'rb').read(); n=struct.unpack_from('<I',b,12)[0]; bn=b[28+n:]; m=j['materials'][j['meshes'][0]['primitives'][0]['material']]
    t=m['pbrMetallicRoughness']['baseColorTexture']['index']; im=j['images'][j['textures'][t].get('source',0)]; v=j['bufferViews'][im['bufferView']]
    return np.asarray(Image.open(io.BytesIO(bn[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']])).convert('RGB'))
def joints(j):
    """world rest places of the bones"""
    N=j['nodes']; par={c:i for i,n in enumerate(N) for c in n.get('children',[])}
    def M(n):
        if 'matrix' in n: return np.array(n['matrix'],float).reshape(4,4).T
        q=n.get('rotation',[0,0,0,1]); x,y,z,w=q; R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
        m=np.eye(4); m[:3,:3]=R*np.array(n.get('scale',[1,1,1])); m[:3,3]=n.get('translation',[0,0,0]); return m
    def W(i): return (W(par[i]) if i in par else np.eye(4))@M(N[i])
    return {N[i]['name'].replace('tripo::',''):W(i)[:3,3] for i in j['skins'][0]['joints']}
def project(P,I,U,T,z0,z1,y0,y1,S):
    """orthographic from +x; screen right = -z (as you'd look at them)"""
    w,h=int((z1-z0)/S),int((y1-y0)/S); Z=np.full((h,w),-9.); C=np.zeros((h,w,3),np.uint8); t=P[I]; H,W=T.shape[:2]
    ok=(t[...,1].min(1)<y1)&(t[...,1].max(1)>y0)&(t[...,2].min(1)<z1)&(t[...,2].max(1)>z0)&(t[...,0].max(1)>0)
    for k in np.nonzero(ok)[0]:
        q=t[k]; a=(q[:,2]-z0)/S; c=(y1-q[:,1])/S; ar=(a[1]-a[0])*(c[2]-c[0])-(a[2]-a[0])*(c[1]-c[0])
        if abs(ar)<1e-9: continue
        X=np.arange(max(0,int(a.min())),min(w,int(a.max())+2)); Y=np.arange(max(0,int(c.min())),min(h,int(c.max())+2))
        if not len(X) or not len(Y): continue
        gx,gy=np.meshgrid(X,Y); l1=((gx-a[0])*(c[2]-c[0])-(a[2]-a[0])*(gy-c[0]))/ar; l2=((a[1]-a[0])*(gy-c[0])-(gx-a[0])*(c[1]-c[0]))/ar; l0=1-l1-l2
        m=(l0>=-1e-3)&(l1>=-1e-3)&(l2>=-1e-3)
        if not m.any(): continue
        x=l0*q[0,0]+l1*q[1,0]+l2*q[2,0]; m&=x>Z[gy,gx]; uv=U[I[k]]; u=(l0*uv[0,0]+l1*uv[1,0]+l2*uv[2,0])%1; v=(l0*uv[0,1]+l1*uv[1,1]+l2*uv[2,1])%1
        Z[gy[m],gx[m]]=x[m]; C[gy[m],gx[m]]=T[np.minimum((v[m]*H).astype(int),H-1),np.minimum((u[m]*W).astype(int),W-1)]
    return C,Z
if __name__=='__main__':
    rows=[]
    for n in sys.argv[2:]:
        f=f'/home/claude/render/newm/{n}.glb'; j,P,I,J,W,U=load(f); T=tex(f,j); B=joints(j); r,l=B['R_Eye'],B['L_Eye']; cy=(r[1]+l[1])/2; zz=abs(r[2])
        print(n,'eyes R',r.round(4),'L',l.round(4)); z1=max(zz*2.1,.022); S=z1*2/1000; y0,y1=cy-z1*.5,cy+z1*.5
        C,Z=project(P.astype(float),I.astype(int),U.astype(float),T,-z1,z1,y0,y1,S); C=C[:,::-1] if r[2]>0 else C; Z=Z[:,::-1] if r[2]>0 else Z; sg=-1 if r[2]>0 else 1
        g=np.gradient(Z); L=np.clip(.55-(g[0]*.5+g[1]*.35)/S,0,1); L[Z<-1]=0; im=[Image.fromarray(C),Image.fromarray((L*255).astype('u1')).convert('RGB')]
        for q in im:
            d=ImageDraw.Draw(q); st=.002
            for k in range(int(-z1/st),int(z1/st)+1): X=(k*st+z1)/S; d.line([(X,0),(X,q.height)],fill=(255,255,0) if k==0 else (110,110,40)); d.text((X+2,0),str(round(k*st*sg*1000)),font=F,fill=(255,255,0))
            for k in range(int(y0/st)+1,int(y1/st)+1): Y=(y1-k*st)/S; d.line([(0,Y),(q.width,Y)],fill=(110,110,40)); d.text((2,Y),str(round(k*st*1000)),font=F,fill=(255,255,0))
        R=Image.new('RGB',(2000,im[0].height+2)); R.paste(im[0],(0,0)); R.paste(im[1],(1000,0)); rows.append(R)
    W=Image.new('RGB',(2000,sum(r.height for r in rows))); y=0
    for r in rows: W.paste(r,(0,y)); y+=r.height
    W.save(sys.argv[1],quality=90)
