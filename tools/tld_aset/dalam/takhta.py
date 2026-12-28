"""Ruang Takhta Malzareth."""
from gotik import *
import re
def peta(n):
    s=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../client/games/the_last_dragon_2/scripts/maps.gd')).read()
    return re.findall(r'"([^"]+)"',s.split('const '+n+': Array[String] = [')[1].split(']')[0])
def takhta_kursi(a,p,s=1.):
    """takhta obsidian bertanduk naga menghadap -z"""
    M=T(p,math.pi,s)
    def b(sx,sy,sz,x,y,z,l='batu_halus',r=(.32,.28,.42),bv=.04): a.m(kotak(sx,sy,sz,bv,.8),l,M@T((x,y,z)),rona=r)
    b(1.5,.55,1.25,0,0,0);b(1.36,.08,1.1,0,.55,.03,'emas',(1,1,1),.02);b(1.18,.10,.95,0,.62,.06,'kain',(.30,.03,.10),.05)
    # sandaran lanset
    w=1.5;p2=garis_lubang(0,w,.5,2.55,1.1,9);n=len(p2);c=np.array([[0,1.2]])
    L=[]
    for z0,f in((-.30,1.),):
        P=np.c_[p2,np.full(n,z0)];C=np.array([[0,1.4,z0+.0]]);V=np.vstack([P,C]);F=np.array([[i,(i+1),n] for i in range(n-1)]+[[n-1,0,n]]);L.append((V,F))
    a.m(arahkan(gabung(L),(0,0,1)),'kain',M,rona=(.20,.02,.08),ang=0)
    a.m(sapu([(-.12,-.16),(.12,-.16),(.12,.1),(.05,.2),(-.05,.2),(-.12,.1)],np.c_[p2,np.full(n,-.30)],up=(0,0,1)),'batu_halus',M,ang=35,rona=(.34,.3,.44))
    a.m(sapu(bundar(.035,6),np.c_[garis_lubang(0,w-.30,.7,2.5,1.1,9),np.full(n,-.22)],up=(0,0,1)),'emas',M,ang=60)
    V,F=bidang((-.8,.4,-.46),(1.6,0,0),(0,3.4,0),2,4);
    # mata Malzareth di sandaran
    a.m(ubah(bola(.17,10,7,.62),T((0,2.62,-.24))),M=M,mat='kristal',rona=(.9,.25,.65),emit=dict(c=[.9,.2,.6],e=8.),ang=60)
    a.m(sapu(bundar(.03,5),[(math.cos(t)*.30,2.62+math.sin(t)*.19,-.21) for t in np.linspace(0,2*math.pi,17)[:-1]],up=(0,0,1),tutup=True),'emas',M,ang=60)
    for x in(-1,1):
        b(.30,.42,1.2,x*.72,.55,.05);b(.34,.07,1.26,x*.72,.97,.05,'emas',(1,1,1),.02)
        a.m(ubah(bola(.15,9,6,1.1),T((x*.72,1.10,.62))),'batu_halus',M,rona=(.4,.35,.5),ang=60)
        for t in(-1,1): a.m(tabung([(x*.72+t*.08,1.18,.62),(x*.72+t*.15,1.28,.58),(x*.72+t*.17,1.42,.50)],.035,5,[1,.7,.1]),'polos',M,ang=70,uv=None,rona=(.6,.5,.4)) if False else None
        # tanduk raksasa melengkung
        P=[(x*.62,2.7,-.35),(x*1.05,3.05,-.38),(x*1.42,3.55,-.32),(x*1.5,4.15,-.18),(x*1.28,4.7,.05)];q=np.array(P);tt=np.linspace(0,4,17);q=np.stack([np.interp(tt,range(5),q[:,k]) for k in range(3)],1)
        for _ in range(2): q[1:-1]=(q[:-2]+2*q[1:-1]+q[2:])/4
        sk=np.linspace(1,.06,17)*(1+.10*np.sin(np.arange(17)*3.1));warna(a,tabung(q,.19,9,sk),'tulang_tua',M,ang=60,rona=(.75,.68,.62))
        P=[(x*.8,1.6,-.38),(x*1.2,1.75,-.4),(x*1.55,2.2,-.3),(x*1.62,2.75,-.15)];q=np.array(P);tt=np.linspace(0,3,11);q=np.stack([np.interp(tt,range(4),q[:,k]) for k in range(3)],1);warna(a,tabung(q,.12,8,np.linspace(1,.06,11)),'tulang_tua',M,ang=60,rona=(.7,.62,.58))
        for k in range(3): a.m(putar([(.09-.015*k,0),(.0001,.62-.1*k)],5),'batu_halus',M@T((x*(.86+.16*k),.0,-.42),R=rotz(-x*(.12+.16*k))),rona=(.3,.26,.4))
    a.m(tabung([(0,3.72,-.32),(0,4.1,-.34),(0,4.55,-.3)],.08,6,[1,.7,.1]),'emas',M,ang=60)
def buat():
    a=Adegan('ruang_takhta');R=peta('TAKHTA_ROWS');H=6.8
    lantai_petak(a,R,'O','marmer');lava(a,R,e=4.2);bibir(a,R)
    # dinding samping: ruas jendela di antara pilaster; miring di apsis selatan
    zb=[2,3.5,6.5,9.5,12.5,15.4]
    for i in range(1,5):
        z0,z1=zb[i],zb[i+1]
        bay_jendela(a,(1,z1),(1,z0),H,kaca='kaca' if i%2 else 'kaca2');bay_jendela(a,(20,z0),(20,z1),H,kaca='kaca2' if i%2 else 'kaca')
    def polos(A,B,seg=.7):
        M,w=dinding(A,B);a.m(bidang((0,0,0),(w,0,0),(0,H,0),max(1,int(w/seg)),9),'batu_gotik',M,acak=False,ang=0);plint(a,M,w);cornis(a,M,w,H);return M,w
    polos((1,3.5),(1,2));polos((20,2),(20,3.5))
    for A,B in(((1,2),(8,2)),((13,2),(20,2))):
        M,w=polos(A,B)
        for x in(1.9,w-1.9) if False else ((2.0,5.2) if A[0]==1 else (1.8,5.0)): panji(a,M@T((x,3.9,.10)),.95,2.5)
    # lorong masuk
    for x,A,B in((8,(8,2),(8,0)),(13,(13,0),(13,2))): polos(A,B)
    M,w=dinding((8,0),(13,0))
    # gerbang masuk: dinding di z=0 dengan lengkung (dilihat dari dalam, tetap terbuka)
    a.m(dinding_lubang(5,H,[(2.5,3.,0,2.3,1.05)]),'batu_gotik',M,ang=5,acak=False);p=garis_lubang(2.5,3.,0,2.3,1.05,9)
    for r_,z_ in((.13,.0),(.08,.17)): a.m(sapu(bundar(r_,8),np.c_[(p-[2.5,0])*(1+z_*.6)+[2.5,0],np.full(len(p),z_*.3)],up=(0,0,1)),'batu_halus',M,ang=60)
    ambang(a,M,.6,3.8,4.8,-.9,(.40,.36,.62),(.03,.025,.06),1.)
    for x in(1.,3.): a.barang('large_castle_door',(9.6 if x<2 else 11.4,0,.12),0 if x<2 else 0,1.0) if False else None
    for vf in(bidang((8.2,0,.02),(0,0,-2.),(0,6,0),1,1),bidang((12.8,0,-2.),(0,0,2.),(0,6,0),1,1),bidang((8,6,.02),(5,0,0),(0,0,-2.),1,1),bidang((8,0,-1.95),(5,0,0),(0,6,0),1,1)): a.m(vf,mat='halang',ang=0)
    # apsis: dinding miring + dinding takhta bermawar
    for A,B in(((5.6,19.0),(1,15.4)),((20,15.4),(15.4,19.0))):
        M,w=dinding(A,B);lub=[(w/2,1.5,1.1,3.3,1.2)];a.m(dinding_lubang(w,H,lub),'batu_gotik',M,ang=5,acak=False);a.m(kusen(*lub[0]),'batu_halus',M);p=garis_lubang(*lub[0])
        a.m(sapu(bundar(.07,6),np.c_[p,np.full(len(p),.02)],up=(0,0,1)),'batu_halus',M,ang=60);vf,uv=kaca_lanset(w/2,1.28,1.21,3.3,1.2,-.33,0,.5) ;a.m(vf,M=M,uv=uv,mat='kaca',emit=dict(tex='kaca_a',e=2.4,tembus=1),ang=0);plint(a,M,w);cornis(a,M,w,H)
    M,w=dinding((15.4,19.0),(5.6,19.0));c=w/2 # c = x 10.5
    # ceruk takhta: lubang lebar 4.4, mawar di atasnya
    lub=[(c,4.6,0,2.6,.86)];a.m(dinding_lubang(w,H,lub),'batu_gotik',M,ang=5,acak=False);plint(a,M@T((0,0,0)),c-2.35);plint(a,M@T((c+2.35,0,0)),w-c-2.35);cornis(a,M,w,H)
    p=garis_lubang(c,4.6,0,2.6,.86,11)
    for r_,k_,z_ in((.16,1.,.02),(.09,1.09,.05)): a.m(sapu(bundar(r_,8),np.c_[(p-[c,0])*[k_,1+(k_-1)*.5]+[c,0],np.full(len(p),z_)],up=(0,0,1)),'batu_halus' if r_>.1 else 'emas',M,ang=60)
    D=2.6;q=garis_lubang(c,4.6,0,2.6,.86,11);n=len(q);V=np.concatenate([np.c_[q,np.full(n,-D*t)] for t in(0,.33,.66,1.)]);F=[]
    for s in range(3): i=np.arange(n-1)+s*n;F+=[np.stack([i,i+1,i+n+1],1),np.stack([i,i+n+1,i+n],1)]
    a.m(arahkan((V,np.concatenate(F)),lambda k:np.array([c,1.5,-1.3])-k),'batu_gotik',M,ang=30)
    # dinding belakang ceruk + jendela mawar menyala
    rr=1.66;yc=3.0;t=np.linspace(0,2*math.pi,33);kx,ky=np.cos(t),np.sin(t);f=1/np.maximum(np.abs(kx)/2.45,np.abs(ky)/np.where(ky>0,2.9,yc));V=np.concatenate([np.c_[c+kx*(rr*.97*(1-q)+f*q),np.clip(yc+ky*(rr*.97*(1-q)+f*q),0,9),np.full(33,-D)] for q in(0,.33,.66,1.)]);i=np.arange(32);a.m(arahkan((V,np.concatenate([np.concatenate([np.stack([i,i+1,i+34],1),np.stack([i,i+34,i+33],1)])+33*s for s in range(3)])),(0,0,1)),'batu_gotik',M,ang=0,acak=False)
    V=np.vstack([[c,yc,-D+.06],np.c_[c+np.cos(t)*rr,yc+np.sin(t)*rr,np.full(33,-D+.06)]]);F=np.array([[0,i+1,i+2] for i in range(32)]);uv=np.stack([(V[:,0]-c)/rr/2.02+.5,.5-(V[:,1]-yc)/rr/2.02],1)
    a.m((V,F),M=M,uv=uv[F],mat='mawar',emit=dict(tex='mawar_a',e=4.5,tembus=1),ang=0)
    for r_,w_,l_ in((rr+.05,.13,'batu_halus'),(rr+.20,.05,'emas')): a.m(sapu(bundar(w_,7),[(c+math.cos(x)*r_,yc+math.sin(x)*r_,-D+.10) for x in np.linspace(0,2*math.pi,33)[:-1]],up=(0,0,1),tutup=True),l_,M,ang=60)
    a.titik((10.5,3.1,20.3),(.95,.62,.80),120,.5);a.titik((10.5,4.6,17.6),(1.,.72,.45),60,.3)
    lantai=[ (8.2,12.8,19.0,21.6) ];V,F=bidang((8.2,.32,21.6),(4.6,0,0),(0,0,-2.6),5,3);a.m((V,F),'batu_halus',rona=(.7,.65,.8))
    for i in range(3): a.m(kotak(4.5+.35*(2-i),.11*(i+1)+.0,.36,.02,.8),'batu_halus',T((10.5,-.0,18.72+.17*i)),rona=(.75,.72,.85));a.m(kotak(4.5+.35*(2-i),.015,.03,.004),'emas',T((10.5,.11*(i+1)-.006,18.72+.17*i-.175)))
    takhta_kursi(a,(10.5,.32,19.95),.86)
    for x in(-1,1):
        tungku_api(a,(10.5+x*1.75,.32,19.35),.95,UNGU,26)
        # tirai/panji besar di kiri kanan ceruk
        panji(a,M@T((c+x*3.45,4.6,.12)),1.25,3.3)
        kristal(a,(10.5+x*2.05,.30,20.9),9,1.5,cahaya=14)
    # pilar bebas, busur, kubah rusuk
    zp=[3.5,6.5,9.5,12.5]
    for z in zp:
        for x in(4.5,16.5):
            pilar(a,x,z,4.0);s=1 if x<10 else -1
            panji(a,T((x,3.55,z-.42),math.pi),.62,1.55) if z in(6.5,12.5) else None
            for dx,dz in((.34,.34),(-.34,.34),(.34,-.34),(-.34,-.34)):
                if a.rng.random()<.7: lilin(a,(x+dx*1.05,.47 if False else .24,z+dz*1.05),3,.07)
            a.titik((x+s*.75,.75,z),LILIN,24,.06)
        rusuk(a,(4.5,z),(16.5,z),4.5,.62,.15,15,y_puncak=H+1.1)
        for x0,x1 in((1.1,4.5),(16.5,19.9)): rusuk(a,(x0,z),(x1,z),4.5,.9,.11,8)
    for i in range(3):
        for x in(4.5,16.5): rusuk(a,(x,zp[i]),(x,zp[i+1]),4.5,.95,.12,8)
        rusuk(a,(4.5,zp[i]),(16.5,zp[i+1]),4.5,.62,.10,13,y_puncak=H+1.1);rusuk(a,(16.5,zp[i]),(4.5,zp[i+1]),4.5,.62,.10,13,y_puncak=H+1.1)
    # langit-langit: selongsong gelap (hanya terlihat dari dalam)
    xs=np.array([1,2.8,4.5,7.5,10.5,13.5,16.5,18.2,20]);ys=np.array([6.8,7.0,6.6,7.6,8.1,7.6,6.6,7.0,6.8]);zs=np.linspace(0,21.6,12);V=np.array([[x,y,z] for x,y in zip(xs,ys) for z in zs]);a.m(arahkan((V,kisi(8,11)),(0,-1,0)),'batu_gotik',ang=40,rona=(.8,.8,.9))
    for z,ns in((3.5,1),(6.5,1),(9.5,1),(12.5,1)): pilaster(a,1,z,(1,0),H,4.1);pilaster(a,20,z,(-1,0),H,4.1)
    # penjaga batu di atas lava, di depan pilaster
    for i,z in enumerate((5.0,8.0,11.0,14.0)):
        pass
    for z in zp: penjaga(a,(1.62,-.1,z),math.pi/2,1.12,.75);penjaga(a,(19.38,-.1,z),-math.pi/2,1.12,.75)
    for x in(3.2,17.8): a.barang('gothic_statue',(x,.0,18.0 if False else 2.55),0,1.35,rona=(.5,.45,.6)) if False else None
    # kristal di tepi lava & bara
    for x,z,u in((1.35,5.0,.8),(19.6,8.1,.9),(1.4,11.2,.9),(19.6,14.3,.8),(2.2,15.4,1.2),(18.8,15.5,1.2),(4.6,18.35,1.0),(16.4,18.4,1.0),(1.4,2.35,.9),(19.6,2.4,.9)): kristal(a,(x,-.05,z),8,u,cahaya=4)
    # tungku ungu di jalur karpet
    for x,z in((5.5,2.55),(15.5,2.55),(7.2,17.35),(13.8,17.35)): tungku_api(a,(x,0,z),1.05,LILIN,62,(1,.55,.2))
    for x in(7.6,13.4):
        for z in(5.0,11.0):
            a.barang('lantern_chandelier_01',(x,4.1,z),0,2.4,rona=(.7,.6,.5));rantai(a,(x,5.25,z),(x,7.4,z),12)
            a.titik((x,4.25,z),LILIN,85,.12)
            for i in range(4): t=i*math.pi/2+.4;a.nyala((x+math.sin(t)*.27,4.62,z+math.cos(t)*.27),.13,(1,.72,.35))
            a.cahaya_halo((x,4.55,z),1.5,(.36,.20,.08))
    karpet(a,9.2,11.8,0,10.6);karpet(a,9.2,11.8,16.2,18.5)
    a.m(arahkan(gabung([(np.vstack([[10.5,.010,13.5],np.c_[10.5+np.cos(t)*2.75,np.full(41,.010),13.5+np.sin(t)*2.75]]),np.array([[0,i+1,i+2] for i in range(40)])) for t in[np.linspace(0,2*math.pi,41)]]),(0,1,0)),'batu_halus',mat='lantai',rona=(.42,.38,.55),acak=False)
    for r_ in(2.75,2.45): 
        t=np.linspace(0,2*math.pi,49);V=np.concatenate([np.c_[10.5+np.cos(t)*(r_-.05),np.full(49,.013),13.5+np.sin(t)*(r_-.05)],np.c_[10.5+np.cos(t)*(r_+.05),np.full(49,.013),13.5+np.sin(t)*(r_+.05)]]);i=np.arange(48);a.m(arahkan((V,np.concatenate([np.stack([i,i+1,i+50],1),np.stack([i,i+50,i+49],1)])),(0,1,0)),'emas',mat='lantai')
    V,F=bidang((8.1,.02,15.9),(4.8,0,0),(0,0,-4.8),1,1);a.m((V,F),mat='lingkar',uv=np.stack([(V[F][:,:,0]-8.1)/4.8,(V[F][:,:,2]-11.1)/4.8],2),baur=False,rona=(.62,.30,1.),ang=0)
    a.titik((10.5,1.1,13.5),UNGU,14,.4);a.titik((10.5,2.6,1.1),LILIN,22,.1)
    # cahaya luar: bulan dari barat menembus patri
    a.surya((.80,-.62,.10),(.86,.90,1.),52,.02);a.surya((0,-.56,-.83),(1.,.90,.88),60,.015)
    for z in(4,8,12,16): a.titik((10.5,5.4,z),(.50,.66,1.),26,.6,False)
    for z in(5,11):
        for x in(2.9,18.1): a.titik((x,5.0,z),(.50,.66,1.),16,.5,False)
    # berkas cahaya dari jendela barat
    for i in range(1,5):
        z=(zb[i]+zb[i+1])/2
        for dz in(-.6,.6):
            A=np.array([1.0,1.4,z+dz-.45]);U=np.array([0,0,.9]);Dn=np.array([.80,-.62,.10])/.8*3.6;h=np.array([0,2.6,0])
            V=np.array([A,A+h,A+h+Dn,A+Dn]);V2=V+U*1.;
            Q=np.array([A+U/2,A+U/2+h,A+U/2+h+Dn,A+U/2+Dn]);a.m((Q,np.array([[0,1,2],[0,2,3]])),mat='sinar',uv=np.array([[[0,0],[1,0],[1,1]],[[0,0],[1,1],[0,1]]],float),baur=False,ang=0,rona=(.42,.38,.58))
    # sangkar sihir Elara (hanya langkah cerita 10)
    a.grup='@SangkarElara';c=(10.5,0,17.2);sm=a.m
    def tm(vf,lap='batu_gotik',M=None,**k): k['baur']=False;return sm(vf,lap,M,**k)
    a.m=tm;O=T(c)
    a.m(putar([(1.05,0),(1.05,.07),(.98,.11),(.86,.115),(.0,.115)],20),'batu_halus',O,ang=30,rona=(.7,.62,.85))
    for i in range(12):
        t=i*math.pi/6;d=np.array([math.sin(t),0,math.cos(t)]);q=[np.array(c)+d*r_+[0,y,0] for r_,y in((.88,.1),(.90,.7),(.90,1.5),(.80,1.95),(.52,2.3),(.12,2.52))];a.m(tabung(q,.028,6),'besi',ang=70,rona=(1.3,1.1,1.5))
        if i%2==0: a.m(putar([(.045,0),(.06,.05),(.0001,.2)],6),'emas',T(np.array(c)+d*.93+[0,1.52,0]))
    for y,r_ in((.62,.90),(1.5,.90)): a.m(sapu(bundar(.03,6),[(c[0]+math.sin(t)*r_,y,c[2]+math.cos(t)*r_) for t in np.linspace(0,2*math.pi,25)[:-1]],tutup=True),'emas',ang=70)
    a.m(sapu(bundar(.035,6),[(c[0]+math.sin(t)*.92,.135,c[2]+math.cos(t)*.92) for t in np.linspace(0,2*math.pi,25)[:-1]],tutup=True),mat='pendar',rona=(.75,.35,1.),ang=70)
    a.m(putar([(.0001,2.5),(.13,2.68),(.10,2.85),(.0001,3.15)],6),M=O,mat='kristal',rona=(.8,.35,1.),ang=0)
    a.m=sm;a.grup='';rantai(a,(10.5,3.1,17.2),(10.5,7.2,17.2),20) if False else None
    a.meta['_lampu_arah']=[((1.5,.0,z),12.) for z in range(3,16,3)]+[((19.5,.0,z),12.) for z in range(3,16,3)]+[((1.,3.,z),16.) for z in(5,8,11,14)]+[((20.,3.,z),10.) for z in(5,8,11,14)]
    a.meta.update(kotak=[1,0,2,19,6.8,17])
    return a
if __name__=='__main__':
    c=len(sys.argv)>1 and sys.argv[1]=='cepat';a=buat();a.selesai([1,0,19,19.2],24 if c else 56,(.036,.042,.058),24 if c else 96,24 if c else 160,11.,(10.5,1.0,10.))
