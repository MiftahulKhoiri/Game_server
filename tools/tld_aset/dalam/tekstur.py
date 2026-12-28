"""Bahan dunia-dalam: <nama>_a.webp (warna; A = lubang) dan <nama>_n.webp (RG normal GL, B kekasaran).
Sumber: Poly Haven CC0 yang sudah diunduh (unduh.py t ...) + lukisan prosedural sendiri."""
import numpy as np, cv2, os, sys, math
from PIL import Image, ImageDraw, ImageFilter
SRC='/home/claude/kerja/bahan/dalam/tex/'
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../client/games/the_last_dragon_2/assets/dalam/bahan/')
rng=np.random.default_rng(7)

def rd(p,g=False):
    im=np.asarray(Image.open(p).convert('L' if g else 'RGB'),np.float32)/255
    return im
def lin(c): return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def srgb(c): c=np.clip(c,0,1); return np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055)
IMP='''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

[params]

compress/mode=%d
compress/high_quality=false
compress/lossy_quality=0.9
compress/hdr_compression=1
compress/normal_map=2
compress/channel_pack=0
mipmaps/generate=%s
mipmaps/limit=-1
roughness/mode=0
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
detect_3d/compress_to=0
'''
LUAR=('barang','kaca','mawar','terang','pano','langit','lingkar')
def simpan(n,arr,mode=2,mip=True,q=93):
    if not n.startswith(LUAR):
        os.makedirs('/home/claude/kerja/bahan/dalam/bahan',exist_ok=True); Image.fromarray((np.clip(arr,0,1)*255+.5).astype(np.uint8)).save('/home/claude/kerja/bahan/dalam/bahan/'+n+'.png'); return
    os.makedirs(OUT,exist_ok=True)
    a=(np.clip(arr,0,1)*255+.5).astype(np.uint8)
    Image.fromarray(a).save(OUT+n+'.webp',quality=q,method=4,lossless=(q>=100))
    f=OUT+n+'.webp.import'
    if not os.path.exists(f): open(f,'w').write(IMP%(mode,'true' if mip else 'false'))
def noise(n,oct,seed,ani=(1,1)):
    """derau fbm bisa disambung"""
    r=np.random.default_rng(seed);o=np.zeros((n,n),np.float32);amp=1;tot=0
    for k in range(oct[0],oct[1]):
        g=2**k; a=r.random((max(1,int(g*ani[1])),max(1,int(g*ani[0])))).astype(np.float32)
        p=np.pad(a,2,mode='wrap');h,w=a.shape
        yy=(np.arange(n)+.5)/n*h+1.5;xx=(np.arange(n)+.5)/n*w+1.5
        mx,my=np.meshgrid(xx.astype(np.float32),yy.astype(np.float32))
        o+=amp*cv2.remap(p,mx,my,cv2.INTER_CUBIC);tot+=amp;amp*=.5
    o/=tot; return (o-o.min())/(o.max()-o.min())
def nrm(h,k):
    """tinggi (0..1, bisa disambung) -> normal GL"""
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k; dy=(np.roll(h,1,0)-np.roll(h,-1,0))*k
    z=1/np.sqrt(1+dx*dx+dy*dy); return np.stack([-dx*z*.5+.5,-dy*z*.5+.5],2)
def dari(n,src,rata,jenuh=.3,warna=(1,1,1),kontras=1.,kasar=(0,1),nk=1.,ao=.7,size=1024,q=93):
    """olah tekstur Poly Haven: rata-rata linear `rata`, kejenuhan, warna, kontras"""
    d=SRC+src+'/'; a=lin(rd(d+'d.jpg')); g=a.mean(2,keepdims=True)
    a=g+(a-g)*jenuh; m=a.mean((0,1)).mean(); a=a/m
    a=np.power(np.clip(a,1e-3,None),kontras); a/=a.mean()
    if os.path.exists(d+'a.jpg') and ao>0: a*= (1-ao)+ao*rd(d+'a.jpg',True)[...,None]; a/=a.mean()
    a=a*rata*np.array(warna,np.float32)
    nn=rd(d+'n.jpg')[...,:2]; nn=(nn-.5)*nk+.5
    r=rd(d+'r.jpg',True) if os.path.exists(d+'r.jpg') else np.full(a.shape[:2],.8,np.float32)
    r=kasar[0]+r*(kasar[1]-kasar[0])
    a=srgb(a); 
    if a.shape[0]!=size: a=cv2.resize(a,(size,size),interpolation=cv2.INTER_AREA);nn=cv2.resize(nn,(size,size),interpolation=cv2.INTER_AREA);r=cv2.resize(r,(size,size),interpolation=cv2.INTER_AREA)
    simpan(n+'_a',a,q=q); simpan(n+'_n',np.dstack([nn,r]),q=95)

def marmer():
    n=1024; T=4  # 4x4 ubin per tekstur (4 satuan dunia)
    base=np.zeros((n,n,3),np.float32); h=np.ones((n,n),np.float32); r=np.full((n,n),.12,np.float32)
    s=n//T
    f1=noise(n,(2,8),1);f2=noise(n,(2,8),2);f3=noise(n,(3,9),3);f4=noise(n,(1,6),9)
    def urat(f,w): return np.exp(-((f-.5)/w)**2)
    v=urat(f1+.15*(f3-.5),.012)*.9+urat(f2+.2*(f3-.5),.02)*.5+urat(f4+.25*(f3-.5),.006)*.7
    dark=np.array([.014,.014,.017]);dark2=np.array([.050,.048,.050])
    for i in range(T):
        for j in range(T):
            sl=(slice(i*s,(i+1)*s),slice(j*s,(j+1)*s)); k=(i+j)%2
            ox,oy=rng.integers(0,n,2); vv=np.roll(v,(ox,oy),(0,1))[sl]; ff=np.roll(f3,(ox,oy),(0,1))[sl]
            c=(dark if k==0 else dark2)*(.7+.7*ff[...,None])*rng.uniform(.85,1.15)
            c=c+vv[...,None]*np.array([.30,.27,.24])*(.38 if k==0 else .24)
            base[sl]=c
    yy,xx=np.mgrid[0:n,0:n]; e=np.minimum(np.minimum(xx%s,s-1-xx%s),np.minimum(yy%s,s-1-yy%s)).astype(np.float32)
    g=np.clip(1-e/2.2,0,1); base=base*(1-g[...,None])+np.array([.006,.005,.008])*g[...,None]
    # belah ketupat kecil emas di pertemuan ubin
    dxy=np.abs((xx+s//2)%s-s//2)+np.abs((yy+s//2)%s-s//2)
    d=np.clip((26-dxy)/2,0,1)[...,None]; gold=np.array([.42,.27,.08])*(.75+.5*f3[...,None]); base=base*(1-d)+gold*d
    d2=np.clip(1-np.abs(dxy-28)/2,0,1); base*=1-.8*d2[...,None]
    r=.10+.25*noise(n,(3,9),5)**2+.6*g+.15*d[...,0]
    h=1-g*.6-.5*d2+.03*noise(n,(4,9),6)
    simpan('marmer_a',srgb(base),q=95); simpan('marmer_n',np.dstack([nrm(h,1.2),r]),q=95)

def karpet():
    W,H=512,1024; y,x=np.mgrid[0:H,0:W].astype(np.float32); u=x/W; v=y/H
    c=np.zeros((H,W,3),np.float32)+np.array([.17,.008,.022])
    # damask: kisi belah ketupat dengan bunga runcing
    def motif(px,py):
        a=np.arctan2(py,px); rr=np.hypot(px,py*.75)
        b=.17*(1+.55*np.cos(4*a)+.25*np.cos(8*a)); return (rr<b)&(rr>b*.62)|(rr<.05)
    P=(u-.5)*3.2; Q=v*6.4
    m=np.zeros((H,W),bool)
    for ox,oy in((0,0),(.5,.5)):
        px=(P+ox+.5)%1-.5; py=(Q+oy+.5)%1-.5; m|=motif(px,py)
    lat=np.abs(((P+Q)%1)-.5)<.022; lat|=np.abs(((P-Q)%1)-.5)<.022
    inner=np.abs(u-.5)<.355
    c[m&inner]=[.32,.03,.05]; c[lat&inner]=[.25,.02,.04]
    gold=np.array([.55,.34,.09])
    e=.5-np.abs(u-.5)
    for a,b in((.03,.042),(.125,.14)): c[(e>a)&(e<b)]=gold
    bd=(e>.05)&(e<.118); c[bd]=[.055,.006,.03]
    zz=np.abs(((v*16)%1)-.5)*2; k=bd&(np.abs((e-.084)/.034)<.9)&(np.abs(np.abs((e-.084)/.034)-zz*.8)<.16); c[k]=gold*.9
    dot=bd&(np.hypot((e-.084)*W,((v*16+.5)%1-.5)*H/16)<4.5); c[dot]=gold
    c[e<.022]=gold*.5
    f=noise(1024,(6,10),11); f=cv2.resize(f,(W,H)); weave=.86+.28*f
    weave*= .93+.07*np.sin(y*math.pi*.5); c*=weave[...,None]; c*=(.75+.5*cv2.resize(noise(512,(2,5),12),(W,H)))[...,None]
    hh=f*.5+.5*np.sin(y*math.pi*.5)*.5+ (c.sum(2)>.4)*.8
    c=c*.60*np.array([1.,1.1,1.1]) if True else c*.75 #gelap
    simpan('karpet_a',srgb(c),q=95); simpan('karpet_n',np.dstack([nrm(hh,.5),np.full((H,W),.95,np.float32)]),q=93)

def kaca():
    """Jendela patri lanset 512x1024 (u 0..1 lebar, v 0..1 tinggi; bagian luar lengkung hitam) dan mawar 1024."""
    S=2
    def lanset(n,seed,pal,tokoh):
        W,H=512*S,1024*S; im=Image.new('RGB',(W,H),(0,0,0)); d=ImageDraw.Draw(im); r=np.random.default_rng(seed)
        L=int(7*S)
        def warna(c,j=.25):
            k=1+r.uniform(-j,j); return tuple(int(max(0,min(255,v*k))) for v in c)
        # latar kisi belah ketupat
        g=64*S
        for j in range(-1,int(H/(g*.75))+2):
            for i in range(-1,int(W/g)+2):
                cx=i*g+(j%2)*g/2;cy=j*g*.75
                d.polygon([(cx,cy-g*.75),(cx+g/2,cy),(cx,cy+g*.75),(cx-g/2,cy)],fill=warna(pal[(i*3+j*5)%2]),outline=(0,0,0),width=int(4*S))
        # pita tepi
        b=46*S
        for x0 in(0,W-b):
            for j in range(int(H/(70*S))+1):
                d.rectangle([x0,j*70*S,x0+b,(j+1)*70*S],fill=warna(pal[2+(j%2)]),outline=(0,0,0),width=L//2)
        cx=W/2
        def pl(p,c,w=L): d.polygon([(cx+a*S,yy*S) for a,yy in p],fill=c);d.line([(cx+a*S,yy*S) for a,yy in p]+[(cx+p[0][0]*S,p[0][1]*S)],fill=(0,0,0),width=int(w*.8),joint='curve')
        def cir(x,y,rr,c): d.ellipse([cx+(x-rr)*S,(y-rr)*S,cx+(x+rr)*S,(y+rr)*S],fill=c,outline=(0,0,0),width=L)
        # medali atas
        for k,rr in enumerate((118,92,60)): cir(0,300,rr,warna(pal[(4,2,5)[k]],.08))
        for k in range(12):
            a=k*math.pi/6; d.line([cx+math.cos(a)*60*S,(300+math.sin(a)*60)*S,cx+math.cos(a)*118*S,(300+math.sin(a)*118)*S],fill=(0,0,0),width=L//2)
        if tokoh==0: # mata naga
            pl([(-52,300),(-20,272),(20,272),(52,300),(20,328),(-20,328)],pal[6]);pl([(0,268),(10,300),(0,332),(-10,300)],(20,0,10))
        elif tokoh==1: # menara & bulan
            pl([(-30,345),(-30,290),(0,250),(30,290),(30,345)],pal[3]);cir(0,300,12,pal[6])
        else: pl([(0,248),(14,286),(50,300),(14,314),(0,352),(-14,314),(-50,300),(-14,286)],pal[6])
        # tokoh berjubah / naga
        if tokoh==0:
            body=[(-20,520),(-70,560),(-96,640),(-60,600),(-46,660),(-84,760),(-60,900),(0,960),(60,900),(84,760),(46,660),(60,600),(96,640),(70,560),(20,520),(26,480),(0,440),(-26,480)]
            pl(body,pal[7]);pl([(-20,520),(-130,500),(-150,700),(-110,640),(-96,640)],pal[4]);pl([(20,520),(130,500),(150,700),(110,640),(96,640)],pal[4])
            cir(-9,486,5,pal[6]);cir(9,486,5,pal[6]);pl([(0,600),(26,690),(0,860),(-26,690)],pal[5])
        elif tokoh==1:
            pl([(0,450),(44,500),(52,580),(100,760),(120,960),(-120,960),(-100,760),(-52,580),(-44,500)],pal[7]);pl([(0,480),(24,510),(18,556),(0,570),(-18,556),(-24,510)],(16,4,20));cir(-8,520,4,pal[6]);cir(8,520,4,pal[6])
            pl([(-8,600),(8,600),(8,900),(-8,900)],pal[6]);pl([(-44,640),(44,640),(44,656),(-44,656)],pal[6]);pl([(-52,580),(-20,600),(-24,960),(-120,960),(-100,760)],pal[4])
        else:
            for k in range(5):
                y=500+k*96; pl([(0,y-44),(60,y),(0,y+44),(-60,y)],pal[(5,2,4,3,5)[k]]);cir(0,y,16,pal[6]);
        # batang timah mendatar
        for yy in range(130,1024,128): d.line([0,yy*S,W,yy*S],fill=(0,0,0),width=L)
        im=im.resize((512,1024),Image.LANCZOS); a=np.asarray(im,np.float32)/255
        a*= (.72+.56*cv2.resize(noise(1024,(3,8),seed+40),(512,1024)))[...,None]
        return a
    P1=[(60,22,120),(40,24,130),(150,30,120),(90,30,170),(120,20,60),(190,60,170),(255,190,70),(34,14,60)]
    P2=[(34,40,140),(60,24,130),(90,40,190),(160,40,130),(60,30,150),(40,110,190),(255,170,90),(40,12,56)]
    a=np.concatenate([lanset(0,1,P1,0),lanset(0,2,P2,1),],1); b=np.concatenate([lanset(0,3,P2,2),lanset(0,4,P1,1)],1)
    simpan('kaca_a',a,q=94); simpan('kaca2_a',b,q=94)
    # jendela mawar
    W=1024*S; im=Image.new('RGB',(W,W),(0,0,0)); d=ImageDraw.Draw(im); c=W/2; L=7*S
    def ring(n,r0,r1,cols,ph=0,tip=0.):
        for k in range(n):
            a0=(k+ph)*2*math.pi/n; a1=(k+1+ph)*2*math.pi/n; am=(a0+a1)/2
            pts=[(c+math.cos(a)*r0*S,c+math.sin(a)*r0*S) for a in np.linspace(a0,a1,6)]+[(c+math.cos(a)*(r1+tip*math.cos((a-am)/(a1-a0)*math.pi))*S,c+math.sin(a)*(r1+tip*math.cos((a-am)/(a1-a0)*math.pi))*S) for a in np.linspace(a1,a0,10)]
            d.polygon(pts,fill=cols[k%len(cols)]);d.line(pts+[pts[0]],fill=(0,0,0),width=L)
    ring(48,440,505,[(120,20,60),(60,22,120),(190,60,170)])
    ring(24,330,440,[(60,30,150),(40,24,130)]);ring(24,300,400,[(190,60,170),(120,30,150)],.5,24)
    ring(12,170,330,[(90,30,170),(150,30,120)],0,30);ring(12,190,280,[(255,170,70),(220,90,60)],.5,18)
    ring(12,80,180,[(40,60,170),(60,22,130)],.5);d.ellipse([c-84*S,c-84*S,c+84*S,c+84*S],fill=(140,20,60),outline=(0,0,0),width=L)
    d.polygon([(c-70*S,c),(c-24*S,c-36*S),(c+24*S,c-36*S),(c+70*S,c),(c+24*S,c+36*S),(c-24*S,c+36*S)],fill=(255,200,80),outline=(0,0,0),width=L);d.polygon([(c,c-40*S),(c+14*S,c),(c,c+40*S),(c-14*S,c)],fill=(20,0,10))
    a=np.asarray(im.resize((1024,1024),Image.LANCZOS),np.float32)/255*(.72+.56*noise(1024,(3,8),77))[...,None]
    simpan('mawar_a',a,q=94)

def panji():
    """atlas kain 1024: kiri panji Malzareth (ungu), kanan panji orc (merah-hitam)"""
    S=2; im=Image.new('RGB',(1024*S,1024*S)); d=ImageDraw.Draw(im)
    for x0,bg,fg,ac in((0,(48,16,66),(196,150,62),(150,40,170)),(512,(92,20,14),(26,18,16),(200,170,120))):
        def R(a,b,c,e,f): d.rectangle([(x0+a)*S,b*S,(x0+c)*S,e*S],fill=f)
        R(0,0,512,1024,bg);R(24,0,36,1024,fg);R(476,0,488,1024,fg);R(46,0,52,1024,fg);R(460,0,466,1024,fg)
        cx=(x0+256)*S
        def P(p,f): d.polygon([(cx+a*S,b*S) for a,b in p],fill=f)
        if x0==0:
            P([(-170,400),(-60,310),(60,310),(170,400),(60,490),(-60,490)],fg);P([(-135,400),(-50,332),(50,332),(135,400),(50,468),(-50,468)],bg)
            d.ellipse([cx-62*S,338*S,cx+62*S,462*S],fill=ac);P([(0,330),(17,400),(0,470),(-17,400)],fg)
            for s in(-1,1):
                P([(s*40,290),(s*110,210),(s*120,120),(s*80,190),(s*20,270)],fg);P([(s*150,340),(s*210,260),(s*215,350),(s*175,390)],fg)
            for k in range(5): P([(0,520+k*70),(30-k*4,555+k*70),(0,590+k*70),(-30+k*4,555+k*70)],fg if k%2==0 else ac)
        else:
            P([(-110,250),(110,250),(130,380),(70,470),(60,540),(-60,540),(-70,470),(-130,380)],ac)
            for s in(-1,1):
                d.ellipse([cx+(s*62-34)*S,330*S,cx+(s*62+34)*S,410*S],fill=fg);P([(s*110,270),(s*200,190),(s*190,90),(s*230,230),(s*130,340)],ac);P([(s*40,540),(s*52,620),(s*22,545)],ac)
            P([(0,420),(20,460),(-20,460)],fg)
            for k in range(4): P([(-12+k*28-42,500),(-6+k*28-42,540),(-20+k*28-42,540)],fg)
            for s in(-1,1): P([(s*150,640),(s*170,660),(-s*150,900),(-s*170,880)],fg)
    a=np.asarray(im.resize((1024,1024),Image.LANCZOS),np.float32)/255; a=lin(a)
    f=noise(1024,(6,10),21);g=noise(1024,(2,6),22); a*=(.7+.6*g)[...,None]*(.85+.3*f)[...,None]
    y,x=np.mgrid[0:1024,0:1024]; w=.5+.25*np.sin(x*math.pi/2)+.25*np.sin(y*math.pi/2)
    simpan('panji_a',srgb(a),q=94);simpan('panji_n',np.dstack([nrm(w*.5+f*.5,.5),np.full((1024,1024),.9,np.float32)]),q=93)

PAL=['lilin e8d6ae','tulang c9b78e','tulang_tua 8c7a58','kulit 5a3a22','kain_putih d8d0c0','kain_merah 7a1f1c','kain_hijau 3d5a34','kain_biru 2f4668',
 'kain_ungu 4a2060','gading d8c49a','tanah 4a3a2a','jamur c8a070','jamur_biru 6fd6d0','jerami b08a48','roti b8793a','keju d8a640',
 'daging 7c3226','apel a03020','sayur 4f7a34','kentang 9a7a4c','tinta 14121a','kertas d6c49c','kaca_biru 2860a0','kaca_merah a02430',
 'kaca_hijau 2f8a4a','kaca_ungu 7a3ab0','kaca_kuning c89030','arang 14110f','abu 5a5450','obsidian 120f18','kristal a060ff','hitam 050405']
def polos():
    """palet 8x4 sel (256 px) dengan derau halus: bahan kecil tanpa tekstur sendiri"""
    n=1024; a=np.zeros((512,1024,3),np.float32); f=noise(1024,(4,10),31)[:512];g=noise(1024,(3,7),32)[:512]; r=np.full((512,1024),.75,np.float32)
    for i,p in enumerate(PAL):
        c=lin(np.array([int(p.split()[1][k:k+2],16)/255 for k in(0,2,4)])); y,x=divmod(i,8); y*=128;x*=128
        a[y:y+128,x:x+128]=c
        if p.startswith(('kaca','obsidian','kristal')): r[y:y+128,x:x+128]=.15
        if p.startswith('lilin'): r[y:y+128,x:x+128]=.45
    a*=(.75+.5*g)[...,None]*(.85+.3*f)[...,None]
    simpan('polos_a',srgb(a),q=95);simpan('polos_n',np.dstack([nrm(f,.8)[:512],r]),q=95)
def logam(n,c,seed,r0):
    s=512;f=noise(s,(4,9),seed);g=noise(s,(2,6),seed+1);sc=noise(s,(3,9),seed+2,(1,.06))
    a=lin(np.array(c)/255.)*(.55+.9*g)[...,None]*(.8+.4*sc)[...,None]; d=np.clip((g-.62)*5,0,1)[...,None]; a=a*(1-.6*d)
    simpan(n+'_a',srgb(a),q=94);simpan(n+'_n',np.dstack([nrm(f*.6+sc*.4,1.2),np.clip(r0+.35*(f-.3)+.35*d[...,0],0.05,1)]),q=94)

LAPIS=['batu_gotik','batu_halus','batu_halaman','marmer','karpet','panji','emas','besi','polos','gua','gua_lantai','batu_orc','lantai_orc','kayu_tua','balok','baja',
 'lantai_kayu','lantai_kayu2','plester','batu_desa','papan','karpet2','lingkar_batu','kain']
def larik():
    '''gabung semua bahan jadi satu lembar 6x4 (Texture2DArray)'''
    for s in 'an':
        im=Image.new('RGB',(6144,4096),(128,128,200) if s=='n' else (90,90,90))
        for i,n in enumerate(LAPIS):
            f=None
            for e in('.png','.webp'):
                if os.path.exists('/home/claude/kerja/bahan/dalam/bahan/'+n+'_'+s+e): f='/home/claude/kerja/bahan/dalam/bahan/'+n+'_'+s+e;break
            if f: im.paste(Image.open(f).convert('RGB').resize((1024,1024),Image.LANCZOS),(i%6*1024,i//6*1024))
            else: print('kosong',n)
        im.save(OUT+'larik_'+s+'.webp',quality=93,method=4)
        t=IMP.replace('texture"\n','2d_array_texture"\n',1).replace('CompressedTexture2D"','CompressedTexture2DArray"')%(2,'true')+'slices/horizontal=6\nslices/vertical=4\n'
        open(OUT+'larik_'+s+'.webp.import','w').write(t)
def karpet2():
    '''permadani desa 1024: tepi pola, tengah belah ketupat'''
    n=1024;y,x=np.mgrid[0:n,0:n].astype(np.float32);u=x/n-.5;v=y/n-.5;e=.5-np.maximum(abs(u),abs(v));c=np.zeros((n,n,3),np.float32)+np.array([.20,.035,.025])
    col=lambda m,k: c.__setitem__(m,k)
    col(e<.17,[.05,.07,.13]);col((e>.02)&(e<.035),[.5,.36,.18]);col((e>.155)&(e<.17),[.5,.36,.18])
    t=np.where(abs(u)>abs(v),v,u);z=np.abs(((t*14)%1)-.5)*2;k=(e-.095)/.05;col((abs(k)<1)&(abs(abs(k)-z)<.2),[.42,.27,.12]);col((abs(k)<.35)&(z<.35),[.35,.06,.04])
    d=abs(u)+abs(v)
    for a,b,q in((.40,.42,[.5,.36,.18]),(.27,.40,[.12,.10,.06]),(.25,.27,[.5,.36,.18]),(.0,.12,[.05,.07,.13]),(.12,.135,[.5,.36,.18])): col((d>a)&(d<b)&(e>.17),q)
    f=noise(n,(6,10),111);g=noise(n,(1,5),112);w=.8+.2*np.sin(y*math.pi/2.);c*=(.6+.8*g)[...,None]*(.8+.4*f)[...,None]*w[...,None]
    simpan('karpet2_a',srgb(c));simpan('karpet2_n',np.dstack([nrm(f*.5+w,.5),np.full((n,n),.97,np.float32)]))
def kain():
    '''kain tenun netral (diwarnai per titik tidak ada: krem)'''
    n=1024;y,x=np.mgrid[0:n,0:n].astype(np.float32);w=.5+.25*np.sin(x*math.pi/2)+.25*np.sin(y*math.pi/2);f=noise(n,(5,10),121);g=noise(n,(2,6),122)
    c=np.zeros((n,n,3),np.float32)+np.array([.46,.40,.31]);c*=(.7+.6*g)[...,None]*(.85+.3*f)[...,None]*(.85+.3*w)[...,None]
    simpan('kain_a',srgb(c));simpan('kain_n',np.dstack([nrm(w*.4+f*.6,.5),np.full((n,n),.95,np.float32)]))
def lingkar():
    '''lingkaran sihir (tambahan cahaya, latar hitam)'''
    S=2;n=1024*S;im=Image.new('L',(n,n),0);d=ImageDraw.Draw(im);c=n/2;r=np.random.default_rng(5)
    def C(R,w): d.ellipse([c-R*S,c-R*S,c+R*S,c+R*S],outline=255,width=w*S)
    for R,w in((500,5),(488,2),(400,3),(392,1),(262,3),(130,4),(120,1)): C(R,w)
    def star(k,m,R,w):
        for i in range(k):
            a=i*2*math.pi/k-math.pi/2;b=(i+m)*2*math.pi/k-math.pi/2;d.line([c+math.cos(a)*R*S,c+math.sin(a)*R*S,c+math.cos(b)*R*S,c+math.sin(b)*R*S],fill=255,width=w*S)
    star(7,3,392,3);star(7,2,392,1);star(4,1,262,2)
    for i in range(28): # rune
        a=i*2*math.pi/28;p=[(r.integers(-1,2)*13,r.integers(-2,3)*13) for _ in range(5)]
        q=[(c+(math.cos(a)*(444+y)-math.sin(a)*x)*S,c+(math.sin(a)*(444+y)+math.cos(a)*x)*S) for x,y in p];d.line(q,fill=235,width=4*S,joint='curve')
    for i in range(7):
        a=i*2*math.pi/7-math.pi/2;x=c+math.cos(a)*326*S;y=c+math.sin(a)*326*S;d.ellipse([x-38*S,y-38*S,x+38*S,y+38*S],outline=255,width=3*S);d.polygon([(x,y-22*S),(x+12*S,y),(x,y+22*S),(x-12*S,y)],fill=220)
    d.polygon([(c-96*S,c),(c-34*S,c-50*S),(c+34*S,c-50*S),(c+96*S,c),(c+34*S,c+50*S),(c-34*S,c+50*S)],outline=255,width=5*S);d.polygon([(c,c-46*S),(c+15*S,c),(c,c+46*S),(c-15*S,c)],fill=255)
    a=np.asarray(im.resize((1024,1024),Image.LANCZOS),np.float32)/255;g=cv2.GaussianBlur(a,(0,0),9)*1.2+cv2.GaussianBlur(a,(0,0),28)*1.1
    simpan('lingkar_a',np.repeat(np.clip(a*.8+g*.55,0,1)[...,None],3,2),q=92)
def semua():
    dari('batu_gotik','marble_01',.135,.16,(1.03,1.,.95),1.5,(.35,.95),1.6)
    dari('batu_halus','rock_boulder_dry',.155,.16,(1.03,1.,.95),.8,(.4,.95),.9)
    dari('batu_halaman','monastery_stone_floor',.085,.28,(1.,1.,1.),1.25,(.15,.8),1.2)
    dari('gua','rock_face_03',.17,.42,(1.0,.97,.95),1.25,(.25,.9),1.3)
    dari('gua_lantai','brown_mud_rocks_01',.15,.5,(1.05,1,.95),1.1,(.1,.9),1.2)
    dari('batu_orc','rock_wall_10',.13,.45,(1.04,.98,.94),1.3,(.35,1),1.3)
    dari('lantai_orc','monastery_stone_floor',.12,.6,(1.05,1,.95),1.2,(.3,.95),1.2)
    dari('kayu_tua','medieval_wood',.10,.7,(1.1,.95,.8),1.2,(.4,1),1.2)
    dari('balok','wood_trunk_wall',.12,.9,(1.1,.95,.8),1.1,(.4,1),1.2)
    dari('besi','rusty_metal_02',.06,.35,(1,.95,.92),.8,(.25,.8),1.)
    dari('lantai_kayu','old_wood_floor',.17,1.1,(1.15,.97,.78),1.2,(.25,.85),1.1)
    dari('lantai_kayu2','wood_floor_worn',.22,.75,(1.05,1,.92),1.3,(.25,.85),1.1)
    dari('plester','medieval_wall_01',.42,.55,(1,.97,.9),1.2,(.5,1),1.)
    dari('batu_desa','old_stone_wall',.24,.7,(1.04,1,.93),1.2,(.5,1),1.3)
    dari('papan','old_planks_02',.16,.9,(1.12,.97,.8),1.2,(.4,.95),1.1)
    marmer();karpet();karpet2();kain();lingkar();kaca();panji();polos()
    logam('emas',(214,158,66),51,.22);logam('baja',(150,152,160),61,.25);larik()
if __name__=='__main__':
    for f in (sys.argv[1:] or ['semua']): globals()[f]()
