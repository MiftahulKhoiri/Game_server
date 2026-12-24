"""Benteng Orc (gua_batu)."""
from gua_dasar import *
from gua import takhta_orc
def landasan(a,p,yaw,s=1.):
    M=T(p,yaw,s);a.m(putar([(.20,0),(.21,.03),(.19,.30),(.20,.33)],10),'balok',M,ang=40);a.m(kotak(.24,.07,.18,.015),'besi',M@T((0,.33,0)),rona=(1.4,1.4,1.5));a.m(kotak(.14,.10,.12,.01),'besi',M@T((0,.40,0)),rona=(1.4,1.4,1.5))
    a.m(kotak(.36,.10,.17,.012),'baja',M@T((.02,.50,0)),rona=(.45,.45,.5));V,F=putar([(.075,0),(.06,.10),(.0001,.26)],8);a.m((V,F),'baja',M@T((-.15,.555,0),R=rotz(math.pi/2)),rona=(.45,.45,.5),ang=50)
def rak_senjata(a,p,yaw,n=5,s=1.):
    M=T(p,yaw,s)
    for x in(-.55,.55): a.m(kotak(.07,1.05,.09,.012),'balok',M@T((x,0,0)),rona=(.7,.6,.5))
    for y in(.30,.85): a.m(kotak(1.25,.06,.07,.01),'balok',M@T((0,y,.03)),rona=(.8,.68,.55))
    L=['antique_estoc','wooden_axe','ornate_war_hammer','ornate_medieval_mace','picke_dirty_01','wooden_handle_saber','antique_estoc']
    for i in range(n):
        k=L[(i+int(a.rng.integers(7)))%7];x=-.45+.9*i/max(1,n-1);sk={'antique_estoc':1.05,'wooden_axe':2.1,'ornate_war_hammer':2.,'ornate_medieval_mace':2.2,'picke_dirty_01':1.3,'wooden_handle_saber':1.5}[k];Q=M@T((x,.04,.10),R=rotx(-.10)@roty(math.pi/2 if k in('wooden_axe','wooden_handle_saber') else 0));a.barang(k,Q[:3,3],0,1.,R=Q[:3,:3]*sk)
def tiang_raksasa(a,x0,z0,x1,z1,h=3.0,r=.24,skor=True):
    """gapura dua batang kayu raksasa + balok"""
    A=np.array([x0,0,z0],float);B=np.array([x1,0,z1],float);d=(B-A)/np.linalg.norm(B-A)
    for P in(A,B):
        a.m(putar([(r*1.12,-.1),(r*1.05,.2),(r,h*.5),(r*.94,h)],11),'balok',T(P,a.rng.uniform(0,6)),ang=50,rona=(.75,.64,.54))
        for y in(.35,h-.35): a.m(putar([(r*1.10,-.06),(r*1.13,-.05),(r*1.13,.05),(r*1.10,.06)],11),'besi',T(P+[0,y,0]),ang=30)
        a.m(putar([(r*1.5,-.1),(r*1.5,.12),(r*1.3,.2)],9),'batu_orc',T(P),ang=20)
    a.m(tabung([A+[0,h-.05,0]-d*.55,(A+B)/2+[0,h+.03,0],B+[0,h-.05,0]+d*.55],r*.92,10),'balok',ang=50,rona=(.7,.6,.5))
    if skor:
        for P,s in((A,1),(B,-1)): a.m(tabung([P+[0,h-.85,0],P+d*s*.72+[0,h-.12,0]],r*.42,7),'balok',ang=50,rona=(.7,.6,.5))
def tempa(a,p,yaw):
    """tungku tempa orc: bak bara, cerobong batu, puputan"""
    M=T(p,yaw);a.m(kotak(1.5,.62,.9,.05,.5),'batu_orc',M);a.m(kotak(1.62,.10,1.0,.03),'batu_halus',M@T((0,.62,0)),rona=(.6,.55,.5))
    V,F=bidang((-.55,.735,.34),(1.1,0,0),(0,0,-.68),8,5);V[:,1]+=.05*np.sin(V[:,0]*13)*np.cos(V[:,2]*17);k=np.clip(1-np.hypot(V[:,0]/.62,V[:,2]/.4),0,1)[:,None];a.m((V,F),M=M,mat='pendar',rona=np.array([.35,.05,.01])*(1-k)+np.array([1.,.55,.16])*k,emit=dict(c=[1.,.36,.08],e=9.),ang=0,uv=np.zeros((len(F),3,2)))
    a.m(putar([(.85,0),(.62,.5),(.34,.95),(.30,2.2)],4),'batu_orc',M@T((0,1.45,-.25),math.pi/4),ang=20)
    for x in(-.68,.68): a.m(kotak(.14,.9,.14,.02),'batu_orc',M@T((x,.72,-.36)))
    q=M[:3,:3]@np.array([0,.95,0])+M[:3,3]
    for d in((-.25,.0),(.05,.08),(.3,-.05)): a.nyala(q+M[:3,:3]@np.array([d[0],0,d[1]]),.46,(1.,.5,.16))
    a.cahaya_halo(q,2.2,(.42,.18,.05));a.titik(q+[0,.12,0],OBOR,110,.25);a.titik(M[:3,:3]@np.array([0,1.0,.75])+M[:3,3],OBOR,45,.2)
    a.m(ubah(bola(.24,10,6,.55),T((1.05,.45,.1))),'kain',M,rona=(.35,.22,.14),ang=60);a.m(tabung([(1.0,.5,.0),(.72,.62,.0)],.05,6),'besi',M)
def buat():
    a=Adegan('gua_batu');R=peta('GUA_ROWS');isi=JALAN+'L';r=np.random.default_rng(4)
    ce=[(1.2,6.9,1.35,2.6),(13.8,6.9,1.35,2.6),(10.05,14.6,1.5,3.0),(4.75,14.7,1.25,2.6),(4.6,10.9,1.1,2.1),(10.4,11.2,1.1,2.1)]
    V,F=gua(a,R,isi,ceruk=ce,buka=[(7,-3,8,0),(7,20,8,23)],tinggi=3.2,lebar_naik=.45,kasar=.20,rasio=.42,stalak=.35,seed=8)
    a.m((V,F),'batu_orc',uv=uv_batu(V,F,SK['batu_orc']),ang=50)
    lantai_gua(a,R,JALAN,lap='lantai_orc');lava(a,R,e=6.);bibir(a,R,'batu_orc',.24,.26,jalan='MG')
    # gapura kayu raksasa
    for q in((5.0,1.05,10.0,1.05),(1.25,5.35,1.25,8.55) ,(13.75,5.35,13.75,8.55),(4.05,9.3,10.95,9.3),(4.95,13.1,10.05,13.1),(5.9,16.9,9.1,16.9)):
        tiang_raksasa(a,*q)
    # ceruk barat: tempa
    tempa(a,(.95,0,7.0),math.pi/2);landasan(a,(2.15,0,8.35),.5,1.15);a.barang('cross_pein_hammer',(2.12,.70,8.35),.8,1.8,R=roty(.8)@rotx(math.pi/2));a.barang('wooden_bucket_01',(2.15,0,5.6),.3,1.35)
    for i in range(4): a.m(kotak(.5,.035,.07,.008),'baja',T((1.65+.03*i,.0+.036*i,5.75),1.2+.12*i),rona=(.5,.5,.55))
    # ceruk timur: gudang senjata
    rak_senjata(a,(14.0,0,6.6),-math.pi/2,6,1.15);a.barang('wine_barrel_01',(13.6,0,8.0),.4,1.15);a.barang('wine_barrel_01',(14.2,0,7.75),1.4,1.05);a.barang('wooden_crate_01',(13.55,0,5.75),-1.3,1.5)
    for i,(z,y) in enumerate(((5.75,1.5),(7.9,1.6))): a.barang('kite_shield',(14.35,y-.4,z),-math.pi/2,1.05,R=roty(-math.pi/2)@rotx(-.08))
    # singgasana Panglima di ceruk timur K, batu sihir di ceruk barat
    a.m(kotak(1.9,.16,2.2,.04),'batu_halus',T((9.95,0,14.55)),rona=(.6,.55,.5))
    n0=len(a.b);takhta_orc(a,(0,0),1.18);M=T((10.1,.16,14.55),math.pi/2)  # menghadap barat
    for b in a.b[n0:]: b['P']=b['P']@M[:3,:3].T+M[:3,3];b['N']=b['N']@M[:3,:3].T
    kristal(a,(4.7,.12,14.6),11,1.75,(1.,.28,.12),condong=.42,lebar=.17);a.titik((5.2,1.1,14.6),(1.,.25,.10),90,.3);a.cahaya_halo((4.8,.9,14.6),3.0,(.42,.10,.03));a.m(putar([(1.0,0),(.95,.10),(.7,.16),(.0,.17)],9),'batu_orc',T((4.7,0,14.6)),ang=20)
    for i in range(5): t=-.9+i*.45;a.m(ubah(kotak(.16,.55+.2*(i%2),.12,.03),T((4.7+math.cos(t)*1.0,-.05,14.6+math.sin(t)*1.0),-t+math.pi/2)),'batu_halus',rona=(.5,.45,.42))
    # lingkar Panglima di lantai K
    from istana import cincin,cakram
    cakram(a,(7.5,14.5),1.25,.012,'batu_halus',(.55,.5,.47),32);cincin(a,(7.5,14.5),1.25,.05,.016,'besi',32);cincin(a,(7.5,14.5),.95,.025,.016,'besi',32)
    # ceruk kecil: tulang & bekal
    rangka(a,(4.45,0,10.9),.9,.62);karung(a,(10.35,0,11.35),1.15,3);a.barang('wooden_crate_01',(10.55,0,10.75),.4,1.5);a.barang('brass_pot_01',(10.55,.31,10.75),.4,1.4)
    # panji merah, rantai, kuali di atas lava
    for x,z,yw in((3.2,1.12,0),(11.8,1.12,0),(5.62,10.6,math.pi/2),(9.38,12.0,-math.pi/2)): panji(a,T((x,2.55,z),yw),.8,1.65,False)
    for x,z in((6.9,3.4),(8.1,3.4),(7.5,4.6)): rantai(a,(7.5+(x-7.5)*.5,1.75,4+(z-4)*.5),(x,4.4,z),22)
    a.m(putar([(.05,.95),(.34,1.02),(.50,1.25),(.50,1.55),(.56,1.62),(.50,1.62),(.44,1.5),(.0,1.45)],16),'besi',T((7.5,0,4.)),ang=40);
    for x,z in((3.6,1.35),(11.4,1.35),(5.7,16.4),(9.3,16.4)): rantai(a,(x,1.5,z),(x,3.3,z),14)
    # anglo & obor
    for x,z in((5.35,2.35),(9.65,2.35),(5.55,6.1) ,(9.45,6.1)): tungku_api(a,(x,0,z),1.1,OBOR,52,(1,.5,.16))
    for p,d in(((2.5,4.5),(-1,0)),((4.5,9.5),(-1,0)),((10.5,9.5),(1,0)),((5.5,11.5),(-1,0)),((9.5,12.5),(1,0)),((6.5,15.5),(-1,0)),((8.5,16.2),(1,0)),((1.4,2.5),(-1,0)),((13.6,2.5),(1,0))): obor_dinding(a,p,d,36)
    # Lorong Rahasia: rune ungu di lantai & dinding, menuju istana
    M,w=dinding((9.5,21.2),(5.5,21.2));ambang(a,M,-.6,5.2,3.4,0,(.50,.27,.85),(.02,.01,.05),3.);a.titik((7.5,1.3,19.4),(.62,.34,1.),42,.25);kristal(a,(6.93,-.03,18.6),5,.45,cahaya=6);kristal(a,(8.1,-.03,17.7),5,.4,cahaya=6)
    M,w=dinding((5.5,-1.),(9.5,-1.));ambang(a,M,-.6,5.2,3.4,0,(1.,.5,.2),(.18,.05,.02),4.);a.titik((7.5,1.4,-.4),(1.,.60,.36),16,.3)
    for c in((2.2,2.0),(12.7,4.6),(5.6,8.6),(9.2,10.4)): tumpuk_tulang(a,c,3,1.1)
    tengkorak(a,(7.5,2.55,13.1-.28),math.pi,3.6,tanduk=True)
    for x,z,e in((7.5,6.8,95),(3.2,3.2,60),(11.8,3.2,60),(7.5,11.2,70),(7.5,15.6,50)): a.titik((x,3.0,z),(.50,.68,1.),e,.6,False)
    bongkah(a,R,'MG',.8,(.45,.75),.33);campur(a,R,[0,0,15,20],16,.42,jalan='',genang=[(4.6,7.6,.8),(10.8,8.2,.7),(6.6,12.0,.6)]);a.meta['lapis2']=12
    a.meta['_lampu_arah']=[((7.5,.1,4.),40.)];a.meta.update(kotak=[0,0,0,15,4,20]);return a
if __name__=='__main__':
    c=len(sys.argv)>1 and sys.argv[1]=='cepat';a=buat();a.siap=cahaya_bongkah;a.selesai([0,0,15,20],20 if c else 64,(0,0,0),20 if c else 160,24 if c else 256,11.,(7.5,1.3,7.5))
