"""gambar -> 3D di CPU (TRELLIS-image-large, MIT). pakai: tri.py nama=gambar.png[:seed] ... ; keluaran /tmp/monster/tri/<nama>.npz"""
import sys,os,time,json,types,importlib.machinery
from unittest.mock import MagicMock
sys.path[:0]=["/tmp/monster/tiruan","/tmp/monster/src/TRELLIS"]
os.environ["ATTN_BACKEND"]="xformers"; os.environ["SPARSE_ATTN_BACKEND"]="xformers"
for m in ["utils3d","kaolin","kaolin.utils","kaolin.utils.testing","nvdiffrast","nvdiffrast.torch","plyfile","rembg","open3d","xatlas","pyvista","pymeshfix","igraph","imageio","trimesh","trimesh.visual"]:
    sys.modules[m]=MagicMock()
import numpy as np,torch,torch.nn.functional as F
_dev=torch.device
def _cpu(a): return "cpu" if isinstance(a,str) and a.startswith("cuda") else a
for n in ["tensor","zeros","ones","arange","eye","full","linspace","empty"]:
    def mk(f): return lambda *a,**k:(k.update(device="cpu") if str(k.get("device","")).startswith("cuda") else None,f(*a,**k))[1]
    setattr(torch,n,mk(getattr(torch,n)))
torch.Tensor.cuda=lambda s,*a,**k:s
_to=torch.Tensor.to
torch.Tensor.to=lambda s,*a,**k:_to(s,*[_cpu(x) for x in a],**{q:_cpu(v) for q,v in k.items()})
trl=types.ModuleType("trellis"); trl.__path__=["/tmp/monster/src/TRELLIS/trellis"]; sys.modules["trellis"]=trl
sys.modules["trellis.utils"]=u=types.ModuleType("trellis.utils"); u.__path__=["/tmp/monster/src/TRELLIS/trellis/utils"]
import trellis.models as M
from trellis.modules import sparse as sp
from safetensors.torch import load_file
from PIL import Image
D="/tmp/monster/hf/trellis/"; PJ=json.load(open(D+"pipeline.json"))["args"]; BF=torch.bfloat16
def muat(k):
    p=D+PJ["models"][k]; c=json.load(open(p+".json")); c["args"]["use_fp16"]=False
    for i in [k_ for k_ in dir(torch.nn.init) if k_.endswith("_") and not k_.startswith("_")]: setattr(torch.nn.init,i,lambda x,*a,**kw:x)
    for K in (torch.nn.Linear,torch.nn.Conv3d,torch.nn.LayerNorm,torch.nn.GroupNorm): K.reset_parameters=lambda s:None
    m=getattr(M,c["name"])(**c["args"]); sd=load_file(p+".safetensors")
    kr=[k_ for k_ in m.state_dict() if k_ not in sd]; print("kurang",kr[:5])
    if kr: raise SystemExit("bobot kurang")
    m.load_state_dict(sd,strict=False,assign=True)
    dt=getattr(m,"dtype",None)
    n=0
    for q,v in m.named_parameters():
        if q in sd and sd[q].dtype==torch.float16: v.data=v.data.to(BF); n+=1
    m.dtype=BF; m.use_fp16=True; print(k,"bf16:",n,flush=True); return m.eval()
def jala_hemat():
    """ekstraksi jala hanya di kubus aktif (asli memakai kisi padat 256^3 = >4 GB RAM)"""
    from trellis.representations.mesh import cube2mesh as cm; from trellis.representations.mesh.flexicubes.flexicubes import FlexiCubes as FC
    def init(s,device="cpu",res=64,use_color=True):
        s.device="cpu"; s.res=res; s.mesh_extractor=FC(device="cpu"); s.sdf_bias=-1.0/res; s.use_color=use_color; s._calc_layout()
    K=lambda c:(c[:,0].long()*1024+c[:,1])*1024+c[:,2]
    def cari(ks,o,q): p=torch.searchsorted(ks,q).clamp(max=len(ks)-1); return torch.where(ks[p]==q,o[p],torch.full_like(p,-1))
    def panggil(s,x,training=False):
        co=x.coords[:,1:].long(); f=x.feats; sdf,de,col,w=[s.get_layout(f,n) for n in ("sdf","deform","color","weights")]; sdf=sdf+s.sdf_bias
        vp,va,_=cm.sparse_cube2verts(co,torch.cat([sdf,de,col],-1),training=False); neg=vp[va[:,0]<0]
        off=torch.stack(torch.meshgrid(*[torch.arange(-1,1)]*3,indexing="ij"),-1).reshape(-1,3); nb=(neg[:,None]+off[None]).reshape(-1,3); nb=nb[((nb>=0)&(nb<s.res)).all(1)]
        al=torch.unique(torch.cat([co,nb]),dim=0); V,cu=cm.construct_voxel_grid(al); k=K(vp); ks,o=k.sort(); j=cari(ks,o,K(V)); A=torch.zeros(len(V),va.shape[1]); A[:,0]=1; A[j>=0]=va[j[j>=0]]
        k=K(co); ks,o=k.sort(); j=cari(ks,o,K(al)); W=torch.zeros(len(al),w.shape[1]); W[j>=0]=w[j[j>=0]]; s.mesh_extractor.koord=al
        v,f_,L,c=s.mesh_extractor(voxelgrid_vertices=cm.get_defomed_verts(V,A[:,1:4],s.res),scalar_field=A[:,0],cube_idx=cu,resolution=s.res,beta=W[:,:12],alpha=W[:,12:20],gamma_f=W[:,20],voxelgrid_colors=A[:,4:],training=False)
        return cm.MeshExtractResult(vertices=v,faces=f_,vertex_attrs=c,res=s.res)
    def kasus(s,occ,surf,res):
        ci=(occ[surf]*s.cube_corners_idx[None]).sum(-1); pc=s.check_table[ci]; tc=pc[:,0]==1; ix=torch.arange(len(ci))[tc]; pc=pc[tc]
        if len(ix)==0: return ci
        c=s.koord[surf][tc]; k=K(c); ks,o=k.sort(); a=c+pc[:,1:4]; ok=((a>=0)&(a<res)).all(1); j=cari(ks,o,K(a.clamp(min=0))); iv=ok&(j>=0); ci[ix[iv]]=pc[iv][:,-1]; return ci
    cm.SparseFeatures2Mesh.__init__=init; cm.SparseFeatures2Mesh.__call__=panggil; FC._get_case_id=torch.no_grad()(kasus)
def siapkan(f):
    im=Image.open(f).convert("RGBA"); a=np.array(im)
    if a[...,3].min()>250:
        import cv2
        rgb=a[...,:3].copy(); h,w=rgb.shape[:2]; lab=cv2.cvtColor(rgb,cv2.COLOR_RGB2LAB).astype(np.float32)
        tepi=np.concatenate([lab[:12].reshape(-1,3),lab[-12:].reshape(-1,3),lab[:,:12].reshape(-1,3),lab[:,-12:].reshape(-1,3)])
        # latar = bidang halus: cocokkan polinom tingkat 2 dari piksel tepi, lalu perhalus dengan GrabCut
        yy,xx=np.mgrid[0:h,0:w]/float(h); X=np.stack([np.ones_like(xx),xx,yy,xx*yy,xx**2,yy**2],-1)
        tm=np.zeros((h,w),bool); tm[:12]=tm[-12:]=1; tm[:,:12]=tm[:,-12:]=1
        co=np.linalg.lstsq(X[tm],lab[tm],rcond=None)[0]; d=np.linalg.norm((lab-X@co)*[0.7,1.6,1.6],axis=-1)
        g=np.full((h,w),cv2.GC_PR_BGD,np.uint8); g[d>14]=cv2.GC_PR_FGD; g[d>40]=cv2.GC_FGD; g[d<5]=cv2.GC_BGD; g[tm]=cv2.GC_BGD
        cv2.grabCut(cv2.cvtColor(rgb,cv2.COLOR_RGB2BGR),g,None,np.zeros((1,65)),np.zeros((1,65)),4,cv2.GC_INIT_WITH_MASK)
        k=((g==1)|(g==3)).astype(np.uint8); n,lb,st,_=cv2.connectedComponentsWithStats(k); k=np.isin(lb,[i for i in range(1,n) if st[i,4]>0.002*h*w]).astype(np.uint8)
        al=cv2.GaussianBlur(cv2.erode(k,np.ones((3,3),np.uint8)).astype(np.float32),(3,3),0); a[...,3]=(al*255).astype(np.uint8)
    al=a[...,3]; ys,xs=np.nonzero(al>204); cy,cx=(ys.min()+ys.max())/2,(xs.min()+xs.max())/2; s=max(np.ptp(ys),np.ptp(xs))*1.2/2
    im=Image.fromarray(a).crop((int(cx-s),int(cy-s),int(cx+s),int(cy+s))).resize((518,518),Image.LANCZOS)
    b=np.array(im).astype(np.float32)/255; b=b[...,:3]*b[...,3:]; Image.fromarray((b*255).astype(np.uint8)).save("/tmp/monster/tri/"+NM+"_masuk.png"); return b
def kondisi(b):
    from transformers import Dinov2WithRegistersModel as DM
    global _dn
    if "_dn" not in globals(): _dn=DM.from_pretrained("/tmp/monster/hf/dino",torch_dtype=torch.float32).eval()
    x=(torch.from_numpy(b).permute(2,0,1)[None]-torch.tensor([.485,.456,.406])[:,None,None])/torch.tensor([.229,.224,.225])[:,None,None]
    h=_dn(x,output_hidden_states=True).hidden_states[-1]; return F.layer_norm(h,h.shape[-1:])
def sampel(m,x,c,steps,cfg=5.0,iv=(0.5,1.0),rt=3.0):
    t=np.linspace(1,0,steps+1); t=rt*t/(1+(rt-1)*t); nc=torch.zeros_like(c); t0=time.time()
    for a,b in zip(t[:-1],t[1:]):
        T=torch.tensor([1000*a],dtype=torch.float32); v=m(x,T,c)
        if iv[0]<=a<=iv[1]: v=v*(1+cfg)-m(x,T,nc)*cfg
        x=x-v*float(a-b)
    print("  sampel %.0f dtk"%(time.time()-t0),flush=True); return x
STEP=int(os.environ.get("STEP","12")); O="/tmp/monster/tri/"
os.makedirs(O,exist_ok=True); tahap=sys.argv[1]
# tahap terpisah supaya RAM kecil & bisa dilanjutkan: kond, bentuk, laten, jala
with torch.no_grad():
    J=[]
    for a in sys.argv[2:]:
        NM,r=a.split("="); f,_,s_=r.partition(":"); J.append((NM,f,int(s_ or 1)))
    if tahap=="kond":
        for NM,f,sd in J:
            if not os.path.exists(O+NM+"_k.pt"): torch.save(kondisi(siapkan(f)).to(BF),O+NM+"_k.pt")
    if tahap=="bentuk":
        J=[j for j in J if not os.path.exists(O+j[0]+"_c.pt")]
        if J: fm=muat("sparse_structure_flow_model"); dc=muat("sparse_structure_decoder")
        for NM,f,sd in J:
            torch.manual_seed(sd); z=sampel(fm,torch.randn(1,8,16,16,16),torch.load(O+NM+"_k.pt").float(),STEP); c=torch.argwhere(dc(z)>0)[:,[0,2,3,4]].int(); print(NM,"voksel",len(c),flush=True); torch.save(c,O+NM+"_c.pt")
    if tahap=="laten":
        J=[j for j in J if not os.path.exists(O+j[0]+"_z.pt")]; st=PJ["slat_normalization"]
        if J: fm=muat("slat_flow_model")
        for NM,f,sd in J:
            c=torch.load(O+NM+"_c.pt"); torch.manual_seed(sd); z=sampel(fm,sp.SparseTensor(feats=torch.randn(len(c),8),coords=c),torch.load(O+NM+"_k.pt").float(),STEP)
            torch.save((z.feats*torch.tensor(st["std"])[None]+torch.tensor(st["mean"])[None],c),O+NM+"_z.pt")
    if tahap=="jala":
        for NM,f,sd in J:
            if os.path.exists(O+NM+".npz"): continue
            t=time.time(); ft,c=torch.load(O+NM+"_z.pt"); x=sp.SparseTensor(feats=ft.float(),coords=c); dg=muat("slat_decoder_gs"); g=dg(x)[0]; del dg
            G=dict(gx=g.get_xyz.float().numpy(),gc=g._features_dc.float().numpy()[:,0]*0.28209479+0.5,gs=g.get_scaling.float().numpy(),gr=g.get_rotation.float().numpy(),go=g.get_opacity.float().numpy()[:,0]); del g
            x=sp.SparseTensor(feats=ft.float(),coords=c); jala_hemat(); dm=muat("slat_decoder_mesh"); mh=dm(x)[0]; del dm
            np.savez(O+NM+".npz",v=mh.vertices.float().numpy(),f=mh.faces.numpy().astype(np.int32),a=mh.vertex_attrs.float().numpy(),**G); print(NM,"segitiga",len(mh.faces),"dekode %.0f dtk"%(time.time()-t),flush=True)
