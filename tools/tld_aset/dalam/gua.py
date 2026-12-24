"""Gua Goblin."""
from gua_dasar import *
def takhta_orc(a,c,s=1.):
    """takhta batu Raja Orc Batu, menghadap utara (-z)"""
    M=T((c[0],0,c[1]),math.pi,s)
    def b(sx,sy,sz,x,y,z,r=(.62,.58,.55),l='gua',R=None): a.m(kotak(sx,sy,sz,.06,.7),l,M@T((x,y,z),R=R),rona=r)
    b(1.55,.24,1.3,0,0,0);b(1.12,.36,.86,0,.24,.0);b(1.2,1.75,.34,0,.24,-.42,R=rotx(-.08));b(.7,.5,.30,0,1.85,-.56,R=rotx(-.1))
    for x in(-1,1): b(.26,.62,.9,x*.60,.24,.02);b(.34,.12,.98,x*.60,.86,.02,(.5,.46,.42));tengkorak(a,(c[0]-x*.60*s,.97*s,c[1]-.42*s),math.pi,1.0*s)
    a.m(kotak(.86,.07,.72,.03),'kain',M@T((0,.60,.03)),rona=(.35,.10,.07));V,F=bidang((-.42,.6,-.20),(.84,0,0),(0,1.1,-.08),4,5);a.m((V,F),'kain',M,rona=(.35,.10,.07))
    tengkorak(a,(c[0],1.95*s,c[1]+.36*s),math.pi,2.3*s,lap='tulang',tanduk=True)
    for x in(-1,1):
        q=np.array([(x*.5,1.4,-.45),(x*.95,1.75,-.5),(x*1.15,2.3,-.4),(x*.98,2.85,-.2)]);t=np.linspace(0,3,11);warna(a,tabung(np.stack([np.interp(t,range(4),q[:,k]) for k in range(3)],1),.13,8,np.linspace(1,.08,11)),'tulang',M,ang=60)
        a.m(tabung([(x*1.05,0,.35),(x*1.03,1.5,.35)],.045,6),'balok',M,rona=(.6,.5,.4));tengkorak(a,M[:3,:3]@np.array([x*1.03,1.48,.35])+M[:3,3],math.pi,1.15*s,lap='tulang_tua')
def buat():
    a=Adegan('gua_goblin');R=peta('GUA_GOBLIN_ROWS');isi=JALAN+'~Z';r=np.random.default_rng(11)
    # ceruk barang rampasan di petak R (2 petak tebal) menempel lantai
    kand=[]
    for z in range(2,69):
        for x in range(2,59):
            if R[z][x]!='R': continue
            for dx,dz in((1,0),(-1,0),(0,1),(0,-1)):
                if g(R,x+dx,z+dz) in '=MG' and all(g(R,x-dx*k+dz*j,z-dz*k+dx*j)=='R' for k in(0,1,2) for j in(-1,0,1)) and all(g(R,x+dx+dz*j,z+dz+dx*j) in JALAN for j in(-1,0,1)): kand.append((x,z,dx,dz))
    r.shuffle(kand);cer=[]
    for c in kand:
        if all(math.hypot(c[0]-o[0],c[1]-o[1])>6.2 for o in cer): cer.append(c)
    print('  ceruk',len(cer))
    ce=[(x+.5+dx*.15,z+.5+dz*.15,.92,1.9) for x,z,dx,dz in cer]
    V,F=gua(a,R,isi,ceruk=ce,buka=[(29,-3,32,0),(29,72,32,75)])
    a.m((V,F),'gua',uv=uv_batu(V,F,SK['gua']),ang=55)
    lantai_gua(a,R,JALAN+'Z')
    # sungai
    W=61;V,F=bidang((0,-.20,36.4),(W,0,0),(0,0,-2.8),40,3);a.m((V,F),mat='air',uv=V[F][:,:,[0,2]],baur=False,ang=0)
    V,F=bidang((0,-.55,36.4),(W,0,0),(0,0,-2.8),30,1);a.m((V,F),'gua',rona=(.3,.42,.42))
    for z0,s in((34.0,1),(36.0,-1)):
        xs=np.linspace(0,W,200);n=np.interp(xs,np.linspace(0,W,140),r.normal(size=140))*.07;P=np.array([[(x,.004,z0-s*.25),(x,.015,z0+s*(.02+k)),(x,-.12,z0+s*(.12+k)),(x,-.6,z0+s*(.16+k*.5))] for x,k in zip(xs,n)]).reshape(-1,3);a.m(arahkan((P,kisi(199,3)),(0,1,s)),'gua',ang=45,rona=(.8,.8,.8))
    for x0 in(16,25,43): papan_jembatan(a,x0,x0+3,34,36)
    for i in range(46):
        x=r.uniform(.6,60.4);z=34.05 if r.random()<.5 else 35.95
        if any(b-.4<x<b+3.4 for b in(16,25,43)): continue
        n=['namaqualand_boulder_05','rock_07','boulder_01','namaqualand_boulder_04'][r.integers(4)];s={'rock_07':2.6,'boulder_01':.45,'namaqualand_boulder_04':.28,'namaqualand_boulder_05':.7}[n]*r.uniform(.6,1.2);a.barang(n,(x,-.24,z),r.uniform(0,6),s,rona=(.6,.62,.62))
    # obor
    ob=titik_obor(R)
    for p,d in ob:
        if d!=(0,0): obor_dinding(a,p,d,r.uniform(34,48))
        else:
            a.m(tabung([(p[0],0,p[1]),(p[0],1.2,p[1])],.045,7),'balok',rona=(.6,.5,.4));a.nyala((p[0],1.45,p[1]),.40,(1.,.5,.16));a.cahaya_halo((p[0],1.42,p[1]),1.5,(.34,.15,.045));a.titik((p[0],1.55,p[1]),OBOR,36,.07)
    print('  obor',len(ob))
    # isi ceruk
    br=a.barang
    for i,(x,z,dx,dz) in enumerate(cer):
        c=np.array([x+.5+dx*.05,0,z+.5+dz*.05]);yaw=math.atan2(dx,dz);u=np.array([dx,0,dz]);v_=np.array([dz,0,-dx]);k=i%6
        P=lambda f,s_,y=0.: c+u*f+v_*s_+np.array([0,y,0])
        if k==0: br('wine_barrel_01',P(-.15,-.35),.3,1.05);br('wine_barrel_01',P(-.05,.28),1.2,.95,R=roty(yaw)@rotz(math.pi/2)@np.diag([1,1,1.]) if False else None);br('wooden_crate_01',P(.28,.45),yaw+.3,1.2);karung(a,P(.3,-.05),1.1)
        elif k==1: jamur(a,P(.05,.1),8,.42,cahaya=12);jamur(a,P(.35,-.4),5,.25,cahaya=0)
        elif k==2: br('treasure_chest',P(-.1,0),yaw+.2,1.0,rona=(.7,.65,.6));tumpuk_tulang(a,(P(.35,.4)[0],P(.35,.4)[2]),2);br('kite_shield',P(-.25,-.52),yaw+.4,.9,R=roty(yaw+.4)@rotx(-.25));br('brass_goblets',P(.32,-.25),1,1.)
        elif k==3: rangka(a,P(.0,0,.0),yaw+math.pi/2+.15,.62)
        elif k==4: br('wooden_crate_01',P(-.2,.2),yaw,1.5);br('wooden_crate_01',P(-.2,.2,.30),yaw+.5,1.2);br('wicker_basket_02',P(.25,-.3),1,1.7);br('brass_pot_02',P(.35,.3),2,1.3);br('antique_estoc',P(-.1,-.5),yaw,.9,R=roty(yaw)@rotx(-.3)@rotz(math.pi));karung(a,P(.0,-.25),1.0,2)
        else: br('stone_fire_pit',P(.12,0),0,.72);a.nyala(P(.12,0,.30),.5,(1.,.5,.16));a.nyala(P(.10,.1,.24),.34,(1.,.6,.22));a.cahaya_halo(P(.12,0,.3),1.9,(.36,.16,.05));a.titik(P(.2,0,.45),OBOR,42,.12);br('brass_pot_01',P(-.35,.45),1,1.5);br('wooden_stool_02',P(-.3,-.45),yaw,2.2)
    # jamur berpendar & jaring di kaki dinding (petak R tepi)
    tepi=[(x,z,dx,dz) for z in range(1,71) for x in range(1,60) if R[z][x]=='R' for dx,dz in((1,0),(-1,0),(0,1),(0,-1)) if g(R,x+dx,z+dz) in '=MGX']
    r.shuffle(tepi);jm=[]
    for x,z,dx,dz in tepi:
        p=(x+.5+dx*.52,z+.5+dz*.52)
        if all(math.hypot(p[0]-o[0],p[1]-o[1])>5.0 for o in jm) and all(math.hypot(p[0]-q[0][0],p[1]-q[0][1])>2.6 for q in ob): jm.append(p);jamur(a,(p[0],0,p[1]),int(r.integers(4,8)),r.uniform(.2,.34),cahaya=8)
    print('  jamur',len(jm))
    n=0
    for x,z,dx,dz in tepi:
        if (dx,dz) in((1,0),(-1,0)) and g(R,x+dx,z-1)=='R' and n<16:
            c=(x+(1 if dx>0 else 0),2.35,z+.02);jaring(a,T((c[0]-dx*.15,1.35,z+.10),0 if dx>0 else math.pi) if dx>0 else T((c[0]+.15,1.35,z+.10),R=np.diag([-1.,1,1])),1.1);n+=1
    for z in range(72):
        for x in range(61):
            if R[z][x]=='X': tumpuk_tulang(a,(x+.5,z+.5),4)
    takhta_orc(a,(30.5,61.5),1.05)
    for x in(27.6,33.4): tungku_api(a,(x,0,61.2),1.15,OBOR,75,(1,.5,.16))
    for x,z,yw,s in((21.2,62.6,.5,1.2),(40.2,64.2,2.6,1.25),(24.0,21.9,.2,.9) ,(4.6,31.3,1.2,.9),(56.3,28.8,2.0,.9)): rangka(a,(x,0,z),yw,s*.8)
    # celah cahaya dingin di langit-langit balai besar
    for x,z,e in((28.5,9.0,90),(28.5,23,110),(28.5,46.8,120),(30.5,57,120),(8,29.5,60),(52.5,29.5,60),(16,48,50),(45,48,50)):
        a.titik((x,3.9,z),(.42,.66,1.),e,.5,False)
        for k in range(2):
            t=.5+k*1.57;U=np.array([math.cos(t),0,math.sin(t)])*.7;A=np.array([x,4.4,z])-U/2;D=np.array([.35,-4.4,.2]);Q=np.array([A,A+U,A+U*1.9+D-U*.45,A+D-U*.45]);a.m((Q,np.array([[0,1,2],[0,2,3]])),mat='sinar',uv=np.array([[[0,0],[1,0],[1,1]],[[0,0],[1,1],[0,1]]],float),baur=False,ang=0,rona=(.34,.5,.72))
    # isian dingin redup di sepanjang lorong
    il=[(x,z) for z in range(72) for x in range(61) if R[z][x] in '=MG~'];r.shuffle(il);fl=[]
    for x,z in il:
        if all(math.hypot(x-o[0],z-o[1])>4.6 for o in fl): fl.append((x,z));a.titik((x+.5,2.1,z+.5),(.45,.62,1.),11,.6,False)
    # pintu keluar
    M,w=dinding((28.5,-1.2),(32.5,-1.2));ambang(a,M,-.6,5.2,3.8,0,(.95,1.,.92),(.12,.17,.18),3.5);a.titik((30.5,1.7,-.2),(.75,.95,1.),110,.4)
    M,w=dinding((32.5,73.2),(28.5,73.2));ambang(a,M,-.6,5.2,3.8,0,(1.,.45,.14),(.14,.03,.015),3.);a.titik((30.5,1.6,71.6),(1.,.42,.14),90,.4)
    bongkah(a,R,'=MGX')
    campur(a,R,[0,0,61,72],8,.52,genang=[(30.5,9.5,1.1),(26,24,1.4),(30,45,1.5),(8,30,1.2),(53,30,1.3),(35.5,57.4,1.4),(25,63.5,1.2),(9,15,.8),(17,38,1.),(44.5,22,1.)])
    a.meta['_lampu_arah']=[];a.meta.update(kotak=[0,0,0,61,4.5,72]);return a
if __name__=='__main__':
    c=len(sys.argv)>1 and sys.argv[1]=='cepat';a=buat();a.siap=cahaya_bongkah;a.selesai([0,0,61,72],8 if c else 28,(0,0,0),20 if c else 128,16 if c else 160,11.,(30.5,1.4,46.8))
