"""Titik sendi tiap jala (satuan jala; hadap -Y, kiri makhluk = +X). Dibaca rangka.py; titik dibaca dari olah/<nama>_sketsa.png."""
import numpy as np
SENDI={}
_y=[0.004]+list(np.linspace(.05,.98,17)); 
_z=.030*1.55-.0205
SENDI["ular"]=dict(jenis="ular",geser=(0,-.42,-.0205),halus=1,bobot="jarak",L=dict(ruas=[(0,y-.42,_z) for y in _y],moncong=(0,-.124-.42,_z+.002),rahang=(0,.0-.42,_z-.006),dagu=(0,-.12-.42,_z-.008),tebal=_z))
def _ular(v,W,bn,r,J):
    z=np.load("/home/claude/kerja/bahan/monster/olah/ular.npz"); a,b=z["rahang"]; W[:]=W*1; k=bn.index("kepala"); j=bn.index("rahang"); n=np.arange(len(v)); d=v[:,1]+.42
    kp=(d<.004)|(n>=a); W[kp]=0; W[kp,k]=1; W[a:b]=0; W[a:b,j]=1; l=int(z["lidah"]); W[l:]=0; W[l:,j]=1; return W
SENDI["ular"]["atur"]=_ular
_g=np.array([0,0,.128])
_t=lambda *a:[tuple(np.array(q)+_g) for q in a]
SENDI["belalang"]=dict(jenis="serangga",geser=(0,0,.128),halus=1,bobot="jarak",pangkat=8,L=dict(perut=_t((0,-.06,.13))[0],badan=_t((0,-.20,.115))[0],kepala=_t((0,-.225,.12))[0],moncong=_t((0,-.31,.10))[0],ekor=_t((0,.33,.19))[0],
  kaki=[_t((.040,-.175,.05),(.128,-.172,-.005),(.090,-.10,-.155)),_t((.045,-.12,.06),(.112,0,.075),(.070,.11,-.062)),_t((.050,-.03,.10),(.060,.275,.20),(.108,.405,-.115))]))
import json,os as _os
_B=_os.environ.get("BAHAN","/home/claude/kerja/bahan/monster/")
for _n,_gy in (("serigala",dict(berat=.2,tebal=.2)),("rubah",dict(berat=.1,tebal=.18)),("babi",dict(berat=.45,tebal=.27)),("beruang",dict(berat=.7,tebal=.28))):
    if _os.path.exists(_B+"olah/%s_tulang.json"%_n): _d=json.load(open(_B+"olah/%s_tulang.json"%_n)); SENDI[_n+"_tulang"]=dict(jenis="kaki4",bobot="jarak",gaya=_gy,L=_d)
BUANG={"naga":[((-.6,-.152,-.7),(.6,.9,-.3115))],"goblin":[((.03,.0,-.60),(.145,.3,-.445)),((.14,.135,-.6),(.3,.3,-.42))]}
_G=lambda z,**k:{n:(tuple(np.array(q)+[0,0,z])) for n,q in k.items()}
SENDI["goblin"]=dict(jenis="biped",geser=(0,0,.488),gaya=dict(bungkuk=10,berat=.25,turun=22,tebal=.12,genggam_r=70),L=_G(.488,panggul=(0,.03,.0),dada=(0,.05,.17),leher=(0,.03,.32),kepala=(0,-.02,.375),puncak=(0,-.02,.47),rahang=(0,-.03,.345),dagu=(0,-.15,.31),
  bahu=(.155,.06,.29),siku=(.235,.11,.15),tangan=(.345,.02,.045),jari=(.41,-.04,-.05),paha=(.075,.02,-.04),lutut=(.135,-.01,-.24),mata_kaki=(.165,.085,-.43),ujung_kaki=(.22,-.07,-.475)))
SENDI["naga"]=dict(jenis="kaki4",geser=(0,0,.316),gaya=dict(naga=True,berat=.9,langkah=.95,lipat=.10,tebal=.34),mulut=dict(garis=[(-.497,.150+.316),(-.44,.143+.316),(-.395,.150+.316),(-.355,.160+.316)],lebar=.036,dalam=.010,gigi=9,besar=.0068,zmin=.09+.316),
  L=dict(panggul=(0,-.01,-.11+.316),dada=(0,-.20,-.02+.316),leher=(0,-.25,.01+.316),leher2=[(0,-.288,.06+.316),(0,-.292,.115+.316)],kepala=(0,-.305,.165+.316),moncong=(0,-.49,.170+.316),rahang=(0,-.345,.150+.316),dagu=(0,-.485,.135+.316),
  ekor=[(0,.08,-.215+.316),(0,.16,-.248+.316),(0,.24,-.252+.316),(0,.32,-.230+.316),(0,.40,-.185+.316),(0,.49,-.155+.316)],
  dp_bahu=(.085,-.195,-.08+.316),dp_siku=(.105,-.150,-.175+.316),dp_pergelangan=(.10,-.185,-.275+.316),dp_ujung=(.11,-.25,-.312+.316),bl_paha=(.075,-.02,-.10+.316),bl_lutut=(.115,-.085,-.185+.316),bl_tumit=(.10,.005,-.262+.316),bl_ujung=(.10,-.085,-.312+.316),
  sayap=[(.055,-.17,.0+.316),(.108,-.18,.10+.316),(.165,-.19,.185+.316),[(.42,-.175,.285+.316),(.41,.0,.03+.316),(.26,.075,-.09+.316),(.165,.06,-.12+.316)]]))
def _naga_berat(v): # Naga Lava: badan & leher tebal, kaki pendek kekar, sayap pendek robek
    v=v.copy(); t=np.abs(v[:,0])<.14; k=np.where(t,1.28,1.0); v[:,0]*=np.where(t,1.28,1.0); v[:,0]=np.where(~t,np.sign(v[:,0])*(np.abs(v[:,0])*.90+.053),v[:,0]); b=np.exp(-((v[:,1]+.12)/.22)**2)*t; v[:,2]=np.where(v[:,2]>.10,.10+(v[:,2]-.10)*(.88+.10*b),v[:,2]*.88+.012); v[:,2]=np.maximum(v[:,2],0); hd=(v[:,1]<-.33)&t; v[hd,1]=-.33+(v[hd,1]+.33)*.92; return v
def _naga_ramping(v): # naga muda: badan ramping, leher & ekor panjang
    v=v.copy(); t=np.abs(v[:,0])<.13; v[:,0]*=np.where(t,.80,1.0); v[:,0]=np.where(~t,np.sign(v[:,0])*(np.abs(v[:,0])*1.10-.039),v[:,0]); v[:,1]=np.where(v[:,1]>.06,.06+(v[:,1]-.06)*1.22,v[:,1]); u=np.clip((v[:,2]-.33)/.15,0,1)*(v[:,1]<-.2)*t; v[:,2]+=.035*u; return v
SENDI["naga_berat"]=dict(SENDI["naga"],jala="naga",proporsi=_naga_berat,gaya=dict(naga=True,berat=1.3,langkah=.85,lipat=.14,tebal=.36))
SENDI["naga_ramping"]=dict(SENDI["naga"],jala="naga",proporsi=_naga_ramping,gaya=dict(naga=True,berat=.45,langkah=1.0,lipat=.12,tebal=.30))
# ---- turunan goblin: proporsi lain supaya siluetnya berbeda
def _lem(v,z0,z1,lo,hi): t=np.clip((v[:,2]-z0)/(z1-z0),0,1); t=t*t*(3-2*t); return lo+(hi-lo)*t
def _kekar(v):  # penjaga: bahu lebar, badan tebal, kepala kecil, kaki pendek
    v=v.copy(); b=np.exp(-((v[:,2]-.72)/.16)**2)*(np.abs(v[:,0])<.30); v[:,0]*=1+.24*b; v[:,1]=(v[:,1]-.04)*(1+.30*b)+.04; k=_lem(v,.80,.86,1,.90); v[:,0]*=k; v[:,1]=(v[:,1]+.02)*k-.02; v[:,2]=np.where(v[:,2]<.45,v[:,2]*.92,v[:,2]-.036); return v
def _raja(v):   # raja: raksasa berperut, lengan & bahu besar, kepala condong
    v=v.copy(); p=np.exp(-((v[:,2]-.56)/.12)**2)*(np.abs(v[:,0])<.19); v[:,1]=np.where(v[:,1]<.04,(v[:,1]-.04)*(1+.75*p)+.04,v[:,1]); v[:,0]*=1+.22*p; b=np.exp(-((v[:,2]-.74)/.13)**2); v[:,0]*=1+.30*b; v[:,1]=(v[:,1]-.05)*(1+.38*b)+.05; k=_lem(v,.82,.88,1,.84); v[:,0]*=k; v[:,1]=(v[:,1]+.03)*k-.03; v[:,2]=np.where(v[:,2]<.45,v[:,2]*.86,v[:,2]-.063); return v
def _kurus(v):  # pemburu: tinggi kurus, telinga panjang
    v=v.copy(); v[:,0]*=_lem(v,.40,.60,1,.90); v[:,1]=(v[:,1]-.04)*.88+.04; v[:,2]=np.where(v[:,2]<.45,v[:,2]*1.16,v[:,2]+.072); t=(v[:,2]>.93)&(np.abs(v[:,0])>.055); v[t,2]+=(np.abs(v[t,0])-.055)*.45; return v
SENDI["goblin_kuat"]=dict(SENDI["goblin"],jala="goblin",proporsi=_kekar,gaya=dict(bungkuk=6,berat=.45,turun=20,tebal=.14,lebar=.02,genggam_r=70))
SENDI["goblin_raja"]=dict(SENDI["goblin"],jala="goblin",proporsi=_raja,gaya=dict(bungkuk=12,berat=.9,turun=14,tebal=.18,lebar=.03,genggam_r=70))
SENDI["goblin_kurus"]=dict(SENDI["goblin"],jala="goblin",proporsi=_kurus,gaya=dict(bungkuk=16,berat=.12,turun=24,tebal=.11,langkah=.7,genggam_r=70))
# ================= KULIT (cat.py): nama -> resep warna =================
KULIT={}
def _bel(P,a,e,ks,mt,ao,g,sat,nl,f):
    fbm,sm,hx,rt=f; b=sm(.045,.03,np.abs(P[:,0]))*sm(-.02,.03,P[:,2]); fm=sm(.10,.02,np.abs(P[:,1]-.12))*sm(.03,.05,np.abs(P[:,0])); hj=hx("5c6a2a")*(.30+1.8*g[:,None]); k=(.72*np.maximum(b,.5*fm))[:,None]; a=np.clip(a*1.15,0,1)*(1-k)+hj*k; return a,e,ks*.8,mt
KULIT["belalang"]=dict(jala="belalang",terang=.0,jenuh=1.0,mata=[((.030,-.262,.140),.024,"5a1a10",.12)],ubah=_bel)

KULIT["goblin"]=dict(jala="goblin",kasar=.62,tajam=.8)

KULIT["goblin_kuat"]=dict(jala="goblin",kasar=.62,tajam=.8,tinta=("6d6a3c",.45))
KULIT["goblin_kurus"]=dict(jala="goblin",kasar=.62,tajam=.8,tinta=("4a6a58",.45))
KULIT["goblin_raja"]=dict(jala="goblin",kasar=.6,tajam=.9,tinta=("3f5a24",.40),kontras=1.15)
KULIT["goblin_merah"]=dict(jala="goblin",kasar=.62,tajam=.8,tinta=("8a4a30",.50))
KULIT["goblin_lava"]=dict(jala="goblin",gaya="lava",tajam=.8,mata=[((.030,-.150,.402),.012,"ffd040",.9)])
KULIT["goblin_kutuk"]=dict(jala="goblin",gaya="kutuk",tajam=.8)

KULIT["naga"]=dict(jala="naga",kasar=.50,tajam=.9,rata=.55,sasaran=.27,kontras=1.12,jenuh=1.15,gigi="e6dcbc",rongga="6a1a14",mata=[((.031,-.402,.192),.0085,"ffb020",.95,"celah")])

_mn=lambda c,k=1.0:[((.031,-.402,.192),.0085,c,k,"celah")]
KULIT["naga_kutuk"]=dict(KULIT["naga"],gaya="kutuk",urat="8a38ff",mata=_mn("c070ff"),rongga_pendar="401060")
KULIT["naga_lava"]=dict(KULIT["naga"],gaya="lava",mata=_mn("ffe060"),rongga="ff7a20",rongga_pendar="ff5a10")
KULIT["naga_bayangan"]=dict(KULIT["naga"],gaya="bayangan",mata=_mn("e090ff"),rongga_pendar="7030c0")
KULIT["naga_api"]=dict(KULIT["naga"],tinta=("c8571c",.62),sasaran=.36,mata=_mn("ffe040"),rongga_pendar="c03a08")
