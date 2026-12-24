"""Gua organik dari petak: medan jarak + derau -> marching cubes -> dinding, langit-langit, stalaktit, stalagmit; perlengkapan gua."""
from gotik import *
from takhta import peta
from scipy import ndimage as ndi
from skimage import measure
JALAN='.=fTBDMGKOX'
OBOR=(1.,.61,.31);JAMUR=(.16,.85,.72)
def jit(x,z,s=0):
    h=(x*73856093)^(z*19349663)^(s*83492791);return (h&0xFFFF)/65535.
def g(R,x,z): return R[z][x] if 0<=z<len(R) and 0<=x<len(R[z]) else ''
def titik_obor(R,jarak=6.5):
    """sama dengan WorldBuild.cave_torch_spots"""
    H=len(R);W=len(R[0]);must=[]
    for z in range(H):
        for x in range(W):
            t=R[z][x]
            if t=='Z': must+=[(x-3,z),(x+3,z)]
            elif t=='B' and g(R,x,z-1)!='B' and g(R,x-1,z)!='B': must+=[(x-1,z-1),(x+3,z-1),(x-1,z+2),(x+3,z+2)]
    m=W//2;must+=[(m-2,2),(m+2,2),(m-2,H-3),(m+2,H-3)];til=[t for t in must if g(R,*t) and g(R,*t) in JALAN]
    def wd(t):
        for d in((-1,0),(1,0),(0,-1),(0,1)):
            if g(R,t[0]+d[0],t[1]+d[1])=='R': return d
        return (0,0)
    c=sorted((jit(x,z,71),x,z) for z in range(H) for x in range(W) if R[z][x] in JALAN and R[z][x]!='B')
    for _,x,z in c:
        if wd((x,z))!=(0,0) and all(math.hypot(o[0]-x,o[1]-z)>=jarak for o in til): til.append((x,z))
    return [((t[0]+.5,t[1]+.5),wd(t)) for t in til]
def derau3(shape,sel,seed):
    r=np.random.default_rng(seed);k=[max(2,int(math.ceil(n/sel))+3) for n in shape];a=r.random(k).astype(np.float32)
    return ndi.zoom(a,[ (n+2*sel)/ (kk-1) if False else sel for n,kk in zip(shape,k)],order=1)[:shape[0],:shape[1],:shape[2]]*2-1
def ringankan(V,F,ratio):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('d');me.from_pydata(V.tolist(),[],F.tolist());o=bpy.data.objects.new('d',me);bpy.context.scene.collection.objects.link(o)
    m=o.modifiers.new('d','DECIMATE');m.ratio=ratio;ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());q=ev.to_mesh();q.calc_loop_triangles()
    A=np.empty(len(q.vertices)*3,np.float32);q.vertices.foreach_get('co',A);T_=np.empty(len(q.loop_triangles)*3,np.int32);q.loop_triangles.foreach_get('vertices',T_);return A.reshape(-1,3).astype(float),T_.reshape(-1,3)
def uv_batu(V,F,s):
    """proyeksi kotak dengan sumbu dihaluskan antar tetangga supaya sambungan sedikit"""
    A=V[F];n=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9;m=len(F)
    C=sparse.csr_matrix((np.ones(3*m),(np.repeat(np.arange(m),3),F.ravel())),shape=(m,len(V)));w=np.abs(n)**3
    for _ in range(5): w=C@((C.T@w)/np.maximum(1,np.asarray(C.sum(0)).ravel())[:,None])/3
    w[:,1]*=.8;d=w.argmax(1);U=np.empty((m,3,2))
    for a,(i,j,q) in enumerate(((2,1,-1),(0,2,1),(0,1,-1))): k=d==a;U[k,:,0]=A[k][:,:,i]/s;U[k,:,1]=A[k][:,:,j]/s*q
    return U
def gua(a,R,lantai,lap='gua',ceruk=(),v=.25,tinggi=3.1,lebar_naik=.55,maks=6.2,kasar=.42,rasio=.32,stalak=1.,buka=(),seed=3):
    """bangun dinding; ceruk=[(x,z,jari,tinggi)]; buka=[(x0,z0,x1,z1)] bidang keluar peta (pintu) yang diteruskan"""
    H=len(R);W=len(R[0]);n=int(round(1/v));pad=4
    m=np.zeros((W+2*pad,H+2*pad),bool)
    for z in range(H):
        for x in range(W): m[x+pad,z+pad]=R[z][x] in lantai
    for x0,z0,x1,z1 in buka: m[x0+pad:x1+pad,z0+pad:z1+pad]=True
    q=4;fine=np.kron(m,np.ones((n*q//2,)*2,bool)) if False else np.kron(m,np.ones((n,n),bool))
    d=(ndi.distance_transform_edt(~fine)-ndi.distance_transform_edt(fine)).astype(np.float32)*v
    d+=np.where(d>0,-.5*v,.5*v);d=ndi.gaussian_filter(d,.8)
    dalam=ndi.gaussian_filter(np.maximum(-d,0),2.)
    NX,NZ=d.shape;NY=int(maks/v)+6;y=(np.arange(NY)-3)*v
    xs=(np.arange(NX)+.5)*v-pad;zs=(np.arange(NZ)+.5)*v-pad
    n1=derau3((NX,NY,NZ),int(1.7/v),seed);n2=derau3((NX,NY,NZ),int(.75/v),seed+1);n3=derau3((NX,NY,NZ),max(2,int(.38/v)),seed+2)
    N=n1*.6+n2*.32+n3*.16
    ny=derau3((NX,1,NZ),int(2.5/v),seed+5)[:,:1,:]
    Y=y[None,:,None]
    # dinding: maju sedikit di kaki, menganga di 1..2.4, menutup di atas
    off=.10+.38*np.clip((Y-.5)/1.6,0,1)-.10*np.clip(1-Y/.4,0,1)
    f=d[:,None,:]-off-kasar*np.clip(N,-.30,1)*np.clip(.35+Y*.5,.35,1.)   # >0 batu
    ceil=tinggi+lebar_naik*np.minimum(dalam,4.5)[:,None,:]+.45*ny
    ceil=np.minimum(ceil,maks-.3)
    f=np.maximum(f,(Y-ceil)*.8+kasar*.9*N)
    r=np.random.default_rng(seed+9)
    def kerucut(cx,cz,rr,y0,y1,atas):
        i0,i1=np.searchsorted(xs,[cx-rr*1.5-.3,cx+rr*1.5+.3]);k0,k1=np.searchsorted(zs,[cz-rr*1.5-.3,cz+rr*1.5+.3])
        X,Z=np.meshgrid(xs[i0:i1],zs[k0:k1],indexing='ij');h=np.hypot(X-cx,Z-cz)[:,None,:];t=np.clip((y-y0)/(y1-y0),0,1);t=t if atas else 1-t
        prof=rr*(t**.8)[None,:,None];pot=np.where((y>=y0-.1)&(y<=y1+.4),0,9)[None,:,None];s=prof-h-pot;f[i0:i1,:,k0:k1]=np.maximum(f[i0:i1,:,k0:k1],s)
    for x,z,rr,hh in ceruk:
        X,Z=np.meshgrid(xs,zs,indexing='ij');e=1-np.sqrt(((X-x)/rr)[:,None,:]**2+((Z-z)/rr)[:,None,:]**2+(np.maximum(Y-.5,0)/(hh-.5))**2);f=np.minimum(f,-e*rr*.9+.16*N)
    # stalaktit & stalagmit
    il=np.argwhere(m)
    for (i,k) in il:
        x,z=i-pad,k-pad
        if not(0<=x<W and 0<=z<H): continue
        for _ in range(2):
            if r.random()<.42*stalak:
                cx,cz=x+r.random(),z+r.random();a_=int((cx+pad)/v);b_=int((cz+pad)/v);c_=float(ceil[a_,0,b_]);l=r.uniform(.5,1.6)*(1 if c_>3.6 else .6);kerucut(cx,cz,r.uniform(.13,.30),max(2.05,c_-l),c_+.2,True)
    for z in range(H):
        for x in range(W):
            if R[z][x]=='R' and any(g(R,x+dx,z+dz) in lantai and g(R,x+dx,z+dz) for dx,dz in((1,0),(-1,0),(0,1),(0,-1))) and r.random()<.34*stalak:
                dx,dz=next((dx,dz) for dx,dz in((1,0),(-1,0),(0,1),(0,-1)) if g(R,x+dx,z+dz) in lantai and g(R,x+dx,z+dz))
                for _ in range(r.integers(1,4)): kerucut(x+.5+dx*r.uniform(.25,.46)+dz*r.uniform(-.4,.4),z+.5+dz*r.uniform(.25,.46)+dx*r.uniform(-.4,.4),r.uniform(.10,.24),-.3,r.uniform(.45,1.5),False)
    f[:, y<-.45,:]=1 if False else f[:, y<-.45,:]
    # potong lantai: di bawah -0.3 dianggap kosong tertutup
    f=np.clip(f,-1.5,1.5)
    f[0]=f[-1]=1.;f[:,:,0]=f[:,:,-1]=1.;f[:,-1]=1.
    V,F,_,_=measure.marching_cubes(f.astype(np.float32),0.,spacing=(v,v,v),gradient_direction='ascent')
    V=V+np.array([xs[0],y[0],zs[0]])
    A=V[F];c=A.mean(1);F=F[c[:,1]>-.32]
    # orientasi: normal harus ke rongga (f mengecil)
    A=V[F];nn=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);cc=A.mean(1)+nn/(np.linalg.norm(nn,axis=1,keepdims=True)+1e-9)*.12;s=ndi.map_coordinates(f,((cc-np.array([xs[0],y[0],zs[0]]))/v).T,order=1)
    if (s>0).mean()>.5: F=F[:,::-1]
    V,inv=np.unique(np.round(V,5),axis=0,return_inverse=True);F=inv.ravel()[F];print('  MC',len(F),end=' ')
    # langit-langit jauh lebih kasar tidak apa: satu rasio
    V,F=ringankan(V,F,rasio);print('->',len(F),flush=True)
    a.sdf=(f,xs,y,zs,v)
    return V,F
def lantai_gua(a,R,isi,lap='gua_lantai',pinggir=1):
    """petak lantai + satu petak masuk ke bawah dinding"""
    H=len(R);W=len(R[0]);M=[]
    for z in range(-1,H+1):
        s=''
        for x in range(-1,W+1):
            ok=g(R,x,z) in isi and g(R,x,z)!='' or any(g(R,x+i,z+j) in isi and g(R,x+i,z+j)!='' for i in(-1,0,1) for j in(-1,0,1)) and g(R,x,z) in('R','')
            s+='1' if ok else ' '
        M.append(s)
    L=[]
    for z,r in enumerate(M):
        x=0
        while x<len(r):
            if r[x]=='1':
                e=x
                while e<len(r) and r[e]=='1' and e-x<8: e+=1
                L.append(bidang((x-1,0,z),(e-x,0,0),(0,0,-1),1,1));x=e
            else: x+=1
    V,F=gabung(L);a.m((V,F),lap,uv=V[F][:,:,[0,2]]/SK[lap],mat='lantai',N=np.broadcast_to(np.array([0,1.,0]),(len(F),3,3)))
def campur(a,R,kotak,rapat=8,basah=.5,jalan='=',seed=5,genang=()):
    """peta campuran lantai: R basah/genangan, G jalan tanah terinjak, B kerikil"""
    x0,z0,w,h=kotak;Wd,Hd=int(w*rapat),int(h*rapat);H=len(R)
    def m(ch): 
        q=np.zeros((Hd,Wd),np.float32)
        for z in range(H):
            for x,c in enumerate(R[z]):
                if c in ch: i=int((z-z0)*rapat);j=int((x-x0)*rapat);q[max(0,i):i+rapat,max(0,j):j+rapat]=1
        return q
    from tekstur import noise
    n=int(2**math.ceil(math.log2(max(Wd,Hd))));k=[noise(n,(3+i,9),seed+i)[:Hd,:Wd] for i in range(3)];n1=noise(n,(4,9),seed+7)[:Hd,:Wd]
    J=np.clip(ndi.gaussian_filter(m(jalan),rapat*.35)+(n1-.5)*.8,0,1);G=np.clip(ndi.gaussian_filter(m('GX'),rapat*.4)+(k[1]-.5)*.9,0,1)
    B=np.clip((k[0]-(1-basah*.62))*7,0,1)*(1-.65*ndi.gaussian_filter(m(jalan),rapat*.3))
    Y,X=np.mgrid[0:Hd,0:Wd];X=X/rapat+x0;Y=Y/rapat+z0
    for gx,gz,gr in genang: B=np.maximum(B,np.clip((1-np.hypot(X-gx,Y-gz)/gr+(k[2]-.5)*.5)*4,0,1))
    simpan('terang_campur_'+a.nama,np.dstack([ndi.gaussian_filter(B,.8),J,G]),mode=0,mip=False,q=94);a.meta['campur']=1
# ---------- perlengkapan ----------
_tk=None
def tengkorak(a,p,yaw=0.,s=1.,lap='tulang',R=None,tanduk=False,rona=(1,1,1)):
    """tengkorak dari medan jarak (sekali), ±260 segitiga; menghadap +z; tinggi ±0.2"""
    global _tk
    if _tk is None:
        n=34;q=np.linspace(-1.1,1.1,n);X,Y,Z=np.meshgrid(q,q,q,indexing='ij');el=lambda c,r:np.sqrt(((X-c[0])/r[0])**2+((Y-c[1])/r[1])**2+((Z-c[2])/r[2])**2)-1
        f=el((0,.25,-.15),(.62,.60,.78))*.6;sm=lambda a_,b_,k=.12:-k*np.log(np.exp(-a_/k)+np.exp(-b_/k));f=sm(f,el((0,-.25,.35),(.40,.42,.38))*.4);f=sm(f,el((0,-.62,.38),(.30,.16,.30))*.3)
        for x in(-1,1): f=sm(f,el((x*.42,-.02,.35),(.16,.10,.28))*.2);f=np.maximum(f,-el((x*.24,.05,.62),(.19,.18,.36))*.25)
        f=np.maximum(f,-el((0,-.24,.78),(.10,.15,.22))*.2);f=np.maximum(f,-el((0,-.52,.72),(.30,.035,.3))*.15)
        V,F,_,_=measure.marching_cubes(f,0,spacing=(q[1]-q[0],)*3);V-=1.1;A=V[F];nn=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0])
        if (nn*A.mean(1)).sum()<0: F=F[:,::-1]
        V,F=ringankan(V,F,300/len(F));V[:,1]-=V[:,1].min();_tk=(V*.12,F)
    M=T(p,yaw,s,R=R);warna(a,_tk,lap,M,ang=50,rona=rona)
    if tanduk:
        for x in(-1,1): warna(a,tabung([(x*.05,.15,.0),(x*.13,.19,-.01),(x*.18,.27,.02),(x*.17,.35,.06)],.026,6,[1,.85,.55,.1]),lap,M,ang=60,rona=rona)
def tulang(a,p,yaw,l=.3,r=.018,rona=(1,1,1),kemiringan=0.):
    M=T(p,R=roty(yaw)@rotz(kemiringan));warna(a,tabung([(-l/2,r,0),(-l*.38,r,0),(0,r*1.3,.01),(l*.38,r,0),(l/2,r,0)],r,5,[1.9,1,.8,1,1.9]),'tulang',M,ang=60,rona=rona)
def tumpuk_tulang(a,c,n=4,s=1.):
    r=a.rng
    for i in range(n): t=r.uniform(0,6.28);d=r.uniform(.05,.33);tengkorak(a,(c[0]+math.sin(t)*d,0 if i else .0,c[1]+math.cos(t)*d),r.uniform(0,6.28),s*r.uniform(.85,1.15),R=roty(r.uniform(0,6.28))@rotx(r.uniform(-.4,.3)),lap='tulang' if r.random()<.6 else 'tulang_tua')
    for i in range(n+3): t=r.uniform(0,6.28);d=r.uniform(0,.42);tulang(a,(c[0]+math.sin(t)*d,.0,c[1]+math.cos(t)*d),r.uniform(0,6),r.uniform(.18,.34)*s)
def rangka(a,p,yaw,s=1.):
    """kerangka binatang besar rebah: tulang punggung, rusuk melengkung, tengkorak bertanduk"""
    M=T(p,yaw,s);q=np.array([(-1.25,.10,0),(-.9,.34,.03),(-.4,.52,0),(.15,.50,0),(.6,.38,.02),(1.0,.2,.05)]);t=np.linspace(0,5,16);sp=np.stack([np.interp(t,range(6),q[:,k]) for k in range(3)],1)
    warna(a,tabung(sp,.05,6,1+.35*(np.arange(16)%2)),'tulang',M,ang=50)
    for i in range(8):
        b=sp[3+i];l=.52-.045*abs(i-3)
        for x in(-1,1): warna(a,tabung([b,b+[0.02,.02,x*l*.55],b+[.05,-l*.45,x*l*.85],b+[.07,-b[1]+.02,x*l*.62]],.026,5,[1.1,1,.8,.4]),'tulang',M,ang=60)
    tengkorak(a,M[:3,:3]@np.array([1.28,.03,.05])+M[:3,3],yaw+math.pi/2,2.1*s,tanduk=True)
def jamur(a,p,n=5,uk=.3,c=JAMUR,cahaya=4.):
    r=a.rng
    for i in range(n):
        t=r.uniform(0,6.28);d=r.uniform(0,uk*.8) if i else 0;h=uk*r.uniform(.4,1.)*(1.2 if i==0 else 1);w=h*r.uniform(.42,.62);q=np.array(p,float)+np.array([math.sin(t)*d,0,math.cos(t)*d]);R_=roty(t)@rotx(r.uniform(.0,.28));M=T(q,R=R_)
        warna(a,putar([(w*.20,-.05),(w*.15,h*.5),(w*.17,h*.86)],6),'gading',M,ang=60,rona=(.7,1.,.95))
        a.m(putar([(w,h*.80),(w*.93,h*.92),(w*.62,h*1.10),(w*.25,h*1.19),(.0001,h*1.21)],10),M=M,mat='kristal',rona=np.array(c)*np.array([1.,.62,.72]),ang=70,emit=dict(c=list(c),e=1.6))
        a.m(putar([(w*.17,h*.84),(w*.95,h*.80)],10),M=M,mat='pendar',rona=np.array(c)*.8+.05,ang=70)
    if cahaya: a.titik(np.array(p)+np.array([0,uk*1.5,0]),c,cahaya,.12);a.cahaya_halo(np.array(p)+np.array([0,uk*.8,0]),uk*4,np.array(c)*.13)
def obor_dinding(a,p,d,daya=34.,y=1.35,warna_=OBOR):
    """obor besi miring di dinding; d = arah dinding"""
    yaw=math.atan2(-d[0],-d[1]);b=np.array([p[0]+d[0]*.55,y,p[1]+d[1]*.55]);M=T(b,yaw)
    a.m(kotak(.16,.34,.05,.012),'besi',M@T((0,-.32,.0)));a.m(tabung([(0,-.2,.02),(0,-.22,.16),(0,-.12,.22)],.018,5),'besi',M,ang=70)
    a.m(tabung([(0,-.42,.12),(0,.12,.30)],.034,7),'balok',M,ang=60,rona=(.6,.5,.4));a.m(putar([(.045,0),(.075,.05),(.07,.15),(.05,.18)],8),'polos',M@T((0,.05,.275),R=rotx(.32)),uv=pal('arang'),ang=50)
    a.m(sapu(bundar(.009,4),[(math.sin(t)*.08,.13,.30+math.cos(t)*.08) for t in np.linspace(0,2*math.pi,9)[:-1]],tutup=True),'besi',M,ang=70)
    q=M[:3,:3]@np.array([0,.33,.35])+M[:3,3];a.nyala(q,.40,(1.,.50,.16));a.nyala(q+[.02,-.07,.02],.26,(1.,.62,.25));a.cahaya_halo(q,1.5,(.34,.15,.045));a.titik(q+np.array([0,.06,0])-np.array([d[0],0,d[1]])*.12,warna_,daya,.07)
def karung(a,p,s=1.,n=3):
    r=a.rng
    for i in range(n):
        q=np.array(p,float)+(np.array([r.uniform(-.28,.28),0,r.uniform(-.2,.2)])*s if i else 0);V,F=bintang([(.15,.0),(.20,.06),(.21,.16),(.16,.27),(.07,.33),(.05,.36),(.09,.41)],14,lambda t:1+.05*math.sin(5*t+i)+.03*math.sin(9*t));V=V*np.array([1.1,1,.85]);a.m((V,F),'kain',T(q,r.uniform(0,6),s*r.uniform(.85,1.15)),ang=70,rona=(.62,.5,.36))
def papan_jembatan(a,x0,x1,z0,z1):
    r=a.rng;n=int((z1-z0)/.24)
    for i in range(n):
        z=z0+(i+.5)*(z1-z0)/n;w=x1-x0+r.uniform(-.12,.12);a.m(kotak(w,.07,.21,.012,1.),'papan',T(((x0+x1)/2+r.uniform(-.04,.04),-.045+r.uniform(-.012,.006),z),r.uniform(-.03,.03)),rona=(r.uniform(.6,1.),)*3)
    for x in(x0+.12,(x0+x1)/2,x1-.12): a.m(tabung([(x,-.13,z0-.35),(x,-.13,z1+.35)],.09,7),'balok',ang=50,rona=(.7,.6,.5))
    for x in(x0-.02,x1+.02):
        P=[(x,z0-.18),(x,(z0+z1)/2),(x,z1+.18)]
        for i,(px,pz) in enumerate(P): a.m(tabung([(px,-.5,pz),(px+r.uniform(-.03,.03),.72,pz)],.055,7),'balok',ang=50,rona=(.75,.62,.5));a.m(sapu(bundar(.014,4),[(px+math.sin(t)*.065,.55,pz+math.cos(t)*.065) for t in np.linspace(0,6.28,8)[:-1]],tutup=True),'kain',rona=(.7,.55,.35),ang=80)
        for h in(.6,.34):
            for A,B in zip(P[:-1],P[1:]): t=np.linspace(0,1,7);a.m(tabung([(x,h-.10*math.sin(math.pi*k),A[1]+(B[1]-A[1])*k) for k in t],.017,5),'kain',rona=(.75,.6,.4),ang=80)
def jaring(a,M,s=.8):
    V=np.array([[0,0,0],[s,0,0],[s,s,0],[0,s,0]],float);F=np.array([[0,1,2],[0,2,3]]);uv=np.array([[0,1],[1,1],[1,0],[0,0]],float);a.m((V,F),M=M,mat='jaring',uv=uv[F],baur=False,rona=(.32,.34,.36),ang=0)
def bongkah(a,R,lantai,prob=1.,sk=(.55,.95),geser=.27):
    """batu yang bisa dihancurkan: satu per petak R yang menempel lantai. meta bongkah: [model,x,y,z,yaw,skala,ix,iz]"""
    r=np.random.default_rng(77);out=[]
    for z in range(len(R)):
        for x in range(len(R[z])):
            if R[z][x]!='R': continue
            D=[(dx,dz) for dx,dz in((1,0),(-1,0),(0,1),(0,-1)) if g(R,x+dx,z+dz) and g(R,x+dx,z+dz) in lantai]
            if not D or r.random()>prob: continue
            d=D[int(r.integers(len(D)))];t=r.uniform(-.25,.25);out.append([int(r.integers(4)),x+.5+d[0]*geser+abs(d[1])*t,-.03,z+.5+d[1]*geser+abs(d[0])*t,float(r.uniform(0,6.28)),float(r.uniform(*sk)),d[0],d[1]])
    a.meta['bongkah']=out
def cahaya_bongkah(a):
    L=a.meta.get('bongkah');P=np.array([[b[1]+b[6]*.42,.35,b[3]+b[7]*.42] for b in L]);N=np.array([[b[6]*.75,.66,b[7]*.75] for b in L]);N/=np.linalg.norm(N,axis=1,keepdims=True)
    c=np.clip(a.panggang_titik(P,N,96),0,4);d,_=a.arah(P,N);a.meta['bongkah']=[b[:6]+[float(q) for q in k]+[float(q) for q in e] for b,k,e in zip(L,c,d)]
