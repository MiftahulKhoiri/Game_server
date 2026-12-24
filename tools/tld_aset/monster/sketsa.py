"""Tampak depan/samping/atas berkisi dari tri/<nama>.npz untuk menandai sendi. sketsa.py nama [putar] -> olah/<nama>_sketsa.png"""
import sys,os,numpy as np,cv2
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/")
z=np.load(B+"tri/%s.npz"%sys.argv[1]); p=np.radians(float(sys.argv[2]) if len(sys.argv)>2 else 0); R=np.array([[np.cos(p),-np.sin(p),0],[np.sin(p),np.cos(p),0],[0,0,1]])
V=z["v"]@R.T; C=np.clip(z["a"][:,:3],0,1)
if "gx" in z:
    from scipy.spatial import cKDTree
    o=z["go"]>.3; C=np.clip(z["gc"][o][cKDTree(z["gx"][o]).query(z["v"])[1]],0,1)
 N=(z["a"][:,3:6]*2-1)@R.T; S=760
def view(ax,ay,d,lab):
    im=np.full((S,S,3),60,np.uint8); x=((V@ax+0.52)/1.04*S); y=S-((V@ay+0.52)/1.04*S); dep=V@d; o=np.argsort(-dep); sh=0.45+0.55*np.clip(-(N@d),0,1)
    c=(np.clip(C*sh[:,None]*1.25,0,1)*255).astype(np.uint8)[:,::-1]; xi=np.clip(x.astype(int),0,S-2); yi=np.clip(y.astype(int),0,S-2)
    for dx in (0,1,2):
        for dy in (0,1,2): im[np.clip(yi[o]+dy,0,S-1),np.clip(xi[o]+dx,0,S-1)]=c[o]
    for g in np.arange(-0.5,0.51,0.1):
        k=int((g+0.52)/1.04*S); cv2.line(im,(k,0),(k,S),(120,120,60),1); cv2.line(im,(0,S-k),(S,S-k),(120,120,60),1); cv2.putText(im,"%.1f"%g,(k+2,S-3),0,0.35,(0,255,255)); cv2.putText(im,"%.1f"%g,(1,S-k-2),0,0.35,(0,255,255))
    cv2.putText(im,lab,(5,16),0,0.5,(255,255,255)); return im
X,Y,Z=np.eye(3)
cv2.imwrite(B+"olah/%s_sketsa.png"%sys.argv[1],np.hstack([view(X,Z,Y,"DEPAN (x,z) lihat dari -Y"),view(Y,Z,-X,"SAMPING (y,z) lihat dari +X"),view(X,-Y,-Z,"ATAS (x,-y)")]))
