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
BUANG={"goblin":[((.03,.0,-.60),(.145,.3,-.445)),((.14,.135,-.6),(.3,.3,-.42))]}
_G=lambda z,**k:{n:(tuple(np.array(q)+[0,0,z])) for n,q in k.items()}
SENDI["goblin"]=dict(jenis="biped",geser=(0,0,.488),gaya=dict(bungkuk=10,berat=.25,turun=22,tebal=.12),L=_G(.488,panggul=(0,.03,.0),dada=(0,.05,.17),leher=(0,.03,.32),kepala=(0,-.02,.375),puncak=(0,-.02,.47),rahang=(0,-.03,.345),dagu=(0,-.15,.31),
  bahu=(.155,.06,.29),siku=(.235,.11,.15),tangan=(.345,.02,.045),jari=(.41,-.04,-.05),paha=(.075,.02,-.04),lutut=(.135,-.01,-.24),mata_kaki=(.165,.085,-.43),ujung_kaki=(.22,-.07,-.475)))
# ================= KULIT (cat.py): nama -> resep warna =================
KULIT={}
def _bel(P,a,e,ks,mt,ao,g,sat,nl,f):
    fbm,sm,hx,rt=f; b=sm(.045,.03,np.abs(P[:,0]))*sm(-.02,.03,P[:,2]); fm=sm(.10,.02,np.abs(P[:,1]-.12))*sm(.03,.05,np.abs(P[:,0])); hj=hx("5c6a2a")*(.30+1.8*g[:,None]); k=(.72*np.maximum(b,.5*fm))[:,None]; a=np.clip(a*1.15,0,1)*(1-k)+hj*k; return a,e,ks*.8,mt
KULIT["belalang"]=dict(jala="belalang",terang=.0,jenuh=1.0,mata=[((.030,-.262,.140),.024,"5a1a10",.12)],ubah=_bel)

KULIT["goblin"]=dict(jala="goblin",kasar=.62,tajam=.8)
