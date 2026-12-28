"""Mesin gerak: rangka + klip (diam, jalan, lari, serang, ...) dihitung numerik. Hadap -Y, kiri makhluk = +X, atas +Z, satuan = tinggi/panjang makhluk apa adanya.
Setiap klip = fungsi(t 0..1) -> Pose. Putaran memakai sumbu dunia pose istirahat: rx(+)=menunduk/condong maju, kaki tergantung rx(+)=ayun ke belakang; rz(+)=menoleh ke kirinya; ry(+)=miring ke +X turun."""
import numpy as np
FPS=24
def rot(ax,d):
    a=np.radians(d); c,s=np.cos(a),np.sin(a); x,y,z=ax; C=1-c
    return np.array([[c+x*x*C,x*y*C-z*s,x*z*C+y*s],[y*x*C+z*s,c+y*y*C,y*z*C-x*s],[z*x*C-y*s,z*y*C+x*s,c+z*z*C]])
def rx(d): return rot((1,0,0),d)
def ry(d): return rot((0,1,0),d)
def rz(d): return rot((0,0,1),d)
def E(x=0,y=0,z=0): return rz(z)@ry(y)@rx(x)
def sat(v): return v/(np.linalg.norm(v)+1e-12)
def hal(a,b,t):
    k=np.clip((t-a)/(b-a),0,1); return k*k*(3-2*k)
def kunci(t,*pt):
    """interpolasi halus titik (waktu, nilai)"""
    if t<=pt[0][0]: return np.asarray(pt[0][1],float)
    for (a,va),(b,vb) in zip(pt[:-1],pt[1:]):
        if t<=b: k=hal(a,b,t); return np.asarray(va,float)*(1-k)+np.asarray(vb,float)*k
    return np.asarray(pt[-1][1],float)
sn=lambda t,f=0.0: np.sin(2*np.pi*(t+f))
class Rangka:
    def __init__(s): s.nama=[]; s.induk={}; s.h={}; s.t={}
    def tambah(s,n,induk,h,t): s.nama.append(n); s.induk[n]=induk; s.h[n]=np.array(h,float); s.t[n]=np.array(t,float); return n
class Pose:
    def __init__(s,r): s.r=r; s.R={}; s.T={}; s.dunia={}
    def p(s,n,x=0,y=0,z=0):
        if n in s.r.induk: s.R[n]=E(x,y,z)@s.R.get(n,np.eye(3))
        return s
    def geser(s,n,v): s.T[n]=s.T.get(n,np.zeros(3))+np.asarray(v,float); return s
    def D(s,n):
        if n in s.dunia: return s.dunia[n]
        i=s.r.induk[n]; P=s.D(i) if i else np.eye(4); h=s.r.h[n]; L=np.eye(4); R=s.R.get(n,np.eye(3)); L[:3,:3]=R; L[:3,3]=h-R@h+s.T.get(n,0)
        s.dunia[n]=P@L; return s.dunia[n]
    def titik(s,n,v): D=s.D(n); return D[:3,:3]@np.asarray(v,float)+D[:3,3]
    def ik(s,a,b,sasaran,lutut,ujung=None):
        """a,b dua ruas; sasaran ujung b; lutut = arah tekuk (dunia)"""
        r=s.r; H0,K0=r.h[a],r.h[b]; A0=r.t[b] if ujung is None else ujung; pa=r.induk[a]; H=s.titik(pa,H0+0) if pa else H0
        l1=np.linalg.norm(K0-H0); l2=np.linalg.norm(A0-K0); d=np.asarray(sasaran,float)-H; L=np.clip(np.linalg.norm(d),abs(l1-l2)*1.02+1e-6,(l1+l2)*0.9995); u=sat(d)
        q=np.asarray(lutut,float); q=q-u*(q@u); q=sat(q); c=(l1*l1+L*L-l2*l2)/(2*l1*L); K=H+u*l1*c+q*l1*np.sqrt(max(0,1-c*c)); A=H+u*L
        q0=np.asarray(lutut,float)
        def bingkai(e,pl): e=sat(e); x=sat(np.cross(e,pl)); return np.stack([e,np.cross(x,e),x],1)
        for n,p0,p1,q0_,q1 in ((a,H0,K0,H,K),(b,K0,A0,K,A)):
            R=bingkai(q1-q0_,q0)@bingkai(p1-p0,q0).T; M=np.eye(4); M[:3,:3]=R; M[:3,3]=q0_-R@p0; s.dunia[n]=M
        return A
    def arah(s,n,R,di=None):
        """pasang putaran dunia R pada tulang n, pangkal mengikuti induk"""
        p=s.titik(s.r.induk[n],s.r.h[n]) if di is None else di; M=np.eye(4); M[:3,:3]=R; M[:3,3]=p-R@s.r.h[n]; s.dunia[n]=M
def gait(t,fase,tumpu,langkah,angkat):
    """-> (maju, naik, k_ayun) ujung kaki; maju positif = ke depan"""
    u=(t+fase)%1.0
    if u<tumpu: return langkah*(0.5-u/tumpu),0.0,0.0
    k=(u-tumpu)/(1-tumpu); e=k*k*(3-2*k); return langkah*(e-0.5),angkat*np.sin(np.pi*k)**0.8*(1.15-0.3*k),np.sin(np.pi*k)

# ---------------------------------------------------------------- dua kaki
class Biped:
    """titik: panggul, dada, leher, kepala, puncak, bahu, siku, tangan, jari, paha, lutut, mata_kaki, ujung_kaki (kiri: x>0; kanan dicermin kecuali diberi _r)"""
    def __init__(s,L,gaya={}):
        s.L=L; s.g=dict(bungkuk=0,lebar=0,berat=0.5,langkah=0.62,cakar=False); s.g.update(gaya); r=s.r=Rangka(); g=lambda k:np.array(L[k],float)
        def kn(k): return np.array(L[k+"_r"],float) if k+"_r" in L else g(k)*[-1,1,1]
        p,d,l,k,u=g("panggul"),g("dada"),g("leher"),g("kepala"),g("puncak"); m=(p*0.55+d*0.45)
        r.tambah("akar",None,(0,0,0),(0,0,.1)); r.tambah("panggul","akar",p,m); r.tambah("perut","panggul",m,d); r.tambah("dada","perut",d,l); r.tambah("leher","dada",l,k); r.tambah("kepala","leher",k,u)
        if "rahang" in L: r.tambah("rahang","kepala",g("rahang"),g("dagu"))
        for a,f in (("l",g),("r",kn)):
            b=f("bahu"); r.tambah("bahu."+a,"dada",d*0.3+l*0.7+(b-l)*[.25,0,0],b); r.tambah("lengan."+a,"bahu."+a,b,f("siku")); r.tambah("hasta."+a,"lengan."+a,f("siku"),f("tangan")); bk=f("tangan")*.45+f("jari")*.55; r.tambah("tangan."+a,"hasta."+a,f("tangan"),bk); r.tambah("jemari."+a,"tangan."+a,bk,f("jari"))
            r.tambah("paha."+a,"panggul",f("paha"),f("lutut")); r.tambah("betis."+a,"paha."+a,f("lutut"),f("mata_kaki")); r.tambah("kaki."+a,"betis."+a,f("mata_kaki"),f("ujung_kaki"))
        s.H=u[2]; s.kaki=np.linalg.norm(g("paha")-g("lutut"))+np.linalg.norm(g("lutut")-g("mata_kaki"))
    def kakikan(s,q,tl=(0,0,0),tr=(0,0,0),pl=0,pr=0,yl=8,yr=-8,rap=1.0):
        for a,o,pp,yw in (("l",tl,pl,yl),("r",tr,pr,yr)):
            A=s.r.t["betis."+a].copy(); A[0]*=rap; T=A+np.asarray(o,float); q.ik("paha."+a,"betis."+a,T,(0.18 if a=="l" else -0.18,-1,0.05)); q.arah("kaki."+a,E(pp,0,0),di=q.titik("betis."+a,s.r.t["betis."+a]))
    def lengan(s,q,a,turun=0,maju=0,siku=0,putar=0,tangan=0):
        """turun: lengan dari pose A ke sisi badan (derajat); maju: ayun ke depan; siku: tekuk"""
        k=1 if a=="l" else -1; q.p("lengan."+a,0,k*turun,0); q.p("lengan."+a,-maju,0,0); 
        R=q.R["lengan."+a]; # tekuk siku mengelilingi sumbu melintang lengan bawah
        d=sat(s.r.t["lengan."+a]-s.r.h["lengan."+a]); ax=sat(np.cross(d,[0,-1,0.25])); q.R["hasta."+a]=rot(ax,siku); q.R["lengan."+a]=R@rot(d,k*putar)
        if tangan: q.R["tangan."+a]=rot(ax,tangan)
        gg=s.g.get("genggam_"+a,14); q.R["jemari."+a]=rot(sat(np.cross(d,[0,-.35,1.0])*(1 if s.g.get("telapak",1)>0 else -1)),gg)
    def dasar(s,t=0,napas=1.0):
        q=Pose(s.r); b=s.g["bungkuk"]; n=sn(t)*napas
        q.geser("panggul",(0,0,-0.035*s.kaki-0.006*s.H*(n+1)*0.5)); q.p("perut",b*0.5+n*0.8); q.p("dada",b*0.5-n*1.4); q.p("leher",-b*0.4+n*0.5); q.p("kepala",-b*0.6+n*0.6); q.p("bahu.l",0,-n*1.2,0); q.p("bahu.r",0,n*1.2,0); return q
    def klip(s):
        g=s.g; H=s.H; Lk=s.kaki; T=g.get("turun",28); berat=g["berat"]
        def diam(t):
            q=s.dasar(t); q.geser("panggul",(0.012*H*sn(t,.25),0,0)); q.p("kepala",0,0,7*sn(t,.1)+3*sn(2*t)); 
            s.lengan(q,"l",T+1.5*sn(t),4+2*sn(t,.2),24+2*sn(t)); s.lengan(q,"r",T+1.5*sn(t),6+2*sn(t,.3),30+2*sn(t,.1)); s.kakikan(q); return q
        def jalan(t,lari=False):
            q=s.dasar(t*2,0.4); S=Lk*(g["langkah"]*(1.75 if lari else 1.0)); du=0.36 if lari else 0.62; an=Lk*(0.30 if lari else 0.13); mi=14 if lari else 3+4*berat
            fl,zl,kl=gait(t,0,du,S,an); fr,zr,kr=gait(t,.5,du,S,an)
            q.geser("panggul",(0.02*H*(1+berat)*sn(t,.25+(-du/2))*(0.4 if lari else 1),0,(-0.05 if lari else -0.03)*Lk+0.028*Lk*(1.6 if lari else 1)*np.cos(4*np.pi*(t-du/2+ (.5 if lari else 0)))))
            q.p("akar",0,0,0); q.p("panggul",mi*0.35,0,9*sn(t,.25)*(1.3 if lari else 1)); q.p("perut",mi*0.4,0,-6*sn(t,.25)); q.p("dada",mi*0.25,0,-10*sn(t,.25)); q.p("leher",-mi*0.4); q.p("kepala",-mi*0.5,0,7*sn(t,.25)); q.p("panggul",0,(3+3*berat)*sn(t,.0),0)
            aw=34 if lari else 18+6*berat
            s.lengan(q,"l",T,-aw*sn(t,.25)+4,(70 if lari else 26)-10*sn(t,.25)); s.lengan(q,"r",T,aw*sn(t,.25)+4,(70 if lari else 26)+10*sn(t,.25))
            def pit(f,k,z): u=f/(S*0.5); return 26*k*(1.4 if lari else 1)-(10*max(0,u) if z<=0 else -8*0) 
            s.kakikan(q,(0,-fl,zl+0.03*Lk*kl),(0,-fr,zr+0.03*Lk*kr),pit(fl,kl,zl),pit(fr,kr,zr),rap=0.8); return q
        def serang(t):  # tebas dari atas tangan kanan, langkah maju
            q=s.dasar(0,0); a=kunci(t,(0,0),(.32,1),(.5,-1),(.68,-1.0),(1,0)); up=max(a,0); dn=max(-a,0); m=kunci(t,(0,0),(.3,-.10),(.5,.34),(.7,.34),(1,0))*Lk
            q.geser("panggul",(0,-m,-0.10*Lk*dn-0.02*Lk*up)); q.p("panggul",-6*up+12*dn,0,-14*up+16*dn); q.p("perut",-8*up+16*dn,0,-14*up+18*dn); q.p("dada",-8*up+12*dn,0,-16*up+20*dn); q.p("kepala",6*up-22*dn,0,26*up-30*dn)
            s.lengan(q,"r",T-60*up-10*dn,20+135*up+52*dn-8,60*up+18*dn+24); s.lengan(q,"l",T-20*up,30*up-38*dn,40+20*up)
            la=kunci(t,(0,0),(.25,0),(.45,1),(.75,1),(1,0)); s.kakikan(q,(0,-0.55*Lk*la,0.12*Lk*np.sin(np.pi*hal(.25,.45,t))+0.10*Lk*np.sin(np.pi*hal(.75,1,t))),(0,0.04*Lk*la,0),0,18*dn); s.rahang(q,18*dn+6*up); return q
        def serang2(t): # hantaman dua tangan / terjang
            q=s.dasar(0,0); a=kunci(t,(0,0),(.4,1),(.56,-1),(.74,-1),(1,0)); up=max(a,0); dn=max(-a,0); m=kunci(t,(0,0),(.4,-.08),(.56,.30),(.74,.28),(1,0))*Lk
            q.geser("panggul",(0,-m,-0.20*Lk*dn+0.0*up)); q.p("panggul",-8*up+20*dn); q.p("perut",-12*up+22*dn); q.p("dada",-12*up+18*dn); q.p("kepala",10*up-38*dn)
            for a_ in "lr": s.lengan(q,a_,T-34*up+4*dn,20+140*up+48*dn,50*up+22,0)
            la=kunci(t,(0,0),(.35,0),(.52,1),(.78,1),(1,0)); s.kakikan(q,(0.03*Lk,-0.42*Lk*la,0.14*Lk*np.sin(np.pi*hal(.35,.52,t))+0.08*Lk*np.sin(np.pi*hal(.78,1,t))),(-0.03*Lk,0,0),0,14*dn); s.rahang(q,26*dn+10*up); return q
        def kena(t):
            q=s.dasar(0,0); k=kunci(t,(0,0),(.22,1),(.5,.55),(1,0)); q.geser("panggul",(0,0.10*Lk*k,-0.06*Lk*k)); q.p("panggul",-6*k,0,10*k); q.p("perut",-14*k,0,8*k); q.p("dada",-10*k,0,10*k); q.p("leher",10*k); q.p("kepala",16*k,8*k,-14*k)
            s.lengan(q,"l",T-26*k,24*k,24+26*k); s.lengan(q,"r",T-18*k,16*k,30+36*k); s.kakikan(q,(0,0,0),(0,0.16*Lk*k,0),0,14*k); s.rahang(q,20*k); return q
        def mati(t): # lutut lemas lalu rebah ke belakang-samping
            q=s.dasar(0,0); a=hal(0,.38,t); b=hal(.30,.80,t)+0.03*np.sin(np.pi*np.clip((t-.8)/.12,0,1)); c=hal(.0,.2,t)*(1-hal(.3,.6,t))
            hz=s.r.h["panggul"][2]; q.p("akar",0,0,0); tb=0.13*H if "tebal" not in g else g["tebal"]*H
            q.geser("panggul",(0,0.10*Lk*a+0.55*Lk*b,-(0.30*Lk*a)*(1-b)-(hz-tb)*b)); q.p("panggul",-84*b-6*a,0,16*b); q.p("perut",-10*c+4*b); q.p("dada",-8*c+3*b,0,6*b); q.p("leher",14*c-8*b); q.p("kepala",18*c-2*b,0,-28*b)
            s.lengan(q,"l",T-58*b,30*c+10*b,24+20*c); s.lengan(q,"r",T-40*b,40*c+6*b,30+26*c)
            for a_,k_ in (("l",1),("r",-1)):
                A=s.r.t["betis."+a_]; tuj=A+np.array([0,0,0.0]); P=q.titik("panggul",s.r.h["paha."+a_]); leg=0.985*s.kaki; rb=np.array([P[0]+k_*0.10*Lk,P[1]-leg*(0.93 if a_=="l" else 0.80),0.07*H]); tt=tuj*(1-b)+rb*b; 
                q.ik("paha."+a_,"betis."+a_,tt,(k_*0.5,-1*(1-b)-0.15,0.02+b)); q.arah("kaki."+a_,E(-58*b,0,k_*(8+20*b)),di=q.titik("betis."+a_,A))
            s.rahang(q,16*c+8*b); return q
        def raung(t):
            q=s.dasar(0,0); k=kunci(t,(0,0),(.22,-.6),(.42,1),(.78,1),(1,0)); u=max(k,0); d=max(-k,0); g_=u*sn(t*9)*1.0
            q.geser("panggul",(0,0,-0.10*Lk*d-0.05*Lk*u)); q.p("perut",16*d-10*u+g_); q.p("dada",14*d-16*u-g_); q.p("leher",8*d-10*u); q.p("kepala",10*d-16*u+g_,0,2*g_)
            for a_ in "lr": s.lengan(q,a_,T-10*d-38*u,10*d-18*u+g_,30+34*u)
            s.kakikan(q,(0.05*Lk*(u+d),0,0),(-0.05*Lk*(u+d),0,0)); s.rahang(q,30*u); return q
        w=1+0.45*berat
        return {"idle":(diam,3.2*w,True),"walk":(jalan,1.0*w,True),"run":(lambda t:jalan(t,True),0.62*(1+0.3*berat),True),"attack":(serang,0.85*(1+.25*berat),False),"attack2":(serang2,1.05*(1+.25*berat),False),"hurt":(kena,0.5,False),"die":(mati,1.35*(1+.2*berat),False),"roar":(raung,2.0,False)}
    def rahang(s,q,d): q.p("rahang",d) if "rahang" in s.r.induk else None
    def laju(s): return {"walk":s.kaki*s.g["langkah"]/0.62/(1.0*(1+.45*s.g["berat"])),"run":s.kaki*s.g["langkah"]*1.75/0.36/(0.62*(1+.3*s.g["berat"]))}
