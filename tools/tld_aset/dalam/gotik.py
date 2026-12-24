"""Perlengkapan gotik Istana Kegelapan & Ruang Takhta."""
from dasar import *
UNGU=(.60,.34,1.);MERAH=(1.,.32,.07);LILIN=(1.,.58,.24);EMASW=(1,1,1)
def lengkung_y(x,w,spr,k=1.15):
    R=w*k;c=w/2-R;return spr+np.sqrt(np.maximum(0,R*R-(np.abs(x)-c)**2))
def dinding_lubang(w,H,lub,seg=.6,y0=0.):
    """muka dinding z=0 (x 0..w) dengan lubang lanset: lub=[(xc,lebar,ambang,kaki_lengkung,k)]"""
    xs=set(np.round(np.linspace(0,w,max(1,int(round(w/seg)))+1),4))
    for xc,l,am,sp,k in lub:
        xs={x for x in xs if not(xc-l/2-.08<x<xc+l/2+.08)}|set(np.round(xc+l/2*np.sin(np.linspace(-math.pi/2,math.pi/2,11)),4))
    xs=sorted(xs);L=[]
    def kolom(a,b,ya0,yb0,ya1,yb1):
        n=max(1,int(round((max(ya1,yb1)-min(ya0,yb0))/seg)));t=np.linspace(0,1,n+1)
        V=np.concatenate([np.stack([np.full(n+1,a),ya0+(ya1-ya0)*t,np.zeros(n+1)],1),np.stack([np.full(n+1,b),yb0+(yb1-yb0)*t,np.zeros(n+1)],1)]);L.append((V,kisi(1,n)))
    for a,b in zip(xs[:-1],xs[1:]):
        m=(a+b)/2;h=[q for q in lub if abs(m-q[0])<q[1]/2]
        if not h: kolom(a,b,y0,y0,H,H)
        else:
            xc,l,am,sp,k=h[0]
            if am>y0+.01: kolom(a,b,y0,y0,am,am)
            ya,yb=(float(lengkung_y(v-xc,l,sp,k)) for v in(a,b)); kolom(a,b,ya,yb,H,H)
    return arahkan(gabung(L),(0,0,1))
def garis_lubang(xc,l,am,sp,k,n=7): p=lanset(l,sp,n,k,xc);return np.concatenate([[[xc-l/2,am]],p,[[xc+l/2,am]]])
def kusen(xc,l,am,sp,k,dep=.34,buka=.12):
    """dinding lubang miring dari muka ke kaca"""
    A=garis_lubang(xc,l,am,sp,k);B=garis_lubang(xc,l-buka*2,am+buka,sp,k)
    A=np.vstack([A,A[:1]]);B=np.vstack([B,B[:1]]);n=len(A);V=np.concatenate([np.c_[A,np.zeros(n)],np.c_[B,np.full(n,-dep)]])
    i=np.arange(n-1);F=np.concatenate([np.stack([i,i+1,i+n+1],1),np.stack([i,i+n+1,i+n],1)]);c=np.array([xc,(am+sp)/2+.2,-dep/2]);return arahkan((V,F),lambda q:c-q)
def kaca_lanset(xc,l,am,sp,k,z,u0,u1,m=10):
    xs=np.linspace(-l/2,l/2,m+1);top=lengkung_y(xs,l,sp,k);yy=am+(top.max()-am)
    V=np.concatenate([np.c_[xc+xs,np.full(m+1,am),np.full(m+1,z)],np.c_[xc+xs,top,np.full(m+1,z)]]);i=np.arange(m);F=np.concatenate([np.stack([i,i+1,i+m+2],1),np.stack([i,i+m+2,i+m+1],1)])
    uv=np.stack([u0+(V[:,0]-xc+l/2)/l*(u1-u0),1-(V[:,1]-am)/(top.max()-am)],1);return (V,F),uv[F]
def lilin(a,p,n=5,sebar=.16,cahaya=.0,warna=LILIN,api=(1,.72,.35),t=(.10,.26)):
    r=a.rng
    for i in range(n):
        q=np.array(p,float)+np.array([r.normal()*sebar*.6,0,r.normal()*sebar*.6]);h=r.uniform(*t);w=r.uniform(.022,.034)
        a.m(putar([(w*1.5,0),(w*1.25,.012),(w,.03),(w*.96,h),(w*.6,h+.006),(0,h-.004)],6),'polos',T(q,r.uniform(0,6)),uv=pal('lilin',r),mat='larik',rona=(1.15,1.05,.95))
        a.nyala(q+np.array([0,h+.05,0]),.085,api)
    if cahaya>0: a.titik(np.array(p)+np.array([0,.34,0]),warna,cahaya,.05)
from tekstur import PAL
_P=[x.split()[0] for x in PAL]
def pal(n,r=None):
    """titik uv di palet lapis 'polos' (lembar 1024x512 diregang ke 1024x1024)"""
    y,x=divmod(_P.index(n),8);d=r.uniform(-.03,.03,2) if r is not None else (0,0);return np.array([(x+.5)/8+d[0],(y+.5)/4+d[1]*2])
def warna(a,vf,nama,M=None,ang=32,rona=(1,1,1),sk=None,**kw):
    """mesh berwarna palet, uv berderau halus di dalam sel"""
    V,F=vf;u=uv_kotak(V,F,1.);u=(u-u.mean((0,1)));sp=max(1e-6,np.abs(u).max());u=u/sp*min(sp*.5,.42);y,x=divmod(_P.index(nama),8)
    u=u*np.array([1/8,1/4])+np.array([(x+.5)/8,(y+.5)/4]);a.m(vf,'polos',M,uv=u,ang=ang,rona=rona,**kw)
def pilar(a,x,z,kaki=3.9,rr=.31,cincin=True,atas=True):
    M=T((x,0,z));O=T((x,0,z),math.pi/8)
    okt=lambda t:math.cos(math.pi/8)/math.cos((t+math.pi/8)%(math.pi/4)-math.pi/8)*1.0
    a.m(bintang([(.60,0),(.60,.10),(.60,.20),(.55,.25),(.55,.32),(.55,.40),(.50,.47),(.46,.50),(.46,.56),(.40,.62),(.36,.66)],32,okt),'batu_halus',M,ang=20)
    ys=np.linspace(.64,kaki,7);lk=lambda t:1+.17*abs(math.cos(4*t))**.55-.05
    a.m(bintang([(rr,y) for y in ys],32,lk),'batu_halus',M,ang=50,rona=(.95,.95,1.0))
    if cincin:
        for y in(1.35,2.75): a.m(putar([(rr*1.10,y-.05),(rr*1.27,y-.02),(rr*1.27,y+.02),(rr*1.10,y+.05)],16),'emas',M,ang=50)
    if atas:
        a.m(putar([(.33,kaki-.04),(.39,kaki),(.36,kaki+.05),(.42,kaki+.2),(.56,kaki+.38),(.60,kaki+.42),(.60,kaki+.52),(.54,kaki+.56)],8),'batu_halus',O,ang=25)
        for i in range(8):
            t=i*math.pi/4;d=np.array([math.sin(t),0,math.cos(t)]);p=np.array([x,kaki,z])
            a.m(tabung([p+d*.36+[0,.04,0],p+d*.44+[0,.18,0],p+d*.56+[0,.27,0],p+d*.60+[0,.20,0]],.035,5,[1.2,1,.9,1.3]),'emas',ang=60)
def rusuk(a,A,B,kaki,k=1.0,r=.13,n=9,lap='batu_halus',y_puncak=None):
    """busur runcing dari (x,z) A ke B"""
    A=np.array(A,float);B=np.array(B,float);d=B-A;w=np.linalg.norm(d);p=lanset(w,kaki,n,k,w/2)
    if y_puncak: p[:,1]=kaki+(p[:,1]-kaki)*(y_puncak-kaki)/(p[:,1].max()-kaki)
    Q=np.stack([A[0]+d[0]*p[:,0]/w,p[:,1],A[1]+d[1]*p[:,0]/w],1);s=np.array([-d[1],0,d[0]])/w
    a.m(sapu([(-r,.0),(-r*.55,-r*1.1),(0,-r*1.7),(r*.55,-r*1.1),(r,0),(r,r*.6),(-r,r*.6)],Q,up=np.array([0,1.,0]) if False else _atas(Q,s)),lap,ang=30)
def _atas(Q,s):
    t=np.gradient(Q,axis=0);t/=np.linalg.norm(t,axis=1,keepdims=True);u=np.cross(np.broadcast_to(s,t.shape),t);u*=np.where((u[:,1:2]).mean()<0,-1,1);return u
def bay_jendela(a,A,B,H=6.6,ambang=1.25,kaki=3.35,kaca='kaca',sinar=0.,terang=2.2,lebar=1.06,plin=True,emas=True):
    """satu ruas dinding 3 m dengan jendela lanset kembar + mata bundar"""
    M,w=dinding(A,B);c=w/2;k=1.2;lub=[(c-lebar/2-.09,lebar,ambang,kaki,k),(c+lebar/2+.09,lebar,ambang,kaki,k)]
    a.m(dinding_lubang(w,H,lub),'batu_gotik',M,ang=5,acak=False)
    for i,q in enumerate(lub):
        a.m(kusen(*q),'batu_halus',M,ang=30)
        p=garis_lubang(*q);a.m(sapu(bundar(.055,6),np.c_[p,np.full(len(p),.015)],up=(0,0,1)),'batu_halus',M,ang=60)
        vf,uv=kaca_lanset(q[0],lebar-.22,ambang+.11,kaki,k,-.33,.5*i,.5*i+.5);a.m(vf,M=M,uv=uv,mat=kaca,emit=dict(tex=kaca+'_a',e=terang,tembus=1),ang=0)
    # busur besar pembingkai
    p=garis_lubang(c,2*lebar+.62,ambang-.25,kaki-.15,.98,9);a.m(sapu([(-.08,-.02),(.08,-.02),(.08,.07),(0,.13),(-.08,.07)],np.c_[p,np.zeros(len(p))],up=(0,0,1)),'batu_halus',M,ang=40)
    a.m(kotak(2*lebar+.8,.12,.24,.03),'batu_halus',M@T((c,ambang-.30,.06)))
    if plin: plint(a,M,w)
    cornis(a,M,w,H)
def plint(a,M,w,t=.5):
    n=max(1,int(w/.75));P=[(0,0),(.16,0),(.16,t*.55),(.10,t*.68),(.10,t*.9),(.02,t),(0,t)]
    xs=np.linspace(0,w,n+1);V=np.array([[x,y,z] for x in xs for z,y in P[1:6]]);a.m(arahkan((V,kisi(n,4)),(0,.4,1)),'batu_halus',M,ang=15)
def cornis(a,M,w,y,d=.16):
    n=max(1,int(w/1.5));P=[(0,-.34),(.05,-.30),(.05,-.2),(d,-.08),(d,0),(0,.04)];xs=np.linspace(0,w,n+1);V=np.array([[x,y+b,c] for x in xs for c,b in P]);a.m(arahkan((V,kisi(n,5)),(0,-.3,1)),'batu_halus',M,ang=15)
def pilaster(a,x,z,n,H,kaki=4.2):
    """pilar setengah menempel dinding; n = arah ke dalam (nx,nz)"""
    yaw=math.atan2(n[0],n[1]);M=T((x,0,z),yaw)
    a.m(kotak(.92,.52,.42,.04),'batu_halus',M@T((0,0,.12)));a.m(kotak(.78,.16,.34,.04),'batu_halus',M@T((0,.52,.12)))
    a.m(putar([(.13,y) for y in np.linspace(.66,kaki,6)],8,-math.pi/2,math.pi/2),'batu_halus',M@T((0,0,.17)),ang=50)
    for s in(-1,1): a.m(putar([(.09,y) for y in np.linspace(.66,kaki,6)],6,-math.pi/2,math.pi/2),'batu_halus',M@T((s*.24,0,.06)),ang=50)
    a.m(kotak(.7,kaki-.6,.10,.02,.8),'batu_halus',M@T((0,.62,.02)))
    a.m(putar([(.14,0),(.2,.03),(.17,.07),(.24,.22),(.36,.34),(.36,.44)],8,-math.pi/2,math.pi/2),'batu_halus',M@T((0,kaki-.02,.08)),ang=30)
def panji(a,M,w=.78,h=1.9,kiri=True,gel=.05):
    """kain panji menggantung; M: tengah atas, z ke depan"""
    nu,nv=8,9;u,v=np.meshgrid(np.linspace(0,1,nu+1),np.linspace(0,1,nv+1),indexing='ij');u=u.ravel();v=v.ravel()
    tip=np.where(True,.16*(1-np.abs(u-.5)*2),0)*np.clip((v-.8)*5,0,1)
    V=np.stack([(u-.5)*w*(1-.06*np.sin(v*3)),-(v*h+tip),.05+gel*np.sin(u*9.4+v*1.5)*v+.03*np.sin(v*5)],1)
    F=kisi(nu,nv)[:,::-1];uv=np.stack([(u*.96+.02)*.5+(0 if kiri else .5),v*.9+.01],1)
    a.m((V,F),'panji',M,uv=uv[F],ang=80);a.m((V-np.array([0,0,.012]),F[:,::-1]),'panji',M,uv=uv[F[:,::-1]],ang=80,rona=(.5,.5,.5))
    a.m(tabung([(-w*.6,.02,.05),(w*.6,.02,.05)],.026,6),'emas',M,ang=60)
    for s in(-1,1): a.m(bola(.05,7,5),'emas',M@T((s*w*.62,.02,.05)),ang=60)
def kristal(a,p,n=7,uk=.5,warna_=(.62,.30,1.),cahaya=0.,condong=.5,lebar=.18):
    r=a.rng
    for i in range(n):
        t=r.uniform(0,6.28);d=r.uniform(0,condong);h=uk*r.uniform(.45,1.)*(1.25 if i==0 else 1);w=h*lebar*r.uniform(.8,1.2)
        R=roty(t)@rotx(d if i else d*.2);q=np.array(p,float)+np.array([math.sin(t),0,math.cos(t)])*(uk*.22*r.uniform(.3,1) if i else 0)
        a.m(putar([(w*.72,-.08*h),(w,h*.62),(.0001,h)],6),M=T(q,R=R),ang=0,mat='kristal',rona=np.array(warna_)*r.uniform(.75,1.1),emit=dict(c=list(warna_),e=3.))
    if cahaya>0: a.titik(np.array(p)+np.array([0,uk*.9,0]),warna_,cahaya,.12)
def penjaga(a,p,yaw,s=1.,alas=.5):
    """patung ksatria berjubah berkerudung menggenggam pedang"""
    M=T(p,yaw,s);L='batu_halus'
    if alas>0:
        a.m(kotak(.92,alas*.35,.92,.04),L,T(p,yaw));a.m(kotak(.76,alas*.5,.76,.04),L,T(np.array(p)+[0,alas*.35,0],yaw));a.m(kotak(.86,alas*.15,.86,.03),L,T(np.array(p)+[0,alas*.85,0],yaw));M=T(np.array(p)+[0,alas,0],yaw,s)
    lip=lambda t:1+.07*math.sin(9*t)+.04*math.sin(17*t+1)
    V,F=bintang([(.40,0),(.37,.12),(.31,.5),(.27,.85),(.25,1.05),(.29,1.25),(.30,1.36),(.17,1.5),(.11,1.56)],40,lip);V=V*np.array([1.12,1,.82]);a.m((V,F),L,M,ang=60)
    # kerudung: bubut miring dengan wajah kosong
    V,F=putar([(.20,1.38),(.22,1.5),(.205,1.66),(.15,1.8),(.05,1.88),(.001,1.9)],14);c=np.array([0,1.6,0]);d=V-c;f=(d[:,2]>.06)&(np.abs(d[:,0])<.13)&(V[:,1]<1.78);V=V.copy();V[f,2]=.02;V[:,2]+=.03*(V[:,1]-1.4);a.m((V,F),L,M,ang=50)
    ov=np.array([[math.sin(t)*.12,1.6+math.cos(t)*.15,.165+.02*abs(math.sin(t))] for t in np.linspace(0,2*math.pi,13)]);a.m(sapu(bundar(.035,5),ov[:-1],up=(0,0,1),tutup=True),L,M,ang=70)
    # jubah bahu, lengan, pedang
    for x in(-1,1):
        a.m(ubah(bola(.13,9,6,.8),T((x*.27,1.36,0))),L,M,ang=60)
        a.m(tabung([(x*.29,1.34,.0),(x*.34,1.12,.10),(x*.22,.98,.27),(x*.04,.95,.34)],.085,8,[1.1,1.05,.9,.6]),L,M,ang=70)
    a.m(kotak(.075,.95,.022,.008),'baja',M@T((0,.0,.36)),rona=(.8,.8,.9));a.m(kotak(.36,.05,.05,.012),'emas',M@T((0,.93,.36)));a.m(tabung([(0,.97,.36),(0,1.14,.36)],.026,6),'besi',M);a.m(bola(.042,7,5),'emas',M@T((0,1.17,.36)))
    for x in(-1,1): a.m(bola(.014,5,3),M=M@T((x*.045,1.62,.14)),mat='pendar',rona=(.75,.35,1.),emit=dict(c=[.6,.25,1],e=8.))
def rantai(a,p,q,n=None,r=.03):
    p=np.array(p,float);q=np.array(q,float);d=q-p;l=np.linalg.norm(d);n=n or int(l/.11);t=d/l;s=np.cross(t,(0,0,1) if abs(t[2])<.9 else (1,0,0));s/=np.linalg.norm(s);u=np.cross(t,s)
    for i in range(n):
        c=p+d*(i+.5)/n;e=s if i%2 else u;h=l/n*.72;ov=[c+t*h*math.cos(x)+e*.032*math.sin(x) for x in np.linspace(0,2*math.pi,7)[:-1]];f=np.cross(t,e);a.m(sapu(bundar(.011,3),ov,up=f,tutup=True),'besi',ang=80)
def tungku_api(a,p,uk=1.,warna_=UNGU,daya=30.,api=(.75,.40,1.),kaki=True,t=1.05):
    """anglo besi berkaki tiga dengan nyala"""
    M=T(p,a.rng.uniform(0,6),uk)
    if kaki:
        for i in range(3):
            d=i*2.094;s,c=math.sin(d),math.cos(d);a.m(tabung([(s*.24,0,c*.24),(s*.10,t*.42,c*.10),(s*.07,t*.62,c*.07),(s*.17,t*.84,c*.17)],.026,5),'besi',M,ang=70)
        a.m(putar([(.09,t*.5),(.115,t*.52),(.115,t*.55),(.09,t*.57)],10),'emas',M,ang=50)
    b=t*.8 if kaki else 0
    a.m(putar([(.05,b),(.17,b+.05),(.25,b+.16),(.28,b+.24),(.30,b+.25),(.26,b+.25),(.22,b+.17),(.0,b+.15)],14),'besi',M,ang=40)
    for i in range(6): d=i*math.pi/3;a.m(putar([(.022,0),(.0001,.13)],4),'besi',M@T((math.sin(d)*.285,b+.24,math.cos(d)*.285)))
    a.m(putar([(.23,b+.17),(.12,b+.215),(.0001,b+.23)],9),M=M,mat='pendar',rona=np.array(api)*.9,emit=dict(c=list(warna_),e=6.),ang=60)
    q=np.array(p)+np.array([0,(b+.42)*uk,0]);a.nyala(q,.40*uk,api);a.nyala(q+np.array([.07,-.05,.05])*uk,.27*uk,api);a.nyala(q+np.array([-.08,-.06,-.03])*uk,.25*uk,api);a.cahaya_halo(q,1.5*uk,np.array(warna_)*.32);a.titik(q+np.array([0,.12,0]),warna_,daya,.12)
def lantai_petak(a,rows,isi,lap,y=0.,kecuali='',sk=None,rona=(1,1,1),seg=1):
    """petak-petak lantai digabung per baris (lightmap planar)"""
    L=[]
    for z,r in enumerate(rows):
        x=0
        while x<len(r):
            if r[x] in isi:
                e=x
                while e<len(r) and r[e] in isi and e-x<6: e+=1
                L.append(bidang((x,y,z+1),(e-x,0,0),(0,0,-1),1,1));x=e
            else: x+=1
    V,F=gabung(L);sk=sk or SK[lap];a.m((V,F),lap,uv=V[F][:,:,[0,2]]/sk,mat='lantai',N=np.broadcast_to(np.array([0,1.,0]),(len(F),3,3)),rona=rona)
def karpet(a,x0,x1,z0,z1,lap='karpet',y=.008,arah='z',panj=2.):
    V,F=bidang((x0,y,z1),(x1-x0,0,0),(0,0,-(z1-z0)),1,max(1,int((z1-z0)/3)));P=V[F];w=x1-x0;panj=panj*.8
    uv=np.stack([(P[:,:,0]-x0)/w,P[:,:,2]/(w*panj)],2) if arah=='z' else np.stack([(P[:,:,2]-z0)/(z1-z0),P[:,:,0]/((z1-z0)*panj)],2);a.m((V,F),lap,uv=uv,mat='lantai',N=np.broadcast_to(np.array([0,1.,0]),(len(F),3,3)))
def lava(a,rows,y=-.05,e=5.):
    L=[bidang((x,y,z+1),(1,0,0),(0,0,-1),1,1) for z,r in enumerate(rows) for x,c in enumerate(r) if c=='L']
    V,F=gabung(L);a.m((V,F),mat='lava',uv=V[F][:,:,[0,2]],emit=dict(c=[1.,.20,.025],e=e),N=np.broadcast_to(np.array([0,1.,0]),(len(F),3,3)))
def bibir(a,rows,lap='batu_halus',h=.17,t=.2,jalan='O'):
    """bibir batu di sisi lava/air yang berbatasan dengan lantai"""
    H=len(rows);g=lambda x,z: rows[z][x] if 0<=z<H and 0<=x<len(rows[z]) else ' '
    for z in range(H):
        for x in range(len(rows[z])):
            if g(x,z)!='L': continue
            for dx,dz in((1,0),(-1,0),(0,1),(0,-1)):
                if g(x+dx,z+dz) in jalan:
                    c=(x+.5+dx*(.5-t/2),-.25,z+.5+dz*(.5-t/2));s=(t,1.0+t) if dx else (1.0+t,t);j=1+.12*(a.rng.random()-.5)
                    a.m(kotak(s[0]*.995,h+.25+.02*(j-1),s[1]*.995,.035),lap,T(c),rona=(j*.9,)*3)

def ambang(a,M,x0,w,h,z,inti,tepi,e=1.5):
    """isi portal: gradasi cahaya dari dalam (terang di tengah bawah, gelap di tepi)"""
    V,F=bidang((x0,0,z),(w,0,0),(0,h,0),10,12);u=(V[:,0]-x0)/w-.5;v=V[:,1]/h;d=np.sqrt((u*2.1)**2+((v-.22)*1.35)**2);k=np.clip(1-d,0,1)[:,None]**1.5
    a.m((V,F),M=M,mat='pendar',rona=np.array(tepi)*(1-k)+np.array(inti)*k,emit=dict(c=list(np.array(inti)*.6+np.array(tepi)*.4),e=e),ang=0,uv=np.zeros((len(F),3,2)))
