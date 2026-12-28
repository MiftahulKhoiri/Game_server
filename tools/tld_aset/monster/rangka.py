"""Tahap 4: olah/<nama>.npz + sendi.py -> rangka, bobot, klip -> assets/monster/<nama>.glb (tanpa tekstur; bahan dipasang monster.gd). Pakai: python3 rangka.py nama..."""
import sys,os,json,numpy as np,bpy,time
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import gerak,hewan; from sendi import SENDI
from mathutils import Matrix,Vector
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); OUT=os.environ.get("KELUAR",os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../../client/games/the_last_dragon_2/assets/monster/")); os.makedirs(OUT,exist_ok=True)
KELAS={"biped":gerak.Biped,"kaki4":hewan.Kaki4,"kelelawar":hewan.Kelelawar,"serangga":hewan.Serangga,"ular":hewan.Ular,"unggas":hewan.Unggas}
def jarak_ruas(P,a,b): ab=b-a; t=np.clip((P-a)@ab/(ab@ab+1e-12),0,1); return np.linalg.norm(P-a-t[:,None]*ab,axis=1)
def mulut(v,f,uv,vn,m,GRP):
    """m: garis=[(y,z)...] garis bibir dari depan ke belakang, lebar, dalam; memotong bibir lalu menambah langit-langit, lantai mulut, lidah, gigi. GRP[k]=nama tulang wajib titik tambahan"""
    g=np.array(sorted(m["garis"])); yb=g[-1,0]; lb=m["lebar"]; dl=(v[:,1]<yb)&(np.abs(v[:,0])<lb*1.6)&(v[:,2]>m.get("zmin",-9)); zl=np.interp(v[:,1],g[:,0],g[:,1]); bw=dl&(v[:,2]<zl)
    k=bw[f].sum(1); in_=dl[f].all(1); pt=(k>0)&(k<3)&in_
    # titik bibir digandakan supaya potongan rapat: segitiga memotong ikut rahang atas, titik bawahnya disalin
    f=f.copy(); n0=len(v); us=np.unique(f[pt][bw[f[pt]]]); mp=-np.ones(n0,int); mp[us]=n0+np.arange(len(us)); fp=f[pt]; fp=np.where(bw[fp],mp[fp],fp); f[pt]=fp; v=np.r_[v,v[us]]; vn=np.r_[vn,vn[us]]; v[n0:,2]=np.interp(v[n0:,1],g[:,0],g[:,1])+.0005
    nama={i:"rahang" for i in np.nonzero(bw)[0]}; nama.update({n0+i:"kepala" for i in range(len(us))}); nama.update({i:"kepala" for i in np.nonzero(dl&~bw)[0] if v[i,1]<yb-.25*np.ptp(g[:,0])})
    V=[v];F=[f];U=[uv];N=[vn]; ys=np.linspace(g[0,0]*.97+g[-1,0]*.03,yb,9); ty=lambda y:np.interp(y,g[:,0],g[:,1])
    def lebar(y): t=(y-g[0,0])/np.ptp(g[:,0]); return lb*(.42+.58*np.clip(t*1.6,0,1)**.6)
    def tambah(P,T,uvt,bn,arah):
        b=sum(len(q) for q in V); P=np.array(P,float); T=np.array(T,int); n=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); vnn=np.zeros_like(P); [np.add.at(vnn,T[:,q],n) for q in range(3)]; vnn/=np.linalg.norm(vnn,axis=1,keepdims=True)+1e-12
        if arah is not None and (vnn@np.array(arah,float)).mean()<0: T=T[:,::-1]; vnn=-vnn
        V.append(P);F.append(T+b);N.append(vnn);U.append(np.stack([np.clip((P[T][:,:,1]-g[0,0])/np.ptp(g[:,0]),.02,.98)*.29,np.full((len(T),3),.9945)],-1) if uvt is None else np.tile(np.array(uvt,float)[None,None],(len(T),3,1))); nama.update({b+i:bn for i in range(len(P))})
    for bn,sg in (("kepala",1),("rahang",-1)):
        P=[];Q=[]
        for y in ys:
            w=lebar(y)*.93; h=m["dalam"]*sg*np.sin(np.pi*np.clip((y-g[0,0])/np.ptp(g[:,0]),.12,.9)); P+=[(-w,y,ty(y)-sg*.001),(-w*.6,y,ty(y)+h*.8),(0,y,ty(y)+h),(w*.6,y,ty(y)+h*.8),(w,y,ty(y)-sg*.001)]
        for i in range(8):
            for j in range(4): a=i*5+j; Q+=[(a,a+5,a+6),(a,a+6,a+1)]
        tambah(P,Q,None,bn,(0,0,-sg))
        ng=m.get("gigi",9); r=m.get("besar",.006)
        for s_ in (1,-1):
            for i in range(ng):
                t=(i+.4)/ng; y=ys[0]+(ys[-1]-ys[0])*t*.86; q=r*(1.9 if i in(1,2) else (.75+.5*((i*7)%3)/2)); w=lebar(y)*.90*s_; c=np.array([w,y,ty(y)+sg*r*.2]); tip=c+np.array([-s_*q*.25,q*.35,-sg*q*1.7]); P=[c+np.array([np.cos(a)*q*.42,np.sin(a)*q*.5,0]) for a in np.arange(5)*2*np.pi/5]+[tip]; tambah(P,[(j,(j+1)%5,5) for j in range(5)],(.55,.9945),bn,None)
                if (N[-1]@np.ones(3)).sum()!=0 and np.einsum("ij,ij->i",N[-1][:5],np.array(P[:5])-c).mean()<0: F[-1]=F[-1][:,::-1]; N[-1]=-N[-1]
    # lidah
    P=[];Q=[]; L_=np.linspace(yb-.02*0,g[0,0]*.75+yb*.25,7)
    for i,y in enumerate(L_): w=lb*.45*(1-.75*(i/6)**2); z_=ty(y)-m["dalam"]*.35; P+=[(-w,y,z_-.002),(0,y,z_+.003),(w,y,z_-.002)]
    for i in range(6):
        for j in range(2): a=i*3+j; Q+=[(a,a+3,a+4),(a,a+4,a+1)]
    tambah(P,Q,(.35,.9945),"rahang",(0,0,1)); GRP.update(nama); return np.concatenate(V),np.concatenate(F),np.concatenate(U),np.concatenate(N)
def mata3d(v,f,uv,vn,daftar,GRP):
    """bola mata + manik celah + kelopak; daftar: (y,z,jari,arah buka (x,y,z), celah?)"""
    from mathutils.bvhtree import BVHTree
    bv=BVHTree.FromPolygons([Vector(q) for q in v],f.tolist()); V=[v];F=[f];U=[uv];N=[vn]; nt=len(v); vu=np.zeros((len(v),2)); vu[f.reshape(-1)]=uv.reshape(-1,2)
    def bola(c,r,sk,uvt,pilih=None,nn=12,mm=8,Rr=np.eye(3)):
        P=[];T=[]
        for i in range(mm+1):
            for j in range(nn): t=np.pi*i/mm;p=2*np.pi*j/nn; P.append([np.sin(t)*np.cos(p),np.sin(t)*np.sin(p),np.cos(t)])
        P=np.array(P); T=[(i*nn+j,(i+1)*nn+j,(i+1)*nn+(j+1)%nn) for i in range(mm) for j in range(nn)]+[(i*nn+j,(i+1)*nn+(j+1)%nn,i*nn+(j+1)%nn) for i in range(mm) for j in range(nn)]; T=np.array(T)
        n=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); T=np.where((np.einsum("ij,ij->i",n,P[T].mean(1))<0)[:,None],T[:,::-1],T); T=T[np.linalg.norm(n,axis=1)>1e-9]
        if pilih is not None: T=T[pilih(P[T].mean(1))]
        b=sum(len(q) for q in V); Q=(P*np.array(sk))@Rr.T*r+c; nq=(P/np.array(sk))@Rr.T; V.append(Q);N.append(nq/np.linalg.norm(nq,axis=1,keepdims=True));F.append(T+b);U.append(np.tile(np.array(uvt,float)[None,None],(len(T),3,1))); GRP.update({b+i:"kepala" for i in range(len(P))})
    for y,z,r,ar,cl in daftar:
        for s in (1,-1):
            h=bv.ray_cast(Vector((s*.5,y,z)),Vector((-s,0,0))); x=h[0][0] if h[0] is not None else s*.03; c=np.array([x-s*r*.60,y,z]); d=np.array(ar,float)*[s,1,1]; d/=np.linalg.norm(d); up=np.array([0,0,1.])-d*d[2]; up/=np.linalg.norm(up); sd=np.cross(up,d); Rr=np.stack([sd,up,d],1)
            bola(c,r,(1,1,1),(.77,.9945)); bola(c+d*r*.62,r,(.17 if cl else .38,.62 if cl else .38,.44),(.92,.9945),Rr=Rr)
            k=np.argmin(np.linalg.norm(v-(c+np.array([0,r*2.2,r*.6])),axis=1)); bola(c,r*1.24,(1.12,1.0,1.0),vu[k],pilih=lambda q:~((q[:,2]>.10)&(np.abs(q[:,1]*1.35+.12+q[:,0]*.0)<.62)),nn=16,mm=12,Rr=Rr)
    return np.concatenate(V),np.concatenate(F),np.concatenate(U),np.concatenate(N)
def buat(nm):
    t0=time.time(); S=SENDI[nm]; z=np.load(B+"olah/%s.npz"%S.get("jala",nm)); v,f,uv,vn=z["v"].copy(),z["f"],z["uv"],z["vn"]
    if "geser" in S: v=v+np.array(S["geser"])
    LS=S["L"]; GRP={}
    if "mata" in S: v,f,uv,vn=mata3d(v,f,uv,vn,S["mata"],GRP)
    if "mulut" in S: v,f,uv,vn=mulut(v,f,uv,vn,S["mulut"],GRP)
    if "proporsi" in S:  # ubah bentuk badan (dan sendi ikut): fungsi titik (n,3)->(n,3)
        h_=S["proporsi"]; v=h_(v); ub=lambda q:tuple(h_(np.array([q],float))[0]) if len(q)==3 and not isinstance(q[0],(tuple,list,np.ndarray)) else [ub(w) for w in q]; LS={k:(q if np.isscalar(q) else ub(q)) for k,q in LS.items()}
        fn_=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); vn=np.zeros_like(v); [np.add.at(vn,f[:,k],fn_) for k in range(3)]; vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-12
    if "ekor_tabung" in S:  # ekor telanjang bercincin
        r0,r1=S["ekor_tabung"]; Q=np.array(LS["ekor"],float); tt=np.linspace(0,len(Q)-1,34); C_=np.stack([np.interp(tt,np.arange(len(Q)),Q[:,k]) for k in range(3)],1); C_[1:-1]=(C_[:-2]+2*C_[1:-1]+C_[2:])/4; b=len(v); P=[];Nn=[];T=[]
        for i,c in enumerate(C_):
            r=(r0+(r1-r0)*(i/33)**.7)*(1+.05*(i%2))
            for j in range(8): a=2*np.pi*j/8; n_=np.array([np.cos(a),0,np.sin(a)]); P.append(c+n_*r); Nn.append(n_)
        for i in range(33):
            for j in range(8): e=(j+1)%8; T+=[(b+i*8+j,b+i*8+e,b+(i+1)*8+e),(b+i*8+j,b+(i+1)*8+e,b+(i+1)*8+j)]
        T=np.array(T); PP=np.r_[v,np.array(P)]; q=T[0]; T=T if np.cross(PP[q[1]]-PP[q[0]],PP[q[2]]-PP[q[0]])@np.array(Nn[0])>0 else T[:,::-1]; v=PP; vn=np.r_[vn,np.array(Nn)]; f=np.r_[f,T]; uv=np.r_[uv,np.tile(np.array((.35,.9945))[None,None],(len(T),3,1))]
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps=gerak.FPS
    me=bpy.data.meshes.new(nm); me.from_pydata(v,[],f.tolist()); ul=me.uv_layers.new(name="UVMap"); ul.uv.foreach_set("vector",uv.reshape(-1).astype(np.float32)); me.polygons.foreach_set("use_smooth",np.ones(len(f),bool)); me.materials.append(bpy.data.materials.new("monster"))
    try: me.normals_split_custom_set_from_vertices(vn)
    except Exception as e: print(e)
    ob=bpy.data.objects.new("badan",me); bpy.context.collection.objects.link(ob)
    M=KELAS[S["jenis"]](LS,S.get("gaya",{})); r=M.r
    ad=bpy.data.armatures.new("rangka"); ar=bpy.data.objects.new("rangka",ad); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active=ar; bpy.ops.object.mode_set(mode="EDIT")
    for n in r.nama:
        e=ad.edit_bones.new(n); e.head=r.h[n]; t=r.t[n]; e.tail=t if np.linalg.norm(t-r.h[n])>1e-3 else r.h[n]+[0,0,.02]; e.parent=ad.edit_bones[r.induk[n]] if r.induk[n] else None; e.use_deform=n!="akar"; e.roll=0
    bpy.ops.object.mode_set(mode="OBJECT")
    # bobot panas Blender; titik yang gagal memakai jarak ruas
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); ar.select_set(True); bpy.context.view_layer.objects.active=ar
    try: bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    except Exception as e: print("bobot otomatis gagal",e); bpy.ops.object.parent_set(type="ARMATURE_NAME")
    bn=[n for n in r.nama if n!="akar"]; W=np.zeros((len(v),len(bn))); gi={g.index:bn.index(g.name) for g in ob.vertex_groups if g.name in bn}
    for i,vt in enumerate(me.vertices):
        for g in vt.groups:
            if g.group in gi: W[i,gi[g.group]]=g.weight
    J=np.stack([jarak_ruas(v,r.h[n],r.t[n]) for n in bn],1); lem=W.sum(1)<1e-3; print(nm,"titik tanpa bobot panas:",lem.sum(),"/",len(v))
    if S.get("bobot")=="jarak" or lem.mean()>.5: lem[:]=True
    wj=1/(J+0.004)**S.get("pangkat",5); wj/=wj.sum(1,keepdims=True); W[lem]=wj[lem]
    if "tulang" in z.files: tl=z["tulang"]; W[:]=0; W[np.arange(len(v)),[bn.index(str(q)) if str(q) in bn else bn.index("dada") for q in tl]]=1; S=dict(S,halus=0)
    def paksa():
        for i,n in GRP.items(): W[i]=0; W[i,bn.index(n)]=1
    if "atur" in S: W=S["atur"](v,W,bn,r,J)
    # haluskan lewat tetangga jala
    from scipy.sparse import coo_matrix
    e=np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]); K=coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(v),)*2); K=((K+K.T)>0).astype(float); dg=np.asarray(K.sum(1)).ravel(); 
    for _ in range(S.get("halus",2)): W=0.5*W+0.5*(K@W)/np.maximum(dg,1)[:,None]
    paksa(); W/=W.sum(1,keepdims=True)+1e-12; o=np.argsort(-W,1)[:,4:]; np.put_along_axis(W,o,0,1); W[W<.01]=0; W/=W.sum(1,keepdims=True)+1e-12
    ob.vertex_groups.clear()
    for j,n in enumerate(bn):
        g=ob.vertex_groups.new(name=n)
        for i in np.nonzero(W[:,j])[0]: g.add([int(i)],float(W[i,j]),"REPLACE")
    # klip
    rest={n:np.array(ad.bones[n].matrix_local) for n in r.nama}; inv={n:np.linalg.inv(rest[n]) for n in r.nama}
    for pb in ar.pose.bones: pb.rotation_mode="QUATERNION"
    ar.animation_data_create(); meta={"klip":{}}; zmin={}
    IDX=np.argsort(-W,1)[:,:4]; WW=np.take_along_axis(W,IDX,1); vh=np.c_[v,np.ones(len(v))]
    hanya=os.environ.get("KLIP"); 
    for k,(fn,dur,ul_) in M.klip().items():
        if hanya and k not in hanya.split(","): continue
        nf=max(2,int(round(dur*gerak.FPS))); act=bpy.data.actions.new(k); ar.animation_data.action=act; pv={}; zs=[]
        Q={n:[] for n in r.nama}; X={n:[] for n in r.nama}
        for i in range(nf+1):
            q=fn((i%nf)/nf if ul_ else i/nf); 
            if i%4==0 and k!="die" or (k=="die" and i in(0,nf)):
                DD=np.stack([q.D(n) for n in bn]); xx=np.einsum("vk,vkab,vb->va",WW,DD[IDX],vh); zs.append(xx[:,2].min())
            for n in r.nama:
                Dn=q.D(n)@rest[n]; I=r.induk[n]; loc=(inv[I]@rest[n]) if I else rest[n]; pr=np.linalg.inv(q.D(I)@rest[I]) if I else np.eye(4); m=Matrix((np.linalg.inv(loc)@pr@Dn).tolist()); a,b,_=m.decompose()
                if n in pv and pv[n].dot(b)<0: b.negate()
                pv[n]=b; Q[n].append(tuple(b)); X[n].append(tuple(a))
        sl=act.slots.new("OBJECT","rangka"); ar.animation_data.action_slot=sl; cb=act.layers.new("L").strips.new(type="KEYFRAME").channelbag(sl,ensure=True)
        for n in r.nama:
            for pth,D_,c in (("rotation_quaternion",Q,4),("location",X,3)):
                d=np.array(D_[n]); 
                if pth=="location" and np.abs(d).max()<1e-5: continue
                for c_ in range(c):
                    fc=cb.fcurves.new('pose.bones["%s"].%s'%(n,pth),index=c_); fc.keyframe_points.add(nf+1); co=np.empty((nf+1)*2); co[0::2]=np.arange(nf+1); co[1::2]=d[:,c_]; fc.keyframe_points.foreach_set("co",co); fc.update()
        meta["klip"][k]=dict(dur=nf/gerak.FPS,ulang=ul_); zmin[k]=(round(min(zs),3),round(max(zs),3))
    ar.animation_data.action=None
    meta.update(laju=M.laju(),tinggi=float(v[:,2].max()),dasar=float(v[:,2].min()),panjang=float(np.ptp(v[:,1])),lebar=float(np.ptp(v[:,0])),segitiga=len(f),mulut=(list(np.array(S["L"].get("moncong",S["L"].get("puncak",(0,0,0))),float))),jenis=S["jenis"])
    bpy.ops.export_scene.gltf(filepath=OUT+nm+".glb",export_format="GLB",export_animations=True,export_animation_mode="ACTIONS",export_yup=True,export_materials="EXPORT",export_image_format="NONE",export_force_sampling=False,export_optimize_animation_size=False,export_tangents=False,export_skins=True,export_influence_nb=4,export_def_bones=False,export_reset_pose_bones=True)
    json.dump(meta,open(OUT+nm+".json","w")); print(nm,"lantai per klip",zmin,"%.0fs"%(time.time()-t0),os.path.getsize(OUT+nm+".glb")//1024,"KB",flush=True)
for n in sys.argv[1:]: buat(n)
