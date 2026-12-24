"""Tahap 4: olah/<nama>.npz + sendi.py -> rangka, bobot, klip -> assets/monster/<nama>.glb (tanpa tekstur; bahan dipasang monster.gd). Pakai: python3 rangka.py nama..."""
import sys,os,json,numpy as np,bpy,time
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import gerak,hewan; from sendi import SENDI
from mathutils import Matrix,Vector
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); OUT=os.environ.get("KELUAR",os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../../client/games/adventure/assets/monster/")); os.makedirs(OUT,exist_ok=True)
KELAS={"biped":gerak.Biped,"kaki4":hewan.Kaki4,"kelelawar":hewan.Kelelawar,"serangga":hewan.Serangga,"ular":hewan.Ular,"unggas":hewan.Unggas}
def jarak_ruas(P,a,b): ab=b-a; t=np.clip((P-a)@ab/(ab@ab+1e-12),0,1); return np.linalg.norm(P-a-t[:,None]*ab,axis=1)
def buat(nm):
    t0=time.time(); S=SENDI[nm]; z=np.load(B+"olah/%s.npz"%S.get("jala",nm)); v,f,uv,vn=z["v"].copy(),z["f"],z["uv"],z["vn"]
    if "geser" in S: v=v+np.array(S["geser"])
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps=gerak.FPS
    me=bpy.data.meshes.new(nm); me.from_pydata(v,[],f.tolist()); ul=me.uv_layers.new(name="UVMap"); ul.uv.foreach_set("vector",uv.reshape(-1).astype(np.float32)); me.polygons.foreach_set("use_smooth",np.ones(len(f),bool)); me.materials.append(bpy.data.materials.new("monster"))
    try: me.normals_split_custom_set_from_vertices(vn)
    except Exception as e: print(e)
    ob=bpy.data.objects.new("badan",me); bpy.context.collection.objects.link(ob)
    M=KELAS[S["jenis"]](S["L"],S.get("gaya",{})); r=M.r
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
    if "atur" in S: W=S["atur"](v,W,bn,r,J)
    # haluskan lewat tetangga jala
    from scipy.sparse import coo_matrix
    e=np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]); K=coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(v),)*2); K=((K+K.T)>0).astype(float); dg=np.asarray(K.sum(1)).ravel(); 
    for _ in range(S.get("halus",2)): W=0.5*W+0.5*(K@W)/np.maximum(dg,1)[:,None]
    W/=W.sum(1,keepdims=True)+1e-12; o=np.argsort(-W,1)[:,4:]; np.put_along_axis(W,o,0,1); W[W<.01]=0; W/=W.sum(1,keepdims=True)+1e-12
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
