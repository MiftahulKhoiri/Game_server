"""Perakit + pemanggang cahaya dunia-dalam The Last Dragon.
Koordinat permainan (x, y ke atas, z), 1 satuan = 1 petak. Hasil: /home/claude/kerja/bahan/dalam/keluar/<peta>.json + .bin -> jadikan.gd -> assets/dalam/peta/<peta>.scn
 - mesh "larik"  : bahan Texture2DArray (COLOR.a = lapis/32), cahaya panggang di COLOR.rgb, arah cahaya di UV2 (oktahedron)
 - mesh "lantai" : sama, tetapi cahaya dari tekstur terang_<peta> (planar xz)
 - "barang" atlas, "lava", "kaca*", "pendar" (menyala), "kristal" """
import numpy as np, json, os, sys, math
from scipy import sparse
AS=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../client/games/the_last_dragon_2/assets/dalam/')
from tekstur import LAPIS, simpan, lin, srgb
SK=dict(batu_gotik=2.4,batu_halus=2.5,batu_halaman=3.2,marmer=4.,karpet=1.,panji=1.,emas=.8,besi=1.,polos=1.,gua=3.,gua_lantai=3.1,batu_orc=2.2,lantai_orc=3.,
 kayu_tua=1.3,balok=1.1,baja=.6,lantai_kayu=1.6,lantai_kayu2=1.4,plester=1.8,batu_desa=1.7,papan=1.2,karpet2=1.,kain=.5,lingkar_batu=1.)
R_CAHAYA=4.0
def rotx(a): c,s=math.cos(a),math.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def roty(a): c,s=math.cos(a),math.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def rotz(a): c,s=math.cos(a),math.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def T(p=(0,0,0),yaw=0.,s=1.,R=None):
    M=np.eye(4); M[:3,:3]=(R if R is not None else roty(yaw))*np.asarray(s,float); M[:3,3]=p; return M
def dinding(A,B):
    """xf: x sepanjang A->B, z = ke dalam ruangan"""
    A=np.array([A[0],0,A[1]],float);B=np.array([B[0],0,B[1]],float);d=B-A;w=np.linalg.norm(d);d/=w
    M=np.eye(4);M[:3,0]=d;M[:3,1]=(0,1,0);M[:3,2]=(-d[2],0,d[0]);M[:3,3]=A;return M,w
# ---------- bentuk (V,F segitiga CCW) ----------
def kisi(nu,nv):
    i=np.arange(nu)[:,None]*(nv+1)+np.arange(nv)[None]; a=i.ravel();b=a+nv+1
    return np.concatenate([np.stack([a,b,b+1],1),np.stack([a,b+1,a+1],1)])
def bidang(P,U,W,nu,nv):
    """persegi P + u*U + v*W, normal = U x W"""
    u,v=np.meshgrid(np.linspace(0,1,nu+1),np.linspace(0,1,nv+1),indexing='ij')
    return (np.asarray(P,float)+u.reshape(-1,1)*np.asarray(U,float)+v.reshape(-1,1)*np.asarray(W,float)),kisi(nu,nv)
def gabung(L):
    V=[];F=[];o=0
    for v,f in L: V.append(v);F.append(f+o);o+=len(v)
    return np.concatenate(V),np.concatenate(F)
def kotak(sx,sy,sz,b=.02,seg=9.,dasar=True,bawah=False):
    """kotak alas di y=0 (dasar) bertepi serong b"""
    x,y,z=sx/2,sy,sz/2; L=[]; n=lambda l: max(1,int(math.ceil(l/seg-1e-6)))
    b=min(b,sx*.45,sy*.45,sz*.45)
    def f(P,U,W): L.append(bidang(P,U,W,n(np.linalg.norm(U)),n(np.linalg.norm(W))))
    xi,zi,y0,y1=x-b,z-b,(b if bawah else 0),y-b
    f((-xi,y0,z),(2*xi,0,0),(0,y1-y0,0));f((xi,y0,-z),(-2*xi,0,0),(0,y1-y0,0))
    f((x,y0,zi),(0,0,-2*zi),(0,y1-y0,0));f((-x,y0,-zi),(0,0,2*zi),(0,y1-y0,0))
    f((-xi,y,zi),(2*xi,0,0),(0,0,-2*zi))
    if bawah: f((-xi,0,-zi),(2*xi,0,0),(0,0,2*zi))
    if b>0:
        q=[((xi,z),(x,zi)),((x,-zi),(xi,-z)),((-xi,-z),(-x,-zi)),((-x,zi),(-xi,z))]
        for (ax,az),(bx,bz) in q: f((ax,y0,az),(bx-ax,0,bz-az),(0,y1-y0,0))
        for P,U,W in(((-xi,y1,z),(2*xi,0,0),(0,b,-b)),((xi,y1,-z),(-2*xi,0,0),(0,b,b)),((x,y1,zi),(0,0,-2*zi),(-b,b,0)),((-x,y1,-zi),(0,0,2*zi),(b,b,0))): f(P,U,W)
        for A,B,C in(((xi,y1,z),(x,y1,zi),(xi,y,zi)),((x,y1,-zi),(xi,y1,-z),(xi,y,-zi)),((-xi,y1,-z),(-x,y1,-zi),(-xi,y,-zi)),((-x,y1,zi),(-xi,y1,z),(-xi,y,zi))): L.append((np.array([A,B,C],float),np.array([[0,1,2]])))
    V,F=gabung(L)
    if not dasar: V=V-np.array([0,sy/2,0])
    return V,F
def putar(prof,n,a0=0.,a1=2*math.pi,tutup=False):
    """bubut: prof [(r,y)] dari bawah ke atas, normal keluar"""
    p=np.array(prof,float);k=len(p);a=np.linspace(a0,a1,n+1)
    V=np.stack([np.sin(a)[:,None]*p[None,:,0],np.repeat(p[None,:,1],n+1,0),np.cos(a)[:,None]*p[None,:,0]],2).reshape(-1,3)
    F=kisi(n,k-1);A=V[F];ar=np.linalg.norm(np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]),axis=1);return V,F[ar>1e-9]
def bintang(prof,n,lekuk):
    """bubut berusuk: jari-jari dikali fungsi lekuk(sudut)"""
    p=np.array(prof,float);a=np.linspace(0,2*math.pi,n+1);m=np.array([lekuk(t) for t in a])
    r=m[:,None]*p[None,:,0];V=np.stack([np.sin(a)[:,None]*r,np.repeat(p[None,:,1],n+1,0),np.cos(a)[:,None]*r],2).reshape(-1,3);return V,kisi(n,len(p)-1)
def sapu(prof,path,up=(0,1,0),tutup=False,skala=None):
    """sapu penampang 2D [(a,b)] (berlawanan jarum jam dilihat dari depan arah jalan) sepanjang path; a = sisi kanan (T x up), b = up tegak lurus"""
    P=np.array(path,float);n=len(P);t=np.gradient(P,axis=0) if n>2 else np.repeat((P[1]-P[0])[None],2,0)
    if tutup: t=np.roll(P,-1,0)-np.roll(P,1,0)
    t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9; up=np.asarray(up,float); up=np.broadcast_to(up,t.shape)
    s=np.cross(t,up); s/=np.linalg.norm(s,axis=1,keepdims=True)+1e-9; u=np.cross(s,t)
    q=np.array(prof,float); q=np.vstack([q,q[:1]]); sc=np.ones(n) if skala is None else np.asarray(skala,float)
    V=(P[:,None]+sc[:,None,None]*(q[None,:,0,None]*s[:,None]+q[None,:,1,None]*u[:,None]))
    if tutup: V=np.concatenate([V,V[:1]]);n+=1
    F=kisi(n-1,len(q)-1); return V.reshape(-1,3),F
def bundar(r,n=8): a=np.arange(n)*2*math.pi/n; return [(r*math.cos(t),r*math.sin(t)) for t in a]
def tabung(path,r,n=6,skala=None):
    P=np.array(path,float); d=P[-1]-P[0]; up=(0,1,0) if abs(d[1])<.9*np.linalg.norm(d)+1e-9 else (0,0,1)
    return sapu(bundar(r,n),P,up,skala=skala)
def lanset(w,spr,n=7,k=1.15,x0=0.):
    """garis lengkung runcing dari kaki kiri (x0-w/2,spr) ke puncak ke kaki kanan"""
    R=w*k; c=w/2-R; am=math.acos((-c)/R) # pusat lengkung kiri di +(R-w/2)
    a=np.linspace(0,am,n); xr=c+R*np.cos(a); yr=R*np.sin(a)
    r=np.stack([x0+xr,spr+yr],1); l=np.stack([x0-xr,spr+yr],1); return np.concatenate([l,r[::-1][1:]])
def puncak(w,k=1.15): R=w*k;return math.sqrt(R*R-(R-w/2)**2)
def bola(r,n=8,m=5,sy=1.): return putar([(r*math.sin(t),-r*sy*math.cos(t)) for t in np.linspace(0.001,math.pi-.001,m+1)],n)
def ubah(m,M): V,F=m; return V@M[:3,:3].T+M[:3,3],(F if np.linalg.det(M[:3,:3])>0 else F[:,::-1])
def cermin_x(m): V,F=m; return V*np.array([-1,1,1]),F[:,::-1]
# ---------- normal, uv ----------
def normal_sudut(V,F,ang):
    k=np.unique(np.round(V,4),axis=0,return_inverse=True)[1].ravel()
    A=V[F];fn=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);l=np.linalg.norm(fn,axis=1,keepdims=True);fu=fn/(l+1e-12)
    if ang<=0: return np.repeat(fu[:,None],3,1)
    m=len(F);c=k[F].ravel();C=sparse.csr_matrix((np.ones(3*m),(np.arange(3*m),c)),shape=(3*m,c.max()+1))
    P=(C@C.T).tocoo();fi,fj=P.row//3,P.col//3;ok=(fu[fi]*fu[fj]).sum(1)>math.cos(math.radians(ang))
    r,cj=P.row[ok],fj[ok]; N=np.zeros((3*m,3))
    for d in range(3): N[:,d]=np.bincount(r,fn[cj,d],3*m)
    N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-12; return N.reshape(m,3,3)
def uv_kotak(V,F,s):
    A=V[F];n=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);d=np.abs(n).argmax(1);U=np.empty((len(F),3,2))
    for a,(i,j,g) in enumerate(((2,1,-1),(0,2,1),(0,1,-1))):
        m=d==a; U[m,:,0]=A[m][:,:,i]/s; U[m,:,1]=A[m][:,:,j]/s*g
    return U
class Adegan:
    def __init__(s,nama): s.nama=nama;s.b=[];s.lampu=[];s.api=[];s.halo=[];s.meta={};s.rng=np.random.default_rng(abs(hash(nama))%9999 if False else sum(map(ord,nama)));s._br=None;s.grup=''
    def m(s,vf,lap='batu_gotik',M=None,sk=None,ang=32,uv=None,N=None,mat='larik',rona=(1,1,1),acak=True,emit=None,baur=True,yuv=None):
        """tambah mesh. M=matriks 4x4 (uv dihitung sebelum M). rona = pengali warna. baur: ikut menghalangi cahaya saat panggang"""
        V,F=vf; V=np.asarray(V,float)
        sk=sk or SK.get(lap,1.)
        if uv is None:
            uv=uv_kotak(V,F,sk)
            if acak: uv=uv+s.rng.random(2)*(1 if lap not in('batu_gotik',) else np.array([1,0]))
        uv=np.asarray(uv,float)
        if uv.ndim==1: uv=np.broadcast_to(uv,(len(F),3,2))
        assert len(uv)==len(F)
        if N is None: N=normal_sudut(V,F,ang)
        if M is not None:
            R=M[:3,:3]; V=V@R.T+M[:3,3]; N=N@np.linalg.inv(R); N=N/(np.linalg.norm(N,axis=2,keepdims=True)+1e-12)
            if np.linalg.det(R)<0: F=F[:,::-1];uv=uv[:,::-1];N=N[:,::-1]
        rona=np.broadcast_to(np.asarray(rona,float),(3,)) if np.ndim(rona)<2 else np.asarray(rona,float)
        s.b.append(dict(P=V[F],U=np.asarray(uv,float),N=N,mat=mat+s.grup,lap=LAPIS.index(lap) if lap in LAPIS else 0,rona=rona if rona.ndim==1 else rona[F],emit=emit,baur=baur)); return s
    def barang(s,n,p=(0,0,0),yaw=0.,sk=1.,rona=(1,1,1),R=None,pilih=None):
        if s._br is None: s._br=dict(np.load('/home/claude/kerja/bahan/dalam/barang.npz'))
        V,F,U,N=(s._br[n+'|'+k] for k in 'VFUN')
        if pilih is not None: k=pilih(V[F].mean(1));F,U,N=F[k],U[k],N[k]
        s.m((V,F),M=T(p,yaw,sk,R=None if R is None else R),uv=U,N=N,mat='barang',rona=rona);return s
    def titik(s,p,warna,daya,r=.08,nyata=True): s.lampu.append(dict(k='titik',p=list(map(float,p)),c=list(map(float,warna)),e=float(daya),r=r,nyata=nyata))
    def surya(s,arah,warna,e,sudut=.02): s.lampu.append(dict(k='surya',d=list(map(float,arah)),c=list(warna),e=float(e),r=sudut))
    def nyala(s,p,uk,warna): s.api.append([*map(float,p),float(uk),*map(float,warna)])
    def cahaya_halo(s,p,uk,warna): s.halo.append([*map(float,p),float(uk),*map(float,warna)])
    # ---------- panggang ----------
    def _rata(s):
        from PIL import Image
        im=Image.open(AS+'bahan/larik_a.webp').resize((6*8,4*8),Image.BOX);a=lin(np.asarray(im,np.float32)/255)
        c=[a[i//6*8:i//6*8+8,i%6*8:i%6*8+8].mean((0,1)) for i in range(24)]
        return c
    def cycles(s,dunia=(0,0,0),jumlah=64):
        import bpy
        bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=jumlah;sc.cycles.use_denoising=False
        sc.cycles.max_bounces=5;sc.cycles.diffuse_bounces=4;sc.cycles.transparent_max_bounces=6;sc.render.threads_mode='AUTO';sc.cycles.sample_clamp_indirect=6
        w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;bg=w.node_tree.nodes.get('Background') or w.node_tree.nodes.new('ShaderNodeBackground');bg.inputs[0].default_value=(*dunia,1);bg.inputs[1].default_value=1
        if not w.node_tree.links:
            o=w.node_tree.nodes.get('World Output') or w.node_tree.nodes.new('ShaderNodeOutputWorld');w.node_tree.links.new(bg.outputs[0],o.inputs[0])
        rata=s._rata();grup={}
        for b in s.b:
            if not b['baur']: continue
            mb=b['mat'].split('@')[0];k=(mb,b['lap'] if mb in('larik','lantai') else -1,json.dumps(b['emit']),tuple(np.round(b['rona'],2)) if b['rona'].ndim==1 else 0)
            grup.setdefault(k,[]).append(b)
        for k,L in grup.items():
            P=np.concatenate([b['P'] for b in L]).reshape(-1,3);U=np.concatenate([b['U'] for b in L]).reshape(-1,2)
            Q=np.stack([P[:,0],-P[:,2],P[:,1]],1);n=len(Q)//3
            me=bpy.data.meshes.new('m');me.vertices.add(n*3);me.vertices.foreach_set('co',Q.ravel().astype(np.float32));me.loops.add(n*3);me.loops.foreach_set('vertex_index',np.arange(n*3,dtype=np.int32))
            me.polygons.add(n);me.polygons.foreach_set('loop_start',np.arange(0,n*3,3,dtype=np.int32));me.update()
            ul=me.uv_layers.new(name='uv');uu=U.copy();uu[:,1]=1-uu[:,1];ul.data.foreach_set('uv',uu.ravel().astype(np.float32))
            m=bpy.data.materials.new('x');m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();out=nt.nodes.new('ShaderNodeOutputMaterial');em=L[0]['emit']
            if em:
                e=nt.nodes.new('ShaderNodeEmission');e.inputs[1].default_value=em.get('e',1.)
                if 'tex' in em:
                    im=nt.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(AS+'bahan/'+em['tex']+'.webp',check_existing=True);nt.links.new(im.outputs[0],e.inputs[0])
                    if em.get('tembus',0)>0:
                        g=nt.nodes.new('ShaderNodeGamma');g.inputs[1].default_value=.75;nt.links.new(im.outputs[0],g.inputs[0])
                        t=nt.nodes.new('ShaderNodeBsdfTransparent');nt.links.new(g.outputs[0],t.inputs[0]);a=nt.nodes.new('ShaderNodeAddShader');nt.links.new(t.outputs[0],a.inputs[0]);nt.links.new(e.outputs[0],a.inputs[1]);e=a
                else: e.inputs[0].default_value=(*em['c'],1)
                nt.links.new(e.outputs[0],out.inputs[0])
            else:
                d=nt.nodes.new('ShaderNodeBsdfDiffuse')
                if k[0]=='barang': im=nt.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(s._barang_kecil(),check_existing=True);nt.links.new(im.outputs[0],d.inputs[0])
                else:
                    c=rata[k[1]]*(L[0]['rona'] if L[0]['rona'].ndim==1 else 1.); d.inputs[0].default_value=(*np.clip(c,0,.9),1)
                nt.links.new(d.outputs[0],out.inputs[0])
            me.materials.append(m);o=bpy.data.objects.new('o',me);sc.collection.objects.link(o)
        for l in s.lampu:
            c=l['c']
            if l['k']=='titik': d=bpy.data.lights.new('l','POINT');d.energy=l['e'];d.shadow_soft_size=l['r'];o=bpy.data.objects.new('l',d);p=l['p'];o.location=(p[0],-p[2],p[1])
            else:
                from mathutils import Vector
                d=bpy.data.lights.new('l','SUN');d.energy=l['e'];d.angle=l['r'];o=bpy.data.objects.new('l',d);v=l['d'];o.rotation_euler=Vector((v[0],-v[2],v[1])).to_track_quat('-Z','Y').to_euler()
            d.color=c;sc.collection.objects.link(o)
        s.bpy=bpy;s.sc=sc
    def _barang_kecil(s):
        f='/home/claude/kerja/bahan/dalam/barang_kecil.png'
        from PIL import Image
        if not os.path.exists(f) or os.path.getmtime(f)<os.path.getmtime(AS+'bahan/barang_a.webp'): Image.open(AS+'bahan/barang_a.webp').convert('RGB').resize((1024,1024),Image.BOX).save(f)
        return f
    def _sasaran(s,V,uv=None):
        bpy=s.bpy;n=len(V)//3;me=bpy.data.meshes.new('t');me.vertices.add(len(V));me.vertices.foreach_set('co',np.stack([V[:,0],-V[:,2],V[:,1]],1).ravel().astype(np.float32))
        me.loops.add(n*3);me.loops.foreach_set('vertex_index',np.arange(n*3,dtype=np.int32));me.polygons.add(n);me.polygons.foreach_set('loop_start',np.arange(0,n*3,3,dtype=np.int32));me.update()
        m=bpy.data.materials.new('t');m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();d=nt.nodes.new('ShaderNodeBsdfDiffuse');d.inputs[0].default_value=(1,1,1,1);o=nt.nodes.new('ShaderNodeOutputMaterial');nt.links.new(d.outputs[0],o.inputs[0]);me.materials.append(m)
        ob=bpy.data.objects.new('t',me);s.sc.collection.objects.link(ob)
        for a in('camera','diffuse','glossy','transmission','volume_scatter','shadow'): setattr(ob,'visible_'+a,False)
        for q in s.sc.objects: q.select_set(False)
        ob.select_set(True);bpy.context.view_layer.objects.active=ob;return ob,me,m
    def panggang_titik(s,P,N,smp=96):
        if len(P)>70000: return np.concatenate([s.panggang_titik(P[i:i+60000],N[i:i+60000],smp) for i in range(0,len(P),60000)])
        """cahaya (rgb) di titik P bernormal N"""
        s.sc.cycles.samples=smp;a=np.where(np.abs(N[:,[1]])<.9,np.array([[0,1.,0]]),np.array([[1.,0,0]]));t=np.cross(a,N);t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9;b=np.cross(N,t);e=.012
        V=np.stack([P+t*e,P-t*e*.5+b*e*.87,P-t*e*.5-b*e*.87],1).reshape(-1,3)
        ob,me,m=s._sasaran(V);ca=me.color_attributes.new('c','FLOAT_COLOR','CORNER');me.color_attributes.active_color=ca
        s.bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},target='VERTEX_COLORS')
        c=np.empty(len(V)*4,np.float32);me.color_attributes['c'].data.foreach_get('color',c);s.bpy.data.objects.remove(ob);return c.reshape(-1,3,4)[:,:,:3].mean(1)
    def panggang_lantai(s,kotak,rapat,smp=128,y=.03):
        """lightmap planar [x0,z0,w,h] -> (H,W,3) baris = z"""
        x0,z0,w,h=kotak;W,H=int(round(w*rapat)),int(round(h*rapat));s.sc.cycles.samples=smp
        V=np.array([[x0,y,z0],[x0,y,z0+h],[x0+w,y,z0+h],[x0,y,z0],[x0+w,y,z0+h],[x0+w,y,z0]],float)
        ob,me,m=s._sasaran(V);ul=me.uv_layers.new(name='uv');u=np.array([[0,0],[0,1],[1,1],[0,0],[1,1],[1,0]],np.float32);ul.data.foreach_set('uv',u.ravel())
        im=s.bpy.data.images.new('lm',W,H,alpha=False,float_buffer=True);im.colorspace_settings.name='Non-Color';nd=m.node_tree.nodes.new('ShaderNodeTexImage');nd.image=im;m.node_tree.nodes.active=nd
        s.bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},target='IMAGE_TEXTURES',margin=0)
        a=np.empty(W*H*4,np.float32);im.pixels.foreach_get(a);s.bpy.data.objects.remove(ob);a=np.ascontiguousarray(a.reshape(H,W,4)[:,:,:3]);np.save('/home/claude/kerja/bahan/dalam/lm_%s.npy'%s.nama,a);return haluskan(a)
    def pano(s,p,W=512,smp=48):
        bpy=s.bpy;c=bpy.data.cameras.new('c');c.type='PANO'
        c.panorama_type='EQUIRECTANGULAR'
        o=bpy.data.objects.new('c',c);s.sc.collection.objects.link(o);o.location=(p[0],-p[2],p[1]);o.rotation_euler=(math.pi/2,0,0);s.sc.camera=o  # tengah gambar = arah -z permainan
        s.sc.render.resolution_x=W;s.sc.render.resolution_y=W//2;s.sc.render.resolution_percentage=100;s.sc.cycles.samples=smp;s.sc.view_settings.view_transform='Raw'
        s.sc.render.image_settings.file_format='OPEN_EXR';s.sc.render.filepath='/home/claude/kerja/bahan/dalam/pano.exr';bpy.ops.render.render(write_still=True)
        im=bpy.data.images.load('/home/claude/kerja/bahan/dalam/pano.exr');im.colorspace_settings.name='Non-Color';a=np.empty(W*(W//2)*4,np.float32);im.pixels.foreach_get(a);bpy.data.images.remove(im)
        a=haluskan(np.ascontiguousarray(a.reshape(W//2,W,4)[::-1,:,:3]),False);simpan('pano_'+s.nama,srgb(a/2.),mode=0,mip=True,q=92);return a
    def arah(s,P,N):
        """arah cahaya dominan (tanpa halangan) dan kekuatannya 0..1"""
        D=np.zeros_like(P);W=np.zeros(len(P))
        L=[(l['p'],np.mean(l['c'])*l['e']) for l in s.lampu if l['k']=='titik']+s.meta.get('_lampu_arah',[])
        for p,e in L:
            d=np.asarray(p)-P;r2=(d**2).sum(1)+.15;w=e/r2/np.sqrt(r2)*np.clip(((d/np.sqrt(r2)[:,None])*N).sum(1)+.15,0,1);D+=d/np.sqrt(r2)[:,None]*w[:,None];W+=w
        W+=1e-6;up=np.array([0,1.,0])*W.mean()*.3;D=D+up;l=np.linalg.norm(D,axis=1);return D/(l[:,None]+1e-9),np.clip(l/(W+W.mean()*.3),0,1)
    def selesai(s,lantai_kotak=None,rapat=48,dunia=(0,0,0),smp=96,smp_l=128,petak=11.,pano_p=None,pilah=None):
        import time;t0=time.time()
        # kumpulkan & las titik per bahan
        G={}
        for b in s.b:
            if b['mat']!='halang': G.setdefault(b['mat'],[]).append(b)
        out={};PP=[];NN=[];CC=[]
        for mat,L in G.items():
            P=np.concatenate([b['P'] for b in L]);U=np.concatenate([b['U'] for b in L]);N=np.concatenate([b['N'] for b in L])
            la=np.concatenate([np.full(len(b['P']),b['lap']) for b in L]);ro=np.concatenate([np.broadcast_to(b['rona'],b['P'].shape) if b['rona'].ndim==1 else b['rona'] for b in L])
            # tangen
            e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0];d1,d2=U[:,1]-U[:,0],U[:,2]-U[:,0];det=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1];det=np.where(abs(det)<1e-12,1e-12,det)
            tu=(e1*d2[:,1:2]-e2*d1[:,1:2])/det[:,None];tv=(e2*d1[:,0:1]-e1*d2[:,0:1])/det[:,None]
            t=tu[:,None]-N*(tu[:,None]*N).sum(2,keepdims=True);t/=np.linalg.norm(t,axis=2,keepdims=True)+1e-9
            w=np.sign((np.cross(N,t)*(-tv[:,None])).sum(2));w[w==0]=1
            cen=np.repeat(P.mean(1)[:,None],3,1)
            K=np.concatenate([P.reshape(-1,3),N.reshape(-1,3),U.reshape(-1,2),t.reshape(-1,3),w.reshape(-1,1),np.repeat(la,3)[:,None],ro.reshape(-1,3)],1)
            q=np.round(K*np.array([2e3]*3+[60]*3+[4e3]*2+[12]*3+[1,1]+[50]*3)).astype(np.int32)
            hs=np.zeros(len(q),np.uint64)
            for kol in range(q.shape[1]): hs=(hs^q[:,kol].astype(np.int64).astype(np.uint64))*np.uint64(0x9E3779B97F4A7C15);hs^=hs>>np.uint64(29)
            _,i,inv=np.unique(hs,return_index=True,return_inverse=True);inv=inv.ravel();del q,hs
            C=np.stack([np.bincount(inv,cen.reshape(-1,3)[:,d])/np.bincount(inv) for d in range(3)],1)
            out[mat]=dict(K=K[i].astype(np.float32),F=inv.reshape(-1,3).astype(np.int32),C=C.astype(np.float32));del K
        G.clear();import gc;gc.collect()
        s.cycles(dunia);s.b=[];s._br=None;gc.collect()
        for mat,o in out.items():
            md=mat.split('@')[0]
            if md in('lava','kaca','kaca2','mawar','pendar','kristal','lingkar','sinar','langit','air','jaring','kacajendela'): o['c']=o['K'][:,13:16];continue
            K=o['K'];P,N=K[:,:3],K[:,3:6];g=o['C']-P;l=np.linalg.norm(g,axis=1,keepdims=True);Q=P+N*.035+g*np.minimum(.25,.07/(l+1e-6))
            if md=='lantai': o['c']=K[:,13:16];o['d'],_=s.arah(P,N);continue
            c=s.panggang_titik(Q,N,smp if md=='larik' else max(12,smp//2));np.nan_to_num(c,copy=False);c=np.clip(c,0,12)
            # haluskan antar tetangga sesama permukaan
            F=o['F'];n=len(P);k=np.unique(np.round(np.concatenate([P*200,N*3],1)).astype(int),axis=0,return_inverse=True)[1].ravel();nk=k.max()+1
            cc=np.stack([np.bincount(k,c[:,d],nk)/np.bincount(k,minlength=nk) for d in range(3)],1);f=k[F];E=np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]);E=np.concatenate([E,E[:,::-1]])
            for _ in range(1):
                nb=np.stack([np.bincount(E[:,0],cc[E[:,1],d],nk) for d in range(3)],1)/np.maximum(1,np.bincount(E[:,0],minlength=nk))[:,None]; cc=cc*.6+nb*.4
            o['c']=cc[k]*K[:,13:16];o['d'],_=s.arah(P,N);print(' ',mat,len(F),'segitiga',len(P),'titik %.0f dt'%(time.time()-t0),'cahaya rata %.3f'%o['c'].mean(),flush=True)
        if getattr(s,'siap',None): s.siap(s)
        if lantai_kotak:
            a=s.panggang_lantai(lantai_kotak,rapat,smp_l);print('  lantai',a.shape,'rata %.3f maks %.2f %.0f dt'%(a.mean(),a.max(),time.time()-t0),flush=True);s.lm=a
            simpan('terang_'+s.nama,np.sqrt(np.clip(a/R_CAHAYA,0,1)),mode=0,mip=False,q=96);s.meta['lantai']=list(map(float,lantai_kotak))
        if pano_p: s.pano(pano_p);s.meta['pano']=list(map(float,pano_p))
        s.ekspor(out,petak);print('  selesai %.0f dt'%(time.time()-t0),flush=True);return out
    def ekspor(s,out,petak):
        os.makedirs('/home/claude/kerja/bahan/dalam/keluar',exist_ok=True);buf=bytearray();J=[]
        def put(a): o=len(buf);buf.extend(a.tobytes());return [o,a.size]
        for mat,o in out.items():
            K,F=o['K'],o['F'];cen=K[F,:3].mean(1);pk=1e4 if '@' in mat or mat in('langit','lingkar') else (petak if mat=='larik' else petak*2);ck=np.floor((cen[:,[0,2]]+(5e3 if pk>1e3 else 0))/pk).astype(int)
            for c in np.unique(ck,axis=0):
                f=F[(ck==c).all(1)];u,inv=np.unique(f.ravel(),return_inverse=True);k=K[u]
                col=np.concatenate([np.sqrt(np.clip(o['c'][u]/R_CAHAYA,0,1)),(k[:,12:13]*8+4)/255],1) if mat.split('@')[0] in('larik','barang') else np.concatenate([np.clip(o['c'][u],0,1),(k[:,12:13]*8+4)/255],1)
                d=o['d'][u] if 'd' in o else np.repeat([[0,1.,0]],len(u),0)
                q=d/np.abs(d).sum(1,keepdims=True);e=q[:,[0,2]];neg=q[:,1]<0;e2=(1-np.abs(e[:,::-1]))*np.where(e>=0,1,-1);e=np.where(neg[:,None],e2,e)
                f32=np.float32
                J.append(dict(mat=mat,n=len(u),v=put(k[:,:3].astype(f32)),nr=put(k[:,3:6].astype(f32)),t=put(np.concatenate([k[:,8:11],k[:,11:12]],1).astype(f32)),uv=put(k[:,6:8].astype(f32)),uv2=put(e.astype(f32)),c=put(col.astype(f32)),i=put(inv.reshape(-1,3)[:,::-1].astype(np.int32))))
        s.meta.pop('_lampu_arah',None);tri=sum(j['i'][1]//3 for j in J);print('  total',tri,'segitiga',len(J),'potong')
        json.dump(dict(nama=s.nama,mesh=J,api=s.api,halo=s.halo,lampu=[l for l in s.lampu if l['k']=='titik' and l['nyata']],meta=s.meta),open('/home/claude/kerja/bahan/dalam/keluar/'+s.nama+'.json','w'));open('/home/claude/kerja/bahan/dalam/keluar/'+s.nama+'.bin','wb').write(buf)
def haluskan(a,lm=True):
    import pyoidn
    return np.array(pyoidn.denoise(np.maximum(np.nan_to_num(a),0),hdr=not lm,filter_type='RTLightmap' if lm else 'RT'))
def arahkan(vf,d):
    """balik segitiga supaya normalnya searah d (vektor, atau fungsi(pusat)->vektor)"""
    V,F=vf;A=V[F];n=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);c=A.mean(1);D=d(c) if callable(d) else np.asarray(d,float)
    f=(n*D).sum(1)<0;F=F.copy();F[f]=F[f][:,::-1];return V,F
