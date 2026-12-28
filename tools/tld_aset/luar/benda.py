"""Benda dunia luar: pagar, gapura, tenda, jembatan, batu, tunggul, dst. Pakai: python3 benda.py <keluar> <mentah model> [nama ...]"""
import sys, json, os, math
import numpy as np
from bentuk import *
import bangunan as BG
from bangunan import B, KG, KT, COK, TUA, perisai, tenda_kain
OUT, RAW = sys.argv[1:3]; PILIH = sys.argv[3:]; os.makedirs(OUT, exist_ok=True); BG.OUT = OUT; BG.INFO.clear()
D = {}
def daftar(f): D[f.__name__] = f; return f
def runcing(b, p, h, r, seg=6, rona=(1.2, 1.05, .9), miring=(0, 0)):
    p = np.asarray(p, float); m = V(miring[0], 0, miring[1]); b.pipa([p - V(0, .15, 0), p + V(0, h - .28, 0) + m, p + V(0, h, 0) + m], [r * 1.05, r * .95, .012], seg, "kulit_ek", rona=rona, a=[.6, .05, 0])
def palisade(b, n=4, h=2.1):
    for i in range(n): b.rg.random(); runcing(b, ((i + .5) / n - .5, 0, b.rg.uniform(-.03, .03)), h * b.rg.uniform(.93, 1.05), 1 / n * .53, 6, np.array((1.2, 1.05, .9)) * b.rg.uniform(.8, 1.1), b.rg.uniform(-.02, .02, 2))
    for y in (.65, 1.45): b.balok((-.5, y, .15), (.5, y, .15), .08, rona=TUA); b.balok((-.5, y, -.15), (.5, y, -.15), .07, rona=TUA)
@daftar
def palisade_a(b): palisade(b)
@daftar
def palisade_b(b): palisade(b, 4, 2.0)
@daftar
def palisade_sudut(b):
    for x, z in ((0, 0), (.24, .05), (-.05, .25), (-.24, 0), (0, -.24)): runcing(b, (x, 0, z), (2.35 if x == z else 2.05) * b.rg.uniform(.95, 1.04), .135, 6, np.array((1.15, 1.0, .88)) * b.rg.uniform(.85, 1.1))
@daftar
def pagar_x(b):      # satu petak pagar: tiang di kiri, dua palang
    for y in (.30, .56): b.pipa([(-.52, y + b.rg.uniform(-.02, .02), .04), (0, y - .015, .045), (.52, y + b.rg.uniform(-.02, .02), .04)], .032, 6, "kulit_ek", rona=(1.35, 1.2, 1.05))
@daftar
def pagar_tiang(b): b.pipa([(0, -.2, 0), (0, .5, 0), (.012, .74, 0)], [.062, .055, .045], 7, "kulit_ek", rona=(1.2, 1.05, .92), a=[.6, .1, .1], tutup=True)
@daftar
def jembatan(b):     # memanjang z, satu petak
    for i in range(6): b.kotak((.98 + b.rg.uniform(-.05, .05), .055, .155), (b.rg.uniform(-.015, .015), .035 + b.rg.uniform(-.006, .006), (i + .5) / 6 - .5), KT, ry(b.rg.uniform(-.03, .03)), np.array((1, .9, .78)) * b.rg.uniform(.75, 1.1), .12, bagi=0, serat=0)
    for x in (-.36, .36): b.pipa([(x, -.05, -.52), (x, -.05, .52)], .07, 7, "kulit_ek", rona=(.9, .8, .7))
@daftar
def jembatan_pegangan(b):    # sisi x=0 sepanjang z
    for z in (-.48, .48): b.pipa([(0, -.3, z), (0, .5, z)], [.05, .042], 7, "kulit_ek", rona=(1.2, 1.05, .9), tutup=True)
    b.pipa([(0, .46, -.55), (0, .435, 0), (0, .46, .55)], .03, 6, "kulit_ek", rona=(1.35, 1.2, 1.05)); b.pipa([(0, .24, -.5), (0, .19, 0), (0, .24, .5)], .016, 5, "kain", rona=(.55, .45, .32))
@daftar
def menara_lampu(b):  # petak W: menara lampu alun-alun; pangkal batu bersegi delapan 1 petak
    b.tabung(1.02, .98, .14, (0, .02, 0), 16, "kobel", rona=(.95, .92, .9)); b.tabung(.72, .66, .16, (0, .16, 0), 8, "batu_balok", rona=(.95, .92, .88)); b.tabung(.52, .46, .75, (0, .58, 0), 8, "batu_dinding", rona=(1.05, 1, .95), a=.3); b.tabung(.54, .54, .08, (0, .98, 0), 8, "batu_balok", rona=(.9, .88, .85))
    for k in range(4):
        a = k * math.pi/2 + math.pi/4; p, q = ry(a) @ V(.34, 1.0, 0), ry(a) @ V(.24, 3.3, 0); b.balok(p, q, .10, rona=TUA)
        for y0, y1 in ((1.05, 2.1), (2.1, 3.15)): f = lambda y, a: ry(a) @ V(np.interp(y, [1.0, 3.3], [.34, .24]), y, 0); b.balok(f(y0, a), f(y1, a + math.pi/2), .05, rona=TUA); b.balok(f(y1, a), f(y0, a + math.pi/2), .05, rona=TUA); b.balok(f(y1, a), f(y1, a + math.pi/2), .06, rona=TUA)
    b.kotak((.80, .07, .80), (0, 3.32, 0), KG, None, COK, bagi=0)
    for a in range(4): b.balok(ry(a * 1.5708) @ V(.33, 3.34, .33), ry(a * 1.5708) @ V(.33, 4.06, .33), .055, rona=TUA); b.balok(ry(a * 1.5708) @ V(.33, 3.5, .33), ry(a * 1.5708) @ V(-.33, 3.5, .33), .035, rona=TUA)
    b.tabung(.17, .20, .42, (0, 3.62, 0), 8, "polos", rona=(1.0, .72, .42), nyala=1); b.tabung(.22, .22, .04, (0, 3.40, 0), 8, "besi", rona=(.55, .55, .58)); b.tabung(.23, .10, .10, (0, 3.88, 0), 8, "besi", rona=(.55, .55, .58)); [b.balok(ry(k * 1.0472) @ V(.205, 3.4, 0), ry(k * 1.0472) @ V(.205, 3.86, 0), .02, lapis="besi", rona=(.5, .5, .52)) for k in range(6)]
    b.tabung(.68, .02, .62, (0, 4.38, 0), 4, "sirap", ry(math.pi/4), rona=(.85, .74, .66)); b.tabung(.02, .012, .3, (0, 4.8, 0), 6, "besi", rona=(1.3, 1.05, .5)); b.kotak((.3, .02, .1), (.1, 4.86, 0), "besi", None, (1.3, 1.05, .5), bagi=0)
    for a in range(4): q = ry(a * 1.5708); b.kotak((.62, .06, .24), q @ V(0, .34, .84), KT, q, COK, bagi=0, serat=0); b.kotak((.07, .3, .2), q @ V(-.24, .17, .84), "batu_balok", q, (.9, .88, .85), bagi=0); b.kotak((.07, .3, .2), q @ V(.24, .17, .84), "batu_balok", q, (.9, .88, .85), bagi=0)
def gapura(b, gap, hutan=False):    # muka +z; menara di kiri-kanan selebar 2 petak, celah `gap`
    st = "batu_lumut" if hutan else "batu_dinding"; rs = (.66, .68, .66) if hutan else (1.05, 1.02, .97); lm = .7 if hutan else .2; H = 3.5; G = gap / 2
    for sx in (-1, 1):
        cx = sx * (G + .98); b.kotak((2.06, .8, 1.16), (cx, .12, 0), "batu_balok", None, (.92, .9, .88), .5, bagi=.5, bev=.04); b.kotak((1.92, H, 1.0), (cx, H/2, 0), st, None, rs, lm, bagi=.5, bev=.03); b.kotak((2.06, .14, 1.14), (cx, H - .05, 0), "batu_balok", None, (.9, .88, .85), .4, bagi=.6, bev=.02)
        for i in range(5):
            for sz in (-1, 1):
                if hutan and b.rg.random() < .35: continue
                b.kotak((.24, .3, .16), (cx + (i / 4 - .5) * 1.75, H + .16, sz * .46), st, None, rs, lm, bagi=0, bev=.015)
        if not hutan: b.pelana(1.5, .84, H + .55, .75, "genteng", c=(cx, 0), rona=(.85, .72, .68), juntai=.2, sorong=.18, lekuk=.02); [b.balok((cx + q * .66, H, r * .34), (cx + q * .66, H + .58, r * .34), .09, rona=TUA) for q in (-1, 1) for r in (-1, 1)]
        for y in (1.4, 2.5): b.kotak((.13, .5, .02), (cx, y, .5), "polos", None, (.05, .05, .06), bagi=0); b.kotak((.13, .5, .02), (cx, y, -.5), "polos", None, (.05, .05, .06), bagi=0)
        for z in (-1, 1):
            if not hutan: b.kain((cx - .24, 3.1, z * .52) if z > 0 else (cx + .24, 3.1, z * .52), (cx + .24, 3.1, z * .52) if z > 0 else (cx - .24, 3.1, z * .52), 1.25, (.46, .09, .08)); b.balok((cx - .28, 3.12, z * .56), (cx + .28, 3.12, z * .56), .03, lapis="besi")
        if not hutan:   # daun gerbang terbuka
            b.kotak((.09, 2.2, .95), (sx * (G - .06), 1.12, -.62), KT, None, (.85, .72, .6), bagi=.5, serat=1); [b.kotak((.11, .09, .95), (sx * (G - .06), y, -.62), "besi", None, (.5, .5, .55), bagi=0) for y in (.4, 1.15, 1.9)]
        # batu lengkung penyangga
        b.kotak((.3, .34, .92), (sx * (G - .1), 2.32, 0), "batu_balok", putar((0, 0, 1), sx * .7), (.95, .92, .9), lm, bagi=0, bev=.02)
    n = int(gap / .3)
    for i in range(n): x = ((i + .5) / n - .5) * gap; y = 2.55 + .24 * (1 - (2 * x / gap) ** 2); b.kotak((gap / n + .015, .34, .98), (x, y, 0), "batu_balok", putar((0, 0, 1), -x / gap * .55), np.array(rs) * b.rg.uniform(.85, 1.05), lm, bagi=0, bev=.02)
    b.kotak((gap + .1, .62, .84), (0, 3.14, 0), st, None, rs, lm, bagi=.5); b.kotak((gap + .1, .1, 1.04), (0, H - .02, 0), "batu_balok", None, (.9, .88, .85), .4, bagi=.6)
    for i in range(int(gap * 2)): x = ((i + .5) / int(gap * 2) - .5) * gap; [b.kotak((.24, .28, .16), (x, H + .15, sz * .42), st, None, rs, lm, bagi=0, bev=.015) for sz in (-1, 1) if not (hutan and b.rg.random() < .4)]
    if hutan:
        for sx in (-1, 1): [tengkorak(b, (sx * (G + .4 + .5 * i), 1.75 + .1 * i, .56), .13) for i in range(2)]; runcing(b, (sx * (G + .1), 0, .75), 2.3, .07, 6, (1, .85, .7), (sx * .2, .15)); tengkorak(b, (sx * (G + .30), 2.3, .9), .12)
        b.balok((-G, 2.45, .5), (G, 2.45, .5), .10, rona=TUA)
def tengkorak(b, p, r=.12, a=0., rona=(.98, .90, .72)):
    p = np.asarray(p, float); R = ry(a); rona = np.array(rona) * .8; b.bola(r, p, "polos", 7, 5, (.86, 1, 1.05), rona=rona); b.kotak((r * 1.0, r * .7, r * .8), p + R @ V(0, -r * .85, r * .5), "polos", R, rona * .9, bagi=0, bev=.01)
    for sx in (-1, 1): b.bola(r * .27, p + R @ V(sx * r * .38, -r * .12, r * .84), "polos", 5, 3, rona=(.04, .03, .03))
    b.bola(r * .13, p + R @ V(0, -r * .5, r * .95), "polos", 5, 3, rona=(.05, .04, .04)); b.kotak((r * .7, r * .12, r * .1), p + R @ V(0, -r * 1.02, r * .92), "polos", R, (.12, .1, .08), bagi=0)
def tulang(b, a, c, r=.03): b.pipa([a, (np.asarray(a, float) + c) / 2, c], [r * 1.3, r * .8, r * 1.3], 6, "polos", rona=(.78, .70, .55), tutup=True); [b.bola(r * 1.7, q, "polos", 6, 4, rona=(.8, .72, .57)) for q in (a, c)]
@daftar
def gapura_desa(b): gapura(b, 3)
@daftar
def gapura_hutan(b): gapura(b, 2, True)
@daftar
def pos_jaga(b):     # 2x2, muka +z
    b.kotak((1.98, .36, 1.98), (0, 0, 0), "batu_dinding", None, (1, .98, .95), .3, bagi=.5, bev=.03); b.kotak((1.9, .06, 1.9), (0, .20, 0), KT, None, COK, bagi=.6, serat=0); b.dinding(1.8, .09, .2, 2.0, KT, c=(0, -.86), rona=(.85, .74, .62)); [b.dinding(.08, .8, .2, 1.05, KT, c=(sx * .88, -.5), rona=(.85, .74, .62)) for sx in (-1, 1)]
    for x in (-.88, .88):
        for z in (-.88, .88): b.balok((x, .15, z), (x, 2.08, z), .12, rona=TUA)
        b.balok((x, 2.04, -.95), (x, 2.04, .95), .1, rona=TUA); b.balok((x, 1.62, .88), (x * .55, 2.0, .88), .07, rona=TUA)
    for z in (-.88, .88): b.balok((-.95, 2.08, z), (.95, 2.08, z), .11, rona=TUA)
    b.pelana(1.9, 1.9, 2.12, 1.05, "sirap", muka=KT, rm=(.8, .7, .58), rona=(.80, .70, .62), juntai=.24, sorong=.24, lekuk=.05); b.kotak((1.2, .07, .3), (0, .58, -.66), KT, None, COK, bagi=0, serat=0); [b.kotak((.07, .36, .26), (x, .4, -.66), KG, None, COK, bagi=0) for x in (-.5, .5)]
    b.lentera((.0, 2.0, .84), (0, 0, 1), .05); b.kotak((1.15, .27, .05), (0, 1.84, .96), KT, None, (.95, .8, .62), bagi=0, serat=0); perisai(b, (-.5, 1.3, -.79), .17, (.5, .12, .1)); [b.balok((.35 + i * .13, .2, -.74), (.35 + i * .13, 1.5, -.8), .026) for i in range(3)]; [b.tabung(.03, 0, .15, (.35 + i * .13, 1.57, -.805), 5, "besi", rona=(1.1, 1.1, 1.15)) for i in range(3)]; b.tong((.62, .22, -.55), .14, .36)
@daftar
def kandang_ayam(b): # 3x2, muka +z, di atas kaki
    w, d = 2.4, 1.35
    for sx in (-1, 0, 1):
        for sz in (-1, 1): b.balok((sx * (w/2 - .08), -.1, sz * (d/2 - .08)), (sx * (w/2 - .08), .4, sz * (d/2 - .08)), .09)
    b.dinding(w, d, .36, 1.12, KT, rona=(.95, .80, .64)); b.kotak((w + .04, .07, d + .04), (0, .36, 0), KG, None, COK, bagi=.6); b.rangka(w, d, .36, 1.14, n=(3, 2), silang=False, t=.07); b.pelana(w, d, 1.12, .7, "jerami", tebal=.15, juntai=.2, sorong=.18, muka=KT, rm=(.95, .8, .64), papan=False, lekuk=.05)
    b.kotak((.36, .44, .02), (0, .62, d/2 + .01), "polos", None, (.05, .04, .035), bagi=0); [b.balok((x, .38, d/2 + .03), (x, .88, d/2 + .03), .045) for x in (-.21, .21)]; b.balok((-.25, .88, d/2 + .03), (.25, .88, d/2 + .03), .05); R = putar((1, 0, 0), .62); b.kotak((.3, .03, .62), (0, .20, d/2 + .27), KT, R, COK, bagi=0, serat=2); [b.kotak((.3, .02, .03), V(0, .22, d/2 + .27) + R @ V(0, 0, -.22 + i * .11), KG, R, COK, bagi=0) for i in range(5)]
    for x in (-.82, .82): b.jendela((x, .76, d/2 + .01), (0, 0, 1), .28, .26, False)
    for i in range(3): b.kotak((.26, .16, .24), (.75 + i * .16, .07, d/2 + .22 + (i % 2) * .1), "jerami", ry(i), (1.1, 1, .78), bagi=0, bev=.03)
def tenda(b, r):     # 2x2, muka +z: tenda kanvas berpilar dengan tepi lekuk
    h, w, d = 1.72, .98, .96; r = np.array(r); n = 14
    for sx in (-1, 1):
        P = np.zeros((7, n + 1, 3)); U = np.zeros((7, n + 1, 2)); 
        for i in range(7):
            t = i / 6
            for j in range(n + 1): u = j / n; sag = .085 * math.sin(math.pi * t) * (1 + .7 * math.sin(u * 13 + t * 3)) + .018 * math.sin(u * 31 + sx) * t; P[i, j] = (sx * (t * w - sag * .7), h * (1 - t) - sag - .07 * math.sin(math.pi * u) * (1 - t) + .0, (u - .5) * 2 * d); U[i, j] = (u * 2.2, t * 2.2)
        ug = np.linspace(0, 1, n + 1)[None, :]; tg = np.linspace(0, 1, 7)[:, None]; C = np.ones((7, n + 1, 3)) * r * (np.linspace(1.12, .66, 7)[:, None] * (1 + .30 * np.sin(ug * 13 + tg * 3 + 1.3) * np.sin(math.pi * tg + .3) + .13 * np.sin(ug * 31)))[..., None] * (1 + b.rg.normal(size=(7, n + 1)) * .07)[..., None]; C[-1] *= .7; b.kisi(P, U, "kain", C, balik=sx > 0); b.kisi(P * (.985, 1, 1) - (0, .012, 0), U, "kain", C * .45, balik=sx < 0)
    b.segi3((w, 0, -d), (-w, 0, -d), (0, h - .03, -d), "kain", r * .85)
    for sx in (-1, 1):   # tambalan & jahitan bubungan
        for u, t in ((-.45, .45), (.35, .62)): c0 = V(sx * t * w + sx * .03, h * (1 - t) - .075, u); dd = sat(V(sx * w, -h, 0)); b.empat(*([c0 + dd * .13 + V(0, 0, .12 * sx), c0 + dd * .13 - V(0, 0, .12 * sx), c0 - dd * .12 - V(0, 0, .12 * sx), c0 - dd * .12 + V(0, 0, .12 * sx)]), "kain", None, r * .72)
    for sx in (-1, 1): # daun pintu tersibak
        a, c, e = V(sx * w, 0, d), V(sx * .30, 0, d + .03), V(0, h - .05, d); m = V(sx * .20, .75, d + .05)
        q = (a, m, e) if sx < 0 else (m, a, e); b.segi3(*q, "kain", r * .92); q = (a, c, m) if sx < 0 else (c, a, m); b.segi3(*q, "kain", r * .85)
    b.segi3((-.5, 0, d * .5), (.5, 0, d * .5), (0, 1.2, d * .5), "polos", (.05, .04, .035)); b.pipa([(0, h - .02, -d - .22), (0, h - .07, 0), (0, h - .02, d + .22)], .035, 6, "kulit_ek", rona=(1.2, 1.05, .9), tutup=True)
    for z in (-d - .05, d + .06): b.pipa([(0, 0, z), (0, h + .12, z)], .035, 6, "kulit_ek", rona=(1.2, 1.05, .9), tutup=True)
    for sx in (-1, 1):
        for z in (-.7, 0, .7): b.pipa([(sx * w, .10, z * d), (sx * (w + .22), 0, z * 1.05)], .008, 4, "kain", rona=(.7, .6, .45)); b.pipa([(sx * (w + .20), .08, z * 1.05), (sx * (w + .24), -.05, z * 1.05)], .02, 5, KG, rona=COK)
    b.kotak((.5, .1, .8), (.45, .05, .2), "kulit_hewan", None, (.9, .8, .7), bagi=0, bev=.03); b.peti((-.62, 0, d + .22), (.34, .26, .26), .3)
@daftar
def tenda_merah(b): tenda(b, (.36, .17, .12))
@daftar
def tenda_hijau(b): tenda(b, (.25, .28, .17))
@daftar
def tenda_kuning(b): tenda(b, (.46, .38, .24))
@daftar
def api_unggun(b):
    b.tabung(.44, .40, .05, (0, .0, 0), 12, "basal", rona=(.55, .5, .5))
    for i in range(10): a = i / 10 * 6.283 + b.rg.uniform(-.1, .1); b.bola(.115 * b.rg.uniform(.8, 1.2), (math.cos(a) * .43, .05, math.sin(a) * .43), "batu_balok", 7, 5, (1.1, .75, .95), .1, i, rona=np.array((.8, .76, .72)) * b.rg.uniform(.6, 1))
    for i in range(6): a = i * 1.047; b.pipa([V(math.cos(a) * .32, .05, math.sin(a) * .32), V(math.cos(a + .3) * .04, .36, math.sin(a + .3) * .04)], [.05, .035], 7, "kulit_ek", rona=[(.9, .75, .6), (.3, .22, .18)], tutup=True)
    b.bola(.15, (0, .06, 0), "polos", 8, 5, (1.4, .5, 1.4), .15, 3, rona=(1.0, .35, .08), nyala=2)
    for sx in (-1, 1): b.balok((sx * .62, 0, 0), (sx * .60, .92, 0), .035); b.pipa([(sx * .60, .9, 0), (sx * .66, 1.0, 0)], .016, 5, KG, rona=COK)
    b.balok((-.68, .92, 0), (.68, .92, 0), .03); b.pipa([(0, .92, 0), (0, .74, 0)], .008, 4, "besi"); b.pipa([(0, .74, 0), (0, .70, 0), (0, .56, 0), (0, .48, 0)], [.13, .15, .15, .07], 10, "besi", rona=(.42, .42, .45), tutup=True)
@daftar
def dummy(b):
    b.balok((0, -.2, 0), (0, 1.36, 0), .09); b.balok((-.44, 1.02, 0), (.44, 1.02, 0), .065); [b.balok((sx * .32, 0, z), (0, .34, 0), .055) for sx in (-1, 1) for z in (-.2, .2)]
    b.pipa([(0, .52, 0), (0, .62, 0), (0, .82, 0), (0, 1.06, 0), (0, 1.14, 0)], [.10, .17, .19, .17, .06], 10, "jerami", rona=(1.05, .95, .78)); [b.pipa([(0, y - .02, 0), (0, y + .02, 0)], r + .012, 10, "kulit_hewan", rona=(.8, .7, .6)) for y, r in ((.66, .175), (.98, .178))]; b.bola(.125, (0, 1.28, 0), "kain", 9, 7, (1, 1.1, 1), .04, 2, rona=(.62, .5, .33)); b.pipa([(0, 1.15, 0), (0, 1.19, 0)], .085, 9, "kulit_hewan"); [b.pipa([(sx * .30, 1.02, 0), (sx * .46, 1.02, 0)], [.06, .05], 8, "jerami", rona=(1, .9, .7), tutup=True) for sx in (-1, 1)]; perisai(b, (.36, .84, .12), .16, (.45, .14, .11)); b.balok((-.44, 1.02, .02), (-.44, 1.62, .1), .03, rona=(1.1, 1, .9))
@daftar
def panji(b):
    b.pipa([(0, -.2, 0), (0, 1.6, 0), (0, 3.2, 0)], [.05, .042, .03], 7, "kulit_ek", rona=(1.2, 1.05, .9)); b.bola(.05, (0, 3.24, 0), "besi", 7, 5, rona=(1.4, 1.1, .5)); b.balok((0, 3.02, -.06), (0, 3.02, .80), .035); b.kain((.0, 3.0, .74), (.0, 3.0, .06), 1.15, (.46, .09, .08)); [b.bola(.16 * b.rg.uniform(.8, 1.1), (math.cos(i) * .16, .04, math.sin(i) * .16), "batu_balok", 7, 5, (1, .7, 1), .1, i, rona=(.75, .72, .7)) for i in range(6)]
    b.kotak((.05, .66, 1.24), (.07, 1.42, 0), KT, None, (.95, .82, .66), bagi=0, serat=2); [b.balok((.085, 1.42 + s * .34, -.64), (.085, 1.42 + s * .34, .64), .05, rona=TUA) for s in (-1, 1)]; [b.balok((.085, 1.08, s * .62), (.085, 1.76, s * .62), .05, rona=TUA) for s in (-1, 1)]
def lapak(b, r):     # 1 x .5, muka +z
    r = np.array(r); b.kotak((1.06, .05, .46), (0, .46, .02), KT, None, COK, bagi=0, serat=0); b.kotak((1.0, .32, .03), (0, .29, .22), KT, None, (.85, .72, .6), bagi=0, serat=1)
    for x in (-.5, .5): b.balok((x, 0, .22), (x, .46, .22), .05); b.balok((x, 0, -.2), (x, 1.42, -.2), .05); b.balok((x, .46, .22), (x, 1.12, .30), .04)
    tenda_kain(b, -.62, .62, 1.44, -.26, .42, r, (.66, .60, .48), .26, 6); g = b.rg; jn = [((.62, .12, .08), .045), ((.70, .42, .10), .05), ((.25, .42, .12), .055), ((.55, .45, .25), .06)]
    for k in range(4):
        x = -.39 + k * .26; b.kotak((.23, .09, .32), (x, .53, .04), KT, putar((1, 0, 0), .16), COK, bagi=0, serat=0); c, q = jn[k]
        for i in range(3):
            for j in range(3): b.bola(q * g.uniform(.85, 1.1), (x - .065 + i * .065, .60 - j * .012, -.05 + j * .09), "polos", 6, 4, rona=np.array(c) * g.uniform(.75, 1.1))
    b.karung((-.42, 0, -.02), .13); b.peti((.3, 0, .0), (.3, .24, .26))
@daftar
def lapak_merah(b): lapak(b, (.46, .12, .10))
@daftar
def lapak_biru(b): lapak(b, (.14, .24, .42))
@daftar
def lapak_kuning(b): lapak(b, (.58, .42, .14))
@daftar
def tong(b): b.tong((0, 0, 0), .19, .5)
@daftar
def karung(b): b.karung((0, 0, 0), .2); b.karung((.27, 0, .1), .17); b.karung((.12, .22, .05), .16)
@daftar
def peti(b): b.peti((0, 0, 0), (.5, .4, .4)); b.peti((.06, .4, .0), (.32, .26, .28), .4)
@daftar
def gerobak(b):
    R = putar((1, 0, 0), -.10); b.kotak((.62, .05, 1.0), (0, .46, 0), KT, R, COK, bagi=0, serat=2); [b.kotak((.04, .24, 1.0), (sx * .31, .58, 0), KT, R, COK, bagi=0, serat=2) for sx in (-1, 1)]; [b.kotak((.62, .24, .04), V(0, .58, 0) + R @ V(0, 0, z), KT, R, COK, bagi=0, serat=0) for z in (-.48, .48)]; [b.balok((sx * .26, .44, .4), (sx * .24, .60, 1.05), .045) for sx in (-1, 1)]
    for sx in (-1, 1):
        c = V(sx * .40, .34, -.1); b.pipa([c + V(0, math.cos(t) * .31, math.sin(t) * .31) for t in np.linspace(0, 6.2832, 15)], .032, 5, KG, rona=COK); b.tabung(.05, .05, .1, c, 7, KG, putar((0, 0, 1), 1.5708), rona=TUA); [b.balok(c, c + V(0, math.cos(k * 1.047) * .3, math.sin(k * 1.047) * .3), .028) for k in range(6)]
    b.balok((-.42, .34, -.1), (.42, .34, -.1), .045); [b.karung(V(x, .5, z), .15) for x, z in ((-.13, -.2), (.14, -.18), (0, .1))]
@daftar
def jerami_gulung(b): b.tabung(.42, .42, .62, (0, .40, 0), 14, "jerami", putar((0, 0, 1), 1.5708), rona=(1.15, 1.05, .82)); b.kotak((.7, .3, .4), (.8, .14, .2), "jerami", ry(.4), (1.1, 1, .78), bagi=0, bev=.04)
@daftar
def papan_nama(b):   # tiang + papan kosong (tulisan Label3D), muka +z
    b.balok((-.62, -.15, 0), (-.62, 1.42, 0), .085); b.balok((.62, -.15, 0), (.62, 1.42, 0), .085); b.kotak((1.2, .62, .055), (0, 1.02, 0), KT, None, (.98, .84, .68), bagi=0, serat=0); [b.balok((-.70, y, .02), (.70, y, .02), .06, rona=TUA) for y in (.70, 1.36)]; b.kotak((1.5, .04, .22), (0, 1.47, 0), "sirap", None, (.8, .7, .62), .3, bagi=0); [b.bola(.09, (x, .02, .03), "batu_balok", 7, 4, (1.2, .7, 1.1), .1, 5, rona=(.8, .77, .74)) for x in (-.62, -.52, .6, .72)]
@daftar
def reruntuhan_a(b): _reruntuh(b, 1.15)
@daftar
def reruntuhan_b(b): _reruntuh(b, .7)
@daftar
def reruntuhan_c(b): _reruntuh(b, 1.6)
def _reruntuh(b, h):
    for r in range(int(h / .23)):
        n = 3 if r % 2 else 2; y = .10 + r * .23
        for i in range(n):
            if y > h * .5 and b.rg.random() < .4 * y / h: continue
            b.kotak((.99 / n, .228, .86 - .04 * r * b.rg.random()), ((i + .5) / n - .5 + b.rg.uniform(-.015, .015), y, b.rg.uniform(-.03, .03)), "batu_balok", ry(b.rg.uniform(-.05, .05)), np.array((1, .99, .94)) * b.rg.uniform(.78, 1.08), .65, bagi=0, bev=.03)
    for i in range(3): b.kotak((.24, .18, .2), (b.rg.uniform(-.4, .4), .06, b.rg.choice([-1, 1]) * .52), "batu_balok", putar(b.rg.normal(size=3), 1.1), (.95, .93, .88), .7, bagi=0, bev=.03)
@daftar
def tembok_hutan(b):
    b.kotak((1.02, 1.5, .8), (0, .72, 0), "batu_lumut", None, (.66, .68, .66), .8, bagi=.4, bev=.05); b.kotak((1.04, .16, .94), (0, 1.5, 0), "batu_balok", None, (.85, .85, .8), .9, bagi=0, bev=.03); b.kotak((.4, .34, .7), (-.2, 1.72, 0), "batu_lumut", None, (.66, .68, .66), .8, bagi=0, bev=.03); b.kotak((.3, .22, .26), (.25, .06, .55), "batu_balok", ry(.5), (.85, .85, .8), .8, bagi=0, bev=.03)
@daftar
def singgasana_goblin(b):
    b.tabung(.62, .55, .16, (0, .05, 0), 9, "tebing", rona=(.9, .88, .84), a=.5); b.kotak((.66, .34, .56), (0, .28, -.05), KG, None, COK, bagi=0, serat=0); b.kotak((.72, .08, .6), (0, .47, -.05), "kulit_hewan", None, (.75, .62, .52), bagi=0, bev=.03)
    for i in range(5): x = (i - 2) * .15; runcing(b, (x, .3, -.34), 1.25 - abs(i - 2) * .16, .075, 7, (1, .85, .7), (x * .3, -.08))
    b.kotak((.7, .5, .05), (0, .82, -.25), "kulit_hewan", putar((1, 0, 0), -.08), (.62, .3, .22), bagi=0, bev=.02); [b.balok((sx * .37, .30, -.3), (sx * .37, .74, .22), .08) for sx in (-1, 1)]; [tengkorak(b, (sx * .37, .84, .24), .10) for sx in (-1, 1)]; tengkorak(b, (0, 1.36, -.22), .16)
    for sx in (-1, 1): b.pipa([(sx * .1, 1.46, -.24), (sx * .32, 1.62, -.24), (sx * .42, 1.86, -.20)], [.05, .035, .008], 7, "polos", rona=(.62, .55, .42)); tulang(b, V(sx * .55, .12, .3), V(sx * .3, .16, .5))
@daftar
def takhta_basal(b): # petak Z gunung: singgasana Naga Lava/orc
    b.tabung(.85, .7, .22, (0, .06, 0), 9, "basal", rona=(1, .9, .88)); b.kotak((.8, .42, .7), (0, .36, 0), "basal", None, (1.1, 1, .98), bagi=0, bev=.05); b.kotak((.86, 1.25, .22), (0, 1.0, -.36), "basal", putar((1, 0, 0), -.06), (1.1, 1, .98), bagi=.5, bev=.05)
    for sx in (-1, 1): b.kotak((.16, .36, .66), (sx * .4, .72, .0), "basal", None, (1, .9, .88), bagi=0, bev=.04); b.pipa([(sx * .36, 1.5, -.4), (sx * .56, 1.9, -.42), (sx * .50, 2.3, -.34)], [.11, .07, .01], 7, "basal", rona=(1.1, 1, .98)); tengkorak(b, (sx * .4, .98, .28), .12); b.bola(.05, (sx * .22, 1.3, -.22), "polos", 7, 5, rona=(1.0, .32, .06), nyala=2)
    tengkorak(b, (0, 1.72, -.3), .2); b.kotak((.05, .8, .02), (0, .95, -.235), "polos", None, (1.0, .32, .06), 0, 2, bagi=0)
@daftar
def tumpukan_tengkorak(b):
    for i in range(6): a = i * 1.1; r = .30 if i < 5 else .08; tengkorak(b, (math.cos(a) * r, .09 + (.13 if i >= 5 else 0), math.sin(a) * r), .115 * b.rg.uniform(.85, 1.1), b.rg.uniform(0, 6))
    for i in range(2): a = b.rg.uniform(0, 6.3); c = V(math.cos(a) * .34, .04, math.sin(a) * .34); tulang(b, c, c + ry(b.rg.uniform(0, 6)) @ V(.24, .02, 0), .018)
@daftar
def palang(b):       # kunci gerbang lebar 2: palang kayu berpaku & rantai, muka -z dan +z sama
    for sx in (-1, 0, 1): runcing(b, (sx * .92, 0, 0), 2.35, .11, 8, (1.05, .9, .76))
    for i in range(7): x = -.75 + i * .25; runcing(b, (x, 0, .02), 2.0 + .12 * (i % 2), .10, 7, np.array((1.15, 1, .86)) * b.rg.uniform(.8, 1.05))
    for y in (.5, 1.55): b.balok((-1.0, y, -.14), (1.0, y, -.14), .14, rona=TUA); b.balok((-1.0, y, .14), (1.0, y, .14), .14, rona=TUA)
    b.balok((-.9, .5, -.2), (.9, 1.55, -.2), .1, rona=TUA)
    for sg in (-1, 1):
        for i in range(15): t = i / 14; b.pipa([(-.9 + 1.8 * t - .05, 1.2 - .3 * math.sin(math.pi * t), sg * .25), (-.9 + 1.8 * t + .05, 1.2 - .3 * math.sin(math.pi * t), sg * .25)], .028 if i % 2 else .02, 6, "besi", rona=(.7, .7, .74), tutup=True)
        b.kotak((.26, .3, .09), (0, .84, sg * .27), "besi", None, (.85, .75, .5), bagi=0, bev=.02); b.kotak((.05, .1, .012), (0, .82, sg * .32), "polos", None, (.03, .03, .03), bagi=0)
@daftar
def obor(b): b.pipa([(0, -.2, 0), (0, 1.0, 0)], [.045, .035], 6, "kulit_ek", rona=(1, .85, .7)); b.tabung(.05, .09, .16, (0, 1.06, 0), 8, "besi", rona=(.5, .5, .52)); b.bola(.075, (0, 1.15, 0), "polos", 7, 4, (1, .6, 1), rona=(1, .4, .1), nyala=2)
@daftar
def baling(b):       # baling kincir: pusat 0, bidang xy, muka +z
    b.tabung(.09, .09, .2, (0, 0, 0), 9, KG, putar((1, 0, 0), 1.5708), rona=TUA)
    for k in range(4):
        R = putar((0, 0, 1), k * math.pi/2 + .3); f = lambda x, y, z=0: R @ V(x, y, z); b.balok(f(0, 0, .05), f(0, 1.95, .05), .055); [b.balok(f(-.04, y, .07), f(.36, y, .03), .022) for y in np.arange(.5, 1.95, .24)]; b.balok(f(.36, .5, .03), f(.36, 1.94, .03), .022)
        q = [f(.03, .48, .045), f(.36, .48, .02), f(.36, 1.92, .02), f(.03, 1.92, .045)]; b.empat(*q, "kain", None, (.72, .64, .50)); b.empat(*[q[i] - V(0, 0, .01) for i in (1, 0, 3, 2)], "kain", None, (.6, .53, .42))
# --- pindaian Poly Haven (CC0), disederhanakan ---
def pindai(model, node, n, lapis, uk, bagi_uv=None, rona=(1, 1, 1), lumut=0., balik=True, tanam=.12, putarx=0.):
    def f(b):
        import bpy
        bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f"{RAW}/model/{model}/{model}.gltf"); ob = [o for o in bpy.data.objects if o.type == "MESH" and (node is None or o.name.endswith(node))]
        o = ob[0]; bpy.context.view_layer.objects.active = o; tot = len(o.data.polygons); w = o.modifiers.new("w", "WELD"); w.merge_threshold = 1e-4; m = o.modifiers.new("d", "DECIMATE"); m.ratio = min(1, n / tot); m.use_collapse_triangulate = True
        me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); me.calc_loop_triangles(); S = np.array(o.matrix_world.to_3x3()); vv = np.array([v.co for v in me.vertices]) @ S.T; no = np.array([v.normal for v in me.vertices]) @ np.linalg.inv(S); uvl = me.uv_layers[0].data; P, N, U = [], [], []
        for t in me.loop_triangles:
            for k in (0, 2, 1): P.append(vv[t.vertices[k]]); N.append(no[t.vertices[k]]); q = uvl[t.loops[k]].uv; U.append((q[0], 1 - q[1]))
        P, N, U = np.array(P), np.array(N), np.array(U); P = np.stack([P[:, 0], P[:, 2], -P[:, 1]], 1); N = np.stack([N[:, 0], N[:, 2], -N[:, 1]], 1); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); lo, hi = P.min(0), P.max(0); s = uk / max((hi - lo)[[0, 2]]) if uk > 0 else -uk / (hi - lo)[1]; P = (P - [(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]) * s; P[:, 1] -= tanam * P[:, 1].max()
        if bagi_uv: U = np.array(bagi_uv[:2]) + (U % 1.0) * .5
        uq, inv = np.unique(np.round(np.concatenate([P, U], 1), 5), axis=0, return_inverse=True); inv = inv.ravel(); first = np.zeros(len(uq), int); first[inv[::-1]] = np.arange(len(P))[::-1]; P, N, U = P[first], N[first], U[first]; I = inv.reshape(-1, 3)
        T = np.zeros_like(P); e1, e2 = P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]; d1, d2 = U[I[:, 1]] - U[I[:, 0]], U[I[:, 2]] - U[I[:, 0]]; r = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]; r = np.where(np.abs(r) < 1e-9, 1e-9, r); tg = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) / r[:, None]
        for k in range(3): np.add.at(T, I[:, k], tg)
        T -= N * (T * N).sum(1, keepdims=True); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); y = np.clip(P[:, 1] / max(P[:, 1].max(), .01), 0, 1); c = np.array(rona) * (.55 + .45 * np.clip(y * 2.5, 0, 1))[:, None]; b.tambah(P, N, U, lapis, c, lumut, 0, I.ravel(), T)
    return f
for i, nd in enumerate(("rock01", "rock02", "rock05", "rock06")): D[f"batu_lumut_{i}"] = pindai("rock_moss_set_01", nd, 260, "m_batu_lumut", 1.35, rona=(1.35, 1.35, 1.3), lumut=.4)
for i, nd in enumerate(("rock08", "rock10", "rock12")): D[f"batu_abu_{i}"] = pindai("rock_moss_set_02", nd, 260, "m_batu_abu", 1.3, rona=(1.3, 1.3, 1.3), lumut=.25)
D["bongkah"] = pindai("boulder_01", None, 420, "m_bongkah", 1.25, rona=(1.15, 1.15, 1.15), lumut=.35); D["bongkah_kecil"] = pindai("boulder_01", None, 260, "m_bongkah", .8, rona=(1.15, 1.15, 1.15), lumut=.35)
D["basal_a"] = pindai("boulder_01", None, 240, "m_bongkah", 1.35, rona=(.44, .46, .50), tanam=.08); D["basal_b"] = pindai("rock_moss_set_02", "rock08", 180, "m_batu_abu", 1.6, rona=(.46, .48, .55), tanam=.1); D["basal_c"] = pindai("rock_moss_set_02", "rock12", 180, "m_batu_abu", 1.45, rona=(.44, .46, .53), tanam=.1); D["basal_d"] = pindai("rock_moss_set_02", "rock10", 240, "m_batu_abu", 1.75, rona=(.42, .44, .51), tanam=.1); D["tebing_basal"] = pindai("namaqualand_cliff_01", None, 900, "m_tebing", 3.2, rona=(.62, .54, .52), tanam=.05)
D["tunggul"] = pindai("tree_stump_01", None, 600, "m_tunggul", 1.15, rona=(1.25, 1.2, 1.15), lumut=.35, tanam=.03); D["batang_tumbang"] = pindai("dead_tree_trunk", None, 700, "m_batang", 2.9, rona=(1.4, 1.35, 1.3), lumut=.55, tanam=.12); D["akar"] = pindai("root_cluster_01", None, 900, "m_akar", 2.0, rona=(1.2, 1.1, 1), lumut=.5, tanam=.05)
for nm_, a_ in {"bongkah": ("boulder_01", None, 60, "m_bongkah", 1.25, (1.15,) * 3, .35, .12), "batu_lumut_0": ("rock_moss_set_01", "rock01", 56, "m_batu_lumut", 1.35, (1.35, 1.35, 1.3), .4, .12), "batu_lumut_2": ("rock_moss_set_01", "rock05", 56, "m_batu_lumut", 1.35, (1.35, 1.35, 1.3), .4, .12),
    "batu_abu_0": ("rock_moss_set_02", "rock08", 56, "m_batu_abu", 1.3, (1.3,) * 3, .25, .12), "basal_a": ("boulder_01", None, 60, "m_bongkah", 1.35, (.44, .46, .50), 0, .08), "basal_b": ("rock_moss_set_02", "rock08", 56, "m_batu_abu", 1.6, (.46, .48, .55), 0, .1),
    "basal_c": ("rock_moss_set_02", "rock12", 56, "m_batu_abu", 1.45, (.44, .46, .53), 0, .1), "basal_d": ("rock_moss_set_02", "rock10", 60, "m_batu_abu", 1.75, (.42, .44, .51), 0, .1)}.items(): D[nm_ + "_ringan"] = pindai(a_[0], a_[1], a_[2], a_[3], a_[4], rona=a_[5], lumut=a_[6], tanam=a_[7])
@daftar
def gunung_api(b):    # kerucut berkawah tinggi 21 petak, alur lava menyala
    ns, nr = 40, 12; rg = b.rg; al = rg.normal(size=(ns, 4)); P = np.zeros((nr + 1, ns + 1, 3)); U = np.zeros((nr + 1, ns + 1, 2)); C = np.zeros((nr + 1, ns + 1, 3))
    for i in range(nr + 1):
        t = i / nr
        for j in range(ns + 1):
            w = 2 * math.pi * j / ns; r = 3.6 + 22 * t ** 1.65; k = 1 + .10 * math.sin(3 * w + 1) + .07 * math.sin(7 * w + 2.4 * t) + .05 * math.sin(13 * w + 1.3) * t; h = 21 * (1 - t) ** 1.12 + (.9 * math.sin(4 * w) + .5 * math.sin(9 * w)) * (1 - t) ** 3 + .5 * math.sin(11 * w + 5 * t) * t * (1 - t) * 3
            P[i, j] = (math.cos(w) * r * k, h - 1, math.sin(w) * r * k); U[i, j] = (j / ns * 14, t * 9); C[i, j] = np.array((.85, .78, .78)) * (.6 + .5 * t + .22 * math.sin(7 * w + 2.4 * t))
    b.kisi(P, U, "basal", C, balik=True); b.tabung(3.3, 3.3, .3, (0, 18.6, 0), 20, "polos", rona=(1.0, .30, .05), nyala=2)
    for k, w0 in enumerate((.4, 1.75, 2.9, 4.1, 5.3)):
        L = []
        for i in range(15):
            t = (i / 14) ** 1.1 * (.62 + .3 * (k % 2)); w = w0 + .22 * math.sin(t * 9 + k) + .1 * math.sin(t * 21); q = w / (2 * math.pi) * ns; r = 3.6 + 22 * t ** 1.65; kk = 1 + .10 * math.sin(3 * w + 1) + .07 * math.sin(7 * w + 2.4 * t) + .05 * math.sin(13 * w + 1.3) * t; h = 21 * (1 - t) ** 1.12 + (.9 * math.sin(4 * w) + .5 * math.sin(9 * w)) * (1 - t) ** 3 + .5 * math.sin(11 * w + 5 * t) * t * (1 - t) * 3; L.append((V(math.cos(w) * r * kk, h - .72, math.sin(w) * r * kk), w, .30 + .5 * t * (1 - t) * 2 + .15 * math.sin(t * 30)))
        for i2, ((p, w, l), (p2, w2, l2)) in enumerate(zip(L, L[1:])):
            s1, s2 = V(-math.sin(w), 0, math.cos(w)) * l, V(-math.sin(w2), 0, math.cos(w2)) * l2; o = V(math.cos(w), .8, math.sin(w)) * .25; g1, g2 = [(.35 + .65 * abs(math.sin(q * 1.9 + k) * math.cos(q * 1.15 + 2 * k))) for q in (i2, i2 + 1)]
            for e0, e1 in ((-1.7, -.55), (-.55, .55), (.55, 1.7)):
                hot = lambda e, g: np.array((.42, .062, .008)) * g ** 1.5 if abs(e) < 1 else np.array((.05, .006, .003)); q4 = [p2 + s2 * e1 + o, p2 + s2 * e0 + o, p + s1 * e0 + o, p + s1 * e1 + o]
                b.empat(*q4, "tebing", [(e1 * .3, .6 * (i2 + 1)), (e0 * .3, .6 * (i2 + 1)), (e0 * .3, .6 * i2), (e1 * .3, .6 * i2)], np.array([hot(e1, g2), hot(e0, g2), hot(e0, g1), hot(e1, g1)]), 0, 2)
@daftar
def puing_batu(b): [b.bola(.13 * b.rg.uniform(.6, 1.2), (b.rg.uniform(-.35, .35), .05, b.rg.uniform(-.35, .35)), "tebing", 6, 4, (1.1, .8, 1), .2, i, rona=(.9, .88, .86)) for i in range(9)]
@daftar
def puing_basal(b): [b.bola(.13 * b.rg.uniform(.6, 1.2), (b.rg.uniform(-.35, .35), .05, b.rg.uniform(-.35, .35)), "basal", 6, 4, (1.1, .8, 1), .2, i, rona=(1, .9, .88)) for i in range(9)]
@daftar
def tunggul_kecil(b): b.pipa([(0, -.1, 0), (0, .02, 0), (0, .12, 0), (0, .34, 0)], [.36, .30, .21, .19], 10, "kulit_ek", rona=(1.1, 1, .9), a=[.7, .5, .3, .1]); b.tabung(.185, .185, .02, (0, .335, 0), 10, "papan_datar", rona=(1.3, 1.15, .95)); [b.kotak((.1, .02, .04), (b.rg.uniform(-.5, .5), .01, b.rg.uniform(-.5, .5)), "papan_datar", ry(i), (1.3, 1.15, .95), bagi=0) for i in range(8)]
@daftar
def tunggul_mini(b): b.pipa([(0, -.05, 0), (0, .16, 0)], [.10, .07], 7, "kulit_ek", rona=(1.1, 1, .9), tutup=True); [b.pipa([(b.rg.uniform(-.3, .3), .02, b.rg.uniform(-.3, .3)), (b.rg.uniform(-.4, .4), .04, b.rg.uniform(-.4, .4))], [.014, .008], 4, "kulit_ek") for i in range(7)]
@daftar
def jamur(b):
    for i in range(4): x, z, h = b.rg.uniform(-.14, .14), b.rg.uniform(-.14, .14), b.rg.uniform(.07, .14); b.pipa([(x, 0, z), (x + .01, h, z)], [.017, .012], 6, "polos", rona=(.85, .8, .68)); b.pipa([(x + .01, h - .012, z), (x + .01, h + .008, z), (x + .01, h + .035, z), (x + .01, h + .045, z)], [.052, .05, .026, .003], 8, "polos", rona=(.42, .16, .09) if i % 2 else (.50, .34, .18))
if __name__ == "__main__":
    TANPA_AO = ("batu_", "bongkah", "basal", "tebing", "tunggul", "batang", "akar", "baling", "puing", "gunung_api")
    fj = f"{OUT}/benda.json"; info = json.load(open(fj)) if os.path.exists(fj) else {}
    for i, (n, f) in enumerate(D.items()):
        if PILIH and n not in PILIH: continue
        b = B(300 + i); f(b); b.selesai(n, ao=not n.startswith(TANPA_AO), jarak=.5)
    info.update(BG.INFO); json.dump(info, open(fj, "w"))
