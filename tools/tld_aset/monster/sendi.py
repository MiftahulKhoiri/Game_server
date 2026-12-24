"""Titik sendi tiap jala (satuan jala; hadap -Y, kiri makhluk = +X). Dibaca rangka.py; titik dibaca dari olah/<nama>_sketsa.png."""
import numpy as np
SENDI={}
_y=[0.004]+list(np.linspace(.05,.98,17)); 
SENDI["ular"]=dict(jenis="ular",geser=(0,-.42,-.0125),halus=1,bobot="jarak",L=dict(ruas=[(0,y-.42,.0175) for y in _y],moncong=(0,-.082-.42,.0185),rahang=(0,.0-.42,.014),dagu=(0,-.08-.42,.013),tebal=.0175))
def _ular(v,W,bn,r,J):
    z=np.load("/home/claude/kerja/bahan/monster/olah/ular.npz"); a,b=z["rahang"]; W[:]=W*1; k=bn.index("kepala"); j=bn.index("rahang"); n=np.arange(len(v)); d=v[:,1]+.42
    kp=(d<.004)|(n>=a); W[kp]=0; W[kp,k]=1; W[a:b]=0; W[a:b,j]=1; l=int(z["lidah"]); W[l:]=0; W[l:,j]=1; return W
SENDI["ular"]["atur"]=_ular
