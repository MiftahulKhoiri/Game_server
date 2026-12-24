"""Halaman Istana Kegelapan: katedral gotik tanpa atap di bawah langit ungu, menuju gerbang ruang takhta."""
from gotik import *
from takhta import peta
def gerbang(a,M,w,H,lbr=3.6,kaki=2.5):
    """portal bertingkat di tengah dinding"""
    c=w/2;a.m(dinding_lubang(w,H,[(c,lbr,0,kaki,1.)]),'batu_gotik',M,ang=5,acak=False)
    p=garis_lubang(c,lbr,0,kaki,1.,9)
    for i,(r_,z_,k_) in enumerate(((.10,-.55,.90),(.12,-.32,.95),(.13,-.08,1.0),(.10,.12,1.08))):
        a.m(sapu(bundar(r_,8),np.c_[(p-[c,0])*[k_,1+(k_-1)*.6]+[c,0],np.full(len(p),z_)],up=(0,0,1)),'emas' if i==1 else 'batu_halus',M,ang=60)
    q=np.c_[p,np.zeros(len(p))];n=len(p);V=np.concatenate([q,np.c_[(p-[c,0])*[.88,.93]+[c,0],np.full(n,-.7)]]);i=np.arange(n-1);a.m(arahkan((V,np.concatenate([np.stack([i,i+1,i+n+1],1),np.stack([i,i+n+1,i+n],1)])),lambda k:np.array([c,1.5,-.35])-k),'batu_halus',M,ang=30)
    h=puncak(lbr,1.)+kaki;P=[(c-lbr*.62,kaki+.6),(c,h+1.5),(c+lbr*.62,kaki+.6)];a.m(sapu([(-.10,0),(.10,0),(.10,.22),(-.10,.22)],[(x,y,.0) for x,y in P],up=(0,0,1)),'batu_halus',M,ang=20)
    a.m(ubah(bola(.24,10,6),T((c,h+.55,.12))),M=M,mat='kristal',rona=(.85,.35,1.),emit=dict(c=[.7,.3,1.],e=8.),ang=60);a.m(sapu(bundar(.05,6),[(c+math.cos(t)*.36,h+.55+math.sin(t)*.36,.1) for t in np.linspace(0,2*math.pi,17)[:-1]],up=(0,0,1),tutup=True),'emas',M,ang=60)
def menara(a,x,z,r,H,lap='batu_gotik',atap=3.6,n=8,jendela=True):
    O=T((x,0,z),math.pi/8);ys=[-.2,H*.34,H*.35,H*.36,H*.68,H*.69,H*.70,H];rs=[r*1.1,r*1.04,r*1.14,r,r*.97,r*1.07,r*.95,r*.92]
    a.m(putar(list(zip(rs,ys)),n),lap,O,ang=20,sk=3.2);a.m(putar([(r*.92,H),(r*1.2,H+.4),(r*1.2,H+.7),(r*1.05,H+.7)],n),'batu_halus',O,ang=20)
    a.m(putar([(r*1.12,H+.65),(r*.55,H+atap*.45),(r*.18,H+atap*.8),(.0001,H+atap)],n),'besi',O,ang=20,rona=(.55,.45,.8))
    a.m(ubah(bola(.12,6,4,1.8),T((x,H+atap,z))),mat='kristal',rona=(.8,.4,1.),emit=dict(c=[.6,.3,1],e=4.))
    for k in range(n):
        t=k*2*math.pi/n;d=np.array([math.sin(t),0,math.cos(t)]);a.m(putar([(.14,0),(.17,.1),(.10,.18),(.0001,.9)],4),'batu_halus',T(np.array([x,H+.6,z])+d*r*1.1),ang=20)
        if jendela:
            for yy in(H*.5,H*.84):
                if a.rng.random()<.75:
                    M=T(np.array([x,yy,z])+d*r*.935,t);vf,uv=kaca_lanset(0,.42,-.6,.2,1.2,0,0,1,4);w_=(1.,.62,.28) if a.rng.random()<.45 else (.62,.34,1.);a.m(vf,M=M,mat='pendar',rona=w_,emit=dict(c=list(w_),e=1.5),ang=0)
def buttress(a,x,z,n,H):
    yaw=math.atan2(n[0],n[1]);M=T((x,0,z),yaw)
    a.m(kotak(.86,.55,.60,.05),'batu_halus',M@T((0,0,.12)));a.m(kotak(.66,H*.62-.55,.44,.04,.8),'batu_gotik',M@T((0,.55,.10)),acak=False)
    a.m(kotak(.80,.14,.56,.04),'batu_halus',M@T((0,H*.62,.12)));a.m(kotak(.5,H*.38,.34,.03,.8),'batu_gotik',M@T((0,H*.62+.14,.06)),acak=False)
    a.m(putar([(.40,H+.14),(.40,H+.28),(.28,H+.34),(.0001,H+1.7)],4),'batu_halus',M@T((0,0,.06),math.pi/4),ang=20)
    for k in range(4):
        for j in range(3): t=k*math.pi/2;a.m(bola(.055,5,3),'batu_halus',M@T((math.sin(t)*(.21-.06*j),H+.55+.36*j,.06+math.cos(t)*(.21-.06*j))),ang=60)
def cincin(a,c,r_,t_,y,lap='emas',n=48):
    t=np.linspace(0,2*math.pi,n+1);V=np.concatenate([np.c_[c[0]+np.cos(t)*(r_-t_),np.full(n+1,y),c[1]+np.sin(t)*(r_-t_)],np.c_[c[0]+np.cos(t)*(r_+t_),np.full(n+1,y),c[1]+np.sin(t)*(r_+t_)]]);i=np.arange(n)
    a.m(arahkan((V,np.concatenate([np.stack([i,i+1,i+n+2],1),np.stack([i,i+n+2,i+n+1],1)])),(0,1,0)),lap,mat='lantai')
def cakram(a,c,r_,y,lap,rona=(1,1,1),n=48):
    t=np.linspace(0,2*math.pi,n+1);V=np.vstack([[c[0],y,c[1]],np.c_[c[0]+np.cos(t)*r_,np.full(n+1,y),c[1]+np.sin(t)*r_]]);F=np.array([[0,i+1,i+2] for i in range(n)]);V,F=arahkan((V,F),(0,1,0));a.m((V,F),lap,mat='lantai',uv=V[F][:,:,[0,2]]/SK[lap],rona=rona)
def kubah_langit(a,c,R=70):
    V,F=putar([(R*math.cos(q),R*math.sin(q)-4) for q in np.linspace(-.12,math.pi/2-.001,9)],24);F=F[:,::-1];P=V[F]-np.array([0,-4,0]);u=np.arctan2(P[:,:,0],P[:,:,2])/(2*math.pi)+.5;d=u-u[:,:1];u=np.where(d>.5,u-1,np.where(d<-.5,u+1,u));v=1-np.clip(P[:,:,1]/R,-.15,1)
    a.m((V+np.array([c[0],0,c[1]]),F),mat='langit',uv=np.stack([u,v],2),baur=False,ang=60)
def buat():
    a=Adegan('istana_kegelapan');R=peta('ISTANA_ROWS');H=4.9
    lantai_petak(a,[r.replace('S','O') for r in R],'OK','batu_halaman');lava(a,R,e=5.);bibir(a,R)
    zs=[4,7,10,13,16,19,23]
    def ruas(A,B,j):
        M,w=dinding(A,B)
        if j=='w': bay_jendela(a,A,B,H,1.15,2.75,'kaca2' if a.rng.random()<.5 else 'kaca',terang=2.6,lebar=min(1.0,w*.32))
        else: a.m(bidang((0,0,0),(w,0,0),(0,H,0),max(1,int(w/.7)),7),'batu_gotik',M,acak=False,ang=0);plint(a,M,w);cornis(a,M,w,H)
        n=int(w/.8)
        for i in range(n): a.m(kotak(.42,.5,.3,.03),'batu_halus',M@T(((i+.5)*w/n,H,-.1)))
        return M,w
    for i in range(6):
        for sisi in(0,1):
            z0,z1=zs[i],zs[i+1];A,B=((1,z1),(1,z0)) if sisi==0 else ((30,z0),(30,z1));ruas(A,B,'w')
    for x0,x1 in((1,4),(4,7),(7,10),(10,13),(18,21),(21,24),(24,27),(27,30)):
        ruas((x0,4),(x1,4),'w');M,w=ruas((x1,23),(x0,23),'p' if x0 in(10,18) else 'w')
        if x0 in(10,18): panji(a,M@T((w/2,3.9,.12)),1.3,2.9)
    for z in zs[1:-1]: buttress(a,1,z,(1,0),H);buttress(a,30,z,(-1,0),H)
    for x in(4,7,10,21,24,27): buttress(a,x,4,(0,1),H);buttress(a,x,23,(0,-1),H)
    def polos(A,B,h=H): M,w=dinding(A,B);a.m(bidang((0,0,0),(w,0,0),(0,h,0),max(1,int(w/.7)),7),'batu_gotik',M,acak=False,ang=0);plint(a,M,w);cornis(a,M,w,h)
    polos((13,4),(13,0));polos((18,0),(18,4));polos((13,26),(13,23));polos((18,23),(18,26))
    for z in(1.0,2.6): panji(a,T((13.12,3.6,z),math.pi/2),.8,2.0);panji(a,T((17.88,3.6,z),-math.pi/2),.8,2.0)
    M,w=dinding((13,0),(18,0));gerbang(a,M,w,H+.6,3.2,2.3);a.m(bidang((.6,0,-1.),(3.8,0,0),(0,4.6,0),1,1),M=M,mat='pendar',rona=(.02,.014,.02),ang=0)
    M,w=dinding((18,26),(13,26));gerbang(a,M,w,H+2.2,3.4,2.5);a.m(bidang((.5,0,-1.),(4.,0,0),(0,4.8,0),1,1),M=M,mat='pendar',rona=(.20,.09,.36),emit=dict(c=[.55,.28,1.],e=2.2),ang=0)
    penjaga(a,(12.35,0,22.5),math.pi,1.45,.75);penjaga(a,(18.65,0,22.5),math.pi,1.45,.75);penjaga(a,(12.4,0,4.55),0,1.2,.6);penjaga(a,(18.6,0,4.55),0,1.2,.6)
    S=[(x+.5,z+.5) for z in range(4,23) for x in range(1,30) if R[z][x]=='S']
    for x,z in S:
        pilar(a,x,z,3.3,.30);kristal(a,(x,4.35,z),1,.95,(.62,.32,1.),condong=0,lebar=.30,cahaya=10);a.cahaya_halo((x,4.7,z),1.3,(.20,.10,.36))
        for dx,dz in((.4,.4),(-.4,-.4),(.4,-.4)):
            if a.rng.random()<.6: lilin(a,(x+dx*.95,.24,z+dz*.95),3,.07)
        a.titik((x+(.8 if x<15 else -.8),.6,z),LILIN,14,.06)
    for x,z0,z1 in((3.5,9.5,13.5),(27.5,9.5,13.5),(3.5,15.5,19.5),(27.5,15.5,19.5)): rusuk(a,(x,z0),(x,z1),3.86,.8,.17,11,y_puncak=5.6)
    for x0,z0,x1,z1 in((7.5,11.5,3.5,13.5),(7.5,17.5,3.5,15.5),(23.5,11.5,27.5,13.5),(23.5,17.5,27.5,15.5)): rusuk(a,(x0,z0),(x1,z1),3.86,.8,.14,10,y_puncak=5.4)
    c=(15.5,14.5);cakram(a,c,3.4,.012,'marmer');cincin(a,c,3.4,.06,.016);cincin(a,c,2.95,.05,.016)
    V,F=bidang((c[0]-2.9,.024,c[1]+2.9),(5.8,0,0),(0,0,-5.8),1,1);a.m((V,F),mat='lingkar',uv=np.stack([(V[F][:,:,0]-c[0]+2.9)/5.8,(V[F][:,:,2]-c[1]+2.9)/5.8],2),baur=False,rona=(.62,.32,1.),ang=0)
    a.titik((c[0],1.4,c[1]),UNGU,50,.5)
    for i in range(4):
        q=math.pi/4+i*math.pi/2;p=(c[0]+math.cos(q)*3.9,0,c[1]+math.sin(q)*3.9);a.m(kotak(.5,.35,.5,.05),'batu_halus',T(p,q));kristal(a,(p[0],.33,p[2]),6,.95,cahaya=14);a.cahaya_halo((p[0],.8,p[2]),1.3,(.18,.09,.32))
    karpet(a,14.2,16.8,0,10.9);karpet(a,14.2,16.8,18.1,26)
    for x,z,w_ in((13.3,7.0,0),(17.7,7.0,0),(13.3,20.4,1),(17.7,20.4,1),(9.6,14.5,0),(21.4,14.5,0),(5.6,14.5,1),(25.4,14.5,1)):
        if w_: tungku_api(a,(x,0,z),1.05,LILIN,60,(1,.55,.2))
        else: tungku_api(a,(x,0,z),1.05,UNGU,40)
    r=a.rng
    for x,z,u in((2.4,4.6,.7),(28.6,4.6,.7),(4.9,5.2,.6),(25.9,6.7,.6),(1.5,12,.8),(29.5,17.4,.8),(2.6,22.5,.9),(28.4,22.4,.9),(4.7,20.4,.7),(26.2,21.7,.7),(1.5,17.4,.7),(29.5,11.6,.7)): kristal(a,(x,-.02,z),7,u,cahaya=8)
    for i in range(26):
        s=r.integers(0,2);x=(1.2+r.random()*.35) if s else (29.45+r.random()*.35);z=4.4+r.random()*18.2;g=.10+.16*r.random();a.m(kotak(g*1.5,g,g*1.2,.02),'batu_halus',T((x,0,z),R=roty(r.uniform(0,6))@rotz(r.uniform(-.25,.25))))
    a.grup='@SiluetIstana'
    for x,z,r_,h in((-3.5,1,2.0,9.5),(34.5,1,2.0,9.5),(-5.5,13.5,2.4,12.5),(36.5,13.5,2.4,12.5),(-3.,26,2.2,11.),(34,26,2.2,11.),(9,-6,1.7,8.5),(22,-6,1.7,8.5),(3,-9,2.2,12),(28,-9,2.2,12)): menara(a,x,z,r_,h)
    for x,z,r_,h in((9.2,29.5,1.9,15),(21.8,29.5,1.9,15),(15.5,37,2.6,23),(4,33,1.6,12),(27,33,1.6,12)): menara(a,x,z,r_,h,atap=5.5)
    for A,B,h in(((20.2,28.6),(10.8,28.6),11.),((9,31),(1,31),7.5),((30,31),(22,31),7.5)):
        M,w=dinding(A,B);n=3 if w>9 else 2;L=[((i+.5)*w/n,w/n*.42,h*.50,h*.72,1.2) for i in range(n)];a.m(dinding_lubang(w,h,L,1.4),'batu_gotik',M,ang=5,sk=3.2);cornis(a,M,w,h,.3)
        for q in L: vf,uv=kaca_lanset(*q,-.05,0,.5);a.m(vf,M=M,uv=uv,mat='kaca2',emit=dict(tex='kaca2_a',e=1.5),ang=0);g=garis_lubang(*q);a.m(sapu(bundar(.12,5),np.c_[g,np.full(len(g),.05)],up=(0,0,1)),'batu_halus',M,ang=60)
        V=np.array([[0,h,0],[w,h,0],[w,h+w*.42,-w*.35],[0,h+w*.42,-w*.35]]);a.m(arahkan((V,np.array([[0,1,2],[0,2,3]])),(0,0,1)),'besi',M,rona=(.45,.38,.7),ang=0)
    a.grup='';kubah_langit(a,(15.5,13))
    a.surya((.55,-.62,.56),(.66,.72,1.),1.5,.03)
    a.meta['_lampu_arah']=[((8,14,-2),900.)]+[((x,0,z),14.) for x,z in((3.5,6),(27.5,6),(3.5,21),(27.5,21))]
    a.meta.update(kotak=[1,0,1,30,9,26]);return a
if __name__=='__main__':
    c=len(sys.argv)>1 and sys.argv[1]=='cepat';a=buat();a.selesai([1,0,29,26],16 if c else 40,(.085,.070,.135),24 if c else 128,24 if c else 192,11.,(15.5,1.2,12.))
