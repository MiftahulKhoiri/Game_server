"""Arena pertarungan dalam: kamera tetap di (0,1.25,3.7) memandang (0,.75,0), petarung di z=0. Pakai: arena.py [cepat] [nama ...]"""
from benteng import *
from istana import kubah_langit,cincin,cakram,buttress,menara
def geser(a,dx,dz):
    for b in a.b: b['P']=b['P']+np.array([dx,0,dz])
    for l in a.lampu:
        if 'p' in l: l['p'][0]+=dx;l['p'][2]+=dz
    for L in(a.api,a.halo):
        for q in L: q[0]+=dx;q[2]+=dz
GUA=["RRRRRRRRRRRRRRRR","RRRRRMMMMMMRRRRR","RRRRMMMMMMMMRRRR","RRRMMMMMMMMMMRRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRMMMMMMMMMMMMRR","RRRRRRRRRRRRRRRR"]
def gua_goblin():
    a=Adegan('arena_gua_goblin');R=GUA;V,F=gua(a,R,JALAN,ceruk=[(5.4,1.2,1.1,2.),(10.9,1.6,1.1,2.)],tinggi=3.6,rasio=.36,seed=21);a.m((V,F),'gua',uv=uv_batu(V,F,3.),ang=55);lantai_gua(a,R,JALAN)
    for p,d in(((5.5,2.6),(0,-1)),((10.6,2.7),(0,-1)),((2.6,5.0),(-1,0)),((13.4,5.0),(1,0))): obor_dinding(a,p,d,62,1.55)
    b=a.barang;b('wine_barrel_01',(4.9,0,1.9),0,1.1);b('wooden_crate_01',(4.2,0,2.7),.4,1.5);karung(a,(5.6,0,1.7),1.1);b('treasure_chest',(10.9,0,1.8),-.2,1.1);tumpuk_tulang(a,(10.2,2.3),4,1.2);b('kite_shield',(11.7,0,2.2),-.5,.9,R=roty(-.5)@rotx(-.3));rangka(a,(7.9,0,1.55),.1,.85)
    for x,z,u in((3.0,4.1,.4),(12.9,4.0,.45),(6.6,1.35,.35),(9.4,1.35,.3)): jamur(a,(x,0,z),7,u,cahaya=16)
    for x,z in((8,3.5),(5,6),(11,6)): a.titik((x,3.,z),(.45,.65,1.),34,.6,False)
    campur(a,R,[0,0,16,13],16,.5,jalan='',genang=[(6.2,7.2,.9),(10.4,5.6,.9)]);return a,R,[0,0,16,13],(8,1.2,6)
def gua_batu():
    a=Adegan('arena_gua_batu');R=GUA;V,F=gua(a,R,JALAN,ceruk=[(8,.9,2.0,2.7)],tinggi=3.5,kasar=.2,stalak=.3,rasio=.4,seed=23);a.m((V,F),'batu_orc',uv=uv_batu(V,F,2.2),ang=50);lantai_gua(a,R,JALAN,lap='lantai_orc')
    tiang_raksasa(a,5.6,2.0,10.4,2.0,2.9);tiang_raksasa(a,2.4,4.2,2.4,8.,2.9);tiang_raksasa(a,13.6,4.2,13.6,8.,2.9)
    tempa(a,(8,0,.9),0);landasan(a,(9.7,0,2.0),.4,1.2);rak_senjata(a,(3.9,0,3.0),.75,5,1.1);a.barang('wine_barrel_01',(12.3,0,3.2),0,1.2);a.barang('wooden_crate_01',(11.6,0,2.6),.4,1.5)
    for x in(4.7,11.3): panji(a,T((x,2.5,2.25+.0),0),.8,1.6,False);tungku_api(a,(x+(.5 if x<8 else -.5),0,3.2),1.1,OBOR,70,(1,.5,.16))
    for p,d in(((2.6,6.0),(-1,0)),((13.4,6.0),(1,0))): obor_dinding(a,p,d,55,1.55)
    for x in(6.6,9.4): rantai(a,(x,1.7,2.0),(x,2.9,2.0),12)
    tengkorak(a,(8,2.72,2.25),0,2.6,tanduk=True)
    for x,z in((8,3.5),(5,6),(11,6)): a.titik((x,3.,z),(.55,.62,.85),26,.6,False)
    campur(a,R,[0,0,16,13],16,.4,jalan='',genang=[(10.2,6.2,.8)]);a.meta['lapis2']=12;return a,R,[0,0,16,13],(8,1.2,6)
def ruang_takhta():
    a=Adegan('arena_ruang_takhta');H=6.2;R=["O"*16]*13;R=[r if i!=1 else "L"*16 for i,r in enumerate(R)];lantai_petak(a,R,'O','marmer');lava(a,R,e=5.);bibir(a,R)
    for x0 in(.5,3.5,9.5,12.5): bay_jendela(a,(x0,1),(x0+3,1),H,.95,2.6,'kaca' if x0 in(3.5,12.5) else 'kaca2',terang=3.)
    M,w=dinding((6.5,1),(9.5,1));a.m(bidang((0,0,0),(w,0,0),(0,H,0),4,9),'batu_gotik',M,ang=0,acak=False);rr=1.15;yc=2.35;t=np.linspace(0,2*math.pi,33);V=np.vstack([[w/2,yc,.05],np.c_[w/2+np.cos(t)*rr,yc+np.sin(t)*rr,np.full(33,.05)]]);F=np.array([[0,i+1,i+2] for i in range(32)]);uv=np.stack([(V[:,0]-w/2)/rr/2.02+.5,.5-(V[:,1]-yc)/rr/2.02],1);a.m((V,F),M=M,uv=uv[F],mat='mawar',emit=dict(tex='mawar_a',e=5.),ang=0);a.m(sapu(bundar(.10,7),[(w/2+math.cos(x)*1.2,yc+math.sin(x)*1.2,.06) for x in np.linspace(0,2*math.pi,33)[:-1]],up=(0,0,1),tutup=True),'emas',M,ang=60)
    for x in(.5,3.5,6.5,9.5,12.5,15.5): pilaster(a,x,1,(0,1),H,3.6)
    for x in(4.2,11.8): pilar(a,x,3.6,3.6);panji(a,T((x,3.0,4.05),0),.6,1.5);[lilin(a,(x+q,.24,4.0),3,.07) for q in(-.35,.35)];a.titik((x,.7,4.4),LILIN,26,.06)
    for x in(3.5,12.5): penjaga(a,(x,-.1,1.75),0,1.1,.7)
    for x in(6.1,9.9): tungku_api(a,(x,0,2.9),1.1,LILIN,80,(1,.55,.2))
    for x,u in((1.6,1.),(14.4,1.),(6.9,.7),(9.2,.7)): kristal(a,(x,-.05,1.5),8,u,cahaya=8)
    karpet(a,6.9,9.1,2.1,6.2);cakram(a,(8,7.5),2.4,.010,'batu_halus',(.42,.40,.42));cincin(a,(8,7.5),2.4,.05,.014);V,F=bidang((5.7,.02,9.8),(4.6,0,0),(0,0,-4.6),1,1);a.m((V,F),mat='lingkar',uv=np.stack([(V[F][:,:,0]-5.7)/4.6,(V[F][:,:,2]-5.2)/4.6],2),baur=False,rona=(.50,.28,.85),ang=0)
    for x in(3,8,13): a.titik((x,4.6,6.),(.55,.68,1.),60,.6,False)
    a.surya((.35,-.55,.75),(.86,.90,1.),10,.02);a.meta['kotak']=[0,0,1,16,6,13];return a,R,[0,0,16,13],(8,1.2,6.5)
def istana_kegelapan():
    a=Adegan('arena_istana_kegelapan');H=4.4;R=["O"*16]*13;lantai_petak(a,R,'O','batu_halaman')
    for x0 in(.5,3.5,9.5,12.5): bay_jendela(a,(x0,1),(x0+3,1),H,.95,2.4,'kaca' if x0 in(3.5,12.5) else 'kaca2',terang=3.);M,w=dinding((x0,1),(x0+3,1));[a.m(kotak(.42,.5,.3,.03),'batu_halus',M@T(((i+.5)*w/4,H,-.1))) for i in range(4)]
    from istana import gerbang
    M,w=dinding((6.5,1),(9.5,1));gerbang(a,M,w,H+1.6,2.2,1.9);ambang(a,M,.2,2.6,3.6,-.9,(1.,.62,.30),(.08,.03,.03),3.);a.titik((8,1.2,1.4),LILIN,40,.2)
    for x in(.5,3.5,6.4,9.6,12.5,15.5): buttress(a,x,1,(0,1),H)
    for x in(4.4,11.6): pilar(a,x,3.6,3.2);kristal(a,(x,4.25,3.6),1,.9,condong=0,lebar=.3,cahaya=4)
    for x in(5.6,10.4): penjaga(a,(x,0,1.9),0,1.15,.55)
    for x in(6.1,9.9): tungku_api(a,(x,0,3.0),1.1,LILIN,85,(1,.55,.2))
    for x,u in((1.6,.9),(14.4,.9)): kristal(a,(x,0,1.9),8,u,cahaya=8)
    karpet(a,6.9,9.1,.2,12.8)
    a.grup='@Siluet'
    for x,z,r_,h in((-1.5,-6,2.,10.),(17.5,-6,2.,10.),(4.5,-9,2.,13),(11.5,-9,2.,13)): menara(a,x,z,r_,h)
    a.grup='';kubah_langit(a,(8,6),55);a.surya((.45,-.62,-.35),(.62,.78,1.),3.4,.025);a.meta['kotak']=[0,0,1,16,9,13];return a,R,[0,0,16,13],(8,1.2,6.5)
SEMUA=dict(gua_goblin=gua_goblin,gua_batu=gua_batu,istana_kegelapan=istana_kegelapan,ruang_takhta=ruang_takhta)
if __name__=='__main__':
    q=sys.argv[1:];c='cepat' in q
    for n in [x for x in q if x in SEMUA] or SEMUA:
        print('== arena',n,flush=True);a,R,k,pp=SEMUA[n]();geser(a,-8,-7.5);k=[k[0]-8,k[1]-7.5,k[2],k[3]]
        if 'gua' in n: a.meta['kotak']=[-7,0,-7,7,4,5]
        else: g=a.meta['kotak'];a.meta['kotak']=[g[0]-8,g[1],g[2]-7.5,g[3]-8,g[4],g[5]-7.5]
        a.selesai(k,24 if c else 64,(.07,.085,.12) if n=='istana_kegelapan' else (.02,.024,.034),16 if c else 80,16 if c else 128,40.,(pp[0]-8,pp[1],pp[2]-7.5))
