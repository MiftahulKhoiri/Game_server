"""Tujuh ruangan Desa Awal. Pakai: desa.py [cepat] [nama ...]"""
from gua_dasar import *
from benteng import landasan,rak_senjata
SIANG=(1.,.93,.80);HANGAT=(1.,.70,.40)
HD=2.55
def kayu(a,A,B,r=.08,lap='balok',rona=(.8,.7,.6)):
    """balok persegi dari A ke B"""
    A=np.array(A,float);B=np.array(B,float);d=B-A;up=(0,1,0) if abs(d[1])<.95*np.linalg.norm(d) else (0,0,1);a.m(sapu([(-r,-r),(r,-r),(r,r),(-r,r)],[A,B],up=up),lap,ang=0,rona=rona)
    for P,s in((A,-1),(B,1)): pass
def dinding_rumah(a,A,B,jendela=(),plester='plester',rona=(1,1,1),batu='batu_desa',h=HD,tiang=1.55,siku=True,terang=5.):
    """dinding setengah kayu: alas batu, plester, rangka kayu, jendela kaca belah ketupat"""
    M,w=dinding(A,B);L=[]
    # plester berlubang persegi (tiga jalur)
    xs=sorted({0,w}|{v for j in jendela for v in(j-.42,j+.42)}|set(np.round(np.arange(.6,w,.6),2)));xs=[x for i,x in enumerate(xs) if not any(abs(x-(j+s*.42))<.12 and x!=j+s*.42 for j in jendela for s in(-1,1))]
    for x0,x1 in zip(xs[:-1],xs[1:]):
        m=(x0+x1)/2;J=any(abs(m-j)<.42 for j in jendela)
        for y0,y1,n in((.55,1.05,1),(1.05,1.95,2),(1.95,h,1)):
            if J and y0==1.05: continue
            L.append(bidang((x0,y0,0),(x1-x0,0,0),(0,y1-y0,0),max(1,int((x1-x0)/.45)),n))
    a.m(gabung(L),plester,M,ang=0,rona=rona,acak=False)
    # alas batu menonjol
    n=max(1,int(w/.6));P=[(0,.0),(.07,0),(.07,.50),(.05,.56),(0,.57)];xx=np.linspace(0,w,n+1);V=np.array([[x,y,z] for x in xx for z,y in P[1:]]);a.m(arahkan((V,kisi(n,3)),(0,.3,1)),batu,M,ang=20)
    k=lambda p,q,r=.065,ro=(.72,.62,.52): kayu(a,(M@np.r_[p,1])[:3],(M@np.r_[q,1])[:3],r,'balok',ro)
    k((0,.60,.02),(w,.60,.02),.055);k((0,h-.05,.03),(w,h-.05,.03),.085)
    ti=[.04]+[x for x in np.linspace(0,w,max(2,int(round(w/tiang))+1))[1:-1]]+[w-.04]
    ti=[t if not any(abs(t-j)<.52 for j in jendela) else None for t in ti]
    for t in ti:
        if t is not None: k((t,.6,.02),(t,h,.02))
    for j in jendela:
        for s in(-1,1): k((j+s*.46,.6,.03),(j+s*.46,h,.03),.05)
        k((j-.46,1.02,.05),(j+.46,1.02,.05),.055);k((j-.46,1.98,.04),(j+.46,1.98,.04),.05);k((j,1.05,-.06),(j,1.95,-.06),.02);k((j-.42,1.5,-.06),(j+.42,1.5,-.06),.018)
        for (p,U,W) in(((j-.42,1.05,0),(0,0,-.14),(0,.9,0)),((j+.42,1.05,-.14),(0,0,.14),(0,.9,0)),((j-.42,1.05,0),(.84,0,0),(0,0,-.14)),((j-.42,1.95,-.14),(.84,0,0),(0,0,.14))): a.m(bidang(p,U,W,1,1),'papan',M,ang=0)
        V,F=bidang((j-.42,1.05,-.13),(.84,0,0),(0,.9,0),6,6);b=np.clip(1-np.hypot((V[:,0]-j)/.7,(V[:,1]-1.6)/.8),0,1)[:,None]
        a.m((V,F),M=M,mat='kacajendela',uv=np.stack([(V[F][:,:,0]-j)/.84+.5,(V[F][:,:,1]-1.05)/.9],2),rona=np.array([.80,.80,.72])*(.75+.35*b),emit=dict(c=list(SIANG),e=terang),ang=0)
        # daun jendela kayu
        for s in(-1,1): a.m(kotak(.36,.86,.03,.008),'papan',M@T((j+s*.72,1.07,.07),R=roty(-s*.18)),rona=(.62,.5,.4));[a.m(kotak(.36,.04,.02,.004),'besi',M@T((j+s*.72,y,.095),R=roty(-s*.18))) for y in(1.2,1.75)]
    if siku:
        for t0,t1 in((.04,.62),(w-.04,w-.62)): k((t0,1.75,.015),(t1,h-.08,.015),.05)
    return M,w
def sinar_jendela(a,A,B,j,arah,w=.8,e=1.):
    M,_=dinding(A,B);D=np.array(arah,float);D=D/abs(D[1])*1.9;P=(M@np.array([j,1.05,-.05,1]))[:3];U=M[:3,0]
    Q=np.array([P,P+[0,.9,0],P+[0,.9,0]+D,P+D]);a.m((Q,np.array([[0,1,2],[0,2,3]])),mat='sinar',uv=np.array([[[0,0],[1,0],[1,1]],[[0,0],[1,1],[0,1]]],float),baur=False,ang=0,rona=np.array([.62,.52,.36])*e)
def rak(a,x,z,yaw,w=.96,h=1.5,d=.34,papan=(.12,.52,.90,1.26),r=(.62,.5,.4)):
    M=T((x,0,z),yaw)
    for s in(-1,1): a.m(kotak(.05,h,d,.01),'papan',M@T((s*(w/2-.025),0,0)),rona=r)
    a.m(bidang((-w/2,0,-d/2+.015),(w,0,0),(0,h,0),2,3),'papan',M,rona=np.array(r)*.7,ang=0);a.m(kotak(w+.06,.06,d+.05,.015),'papan',M@T((0,h,0)),rona=r)
    for y in papan: a.m(kotak(w-.08,.035,d-.02,.006),'papan',M@T((0,y,0)),rona=np.array(r)*1.15)
    return M,[y+.035 for y in papan]
def botol(a,M,p,c,s=1.,bentuk=0,nyala=.55):
    P=[[(.050,0),(.062,.02),(.062,.10),(.030,.14),(.022,.17),(.022,.21),(.028,.215)],[(.03,0),(.066,.035),(.072,.075),(.05,.12),(.020,.15),(.018,.205),(.026,.21)],[(.045,0),(.048,.01),(.044,.17),(.022,.20),(.020,.24),(.026,.245)]][bentuk]
    W=M@T(p,a.rng.uniform(0,6),s);c=np.array(c);a.m(putar(P[:4],9),M=W,mat='kristal',rona=c*nyala,ang=60,baur=False,emit=dict(c=list(c),e=.6));warna(a,putar(P[3:],8),'kaca_biru',W,ang=60,rona=(1.6,1.6,1.4));y=P[-1][1];a.m(putar([(.021,y-.02),(.024,y+.02),(.0001,y+.025)],7),'balok',W,ang=50)
CW=[(1.,.16,.12),(.16,.45,1.),(.2,.9,.32),(.85,.25,1.),(1.,.62,.12),(.1,.85,.85)]
def toples(a,M,p,c='kertas',s=1.):
    W=M@T(p,0,s);warna(a,putar([(.06,0),(.066,.01),(.066,.13),(.05,.155)],10),c,W,ang=50);warna(a,putar([(.054,.15),(.056,.185),(.0001,.19)],10),'kulit',W,ang=50)
def buku(a,M,p,n=5,s=1.):
    x=0
    for i in range(n): w=a.rng.uniform(.028,.05);h=a.rng.uniform(.16,.22);warna(a,kotak(w,h,.14,.004),['kain_merah','kain_biru','kulit','kain_hijau','kain_ungu'][a.rng.integers(5)],M@T((p[0]+x+w/2,p[1],p[2]),0,1),ang=20);x+=w+.002
def meja_kasir(a,x0,x1,z,h=.52,d=.62,lap='papan',r=(.75,.6,.46)):
    w=x1-x0;M=T(((x0+x1)/2,0,z));a.m(kotak(w,h-.06,d-.12,.015,.7),lap,M,rona=np.array(r)*.8);a.m(kotak(w+.08,.07,d+.06,.02,.7),'balok',M@T((0,h-.06,0)),rona=(1.15,1.,.85));a.m(kotak(w+.03,.07,d-.06,.012,.9),'balok',M,rona=(.6,.5,.42))
    n=max(2,int(round(w/.9)))
    for i in range(n+1): a.m(kotak(.07,h-.08,.03,.008),'balok',M@T((-w/2+.05+i*(w-.1)/n,0,d/2-.055)),rona=(.62,.52,.44))
    return M@T((0,h+.012,0))
def lentera(a,p,daya=22.,gantung=.55):
    p=np.array(p,float);a.barang('wooden_lantern_01',p,.3,1.1);a.nyala(p+[0,.12,0],.12,(1.,.7,.32));a.cahaya_halo(p+[0,.12,0],.9,(.30,.18,.07));a.titik(p+np.array([0,.10,0]),HANGAT,daya,.10)
    if gantung: rantai(a,p+[0,.32,0],p+[0,.32+gantung,0],max(3,int(gantung/.1)))
def tanaman_gantung(a,M,x0,x1,y,n=5):
    """ikatan tanaman obat kering tergantung di tali"""
    a.m(tabung([(x0,y,.10),((x0+x1)/2,y-.05,.12),(x1,y,.10)],.008,4),'kain',M,ang=80)
    for i in range(n):
        x=x0+(i+.5)*(x1-x0)/n;c=['sayur','kain_hijau','jerami','kain_ungu'][i%4]
        for k in range(5): t=k*1.257;warna(a,tabung([(x,y-.04,.12),(x+.02*math.sin(t),y-.16,.12+.02*math.cos(t)),(x+.07*math.sin(t),y-.34,.12+.06*math.cos(t))],.014,4,[.5,.8,2.]),c,M,ang=60,rona=(1.1,1.1,1.))
def ranjang(a,p,yaw,sel='kain_biru'):
    """ranjang kayu 1 petak: papan kepala di -z"""
    M=T(p,yaw)
    for s,h in((-1,.62),(1,.40)):
        a.m(kotak(.90,h,.06,.015),'papan',M@T((0,0,s*.45)),rona=(.7,.55,.42))
        for x in(-.43,.43): a.m(putar([(.04,0),(.04,h+.04),(.055,h+.08),(.0001,h+.14)],8),'balok',M@T((x,0,s*.45)),ang=50)
    a.m(kotak(.86,.14,.86,.02),'balok',M@T((0,.14,0)),rona=(.7,.6,.5));a.m(kotak(.82,.13,.84,.045,.25),'kain',M@T((0,.27,0)),rona=(1.5,1.55,1.6))
    a.m(kotak(.52,.10,.24,.045,.2),'kain',M@T((0,.39,-.28)),rona=(1.75,1.8,1.85))
    V,F=bidang((-.45,.42,.44),(.90,0,0),(0,0,-.58),10,7);V[:,1]+=.018*np.sin(V[:,0]*17+V[:,2]*9)+.02;e=np.abs(V[:,0])>.40;V[e,1]-=.14;warna(a,(V,F),sel,M,ang=70);V2,F2=bidang((-.42,.445,-.12),(.84,0,0),(0,0,-.09),6,1);a.m((V2,F2),'kain',M,rona=(1.6,1.65,1.7))
def meja_bundar(a,p,hid=True):
    a.barang('round_wooden_table_01',p,a.rng.uniform(0,6),.80);y=.457;r=a.rng
    if hid:
        a.barang('carved_wooden_plate',(p[0]+.10,y,p[2]+.10),0,.9);a.barang('croissant',(p[0]+.10,y+.015,p[2]+.10),1,1.1);a.barang('brass_goblets',(p[0]-.10,y,p[2]-.06),r.uniform(0,6),.62);lilin(a,(p[0]+.05,y,p[2]-.13),1,0,cahaya=7.)
def perapian(a,p,yaw,s=1.):
    M=T(p,yaw,s);
    for x in(-.42,.42): a.m(kotak(.26,.80,.46,.03,.4),'batu_desa',M@T((x,0,.02)))
    a.m(kotak(1.14,.16,.54,.03,.4),'balok',M@T((0,.80,.03)),rona=(.7,.58,.48));a.m(putar([(.72,0),(.50,.55),(.40,1.6)],4),'batu_desa',M@T((0,.96,-.12),math.pi/4),ang=10);a.m(kotak(1.2,.07,.72,.02),'batu_desa',M@T((0,0,.14)))
    a.m(bidang((-.3,.06,-.16),(.6,0,0),(0,.76,0),2,2),'polos',M,uv=pal('arang'),ang=0)
    for i in range(4): a.m(tabung([(-.2+.05*i,.10+.05*(i%2),.05+.05*(i%3)),(.2-.03*i,.13+.05*(i//2),.0+.06*(i%2))],.042,7),'balok',M,rona=(.4,.3,.25))
    a.m(ubah(bola(.17,9,5,.35),T((0,.11,.04))),M=M,mat='pendar',rona=(1.,.38,.08),emit=dict(c=[1.,.35,.08],e=6.),ang=60)
    q=(M@np.array([0,.34,.05,1]))[:3];a.nyala(q,.46*s,(1.,.52,.17));a.nyala(q+[.1,-.06,.03],.32*s,(1.,.6,.22));a.nyala(q+[-.1,-.07,.02],.30*s,(1.,.55,.18));a.cahaya_halo(q,2.0*s,(.34,.17,.06));a.titik((M@np.array([0,.40,.22,1]))[:3],HANGAT,60,.15)
    lilin(a,(M@np.array([-.38,.96,.12,1]))[:3],2,.05);a.barang('brass_vase_01',(M@np.array([.36,.96,.10,1]))[:3],0,.7)
def pintu_keluar(a,x,z):
    """ambang pintu: anak tangga batu, cahaya siang masuk dari luar"""
    a.m(kotak(1.0,.05,.95,.02),'batu_desa',T((x+.5,-.045,z+.5)));M,w=dinding((x+1,z+1.02),(x,z+1.02));V,F=bidang((0,0,0),(1,0,0),(0,2.0,0),6,8);k=np.clip(1-np.hypot((V[:,0]-.5)/.75,(V[:,1]-.7)/1.5),0,1)[:,None];a.m((V,F),M=M,mat='pendar',rona=np.array([.45,.42,.34])*(1-k)+np.array([1.,.97,.86])*k,emit=dict(c=list(SIANG),e=5.),ang=0,uv=np.zeros((len(F),3,2)))
    for A,B in(((x,z+1.02),(x,z)),((x+1,z),(x+1,z+1.02))): M,w=dinding(A,B);a.m(bidang((0,0,0),(w,0,0),(0,2.0,0),2,3),'batu_desa',M,ang=0)
    for q in((x-.04,z-.02),(x+1.04,z-.02)): kayu(a,(q[0],0,q[1]),(q[0],2.1,q[1]),.075)
    kayu(a,(x-.15,2.1,z-.02),(x+1.15,2.1,z-.02),.09);karpet(a,x+.12,x+.88,z-.62,z-.12,'karpet2',.010) if False else None
def papan_nama(a,x,z,w=2.7,y=2.12):
    a.m(kotak(w,.36,.06,.02),'papan',T((x,y-.18,z)),rona=(.45,.34,.26));
    for s in(-1,1): rantai(a,(x+s*w*.4,y+.18,z),(x+s*w*.4,y+.42,z),3)
def ruang(nama,rows,jend,lantai='lantai_kayu',plester=(1,1,1),lap_dinding='plester',permadani=True,luar=0.):
    a=Adegan(nama);R=peta(rows);W=len(R[0]);H=len(R);a.R=R
    lantai_petak(a,[''.join('.' if c!='H' else ' ' for c in r) for r in R],'.',lantai)
    D=R[H-1].index('D');x1,z1=W-1,H-1
    kw=dict(rona=plester,plester=lap_dinding)
    a.K=dinding_rumah(a,(1,1),(x1,1),jend.get('u',()),**kw)[0]
    a.Kb=dinding_rumah(a,(1,z1),(1,1),jend.get('b',()),**kw)[0];a.Kt=dinding_rumah(a,(x1,1),(x1,z1),jend.get('t',()),**kw)[0]
    dinding_rumah(a,(x1,z1),(D+1,z1),jend.get('s1',()),siku=False,**kw);dinding_rumah(a,(D,z1),(1,z1),jend.get('s2',()),siku=False,**kw)
    pintu_keluar(a,D,H-1)
    # atap (hanya menghalangi cahaya saat panggang, tidak ikut permainan)
    a.m(bidang((-1,HD+.02,H+1),(W+2,0,0),(0,0,-(H+2)),1,1),'plester',mat='halang',rona=(.8,.75,.65),ang=0)
    for vf in(bidang((.90,2.02,0),(0,0,H),(0,.6,0),1,1),bidang((W-.90,2.02,0),(0,0,H),(0,.6,0),1,1),bidang((0,2.02,H-.90),(W,0,0),(0,.6,0),1,1),bidang((0,2.02,.90),(W,0,0),(0,.6,0),1,1)): a.m(vf,'plester',mat='halang',ang=0)
    # matahari dari timur-selatan lewat jendela barat? -> dari barat ke dalam
    a.surya((.72,-.60,-.18),SIANG,11.,.02);a.surya((-.05,-.55,-.83),SIANG,3.,.04)
    for j in jend.get('b',()): sinar_jendela(a,(1,z1),(1,1),j,(.72,-.60,-.18))
    for s_,pp in(((.3,.8),(W/2,2.35,3.4)),((.3,.8),(W/2,2.35,5.4))): a.titik(pp,(1.,.88,.74),44,.5,False)
    if permadani:
        V,F=bidang((W/2-1.35,.008,6.15),(2.7,0,0),(0,0,-1.55),1,1);uv=np.array([[0,1],[0,0],[1,1],[1,0]],float);a.m((V,F),'karpet2',mat='lantai',uv=uv[F],N=np.broadcast_to(np.array([0,1.,0]),(len(F),3,3)))
    papan_nama(a,W/2,1.12)
    a.meta.update(kotak=[1,0,1,x1,2.6,z1],papan=[W/2,1.12],ukuran=[W,H]);a.meta['_lampu_arah']=[((-3,4,(z1-j)+1.),120.) for j in jend.get('b',())];return a
def toko_ramuan():
    a=ruang('toko_ramuan','TOKO_ROWS',dict(b=(2.1,4.6),t=(4.0,)),plester=(.95,1.,.9));r=a.rng
    for x in range(1,8):
        M,Y=rak(a,x+.5,1.27,0)
        for i,y in enumerate(Y):
            for k in range(5):
                q=(-.36+.18*k,y,.02+r.uniform(-.04,.04));u=r.random()
                if u<.66: botol(a,M,q,CW[int(r.integers(6))],r.uniform(.95,1.25),int(r.integers(3)),r.uniform(.45,.8))
                elif u<.88: toples(a,M,q,['kertas','sayur','daging','kain_ungu','jerami'][int(r.integers(5))],1.05)
        if x in(2,6): a.titik((x+.5,1.0,1.75),(.65,.8,1.),4,.2)
    M=meja_kasir(a,1,8,3.5);b=a.barang
    for x,c in((-2.6,0),(-2.4,1),(-2.2,2),(2.3,3),(2.5,4)): botol(a,M,(x,0,r.uniform(-.1,.1)),CW[c],1.35,c%3,.8)
    b('book_encyclopedia_set_01',(6.9,.53,3.42),.3,.9);b('vintage_oil_lamp',(2.75,.53,3.4),0,.62);a.titik((2.75,.95,3.4),HANGAT,16,.08);a.nyala((2.75,.745,3.4),.07,(1.,.75,.4))
    # lumpang & timbangan kuningan
    a.m(putar([(.04,0),(.075,.01),(.085,.09),(.075,.09),(.06,.03),(0,.025)],12),'batu_halus',M@T((.75,0,.02)),ang=50);a.m(tabung([(.75,.05,.02),(.84,.17,.05)],.014,6),'balok',M)
    a.m(putar([(.07,0),(.02,.02),(.013,.26),(.0001,.30)],10),'emas',M@T((-.75,0,0)),ang=50);a.m(tabung([(-.97,.25,0),(-.53,.25,0)],.009,5),'emas',M)
    for s in(-.97,-.53): a.m(putar([(.0001,.055),(.05,.06),(.075,.085)],10),'emas',M@T((s,0,0)),ang=50);[a.m(tabung([(s+.07*math.cos(t),.085,.07*math.sin(t)),(s,.25,0)],.003,3),'emas',M) for t in(0,2.1,4.2)]
    # tong + kuali ramuan
    for x,z in((1.5,5.5),(7.5,5.5)): b('wine_barrel_01',(x,0,z),r.uniform(0,6),1.35)
    b('wicker_basket_02',(1.42,0,4.62),1,1.35);b('potted_plant_02',(7.52,.66,5.5),0,.85);b('wicker_basket_01',(1.5,.66,5.5),.6,1.35)
    a.m(putar([(.02,.10),(.16,.12),(.24,.24),(.23,.36),(.26,.40),(.22,.40),(.19,.33)],16),'besi',T((7.45,0,4.55)),ang=50);a.m(putar([(.21,.345),(.10,.352),(.0001,.355)],12),M=T((7.45,0,4.55)),mat='pendar',rona=(.25,1.,.45),emit=dict(c=[.2,1.,.4],e=3.),ang=60);a.titik((7.45,.62,4.55),(.25,1.,.45),6,.1);a.cahaya_halo((7.45,.45,4.55),.9,(.05,.22,.09))
    tanaman_gantung(a,a.Kt,.3,2.1,2.25,6);tanaman_gantung(a,a.Kb,3.2,5.0,2.25,0) if False else None
    lentera(a,(1.35,1.72,3.6),18,.45);lentera(a,(7.65,1.72,5.0),18,.45);return a
def rumah_makan():
    a=ruang('rumah_makan','MAKAN_ROWS',dict(b=(2.0,4.6),t=(1.5,4.0)),plester=(1.04,.96,.84));r=a.rng;b=a.barang
    perapian(a,(4.5,0,1.24),0,1.1);a.barang('brass_pot_02',(4.5,.30,1.42),0,1.0)
    for x in(1.5,2.5,6.5,7.5):
        M,Y=rak(a,x,1.27,0)
        for i,y in enumerate(Y):
            for k in range(4):
                q=(-.33+.22*k,y,.0);u=r.integers(6);p=(M@np.r_[q,1])[:3]
                if u==0: toples(a,M,q,['jerami','kertas','daging'][int(r.integers(3))],1.1)
                elif u==1: warna(a,ubah(bola(.085,9,6,.62),T((q[0],q[1]+.05,q[2]))),'roti',M,ang=70)
                elif u==2: b('ceramic_pot',p,r.uniform(0,6),.58)
                elif u==3: b('wooden_bowl_01',p,0,.95);b('food_apple_01',p+[.02,.03,0],0,1.1);b('food_apple_01',p+[-.05,.03,.02],1,1.1)
                elif u==4: warna(a,putar([(.085,0),(.09,.01),(.09,.06),(.085,.07),(.0001,.07)],14),'keju',M@T(q),ang=40)
                else: a.m(putar([(.055,0),(.075,.05),(.06,.13),(.04,.17),(.05,.20)],10),'polos',M@T(q),uv=pal('kulit'),ang=60)
    for x in(3.5,5.5):
        b('wine_barrel_01',(x,0,1.35),r.uniform(0,6),1.15);b('jug_01' if False else 'brass_pot_01',(x,.57,1.35),0,1.1)
    M=meja_kasir(a,1,8,3.5)
    b('wooden_cutting_board',(2.2,.53,3.5),.2,1.2);b('sweet_potato',(2.15,.55,3.48),1,1.5);b('yellow_onion',(2.32,.55,3.55),1,1.4);b('ornate_medieval_dagger',(2.05,.56,3.6),1.4,1.,R=roty(1.2)@rotx(math.pi/2))
    for i in range(3): warna(a,ubah(bola(.10,10,6,.62),T((3.35+.17*i,.60,3.5+.05*(i%2)),i)),'roti',ang=70)
    b('brass_pot_01',(4.5,.53,3.45),0,1.5);b('brass_goblets',(5.5,.53,3.5),.4,1.);b('carved_wooden_plate',(6.4,.53,3.5),0,1.5);b('food_pears_asian_01',(6.36,.55,3.5),0,1.2);b('food_pomegranate_01',(6.5,.55,3.52),0,1.1);lilin(a,(7.3,.53,3.45),3,.08,9.)
    for x in(2.5,3.5,5.5,6.5):
        meja_bundar(a,(x,0,5.5))
        for t in(.4,2.5,4.4): q=t+r.uniform(-.3,.3);b('wooden_stool_01',(x+math.sin(q)*.40,0,5.5+math.cos(q)*.40),r.uniform(0,6),1.05)
    for i in range(7): x=1.6+i*.95; warna(a,tabung([(x,2.30,1.16),(x,2.12,1.17),(x+.01,1.93,1.17)],.035,6,[.4,1.1,.9]),['daging','jerami','sayur'][i%3],ang=60) if abs(x-4.5)>.7 else None
    lentera(a,(1.4,1.72,5.2),20,.45);lentera(a,(7.6,1.72,5.2),20,.45);return a
def rumah_sehat():
    a=ruang('rumah_sehat','SEHAT_ROWS',dict(b=(2.0,4.6),t=(1.6,4.0),u=(3.5,)),lantai='lantai_kayu2',plester=(1.12,1.14,1.10));r=a.rng;b=a.barang
    for x in(1.5,2.5,6.5,7.5): ranjang(a,(x,0,1.55),0,'kain_biru' if x<4 else 'kain_hijau')
    for x in(2.0,7.0): a.m(kotak(.03,1.6,1.0,.008),'balok',T((x,0,1.5)),rona=(.7,.6,.5)) if False else None
    # tirai sekat
    for x in(3.05,5.95):
        z=np.linspace(1.05,2.1,16);V=np.array([[x+.035*math.sin(k*17),y,k] for k in z for y in(.12,1.9)]);F=kisi(15,1);a.m((V,F),'kain',rona=(1.5,1.6,1.6),ang=70);a.m((V,F[:,::-1]),'kain',rona=(1.5,1.6,1.6),ang=70);a.m(tabung([(x,1.92,1.0),(x,1.92,2.15)],.015,5),'besi')
    b('GothicCommode_01',(4.5,0,1.24),0,1.15,rona=(1.3,1.2,1.1))
    for i in range(4): botol(a,T((4.2+.2*i,.80,1.24)),(0,0,0),CW[(1,2,5,0)[i]],1.1,i%3,.7)
    M=meja_kasir(a,1,8,3.5,r=(1.0,.92,.8))
    b('potted_plant_04',(7.2,.53,3.5),0,1.7);b('ceramic_pot',(2.0,.53,3.45),0,.8);b('book_encyclopedia_set_01',(2.7,.53,3.42),.2,.8)
    a.m(putar([(.04,0),(.075,.01),(.085,.09),(.075,.09),(.06,.03),(0,.025)],12),'batu_halus',M@T((-.6,0,.02)),ang=50,rona=(1.8,1.8,1.7));a.m(tabung([(-.6,.05,.02),(-.51,.17,.05)],.014,6),'balok',M)
    for i in range(4): a.m(ubah(putar([(.0001,0),(.045,0),(.045,.09),(.0001,.09)],10),T((.55+.11*i,.0 if i<3 else .09,.04*(i%2)))),'kain',M,rona=(1.7,1.7,1.65),ang=40)
    for i in range(3): botol(a,M,(1.3+.17*i,0,.05),CW[(0,2,1)[i]],1.3,i,.8)
    b('potted_plant_01',(1.5,0,5.5),0,1.25);b('potted_plant_02',(7.5,0,5.5),1,1.55);b('calathea' if False else 'potted_plant_04',(7.55,0,4.6),0,2.2)
    tanaman_gantung(a,a.Kt,.25,1.0,2.3,3);tanaman_gantung(a,a.Kb,.2,1.35,2.3,4)
    b('painted_wooden_bench',(1.42,0,4.5),math.pi/2,1.05);b('wicker_basket_01',(7.6,0,5.0),1,1.)
    lentera(a,(1.35,1.75,3.0),16,.4);lentera(a,(7.65,1.75,3.0),16,.4);return a
def toko_peralatan():
    a=ruang('toko_peralatan','ALAT_ROWS',dict(b=(2.1,4.6),t=(4.2,)),plester=(.82,.78,.72));r=a.rng;b=a.barang
    # dinding belakang: papan pajang senjata + rak zirah
    a.m(kotak(6.9,1.6,.05,.01,.8),'papan',T((4.5,.72,1.06)),rona=(.5,.4,.32))
    L=[('antique_estoc',1.05,0),('ornate_war_hammer',2.2,0),('kite_shield',.95,0),('wooden_axe',2.4,1),('antique_estoc',1.05,0),('kite_shield',.95,0),('ornate_medieval_mace',2.4,0),('wooden_handle_saber',1.55,1),('kite_shield',.95,0),('picke_dirty_01',1.35,0),('antique_estoc',1.05,0)]
    for i,(n,s,q) in enumerate(L): x=1.45+i*.61;b(n,(x,.98 if n!='kite_shield' else 1.10,1.17),0,1.,R=(roty(math.pi/2) if q else np.eye(3))*s)
    for x in(1.5,2.5,3.5,5.5,6.5,7.5):
        M=T((x,0,1.35));a.m(kotak(.94,.34,.5,.015),'papan',M,rona=(.62,.5,.4));a.m(kotak(1.,.05,.56,.012),'balok',M@T((0,.34,0)));y=.39;k=int(x*2)%3
        if k==0:
            for s in(-.25,.22): helm(a,(x+s,y,1.36),1.)
        elif k==1: b('wooden_crate_01',(x,y,1.35),.1,1.2);[a.m(kotak(.34,.03,.05,.006),'baja',T((x-.02+.05*j,y+.24+.03*(j%2),1.33+.03*j),.2*j)) for j in range(4)]
        else: b('ornate_medieval_dagger',(x-.2,y+.015,1.4),0,1.3,R=roty(.6)@rotx(math.pi/2)*1.3);b('ornate_medieval_dagger',(x+.1,y+.015,1.35),0,1.3,R=roty(.9)@rotx(math.pi/2)*1.3)
    M=meja_kasir(a,1,8,3.5,r=(.6,.52,.46))
    b('antique_estoc',(2.6,.56,3.5),0,1.,R=roty(math.pi/2)@rotx(math.pi/2)*.95);helm(a,(3.6,.53,3.45),1.);b('cross_pein_hammer',(5.4,.55,3.5),0,1.,R=roty(.7)@rotx(math.pi/2)*2.2);b('wooden_axe',(6.6,.56,3.5),0,1.,R=roty(1.3)@rotx(math.pi/2)*2.);lilin(a,(7.5,.53,3.4),3,.07,8.)
    landasan(a,(4.5,.0,2.0-.55),0,1.) if False else None
    for x in(1.5,7.5): zirah(a,(x,0,5.5),math.pi/2 if x<4 else -math.pi/2)
    b('wine_barrel_01',(1.45,0,4.5),0,1.0)
    for i in range(4): Q=T((1.45+.07*math.sin(i*1.6),.12,4.5+.07*math.cos(i*1.6)),R=roty(i*1.6)@rotx(.13)@rotz(math.pi));b('antique_estoc',Q[:3,3]+[0,.95,0],0,1.,R=Q[:3,:3]*1.05)
    landasan(a,(7.35,0,4.55),.6,1.25);b('cross_pein_hammer',(7.33,.72,4.55),0,1.,R=roty(.9)@rotx(math.pi/2)*1.7)
    lentera(a,(1.35,1.75,3.3),20,.4);lentera(a,(7.65,1.75,3.3),20,.4);return a
def helm(a,p,s=1.,rona=(1,1,1)):
    M=T(p,a.rng.uniform(-.5,.5),s);a.m(putar([(.095,.0),(.10,.08),(.105,.13),(.092,.19),(.055,.235),(.0001,.25)],14),'baja',M,ang=60,rona=np.array(rona)*.9);a.m(kotak(.02,.17,.03,.005),'baja',M@T((0,.02,.105)),rona=(1.1,1.1,1.1));a.m(sapu(bundar(.010,5),[(math.sin(t)*.108,.125,math.cos(t)*.108) for t in np.linspace(0,2*math.pi,15)[:-1]],tutup=True),'emas',M,ang=70)
    for s_ in(-1,1): a.m(kotak(.065,.022,.01,.003),'polos',M@T((s_*.045,.095,.098),R=roty(s_*.4)),uv=pal('hitam'))
def zirah(a,p,yaw):
    """zirah lengkap di dudukan kayu"""
    M=T(p,yaw);a.m(putar([(.24,0),(.24,.05),(.06,.08),(.035,.12),(.035,.75)],10),'balok',M,ang=40)
    V,F=bintang([(.13,.52),(.165,.60),(.15,.70),(.185,.86),(.19,.96),(.13,1.05),(.07,1.07)],18,lambda t:1+.03*math.cos(2*t));V=V*np.array([1.1,1,.78]);a.m((V,F),'baja',M,ang=60)
    for k in range(3): a.m(ubah(putar([(.175+.02*k,.0),(.165+.02*k,.075)],18),np.diag([1.1,1,.8,1.])@T((0,.46-.065*k,0))),'baja',M,ang=60,rona=(.85,.85,.88))
    for s in(-1,1): a.m(ubah(bola(.095,10,6,.8),T((s*.235,1.0,0))),'baja',M,ang=60);a.m(tabung([(s*.25,.94,0),(s*.29,.78,.02),(s*.27,.60,.07)],.052,8,[1.,.9,.8]),'baja',M,ang=60,rona=(.9,.9,.92));a.m(ubah(bola(.05,8,5),T((s*.265,.55,.08))),'kain',M,rona=(.35,.24,.16),ang=60)
    a.m(sapu(bundar(.014,5),[(math.sin(t)*.19,.56,math.cos(t)*.135) for t in np.linspace(0,2*math.pi,15)[:-1]],tutup=True),'emas',M,ang=70);h=M@T((0,1.08,0));n=len(a.b);helm(a,(0,0,0),1.05)
    for q in a.b[n:]: q['P']=q['P']@h[:3,:3].T+h[:3,3];q['N']=q['N']@h[:3,:3].T
    warna(a,tabung([(0,1.33,-.02),(0,1.42,-.05),(0,1.40,-.13),(0,1.28,-.17)],.035,6,[.6,1.2,1.2,.4]),'kain_merah',M,ang=70)
def boneka(a,p,yaw):
    M=T(p,yaw);a.m(kotak(.55,.06,.12,.01),'balok',M);a.m(kotak(.12,.06,.55,.01),'balok',M);a.m(tabung([(0,0,0),(0,1.25,0)],.045,8),'balok',M,ang=50);a.m(tabung([(-.42,.88,0),(.42,.88,0)],.035,7),'balok',M,ang=50)
    V,F=bintang([(.10,.46),(.175,.54),(.185,.72),(.20,.90),(.15,1.0),(.06,1.03)],18,lambda t:1+.03*math.sin(6*t));a.m((V,F),'kain',M,ang=60,rona=(.85,.66,.36));a.m(ubah(bola(.125,12,8,1.1),T((0,1.17,0))),'kain',M,ang=60,rona=(.95,.75,.42))
    for y in(.6,.93): a.m(sapu(bundar(.014,5),[(math.sin(t)*(.185 if y<.7 else .19),y,math.cos(t)*(.185 if y<.7 else .19)) for t in np.linspace(0,2*math.pi,15)[:-1]],tutup=True),'kain',M,rona=(.4,.28,.18),ang=70)
    for rr,c,z in((.13,'kain_putih',.185),(.085,'kain_merah',.192),(.035,'kain_putih',.199)): warna(a,ubah(putar([(rr,0),(rr,.008),(.0001,.010)],16),T((0,.76,z),R=rotx(math.pi/2))),c,M,ang=40)
    for s in(-1,1): warna(a,ubah(bola(.07,8,5,1.3),T((s*.40,.88,0))),'jerami',M,ang=60)
def panji_desa(a,M,merah=True,w=.6,h=1.2):
    nu,nv=8,8;u,v=np.meshgrid(np.linspace(0,1,nu+1),np.linspace(0,1,nv+1),indexing='ij');u=u.ravel();v=v.ravel();F=kisi(nu,nv)[:,::-1]
    f=lambda ww,hh,y0,z:np.stack([(u-.5)*ww,y0-(v*hh+.14*(1-np.abs(u-.5)*2)*np.clip((v-.8)*5,0,1)),z+.04*np.sin(u*9.4+v*1.5)*v],1)
    warna(a,(f(w,h,0,.05),F),'emas' if False else 'kaca_kuning',M,ang=80,rona=(.55,.5,.42));warna(a,(f(w-.07,h-.05,-.01,.057),F),'kain_merah' if merah else 'kain_biru',M,ang=80);warna(a,ubah(putar([(.15,0),(.15,.006),(.0001,.008)],20),M@T((0,-h*.42,.085),R=rotx(math.pi/2))),'kaca_kuning',ang=40,rona=(.55,.5,.42));warna(a,ubah(putar([(.11,0),(.11,.006),(.0001,.008)],20),M@T((0,-h*.42,.092),R=rotx(math.pi/2))),'kain_putih',ang=40)
    for s in(-1,1): a.m(kotak(.02,.22,.008,.002),'baja',M@T((0,-h*.42-.08,.104),R=rotz(s*.7)@np.eye(3)),rona=(.6,.6,.65))
    a.m(tabung([(-w*.58,.0,.05),(w*.58,.0,.05)],.02,6),'emas',M,ang=60)
def aula_pelatihan():
    a=ruang('aula_pelatihan','AULA_ROWS',dict(b=(2.0,4.4),t=(1.6,4.0),u=(2.0,7.0)),lantai='lantai_kayu',plester=(.95,.94,.96),permadani=False);r=a.rng;b=a.barang
    for i,x in enumerate(range(1,10)):
        if i%2==0: rak_senjata(a,(x+.5,0,1.25),0,5,.82)
        else: b('kite_shield',(x+.5,.05,1.32),0,1.15,R=rotx(-.15)*1.1);helm(a,(x+.5-.3,0,1.5),1.) if i%4==1 else b('wooden_bucket_01',(x+.78,0,1.45),0,1.)
    for x,c in((3.3,True),(5.5,False),(7.7,True)): panji_desa(a,a.K@T((x-1,2.42,.07)),c)
    from istana import cakram,cincin
    for x,c in((4.0,'kain_merah'),(7.0,'kain_hijau')):
        P=T((x,0,2.6));warna(a,kotak(1.8,.035,1.55,.012,.6),c,P);a.m(kotak(1.9,.022,1.65,.008,.6),'balok',P,rona=(.8,.7,.6))
        for s in(-1,1): a.m(kotak(.03,.004,1.35,.001),'emas',P@T((s*.76,.035,0)));a.m(kotak(1.55,.004,.03,.001),'emas',P@T((0,.035,s*.66)))
    cakram(a,(5.5,4.6),1.15,.010,'kain',(.62,.48,.30),36);cincin(a,(5.5,4.6),1.15,.035,.014,'balok',36);cincin(a,(5.5,4.6),.55,.018,.014,'balok',36)
    boneka(a,(1.5,0,4.5),math.pi/2);boneka(a,(9.5,0,4.5),-math.pi/2)
    b('painted_wooden_bench',(1.4,0,6.3),math.pi/2,1.1);b('wine_barrel_01',(9.5,0,6.45),0,1.1);b('wooden_crate_01',(9.5,0,3.2),.2,1.4)
    for x,z in((1.35,3.1),(9.65,2.6),(1.35,5.7),(9.65,5.6)): lentera(a,(x,1.75,z),18,.4)
    return a
def penginapan():
    a=ruang('penginapan','INAP_ROWS',dict(b=(2.0,4.4),t=(1.6,4.0)),plester=(1.03,.95,.86));r=a.rng;b=a.barang
    b('vintage_cabinet_01',(2.1,0,1.28),0,1.15);b('GothicCabinet_01',(7.2,0,1.36),0,1.05)
    M,Y=rak(a,3.6,1.27,0,1.1)
    for y in Y: buku(a,M,(-.45,y,0),6);buku(a,M,(.05,y,0),4);toples(a,M,(.40,y,0),'kertas')
    M,Y=rak(a,5.6,1.27,0,1.3)
    for i,y in enumerate(Y):
        for k in range(5): p=(M@np.array([-.5+.25*k,y,0,1]))[:3];b(['brass_vase_01','ceramic_pot','antique_ceramic_vase_01','wooden_candlestick','brass_goblets'][int(r.integers(5))],p,r.uniform(0,6),.62)
    b('fancy_picture_frame_01',(4.6,1.75,1.10),0,1.5)
    # papan kunci
    a.m(kotak(.55,.4,.04,.01),'papan',T((4.6,1.18,1.08)),rona=(.6,.48,.38));[a.m(tabung([(4.42+.12*(i%4),1.48-.17*(i//4),1.12),(4.42+.12*(i%4),1.38-.17*(i//4),1.13)],.010,5),'emas') for i in range(8)]
    M=meja_kasir(a,1,8,3.5);b('brass_candleholders',(6.6,.53,3.5),0,.75);a.titik((6.6,.98,3.5),HANGAT,14,.1);b('book_encyclopedia_set_01',(2.2,.53,3.42),.1,.9)
    warna(a,kotak(.34,.025,.24,.004),'kertas',T((4.1,.53,3.5),.1));warna(a,kotak(.36,.02,.26,.004),'kulit',T((4.1,.515,3.5),.1));a.m(putar([(.05,0),(.045,.03),(.02,.06),(.008,.09)],10),'emas',T((4.9,.53,3.5)),ang=50);b('antique_ceramic_vase_01',(3.1,.53,3.45),0,.9)
    for x,c in((1.5,'kain_merah'),(7.5,'kain_ungu')): ranjang(a,(x,0,5.5),0,c)
    for x in(3.5,5.5):
        meja_bundar(a,(x,0,5.5));[b('wooden_stool_01',(x+math.sin(t)*.40,0,5.5+math.cos(t)*.40),t,1.05) for t in(.5,2.7,4.6)]
    b('GothicCommode_01',(1.32,0,4.6),math.pi/2,.8);lilin(a,(1.32,.56,4.6),2,.05,7.);b('wicker_basket_02',(7.6,0,4.55),0,1.3);b('potted_plant_01',(7.6,0,6.5),0,.95)
    lentera(a,(1.35,1.75,3.2),18,.4);lentera(a,(7.65,1.75,3.2),18,.4);return a
def rumah_pemain():
    a=ruang('rumah_pemain','RUMAH_ROWS',dict(b=(2.6,4.6),t=(2.0,4.2)),plester=(1.05,1.,.9));r=a.rng;b=a.barang
    ranjang(a,(1.5,0,1.52),0,'kain_hijau');perapian(a,(3.5,0,1.26),0,1.05);b('GothicCabinet_01',(5.55,0,1.36),0,1.0)
    M,Y=rak(a,6.5,1.27,0,.9)
    for y in Y: buku(a,M,(-.36,y,0),5);b(['brass_vase_01','ceramic_pot','wooden_candlestick','antique_ceramic_vase_01'][int(r.integers(4))],(6.72,y,1.28),0,.6)
    b('potted_plant_02',(7.5,0,1.5),0,1.5);b('potted_plant_01',(1.5,0,5.5),1,1.15)
    b('fancy_picture_frame_01',(2.45,1.72,1.10),0,1.3);b('kite_shield',(3.5,1.55,1.24),0,.75);b('antique_estoc',(4.6,1.2,1.12),0,.95)
    meja_bundar(a,(3.5,0,3.5));[b('wooden_stool_01',(3.5+math.sin(t)*.42,0,3.5+math.cos(t)*.42),t,1.05) for t in(.9,3.3,5.2)]
    b('WoodenChair_01',(7.45,0,3.2),-math.pi/2,.8,rona=(1.3,1.2,1.1));b('spinning_wheel_01',(7.4,0,5.3),-.6,1.05,rona=(1.3,1.2,1.1));b('wooden_crate_01',(7.45,0,6.4),.1,1.4);b('wicker_basket_02',(1.4,0,4.4),0,1.4);b('treasure_chest',(1.5,0,2.55),math.pi/2,.8)
    lentera(a,(7.65,1.75,2.4),18,.4);lentera(a,(1.35,1.75,3.6),18,.4);return a
SEMUA=['toko_ramuan','rumah_makan','rumah_sehat','toko_peralatan','aula_pelatihan','penginapan','rumah_pemain']
if __name__=='__main__':
    q=sys.argv[1:];c='cepat' in q;q=[x for x in q if x in SEMUA] or SEMUA
    for n in q:
        print('==',n,flush=True);a=globals()[n]();R=a.R;a.selesai([1,1,len(R[0])-2,len(R)-1],48 if c else 96,(.02,.02,.022),24 if c else 80,24 if c else 80,30.,(len(R[0])/2,1.1,4.2))
