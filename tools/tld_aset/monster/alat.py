"""Senjata kasar musuh (pentung paku, golok, kapak, tombak, palu batu, pedang tua): bentuk + satu lembar tekstur bersama. -> assets/monster/alat_*.glb, tek/senjata_*"""
import os,numpy as np,cv2,bpy
from scipy.ndimage import gaussian_filter
B=os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/"); D=os.path.join(os.path.dirname(os.path.abspath(__file__)),"../../../client/games/the_last_dragon_2/assets/monster/")
# lembar: 5 lajur mendatar (u ulang): 0 besi berkarat,1 kayu,2 kulit lilit,3 batu,4 tulang ; v lajur k = [k/5,(k+1)/5]
U=1024; rg=np.random.default_rng(3); N=lambda s,k:(lambda z:(z-z.min())/np.ptp(z))(gaussian_filter(np.random.default_rng(k).normal(size=(U,U)),s,mode="wrap")); hx=lambda c:np.array([int(c[i:i+2],16) for i in (0,2,4)])/255.
yy,xx=np.mgrid[0:U,0:U]; n1,n2,n3=N(2,1),N(14,2),N(40,3); sr=N((1,26),4); kr=N((26,1.0),5); lj=yy*5//U; vv=(yy*5/U)%1; A=np.zeros((U,U,3)); H=np.zeros((U,U)); R=np.ones((U,U))*.8; M=np.zeros((U,U))
m=lj==0; kar=np.clip((n2*.6+n3*.6-.52)*5,0,1); gores=np.clip((sr-.56)*5,0,1); c=hx("7d7a74")*(.55+.6*n1[...,None])+gores[...,None]*.16; c=c*(1-kar[...,None])+hx("5a3420")*(.5+.9*n1[...,None])*kar[...,None]; A[m]=c[m]; H+=m*(n1*.4-gores*.3+kar*n1*1.2); R[m]=(.36+.5*kar)[m]; M[m]=(.95-.9*kar)[m]
m=lj==1; ser=(kr*.7+N((9,.8),6)*.5); A[m]=(hx("5a4028")*(.35+1.1*ser[...,None])*(.7+.5*n3[...,None]))[m]; H+=m*ser*2.2
m=lj==2; lil=((xx*26/U)+vv*2.2)%1; t=np.clip(np.minimum(lil,1-lil)*8,0,1); A[m]=(hx("4a2d1c")*(.4+.7*n1[...,None])*(.45+.6*t[...,None]))[m]; H+=m*(t*2+n1*.5); R[m]=.7
m=lj==3; bt=N(5,8)*.6+n2*.6; A[m]=(hx("5e5b55")*(.60+.45*bt[...,None])*(.75+.5*n1[...,None]))[m]; H+=m*(bt*3+n1); R[m]=.93
m=lj==4; A[m]=(hx("d6c8a4")*(.55+.5*n2[...,None])*(.8+.3*kr[...,None]))[m]; H+=m*(kr*.9+n1*.3); R[m]=.65
gx=np.roll(H,-1,1)-np.roll(H,1,1); gy=-(np.roll(H,-1,0)-np.roll(H,1,0)); nr=np.stack([-gx*1.4,-gy*1.4,np.ones_like(H)],-1); nr/=np.linalg.norm(nr,axis=-1,keepdims=True)
sv=lambda s,i:cv2.imwrite(B+"olah/senjata_%s.png"%s,(np.clip(i,0,1)[...,::-1]*255).astype(np.uint8)); sv("a",A); sv("n",nr*.5+.5); sv("o",np.stack([np.clip(.6+H*.2,0,1),R,M],-1))
class G:
    def __init__(s): s.v=[];s.f=[];s.u=[]
    def uv(s,k,a,b): return (a,1-(k+.06+.88*(b%1.0001))/5)
    def poros(s,pts,rad,k,n=9,p=(0,0),ul=2.0,sudut=None):
        """tabung sepanjang titik; k = lajur bahan"""
        b=len(s.v); pts=np.array(pts,float); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]
        for i,q in enumerate(pts):
            d=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; d/=np.linalg.norm(d); x=np.cross(d,[0,1,0.02]); x/=np.linalg.norm(x); y=np.cross(d,x)
            for j in range(n): a=2*np.pi*j/n; r=rad[i]*(1+(0 if sudut is None else sudut*rg.normal())); s.v.append(q+r*(np.cos(a)*x+np.sin(a)*y))
        for i in range(len(pts)-1):
            for j in range(n):
                e=(j+1)%n; s.f.append([b+i*n+j,b+i*n+e,b+(i+1)*n+e,b+(i+1)*n+j]); s.u.append([s.uv(k,L[i]*ul,j/n),s.uv(k,L[i]*ul,(j+1)/n),s.uv(k,L[i+1]*ul,(j+1)/n),s.uv(k,L[i+1]*ul,j/n)])
        for i in (0,len(pts)-1): s.f.append([b+i*n+j for j in (range(n) if i else range(n-1,-1,-1))]); s.u.append([s.uv(k,.1+.05*np.cos(2*np.pi*j/n),.5+.4*np.sin(2*np.pi*j/n)) for j in (range(n) if i else range(n-1,-1,-1))])
    def bilah(s,luar,tebal,tajam,k=0,ul=1.6):
        """lempeng: poligon luar [(y,z)], tepi tipis ke 0; tajam = seberapa jauh miring (0..1) menuju tepi"""
        P=np.array(luar,float); c=P.mean(0); I=c+(P-c)*(1-tajam); n=len(P); b=len(s.v)
        for q in P: s.v.append(np.array([0,q[0],q[1]]))
        for sg in (1,-1):
            for q in I: s.v.append(np.array([sg*tebal/2,q[0],q[1]]))
        U_=lambda q:s.uv(k,q[0]*ul+q[1]*ul*.2,.5+q[1]*.9-np.floor(.5+q[1]*.9)*0 if abs(q[1])<.5 else (q[1]*.9)%1)
        for a,sg in ((n,1),(2*n,-1)):
            o=list(range(n)); f=[b+a+j for j in o]; s.f.append(f if sg<0 else f[::-1]); w=[U_(I[j]) for j in o]; s.u.append(w if sg<0 else w[::-1])
            for j in o: e=(j+1)%n; q=[b+j,b+e,b+a+e,b+a+j]; w=[U_(P[j]),U_(P[e]),U_(I[e]),U_(I[j])]; s.f.append(q if sg<0 else q[::-1]); s.u.append(w if sg<0 else w[::-1])
    def jadi(s,nm):
        bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new(nm); me.from_pydata([list(map(float,q)) for q in s.v],[],s.f); l=me.uv_layers.new(name="UVMap"); l.uv.foreach_set("vector",np.array([q for w in s.u for q in w],np.float32).reshape(-1)); me.materials.append(bpy.data.materials.new("m")); o=bpy.data.objects.new(nm,me); bpy.context.collection.objects.link(o); bpy.context.view_layer.objects.active=o; o.select_set(True)
        import bmesh; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free(); bpy.ops.object.shade_smooth_by_angle(angle=.7) if hasattr(bpy.ops.object,"shade_smooth_by_angle") else None
        bpy.ops.export_scene.gltf(filepath=D+"alat_%s.glb"%nm,export_format="GLB",export_image_format="NONE",export_animations=False); print(nm,len(me.polygons))
z=lambda a,b,n:[(0,0,q) for q in np.linspace(a,b,n)]
g=G(); g.poros([(0,.01*np.sin(q*9),q) for q in np.linspace(-.12,.62,9)],[.020,.018,.019,.022,.030,.042,.055,.058,.040],1,10,sudut=.07); g.poros(z(-.10,.08,4),[.024]*4,2)
for i in range(16): a=i*2.4; h=.34+.26*(i/16); d=np.array([np.cos(a),np.sin(a),.12]); r=.045; g.poros([np.array([0,0,h])+d*r*.6,np.array([0,0,h])+d*(r+.052)],[.0095,.001],0,5)
g.poros(z(.40,.425,2),[.052,.053],0,10); g.jadi("pentung")
g=G(); g.poros(z(-.11,.09,4),[.017,.019,.018,.017],2); g.poros(z(.085,.10,2),[.03,.03],0); g.bilah([(.022,.09),(.028,.30),(.020,.50),(-.03,.56),(-.085,.47),(-.10,.36),(-.080,.24),(-.045,.17),(-.030,.09)],.016,.34); g.jadi("golok")
g=G(); g.poros(z(-.22,.60,8),[.019,.021,.020,.019,.020,.021,.022,.020],1,8,sudut=.03); g.poros(z(-.12,.06,4),[.023]*4,2); g.bilah([(.02,.42),(-.06,.44),(-.15,.36),(-.185,.47),(-.17,.60),(-.10,.68),(-.05,.55),(.02,.56),(.09,.52),(.13,.49),(.09,.45)],.036,.32); g.poros(z(.41,.57,3),[.030,.033,.030],0); g.jadi("kapak")
g=G(); g.poros(z(-.65,.75,10),[.014,.016,.016,.017,.016,.016,.017,.016,.015,.013],1,7,sudut=.03); g.poros(z(.66,.76,3),[.022,.021,.018],2); g.bilah([(0,.72),(-.045,.80),(-.032,.88),(0,1.02),(.032,.88),(.045,.80)],.020,.40); g.jadi("tombak")
g=G(); g.poros(z(-.30,.62,8),[.024,.026,.025,.026,.026,.027,.028,.026],1,8,sudut=.03); g.poros(z(-.20,.05,4),[.029]*4,2); g.poros([(0,-.19,.58),(0,-.17,.58),(0,-.07,.585),(0,.05,.58),(0,.14,.575),(0,.16,.575)],[.085,.112,.104,.106,.11,.080],3,9,sudut=.05); g.poros([(0,-.05,.58),(0,.03,.58)],[.121,.121],0,9); g.jadi("palu")
g=G(); g.poros(z(-.16,.02,4),[.016,.018,.018,.016],2); g.poros([(0,0,-.19),(0,0,-.17),(0,0,-.15)],[.014,.026,.014],0); g.poros([(0,-.13,.045),(0,0,.03),(0,.13,.045)],[.010,.016,.010],0,6); g.bilah([(.030,.03),(.032,.45),(.026,.75),(0,.88),(-.026,.75),(-.034,.60),(-.024,.57),(-.033,.45),(-.030,.03)],.016,.42); g.jadi("pedang")

# ---- pelindung: satuan jari-jari kepala/bahu = 1, dipasang monster.gd (mode "R")
def kubah(g,r,h,n=14,k=0,z0=0.0,ry=1.12,tebal=.05,bukaan=None):
    """cangkang setengah bola lonjong berbibir; dua sisi"""
    b=len(g.v); m=6
    for sg in (1,-1):
        R=r if sg>0 else r-tebal
        for i in range(m+1):
            t=np.pi/2*i/m
            for j in range(n): a=2*np.pi*j/n; g.v.append(np.array([R*np.cos(t)*np.cos(a),R*ry*np.cos(t)*np.sin(a),z0+(h if sg>0 else h-tebal)*np.sin(t)]))
    for sg in (0,1):
        o=b+sg*(m+1)*n
        for i in range(m):
            for j in range(n):
                e=(j+1)%n; q=[o+i*n+j,o+i*n+e,o+(i+1)*n+e,o+(i+1)*n+j]; w=[g.uv(k,j/n*2.2,i/m*.9),g.uv(k,(j+1)/n*2.2,i/m*.9),g.uv(k,(j+1)/n*2.2,(i+1)/m*.9),g.uv(k,j/n*2.2,(i+1)/m*.9)]; g.f.append(q if sg==0 else q[::-1]); g.u.append(w if sg==0 else w[::-1])
    for j in range(n): e=(j+1)%n; o=b+(m+1)*n; g.f.append([b+e,b+j,o+j,o+e]); g.u.append([g.uv(k,0,.1),g.uv(k,.1,.1),g.uv(k,.1,.2),g.uv(k,0,.2)])
def tanduk(g,p,a,b,r,k=4,n=7): g.poros([p,np.array(p)+np.array(a)*.5,np.array(p)+np.array(a)*.9+np.array(b)*.3,np.array(p)+np.array(a)+np.array(b)*.8,np.array(p)+np.array(a)*1.0+np.array(b)*1.35],[r,r*.86,r*.66,r*.38,.012],k,n)
def cincin_(g,r,ry,z0,t,k,n=16): g.poros([(r*np.cos(a),r*ry*np.sin(a),z0) for a in np.linspace(0,2*np.pi,n+1)],[t]*(n+1),k,5)
g=G(); kubah(g,1.06,1.0); cincin_(g,1.08,1.12,.03,.075,0); g.poros([(0,-1.20,.25),(0,-1.26,-.15),(0,-1.22,-.55)],[.13,.10,.07],0,5); g.poros([(0,-1.1,.35),(0,-.6,.86),(0,0,1.02),(0,.6,.86),(0,1.1,.3)],[.06,.09,.10,.09,.06],0,5)
for s in (1,-1): tanduk(g,(s*.95,0,.35),(s*.75,-.1,.15),(s*.05,-.1,.75),.20)
g.jadi("helm")
g=G(); cincin_(g,1.02,1.08,.0,.11,0,18); rg=np.random.default_rng(8)
for i in range(11):
    a=2*np.pi*i/11-np.pi/2; h=1.25 if i==0 else .62+.38*rg.random(); q=np.array([1.02*np.cos(a),1.10*np.sin(a),0]); o=np.array([np.cos(a),np.sin(a),0]); g.poros([q,q+o*.16+[0,0,h*.45],q+o*.10+[0,0,h]],[.13,.10,.012],4,6)
g.jadi("mahkota")
g=G()
for i,(r,z0,x) in enumerate(((1.0,0,0),(.86,-.34,.30),(.72,-.62,.52))):
    b=len(g.v); kubah(g,r,r*.62,12,0,z0,1.05,.05)
    for q in range(b,len(g.v)): g.v[q]=g.v[q]+np.array([x,0,0])
for a in (-.7,0,.7): g.poros([(.35,a*.8,.52),(.62,a*1.1,.98)],[.13,.01],0,6)
g.jadi("pauldron")

# tanduk domba melingkar & duri batu (iblis), satuan jari-jari kepala
g=G()
for s in (1,-1):
    P=[];R=[]
    for i in range(15): t=i/14; a=-.5+t*4.3; r=.62*(1-.42*t); P.append((s*(.80+.55*t+.10*np.sin(a)),.25+r*np.sin(a)*1.0,.35+r*np.cos(a)-.25*t)); R.append(.27*(1-t)**.75+.012)
    g.poros(P,R,3,9,sudut=.05)
    tanduk(g,(s*.35,-.75,.62),(s*.10,-.35,.30),(0,.05,.30),.10,3,6)
g.jadi("tanduk_iblis")
g=G(); rg=np.random.default_rng(11)
for i in range(9):
    a=rg.random()*6.28; d=np.array([.55+.5*np.cos(a),.75*np.sin(a),.55+.35*rg.random()]); q=np.array([.55*np.cos(a),.6*np.sin(a),.15]); L=.65+.6*rg.random(); g.poros([q,q+d*L*.45,q+d*L*.8,q+d*L],[.27,.24,.12,.01],3,5,sudut=.12)
g.jadi("duri_batu")
