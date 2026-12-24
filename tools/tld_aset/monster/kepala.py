import torch,glob
from safetensors import safe_open
def isi(model,folder):
    sd={}
    for f in sorted(glob.glob(folder+"/*.safetensors")):
        with safe_open(f,"pt") as h:
            for k in h.keys(): sd[k]=h.get_tensor(k)
    r=model.load_state_dict(sd,assign=True,strict=False); print("kurang",r.missing_keys[:4],"lebih",r.unexpected_keys[:4]); return model
def baca(f):
    o=[]
    for l in open(f):
        l=l.strip()
        if l and l[0]!="#":
            a=l.split("|"); o.append((a[0].strip(),int(a[1]),a[2].strip(), a[3].strip() if len(a)>3 else ""))
    return o

def alir(model,berkas,daftar):
    """bobot blok dibaca dari disk tepat sebelum dipakai (satu penyangga per jenis blok), supaya muat di RAM kecil"""
    import json,struct,os,numpy as np
    fd=os.open(berkas,os.O_RDONLY); n=struct.unpack("<Q",os.pread(fd,8,0))[0]; H=json.loads(os.pread(fd,n,8)); B0=8+n; H.pop("__metadata__",None)
    BL=[(d,i,b) for d in daftar for i,b in enumerate(getattr(model,d))]; pre=tuple("%s."%d for d in daftar); sd={}
    for k,h in H.items():
        if not k.startswith(pre):
            a,b=h["data_offsets"]; sd[k]=torch.frombuffer(bytearray(os.pread(fd,b-a,B0+a)),dtype=torch.bfloat16).reshape(h["shape"])
    r=model.load_state_dict(sd,assign=True,strict=False); print("lebih",r.unexpected_keys[:3])
    kolam={}
    for d,i,b in BL:
        if d not in kolam: kolam[d]={q:torch.empty(p.shape,dtype=torch.bfloat16) for q,p in b.named_parameters()}
        for q,p in list(b.named_parameters()):
            m=b.get_submodule(q.rpartition(".")[0]); setattr(m,q.rpartition(".")[2],torch.nn.Parameter(kolam[d][q],requires_grad=False))
        def isi_blok(mod,arg,kw=None,d=d,i=i):
            for q,t in kolam[d].items():
                h=H["%s.%d.%s"%(d,i,q)]; a,e=h["data_offsets"]; assert list(t.shape)==h["shape"] and h["dtype"]=="BF16"
                mv=memoryview(t.view(torch.uint8).reshape(-1).numpy()); o=0
                while o<e-a: o+=os.preadv(fd,[mv[o:]],B0+a+o)
                os.posix_fadvise(fd,B0+a,e-a,os.POSIX_FADV_DONTNEED)
        b.register_forward_pre_hook(isi_blok)
