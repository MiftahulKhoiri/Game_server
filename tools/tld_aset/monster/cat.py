"""Tahap 5a: hasil panggang olah/<jala>_{a,n,o}.png -> kulit akhir olah/kulit/<nama>_{a,n,o,e}.png menurut KULIT di sendi.py.
gaya: asli | lava | batu | bayangan | kutuk. Pakai: cat.py nama_kulit... (lalu pasang.py kulit_<nama>)"""
import sys,os,cv2,numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from sendi import KULIT
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/")
hx=lambda c:np.array([int(c[i:i+2],16) for i in (0,2,4)])/255.
sm=lambda a,b,x:(lambda k:k*k*(3-2*k))(np.clip((x-a)/(b-a),0,1))
def nilai(p,f,k):
    """derau nilai 3D halus 0..1"""
    q=p*f+k*7.31; i=np.floor(q).astype(np.int64); u=q-i; u=u*u*(3-2*u); o=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1):
                h=(i[:,0]+a)*374761393+(i[:,1]+b)*668265263+(i[:,2]+c)*2147483647+k*1274126177; h=(h^(h>>13))*1274126177; h=((h^(h>>16))&0xffff)/65535.
                o=o+h*(u[:,0] if a else 1-u[:,0])*(u[:,1] if b else 1-u[:,1])*(u[:,2] if c else 1-u[:,2])
    return o
def fbm(p,f,k=0,n=4): return sum(nilai(p,f*2**i,k+i)*.5**i for i in range(n))/sum(.5**i for i in range(n))
def retak(p,jrk,k):
    """voronoi 3D: (jarak ke batas sel, nilai acak sel)"""
    r=np.random.default_rng(k); lo,hi=p.min(0)-jrk,p.max(0)+jrk; n=np.ceil((hi-lo)/jrk).astype(int); g=np.stack(np.meshgrid(*[np.arange(x) for x in n],indexing="ij"),-1).reshape(-1,3); g=lo+(g+r.random(g.shape))*jrk
    d,i=cKDTree(g).query(p,k=2,workers=2); return (d[:,1]-d[:,0])/jrk,r.random(len(g))[i[:,0]]
def buat(nm):
    K=KULIT[nm]; j=K["jala"]; z=np.load(B+"olah/%s_peta.npz"%j); ys,xs=z["ys"].astype(int),z["xs"].astype(int); P=z["pos"].astype(float); nl,nh=z["nl"],z["nh"]; tt,bt=z["tt"],z["bt"]; ada=z["idx"]; U=len(ada); S=max(np.ptp(P,0)); P0=P/S
    rd=lambda s:cv2.imread(B+"olah/%s_%s.png"%(j,s))[...,::-1].astype(np.float32)/255
    A=rd("a"); blur=cv2.GaussianBlur(A,(0,0),2.2); A=np.clip(A+(A-blur)*K.get("tajam",.7),0,1); a=A[ys,xs]; ao=rd("o")[ys,xs,0]; n=rd("n")[ys,xs]*2-1
    # ratakan cahaya yang ikut terpanggang (punggung/bawah gelap): bagi dengan terang rata-rata setempat
    if K.get("rata",.7)>0:
        c_=.035; q_=np.floor(P0/c_).astype(np.int64); _u,ix,iv,ct=np.unique(q_,axis=0,return_index=True,return_inverse=True,return_counts=True); iv=iv.reshape(-1); lm=a@[.3,.59,.11]; ml=np.bincount(iv,lm)/ct; pc=np.stack([np.bincount(iv,P0[:,k])/ct for k in range(3)],1); dd,ii=cKDTree(pc).query(P0,k=min(14,len(pc)),workers=2); wg=np.exp(-(dd/.05)**2)*ct[ii]+1e-9; lo=(ml[ii]*wg).sum(1)/wg.sum(1)
        det=np.clip((a@[.3,.59,.11])/np.maximum(lo,.02),.35,1.7); K['_det']=det; K['_lo']=lo
        tg=np.clip(K.get("sasaran",.34),.05,.9); a=np.clip(a*((tg/np.maximum(lo,.03))**K.get("rata",.7))[:,None],0,1)
    g=a@[.3,.59,.11]; a=np.clip(g[:,None]+(a-g[:,None])*K.get("jenuh",1.12),0,1); a=np.clip((a-.5)*K.get("kontras",1.08)+.5+K.get("terang",0),0,1); g=a@[.3,.59,.11]; sat=(a.max(1)-a.min(1))/(a.max(1)+.05)
    if "tinta" in K: t=hx(K["tinta"][0]); kk=K["tinta"][1]; a=a*(1-kk)+(g[:,None]**.9*t*1.9)*kk
    if "awal" in K: K["awal"].K=K; a=K["awal"](P,a,g,nl,(fbm,sm,hx,retak)); g=a@[.3,.59,.11]
    a0s=a.copy(); ks=np.clip(K.get("kasar",.72)+(0.45-g)*.25,.2,1); mt=np.zeros(len(P)); e=np.zeros((len(P),3)); H=None; ga=K.get("gaya","asli")
    w=P0+.02*np.stack([fbm(P0,14,q,2)-.5 for q in (1,2,3)],1)*2
    if K.get("logam"):
        m=sm(.30,.16,sat)*sm(.07,.16,g)*sm(.93,.72,g)*sm(*K.get("logam_z",(-9,-8)),P[:,2]); mt=.85*m; ks=ks*(1-m)+(.42+.3*fbm(P0,40,3))*m
    if ga=="lava":
        a0_=a.copy()
        d1,c1=retak(w,.085,1); d2,c2=retak(w,.034,2); b=hx("2b2522")*(.55+.9*g[:,None])*(.75+.5*c2[:,None]); b=b*(.7+.6*fbm(P0,60,5)[:,None]); r=np.maximum(sm(.040,.003,d1),.55*sm(.034,.003,d2)*sm(.52,.68,fbm(P0,6,9))); pn=sm(.30,.62,fbm(P0,4.5,11)); r=r*(.12+.95*pn)
        ti=sm(.72,1.0,r)*sm(.56,.70,fbm(P0,9,37)); e=r[:,None]*((hx("8a1604")*(1-r[:,None])+hx("f04a0a")*r[:,None])*(1-ti[:,None])+hx("ffb040")*ti[:,None]); a=b*(1-r[:,None])+e*r[:,None]; ks=np.full(len(P),.82); sl=K['selaput'](P,a0_) if 'selaput' in K else np.zeros(len(P)); e=e*(1-.88*sl[:,None]); a=a*(1-sl[:,None])+(a0_*np.array([.62,.34,.26]))*sl[:,None]; H=-(1-sm(0,.2,d1))*.0060-(1-sm(0,.16,d2))*.0022; pan=(1.0,)
    if ga=="batu":
        d1,c1=retak(w,.085,3); d2,c2=retak(w,.034,4); st=hx("8b877c")*(.55+.75*g[:,None])*(.82+.36*c1[:,None])*(.75+.5*fbm(P0,55,6)[:,None]); r=np.maximum(sm(.07,.0,d1),.6*sm(.06,0,d2)); st=st*(1-.72*r[:,None]); ms=sm(.56,.78,fbm(P0,9,8)+.24*nl[:,2]); st=st*(1-ms[:,None])+hx("454b2c")*(.6+.8*fbm(P0,90,2)[:,None])*(.6+.6*g[:,None])*ms[:,None]; a=st*.80*K.get("redup",1); ks=np.full(len(P),.93); H=-r*.0042+c2*.0012
    if ga in("bayangan","kutuk"):
        d1,c1=retak(w,.10,21); d2,c2=retak(w+.004*fbm(P0,70,33)[:,None],.040,22); r=np.maximum(sm(.040,.002,d1),.55*sm(.030,.002,d2))*sm(.50,.64,fbm(P0,5,23))*(.4+.6*fbm(P0,26,29)); r=r*(1-(K['selaput'](P,a) if 'selaput' in K else 0)); t=hx(K.get("urat","9a48ff")); 
        if ga=="bayangan": a=(hx("231d2e")*(.45+1.5*g[:,None])+a*.08)*(.8+.4*fbm(P0,30,2)[:,None])
        else: a=a*(hx("b8a8c8")*.86)
        e=r[:,None]*t; a=a*(1-.75*sm(.0,.5,r)[:,None])+e*.5
    if "bulu" in K and ga not in("lava","batu"):  # helai bulu: derau halus ditarik sepanjang arah bulu
        uk,kuat,ar=K["bulu"]; d_=np.tile(np.array(ar,float),(len(P),1)); d_=d_-nl*(d_*nl).sum(1,keepdims=True); d_/=np.linalg.norm(d_,axis=1,keepdims=True)+1e-6; br=sum(nilai(P0+d_*k_*uk*1.1,1/uk,41) for k_ in range(-6,7))/13; b2=sum(nilai(P0+d_*k_*uk*1.8,.55/uk,43) for k_ in range(-6,7))/13; br=np.clip((br-.5)*3.6+(b2-.5)*2.2+.5,0,1); a=a*(1+kuat*(br-.5)*1.5)[:,None]; H=(H if H is not None else 0)+br*uk*.22*kuat; ks=np.clip(ks+.08,0,1)
    if "sisik" in K:  # sisik timbul: sel voronoi kecil, menghindari selaput/perut/tanduk
        uk,msk=K["sisik"]; m_=msk(P,a0s,nl)*(1.0 if ga!="lava" else .35); d1,c1=retak(P0+.0015*np.stack([fbm(P0,60,q,2)-.5 for q in (31,32,33)],1),uk,12); dom=sm(0,.55,d1); a=a*(1-m_[:,None]*(1-(.55+.55*dom)*(.80+.42*c1))[:,None]); ks=ks*(1-.22*m_*dom); H=(H if H is not None else 0)+m_*dom*uk*.16; sisikN=True
    if H is not None:  # normal tambahan dari tinggi: beda hingga di ruang tekstur (dekat = tetangga di pulau UV yang sama)
        im=np.zeros((U,U),np.float32); im[ys,xs]=H; mk=ada.astype(np.float32); f=cv2.GaussianBlur(im,(0,0),1)/np.maximum(cv2.GaussianBlur(mk,(0,0),1),1e-3)
        px=np.zeros((U,U,3),np.float32); px[ys,xs]=P0; tx=np.linalg.norm(np.roll(px,-1,1)-px,axis=-1); sc=np.median(tx[ada&np.roll(ada,-1,1)])+1e-9; gx=(np.roll(f,-1,1)-np.roll(f,1,1))/(2*sc); gy=-(np.roll(f,-1,0)-np.roll(f,1,0))/(2*sc); dl=(cv2.erode(ada.astype(np.uint8),np.ones((3,3)))>0); gx=np.where(dl,gx,0)[ys,xs]; gy=np.where(dl,gy,0)[ys,xs]
        n=n*([.55,.55,1] if ga in ('lava','batu') else [1,1,1]); n=np.stack([n[:,0]-np.clip(gx,-1.2,1.2)*.8,n[:,1]-np.clip(gy,-1.2,1.2)*.8,n[:,2]],-1)
    n/=np.linalg.norm(n,axis=1,keepdims=True)
    for q in K.get("mata",[]):   # (titik, jari-jari, warna, kuat pendar, celah?)
        c=np.array(q[0],float); 
        for m in ((1,1,1),(-1,1,1)) if len(q)<6 or q[5] else ((1,1,1),):
            d=np.linalg.norm((P-c*np.array(m)),axis=1)/q[1]; i=sm(1.0,.75,d)*(P[:,1]<c[1]+q[1]*.6); cl=hx(q[2]); s=np.clip(1.25-.6*d,0,1); wr=cl*s[:,None]
            if len(q)>4 and q[4]: pu=sm(.42,.30,np.linalg.norm((P-c*np.array(m))[:,[0,1]],axis=1)/q[1]*1.0) if q[4]=="celah" else sm(.45,.34,d); wr=wr*(1-pu[:,None]); s=s*(1-pu)
            a=a*(1-i[:,None])+wr*i[:,None]; e=e*(1-i[:,None])+(cl*(s*q[3])[:,None])*i[:,None]; ks=ks*(1-i)+.12*i; mt=mt*(1-i)
    for q in K.get("cat",[]):    # (titik, jari-jari, warna, kuat)
        i=sm(1,.6,np.linalg.norm(P-np.array(q[0]),axis=1)/q[1])*q[3]; a=a*(1-i[:,None])+hx(q[2])*(.4+1.0*g[:,None])*i[:,None]
    if "ubah" in K: a,e,ks,mt=K["ubah"](P,a,e,ks,mt,ao,g,sat,nl,(fbm,sm,hx,retak))
    def simpan(d,s,uk=U):
        im=np.zeros((U,U,3),np.float32); im[ys,xs]=d; ds,lb=cv2.distanceTransformWithLabels((~ada).astype(np.uint8),cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL); yy,xx=np.nonzero(ada); lut=np.zeros((lb.max()+1,2),int); lut[lb[yy,xx]]=np.stack([yy,xx],-1); q=lut[lb]; im=im[q[...,0],q[...,1]]
        if uk!=U: im=cv2.resize(im,(uk,uk),interpolation=cv2.INTER_AREA)
        b_=max(3,int(im.shape[0]*.011))  # rongga mulut (kiri) & gigi (kanan)
        L_=im.shape[1]; c_=[int(L_*q) for q in (0,.4,.7,.85,1)]  # rongga | gigi | selaput mata | manik
        ir=hx(K.get("iris","ffb020"))
        if s=="a": q_=np.linspace(0,1,int(L_*.3)); rs_=.75+.25*np.sin(q_*70); im[:b_,:len(q_)]=hx(K.get("rongga","4a1216"))*((1.15-.95*q_)*rs_)[:,None]; im[:b_,len(q_):c_[1]]=hx(K.get("lidah","7a2a2c")); im[:b_,c_[1]:c_[2]]=hx(K.get("gigi","d9cda8")); im[:b_,c_[2]:c_[3]]=ir; im[:b_,c_[3]:]=.01
        elif s=="n": im[:b_]=(.5,.5,1)
        elif s=="o": im[:b_]=(1,.35,0); im[:b_,c_[2]:]=(1,.08,0)
        else: im[:b_]=0; q_=np.linspace(0,1,int(L_*.3)); im[:b_,:len(q_)]=hx(K.get("rongga_pendar","000000"))*(q_**1.6)[:,None]; im[:b_,c_[2]:c_[3]]=ir*K.get("iris_kuat",.55)
        cv2.imwrite(B+"olah/kulit/%s_%s.png"%(nm,s),(np.clip(im,0,1)[...,::-1]*255+.5).astype(np.uint8))
    aoa=np.clip(.35+.65*ao,0,1); simpan(a*(1-.35*(1-aoa[:,None])),"a"); simpan(n*.5+.5,"n"); simpan(np.stack([aoa,ks,mt],-1),"o",U//2)
    if e.max()>.02 or "iris" in K: simpan(e,"e",U//2)
    print("kulit",nm,"pendar %.2f%%"%(100*(e.max(1)>.1).mean()),flush=True)
if __name__=="__main__":
    for n in sys.argv[1:]: buat(n)
