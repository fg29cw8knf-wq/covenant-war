import sys; sys.path.insert(0,'/home/claude/render/ppl')
from paint import *
D='/home/claude/render/newm/'; todo=sys.argv[1:] or ['tilly','corin_mam','wren','nell2']
def eyes(n): return [e['faces'] for e in json.load(open(f'/home/claude/render/ppl/p_{n}_eyes.json'))]
if 'tilly' in todo:
    print('tilly'); m=M(D+'e_tilly.glb'); R,L=eyes('tilly'); m.ball=set(R)|set(L); mirror(m,-.042,-.006,.877,.910,eyes=R)
    # her freckles, as Kit drew them: over the nose and the tops of the cheeks
    ix,iy,p,k=m.texels([0,.855,-.040],[9,.892,.040]); g=np.random.default_rng(11); q=[]
    while len(q)<150:
        z,y=g.normal(0,.0155),g.normal(.8785,.0052)
        if abs(z)>.036 or y<.864 or y>.8865-.06*max(0,abs(z)-.012) and abs(z)>.012: continue
        if all(np.hypot(z-a,y-b)>.0011 for a,b,*_ in q): q.append((z,y,g.uniform(.00036,.00078),g.uniform(.28,.62)))
    a=np.zeros(len(p))
    for z,y,r,o in q: a=np.maximum(a,o*(1-ss(np.hypot(p[:,2]-z,p[:,1]-y),r*.55,r*1.25)))
    a*=m.N[k,0]>.25; o=m.T[iy,ix].astype(float); m.put(ix,iy,o*np.array([.74,.55,.44]),a); print('  freckles',len(q),int((a>.2).sum())); m.save(D+'f_tilly.glb')
if 'corin_mam' in todo:
    print('corin_mam'); m=M(D+'e_corin_mam.glb'); R,L=eyes('corin_mam'); m.ball=set(R)|set(L)
    for s in (1,-1):
        z0,z1=sorted((s*.024,s*.040)); ix,iy,p,k=m.texels([0,.917,z0],[9,.934,z1]); z=np.abs(p[:,2]); o=m.T[iy,ix].astype(float); C,Z=m.front(z0,z1,.917,.934,.0001); c=C[Z>-1]; sk=np.median(c[c.sum(1)>np.percentile(c.sum(1),55)],0); print('  skin',sk)
        a=ss(z,.0255,.0295)*(1-ss(z,.0375,.0395))*ss(p[:,1],.9185,.9205)*(1-ss(p[:,1],.9285,.9325)); dark=ss(sk.sum()-o.sum(1),25,110); m.put(ix,iy,sk*.97+(o-o.mean(0))*.12,a*dark*.9)
    m.save(D+'f_corin_mam.glb')
if 'wren' in todo:
    print('wren'); m=M(D+'e_wren.glb'); R,L=eyes('wren'); m.ball=set(R)|set(L); m.drop(lambda n,lo,hi:n<130 and hi[1]<.865 and lo[1]>.85); mirror(m,.021,.042,.890,.9145,f=.004,deep=.0025); m.save(D+'f_wren.glb')
if 'nell2' in todo:
    print('nell2'); m=M(D+'e_nell2.glb'); R,L=eyes('nell2'); m.ball=set(R)|set(L); ix,iy,p,k=m.texels([.085,.868,-.024],[9,.886,.006]); o=m.T[iy,ix].astype(float); pale=(o[:,2]>o[:,0]*.66); print('  pale',pale.sum(),o[pale].mean(0) if pale.any() else '',p[pale].min(0) if pale.any() else '',p[pale].max(0) if pale.any() else '','skin',np.median(o[~pale],0)); m.put(ix,iy,np.median(o[~pale],0)*np.ones((len(o),1))*.9,ss(o[:,2]/o[:,0].clip(1),.55,.66)); m.save(D+'f_nell2.glb')
