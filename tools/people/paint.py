# small paint repairs on a model's own texture, worked out where each dot of it sits on the body
import sys,io,json,struct,numpy as np; sys.path.insert(0,'/home/claude/render/ppl')
from eyemap import *
from parts import comps
from scipy import ndimage as nd
class M:
    def __init__(s,f):
        s.f=f; s.b=open(f,'rb').read(); s.j,P,I,J,W,U=load(f); s.P,s.I,s.U=P.astype(float),I.astype(int),U.astype(float); s.T=tex(f,s.j).copy(); s.H,s.W=s.T.shape[:2]; t=s.P[s.I]; N=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); s.N=N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12); s.ball=set()
    def texels(s,lo,hi,faces=None):
        """dots of the texture on faces that reach into the box: ix, iy, place, face"""
        t=s.P[s.I]; ok=(t.min(1)<hi).all(1)&(t.max(1)>lo).all(1); K=np.nonzero(ok)[0]; out=[]
        for k in K:
            if k in s.ball or (faces is not None and k not in faces): continue
            q=s.U[s.I[k]]%1*[s.W,s.H]-.5; a,c=q[:,0],q[:,1]; ar=(a[1]-a[0])*(c[2]-c[0])-(a[2]-a[0])*(c[1]-c[0])
            if abs(ar)<1e-9: continue
            X=np.arange(max(0,int(a.min())-2),min(s.W,int(a.max())+4)); Y=np.arange(max(0,int(c.min())-2),min(s.H,int(c.max())+4)); gx,gy=np.meshgrid(X,Y); l1=((gx-a[0])*(c[2]-c[0])-(a[2]-a[0])*(gy-c[0]))/ar; l2=((a[1]-a[0])*(gy-c[0])-(gx-a[0])*(c[1]-c[0]))/ar; l0=1-l1-l2
            e=-1.6*max(np.hypot(a[0]-a[1],c[0]-c[1]),np.hypot(a[2]-a[1],c[2]-c[1]),np.hypot(a[0]-a[2],c[0]-c[2]))/abs(ar); m=(l0>=e)&(l1>=e)&(l2>=e)
            p=(l0[...,None]*s.P[s.I[k,0]]+l1[...,None]*s.P[s.I[k,1]]+l2[...,None]*s.P[s.I[k,2]])[m]; inn=((l0>=-.01)&(l1>=-.01)&(l2>=-.01))[m]; out.append(np.c_[gx[m],gy[m],p,np.full(m.sum(),k),inn])
        A=np.concatenate(out); A=A[np.argsort(A[:,6],kind='stable')]; _,ix=np.unique(A[::-1,1]*s.W+A[::-1,0],return_index=True); A=A[len(A)-1-ix]; return A[:,0].astype(int),A[:,1].astype(int),A[:,2:5],A[:,5].astype(int)
    def put(s,ix,iy,col,k):
        o=s.T[iy,ix].astype(float); s.T[iy,ix]=(o*(1-k[:,None])+col*k[:,None]).clip(0,255).round().astype('u1')
    def front(s,z0,z1,y0,y1,S=.00015,faces=None): return project(s.P,s.I if faces is None else s.I[faces],s.U,s.T,z0,z1,y0,y1,S)
    def drop(s,test):
        """takes out whole loose pieces"""
        c=comps(s.P,s.I); t=c[s.I[:,0]]; keep=np.ones(len(s.I),bool)
        for k in set(t):
            v=np.unique(s.I[t==k])
            if test((t==k).sum(),s.P[v].min(0),s.P[v].max(0)): keep[t==k]=False
        print('  pieces out: faces',(~keep).sum()); s.keep=keep
    def save(s,o):
        j=json.loads(json.dumps(s.j)); n=struct.unpack_from('<I',s.b,12)[0]; bn=bytearray(s.b[28+n:28+n+struct.unpack_from('<I',s.b,20+n)[0]])
        def add(raw):
            while len(bn)%4: bn.append(0)
            j['bufferViews'].append(dict(buffer=0,byteOffset=len(bn),byteLength=len(raw))); bn.extend(raw); return len(j['bufferViews'])-1
        m=j['materials'][j['meshes'][0]['primitives'][0]['material']]; im=j['images'][j['textures'][m['pbrMetallicRoughness']['baseColorTexture']['index']].get('source',0)]; B=io.BytesIO(); Image.fromarray(s.T).save(B,'JPEG',quality=97,subsampling=0); im['bufferView']=add(B.getvalue()); im['mimeType']='image/jpeg'
        if hasattr(s,'keep'): I=s.I[s.keep].astype('<u4'); p=j['meshes'][0]['primitives'][0]; j['accessors'].append(dict(bufferView=add(I.tobytes()),componentType=5125,count=I.size,type='SCALAR')); p['indices']=len(j['accessors'])-1
        while len(bn)%4: bn.append(0)
        j['buffers'][0]['byteLength']=len(bn); J=json.dumps(j,separators=(',',':')).encode(); J+=b' '*(-len(J)%4); open(o,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(J)+len(bn))+struct.pack('<I4s',len(J),b'JSON')+J+struct.pack('<I4s',len(bn),b'BIN\0')+bytes(bn)); print('  saved',o.split('/')[-1])
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def mirror(m,z0,z1,y0,y1,f=.003,S=.00012,deep=.004,eyes=None):
    """paint of the other side of the face, turned over, laid on this one (z0..z1 is the part to be painted)"""
    w0,w1=-z1,-z0; C,Z=m.front(w0-.004,w1+.004,y0-.004,y1+.004,S)
    if eyes is not None:
        _,Ze=m.front(w0-.004,w1+.004,y0-.004,y1+.004,S,eyes); bad=nd.binary_dilation((Ze>-1)&(np.abs(Ze-Z)<1e-5),iterations=2); ix=nd.distance_transform_edt(bad,return_distances=False,return_indices=True); C=C[ix[0],ix[1]]
    ix,iy,p,k=m.texels([0,y0,z0],[9,y1,z1]); Zf=m.front(z0-.004,z1+.004,y0-.004,y1+.004,S)[1]; cx=((p[:,2]-z0+.004)/S).astype(int).clip(0,Zf.shape[1]-1); cy=((y1+.004-p[:,1])/S).astype(int).clip(0,Zf.shape[0]-1); vis=p[:,0]>Zf[cy,cx]-deep
    mx=(-p[:,2]-w0+.004)/S-.5; my=(y1+.004-p[:,1])/S-.5; col=np.stack([nd.map_coordinates(C[...,c].astype(float),[my,mx],order=1,mode='nearest') for c in range(3)],1)
    a=ss(p[:,2],z0,z0+f)*ss(-p[:,2],-z1,-z1+f)*ss(p[:,1],y0,y0+f)*ss(-p[:,1],-y1,-y1+f)*vis*(m.N[k,0]>.02); m.put(ix,iy,col,a); print('  turned over',int((a>.5).sum()))
