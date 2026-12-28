import torch
from torch.nn.functional import scaled_dot_product_attention as sdpa
class _M:
    def __init__(s,q,kv): s.q=q; s.kv=kv
class fmha:
    class BlockDiagonalMask:
        @staticmethod
        def from_seqlens(q,kv=None): return _M(list(q),list(kv) if kv is not None else list(q))
def _s(q,k,v,m=None): return sdpa(q.transpose(1,2),k.transpose(1,2),v.transpose(1,2),attn_mask=m).transpose(1,2)
def memory_efficient_attention(q,k,v,attn_bias=None):
    dt=v.dtype; q=q.to(dt);k=k.to(dt)
    if attn_bias is None or len(attn_bias.q)==1: return _s(q,k,v)
    assert attn_bias.q==attn_bias.kv
    L=torch.tensor(attn_bias.q); O=torch.cumsum(L,0)-L; out=torch.empty_like(v); o=L.argsort()
    B=32
    for a in range(0,len(o),B):
        ids=o[a:a+B]; n=int(L[ids].max()); r=torch.arange(n)[None]; idx=O[ids][:,None]+r; ok=r<L[ids][:,None]; idx=torch.where(ok,idx,O[ids][:,None])
        m=torch.zeros(ok.shape,dtype=dt).masked_fill(~ok,-1e9)[:,None,None,:]
        y=_s(q[0][idx],k[0][idx],v[0][idx],m); out[0][idx[ok]]=y[ok]
    return out
