"""Tahap 3: hasil gambar->3D (tri/<nama>.npz) menjadi jala ringan ber-UV + tekstur panggang (olah/<nama>.npz, olah/<nama>_{a,n,o}.png).
Pakai: python3 olah.py <nama> [segitiga] [ukuran_tekstur] [putar_derajat]"""
import sys,os,time
import numpy as np, cv2, bpy, bmesh
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scipy.spatial import cKDTree
from mathutils import Vector
from mathutils.bvhtree import BVHTree
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/")
nm=sys.argv[1]; TRI=int(sys.argv[2]) if len(sys.argv)>2 else 8500; UK=int(sys.argv[3]) if len(sys.argv)>3 else 1024; PUT=float(sys.argv[4]) if len(sys.argv)>4 else 0
VOX=float(os.environ.get("VOX","0.0042")); t0=time.time()
def log(*a): print("[%s %.0fs]"%(nm,time.time()-t0),*a,flush=True)
z=np.load(B+"tri/%s.npz"%nm); V=z["v"].astype(np.float64); F=z["f"]; A=z["a"]; GS="gx" in z; GX=z["gx"].astype(np.float64) if GS else V
c,s=np.cos(np.radians(PUT)),np.sin(np.radians(PUT)); R=np.array([[c,-s,0],[s,c,0],[0,0,1]])
GX=GX@R.T; V=V@R.T; N=(A[:,3:6]*2-1)@R.T
bpy.ops.wm.read_factory_settings(use_empty=True)
def objek(v,f,n):
    me=bpy.data.meshes.new(n); me.from_pydata(v.tolist() if len(v)<1 else v,[],f.tolist()); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o); bpy.context.view_layer.objects.active=o; o.select_set(True); return o
from sendi import BUANG,LURUS
if nm in LURUS:
    q=np.array(LURUS[nm]); V[:,0]-=np.interp(V[:,1],q[:,0],q[:,1]); GX=GX.copy(); GX[:,0]-=np.interp(GX[:,1],q[:,0],q[:,1])
for q in BUANG.get(nm,[]):  # kotak sisa bayangan lantai dsb: (min,max)
    k=((V>np.array(q[0]))&(V<np.array(q[1]))).all(1); bg=k[F].any(1)
    if len(q)>2: _n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); bg&=np.abs(_n[:,2])>.8*np.linalg.norm(_n,axis=1)  # hanya bidang datar
    F=F[~bg]
# buang pulau kecil jala rapat
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
def pulau(nv,f):
    e=np.concatenate([f[:,:2],f[:,1:]]); return connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(nv,nv)),directed=False)[1]
lb=pulau(len(V),F); ct=np.bincount(lb); ok=np.isin(lb,np.nonzero(ct>max(300,0.004*ct.max()))[0])
F=F[ok[F[:,0]]]; mp=np.cumsum(ok)-1; F=mp[F]; V=V[ok]; N=N[ok]; W=A[ok,:3]; log("rapat",len(V),len(F))
# ---- alat C: pandangan ortografis
import ctypes,subprocess
_d=os.path.dirname(os.path.abspath(__file__)); _so=B+"lukis.so"
if not os.path.exists(_so): subprocess.check_call(["gcc","-O3","-march=native","-shared","-fPIC","-o",_so,_d+"/lukis.c","-lm"])
LB=ctypes.CDLL(_so); fp=lambda x:x.ctypes.data_as(ctypes.c_void_p)
NP=int(os.environ.get("PANDANG","64")); SK=1150; i_=np.arange(NP)+.5; ph_=np.arccos(1-2*i_/NP); th_=np.pi*(1+5**.5)*i_; ARAH=np.stack([np.cos(th_)*np.sin(ph_),np.sin(th_)*np.sin(ph_),np.cos(ph_)],1)
TG=(V.max(0)+V.min(0))/2; RJ=np.linalg.norm(np.ptp(V,0))/2*1.01
def basis(d): x=np.cross([0,0,1.],d); x/=np.linalg.norm(x); y=np.cross(d,x); return np.stack([x,y,-d])   # z kecil = dekat kamera
def proy(M,P): q=(P-TG)@M.T; q[:,:2]=(q[:,:2]/RJ*.5+.5)*(SK-1); return q
Z_=[]; lihat=np.zeros(len(V),bool); F32=np.ascontiguousarray(F.astype(np.int32))
for d in ARAH:
    M=basis(d); q=proy(M,V).astype(np.float32); q=np.ascontiguousarray(q); zb=np.empty((SK,SK),np.float32); LB.segitiga(len(F32),fp(F32),fp(q),SK,fp(zb)); Z_.append(zb.astype(np.float16)); xi=np.round(q[:,:2]).astype(int); lihat|=q[:,2]<zb[xi[:,1],xi[:,0]]+.003
fl=lihat[F].all(1); log("titik tampak dari luar %.0f%%"%(100*lihat.mean()))
VL,NL=V[lihat],N[lihat]; fgn=np.zeros_like(V); _n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
for k in range(3): np.add.at(fgn,F[:,k],_n)
fgn/=np.linalg.norm(fgn,axis=1,keepdims=True)+1e-12; pn=N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9); ck=(fgn*pn).sum(1); N=np.where((ck>.3)[:,None],.5*pn+.5*fgn,fgn); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-12; NL=N[lihat]
if GS or os.environ.get("ISI"):
    from scipy import ndimage as nd; from skimage.measure import marching_cubes
    lo=V.min(0)-VOX*6; nn_=np.ceil((V.max(0)+VOX*6-lo)/VOX).astype(int); w_=np.zeros(nn_,bool)
    pt=[VL]+[V[F[fl]]@np.zeros(3) if False else (V[F[fl]]*np.array(q)[None,:,None]).sum(1) for q in ((1/3,)*3,(.6,.2,.2),(.2,.6,.2),(.2,.2,.6))]; g=((np.concatenate(pt)-lo)/VOX).astype(int); w_[g[:,0],g[:,1],g[:,2]]=1
    lihatv=np.zeros(nn_,np.uint8); ix=np.stack(np.meshgrid(*[np.arange(q) for q in nn_],indexing="ij"),-1).reshape(-1,3); lv=lihatv.reshape(-1)
    for a_ in range(0,len(ix),1500000):  # ruang luar = terlihat dari >=2 pandangan (tahan lubang jala)
        pw=(lo+(ix[a_:a_+1500000]+.5)*VOX).astype(np.float32); ct=np.zeros(len(pw),np.uint8)
        for d,zb in zip(ARAH,Z_):
            k=np.nonzero(ct<2)[0]
            if not len(k): break
            q=proy(basis(d),pw[k]); xi=np.round(q[:,:2]).astype(int).clip(0,SK-1); ct[k]+=(q[:,2]<zb[xi[:,1],xi[:,0]]-.002)
        lv[a_:a_+1500000]=ct
    padat=(lihatv<2)|w_; padat=nd.binary_opening(padat,iterations=1)|w_; log("isi %.4f"%(padat.sum()*VOX**3)); lp=nd.label(padat)[0]; cp=np.bincount(lp.ravel()); cp[0]=0; padat=np.isin(lp,np.nonzero(cp>.01*cp.max())[0]); fld=nd.gaussian_filter(padat.astype(np.float32),.8); v,f,_,_=marching_cubes(fld,.45); v=lo+(v+.5)*VOX; f=f[:,::-1] if np.einsum("ij,ij->i",v[f[:,0]],np.cross(v[f[:,1]],v[f[:,2]])).sum()<0 else f; log("isi padat",len(f))
else:
    o=objek(V,F,"m"); md=o.modifiers.new("r","REMESH"); md.mode="VOXEL"; md.voxel_size=VOX; md.adaptivity=0; bpy.ops.object.modifier_apply(modifier="r")
    me=o.data; v=np.empty(len(me.vertices)*3); me.vertices.foreach_get("co",v); v=v.reshape(-1,3); me.calc_loop_triangles(); f=np.empty(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get("vertices",f); f=f.reshape(-1,3); bpy.data.objects.remove(o)
lb=pulau(len(v),f); keep=[]
for i in range(lb.max()+1):
    g=f[lb[f[:,0]]==i]; vol=np.einsum("ij,ij->i",v[g[:,0]],np.cross(v[g[:,1]],v[g[:,2]])).sum()/6
    if vol>1e-5: keep.append(i)
ok=np.isin(lb,keep); f=f[ok[f[:,0]]]; mp=np.cumsum(ok)-1; f=mp[f]; v=v[ok]; o=objek(v,f,"m")
sm=o.modifiers.new("s","CORRECTIVE_SMOOTH"); sm.iterations=4; sm.factor=0.5; sm.use_only_smooth=True; bpy.ops.object.modifier_apply(modifier="s")
d=o.modifiers.new("d","DECIMATE"); d.ratio=TRI/len(f); d.use_collapse_triangulate=True
if os.environ.get("SIM"): d.use_symmetry=True; d.symmetry_axis="X"
bpy.ops.object.modifier_apply(modifier="d")
bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.dissolve_degenerate(bm,dist=1e-5,edges=bm.edges); bmesh.ops.triangulate(bm,faces=bm.faces); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
KT=cKDTree(VL)
# tarik titik jala ringan ke permukaan asli
for q in bm.verts:
    d_,i__=KT.query(np.array(q.co),k=6); w=np.exp(-(d_/.004)**2)*np.clip(NL[i__]@np.array(q.normal),0,1)+1e-9
    if d_[0]<.012 and w.sum()>1e-6: q.co=Vector(np.array(q.co)*.25+.75*(VL[i__]*w[:,None]).sum(0)/w.sum())
# bagian tipis (selaput sayap, telinga, kain): jaga tebal minimum supaya dua sisi tidak saling menembus
bm.normal_update(); bv_=BVHTree.FromBMesh(bm); gs_={}
for q in bm.verts:
    h=bv_.ray_cast(q.co-q.normal*1e-4,-q.normal,.0075)
    if h[0] is not None: gs_[q]=(.0075-h[3])*.5
for q,d in gs_.items(): q.co=q.co+q.normal*d
bm.to_mesh(o.data); bm.free(); me=o.data; log("ringan",len(me.polygons))
for p in me.polygons: p.use_smooth=True
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=np.radians(float(os.environ.get("SUDUT","72"))),island_margin=0.004,area_weight=0.6)
bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=0.0035,rotate=True)
bpy.ops.object.mode_set(mode="OBJECT")
nv=len(me.vertices); v=np.empty(nv*3); me.vertices.foreach_get("co",v); v=v.reshape(-1,3)
f=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get("vertices",f); f=f.reshape(-1,3)
uv=np.empty(len(me.loops)*2); me.uv_layers[0].uv.foreach_get("vector",uv); uv=uv.reshape(-1,3,2)*.985; me.uv_layers[0].uv.foreach_set("vector",uv.reshape(-1).astype(np.float32))  # lajur atas (v>.988) disisakan untuk rongga mulut/gigi
vn=np.empty(nv*3); me.vertices.foreach_get("normal",vn); vn=vn.reshape(-1,3)
me.calc_tangents(); tg=np.empty(len(me.loops)*3); me.loops.foreach_get("tangent",tg); tg=tg.reshape(-1,3,3); bs=np.empty(len(me.loops)); me.loops.foreach_get("bitangent_sign",bs); bs=bs.reshape(-1,3)
ln=np.empty(len(me.loops)*3); me.loops.foreach_get("normal",ln); ln=ln.reshape(-1,3,3)
# raster UV -> texel
U=UK; idx=np.full((U,U),-1,np.int32); px=uv*U-0.5
for i in range(len(f)):
    t=np.stack([px[i,:,0],U-1-px[i,:,1]],-1); cv2.fillConvexPoly(idx,np.round(t*16).astype(np.int32),i,lineType=8,shift=4)
ys,xs=np.nonzero(idx>=0); T=idx[ys,xs]; P=np.stack([xs,U-1-ys],-1).astype(float); a,b,c_=px[T,0],px[T,1],px[T,2]
def cr(p,q): return p[:,0]*q[:,1]-p[:,1]*q[:,0]
ar=cr(b-a,c_-a); ar[np.abs(ar)<1e-9]=1e-9; w1=cr(P-a,c_-a)/ar; w2=cr(b-a,P-a)/ar; w=np.clip(np.stack([1-w1-w2,w1,w2],-1),0,1); w/=w.sum(1,keepdims=True)
pos=np.einsum("ij,ijk->ik",w,v[f[T]]); nl=np.einsum("ij,ijk->ik",w,ln[T]); nl/=np.linalg.norm(nl,axis=1,keepdims=True)+1e-9
tt=np.einsum("ij,ijk->ik",w,tg[T]); tt-=nl*(tt*nl).sum(1,keepdims=True); tt/=np.linalg.norm(tt,axis=1,keepdims=True)+1e-9; bt=np.cross(nl,tt)*bs[T,0][:,None]
log("texel",len(T),"isi %.0f%%"%(100*len(T)/U/U))
# titik permukaan rapat terdekat yang searah normal
dd,ii=KT.query(pos,k=8,workers=2); nn=NL[ii]; nn/=np.linalg.norm(nn,axis=-1,keepdims=True)+1e-9
q=np.exp(-(dd/0.0035)**2)*np.clip(np.einsum("ijk,ik->ij",nn,nl)+0.3,0.001,None)+1e-12; q/=q.sum(1,keepdims=True)
nh=np.einsum("ij,ijk->ik",q,nn); nh/=np.linalg.norm(nh,axis=1,keepdims=True)+1e-9; ph=np.einsum("ij,ijk->ik",q,VL[ii]); wm=np.einsum("ij,ijk->ik",q,W[lihat][ii])
# warna dari gaussian terdekat (kovarians + kepadatan)
if GS:
    gs=z["gs"].astype(np.float64); r=z["gr"].astype(np.float64); r/=np.linalg.norm(r,axis=1,keepdims=True); w0,x,y,zz=r.T
    RM=np.stack([1-2*(y*y+zz*zz),2*(x*y-w0*zz),2*(x*zz+w0*y),2*(x*y+w0*zz),1-2*(x*x+zz*zz),2*(y*zz-w0*x),2*(x*zz-w0*y),2*(y*zz+w0*x),1-2*(x*x+y*y)],-1).reshape(-1,3,3); RM=R@RM
    go=np.ascontiguousarray(np.clip(z["go"],0,1).astype(np.float32)); gc=np.ascontiguousarray(np.clip(z["gc"],0,1).astype(np.float32)); L_=RM*gs[:,None,:]; CV=L_@L_.transpose(0,2,1); sc_=.5*(SK-1)/RJ
    acc=np.zeros((len(pos),3)); wa=np.zeros(len(pos))
    for d,zb in zip(ARAH,Z_):
        M=basis(d); q=proy(M,GX); c2=(M[:2]@CV@M[:2].T)*sc_**2; c2=np.ascontiguousarray(np.stack([c2[:,0,0],c2[:,0,1],c2[:,1,1]],-1).astype(np.float32)); xy=np.ascontiguousarray(q[:,:2].astype(np.float32)); ur=np.ascontiguousarray(np.argsort(q[:,2]).astype(np.int32)); I_=np.empty((SK,SK,3),np.float32); T_=np.empty((SK,SK),np.float32)
        LB.gaussian(len(ur),fp(ur),fp(xy),fp(c2),fp(gc),fp(go),SK,fp(I_),fp(T_))
        fc=nh@d; k=np.nonzero(fc>.25)[0]; p=proy(M,ph[k]); xi=np.round(p[:,:2]).astype(int).clip(0,SK-1); vis=p[:,2]<zb[xi[:,1],xi[:,0]]+.005; k=k[vis]; p=p[vis].astype(np.float32)
        sm_=lambda im:cv2.remap(im,p[None,:,0],p[None,:,1],cv2.INTER_LINEAR)[0]
        al=1-np.concatenate([cv2.remap(T_,p[None,a_:a_+30000,0],p[None,a_:a_+30000,1],cv2.INTER_LINEAR)[0] for a_ in range(0,len(p),30000)]) if len(p) else np.zeros(0)
        cl=np.concatenate([cv2.remap(I_,p[None,a_:a_+30000,0],p[None,a_:a_+30000,1],cv2.INTER_LINEAR)[0] for a_ in range(0,len(p),30000)]) if len(p) else np.zeros((0,3))
        w_=(fc[k]**5)*np.clip((al-.6)/.4,0,1); acc[k]+=cl/np.maximum(al,.3)[:,None]*w_[:,None]; wa[k]+=w_
    ok_=wa>.02; col=acc/np.maximum(wa,1e-6)[:,None]; log("tertutup %.1f%% texel"%(100*(~ok_).mean()))
    if (~ok_).any(): d_,i__=cKDTree(pos[ok_][::3]).query(pos[~ok_],k=4); col[~ok_]=col[ok_][::3][i__].mean(1)
else: col=wm
log("warna; beda jala-gaussian %.3f"%np.abs(col-wm).mean())
# AO dari jala ringan (sinar belahan)
bv=BVHTree.FromPolygons([Vector(q) for q in v],f.tolist()); rg=np.random.default_rng(1); H=rg.normal(size=(40,3)); H/=np.linalg.norm(H,axis=1,keepdims=True); ao=np.empty(nv)
for i in range(nv):
    h=H*np.sign(H@vn[i])[:,None]+vn[i]*0.25; o0=v[i]+vn[i]*0.006; k=0
    for d_ in h:
        k+=bv.ray_cast(Vector(o0),Vector(d_),0.35)[0] is None
    ao[i]=k/40
ao=np.clip(ao*1.15,0,1); aot=np.einsum("ij,ij->i",w,ao[f[T]]); log("ao %.2f"%ao.mean())
nt=np.stack([(nh*tt).sum(1),(nh*bt).sum(1),np.maximum((nh*nl).sum(1),0.15)],-1); nt/=np.linalg.norm(nt,axis=1,keepdims=True)
def simpan(d,n,df):
    im=np.zeros((U,U,3),np.float32); im[:]=df; m=(idx>=0).astype(np.uint8); im[ys,xs]=d
    # lebarkan tepi pulau
    for _ in range(4):
        k=cv2.dilate(m,np.ones((3,3),np.uint8)); bl=cv2.blur(im*m[...,None],(3,3)); bw=cv2.blur(m.astype(np.float32),(3,3)); new=(k>0)&(m==0); im[new]=(bl/np.maximum(bw,1e-6)[...,None])[new]; m=k
    ds=cv2.distanceTransformWithLabels((m==0).astype(np.uint8),cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL)[1]; yy,xx=np.nonzero(m); lut=np.zeros((ds.max()+1,2),int); lut[ds[yy,xx]]=np.stack([yy,xx],-1); g=lut[ds]; im=im[g[...,0],g[...,1]]
    cv2.imwrite(B+"olah/%s_%s.png"%(nm,n),(np.clip(im,0,1)[...,::-1]*255+0.5).astype(np.uint8)); return im
simpan(col,"a",0.5); simpan(nt*0.5+0.5,"n",(.5,.5,1)); simpan(np.repeat(aot[:,None],3,1),"o",1)
np.savez(B+"olah/%s.npz"%nm,v=v,f=f,uv=uv,vn=vn,ao=ao); np.savez(B+"olah/%s_peta.npz"%nm,ys=ys.astype(np.int16),xs=xs.astype(np.int16),pos=pos.astype(np.float32),nh=nh.astype(np.float32),nl=nl.astype(np.float32),tt=tt.astype(np.float32),bt=bt.astype(np.float32),ao=aot.astype(np.float32),idx=(idx>=0)); log("selesai")
import resource; log("puncak",resource.getrusage(resource.RUSAGE_SELF).ru_maxrss//1024,"MB")
