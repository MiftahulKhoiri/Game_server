"""Mesh batu hancur (4 model) + puing -> keluar/bongkah.json/.bin (pakai jadikan.gd MESH=1)."""
from gua_dasar import *
d=dict(np.load('/home/claude/kerja/bahan/dalam/barang.npz'));J=[];buf=bytearray()
def simpan_mesh(nama,L):
    P=np.concatenate([p for p,u,n in L]).reshape(-1,3);U=np.concatenate([u for p,u,n in L]).reshape(-1,2);N=np.concatenate([n for p,u,n in L]).reshape(-1,3)
    k,i,inv=np.unique(np.round(np.c_[P*2000,U*8000,N*40]).astype(int),axis=0,return_index=True,return_inverse=True);F=inv.ravel().reshape(-1,3)[:,::-1]
    def put(a): o=len(buf);buf.extend(a.tobytes());return [o,a.size]
    J.append(dict(nama=nama,n=len(i),v=put(P[i].astype(np.float32)),nr=put(N[i].astype(np.float32)),uv=put(U[i].astype(np.float32)),i=put(F.astype(np.int32))));print(nama,len(F))
def tipis(n,t):
    import bpy
    V,F,U,N=(d[n+'|'+k] for k in 'VFUN');bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('d');me.from_pydata(V.tolist(),[],F.tolist());u=me.uv_layers.new(name='u');u.data.foreach_set('uv',U.reshape(-1).astype(np.float32));o=bpy.data.objects.new('d',me);bpy.context.scene.collection.objects.link(o)
    m=o.modifiers.new('d','DECIMATE');m.ratio=t/len(F);q=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();q.calc_loop_triangles();A=np.empty(len(q.vertices)*3,np.float32);q.vertices.foreach_get('co',A);T_=np.empty(len(q.loop_triangles)*3,np.int32);q.loop_triangles.foreach_get('vertices',T_);L_=np.empty(len(T_),np.int32);q.loop_triangles.foreach_get('loops',L_);uu=np.empty(len(q.loops)*2,np.float32);q.uv_layers[0].data.foreach_get('uv',uu)
    V=A.reshape(-1,3).astype(float);F=T_.reshape(-1,3);d[n+'|V'],d[n+'|F'],d[n+'|U'],d[n+'|N']=V,F,uu.reshape(-1,2)[L_].reshape(-1,3,2),normal_sudut(V,F,75)
def brg(n,s,M=np.eye(4),kecil=None):
    V,F,U,N=(d[n+'|'+k] for k in 'VFUN');q=s/max(np.ptp(V[:,0]),np.ptp(V[:,2]));P=(V*q)[F];return (P@M[:3,:3].T+M[:3,3],U,N@M[:3,:3].T)
for n in('namaqualand_boulder_04','namaqualand_boulder_05','boulder_01','rock_07'): tipis(n,240)
for i,n in enumerate(('namaqualand_boulder_04','namaqualand_boulder_05','boulder_01','rock_07')):
    V,F,U,N=(d[n+'|'+k] for k in 'VFUN')
    simpan_mesh('bongkah_%d'%i,[brg(n,.95)])
for n in('namaqualand_boulder_05','boulder_01','rock_07'): tipis(n,90)
r=np.random.default_rng(3);L=[]
for k in range(5): t=k*1.257;L.append(brg(('rock_07','boulder_01','namaqualand_boulder_05')[k%3],r.uniform(.16,.34),T((math.sin(t)*.22,-.02,math.cos(t)*.22),r.uniform(0,6))))
simpan_mesh('puing',L)
json.dump(J,open('/home/claude/kerja/bahan/dalam/keluar/bongkah_mesh.json','w'));open('/home/claude/kerja/bahan/dalam/keluar/bongkah_mesh.bin','wb').write(buf)
