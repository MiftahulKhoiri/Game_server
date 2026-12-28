"""Ular dari nol: badan cincin lurus sepanjang +Y (kepala di -Y), kepala berrahang terpisah, taring, lidah, mata; tekstur sisik dihitung langsung (tanpa panggang). -> olah/ular.npz, olah/ular*_{a,n,o,e}.png"""
import os,numpy as np,cv2
from scipy.ndimage import gaussian_filter
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); NS=18; U=1024
# profil: y dari 0 (leher) .. 1 (ujung ekor)
def rad(u): return 0.0125+0.0165*np.clip(u/.22,0,1)**.8*(1-np.clip((u-.45)/.55,0,1)**1.7)-0.0112*np.clip((u-.80)/.2,0,1)
V=[];F=[];UV=[]
def cincin(c,rx,rzu,rzd,pang=2.0,datar=None):
    a=np.linspace(0,2*np.pi,NS+1)[:-1]+np.pi/2*0; x=np.cos(a); z=np.sin(a); e=2/pang; X=np.sign(x)*abs(x)**e*rx; Z=np.where(z>0,abs(z)**e*rzu,-abs(z)**e*rzd)
    if datar is not None: Z=np.maximum(Z,datar) if datar<=0 else Z
    return np.stack([c[0]+X,np.full(NS,c[1]),c[2]+Z],1)
def tabung(R,uvf,tutup=(True,True)):
    b=len(V); 
    for r in R: V.extend(r.tolist())
    n=len(R)
    for i in range(n-1):
        for j in range(NS):
            k=(j+1)%NS; q=[b+i*NS+j,b+(i+1)*NS+j,b+(i+1)*NS+k,b+i*NS+k]; uq=[uvf(i,j),uvf(i+1,j),uvf(i+1,j+1),uvf(i,j+1)]
            F.append([q[0],q[1],q[2]]);UV.append([uq[0],uq[1],uq[2]]);F.append([q[0],q[2],q[3]]);UV.append([uq[0],uq[2],uq[3]])
    for ujung,i in ((tutup[0],0),(tutup[1],n-1)):
        if ujung:
            c=len(V); V.append(np.mean(R[i],0).tolist())
            for j in range(NS):
                k=(j+1)%NS; t=[b+i*NS+j,b+i*NS+k,c]; w=[uvf(i,j),uvf(i,j+1),uvf(i,j+.5)]
                if i>0: t=[t[1],t[0],t[2]]; w=[w[1],w[0],w[2]]
                F.append(t);UV.append(w)
ZB=0.030; N=88; us=np.linspace(0,1,N)
SH=0.2 # tinggi lajur v
def uv_badan(i,j): u=us[min(i,N-1)]*4; s=min(int(u-1e-9),3) if i else 0; return u,j/NS
# badan: pecah 4 lajur supaya UV tidak meloncat
seg=[us[(us>=k/4-1e-9)&(us<=(k+1)/4+1e-9)] for k in range(4)]
seg=[np.unique(np.r_[k/4,s,(k+1)/4]) for k,s in enumerate(seg)]
for k,s in enumerate(seg):
    R=[cincin((0,q,ZB),rad(q)*1.0,rad(q)*1.05,rad(q)*.82,2.25) for q in s]; tabung(R,lambda i,j,s=s,k=k:((s[i]*4-k)*.996+.002,(k+(j/NS)*.98+.01)*SH),(k==0,k==3))
# kepala: profil dari tengkuk (y=.012) ke moncong (y=-.082)
yy=np.array([.012,.0,-.012,-.026,-.040,-.052,-.062,-.071,-.078,-.082]); w=np.array([.0125,.0165,.0225,.0245,.0225,.0185,.0155,.0125,.0085,.0035]); hu=np.array([.0130,.0145,.0165,.0172,.0165,.0145,.0120,.0098,.0070,.0030]); hd=np.array([.0085,.0092,.0098,.0095,.0085,.0072,.0058,.0045,.0032,.0012]); m=-.0015
def uvk(base,h): return lambda i,j:((i/(len(yy)-1))*.44+base,(4+.02+(j/NS)*.96*h)*SH)
R=[cincin((0,y,ZB),a,b,.0018,2.4) for y,a,b in zip(yy,w,hu)]; 
for r in R: r[:,2]+=m*0
tabung(R,uvk(.01,1)); a0=len(V)
R=[cincin((0,y+.001,ZB-.0022),a*.95,.0004,b,2.4) for y,a,b in zip(yy,w,hd)]; tabung(R,uvk(.50,1)); jaw=(a0,len(V))
def kerucut(p0,p1,r,uvc,bg=5):
    b=len(V); d=np.array(p1)-p0; d/=np.linalg.norm(d); x=np.cross(d,[1,0,0.1]); x/=np.linalg.norm(x); y=np.cross(d,x)
    for i in range(bg): t=2*np.pi*i/bg; V.append((np.array(p0)+r*(np.cos(t)*x+np.sin(t)*y)).tolist())
    V.append(list(p1))
    for i in range(bg): F.append([b+i,b+(i+1)%bg,b+bg]);UV.append([uvc]*3)
GIGI=(.965,.985); MATA=(.965,.945); LID=(.965,.905)
for s in (1,-1): kerucut((s*.0075,-.066,ZB+.001),(s*.0070,-.0665,ZB-.0125),.0016,GIGI)
def bola(c,r,uvc,n=8,mm=6):
    b=len(V)
    for i in range(mm+1):
        for j in range(n): t=np.pi*i/mm;p=2*np.pi*j/n; V.append([c[0]+r[0]*np.sin(t)*np.cos(p),c[1]+r[1]*np.sin(t)*np.sin(p),c[2]+r[2]*np.cos(t)])
    for i in range(mm):
        for j in range(n):
            k=(j+1)%n; q=[b+i*n+j,b+(i+1)*n+j,b+(i+1)*n+k,b+i*n+k]
            for t in ([0,1,2],[0,2,3]): F.append([q[x] for x in t]); UV.append([ (uvc[0]+(V[q[x]][1]-c[1])/r[1]*.018,uvc[1]+(V[q[x]][2]-c[2])/r[2]*.013) for x in t])
eye=len(V)
for s in (1,-1): bola((s*.0166,-.0535,ZB+.0072),(.0036,.0046,.0043),MATA)
lid=len(V)
for s in (1,-1): kerucut((0,-.060,ZB-.0022),(s*.004,-.112,ZB-.0045),.0010,LID,4)
V=np.array(V);F=np.array(F);UV=np.array(UV); V[:,[0,2]]*=1.55; V[:,1]=np.where(V[:,1]<.012,.012+(V[:,1]-.012)*1.45,V[:,1])  # badan tebal, kepala besar
# normal keluar
from collections import defaultdict
fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); cen=V[F].mean(1); ref=np.stack([np.zeros(len(F)),cen[:,1],np.full(len(F),ZB*1.55)],1)
s=np.einsum("ij,ij->i",fn[:1500],(cen-ref)[:1500]); 
if np.median(s)<0: F=F[:,::-1];UV=UV[:,::-1]; fn=-fn
import bpy,bmesh
me=bpy.data.meshes.new("u"); me.from_pydata(V.tolist(),[],F.tolist()); vn=np.zeros_like(V)
for k in range(3): np.add.at(vn,F[:,k],fn)
vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-12
np.savez(B+"olah/ular.npz",v=V,f=F,uv=UV,vn=vn,ao=np.ones(len(V)),rahang=np.array(jaw),mata=eye,lidah=lid); print("titik",len(V),"segitiga",len(F))
# ---- tekstur
rng=np.random.default_rng(4); X,Y=np.meshgrid((np.arange(U)+.5)/U,1-(np.arange(U)+.5)/U)
lj=np.minimum((Y/SH).astype(int),4); ph=((Y/SH-lj)-.01)/.98; u=np.where(lj<4,(lj+X)/4,0); badan=lj<4; kep=lj==4
sud=ph*2*np.pi; atas=np.sin(sud) # +1 punggung, -1 perut
# sisik wajik: baris melingkar 26, sepanjang 190
def sisik(a,b):
    a2=a; r=np.floor(b); a2=a+.5*(r%2); da=(a2%1)-.5; db=(b%1)-.5
    best=np.full(a.shape,-9.); idn=np.zeros(a.shape)
    for dr in (-1,0,1):
        rr=r+dr; aa=a+.5*(rr%2); ia=np.floor(aa)
        for di in (-1,0,1):
            cx=ia+di+.5; dx=aa-cx; dy=(b-rr-.5); h=1-(np.abs(dx)*1.0+np.abs(dy)*.62)*1.15-0.22*dy; k=h>best; best=np.where(k,h,best); idn=np.where(k,cx*17.13+rr*7.77,idn)
    return best,(np.sin(idn*127.1)*43758.5)%1
ln=np.where(badan,u*150,X*46); hb,hid=sisik(ph*26,ln); hh,hid2=sisik(ph*18,X*40); h=np.where(badan,hb,hh); idn=np.where(badan,hid,hid2)
perut=np.clip((-atas-.55)/.12,0,1); lempeng=(u*105)%1; hp=1-np.abs(lempeng-.5)*1.4-.3*lempeng; h=h*(1-perut)+hp*perut*badan+h*perut*kep
h=gaussian_filter(h,.7); dx=(np.roll(h,-1,1)-np.roll(h,1,1)); dy=-(np.roll(h,-1,0)-np.roll(h,1,0)); nrm=np.stack([-dx*2.2,-dy*2.2,np.ones_like(h)],-1); nrm/=np.linalg.norm(nrm,axis=-1,keepdims=True)
def nois(s,k=0): return (lambda z:(z-z.min())/(np.ptp(z)))(gaussian_filter(np.random.default_rng(k).normal(size=(U,U)),s,mode="wrap"))
kasar=np.clip(.55-.25*(h>.55)+.15*perut,0,1); ao=np.clip(.45+h*.75,0,1)
def hx(c): return np.array([int(c[i:i+2],16) for i in (0,2,4)])/255.
def tulis(nm,dasar,pola,per,mata,mode="wajik",pend=None):
    a=np.abs(((u*34 if mode!="belang" else u*22)%1)-.5)*2; w=np.abs(atas)
    if mode=="wajik": p=np.clip((.95-(a*.9+np.abs(ph-.25)*5.2)),0,1)*3; p=np.clip(p,0,1); tepi=np.clip(1-np.abs(a*.9+np.abs(ph-.25)*5.2-.95)*9,0,1)
    else: p=np.clip((a-.5)*9,0,1); tepi=np.clip(1-np.abs(a-.5)*14,0,1)
    p=np.where(badan,p,np.clip((np.abs(ph-.25)<.05)*1.,0,1)*.7+.0); tepi=np.where(badan,tepi,0)
    c=hx(dasar)*(1-p[...,None])+hx(pola)*p[...,None]; c=c*(1-.55*tepi[...,None]); c=c*(1-perut[...,None])+hx(per)*perut[...,None]; c=c*(.80+.35*idn[...,None])*(.55+.62*np.clip(h,0,1)[...,None])*(.86+.28*nois(9,2)[...,None])
    e=np.zeros((U,U,3))
    # daerah mata, gigi, lidah, mulut
    def kot(uvc,ru,rv): return (np.abs(X-uvc[0])<ru)&(np.abs(Y-uvc[1])<rv)
    M=kot(MATA,.030,.0165); du=(X-MATA[0])/.018; dv=(Y-MATA[1])/.013; ir=np.clip(1.25-np.hypot(du,dv)*.55,0,1); c[M]=(hx(mata)*ir[...,None])[M]; pup=np.abs(du)<.16+0*dv; c[M&pup&(np.abs(dv)<.75)]=.02; e[M]=(hx(mata)*.55*ir[...,None])[M]; e[M&pup]=0
    G=kot(GIGI,.03,.012); c[G]=hx("efe6cf"); L=kot(LID,.03,.018); c[L]=hx("2a1218")
    n=nrm.copy(); 
    for q in (M,G,L): n[q]=[0,0,1]
    ks=kasar.copy(); ks[M]=.08; mt=np.zeros((U,U))
    if pend is not None:
        r=np.clip((.30-h)*4,0,1)*(1-0*perut)*np.clip(nois(26,5)*2.4-.7,0,1); e+=hx(pend)*r[...,None]*1.0
    sv=lambda s,i:cv2.imwrite(B+"olah/%s_%s.png"%(nm,s),(np.clip(i,0,1)[...,::-1]*255).astype(np.uint8))
    sv("a",c); sv("n",n*.5+.5); sv("o",np.stack([ao,ks,mt],-1)); sv("e",cv2.resize(e.astype(np.float32),(512,512),interpolation=cv2.INTER_AREA))
tulis("ular","6d6440","3a2c18","b9a878","ffb020")                       # ular sawah
tulis("ular_hutan","3f6a34","1e3a22","a8b878","ffd83a")                 # hijau hutan
tulis("ular_belang","c9a03a","15120e","d8c890","ff5a1e","belang")       # belang kuning-hitam
tulis("ular_lava","2a201d","140d0b","4a2a1a","ffc030","wajik","ff6a18")
tulis("ular_batu","7c7a72","55574c","9a978c","ffb040","wajik")
tulis("ular_bayangan","2a2140","100a1c","4a3a6a","d880ff","wajik","9a40ff")
