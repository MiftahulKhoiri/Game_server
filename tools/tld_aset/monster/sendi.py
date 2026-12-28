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
LURUS={"ayam":[(-1,-.03),(1,-.03)],"kancil":[(-1,-.01),(1,-.01)],"tikus":[(-1,-.025),(1,-.025)],"babi":[(-.5,.068),(-.4,.055),(-.3,.03),(-.1,.0),(.1,-.022),(.3,-.045),(.5,-.085)],"orc":[(-1,-.022),(1,-.022)],"serigala":[(-.5,.047),(-.3,.062),(-.15,.078),(0,.055),(.15,.0),(.3,-.06),(.42,-.125),(.5,-.185)]}  # garis tengah badan (y,x) yang diluruskan ke x=0
BUANG={"ayam":[((-.6,.065,-.5),(.6,.9,-.40)),((-.6,-.9,-.5),(.6,-.205,-.40)),((.165,-.9,-.5),(.6,.9,-.40)),((-.6,-.9,-.5),(-.165,.9,-.40)),((-.6,-.6,-.426),(.6,.6,-.411),"datar")],"kancil":[((-.6,.305,-.5),(.6,.9,.6)),((-.6,-.25,-.5),(.6,.9,-.379),"datar"),((-.6,-.06,-.5),(.6,.085,-.35)),((.115,-.6,-.5),(.6,.6,-.36)),((-.6,-.6,-.5),(-.125,.6,-.36))],"tikus":[((-.6,.12,-.5),(.6,.7,-.362)),((-.6,-.2,-.5),(.6,.7,-.378),"datar"),((-.25,-.52,.0),(.25,-.385,.126)),((.10,-.55,.13),(.4,-.40,.28)),((-.4,-.55,.13),(-.10,-.40,.28))],"kelelawar":[((.13,-.25,-.55),(.45,.35,-.385)),((-.35,-.25,-.55),(.35,.35,-.440),"datar")],"beruang":[((-.6,.255,-.55),(.6,.7,-.425)),((-.099,.0,-.55),(.099,.6,-.45)),((-.3,.20,-.55),(.3,.6,-.44),"datar")],"babi":[((-.6,-.1,-.319),(.6,.9,-.298),"datar")],"orc":[((-.5,-.3,-.446),(.5,.4,-.418),"datar"),((-.070,-.3,-.448),(.075,.4,-.41)),((-.5,.098,-.448),(.5,.4,-.41)),((.250,-.3,-.448),(.5,.4,-.41)),((-.5,-.3,-.448),(-.262,.4,-.41))],"serigala":[((-.6,-.6,-.7),(.6,.9,-.3815))],"naga":[((-.6,-.152,-.7),(.6,.9,-.3115))],"goblin":[((.03,.0,-.60),(.145,.3,-.445)),((.14,.135,-.6),(.3,.3,-.42))]}
_G=lambda z,**k:{n:(tuple(np.array(q)+[0,0,z])) for n,q in k.items()}
SENDI["goblin"]=dict(jenis="biped",geser=(0,0,.488),gaya=dict(bungkuk=10,berat=.25,turun=22,tebal=.12,genggam_r=70),L=_G(.488,panggul=(0,.03,.0),dada=(0,.05,.17),leher=(0,.03,.32),kepala=(0,-.02,.375),puncak=(0,-.02,.47),rahang=(0,-.03,.345),dagu=(0,-.15,.31),
  bahu=(.155,.06,.29),siku=(.235,.11,.15),tangan=(.345,.02,.045),jari=(.41,-.04,-.05),paha=(.075,.02,-.04),lutut=(.135,-.01,-.24),mata_kaki=(.165,.085,-.43),ujung_kaki=(.22,-.07,-.475)))
SENDI["naga"]=dict(jenis="kaki4",mata=[(-.418,.186+.316,.0092,(1,-.62,.10),True)],geser=(0,0,.316),gaya=dict(naga=True,berat=.9,langkah=.95,lipat=.10,tebal=.34),mulut=dict(garis=[(-.497,.150+.316),(-.44,.143+.316),(-.395,.150+.316),(-.355,.160+.316)],lebar=.036,dalam=.010,gigi=10,besar=.0050,zmin=.09+.316),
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
if _os.path.exists(_B+"olah/kerangka_L.json"): SENDI["kerangka"]=dict(jenis="biped",bobot="jarak",gaya=dict(bungkuk=8,berat=.15,turun=4,tebal=.07,genggam_r=70),L=json.load(open(_B+"olah/kerangka_L.json")))
def _rahang_srg(v,W,bn,r,J):
    j=bn.index("rahang"); k=bn.index("kepala"); z=v[:,2]-.383; m=(v[:,1]<-.375)&(z<np.interp(v[:,1],[-.5,-.375],[.186,.178])); u=(v[:,1]<-.33)&~m; W[m]=0; W[m,j]=1; W[u,j]=0; W[u,k]+=1e-3; return W
SENDI["serigala"]=dict(jenis="kaki4",mata=[(-.392,.262+.383,.0100,(1,-1.0,.12),False)],geser=(0,0,.383),gaya=dict(berat=.15,tebal=.24,langkah=.8),atur=_rahang_srg,halus=2,L=_G(.383,panggul=(0,.30,.12),dada=(0,-.10,.13),leher=(0,-.17,.15),kepala=(0,-.29,.265),moncong=(0,-.48,.215),rahang=(0,-.365,.19),dagu=(0,-.45,.155),
  dp_bahu=(.075,-.09,.02),dp_siku=(.08,-.075,-.10),dp_pergelangan=(.07,-.105,-.26),dp_ujung=(.074,-.17,-.375),dp_bahu_r=(-.085,-.13,.02),dp_siku_r=(-.088,-.115,-.10),dp_pergelangan_r=(-.087,-.148,-.26),dp_ujung_r=(-.081,-.215,-.375),
  bl_paha=(.09,.27,.03),bl_lutut=(.11,.255,-.10),bl_tumit=(.108,.385,-.24),bl_ujung=(.114,.285,-.375),bl_paha_r=(-.10,.19,.03),bl_lutut_r=(-.13,.165,-.10),bl_tumit_r=(-.145,.285,-.24),bl_ujung_r=(-.185,.205,-.375)))
SENDI["serigala"]["L"]["ekor"]=[tuple(np.array(q)+[0,0,.383]) for q in ((-.01,.40,.07),(-.02,.425,-.06),(-.03,.43,-.16),(-.04,.44,-.25),(-.04,.46,-.31))]
def _rubah(v): # ramping, kaki halus, moncong runcing, ekor besar terangkat
    v=v.copy(); z=v[:,2]; ek=np.clip((v[:,1]-.36)/.05,0,1)*np.clip((.50-z)/.08,0,1)*(np.abs(v[:,0]+.03)<.10); b=1-ek; v[:,0]*=1-.24*b; v[:,1]=np.where(ek<.5,v[:,1],v[:,1]); c=np.array([-.02,.43]); v[:,0]=v[:,0]+(v[:,0]-c[0])*.55*ek; v[:,1]=v[:,1]+(v[:,1]-c[1])*.55*ek
    hd=np.clip((-.34-v[:,1])/.06,0,1); v[:,0]*=1-.22*hd; v[:,2]=np.where(z<.30,z*.90,z-.03); tl=(z>.70)*np.clip((z-.70)/.05,0,1); v[:,2]+=tl*.035; bd=np.clip((z-.33)/.1,0,1)*np.clip((.62-z)/.05,0,1)*(np.abs(v[:,1])<.33); v[:,2]+=bd*.018; return v
def _alfa(v):  # bahu & surai besar
    v=v.copy(); m=np.exp(-((v[:,1]+.16)/.15)**2)*np.clip((v[:,2]-.36)/.12,0,1); v[:,0]*=1+.26*m; v[:,2]+=.045*m*np.clip((v[:,2]-.45)/.1,0,1); return v
SENDI["rubah"]=dict(SENDI["serigala"],jala="serigala",proporsi=_rubah,gaya=dict(berat=.05,tebal=.20,langkah=.8)); del SENDI["rubah"]["atur"]
SENDI["serigala_besar"]=dict(SENDI["serigala"],jala="serigala",proporsi=_alfa,gaya=dict(berat=.3,tebal=.26,langkah=.85))
SENDI["orc"]=dict(jenis="biped",geser=(0,0,.5),gaya=dict(bungkuk=5,berat=.7,turun=10,tebal=.13,genggam_r=60),L=_G(.5,panggul=(0,-.03,-.02),dada=(0,-.01,.17),leher=(0,.0,.29),kepala=(0,-.04,.345),puncak=(0,-.06,.45),rahang=(0,-.05,.335),dagu=(0,-.15,.30),
  bahu=(.152,.0,.235),siku=(.222,.0,.10),tangan=(.288,-.075,-.005),jari=(.288,-.13,-.115),paha=(.085,-.03,-.08),lutut=(.125,-.075,-.24),mata_kaki=(.137,.025,-.42),ujung_kaki=(.165,-.12,-.478)))
def _kepo(v): return _lem(v,.80,.83,0,1)*(v[:,1]<.03)
def _o_buas(v): # beringas: punuk & bahu raksasa, lengan panjang
    v=v.copy(); b=np.exp(-((v[:,2]-.75)/.11)**2)*(1-_kepo(v)); v[:,0]*=1+.24*b; v[:,1]=np.where(v[:,1]>-.02,-.02+(v[:,1]+.02)*(1+.75*b),v[:,1]*(1+.15*b)); l=np.clip((np.abs(v[:,0])-.20)/.05,0,1)*(v[:,2]>.35)*(v[:,2]<.72); v[:,0]*=1+.06*l; v[:,2]-=.05*l*np.clip((.72-v[:,2])/.15,0,1); h=_kepo(v); v[:,1]-=.05*h; v[:,2]-=.045*h; return v
def _o_penjaga(v): # tebal & tegap
    v=v.copy(); b=np.exp(-((v[:,2]-.66)/.17)**2)*(1-_kepo(v)); v[:,0]*=1+.13*b; v[:,1]=-.03+(v[:,1]+.03)*(1+.22*b); return v
def _o_batu(v):  # bongkah batu: tanpa jambul, kepala tenggelam, badan kotak lebar, lengan & tinju besar, kaki pendek
    v=v.copy(); j=v[:,2]>.925; v[j,2]=.925+(v[j,2]-.925)*.12; m=j&(v[:,1]>.0); v[m,1]*=.3; h=_kepo(v); b=np.exp(-((v[:,2]-.70)/.17)**2)*(1-h); v[:,0]*=1+.34*b; v[:,1]=-.03+(v[:,1]+.03)*(1+.42*b); l=np.clip((np.abs(v[:,0])-.19)/.14,0,1)*np.clip((v[:,2]-.34)/.05,0,1)*np.clip((.66-v[:,2])/.16,0,1); c=np.sign(v[:,0])*.33; v[:,0]+=(v[:,0]-c)*.38*l; v[:,1]+=(v[:,1]+.08)*.38*l; v[:,2]-=.03*l; v[:,2]=np.where(v[:,2]<.42,v[:,2]*.88,v[:,2]-.05); v[:,2]-=.03*h; v[:,1]-=.02*h; return v
SENDI["orc_buas"]=dict(SENDI["orc"],jala="orc",proporsi=_o_buas,gaya=dict(bungkuk=20,berat=.6,turun=6,tebal=.16))
SENDI["orc_penjaga"]=dict(SENDI["orc"],jala="orc",proporsi=_o_penjaga,gaya=dict(bungkuk=2,berat=.85,turun=8,tebal=.15,genggam_r=60))
SENDI["orc_batu"]=dict(SENDI["orc"],jala="orc",proporsi=_o_batu,gaya=dict(bungkuk=8,berat=1.2,turun=4,tebal=.18,genggam_r=60))
SENDI["babi"]=dict(jenis="kaki4",mata=[(-.352,.118+.322,.0085,(1,-.75,.15),False)],geser=(0,0,.322),gaya=dict(berat=.5,tebal=.34,langkah=.62),halus=3,L=_G(.322,panggul=(0,.27,.10),dada=(0,-.11,.08),leher=(0,-.19,.08),kepala=(0,-.27,.09),moncong=(0,-.47,.05),
  dp_bahu=(.06,-.03,-.03),dp_siku=(.06,-.035,-.13),dp_pergelangan=(.068,-.061,-.24),dp_ujung=(.078,-.125,-.31),dp_bahu_r=(-.085,-.09,-.03),dp_siku_r=(-.08,-.095,-.13),dp_pergelangan_r=(-.072,-.136,-.24),dp_ujung_r=(-.09,-.20,-.31),
  bl_paha=(.09,.31,.0),bl_lutut=(.10,.27,-.11),bl_tumit=(.094,.352,-.21),bl_ujung=(.103,.262,-.31),bl_paha_r=(-.07,.31,.0),bl_lutut_r=(-.065,.27,-.11),bl_tumit_r=(-.055,.352,-.21),bl_ujung_r=(-.075,.262,-.31)))
SENDI["babi"]["L"]["ekor"]=[tuple(np.array(q)+[0,0,.322]) for q in ((0,.45,.10),(0,.475,.0),(0,.49,-.10))]
def _babi_taring(v): # celeng besar: punuk bahu & taring raksasa
    v=v.copy(); b=np.exp(-((v[:,1]+.14)/.14)**2)*np.clip((v[:,2]-.36)/.15,0,1); v[:,2]+=.055*b; v[:,0]*=1+.14*b; t=(v[:,1]<-.31)&(v[:,2]>.325)&(np.abs(v[:,0])>.062)&(v[:,2]<.415); c=np.stack([np.sign(v[:,0])*.06,np.full(len(v),-.37),np.full(len(v),.33)],1); v=np.where(t[:,None],c+(v-c)*1.55,v); return v
SENDI["babi_taring"]=dict(SENDI["babi"],jala="babi",proporsi=_babi_taring,gaya=dict(berat=.6,tebal=.34,langkah=.6))
_BA=np.radians(21)
def _tunduk(v,balik=False):
    """beruang dari gambar setengah berdiri -> menapak empat kaki: badan & kaki depan diputar di pinggul"""
    v=v.copy(); y,z=v[:,1],v[:,2]-.49; h=lambda a:(lambda k:k*k*(3-2*k))(np.clip(a,0,1)); w=np.maximum(h((z+.30)/.24),h((-.04-y)/.06)*(z>-.40)); a=_BA*w; py,pz=y-.22,z+.25; v[:,1]=.22+py*np.cos(a)-pz*np.sin(a); v[:,2]=-.25+py*np.sin(a)+pz*np.cos(a)+.49; return v
def _rahang_brg(v,W,bn,r,J):
    a=-_BA; py,pz=v[:,1]-.22,v[:,2]-.49+.25; y=.22+py*np.cos(a)-pz*np.sin(a); z=-.25+py*np.sin(a)+pz*np.cos(a); j,k=bn.index("rahang"),bn.index("kepala"); m=(y<-.30)&(z<np.interp(y,[-.43,-.30],[.236,.248]))&(z>.12); u=(y<-.27)&(z>.12)&~m; W[m]=0; W[m,j]=1; W[u,j]=0; W[u,k]+=1e-3; return W
SENDI["beruang"]=dict(jenis="kaki4",mata=[(-.318,.345+.49,.0095,(1,-1.1,.1),False)],proporsi=_tunduk,atur=_rahang_brg,geser=(0,0,.49),gaya=dict(berat=.8,tebal=.62,langkah=.62),halus=3,L=_G(.49,panggul=(0,.24,-.08),dada=(0,.02,.20),leher=(0,-.07,.26),kepala=(0,-.18,.31),moncong=(0,-.43,.28),rahang=(0,-.27,.24),dagu=(0,-.41,.215),
  dp_bahu=(.21,-.02,.08),dp_siku=(.255,-.02,-.08),dp_pergelangan=(.175,-.195,-.22),dp_ujung=(.13,-.275,-.32),bl_paha=(.15,.20,-.12),bl_lutut=(.19,.05,-.27),bl_tumit=(.19,.17,-.42),bl_ujung=(.20,-.05,-.478)))
SENDI["beruang"]["L"]["ekor"]=[tuple(np.array(q)+[0,0,.49]) for q in ((0,.38,-.20),(0,.42,-.26),(0,.44,-.29))]
if _os.path.exists(_B+"olah/ular_tulang.json"): SENDI["ular_tulang"]=dict(jenis="ular",bobot="jarak",L=json.load(open(_B+"olah/ular_tulang.json")))
def _rahang_klw(v,W,bn,r,J):
    j,k=bn.index("rahang"),bn.index("kepala"); z=v[:,2]-.46; m=(v[:,1]<-.345)&(z<.014); u=(v[:,1]<-.31)&~m; W[m]=0; W[m,j]=1; W[u,j]=0; W[u,k]+=1e-3; return W
SENDI["kelelawar"]=dict(jenis="kelelawar",mata=[(-.375,.088+.46,.0095,(1,-.8,.2),False)],geser=(0,0,.46),atur=_rahang_klw,L=_G(.46,panggul=(0,.02,-.18),badan=(0,-.15,.05),kepala=(0,-.26,.08),moncong=(0,-.48,.05),rahang=(0,-.33,.02),dagu=(0,-.45,-.03),kaki=(.065,.05,-.27),cakar=(.07,-.04,-.45)))
_W=lambda *q:[tuple(np.array(p)+[0,0,.46]) for p in q]
SENDI["kelelawar"]["L"]["sayap"]=_W((.08,-.11,.10),(.18,-.06,.24),(.27,.04,.34))+[_W((.46,.33,.46),(.46,.38,.16),(.27,.26,.03),(.15,.12,.02))]
SENDI["kelelawar"]["L"]["angkat"]=.30
def _tikus(v): # dari duduk tegak menjadi merunduk di empat kaki
    v=v.copy(); y,z=v[:,1],v[:,2]-.40; h=lambda a:(lambda k:k*k*(3-2*k))(np.clip(a,0,1)); a=np.radians(23)*np.maximum(h((z+.35)/.16),h((-.30-y)/.03)*(z>-.25))*h((.62-y)/.2); py,pz=y-.20,z+.30; v[:,1]=.20+py*np.cos(a)-pz*np.sin(a); v[:,2]=-.30+py*np.sin(a)+pz*np.cos(a)+.40; return v
SENDI["tikus"]=dict(jenis="kaki4",mata=[(-.392,.245+.40,.0165,(1,-.45,.15),False)],proporsi=_tikus,geser=(0,0,.40),gaya=dict(berat=.05,tebal=.45,langkah=.55),halus=3,ekor_tabung=(.026,.004),L=_G(.40,panggul=(0,.22,-.12),dada=(0,-.12,.05),leher=(0,-.19,.12),kepala=(0,-.27,.19),moncong=(0,-.47,.19),
  dp_bahu=(.10,-.17,.01),dp_siku=(.115,-.225,-.06),dp_pergelangan=(.09,-.33,-.115),dp_ujung=(.065,-.385,-.18),bl_paha=(.12,.10,-.15),bl_lutut=(.15,-.03,-.24),bl_tumit=(.11,-.09,-.355),bl_ujung=(.12,-.28,-.392)))
SENDI["tikus"]["L"]["ekor"]=[tuple(np.array(q)+[0,0,.40]) for q in ((0,.36,-.27),(0,.50,-.345),(0,.66,-.372),(0,.84,-.375),(0,1.02,-.372),(0,1.18,-.375))]
SENDI["kancil"]=dict(jenis="kaki4",geser=(0,0,.385),gaya=dict(berat=.0,tebal=.22,langkah=.7),halus=2,L=_G(.385,panggul=(0,.20,.10),dada=(0,-.15,.10),leher=(0,-.22,.13),kepala=(0,-.31,.25),moncong=(0,-.48,.20),
  dp_bahu=(.07,-.14,.05),dp_siku=(.068,-.118,-.06),dp_pergelangan=(.075,-.142,-.23),dp_ujung=(.092,-.21,-.378),dp_bahu_r=(-.06,-.14,.05),dp_siku_r=(-.062,-.118,-.06),dp_pergelangan_r=(-.068,-.142,-.23),dp_ujung_r=(-.078,-.21,-.378),
  bl_paha=(.045,.20,.03),bl_lutut=(.036,.15,-.06),bl_tumit=(.032,.262,-.17),bl_ujung=(.035,.15,-.378),bl_paha_r=(-.06,.20,.03),bl_lutut_r=(-.062,.15,-.06),bl_tumit_r=(-.067,.255,-.17),bl_ujung_r=(-.074,.11,-.378)))
SENDI["kancil"]["L"]["ekor"]=[tuple(np.array(q)+[0,0,.385]) for q in ((0,.28,.17),(0,.30,.13),(0,.31,.09))]
SENDI["ayam"]=dict(jenis="unggas",geser=(0,0,.43),halus=2,L=_G(.43,badan=(0,.05,-.02),ekor=(0,.40,.22),leher=(0,-.21,.08),kepala=(0,-.34,.30),moncong=(0,-.49,.29),paha=(.08,-.01,-.15),lutut=(.08,.005,-.29),mata_kaki=(.08,-.045,-.39),ujung_kaki=(.08,-.17,-.415)))
# ---- turunan goblin: proporsi lain supaya siluetnya berbeda
def _lem(v,z0,z1,lo,hi): t=np.clip((v[:,2]-z0)/(z1-z0),0,1); t=t*t*(3-2*t); return lo+(hi-lo)*t
def _kep(v): # 1 di kepala/wajah: bagian ini tidak ikut dilebarkan bahu/perut
    return np.maximum(_lem(v,.80,.845,0,1),np.clip((-.035-v[:,1])/.03,0,1)*np.clip((v[:,2]-.765)/.02,0,1)*(np.abs(v[:,0])<.12))
def _kekar(v):  # penjaga: bahu lebar, badan tebal, kepala kecil, kaki pendek
    v=v.copy(); b=np.exp(-((v[:,2]-.72)/.16)**2)*(np.abs(v[:,0])<.30)*(1-_kep(v)); v[:,0]*=1+.24*b; v[:,1]=(v[:,1]-.04)*(1+.30*b)+.04; k=_lem(v,.80,.86,1,.90); v[:,0]*=k; v[:,1]=(v[:,1]+.02)*k-.02; v[:,2]=np.where(v[:,2]<.45,v[:,2]*.92,v[:,2]-.036); return v
def _raja(v):   # raja: raksasa berperut, lengan & bahu besar, kepala condong
    v=v.copy(); p=np.exp(-((v[:,2]-.56)/.12)**2)*(np.abs(v[:,0])<.19); v[:,1]=np.where(v[:,1]<.04,(v[:,1]-.04)*(1+.75*p)+.04,v[:,1]); v[:,0]*=1+.22*p; b=np.exp(-((v[:,2]-.74)/.13)**2)*(1-_kep(v)); v[:,0]*=1+.30*b; v[:,1]=(v[:,1]-.05)*(1+.38*b)+.05; k=_lem(v,.82,.88,1,.84); v[:,0]*=k; v[:,1]=(v[:,1]+.03)*k-.03; v[:,2]=np.where(v[:,2]<.45,v[:,2]*.86,v[:,2]-.063); return v
def _kurus(v):  # pemburu: tinggi kurus, telinga panjang
    v=v.copy(); v[:,0]*=_lem(v,.40,.60,1,.90); v[:,1]=(v[:,1]-.04)*.88+.04; v[:,2]=np.where(v[:,2]<.45,v[:,2]*1.16,v[:,2]+.072); t=(v[:,2]>.93)&(np.abs(v[:,0])>.055); v[t,2]+=(np.abs(v[t,0])-.055)*.45; return v
def _telinga(v,k): # kecilkan telinga
    t=(v[:,2]>.835)&(np.abs(v[:,0])>.052); v[t,0]=np.sign(v[t,0])*(.052+(np.abs(v[t,0])-.052)*k); v[t,2]=np.where(v[t,2]>.88,.88+(v[t,2]-.88)*(.45+.55*k),v[t,2]); return v
def _ogre(v):   # gendut raksasa: perut bulat besar, kepala kecil tenggelam, kaki tiang pendek
    v=_telinga(v.copy(),.45); hh=1-_kep(v); r=np.abs(v[:,0])<.20; p=hh*np.exp(-((v[:,2]-.58)/.135)**2)*r; v[:,1]=np.where(v[:,1]<.05,(v[:,1]-.05)*(1+1.55*p)+.05,(v[:,1]-.05)*(1+.5*p)+.05); v[:,0]*=1+.62*p; b=np.exp(-((v[:,2]-.75)/.11)**2)*(1-p)*hh; v[:,0]*=1+.26*b; v[:,1]=(v[:,1]-.05)*(1+.45*b)+.05
    kk=np.clip((.42-v[:,2])/.1,0,1); cx=np.sign(v[:,0])*.13; v[:,0]=v[:,0]*(1-kk)+(cx*1.12+(v[:,0]-cx)*1.45)*kk; v[:,1]=.03+(v[:,1]-.03)*(1+.35*kk); k=_lem(v,.81,.87,1,.80); v[:,0]*=k; v[:,1]=(v[:,1]+.02)*k-.02; v[:,2]=np.where(v[:,2]<.45,v[:,2]*.80,v[:,2]-.09); v[:,2]-=.035*_lem(v,.70,.76,0,1); return v
def _iblis(v):  # dada segitiga terbalik, pinggang ramping, lengan panjang besar
    v=_telinga(v.copy(),.05); b=np.exp(-((v[:,2]-.75)/.10)**2)*(1-_kep(v)); v[:,0]*=1+.34*b; v[:,1]=(v[:,1]-.05)*(1+.40*b)+.05; w=np.exp(-((v[:,2]-.55)/.07)**2)*(np.abs(v[:,0])<.18); v[:,0]*=1-.10*w; l=np.clip((np.abs(v[:,0])-.24)/.05,0,1)*(v[:,2]>.30); v[:,0]*=1+.10*l; v[:,2]-=.05*l; v[:,1]=(v[:,1]-.04)*(1+.18*l)+.04; v[:,2]=np.where(v[:,2]<.45,v[:,2]*1.10,v[:,2]+.045); return v
SENDI["ogre"]=dict(SENDI["goblin"],jala="goblin",proporsi=_ogre,gaya=dict(bungkuk=6,berat=1.1,turun=8,tebal=.22,lebar=.05,genggam_r=70))
SENDI["iblis"]=dict(SENDI["goblin"],jala="goblin",proporsi=_iblis,gaya=dict(bungkuk=16,berat=.6,turun=16,tebal=.15))
SENDI["goblin_kuat"]=dict(SENDI["goblin"],jala="goblin",proporsi=_kekar,gaya=dict(bungkuk=6,berat=.45,turun=20,tebal=.14,lebar=.02,genggam_r=70))
SENDI["goblin_raja"]=dict(SENDI["goblin"],jala="goblin",proporsi=_raja,gaya=dict(bungkuk=12,berat=.9,turun=14,tebal=.18,lebar=.03,genggam_r=70))
SENDI["goblin_kurus"]=dict(SENDI["goblin"],jala="goblin",proporsi=_kurus,gaya=dict(bungkuk=16,berat=.12,turun=24,tebal=.11,langkah=.7,genggam_r=70))
# ================= KULIT (cat.py): nama -> resep warna =================
KULIT={}
def _bel(P,a,e,ks,mt,ao,g,sat,nl,f):
    fbm,sm,hx,rt=f; b=sm(.045,.03,np.abs(P[:,0]))*sm(-.02,.03,P[:,2]); fm=sm(.10,.02,np.abs(P[:,1]-.12))*sm(.03,.05,np.abs(P[:,0])); hj=hx("5c6a2a")*(.30+1.8*g[:,None]); k=(.72*np.maximum(b,.5*fm))[:,None]; a=np.clip(a*1.15,0,1)*(1-k)+hj*k; return a,e,ks*.8,mt
KULIT["belalang"]=dict(jala="belalang",terang=.0,jenuh=1.0,mata=[((.030,-.262,.140),.024,"5a1a10",.12)],ubah=_bel)

KULIT["goblin"]=dict(jala="goblin",kasar=.62,tajam=.8,jenuh=.82,sasaran=.29)

KULIT["goblin_kuat"]=dict(jala="goblin",jenuh=.80,sasaran=.28,kasar=.62,tajam=.8,tinta=("6d6a3c",.45))
KULIT["goblin_kurus"]=dict(jala="goblin",jenuh=.80,sasaran=.28,kasar=.62,tajam=.8,tinta=("4a6a58",.45))
KULIT["goblin_raja"]=dict(jala="goblin",jenuh=.80,sasaran=.28,kasar=.6,tajam=.9,tinta=("3f5a24",.40),kontras=1.15)
KULIT["goblin_merah"]=dict(jala="goblin",jenuh=.80,sasaran=.28,kasar=.62,tajam=.8,tinta=("8a4a30",.50))
KULIT["goblin_lava"]=dict(jala="goblin",gaya="lava",tajam=.8,mata=[((.023,-.131,.392),.013,"ffc030",.9,None,False),((-.044,-.139,.391),.011,"ffc030",.9,None,False)])
KULIT["goblin_kutuk"]=dict(jala="goblin",gaya="kutuk",tajam=.8)

def _naga_awal(P,a,g,nl,f):
    fbm,sm,hx,rt=f; kp=sm(-.30,-.34,P[:,1])*sm(.05,.09,P[:,2]); mrah=np.clip((a[:,0]-np.maximum(a[:,1],a[:,2])-.05)*7,0,1); td=sm(.205,.235,P[:,2]); pc=np.clip((g-.42)*6,0,1)*(1-td)*kp
    k=np.maximum(kp*mrah*(1-td)*.85,pc)[:,None]; a=a*(1-k)+hx("33292c")*(.6+.8*fbm(P,60,3)[:,None])*k
    pk=(1-kp)*mrah*(np.abs(P[:,0])<.045)*(P[:,2]>-.24); a=a*(1-.55*pk[:,None])+hx("5a1c1a")*.5*pk[:,None]
    ht=kp*sm(.12,.05,g)*(nl[:,2]>.2); a=a+(hx("2c262a")*(.7+.7*fbm(P,40,5)[:,None]))*ht[:,None]; return a
def _naga_sisik(P,a,nl):
    mr=np.clip((a[:,0]-a[:,2]-.14)*7,0,1); td=(P[:,2]>.215)*(P[:,1]<-.25)*(np.abs(P[:,0])>.015); return (1-mr)*(1-td)*np.clip(1-(np.abs(P[:,0])-.13)*40*(P[:,2]>-.02),0,1)
KULIT["naga"]=dict(jala="naga",kasar=.52,tajam=.9,rata=.6,sasaran=.29,kontras=1.12,jenuh=1.05,gigi="b8a988",rongga="4a1410",iris="ffa818",awal=_naga_awal,sisik=(.0135,_naga_sisik))
_selaput=lambda P,a:np.clip((a[:,0]-a[:,2]-.10)*6,0,1)*np.clip((np.abs(P[:,0])-.07)*30,0,1)

KULIT["naga_kutuk"]=dict(KULIT["naga"],gaya="kutuk",urat="8a38ff",iris="b040ff",iris_kuat=.9,rongga="3a0c10",selaput=_selaput,sasaran=.36)
KULIT["naga_lava"]=dict(KULIT["naga"],gaya="lava",selaput=lambda P,a:np.clip((a[:,0]-a[:,2]-.10)*6,0,1)*np.clip((np.abs(P[:,0])-.07)*30,0,1),iris="ffe060",rongga="4a140a",lidah="6a2010",rongga_pendar="c83406")
KULIT["naga_bayangan"]=dict(KULIT["naga"],gaya="bayangan",iris="d070ff",iris_kuat=.9,rongga="2a0c30",selaput=_selaput)
KULIT["naga_api"]=dict(KULIT["naga"],tinta=("c8571c",.62),sasaran=.36,iris="ffe040",rongga_pendar="c03a08")

def _mantel(warna):
    """mantel bulu menurut letak badan (z dari tanah): punggung, sisi, perut, kaki, moncong, ekor; rincian gelap-terang dari gambar"""
    def f_(P,a,g,nl,f):
        fbm,sm,hx,rt=f; K_=f_.K; det=K_.get("_det",np.ones(len(P)))[:,None]; x,y=P[:,0],P[:,1]; z=P[:,2]+.383; n=(fbm(P*[1,.35,1],34,4)-.5)*.07; H=lambda k:hx(warna[k]); ek=sm(.385,.42,y)*sm(.50,.44,z)
        t=sm(.33,.62,z+n)*(1-.35*sm(-.30,-.38,y)); r=H("sisi")*(1-t[:,None])+H("punggung")*t[:,None]
        pr=np.maximum(sm(.335,.275,z+n)*sm(.12,.20,z)*(y<.30),sm(-.21,-.27,y+n*.5)*sm(.56,.47,z+n)); pr=np.maximum(pr,sm(-.375,-.41,y+n*.3)*sm(.605,.575,z)); pr=np.maximum(pr,.55*sm(-.30,-.34,y)*sm(.64,.59,z)*sm(.05,.09,np.abs(x)))*(1-ek); r=r*(1-pr[:,None])+H("perut")*pr[:,None]
        kk=sm(warna.get("kz",.24)+.03,warna.get("kz",.24)-.06,z+n)*(1-ek); r=r*(1-kk[:,None])+H("kaki")*kk[:,None]; u=ek*sm(.19,.13,z+n); r=r*(1-ek[:,None]*(1-u[:,None])*.7)+H("ekor")*(ek*(1-u))[:,None]*.7; r=r*(1-u[:,None])+H("ujung")*u[:,None]; tl=sm(.70,.735,z)*(nl[:,1]>-.2); r=r*(1-.75*tl[:,None])+H("telinga")*.75*tl[:,None]
        hid=((y<-.452)&(z>.565)&(z<.625)).astype(float); mul=((y<-.36)&(z<.585)&(z>.50)&((a[:,0]>a[:,1]*1.45)|(g<.10))).astype(float); r=r*(.82+.18*det)*(.94+.12*fbm(P,9,8)[:,None]); k=np.maximum(mul,0)[:,None]; a=np.where((g<.17)[:,None],hx('5a1a1a')*(.45+2.6*g[:,None]),a); r=r*(1-hid[:,None])+hx("141110")*hid[:,None]; return np.clip(r*(1-k)+a*k,0,1)
    return f_
_SRG=dict(punggung="2e2923",sisi="5c5243",perut="8f826b",kaki="75644a",ekor="3a332a",ujung="191511",telinga="352a20")
_HTM=dict(punggung="16161a",sisi="26262b",perut="3a3a3e",kaki="242428",ekor="17171a",ujung="0e0e10",telinga="17171a")
_ALF=dict(punggung="1c1d23",sisi="3e4047",perut="7c7e84",kaki="4a4c53",ekor="24262c",ujung="101114",telinga="1a1b20")
_RBH=dict(punggung="54290f",sisi="78401a",perut="ab9b83",kaki="18100e",ekor="683616",ujung="b5aa96",telinga="17100d",kz=.20)
_BL=(.0050,.62,(0,.92,-.38))
KULIT["serigala"]=dict(jala="serigala",kasar=.86,tajam=.8,rata=.6,sasaran=.36,awal=_mantel(_SRG),bulu=_BL,iris="d89020",iris_kuat=.35)
KULIT["serigala_hitam"]=dict(KULIT["serigala"],awal=_mantel(_HTM),iris="ff9a20",iris_kuat=.8,kasar=.7)
KULIT["serigala_alfa"]=dict(KULIT["serigala"],awal=_mantel(_ALF),iris="ffc040",iris_kuat=.7)
KULIT["rubah"]=dict(KULIT["serigala"],awal=_mantel(_RBH),iris="e08a18",iris_kuat=.35)
for _k in ("serigala",):
    for _g in ("lava","batu","bayangan"): KULIT[_k+"_"+_g]=dict(KULIT[_k],gaya=_g,iris={"lava":"ffd040","batu":"ffb040","bayangan":"d070ff"}[_g],iris_kuat=1.0,rongga="ff6a18" if _g=="lava" else "2a1216")

def _ogre_awal(P,a,g,nl,f):
    fbm,sm,hx,rt=f; z=P[:,2]+.488; kulit=np.clip((a[:,1]-np.maximum(a[:,0]*.96,a[:,2]))*9+.35,0,1); c=hx("4a5a3a")*(1-fbm(P,5,2)[:,None])+hx("7a7a52")*fbm(P,5,2)[:,None]; c=c*(.35+1.7*g[:,None]); per=sm(.02,-.06,P[:,1])*sm(.50,.56,z)*sm(.70,.62,z); c=c*(1-.45*per[:,None])+hx("a09a6a")*(.4+1.4*g[:,None])*.45*per[:,None]
    lm=sm(.52,.66,fbm(P,11,7)+.32*nl[:,2]); c=c*(1-lm[:,None])+hx("2e3a16")*(.6+.9*fbm(P,80,3)[:,None])*lm[:,None]; d,_=rt(P,.035,9); bt=sm(.35,.62,d)*sm(.5,.6,fbm(P,7,11)); c=c*(1+.35*bt[:,None]); return a*(1-kulit[:,None])*.9+c*kulit[:,None]
KULIT["ogre_rawa"]=dict(jala="goblin",kasar=.45,tajam=.8,sasaran=.30,awal=_ogre_awal)
KULIT["iblis_lava"]=dict(jala="goblin",gaya="lava",tajam=.8,mata=[((.023,-.131,.392),.015,"ffc030",1.0,None,False),((-.044,-.139,.391),.013,"ffc030",1.0,None,False)])
KULIT["iblis_bayangan"]=dict(jala="goblin",gaya="bayangan",tajam=.8,mata=[((.023,-.131,.392),.015,"d060ff",1.0,None,False),((-.044,-.139,.391),.013,"d060ff",1.0,None,False)])

def _orc_awal(kulit_):
    def f_(P,a,g,nl,f):  # hilangkan goresan merah, warnai kulit saja
        fbm,sm,hx,rt=f; K_=f_.K; z=P[:,2]; gl=sm(.075,.025,K_.get('_lo',np.ones(len(P)))); det=np.clip(K_.get('_det',np.ones(len(P))),.6,1.4)[:,None]; ds=np.where((z>.03)[:,None],hx(kulit_),np.where((z>-.27)[:,None],hx('4a3020'),hx('3a2a1c'))); ds=np.where((z>.40)[:,None],hx('15110e'),ds); a=a*(1-gl[:,None])+ds*(.62+.38*det)*(.8+.4*fbm(P,16,5)[:,None])*gl[:,None]; g=a@[.3,.59,.11]; mr=np.clip((a[:,0]-a[:,1]*1.55)*6,0,1)*(1-gl); a=a*(1-mr[:,None])+g[:,None]*hx("7a6a48")*1.7*mr[:,None]; kl=sm(.10,.22,(np.maximum(a[:,0],a[:,1])-a[:,2])/(a.max(1)+.03))*sm(1.45,1.22,a[:,0]/(a[:,1]+.02)); t=hx(kulit_)*(.30+1.75*g[:,None])*(.85+.3*fbm(P,10,3)[:,None]); return a*(1-.72*kl[:,None])+t*.72*kl[:,None]
    return f_
_MO=lambda c:[((.026,-.137,.372),.0115,c,1.0)]
_O=dict(jala="orc",mata=_MO("ff3a18"),kasar=.60,tajam=.8,rata=.6,sasaran=.30)
KULIT["orc"]=dict(_O,awal=_orc_awal("6a6a40")); KULIT["orc_gua"]=dict(_O,awal=_orc_awal("6b5a44"),sasaran=.27); KULIT["orc_merah"]=dict(_O,awal=_orc_awal("7c4432")); KULIT["orc_gelap"]=dict(_O,mata=_MO("c060ff"),awal=_orc_awal("4a4058"),gaya="kutuk",urat="8a38ff")
KULIT["orc_batu"]=dict(_O,mata=_MO("ffa030"),gaya="batu",sasaran=.34); KULIT["orc_lava"]=dict(_O,mata=_MO("ffc030"),gaya="lava"); KULIT["panglima"]=dict(_O,mata=_MO("ff7a18"),gaya="batu",sasaran=.24)

def _bulu_babi(w):
    def f_(P,a,g,nl,f):
        fbm,sm,hx,rt=f; det=f_.K.get("_det",np.ones(len(P)))[:,None]; y,z=P[:,1],P[:,2]+.322; n=(fbm(P*[1,.35,1],34,4)-.5)*.07; sat=(a.max(1)-a[:,2])/(a.max(1)+.05)
        t=sm(.42,.60,z+n); r=hx(w[1])*(1-t[:,None])+hx(w[0])*t[:,None]; p=sm(.24,.17,z+n)*sm(.10,.15,z); r=r*(1-.6*p[:,None])+hx(w[2])*.6*p[:,None]; k=sm(.15,.09,z+n); r=r*(1-k[:,None])+hx(w[3])*k[:,None]; m=sm(-.395,-.43,y); r=r*(1-m[:,None])+hx("6a4a40")*m[:,None]
        r=r*(.62+.38*det)*(.9+.2*fbm(P,9,8)[:,None]); tg=((g>.33)&(y<-.29)&(z>.31)&(z<.42)&(np.abs(P[:,0])>.045)).astype(float)[:,None]; return np.clip(r*(1-tg)+hx("8a7a56")*(.92+.10*det)*tg,0,1)
    return f_
_B=dict(jala="babi",kasar=.84,tajam=.8,rata=.6,sasaran=.34,bulu=(.0055,.7,(0,.85,-.5)),iris="b0501a",iris_kuat=.5)
KULIT["babi"]=dict(_B,awal=_bulu_babi(("221a14","4a382a","6a5644","1a1411")))
KULIT["babi_taring"]=dict(_B,awal=_bulu_babi(("16130f","33302c","4c453c","100d0b")),iris="ff5a18",iris_kuat=1.0)
for _g,_i in (("lava","ffd040"),("batu","ffb040"),("bayangan","d070ff")): KULIT["babi_"+_g]=dict(KULIT["babi"],gaya=_g,iris=_i,iris_kuat=1.0)

def _bulu_beruang(w):
    def f_(P,a,g,nl,f):
        fbm,sm,hx,rt=f; det=f_.K.get("_det",np.ones(len(P)))[:,None]; y,z=P[:,1],P[:,2]; n=(fbm(P*[1,.5,.6],26,4)-.5)*.10; kp=sm(-.16,-.26,y+n)*sm(.12,.18,z); t=sm(.05,.38,z+n)*(1-kp); r=hx(w[0])*(1-t[:,None])+hx(w[1])*t[:,None]; r=r*(1-kp[:,None])+hx(w[2])*kp[:,None]; m=sm(-.335,-.37,y)*sm(.17,.20,z); r=r*(1-m[:,None])+hx(w[3])*m[:,None]
        r=r*(.60+.40*det)*(.9+.2*fbm(P,8,8)[:,None]); hd=sm(.03,.018,np.hypot(P[:,0],(z-.285)))*sm(-.425,-.44,y); r=r*(1-hd[:,None])+hx("0f0c0b")*hd[:,None]; mul=((y<-.29)&(z<.262)&(z>.21)&(g<.16)).astype(float)[:,None]; r=r*(1-mul)+hx("4a1516")*(.5+2*g[:,None])*mul; ck=((g>.50)&((z<-.24)&(y<-.2)|(z<-.44)&(y<.0))|(g>.55)&(y<-.38)&(z<.25)).astype(float)[:,None]; return np.clip(r*(1-ck)+hx("b8a884")*ck,0,1)
    return f_
_BR=dict(jala="beruang",kasar=.86,tajam=.8,rata=.6,sasaran=.34,bulu=(.0060,.65,(0,.6,-.75)),iris="a85a18",iris_kuat=.6)
KULIT["beruang"]=dict(_BR,awal=_bulu_beruang(("241a13","40301f","463626","584a39")))
for _g,_i in (("lava","ffd040"),("batu","ffb040"),("bayangan","d070ff")): KULIT["beruang_"+_g]=dict(KULIT["beruang"],gaya=_g,redup=.75 if _g=="batu" else 1,iris=_i,iris_kuat=1.0)

def _klw_awal(P,a,g,nl,f):
    fbm,sm,hx,rt=f; st=(a.max(1)-a.min(1))/(a.max(1)+.05); k=sm(.13,.17,np.abs(P[:,0]))*np.maximum(sm(.30,.42,g)*sm(.45,.25,st),sm(.55,.65,g)); gg=np.clip(g,0,.32)[:,None]; return a*(1-k[:,None])+hx("5a4030")*(.5+1.5*gg)*(.8+.4*fbm(P,20,3)[:,None])*k[:,None]
_KL=dict(awal=_klw_awal,jala="kelelawar",kasar=.7,tajam=1.0,rata=.65,sasaran=.27,kontras=1.12,iris="ff4a18",iris_kuat=1.0)
KULIT["kelelawar"]=dict(_KL); KULIT["kelelawar_gua"]=dict(_KL,tinta=("55525c",.6),sasaran=.24,iris="ffb020"); KULIT["kelelawar_istana"]=dict(_KL,gaya="kutuk",urat="8a38ff",iris="d060ff")

KULIT["tikus"]=dict(jala="tikus",kasar=.82,tajam=1.0,rata=.55,sasaran=.24,jenuh=.85,kontras=1.12,lidah="5e443e",iris="8a1408",iris_kuat=.7,bulu=(.0055,.45,(0,.8,-.6)))

KULIT["kancil"]=dict(jala="kancil",kasar=.8,tajam=1.0,rata=.5,sasaran=.29,jenuh=.9,kontras=1.1,bulu=(.0045,.35,(0,.9,-.4)))

KULIT["ayam"]=dict(jala="ayam",kasar=.75,tajam=1.0,rata=.35,sasaran=.33,kontras=1.08)
