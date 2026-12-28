"""Binatang kerangka (rubah, serigala, babi, beruang): tengkorak hasil pindaian CC0 (olah/tengkorak_*.npz) + tulang belulang anatomis dari nol, satu atlas. -> olah/<x>_tulang.npz + olah/kulit_<x>_tulang_*.png, L sendi disimpan di olah/<x>_tulang.json"""
import sys,os,json,numpy as np,cv2
from scipy.ndimage import gaussian_filter
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); U=1024
# p: panjang badan (bahu-panggul), bb: tinggi bahu, bp: tinggi panggul, tb: tebal tulang, rg: lebar rusuk, rd: dalam rusuk, kp: panjang tengkorak, lh: panjang leher, naik: kepala terhadap bahu
JN={"serigala":dict(p=1.0,bb=1.0,bp=.98,tb=1.0,rg=.17,rd=.36,kp=.42,lh=.42,naik=.22,tk="serigala",ek=.85,sp=.10,cakar=1.0),
    "rubah":dict(p=.95,bb=.86,bp=.86,tb=.82,rg=.135,rd=.27,kp=.34,lh=.34,naik=.20,tk="serigala",ek=1.05,sp=.06,cakar=.8,sempit=.86),
    "babi":dict(p=1.12,bb=.86,bp=.80,tb=1.30,rg=.23,rd=.46,kp=.50,lh=.26,naik=-.04,tk="beruang",ek=.42,sp=.20,cakar=.0,taring=1,sempit=.72,panjangm=1.25),
    "beruang":dict(p=1.05,bb=.98,bp=.86,tb=1.55,rg=.27,rd=.48,kp=.46,lh=.32,naik=.02,tk="beruang",ek=.22,sp=.17,cakar=1.7)}
class G:
    def __init__(s): s.v=[];s.f=[];s.u=[];s.b=[];s.rg=np.random.default_rng(5)
    def lajur(s,a,b,k=0): # laju tulang di atlas: x 0..1 , y 0...36 (k=0 tulang, 1 kulit kering, 2 bara mata, 3 cakar)
        y0,y1=((.0,.27),(.275,.345),(.35,.375),(.38,.40))[k]; return (a%1.0001,y0+(y1-y0)*(b%1.0001))
    def poros(s,pts,rad,bn,n=6,k=0,pipih=1.0,ax=None,ul=1.3):
        b=len(s.v); pts=np.array(pts,float); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]; o1,o2=s.rg.random(2)*.6; o2=0 if k!=0 else o2; x=None
        for i,q in enumerate(pts):
            d=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; d/=np.linalg.norm(d)+1e-9
            if x is None: r0=np.array([1,0,.03]) if ax is None else np.array(ax,float); x=r0-d*(r0@d); 
            else: x=x-d*(x@d)
            x/=np.linalg.norm(x)+1e-9; y=np.cross(d,x)
            for j in range(n): a=2*np.pi*j/n; s.v.append(q+rad[i]*(np.cos(a)*x*pipih+np.sin(a)*y)); s.b.append(bn)
        sp=.28 if k==0 else 1
        for i in range(len(pts)-1):
            for j in range(n):
                e=(j+1)%n; w=[s.lajur(o1+L[i+(t in(1,2))]*ul*.35,o2+(j+(t in(2,3)))/n*sp,k) for t in range(4)]; w[1]=(max(w[1][0],0),w[1][1])
                if abs(w[1][0]-w[0][0])>.5: w[1]=(w[0][0]+.02,w[1][1]); w[2]=(w[3][0]+.02,w[2][1])
                q=[b+i*n+j,b+(i+1)*n+j,b+(i+1)*n+e,b+i*n+e]
                for t in ([0,1,2],[0,2,3]): s.f.append([q[m] for m in t][::-1]); s.u.append([w[m] for m in t][::-1])
        for i in (0,len(pts)-1):
            c=len(s.v); s.v.append(pts[i]+(pts[i]-pts[1 if i==0 else -2])*.02); s.b.append(bn); w=s.lajur(o1,o2,k)
            for j in range(n):
                e=(j+1)%n; t=[b+i*n+j,b+i*n+e,c]; s.f.append(t if i==0 else t[::-1]) if False else s.f.append(t[::-1] if i==0 else t); s.u.append([w,(w[0]+.01,w[1]),(w[0],w[1]+.004)])
    def panjang(s,a,b,r,bn,sendi=1.6,n=7,lengkung=(0,0,0)):
        """tulang panjang: ujung membonggol"""
        a,b=np.array(a,float),np.array(b,float); 
        T,R=(np.array([0,.05,.13,.28,.5,.72,.87,.95,1.0]),r*np.array([.7*sendi,sendi,1.15*sendi*.8,.92,.80,.92,1.1*sendi*.8,sendi*1.05,.7*sendi])) if n>6 else (np.array([0,.09,.5,.91,1.0]),r*np.array([.6*sendi,sendi,.78,sendi,.6*sendi])); s.poros([a+(b-a)*t+np.array(lengkung)*np.sin(np.pi*t) for t in T],R,bn,n)
def buat(nm):
    J=JN[nm]; tb=J["tb"]*.024; p=J["p"]; g=G(); y0,y1=-p/2,p/2; bb,bp=J["bb"],J["bp"]
    pg=np.array([0,y1,bp]); dd=np.array([0,y0+.04,bb+.02]); lh=np.array([0,y0-.04,bb-.02]); kep=lh+np.array([0,-J["lh"]*.86,J["naik"]+.02]); mon=kep+np.array([0,-J["kp"]*.96,-J["kp"]*.22])
    f=lambda u:np.array([0,y1+(y0-y1)*u,(bp*(1-u)+bb*u)+.055*np.sin(np.pi*u)]) # punggung
    # ---- sendi
    rgx,rd=J["rg"],J["rd"]; bx=rgx*.95; lx=rgx*.62
    L=dict(panggul=(0,y1-.02,bp),dada=tuple(dd),leher=tuple(lh),kepala=tuple(kep),moncong=tuple(mon),ekor=[],dp_bahu=(bx*.75,y0+.10,bb*.88),dp_siku=(bx,y0+.19,bb*.52),dp_pergelangan=(bx,y0+.10,bb*.17),dp_ujung=(bx,y0-.03,.012),
      bl_paha=(lx*.8,y1+.01,bp*.93),bl_lutut=(lx*1.25,y1-.10,bp*.52),bl_tumit=(lx*1.2,y1+.15,bp*.25),bl_ujung=(lx*1.2,y1+.03,.012))
    e=[pg+np.array([0,.03,-.01])]
    for i in range(1,7): u=i/6; e.append(pg+np.array([0,.03+J["ek"]*(.55*u),-.01-J["ek"]*(.62*u**1.3)]))
    L["ekor"]=[tuple(q) for q in e[1:]]
    # ---- ruas tulang punggung
    def ruas(q,d,up,r,bn,duri,sayap=1.0):
        d=d/np.linalg.norm(d); up=up-d*(up@d); up/=np.linalg.norm(up); l=r*1.05; g.poros([q-d*l,q-d*l*.7,q,q+d*l*.7,q+d*l],[r*.75,r*1.0,r*.74,r*1.0,r*.75],bn,7)
        g.poros([q+up*r*.6,q+up*(r*.8+duri*.5)+d*duri*.16,q+up*(r+duri)+d*duri*.42],[r*.55,r*.36,r*.16],bn,4,pipih=.42)
        if sayap:
            for s in (1,-1): g.poros([q+np.array([s*r*.6,0,0]),q+np.array([s*r*(1.5+sayap),0,0])+up*r*.35],[r*.36,r*.14],bn,4,pipih=.5,ax=up)
    N=15
    for i in range(N):
        u=(i+.5)/N; q=f(u); d=f(u+.02)-f(u-.02); bn="panggul" if u<.22 else ("perut" if u<.52 else "dada"); ruas(q,-d,np.array([0,.25,1.0]),tb*1.12,bn,J["sp"]*(.75+.9*np.exp(-((u-.86)/.16)**2)),1.3 if u<.42 else .5)
    for i in range(6):
        u=(i+.6)/6; q=lh*(1-u)+kep*u+np.array([0,0,-.035*np.sin(np.pi*u)]); ruas(q,lh-kep,np.array([0,.3,1.0]),tb*(1.25-.15*u),"leher0",J["sp"]*(.8-.35*u),.7)
    ne=11 if J["ek"]>.3 else 5; EK=np.array(e); Ld=np.linspace(0,len(e)-1,ne+1)
    for i in range(ne):
        t=(Ld[i]+Ld[i+1])/2; k=min(int(t),len(e)-2); q=EK[k]+(EK[k+1]-EK[k])*(t-k); d=EK[k+1]-EK[k]; r=tb*(1-.72*i/ne)*.85; dn=d/np.linalg.norm(d); l=np.linalg.norm(d)*(len(e)-1)/ne*.43; g.poros([q-dn*l,q-dn*l*.6,q,q+dn*l*.6,q+dn*l],[r*.6,r,r*.6,r,r*.6],"ekor%d"%max(1,min(k,5)) if k>0 else "panggul",6)
    # ---- rusuk + tulang dada
    NR=11; st=[]
    for i in range(NR):
        u=.40+.52*i/(NR-1); q=f(u); w=rgx*(.80+.55*np.sin(np.pi*np.clip((u-.25)/.85,0,1)))*(1-.35*max(0,(u-.8)/.2)); h=rd*(.55+.62*np.sin(np.pi*np.clip((u-.18)/1.0,0,1))); bw=np.array([0,q[1]-.02+.05,q[2]-h*1.0]) if i>3 else np.array([rgx*.45*(4-i)/4,q[1]+.10,q[2]-h*(.82+.04*i)])
        for s in (1,-1):
            P=[]
            for t in np.linspace(0,1,8): a=np.pi*t; P.append(np.array([s*(w*np.sin(a)**.75+(bw[0]*t)+tb*.5*(1-t)),q[1]+.10*np.sin(a*.5)*(1-.1*t)+(bw[1]-q[1]-.10)*t**2,q[2]+.012-(q[2]-bw[2])*(1-np.cos(a))/2]))
            r=tb*.42; g.poros(P,[r*1.1,r*1.1,r,r*.95,r*.95,r*.9,r*.85,r*.6],"dada" if u>.50 else "perut",4,pipih=.62,ax=(0,1,0))
        if i>3: st.append(bw)
    st=np.array(st); g.poros([st[0]+[0,.02,0]]+list(st)+[st[-1]+np.array([0,-.06,.05])],[tb*.4]+[tb*.75,tb*.55]*((len(st))//2)+[tb*.7]*(len(st)%2)+[tb*.3],"dada",6,pipih=1.5)
    # ---- belikat & panggul (lempeng)
    for s,c in ((1,"l"),(-1,"r")):
        m=np.array([s,1,1]); b=np.array(L["dp_bahu"])*m; at=f(.80)+np.array([s*rgx*.62,.10,.01]); g.poros([b,b+(at-b)*.25,b+(at-b)*.65,at,at+(at-b)*.05],[tb*.9,tb*1.0,tb*2.6,tb*3.0,tb*1.4],"dada",6,pipih=.20)
        g.poros([b+(at-b)*.15+[s*tb*.6,0,0],b+(at-b)*.55+[s*tb*1.0,0,0],at+[s*tb*.4,0,0]],[tb*.3,tb*.42,tb*.2],"dada",4)
        h=np.array(L["bl_paha"])*m; il=f(.17)+np.array([s*lx*.62,.0,.025]); g.poros([h+[0,.03,-.01],h,h+(il-h)*.5,il,il+(il-h)*.22],[tb*.9,tb*1.35,tb*1.0,tb*2.3,tb*1.0],"panggul",6,pipih=.38)
        g.poros([h,h+np.array([-s*lx*.35,.11,-.06]),h+np.array([-s*lx*.72,.05,-.12])],[tb*1.0,tb*.9,tb*.6],"panggul",5)
        # ---- kaki
        q=lambda k:np.array(L[k])*m; r=tb
        g.panjang(q("dp_bahu"),q("dp_siku"),r*1.0,"dpa."+c,1.75); g.panjang(q("dp_siku")+[0,.022,.02],q("dp_pergelangan"),r*.72,"dpb."+c,1.5,lengkung=(0,-.02,0)); g.panjang(q("dp_siku")+[s*.012,.045,.045],q("dp_pergelangan")+[s*.018,.02,0],r*.50,"dpb."+c,1.35,lengkung=(0,.012,0))
        g.panjang(q("bl_paha"),q("bl_lutut"),r*1.08,"bla."+c,1.75); g.panjang(q("bl_lutut"),q("bl_tumit"),r*.80,"blb."+c,1.6); g.panjang(q("bl_lutut")+[s*.02,.02,-.02],q("bl_tumit")+[s*.016,.0,.01],r*.36,"blb."+c,1.3)
        g.poros([q("bl_tumit")+[0,.055*J["tb"]**.5,.035],q("bl_tumit")+[0,.02,.01],q("bl_tumit")+[0,-.01,-.02]],[r*.7,r*1.05,r*.9],"blc."+c,6)
        for A,Z,bn in (("dp_pergelangan","dp_ujung","dpc."+c),("bl_tumit","bl_ujung","blc."+c)):
            a,z=q(A),q(Z)
            if J["cakar"]==0:  # kuku belah
                for o in (-1,1): t=z+[o*.022,-.01,.035]; g.panjang(a+[o*.010,0,-.01],t+[0,.02,.03],r*.55,bn,1.4,6); g.poros([t+[0,.022,.035],t+[0,.0,.0],t+[0,-.050,-.035]],[r*.8,r*1.0,r*.28],bn,6,3)
                continue
            g.poros([a+[0,0,.02],a+[0,-.008,-.012],a+[0,-.02,-.03]],[r*.95,r*1.15,r*.9],bn,7)
            for o in (-1.5,-.5,.5,1.5):
                k=z+np.array([o*.026*J["tb"]**.6,-.012*(1.5-abs(o)),.020]); mt=a+np.array([o*.011,-.012,-.02]); g.panjang(mt,k+[0,.055,.028],r*.40,bn,1.45,5); g.poros([k+[0,.055,.028],k+[0,.028,.030],k+[0,.0,.006]],[r*.44,r*.36,r*.40],bn,5)
                cc=.055*J["cakar"]; g.poros([k+[0,.004,.008],k+[0,-cc*.5,.012],k+[0,-cc,-.016]],[r*.36,r*.26,r*.04],bn,5,3)
    # ---- sobekan kulit kering di leher & punggung
    for i in range(9):
        u=g.rg.random(); s=g.rg.choice([-1,1]); q=(lh*(1-u)+kep*u) if i<5 else f(.55+.4*u); q=q+np.array([s*tb*1.6,0,tb*.8]); l=.10+.10*g.rg.random(); g.poros([q,q+np.array([s*l*.42,.02,-l*.4]),q+np.array([s*l*.40,.05*g.rg.normal(),-l])],[tb*1.5,tb*1.7,tb*.25],"leher0" if i<5 else "dada",4,1,pipih=.10,ax=(1,0,.3))
    # ---- tengkorak
    z=np.load(B+"olah/tengkorak_%s.npz"%J["tk"]); v=z["v"].copy(); v=v/np.ptp(v[:,1])*J["kp"]; v[:,0]*=J.get("sempit",1); ym=v[:,1].min(); mc=J.get("panjangm",1); v[:,1]=np.where(v[:,1]<0,v[:,1]*mc,v[:,1]); mir=np.radians(12); R=np.array([[1,0,0],[0,np.cos(mir),-np.sin(mir)],[0,np.sin(mir),np.cos(mir)]]); bk=np.array([0,v[:,1].max()*.80,0]); v=(v-bk)@R.T+kep+[0,-.01,.0]
    n0=len(g.v); ov=z["v"]; m0=np.interp(ov[:,1],[-.5,-.45,-.1,0,.2],[0,-.005,-.055,-.07,-.075] if J["tk"]=="serigala" else [-.06,-.07,-.095,-.105,-.115]); rah=(ov[:,2]<m0)&(ov[:,1]<.20); tf=z["f"]; k_=rah[tf].sum(1); kz=(k_==0)|(k_==3); V=np.r_[np.array(g.v),v]; F=np.r_[np.array(g.f),tf[kz]+n0]; uv=z["uv"][kz].copy(); uv=np.stack([uv[...,0]*.595+.003,uv[...,1]*.595+.402],-1); UV=np.r_[np.array(g.u),uv]; Bn=g.b+["rahang" if r else "kepala" for r in rah]
    mt=np.array([.125,-.10,.055] if J["tk"]=="serigala" else [.135,-.11,.075]); mt=(mt/np.ptp(z["v"][:,1])*J["kp"]*[J.get("sempit",1),1,1]-bk)@R.T+kep+[0,-.01,0]; g2=G(); 
    for s in (1,-1):
        c=mt*[s,1,1]; r=J["kp"]*.052; g2.poros([c+[0,0,-r],c+[0,0,-r*.7],c,c+[0,0,r*.7],c+[0,0,r]],[r*.1,r*.72,r,r*.72,r*.1],"kepala",8,2)
    if J.get("taring"):
        for s in (1,-1): b=mon+np.array([s*.055,.10,.02]); g2.poros([b,b+[s*.045,-.05,.03],b+[s*.060,-.075,.11],b+[s*.040,-.05,.19]],[.020,.018,.013,.002],"rahang" if rah.any() else "kepala",7,3); g2.poros([b+[0,.05,.02],b+[s*.035,.01,-.01],b+[s*.05,-.02,.05]],[.016,.013,.002],"kepala",6,3)
    F=np.r_[F,np.array(g2.f)+len(V)]; UV=np.r_[UV,np.array(g2.u)]; V=np.r_[V,np.array(g2.v)]; Bn+=g2.b
    vz=v[rah] if rah.any() else v; L["rahang"]=tuple(kep+[0,-J["kp"]*.18,-J["kp"]*.16]); L["dagu"]=tuple(mon+[0,.02,-J["kp"]*.16])
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); vn=np.zeros_like(V)
    for k in range(3): np.add.at(vn,F[:,k],fn)
    vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-12; nn=sorted(set(Bn)); 
    np.savez(B+"olah/%s_tulang.npz"%nm,v=V,f=F,uv=UV,vn=vn,ao=np.ones(len(V)),tulang=np.array(Bn)); json.dump(L,open(B+"olah/%s_tulang.json"%nm,"w")); print(nm,"segitiga",len(F))
def ular_():
    """ular kerangka: ruas + rusuk sepanjang badan, tengkorak pindaian yang dipipihkan"""
    g=G(); zc=.040; Y=[-.42+.004]+list(np.linspace(.05,.98,17)-.42); L=dict(ruas=[(0,float(y),zc) for y in Y],moncong=(0,-.560,zc),rahang=(0,-.425,zc-.006),dagu=(0,-.55,zc-.010),tebal=zc); N=62
    for i in range(N):
        u=(i+.5)/N; y=-.415+.965*u; bn="ruas%02d"%min(16,max(0,int(np.searchsorted(Y,y))-1)); r=.0105*(1-.72*max(0,(u-.35)/.65)**1.3)*min(1,.75+u*3); l=.0062; q=np.array([0,y,zc]); g.poros([q-[0,l,0],q-[0,l*.5,0],q+[0,l*.5,0],q+[0,l,0]],[r*.7,r,r*.95,r*.6],bn,6); g.poros([q+[0,0,r*.7],q+[0,.006,r*2.3]],[r*.5,r*.12],bn,4,pipih=.4)
        w=.034*np.sin(np.pi*min(1,.18+u*.95))**.6*(1-.55*max(0,(u-.5)/.5)); h=min(zc-.006,w*1.15)
        if u<.90:
            for s in (1,-1): g.poros([q+[s*r*.5,0,0],q+[s*w*.8,.004,-h*.10],q+[s*w,.009,-h*.45],q+[s*w*.72,.014,-h*.85],q+[s*w*.28,.017,-h]],[r*.34,r*.34,r*.30,r*.25,r*.06],bn,4)
    z=np.load(B+"olah/tengkorak_serigala.npz"); ov=z["v"]; v=ov/np.ptp(ov[:,1])*.155*[1.12,1,.72]; v=v+[0,-.420-v[:,1].max()*.9+.010,zc+.010]; m0=np.interp(ov[:,1],[-.5,-.45,-.1,0,.2],[0,-.005,-.055,-.07,-.075]); rah=(ov[:,2]<m0)&(ov[:,1]<.20); tf=z["f"]; k_=rah[tf].sum(1); kz=(k_==0)|(k_==3); n0=len(g.v); uv=z["uv"][kz]; uv=np.stack([uv[...,0]*.595+.003,uv[...,1]*.595+.402],-1); V=np.r_[np.array(g.v),v]; F=np.r_[np.array(g.f),tf[kz]+n0]; UV=np.r_[np.array(g.u),uv]; Bn=g.b+["rahang" if r else "kepala" for r in rah]; g2=G(); mt=np.array([.125,-.10,.055])/np.ptp(ov[:,1])*.155*[1.12,1,.72]+[0,-.420-(ov[:,1].max()/np.ptp(ov[:,1])*.155)*.9+.010,zc+.010]
    for s in (1,-1):
        c=mt*[s,1,1]; r=.0068; g2.poros([c+[0,0,-r],c+[0,0,-r*.7],c,c+[0,0,r*.7],c+[0,0,r]],[r*.1,r*.72,r,r*.72,r*.1],"kepala",8,2); b=np.array([s*.013,v[:,1].min()+.022,zc+.004]); g2.poros([b,b+[0,-.006,-.016],b+[0,.002,-.032]],[.0034,.0026,.0004],"kepala",5,0)
    F=np.r_[F,np.array(g2.f)+len(V)]; UV=np.r_[UV,np.array(g2.u)]; V=np.r_[V,np.array(g2.v)]; Bn+=g2.b; V[:,2]-=V[:,2].min(); fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); vn=np.zeros_like(V); [np.add.at(vn,F[:,k],fn) for k in range(3)]; vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-12
    np.savez(B+"olah/ular_tulang.npz",v=V,f=F,uv=UV,vn=vn,ao=np.ones(len(V)),tulang=np.array(Bn)); json.dump(L,open(B+"olah/ular_tulang.json","w")); print("ular_tulang segitiga",len(F))
def atlas(nm,tk):
    n=lambda s,k:(lambda q:(q-q.min())/np.ptp(q))(gaussian_filter(np.random.default_rng(k).normal(size=(U,U)),s,mode="wrap")); hx=lambda c:np.array([int(c[i:i+2],16) for i in (0,2,4)])/255.
    Y=1-(np.arange(U)+.5)/U; Y=Y[:,None]*np.ones((1,U)); A=np.zeros((U,U,3)); s1=n((1.2,16),1); s2=n((5,30),2); s3=n(24,3); s4=n(1.4,4); rt=np.clip((np.abs(n((2,26),7)-.5)<.012)*1.0,0,1); rt=gaussian_filter(rt,.8)
    H=s1*.8+s4*.5-rt*1.5; b=hx("a8946c")*(.58+.38*s1[...,None]+.25*s2[...,None]); st=np.clip((s3-.5)*3,0,1)[...,None]; b=b*(1-st*.62)+hx("4e3620")*st*.42; b=b*(1-.75*rt[...,None]); A[:]=b; Rg=np.full((U,U),.72)
    m=(Y>=.272)&(Y<.348); k=n((9,1.2),9); A[m]=(hx("3a2a1e")*(.35+1.2*k[...,None]))[m]; m=(Y>=.348)&(Y<.377); E=np.zeros((U,U,3)); A[m]=hx("ff5a28"); E[m]=hx("ff4418"); m=(Y>=.377)&(Y<.40); A[m]=(hx("4a3a2c")*(.5+.8*s1[...,None]))[m]; Rg[m]=.4
    gx=np.roll(H,-1,1)-np.roll(H,1,1); gy=-(np.roll(H,-1,0)-np.roll(H,1,0)); N=np.stack([-gx*2.6,-gy*2.6,np.ones_like(H)],-1); N/=np.linalg.norm(N,axis=-1,keepdims=True); N=N*.5+.5; O=np.stack([np.clip(.75+.3*(H-.6),0,1),Rg,np.zeros_like(Rg)],-1)
    w=int(U*.601); sk=lambda s:cv2.resize(cv2.imread(B+"olah/tengkorak_%s_%s.png"%(tk,s))[...,::-1].astype(np.float32)/255,(int(U*.595),)*2,interpolation=cv2.INTER_AREA); q=sk("a"); lm=q@[.3,.59,.11]; lm=lm/np.median(lm); bn_=A[(Y<.27)[:,0]].reshape(-1,3).mean(0); h=q.shape[0]; nd=(s3[:h,:h]*.7+s2[:h,:h]*.5); q=(np.clip(lm,.2,1.5)**.8)[...,None]*bn_*(1.12-.55*np.clip((nd-.45)*2.4,0,1))[...,None]*(.86+.28*s4[:h,:h])[...,None]; y0=U-int(round(.402*U))-h; x0=int(.003*U); ao=sk("o"); A[y0:y0+h,x0:x0+h]=np.clip(q*(.35+.65*ao),0,1); N[y0:y0+h,x0:x0+h]=sk("n"); O[y0:y0+h,x0:x0+h,0]=ao[...,0]
    sv=lambda s,i,uk=U:cv2.imwrite(B+"olah/kulit_%s_tulang_%s.png"%(nm,s),cv2.resize((np.clip(i,0,1)[...,::-1]*255).astype(np.uint8),(uk,uk),interpolation=cv2.INTER_AREA)); sv("a",A); sv("n",N); sv("o",O,512); sv("e",E,512)
def kerangka():
    """prajurit kerangka: rangka dua kaki setinggi 1, tengkorak kera besar pindaian CC0 (olah/tengkorak_kera)"""
    g=G(); tb=.0135; L=dict(panggul=(0,.01,.50),dada=(0,.03,.66),leher=(0,.02,.80),kepala=(0,.0,.865),puncak=(0,-.01,.99),bahu=(.125,.02,.775),siku=(.185,.05,.60),tangan=(.225,-.01,.44),jari=(.235,-.04,.35),paha=(.062,.01,.485),lutut=(.080,-.02,.265),mata_kaki=(.085,.02,.045),ujung_kaki=(.105,-.085,.012))
    f=lambda u:np.array([0,.035+.022*np.sin(2*np.pi*u*.9),.50+.345*u])
    for i in range(17):
        u=(i+.5)/17; q=f(u); d=f(u+.03)-f(u-.03); d/=np.linalg.norm(d); r=tb*(1.35-.45*u); l=.0088; bn="panggul" if u<.2 else("perut" if u<.42 else("dada" if u<.84 else "leher")); g.poros([q-d*l,q-d*l*.6,q,q+d*l*.6,q+d*l],[r*.8,r,r*.8,r,r*.8],bn,7); g.poros([q+[0,r*.7,0],q+[0,r*2.6,-.012]],[r*.5,r*.18],bn,4,pipih=.5)
        for s in (1,-1): g.poros([q+[s*r*.6,0,0],q+[s*r*2.0,.006,.002]],[r*.4,r*.15],bn,4)
    for i in range(10):
        u=.45+.040*i; q=f(u); t=i/9; w=.105*(.72+.55*np.sin(np.pi*(1-t)*.75+.35)); dl=.105*(.75+.45*np.sin(np.pi*(1-t)*.7+.4)); zd=q[2]-.045-.012*np.sin(np.pi*t); fr=np.array([.012,q[1]-dl,max(zd,.655+.0*i)])
        for s in (1,-1):
            P=[]
            for k in np.linspace(0,1,9 if i>2 else 7)*(1 if i>2 else .72): a=np.pi*k; P.append(np.array([s*(w*np.sin(a)**.8+fr[0]*k+.008),q[1]+.012-(dl+.012)*(1-np.cos(a))/2,q[2]+.004-(q[2]-fr[2])*k**1.3]))
            g.poros(P,[tb*.42]*(len(P)-1)+[tb*.3],"dada",4,pipih=.6,ax=(0,0,1))
    g.poros([(0,-.055,.80),(0,-.075,.76),(0,-.083,.70),(0,-.080,.655),(0,-.075,.635)],[tb*.9,tb*1.0,tb*.8,tb*.9,tb*.3],"dada",6,pipih=1.5)
    for s,c in ((1,"l"),(-1,"r")):
        m=np.array([s,1,1]); q=lambda k:np.array(L[k])*m
        g.poros([(s*.012,-.055,.795),(s*.05,-.055,.802),(s*.09,-.02,.80),q("bahu")+[0,0,.018]],[tb*.55,tb*.45,tb*.45,tb*.6],"bahu."+c,5)
        a=q("bahu")+[-s*.018,.02,.0]; g.poros([a+[0,0,.02],a+[-s*.030,.038,-.005],a+[-s*.052,.050,-.055],a+[-s*.050,.045,-.11]],[tb*.9,tb*2.3,tb*2.0,tb*.4],"bahu."+c,6,pipih=.28,ax=(0,1,0)); 
        g.panjang(q("bahu"),q("siku"),tb*.95,"lengan."+c,1.6); g.panjang(q("siku")+[s*.006,.006,0],q("tangan")+[s*.006,0,0],tb*.62,"hasta."+c,1.5,lengkung=(s*.008,0,0)); g.panjang(q("siku")+[-s*.006,.004,.006],q("tangan")+[-s*.008,0,0],tb*.55,"hasta."+c,1.5)
        h=q("tangan"); j=q("jari"); g.poros([h+[0,0,.004],h+(j-h)*.12,h+(j-h)*.2],[tb*.8,tb*1.3,tb*1.1],"tangan."+c,6,pipih=1.2)
        for i,o in enumerate((-.021,-.007,.007,.021)):
            a=h+(j-h)*.2+[0,o*.6,0]; b=h+(j-h)*.62+[0,o,0]; e=j+[0,o*1.15-.012,-.012*(1-abs(i-1.5)/2)]; g.panjang(a,b,tb*.32,"tangan."+c,1.4,5); g.panjang(b,(b+e)/2,tb*.30,"jemari."+c,1.35,5); g.poros([(b+e)/2,e],[tb*.32,tb*.12],"jemari."+c,4)
        g.panjang(h+[0,-.015,-.01],h+(j-h)*.55+[-s*.004,-.045,0],tb*.36,"tangan."+c,1.4,5)
        il=np.array([s*.075,.035,.555]); hp=q("paha"); g.poros([hp,hp+(il-hp)*.45+[0,.01,0],il+[-s*.01,0,0],il+[-s*.028,.0,.012]],[tb*1.3,tb*1.6,tb*3.0,tb*1.2],"panggul",7,pipih=.32,ax=(0,1,0)); g.poros([hp,(s*.035,-.045,.465),(0,-.050,.47)],[tb*1.0,tb*.7,tb*.8],"panggul",5); g.poros([hp,(s*.045,.03,.44),(s*.035,-.02,.435)],[tb*.8,tb*.9,tb*.6],"panggul",5)
        g.panjang(hp,q("lutut"),tb*1.15,"paha."+c,1.55); g.poros([q("lutut")+[0,-.022,.012],q("lutut")+[0,-.024,-.006]],[tb*.9,tb*.6],"paha."+c,5); g.panjang(q("lutut")-[0,0,.006],q("mata_kaki"),tb*1.0,"betis."+c,1.5); g.panjang(q("lutut")+[s*.017,.012,-.02],q("mata_kaki")+[s*.012,.004,0],tb*.42,"betis."+c,1.3)
        k=q("mata_kaki"); u=q("ujung_kaki"); g.poros([k+[0,.045,-.032],k+[0,.015,-.012],k+[0,-.02,-.012]],[tb*1.0,tb*1.3,tb*1.1],"kaki."+c,6)
        for o in (-.022,-.010,.003,.016,.027): e=u+[o,.02*abs(o)/.02*.5,0]; b=k*.45+e*.55+[0,0,.006]; g.panjang(k+[o*.5,-.02,-.016],b,tb*.38,"kaki."+c,1.35,5); g.panjang(b,e,tb*.32,"kaki."+c,1.3,5)
    # sisa kain di pinggul & bahu
    for i in range(14):
        a=2*np.pi*i/14; q=np.array([.085*np.cos(a),.02+.062*np.sin(a),.525]); l=.13+.09*g.rg.random(); g.poros([q,q*[1.12,1.15,1]-[0,0,l*.5],q*[1.18,1.2,1]-[0,0,l]],[.026,.028,.006],"panggul",4,1,pipih=.16,ax=(-np.sin(a),np.cos(a),0))
    z=np.load(B+"olah/tengkorak_kera.npz"); v=z["v"].copy(); v=v/np.ptp(v[:,2])*.150; v[:,1]*=.92; v=v-[0,(v[:,1].max()*.45+v[:,1].min()*.55),v[:,2].min()]+[0,-.012,.838]; n0=len(g.v); tf=z["f"]; uv=np.stack([z["uv"][...,0]*.595+.003,z["uv"][...,1]*.595+.402],-1); V=np.r_[np.array(g.v),v]; F=np.r_[np.array(g.f),tf+n0]; UV=np.r_[np.array(g.u),uv]; Bn=g.b+["kepala"]*len(v)
    fr=v[(np.abs(np.abs(v[:,0])-.030)<.010)&(np.abs(v[:,2]-.918)<.012)]; ym=fr[:,1].min(); g2=G()
    for s in (1,-1): c=np.array([s*.0285,ym+.016,.920]); r=.0085; g2.poros([c+[0,0,-r],c+[0,0,-r*.7],c,c+[0,0,r*.7],c+[0,0,r]],[r*.1,r*.72,r,r*.72,r*.1],"kepala",8,2)
    F=np.r_[F,np.array(g2.f)+len(V)]; UV=np.r_[UV,np.array(g2.u)]; V=np.r_[V,np.array(g2.v)]; Bn+=g2.b
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); vn=np.zeros_like(V); [np.add.at(vn,F[:,k],fn) for k in range(3)]; vn/=np.linalg.norm(vn,axis=1,keepdims=True)+1e-12
    np.savez(B+"olah/kerangka.npz",v=V,f=F,uv=UV,vn=vn,ao=np.ones(len(V)),tulang=np.array(Bn)); json.dump(L,open(B+"olah/kerangka_L.json","w")); print("kerangka segitiga",len(F)); atlas("kerangka","kera")
if __name__=="__main__":
    for nm in sys.argv[1:]:
        if nm=='ular': ular_(); atlas('ular','serigala')
        elif nm=='kerangka': kerangka()
        else: buat(nm); atlas(nm,JN[nm]['tk'])
