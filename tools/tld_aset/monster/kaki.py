"""Bantu mencari pusat kaki/badan: irisan mendatar jala tri/<nama> (setelah LURUS). kaki.py nama z1 z2 ..."""
import sys,os,numpy as np; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc; from scipy.spatial import cKDTree
from sendi import LURUS
z=np.load("/home/claude/kerja/bahan/monster/tri/%s.npz"%sys.argv[1]);V=z["v"].astype(float); nm=sys.argv[1]
if nm in LURUS: q=np.array(LURUS[nm]); V[:,0]-=np.interp(V[:,1],q[:,0],q[:,1])
PT=float(os.environ.get("PUT","0")); c,s=np.cos(np.radians(PT)),np.sin(np.radians(PT)); V=V@np.array([[c,-s,0],[s,c,0],[0,0,1]]).T
for h in map(float,sys.argv[2:]):
    P=V[np.abs(V[:,2]-h)<.004][:,:2]; p=cKDTree(P).query_pairs(.014,output_type="ndarray"); l=cc(coo_matrix((np.ones(len(p)),(p[:,0],p[:,1])),shape=(len(P),)*2),directed=False)[1]
    print(h,[(tuple(((P[l==i].min(0)+P[l==i].max(0))/2).round(3)),tuple((np.ptp(P[l==i],0)).round(3))) for i in range(l.max()+1) if (l==i).sum()>25])
