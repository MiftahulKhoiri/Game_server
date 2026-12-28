"""Peti harta (Poly Haven treasure_chest, CC0): badan, tutup berengsel (titik asal = engsel), tumpukan emas -> keluar/peti_mesh.json/.bin + bahan peti_a/peti_n."""
from gua_dasar import *
import bpy,shutil
PH='/home/claude/kerja/bahan/dalam/ph/treasure_chest/';J=[];buf=bytearray()
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=PH+'m.gltf')
def ambil(nm,t):
    o=bpy.data.objects['treasure_chest_'+nm];m=o.modifiers.new('w','WELD');m.merge_threshold=1e-5;m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,t/(2*len(o.data.polygons)))
    q=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();q.calc_loop_triangles();n=len(q.loop_triangles);V=np.empty(len(q.vertices)*3,np.float32);q.vertices.foreach_get('co',V);W=np.array(o.matrix_world);V=V.reshape(-1,3)@W[:3,:3].T+W[:3,3]
    F=np.empty(n*3,np.int32);q.loop_triangles.foreach_get('vertices',F);L=np.empty(n*3,np.int32);q.loop_triangles.foreach_get('loops',L);u=np.empty(len(q.loops)*2,np.float32);q.uv_layers.active.data.foreach_get('uv',u);c=np.empty(len(q.loops)*3,np.float32);q.corner_normals.foreach_get('vector',c)
    N=c.reshape(-1,3)[L]@np.linalg.inv(W[:3,:3]);N/=np.linalg.norm(N,axis=1,keepdims=True);U=u.reshape(-1,2)[L];U[:,1]=1-U[:,1];y=lambda a:np.stack([a[:,0],a[:,2],-a[:,1]],1);print(nm,n);return y(V[F])/1.75,U,y(N)
def simpan_mesh(nama,L):
    P=np.concatenate([p for p,u,n in L]);U=np.concatenate([u for p,u,n in L]);N=np.concatenate([n for p,u,n in L]);_,i,inv=np.unique(np.round(np.c_[P*4000,U*8000,N*40]).astype(int),axis=0,return_index=True,return_inverse=True);F=inv.ravel().reshape(-1,3)[:,::-1]
    def put(a): o=len(buf);buf.extend(a.tobytes());return [o,a.size]
    J.append(dict(nama=nama,n=len(i),v=put(P[i].astype(np.float32)),nr=put(N[i].astype(np.float32)),uv=put(U[i].astype(np.float32)),i=put(F.astype(np.int32))));print(nama,len(F),P.min(0).round(3),P.max(0).round(3))
b=[ambil('bottom',2400),ambil('handle_left',140),ambil('handle_right',140)];y0=min(p[:,1].min() for p,_,_ in b);l=[ambil('lid',1700),ambil('lock',320)]
h=np.array([0,.42/1.75,-.26/1.75]);simpan_mesh('peti_badan',[(p-[0,y0,0],u,n) for p,u,n in b]);simpan_mesh('peti_tutup',[(p-h,u,n) for p,u,n in l]);print('engsel',h-[0,y0,0])
r=np.random.default_rng(2);G=[];x=np.linspace(-1,1,13);X,Z=np.meshgrid(x,x,indexing='ij');V=np.stack([X.ravel()*.235,.045*np.clip(1-(X**2+Z**2)/2,0,1).ravel()+.008*r.random(169),Z.ravel()*.12],1);F=arahkan((V,kisi(12,12)),(0,1,0))[1]
def tambah(vf,M=np.eye(4)): V,F=vf;N=normal_sudut(V,F,40)@M[:3,:3].T;P=(V@M[:3,:3].T+M[:3,3])[F];G.append((P.reshape(-1,3),(P[:,:,[0,2]]*6).reshape(-1,2),N.reshape(-1,3)))
tambah((V,F))
for i in range(70): px,pz=r.uniform(-.21,.21),r.uniform(-.10,.10);tambah(putar([(.017,0),(.017,.004),(.0001,.0045)],8),T((px,.045*max(0,1-((px/.235)**2+(pz/.12)**2)/2)+.004,pz),R=roty(r.uniform(0,6))@rotx(r.uniform(-.9,.9))))
simpan_mesh('peti_emas',G)
json.dump(J,open('/home/claude/kerja/bahan/dalam/keluar/peti_mesh.json','w'));open('/home/claude/kerja/bahan/dalam/keluar/peti_mesh.bin','wb').write(buf)
from PIL import Image
g=json.load(open(PH+'m.gltf'));m=g['materials'][0];tx=lambda d:np.asarray(Image.open(PH+g['images'][g['textures'][d['index']]['source']]['uri']).convert('RGB').resize((1024,1024)),np.float32)/255
import tekstur;tekstur.LUAR+=('peti',);p=m['pbrMetallicRoughness'];simpan('peti_a',tx(p['baseColorTexture']),q=92);n=tx(m['normalTexture']);simpan('peti_n',n,q=92);simpan('peti_r',tx(p['metallicRoughnessTexture']),q=90)
