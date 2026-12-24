# Pengganti spconv untuk CPU: konvolusi submanifold dengan tabel tetangga.
import torch,torch.nn as nn,torch.nn.functional as F,math
class ConvAlgo: Native=0; MaskImplicitGemm=1
class SparseConvTensor:
    def __init__(s,features,indices,spatial_shape,batch_size,grid=None,voxel_num=None,indice_dict=None,benchmark=False):
        s._features=features; s.indices=indices; s.spatial_shape=spatial_shape; s.batch_size=batch_size; s.grid=grid; s.voxel_num=voxel_num
        s.indice_dict=indice_dict if indice_dict is not None else {}
        s.benchmark=False;s.benchmark_record={};s.thrust_allocator=None;s._timer=None;s.force_algo=None;s.int8_scale=None
    @property
    def features(s): return s._features
    @features.setter
    def features(s,v): s._features=v
def tetangga(ix):
    c=ix[:,1:].long()+1; R=int(c.max())+2; key=(c[:,0]*R+c[:,1])*R+c[:,2]; ks,o=key.sort(); out=[]
    for a in (-1,0,1):
        for b in (-1,0,1):
            for d in (-1,0,1):
                q=key+(a*R+b)*R+d; p=torch.searchsorted(ks,q).clamp(max=len(ks)-1); ok=ks[p]==q
                out.append(torch.where(ok,o[p],torch.full_like(p,len(ks))).int())
    return out
class SubMConv3d(nn.Module):
    def __init__(s,i,o,k,dilation=1,bias=True,indice_key=None,algo=None):
        super().__init__(); k=k if isinstance(k,int) else k[0]; s.k=k; s.in_channels=i; s.out_channels=o; s.key=indice_key
        s.weight=nn.Parameter(torch.zeros(o,k,k,k,i)); s.bias=nn.Parameter(torch.zeros(o)) if bias else None
    def forward(s,x):
        f=x.features; W=s.weight
        if s.k==1: y=F.linear(f,W[:,0,0,0],s.bias)
        else:
            nb=x.indice_dict.get(s.key) if s.key else None
            if nb is None or len(nb[0])!=len(f): nb=tetangga(x.indices); x.indice_dict[s.key]=nb
            W=W.reshape(s.out_channels,27,-1); y=torch.empty(len(f),s.out_channels,dtype=f.dtype); fp=torch.cat([f,torch.zeros(1,f.shape[1],dtype=f.dtype)])
            B=8192; NB=torch.stack(nb,1)
            Wm=W.reshape(s.out_channels,-1)
            for a in range(0,len(f),B):
                y[a:a+B]=F.linear(fp[NB[a:a+B].long()].reshape(-1,Wm.shape[1]),Wm,s.bias)
        r=SparseConvTensor(y,x.indices,x.spatial_shape,x.batch_size,None,None,x.indice_dict); return r
class SparseConv3d(nn.Module):
    def __init__(s,*a,**k): raise NotImplementedError
SparseInverseConv3d=SparseConv3d
