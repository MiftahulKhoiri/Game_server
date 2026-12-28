"""Gerak kaki empat (serigala, beruang, naga bersayap, ...), kelelawar, serangga, ular, unggas. Lihat gerak.py untuk aturan sumbu."""
from gerak import *
class Kaki4:
    """L: panggul, dada, leher, kepala, moncong, [rahang,dagu], ekor=[titik...], leher2=[titik tengah...],
    dp_bahu, dp_siku, dp_pergelangan, dp_ujung ; bl_paha, bl_lutut, bl_tumit, bl_ujung  (kiri x>0; kanan: *_r atau dicermin)
    sayap=[bahu, siku, pergelangan, [jari1 ujung], [jari2 ujung] ...]"""
    def __init__(s,L,gaya={}):
        s.L=L; s.g=dict(berat=0.3,langkah=0.75,naga=False,panjang=1.0); s.g.update(gaya); r=s.r=Rangka(); g=lambda k:np.array(L[k],float)
        def kn(k): return np.array(L[k+"_r"],float) if k+"_r" in L else g(k)*[-1,1,1]
        P,D=g("panggul"),g("dada"); a,b=P*.66+D*.34,P*.33+D*.67; lh=[g("leher")]+[np.array(q,float) for q in L.get("leher2",[])]+[g("kepala")]
        r.tambah("akar",None,(0,0,0),(0,0,.1)); r.tambah("perut","akar",(a+b)/2,a); r.tambah("panggul","perut",a,P); r.tambah("dada","perut",(a+b)/2,D)
        i="dada"; s.leher=[]
        for k in range(len(lh)-1): i=r.tambah("leher%d"%k,i,lh[k],lh[k+1]); s.leher.append(i)
        r.tambah("kepala",i,g("kepala"),g("moncong"))
        if "rahang" in L: r.tambah("rahang","kepala",g("rahang"),g("dagu"))
        i="panggul"; s.ekor=[]; e=[P]+[np.array(q,float) for q in L["ekor"]]
        for k in range(1,len(e)-1): i=r.tambah("ekor%d"%k,i,e[k],e[k+1]); s.ekor.append(i)
        for c,f in (("l",g),("r",kn)):
            r.tambah("dpa."+c,"dada",f("dp_bahu"),f("dp_siku")); r.tambah("dpb."+c,"dpa."+c,f("dp_siku"),f("dp_pergelangan")); r.tambah("dpc."+c,"dpb."+c,f("dp_pergelangan"),f("dp_ujung"))
            r.tambah("bla."+c,"panggul",f("bl_paha"),f("bl_lutut")); r.tambah("blb."+c,"bla."+c,f("bl_lutut"),f("bl_tumit")); r.tambah("blc."+c,"blb."+c,f("bl_tumit"),f("bl_ujung"))
        s.jari=0
        if "sayap" in L:
            for c,m in (("l",1),("r",-1)):
                W=L["sayap"] if c=="l" or "sayap_r" not in L else L["sayap_r"]; k=[1,1,1] if c=="l" or "sayap_r" in L else [-1,1,1]; q=lambda v:np.array(v,float)*k
                r.tambah("sya."+c,"dada",q(W[0]),q(W[1])); r.tambah("syb."+c,"sya."+c,q(W[1]),q(W[2])); s.jari=len(W[3])
                for j,u in enumerate(W[3]): r.tambah("syj%d.%s"%(j,c),"syb."+c,q(W[2]),q(u))
        s.tinggi=P[2]; s.pj=abs(P[1]-D[1]); s.kd=np.linalg.norm(g("dp_bahu")-g("dp_pergelangan")); s.S=s.tinggi*s.g["langkah"]
    def kakikan(s,q,o={},pit={},turun=0):
        """o: nama dl,dr,bl,br -> geseran ujung kaki; pit: jungkit telapak (+ = tumit/pergelangan naik, ujung menunjuk bawah)"""
        for k in ("dl","dr","bl","br"):
            d,c=k; A,Bb,C=("dpa.","dpb.","dpc.") if d=="d" else ("bla.","blb.","blc."); r=s.r; an0=r.h[C+c]; uj=r.t[C+c]; ps=pit.get(k,0); O=np.asarray(o.get(k,(0,0,0)),float); R=E(ps); an=uj+O+R@(an0-uj)
            q.ik(A+c,Bb+c,an,(0.08 if c=="l" else -0.08,1 if d=="d" and not s.g.get("lutut_depan") else -1,0.1),ujung=an0); q.arah(C+c,R,di=q.titik(Bb+c,an0))
    def ekorkan(s,q,x=0,z=0,f=0,t=0,gel=0,putaran=1):
        n=max(1,len(s.ekor))
        for i,e in enumerate(s.ekor): q.p(e,x/n+gel*0.4*sn(t*putaran,-i/(n+2)-.2)/n*2,0,z/n+gel*sn(t*putaran,-i/(n+1)+f)/n*2.2)
    def leherkan(s,q,x=0,y=0,z=0):
        n=len(s.leher)
        for e in s.leher: q.p(e,x/n,y/n,z/n)
    def sayapkan(s,q,naik=0,lipat=0,maju=0,lentur=0,siku=0):
        """naik: derajat angkat (+); lipat 0..1 menutup; lentur: jari melengkung"""
        if not s.jari: return
        for c,k in (("l",1),("r",-1)):
            q.p("sya."+c,maju*0.3,0,0); q.p("sya."+c,0,-k*(naik*0.75-lipat*26),-k*(-maju+lipat*34)*-1); q.p("syb."+c,0,-k*(naik*0.45+siku)-k*lipat*18,k*lipat*62)
            for j in range(s.jari): u=j/max(1,s.jari-1); q.p("syj%d.%s"%(j,c),0,k*lentur*(0.6+0.6*u),k*lipat*(38*(1-u)+4))
    def rahang(s,q,d): q.p("rahang",d*(.72 if s.g.get("naga") else 1)) if "rahang" in s.r.induk else None
    def dasar(s,t=0,n=1.0):
        q=Pose(s.r); b=sn(t)*n; q.geser("perut",(0,0,-0.025*s.tinggi+0.006*s.tinggi*b)); q.p("dada",-0.8*b); s.leherkan(q,1.6*b); q.p("kepala",-1.0*b); return q
    def klip(s):
        g=s.g; H=s.tinggi; w=1+0.55*g["berat"]; N=g["naga"]; du_l=(1.15 if not N else 1.7)*w; du_r=(0.5 if not N else 0.62)*(1+.35*g["berat"]); LP=g.get("lipat",0.25); s.du=(du_l,du_r)
        def diam(t):
            q=s.dasar(t); q.geser("perut",(0.012*H*sn(t,.3),0,0)); s.leherkan(q,2*sn(t,.15),0,9*sn(t,.05)+4*sn(2*t,.3)); q.p("kepala",3*sn(t,.35),0,6*sn(t,-.02)); s.ekorkan(q,0,0,t=t,gel=13 if N else 9,putaran=1); s.sayapkan(q,5*sn(t,-.1),LP+0.05*sn(t),0,4*sn(t,-.25)); s.rahang(q,(4 if N else 5)+3*sn(2*t)); s.kakikan(q); return q
        def jalan(t):
            q=s.dasar(2*t,.5); S=s.S; du=.64; an=0.20*H; o={};pt={}
            for k,f in (("bl",0),("dl",.25),("br",.5),("dr",.75)):
                m,z,a=gait(t,f,du,S,an); o[k]=(0,-m,z); pt[k]=(34 if k[0]=="d" else 24)*a+ (max(0,-m/S)*22 if z==0 else 0)
            q.geser("perut",(0.012*H*sn(t,.1),0,0.02*H*np.cos(4*np.pi*(t-.07)))); q.p("panggul",0,2.5*sn(t,.0),5*sn(t,.25)); q.p("dada",1.5*sn(2*t),-2.5*sn(t,.25),-5*sn(t,.0)); s.leherkan(q,6+2.5*sn(2*t,.2),0,5*sn(t,.0)); q.p("kepala",-5-2*sn(2*t,.15),0,2*sn(t,.1)); s.ekorkan(q,-4,0,t=t,gel=15 if N else 11); s.sayapkan(q,3*sn(2*t),LP+.12,0,3*sn(2*t,.2)); s.rahang(q,5); s.kakikan(q,o,pt); return q
        def lari(t):
            q=s.dasar(0,0); S=s.S*(1.75 if not N else 1.5); du=.34; an=0.34*H; o={};pt={}; b=1.0/(1+0.6*g["berat"])
            for k,f in (("bl",0),("br",.12),("dl",.46),("dr",.58)):
                m,z,a=gait(t,f,du,S,an); o[k]=(0,-m,z); pt[k]=(48 if k[0]=="d" else 36)*a+(max(0,-m/S)*34 if z==0 else 0)
            fl=np.cos(2*np.pi*(t-.08)) # + = tubuh melingkar (kaki belakang maju)
            q.geser("perut",(0,0,0.05*H*np.cos(2*np.pi*(t-.32))*1.0+0.02*H)); q.p("perut",7*b*sn(t,.18)); q.p("panggul",-13*b*fl); q.p("dada",9*b*fl); s.leherkan(q,16-9*b*fl-5*b*sn(t,.18)); q.p("kepala",-12-3*b*fl); s.ekorkan(q,-22+8*fl,0,t=t,gel=8); s.sayapkan(q,10*fl,LP+.35,0,6*fl); s.rahang(q,10); s.kakikan(q,o,pt); return q
        def gigit(t): # rendah lalu menerkam
            q=s.dasar(0,0); a=kunci(t,(0,0),(.30,1),(.48,-1),(.62,-.95),(1,0)); u=max(a,0); d=max(-a,0); kj=kunci(t,(0,0),(.30,.8),(.44,1.1),(.52,0),(.62,.1),(1,0)); hl=np.sin(np.pi*hal(.30,.54,t)); M=s.pj*0.55
            q.geser("perut",(0,0.16*M*u-0.62*M*d,-0.17*H*u-0.03*H*d+0.10*H*hl)); q.p("perut",-3*u-13*hl+4*d); q.p("dada",10*u+4*d); s.leherkan(q,(-30 if N else -16)*u+(34 if N else 14)*d,0,0); q.p("kepala",(24 if N else 8)*u-(16 if N else 6)*d,0,10*np.sin(np.pi*2*hal(.5,.78,t))); s.ekorkan(q,-10*u-18*d,0,t=t,gel=14); s.sayapkan(q,34*u-12*d,LP*(1-u)+.1*d,10*d,-8*u+10*d); s.rahang(q,(34 if N else 38)*kj)
            m=0.42*M*d; o={"dl":(0,-m,0.30*H*hl),"dr":(0,-m*1.25,0.38*H*hl),"bl":(0,-0.20*M*d,0),"br":(0,-0.30*M*d,0.08*H*hl)}; s.kakikan(q,o,{"dl":30*hl,"dr":34*hl,"bl":18*hl,"br":18*hl}); return q
        def cakar(t): # bangkit lalu mencakar / menghentak
            q=s.dasar(0,0); a=kunci(t,(0,0),(.34,1),(.52,-.6),(.66,-.5),(1,0)); u=max(a,0); d=max(-a,0); T=(22 if N else 30)*(1.0-0.2*g["berat"])
            # poros di pinggul belakang
            q.geser("perut",(0,0.10*s.pj*u-0.22*s.pj*d,(0.48*s.pj*np.sin(np.radians(T)))*u-0.06*H*d)); q.p("perut",-T*u+5*d); q.p("panggul",0.35*T*u); q.p("dada",-4*u+5*d); s.leherkan(q,10*u+10*d,0,-8*u+8*d); q.p("kepala",10*u-4*d,0,-10*u+14*d); s.ekorkan(q,14*u,0,t=t,gel=16); s.sayapkan(q,30*u-22*d,LP*(1-u),0,-10*u+12*d); s.rahang(q,30*u+16*d)
            sw=hal(.34,.52,t)*(1-hal(.66,1,t)); o={"dl":(0.10*H*u,-0.30*H*u-.12*H*d,(0.62*H)*u),"dr":(-0.06*H*u,-0.52*H*u-0.34*H*sw,(1.0*H)*u),"bl":(0,0,0),"br":(0,0.10*H*u,0)}; s.kakikan(q,o,{"dl":46*u,"dr":-20*u+26*u*(1-sw)}); return q
        def sembur(t): # tarik napas lalu menyembur api
            q=s.dasar(0,0); u=kunci(t,(0,0),(.30,1),(.42,0),(1,0)); d=kunci(t,(0,0),(.30,0),(.42,1),(.80,1),(1,0)); g_=d*sn(t*14)
            q.geser("perut",(0,0.14*s.pj*u-0.10*s.pj*d,0.02*H*u-0.05*H*d)); q.p("dada",-9*u+7*d); s.leherkan(q,-34*u+30*d+g_*.6,0,9*d*sn(t*2.2,.1)); q.p("kepala",26*u-16*d+g_,0,8*d*sn(t*2.2)); s.ekorkan(q,-8*u-12*d,0,t=t,gel=16); s.sayapkan(q,30*u+20*d,LP*(1-u-d*.8),6*d,-10*u+3*g_); s.rahang(q,10*u+36*d); s.kakikan(q); return q
        def kena(t):
            q=s.dasar(0,0); k=kunci(t,(0,0),(.22,1),(.5,.5),(1,0)); q.geser("perut",(0,0.12*s.pj*k,-0.10*H*k)); q.p("perut",-5*k,4*k,0); q.p("dada",-5*k,0,-9*k); s.leherkan(q,-14*k,0,-22*k); q.p("kepala",10*k,12*k,-14*k); s.ekorkan(q,12*k,16*k); s.sayapkan(q,16*k,LP+.2*k,0,8*k); s.rahang(q,22*k); s.kakikan(q); return q
        def mati(t):
            q=s.dasar(0,0); a=hal(0,.40,t); b=hal(.28,.74,t); m=0.02*np.sin(np.pi*np.clip((t-.74)/.14,0,1)); lb=g.get("tebal",0.30)*H; h0=s.r.h["perut"][2]; R=(82 if not N else 24)*b
            q.geser("perut",(0.10*H*b,0,-(0.45*H*a)*(1-b)-(h0-lb*(1 if not N else 1.12))*b+m*H)); q.p("perut",4*a*(1-b),-R if False else R,0); s.leherkan(q,20*a*(1-b)+(34 if N else 8)*b,0,-22*b); q.p("kepala",10*a*(1-b)-(18 if N else 4)*b,-10*b,-14*b); s.ekorkan(q,(0 if N else 6)*b,(14 if N else 26)*b); [q.p(n_,(40 if i_==0 else -11)*b) for i_,n_ in enumerate(s.ekor)] if N else None; s.sayapkan(q,-30*b,LP+.25*b,0,16*b); s.rahang(q,14*b)
            if N:
                o={"dl":(0.42*H*b,-0.42*H*b,0.02*H*b),"dr":(-0.40*H*b,-0.30*H*b,0.02*H*b),"bl":(0.44*H*b,0.10*H*b,0.02*H*b),"br":(-0.42*H*b,0.12*H*b,.02*H*b)}; s.kakikan(q,o,{k:-20*b for k in o})
            else:
                # kaki rebah ke samping mengikuti badan
                if b<0.02: s.kakikan(q)
                else:
                    q2=Pose(s.r); q2.geser("perut",(0,0,-0.3*H*a)); s.kakikan(q2)
                    for c in "lr":
                        for n_,x in (("dpa.",-16),("dpb.",34),("dpc.",30),("bla.",20),("blb.",-30),("blc.",24)): q.p(n_+c,x*(.8 if c=="l" else 1.1)*b)
            return q
        def raung(t):
            q=s.dasar(0,0); k=kunci(t,(0,0),(.20,-.7),(.40,1),(.80,1),(1,0)); u=max(k,0); d=max(-k,0); g_=u*sn(t*16)
            q.geser("perut",(0,0.05*s.pj*u-0.03*s.pj*d,0.03*H*u-0.10*H*d)); q.p("dada",-12*u+8*d); s.leherkan(q,(-26 if N else -20)*u+18*d+g_*.5); q.p("kepala",(6 if N else -8)*u+6*d+g_); s.ekorkan(q,-16*u,0,t=t,gel=20); s.sayapkan(q,46*u-10*d,LP*(1-1.25*u)+.25*d,-6*u,-6*u+2.5*g_); s.rahang(q,38*u); s.kakikan(q); return q
        def terbang(t):
            q=s.dasar(0,0); f=sn(t); q.geser("perut",(0,0,0.55*H-0.10*H*sn(t,-.22))); q.p("perut",-16); s.leherkan(q,16+3*f); q.p("kepala",4); s.ekorkan(q,-14,0,t=t,gel=10); s.sayapkan(q,38*f+4,0.06+0.20*max(0,sn(t,.25)) ,0,-22*sn(t,.22)); 
            for c in "lr": q.p("dpa."+c,34);q.p("dpb."+c,-46);q.p("dpc."+c,40);q.p("bla."+c,30);q.p("blb."+c,20);q.p("blc."+c,30)
            s.rahang(q,6); return q
        K={"idle":(diam,3.4*w,True),"walk":(jalan,du_l,True),"run":(lari,du_r,True),"attack":(gigit,0.9*w,False),"attack2":(cakar,1.15*w,False),"hurt":(kena,.5,False),"die":(mati,1.3*w,False),"roar":(raung,2.2,False)}
        if N: K["breath"]=(sembur,2.4,False); K["fly"]=(terbang,1.15,True)
        return K
    def laju(s): return {"walk":s.S/.64/s.du[0],"run":s.S*(1.75 if not s.g["naga"] else 1.5)/.34/s.du[1]}

class Kelelawar:
    """L: badan(dada), panggul, kepala, moncong, [rahang,dagu], sayap=[bahu,siku,pergelangan,[jari...]], kaki, cakar"""
    def __init__(s,L,gaya={}):
        s.L=L; r=s.r=Rangka(); g=lambda k:np.array(L[k],float); s.H=g("kepala")[2]; s.jari=len(L["sayap"][3]); s.n=np.linalg.norm(g("panggul")-g("kepala"))
        r.tambah("akar",None,(0,0,0),(0,0,.1)); r.tambah("badan","akar",g("panggul"),g("badan")); r.tambah("kepala","badan",g("kepala"),g("moncong"))
        if "rahang" in L: r.tambah("rahang","kepala",g("rahang"),g("dagu"))
        for c,k in (("l",1),("r",-1)):
            W=L["sayap"] if c=="l" or "sayap_r" not in L else L["sayap_r"]; m=[1,1,1] if c=="l" or "sayap_r" in L else [-1,1,1]; q=lambda v:np.array(v,float)*m
            r.tambah("sya."+c,"badan",q(W[0]),q(W[1])); r.tambah("syb."+c,"sya."+c,q(W[1]),q(W[2]))
            for j,u in enumerate(W[3]): r.tambah("syj%d.%s"%(j,c),"syb."+c,q(W[2]),q(u))
            r.tambah("kaki."+c,"badan",g("kaki")*[k,1,1],g("cakar")*[k,1,1])
    def klip(s):
        n=s.n
        def P(t,f=1,amp=1,cond=0,rah=0,z=0,y=0,px=0):
            q=Pose(s.r); v=sn(t*f); q.geser("badan",(0,-y*n,(z-0.10*amp*sn(t*f,-.2))*n)); q.p("badan",18+cond+4*sn(t*f,.1)); q.p("kepala",-14-cond*.6); q.p("rahang",6+rah)
            for c,k in (("l",1),("r",-1)):
                q.p("sya."+c,8*sn(t*f,.25)*amp,-k*(34*v*amp+6),k*10*sn(t*f,.25)*amp); q.p("syb."+c,0,-k*(22*sn(t*f,-.10)*amp),0)
                for j in range(s.jari): q.p("syj%d.%s"%(j,c),0,-k*(20*sn(t*f,-.2)*amp)*(0.7+.2*j),0)
                q.p("kaki."+c,16+6*sn(t*f,.3)+px)
            return q
        def mati(t):
            a=hal(0,.15,t); b=hal(.1,.62,t); q=P(t,2,1-b,rah=20*a); hz=s.r.h["badan"][2]; q.geser("badan",(0,0,-(hz-0.16*n)*b*b)); (q.p("badan",-96*b,0,24*b) if "angkat" not in s.L else (q.p("badan",6*b,16*b,14*b),q.geser("badan",(0,0,(hz-.16*n-.25)*b*b)),[q.p("kaki."+c,40*b) for c in "lr"]))
            for c,k in (("l",1),("r",-1)): q.p("sya."+c,0,k*(4 if "angkat" not in s.L else 46)*b,k*-22*b); q.p("syb."+c,0,0,k*48*b)
            return q
        return {"idle":(lambda t:P(t,2,.8),1.0,True),"walk":(lambda t:P(t,2,1,8),.8,True),"run":(lambda t:P(t,2,1.15,20),.62,True),
          "attack":(lambda t:P(t,2,1,cond=kunci(t,(0,0),(.3,-26),(.5,34),(1,0)),rah=kunci(t,(0,0),(.35,34),(.52,4),(1,0)),y=kunci(t,(0,0),(.3,-.35),(.5,1.3),(1,0)),z=kunci(t,(0,0),(.3,.5),(.5,-.5),(1,0)),px=-50*float(kunci(t,(0,0),(.4,1),(.7,1),(1,0)))),.8,False),
          "hurt":(lambda t:P(t,1,.6,cond=-34*float(kunci(t,(0,0),(.25,1),(1,0))),rah=24,y=-.4*float(kunci(t,(0,0),(.25,1),(1,0)))),.45,False),"die":(mati,1.1,False),
          "roar":(lambda t:P(t,3,1,cond=-20*np.sin(np.pi*t),rah=30*np.sin(np.pi*t)),1.4,False)}
    def laju(s): return {"walk":1.6,"run":3.0}

class Serangga:
    """L: badan, kepala, moncong, perut, ekor(ujung abdomen), kaki=[[pangkal,lutut,ujung] depan, tengah, belakang], sayap opsional [pangkal,ujung]"""
    def __init__(s,L,gaya={}):
        s.L=L; r=s.r=Rangka(); g=lambda k:np.array(L[k],float); r.tambah("akar",None,(0,0,0),(0,0,.1)); r.tambah("badan","akar",g("perut"),g("badan")); r.tambah("kepala","badan",g("kepala"),g("moncong")); r.tambah("abdomen","badan",g("perut"),g("ekor")); s.H=g("badan")[2]
        for i,K in enumerate(L["kaki"]):
            for c,m in (("l",1),("r",-1)):
                q=[np.array(v,float)*[m,1,1] for v in (K if c=="l" or "kaki_r" not in L else [np.array(v)*[-1,1,1] for v in L["kaki_r"][i]])]; r.tambah("k%da.%s"%(i,c),"badan",q[0],q[1]); r.tambah("k%db.%s"%(i,c),"k%da.%s"%(i,c),q[1],q[2])
    def klip(s):
        H=s.H
        def P(t,z=0,y=0,cond=0,kep=0,amp=0,lompat=0,ab=0):
            q=Pose(s.r); q.geser("badan",(0,-y*H,z*H)); q.p("badan",cond); q.p("kepala",kep,0,4*sn(t,.1)); q.p("abdomen",ab+3*sn(t*2))
            for i in range(len(s.L["kaki"])):
                for c,k in (("l",1),("r",-1)):
                    A="k%da.%s"%(i,c); Bn="k%db.%s"%(i,c); m,zz,a=gait(t,(0 if (i+(c=="r"))%2 else .5),.55,amp*H,.28*H*(amp>0)); tj=np.array([s.r.t[Bn][0],s.r.t[Bn][1]-m,.006+zz]); kn=s.r.t[A]-(s.r.h[A]+s.r.t[Bn])/2
                    if lompat>0:
                        tj=tj*(1-lompat)+lompat*(s.r.t[Bn]+np.array([0,-y*H+(0.8*H if i==2 else -.1*H),z*H*0.92+0.1*H]))
                    q.ik(A,Bn,tj,sat(kn+np.array([0,0,1e-3])))
            return q
        def loncat(t,j=1.4,h=1.3): # satu lompatan (di tempat; perpindahan oleh permainan)
            d=kunci(t,(0,0),(.22,1),(.34,0),(.82,0),(.9,.7),(1,0)); u=np.sin(np.pi*np.clip((t-.28)/.56,0,1)); return P(0,z=-.32*d+h*u,cond=-16*np.clip(u*2,0,1)*(1 if t<.55 else -.5)-4*d,lompat=float(np.clip(u*3,0,1)))
        def mati(t):
            b=hal(.1,.6,t); q=Pose(s.r); q.geser("badan",(0,0,(-s.r.h["badan"][2]+.34*H)*b+.5*H*np.sin(np.pi*b)*(1-b*.4))); q.p("badan",0,172*b,0)
            for i in range(len(s.L["kaki"])):
                for c,k in (("l",1),("r",-1)): q.p("k%da.%s"%(i,c),0,k*20*b,0); q.p("k%db.%s"%(i,c),0,k*70*b,0)
            return q
        return {"idle":(lambda t:P(t,z=.03*sn(t),kep=5*sn(t*2)),2.2,True),"walk":(lambda t:P(t,z=.03*sn(t*2),amp=.7),.6,True),"run":(loncat,.7,True),
          "attack":(lambda t:P(0,z=kunci(t,(0,0),(.3,-.3),(.5,.7),(.68,.1),(1,0)),y=kunci(t,(0,0),(.3,-.3),(.52,1.3),(.7,1.2),(1,0)),cond=kunci(t,(0,0),(.3,8),(.45,-24),(.55,14),(1,0)),kep=kunci(t,(0,0),(.4,-24),(.55,26),(1,0)),lompat=float(np.sin(np.pi*hal(.32,.66,t))) ),.8,False),
          "hurt":(lambda t:P(0,z=-.2*np.sin(np.pi*t),y=-.4*np.sin(np.pi*t),cond=-12*np.sin(np.pi*t)),.45,False),"die":(mati,.9,False),"roar":(lambda t:P(t*3,z=.1*np.sin(np.pi*t),cond=-10*np.sin(np.pi*t),kep=14*sn(t*8)),1.0,False)}
    def laju(s): return {"walk":s.H*.7/.55/.6,"run":3.2}

class Ular:
    """L: ruas=[titik dari kepala ke ekor] (lurus sepanjang y), moncong, [rahang,dagu], tebal"""
    def __init__(s,L,gaya={}):
        s.L=L; r=s.r=Rangka(); R=[np.array(q,float) for q in L["ruas"]]; s.R=R; r.tambah("akar",None,(0,0,0),(0,0,.1)); s.b=[]
        for i in range(len(R)-1): s.b.append(r.tambah("ruas%02d"%i,"akar",R[i],R[i+1]))
        r.tambah("kepala","ruas00",R[0],L["moncong"]); s.pj=abs(R[-1][1]-R[0][1]); s.tb=L["tebal"]
        if "rahang" in L: r.tambah("rahang","kepala",L["rahang"],L["dagu"])
    def pasang(s,garis,kep=(0,0,0),rah=0):
        """garis(u 0..1)-> titik pusat badan dunia; badan mengikuti lengkung dengan panjang tetap"""
        q=Pose(s.r); M=400; P=np.array([garis(u) for u in np.linspace(0,1.25,M)]); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; L=np.r_[0,np.cumsum([np.linalg.norm(b-a) for a,b in zip(s.R[:-1],s.R[1:])])]; X=np.stack([np.interp(L,d,P[:,k]) for k in range(3)],1)
        for i,n in enumerate(s.b):
            e=sat(X[i+1]-X[i]); e0=sat(s.R[i+1]-s.R[i]); up=np.array([0,0,1.0])
            def B(v): x=sat(np.cross(v,up if abs(v[2])<.92 else [0,-1,0.])); return np.stack([v,np.cross(x,v),x],1)
            R=B(e)@B(e0).T; q.arah(n,R,di=X[i])
        D=q.dunia["ruas00"]; hd=D[:3,:3]; y=np.arctan2(-hd[0,1],hd[1,1]); Rk=rot((0,0,1),np.degrees(y)*.35)@E(*kep); q.arah("kepala",Rk,di=X[0]); q.p("rahang",rah); q.dunia.pop("rahang",None); return q
    def klip(s):
        L=s.pj; tb=s.tb; y0=s.R[0][1]
        def tegak(u,h,k): # leher naik dekat kepala
            z=h*np.clip(1-u/k,0,1)**1.6*(1.0); return z
        def G(t,h=.16,k=.30,am=.10,gel=1.6,maju=0.0,am2=None):
            def f(u):
                a=am*L*min(1,u/.18+.05)*(1-.35*u); y=y0+u*L*(.80 if h>.05 else .88)-maju*L*np.clip(1-u/.5,0,1); z=tb+tegak(u,h*L,k)
                if h>.05 and u<k: y=y0+k*L*.80*(1-(1-u/k)**1.0*(.55+.45*u/k)) -maju*L*np.clip(1-u/.5,0,1)
                return np.array([a*np.sin(2*np.pi*(gel*u-t)),y,z])
            return f
        diam=lambda t:s.pasang(lambda u:G(.0+.03*sn(t))(u)+np.array([.02*L*sn(t,.0)*np.clip(1-u/.3,0,1),0,.012*L*sn(t,.2)*np.clip(1-u/.3,0,1)]),(4*sn(t),0,10*sn(t,.1)),4+4*max(0,sn(t*2)))
        def ser(t):
            h=kunci(t,(0,.16),(.32,.26),(.48,.09),(.62,.10),(1,.16)); m=kunci(t,(0,0),(.32,-.10),(.48,.34),(.60,.30),(1,0)); return s.pasang(G(0,h=float(h),maju=float(m)),(float(kunci(t,(0,0),(.32,-14),(.48,8),(1,0))),0,0),float(kunci(t,(0,4),(.3,34),(.46,48),(.54,6),(1,4))))
        def mati(t):
            b=hal(0,.7,t); w=(1-b)*sn(t*4)*.05; return s.pasang(lambda u:(G(w,h=.16*(1-b)+.001,am=.10+.05*b,gel=1.6-.5*b)(u)),(0,58*b,0),4+22*b)
        return {"idle":(diam,3.0,True),"walk":(lambda t:s.pasang(G(t,h=.045,am=.095)),(1.0),True),"run":(lambda t:s.pasang(G(t,h=.03,am=.11)),.62,True),"attack":(ser,.85,False),
          "hurt":(lambda t:s.pasang(G(.0,h=.16-.08*np.sin(np.pi*t),am=.10+.05*np.sin(np.pi*t),maju=-.08*np.sin(np.pi*t)),(-16*np.sin(np.pi*t),0,14*np.sin(np.pi*t)),20*np.sin(np.pi*t)),.5,False),"die":(mati,1.2,False),"roar":(lambda t:s.pasang(G(0,h=.16+.10*np.sin(np.pi*t)),(-8*np.sin(np.pi*t),0,4*sn(t*6)),40*np.sin(np.pi*t)),1.4,False)}
    def laju(s): return {"walk":s.pj/1.6*.8,"run":s.pj/1.6*.8/.62}

class Unggas:
    """L: badan, ekor, leher, kepala, moncong, paha, lutut, mata_kaki, ujung_kaki"""
    def __init__(s,L,gaya={}):
        s.L=L; r=s.r=Rangka(); g=lambda k:np.array(L[k],float); r.tambah("akar",None,(0,0,0),(0,0,.1)); r.tambah("badan","akar",g("badan"),g("leher")); r.tambah("ekor","badan",g("badan"),g("ekor")); r.tambah("leher","badan",g("leher"),g("kepala")); r.tambah("kepala","leher",g("kepala"),g("moncong")); s.H=g("badan")[2]
        for c,k in (("l",1),("r",-1)): m=np.array([k,1,1]); r.tambah("paha."+c,"badan",g("paha")*m,g("lutut")*m); r.tambah("betis."+c,"paha."+c,g("lutut")*m,g("mata_kaki")*m); r.tambah("kaki."+c,"betis."+c,g("mata_kaki")*m,g("ujung_kaki")*m)
    def klip(s):
        H=s.H
        def P(t,amp=0,patuk=0,z=0,cond=0,gel=0):
            q=Pose(s.r); q.geser("badan",(0,0,z*H)); q.p("badan",cond+patuk*22); q.p("leher",patuk*62+gel*10*sn(2*t)); q.p("kepala",patuk*20-gel*10*sn(2*t),0,(1-patuk)*(14*np.sign(sn(t,.1))*min(1,abs(sn(t,.1))*5) if not amp else 0)); q.p("ekor",3*sn(t*2))
            for c,f in (("l",0),("r",.5)):
                m,zz,a=gait(t,f,.6,amp*H,.22*H*(amp>0)); A=s.r.t["betis."+c]; q.ik("paha."+c,"betis."+c,A+np.array([0,-m,zz]),(0,-1,.2)); q.arah("kaki."+c,E(30*a),di=q.titik("betis."+c,A))
            return q
        def mati(t):
            b=hal(.05,.6,t); q=P(0); q.dunia={}; q.geser("badan",(0,0,-(s.r.h["badan"][2]*.45)*b)); q.p("badan",0,84*b,0); q.p("leher",20*b); 
            for c in "lr": q.p("paha."+c,-20*b)
            return q
        return {"idle":(lambda t:P(t,patuk=float(kunci(t,(0,0),(.45,0),(.52,1),(.57,.75),(.62,1),(.70,0),(1,0)))),3.0,True),"walk":(lambda t:P(t,.9,gel=1),.62,True),"run":(lambda t:P(t,1.5,gel=1,cond=8),.36,True),"attack":(lambda t:P(0,patuk=float(kunci(t,(0,0),(.25,-.3),(.42,1),(1,0))),z=.15*np.sin(np.pi*t)),.5,False),"hurt":(lambda t:P(0,z=.2*np.sin(np.pi*t),cond=-14*np.sin(np.pi*t)),.4,False),"die":(mati,.9,False),"roar":(lambda t:P(0,patuk=-.4*np.sin(np.pi*t)),.8,False)}
    def laju(s): return {"walk":s.H*.9/.6/.62,"run":s.H*1.5/.6/.36}
