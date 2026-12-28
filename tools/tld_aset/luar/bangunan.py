"""Bangunan desa (petak = 1,75 m; muka +z; tengah alas di 0,0). Pakai: python3 bangunan.py <keluar> [nama ...]
Selain .bin menulis bangunan.json: asap, lampu, baling (kincir), tinggi, papan."""
import sys, json, os, math
import numpy as np
from bentuk import *
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); PILIH = sys.argv[2:]
KG, KT = "papan_gelap", "papan"      # kayu gelap (balok), kayu terang
COK = (.80, .70, .62); TUA = (.62, .56, .50); PUTIH = (1.0, .98, .92)
INFO = {}


class B(M):
    def __init__(s, benih=1):
        super().__init__(); s.rg = np.random.default_rng(benih); s.info = {"asap": [], "lampu": []}
    def balok(s, a, b, t=.09, l=None, lapis=KG, rona=COK, z=None):
        """balok kayu lurus dari a ke b"""
        a, b = np.asarray(a, float), np.asarray(b, float); d = b - a; L = np.linalg.norm(d); y = d / L; x = np.cross(y, V(0, 0, 1) if abs(y[2]) < .9 else V(1, 0, 0)); x = sat(x); zz = np.cross(x, y)
        R = np.stack([x, y, zz], 1); c = np.array(rona) * s.rg.uniform(.85, 1.12); s.kotak((t, L, l or t), (a + b) / 2, lapis, R, c, bagi=.7, serat=1, bev=.012 if t >= .085 else 0)
    def jendela(s, p, n, w=.34, h=.42, daun=True, bunga=False, rona=(1, 1, 1), nyala=1):
        """jendela di titik p (tengah), menghadap n"""
        n = sat(n); t = np.cross(V(0, 1, 0), n); R = np.stack([t, V(0, 1, 0), n], 1); p = np.asarray(p, float); f = lambda x, y, z: p + R @ V(x, y, z)
        s.empat(f(-w/2, -h/2, .012), f(w/2, -h/2, .012), f(w/2, h/2, .012), f(-w/2, h/2, .012), "polos", None, (.17, .21, .26), 0, nyala)
        for x in (-w/2, 0, w/2): s.balok(f(x, -h/2, .02), f(x, h/2, .02), .045 if x else .025, .06 if x else .03, rona=TUA)
        for y in (-h/2, h/2): s.balok(f(-w/2 - .04, y, .025), f(w/2 + .04, y, .025), .05, .08, rona=TUA)
        s.balok(f(-w/2, h * .08, .02), f(w/2, h * .08, .02), .02, .025, rona=TUA)
        if daun:
            for sx in (-1, 1):
                a = .06 * sx; q = R @ ry(-a); s.kotak((w * .52, h * 1.02, .028), f(sx * (w * .80), 0, .035), KT, q, np.array(rona) * .85, bagi=0, serat=1)
                for y in (-.3, .3): s.kotak((w * .5, .035, .012), f(sx * (w * .80), y * h, .035) + q @ V(0, 0, .02), KG, q, COK, bagi=0, serat=0)
        if bunga:
            s.kotak((w * 1.2, .09, .12), f(0, -h/2 - .08, .10), KT, R, COK, bagi=0, serat=0)
            for i in range(9): s.bola(.048, f((i - 4) * w * .135, -h/2 - .01 + s.rg.uniform(-.015, .02), .11 + s.rg.uniform(-.02, .03)), "lumut", 6, 4, derau=.25, benih=i, rona=(1.2, 1.3, 1.1))
            wb = [(.62, .12, .10), (.70, .58, .22), (.66, .62, .58), (.42, .22, .5)][int(s.rg.integers(4))]
            for i in range(13): s.bola(.017, f((i - 6) * w * .095, -h/2 + .045 + s.rg.uniform(-.02, .03), .14 + s.rg.uniform(-.03, .03)), "polos", 5, 3, rona=np.array(wb) * s.rg.uniform(.7, 1.1))
    def pintu(s, p, n=(0, 0, 1), w=.56, h=1.10, batu=True, rona=(.95, .8, .65), tangga=1):
        n = sat(n); t = np.cross(V(0, 1, 0), n); R = np.stack([t, V(0, 1, 0), n], 1); p = np.asarray(p, float); f = lambda x, y, z: p + R @ V(x, y, z)
        s.kotak((w, h, .05), f(0, h/2, -.02), KG, R, rona, bagi=.3, serat=1)
        for y in (.24, .80): s.kotak((w * .8, .05, .012), f(-w * .08, h * y, .012), "besi", R, (.55, .55, .58), bagi=0)
        s.bola(.026, f(w * .36, h * .48, .03), "besi", 6, 4, rona=(.9, .8, .5))
        if batu:   # kusen batu melengkung
            for i in range(5):
                for sx in (-1, 1): s.kotak((.14 + (.03 if i % 2 else 0), h * .205, .14), f(sx * (w/2 + .065), h * (.1 + .2 * i), .02), "batu_balok", R, np.array((.95, .92, .86)) * s.rg.uniform(.85, 1.1), bagi=0, bev=.014)
            for i in range(7):
                a = math.pi * (i + .5) / 7; q = R @ putar((0, 0, 1), a - math.pi/2); s.kotak((.17, .15, .15), f(-math.cos(a) * (w/2 + .07), h + math.sin(a) * .20, .025), "batu_balok", q.copy(), np.array((.95, .92, .86)) * s.rg.uniform(.85, 1.1), bagi=0, bev=.012)
            s.kotak((w, .2, .04), f(0, h + .08, -.02), KG, R, TUA, bagi=0, serat=0)
        else:
            for sx in (-1, 1): s.balok(f(sx * (w/2 + .04), 0, .02), f(sx * (w/2 + .04), h + .04, .02), .10, .12)
            s.balok(f(-w/2 - .12, h + .06, .03), f(w/2 + .12, h + .06, .03), .13, .14)
        for i in range(tangga): s.kotak((w + .22 + .1 * i, .07, .22), f(0, .035 - .0 * i, .10 + .12 * i), "batu_balok", R, (.9, .88, .84), .3, bagi=0, bev=.015)
    def dinding(s, w, d, y0, y1, lapis, c=(0, 0), rona=(1, 1, 1), am=0.0, sisi="dkrl"):
        s.kotak((w, y1 - y0, d), (c[0], (y0 + y1) / 2, c[1]), lapis, None, rona, am, bagi=.45, buang="b" + "".join(q for q in "dkrla" if q not in sisi))
    def rangka(s, w, d, y0, y1, c=(0, 0), n=(3, 2), silang=True, t=.085, rona=COK, sisi="dkrl", lubang=()):
        """rangka kayu tampak di dinding plester"""
        hw, hd = w/2 + .012, d/2 + .012; cx, cz = c
        for (a, b, jm, nm) in (((-hw, hd), (hw, hd), n[0], "d"), ((hw, -hd), (-hw, -hd), n[0], "k"), ((hw, hd), (hw, -hd), n[1], "r"), ((-hw, -hd), (-hw, hd), n[1], "l")):
            if nm not in sisi: continue
            a, b = V(a[0] + cx, 0, a[1] + cz), V(b[0] + cx, 0, b[1] + cz)
            for y in (y0 + t/2, y1 - t/2): s.balok(a + V(0, y, 0), b + V(0, y, 0), t, t * .9, rona=rona)
            for i in range(jm + 1):
                if (nm, i) in lubang: continue
                p = a + (b - a) * i / jm; s.balok(p + V(0, y0, 0), p + V(0, y1, 0), t if 0 < i < jm else t * 1.35, None, rona=rona)
            if silang:
                for i in (0, jm - 1):
                    if (nm, "x", i) in lubang: continue
                    p, q = a + (b - a) * (i + .08) / jm, a + (b - a) * (i + .92) / jm
                    if i: p, q = q, p
                    s.balok(p + V(0, y0 + t, 0), q + V(0, y1 - t, 0), t * .75, t * .5, rona=rona)
    def pelana(s, w, d, y, tinggi, lapis, c=(0, 0), tebal=.10, juntai=.22, sorong=.20, lekuk=.05, rona=(1, 1, 1), sumbu="x", lumut=.35, muka=None, rm=(1, 1, 1), lekung=0.0, papan=True):
        """atap pelana; sumbu = arah bubungan. y = tinggi dinding (kaki atap), muka = bahan segitiga dinding."""
        rg = s.rg; Q = np.eye(3) if sumbu == "x" else ry(math.pi / 2); c = V(c[0], 0, c[1]); L = w + 2 * sorong; H = d / 2; nl, nk = 9, 7; kem = tinggi / H; uk = s.uk(lapis); derau = rg.normal(size=(2, nk + 1, nl + 1)) * (.012 if lapis != "jerami" else .02)
        def prof(t):   # t 0 bubungan .. 1 ujung cucuran
            x = t * (H + juntai); yy = y + .05 + tinggi - kem * x + lekung * math.sin(math.pi * min(t, 1)) * -tinggi; return x, yy
        for sd in (1, -1):
            P = np.zeros((nk + 1, nl + 1, 3)); U = np.zeros((nk + 1, nl + 1, 2)); A = np.zeros((nk + 1, nl + 1)); pj = 0
            for i in range(nk + 1):
                x, yy = prof(i / nk); x0, y0 = prof(max(i - 1, 0) / nk); pj += math.hypot(x - x0, yy - y0)
                for j in range(nl + 1):
                    u = j / nl; sag = lekuk * (math.sin(math.pi * u) * (1 - .55 * i / nk)); P[i, j] = Q @ V((u - .5) * L, yy + tebal - sag + derau[(sd + 1) // 2, i, j] * (0 < j < nl), sd * x) + c; U[i, j] = (u * L / uk, pj / uk); A[i, j] = lumut * (.4 + .6 * i / nk) * rg.uniform(.3, 1)
            s.kisi(P, U, lapis, rona, A, balik=sd < 0)
            # tepi bawah & sisi (ketebalan)
            for j in range(nl):
                a, b = P[-1, j], P[-1, j + 1]; dn = V(0, -tebal * (1.25 if lapis == "jerami" else 1), 0); q = (a + dn, b + dn, b, a) if sd > 0 else (b + dn, a + dn, a, b); s.empat(*q, lapis, None, np.array(rona) * .75)
            for e in (0, -1):
                for i in range(nk):
                    a, b = P[i, e], P[i + 1, e]; dn = V(0, -tebal, 0); q = (b + dn, a + dn, a, b) if (e == 0) == (sd > 0) else (a + dn, b + dn, b, a); s.empat(*q, lapis if lapis == "jerami" else KG, None, np.array(rona) * .75 if lapis == "jerami" else COK)
            # sisi bawah atap
            bw = [Q @ V(sx * L/2, prof(t)[1] + .0, sd * prof(t)[0]) + c for t in (.35, 1) for sx in (-1, 1)]; q = (bw[0], bw[1], bw[3], bw[2]) if sd > 0 else (bw[1], bw[0], bw[2], bw[3]); s.empat(*q, KG, None, (.45, .4, .36), bagi=.8)
            if papan:   # lisplang di ujung pelana
                for sx in (-1, 1): x1, y1 = prof(1); s.balok(Q @ V(sx * (L/2 + .015), y + tinggi + tebal * .4, 0) + c, Q @ V(sx * (L/2 + .015), y1 + tebal * .4, sd * x1) + c, .11, .045, rona=TUA)
                nr = max(3, int(L / .38))
                for i in range(nr + 1): x1, y1 = prof(.97); x2, y2 = prof(.72); xx = (i / nr - .5) * (L - .2); s.balok(Q @ V(xx, y2 - .10, sd * x2) + c, Q @ V(xx, y1 - .09, sd * x1) + c, .05, rona=TUA)
        # bubungan
        T = [Q @ V((j / nl - .5) * (L + .04), y + tinggi + tebal * (1.0 if lapis == "jerami" else .95) - lekuk * math.sin(math.pi * j / nl), 0) + c for j in range(nl + 1)]
        s.pipa(T, .13 if lapis == "jerami" else .055, 7, lapis if lapis == "jerami" else ("genteng" if lapis == "genteng" else KG), rona=np.array(rona) * .85, a=lumut * .8, tutup=True)
        # segitiga dinding
        if muka:
            for sx in (1, -1):
                a, b, p = Q @ V(sx * w/2, y, sx * H) + c, Q @ V(sx * w/2, y, -sx * H) + c, Q @ V(sx * w/2, y + tinggi, 0) + c; s.segi3(a, b, p, muka, rm); o = Q @ V(sx * .015, 0, 0)
                s.balok(a + o, b + o, .09); s.balok((a + b) / 2 + o, p + o - V(0, .06, 0), .075); s.balok(a * .72 + b * .28 + o, (p * .5 + a * .5) * .55 + (p * .5 + b * .5) * .45 + o - V(0, .02, 0), .06)
    def cerobong(s, p, h, w=.30, lapis="batu_dinding", asap=True):
        p = np.asarray(p, float); s.kotak((w, h, w), p + V(0, h/2, 0), lapis, None, (.95, .92, .9), .25, bagi=.4, bev=.02); s.kotak((w + .09, .08, w + .09), p + V(0, h - .04, 0), "batu_balok", None, (.85, .83, .8), .2, bagi=0, bev=.015)
        s.kotak((w * .55, .1, w * .55), p + V(0, h + .04, 0), "basal", None, (.5, .45, .45), bagi=0)
        if asap: s.info["asap"].append([round(float(q), 3) for q in p + V(0, h + .1, 0)])
    def lentera(s, p, n=(0, 0, 1), lengan=.16):
        """lentera besi menempel di dinding"""
        p = np.asarray(p, float); n = sat(n); q = p + n * lengan; s.balok(p, q, .025, lapis="besi", rona=(.5, .5, .52)); s.balok(q, q - V(0, .06, 0), .014, lapis="besi", rona=(.5, .5, .52)); c = q - V(0, .15, 0)
        s.kotak((.085, .13, .085), c, "polos", None, (1.0, .72, .42), 0, 1, bagi=0); s.kotak((.12, .025, .12), c - V(0, .075, 0), "besi", None, (.5, .5, .52), bagi=0); s.tabung(.085, .02, .07, c + V(0, .1, 0), 6, "besi", rona=(.5, .5, .52))
        for a in range(4): s.balok(c + ry(a * math.pi/2) @ V(.046, -.07, .046), c + ry(a * math.pi/2) @ V(.046, .07, .046), .014, lapis="besi", rona=(.5, .5, .52))
        s.info["lampu"].append([round(float(x), 3) for x in c])
    def tong(s, p, r=.17, h=.44, rona=(1, .85, .7)):
        p = np.asarray(p, float); T = [p + V(0, h * t, 0) for t in (0, .25, .5, .75, 1)]; s.pipa(T, [r * .84, r * .97, r, r * .97, r * .84], 11, KT, rona=rona, tutup=False); s.tabung(r * .8, r * .8, .02, p + V(0, h - .03, 0), 11, KT, rona=np.array(rona) * .8)
        for t in (.14, .36, .64, .86): q = r * (.84 + .16 * math.sin(math.pi * t)) + .008; s.pipa([p + V(0, h * t - .018, 0), p + V(0, h * t + .018, 0)], q, 11, "besi_karat", rona=(.6, .6, .62))
    def peti(s, p, u=(.4, .32, .32), a=0., rona=(1, .88, .72)):
        p = np.asarray(p, float); R = ry(a); s.kotak(u, p + V(0, u[1]/2, 0), KT, R, rona, bagi=0, serat=0)
        for sx in (-1, 1):
            for sz in (-1, 1): s.kotak((.045, u[1] + .012, .045), p + R @ V(sx * (u[0]/2 - .012), u[1]/2, sz * (u[2]/2 - .012)), KG, R, COK, bagi=0, serat=1)
    def karung(s, p, r=.17, a=0., rona=(.62, .53, .38)):
        s.bola(r, np.asarray(p, float) + V(0, r * .72, 0), "kain", 9, 6, (1, .95, .85), .05, int(abs(p[0] * 97 + p[2] * 31)) + 3, rona=rona); s.tabung(.035, .06, .08, np.asarray(p, float) + V(0, r * 1.6, 0), 7, "kain", rona=np.array(rona) * .85)
    def kayu_bakar(s, p, n=4, L=.42, a=0.):
        p = np.asarray(p, float); R = ry(a) @ putar((1, 0, 0), math.pi/2)
        for i in range(n):
            for j in range(n - i): q = p + ry(a) @ V((j - (n - i - 1) / 2) * .105, .05 + i * .09, 0); s.tabung(.05, .052, L * s.rg.uniform(.9, 1.08), q, 7, "kulit_ek", R, rona=(1.1, 1.0, .9))
    def kain(s, a, b, h, rona, n=6, kipas=.05):
        """panji kain tergantung dari a ke b setinggi h, ujung bercabang"""
        a, b = np.asarray(a, float), np.asarray(b, float); nn = sat(np.cross(b - a, V(0, 1, 0))); P = np.zeros((n + 1, 7, 3)); U = np.zeros((n + 1, 7, 2)); w = np.linalg.norm(b - a)
        for i in range(n + 1):
            for j in range(7): u = j / 6; t = i / n; e = h * (1 - .16 * (1 - abs(u - .5) * 2)); P[i, j] = a + (b - a) * u - V(0, e * t, 0) + nn * (.03 + kipas * t * math.sin(u * 7 + t * 2)); U[i, j] = (u * w / .8, t * h / .8)
        s.kisi(P, U, "kain", rona, balik=True); s.kisi(P - nn * .008, U, "kain", np.array(rona) * .7)
    def selesai(s, nama, ao=True, jarak=.65, kuat=.66):
        if ao: s.ao(jarak, kuat)
        A = np.concatenate([b[0] for b in s.b]); s.info["kotak"] = [A.min(0).round(3).tolist(), A.max(0).round(3).tolist()]; INFO[nama] = s.info; s.simpan(f"{OUT}/{nama}.bin")


def dasar(b, w, d, h=.24, lapis="batu_dinding", lebih=.05): b.kotak((w + 2 * lebih, h + .3, d + 2 * lebih), (0, h/2 - .15, 0), lapis, None, (.95, .93, .9), .45, bagi=.5, bev=.03)


def rumah_a(b):       # pondok plester-kayu atap jerami tebal
    w, d = 2.8, 1.75; dasar(b, w, d); b.dinding(w, d, .2, 1.34, "plester", rona=(1.02, .98, .88)); b.rangka(w, d, .2, 1.38, n=(4, 2), lubang=(("d", 2),))
    b.pelana(w, d, 1.36, 1.35, "jerami", tebal=.20, juntai=.26, sorong=.20, muka="plester", rm=(1, .95, .85), lekuk=.07, papan=False); b.pintu((0, .02, d/2 + .02), batu=False)
    b.jendela((-.86, .82, d/2 + .01), (0, 0, 1), bunga=True); b.jendela((.86, .82, d/2 + .01), (0, 0, 1), rona=(.7, .85, .7)); b.jendela((w/2 + .01, .82, 0), (1, 0, 0)); b.jendela((-w/2 - .01, .82, 0), (-1, 0, 0)); b.jendela((w/2 + .02, 1.75, 0), (1, 0, 0), .22, .26, False)
    b.cerobong((-.8, .9, -.42), 2.0); b.lentera((.42, 1.18, d/2 + .03)); b.kayu_bakar((-1.12, 0, d/2 + .20), 4); b.tong((1.18, 0, d/2 + .2), .15, .38)
def rumah_b(b):       # rumah batu bawah, papan atas, atap sirap
    w, d = 2.75, 1.7; dasar(b, w, d, .16); b.dinding(w, d, .1, 1.02, "batu_dinding", am=.2); b.dinding(w + .16, d + .16, 1.02, 1.95, "papan", rona=(.95, .84, .7)); b.rangka(w + .16, d + .16, 1.0, 1.98, n=(3, 2), silang=False)
    for i in range(6): x = (i / 5 - .5) * (w - .1); b.balok((x, 1.0, -d/2 - .1), (x, 1.0, d/2 + .16), .08)
    b.pelana(w + .16, d + .16, 1.95, 1.25, "sirap", muka="papan", rm=(.95, .84, .7), juntai=.2, sorong=.16, lekuk=.06); b.pintu((0, .02, d/2 + .02), batu=True)
    for x in (-.85, .85): b.jendela((x, .66, d/2 + .01), (0, 0, 1), .30, .36, x < 0); b.jendela((x, 1.5, d/2 + .1), (0, 0, 1), .34, .40, True, x > 0, (.75, .8, .95))
    b.jendela((w/2 + .09, 1.5, 0), (1, 0, 0)); b.jendela((-w/2 - .09, 1.5, 0), (-1, 0, 0)); b.cerobong((.95, .4, -d/2 - .02), 3.0, .36); b.lentera((-.46, 1.2, d/2 + .03)); b.peti((-1.15, 0, d/2 + .22), a=.2); b.peti((-1.12, .32, d/2 + .22), (.3, .24, .26), -.2); b.kayu_bakar((1.1, 0, d/2 + .2), 4)
def rumah_c(b):       # pondok kayu gelondong rendah, atap jerami, serambi
    w, d = 2.7, 1.45; z0 = -.12; dasar(b, w, d + .35, .14)
    for i in range(9):
        y = .20 + i * .135
        for sz in (-1, 1): b.pipa([(-w/2 - .1, y, z0 + sz * d/2), (0, y, z0 + sz * d/2), (w/2 + .1, y, z0 + sz * d/2)], .072, 7, "kulit_ek", rona=(1.35, 1.15, .95), tutup=True)
        for sx in (-1, 1): b.pipa([(sx * w/2, y + .066, z0 - d/2 - .1), (sx * w/2, y + .066, z0), (sx * w/2, y + .066, z0 + d/2 + .1)], .072, 7, "kulit_ek", rona=(1.35, 1.15, .95), tutup=True)
    b.dinding(w - .02, d - .02, .14, 1.38, KG, c=(0, z0), rona=(.5, .45, .4)); b.pelana(w, d + .5, 1.36, 1.25, "jerami", c=(0, .1), tebal=.2, juntai=.2, sorong=.22, muka="papan", rm=(.9, .8, .68), lekuk=.08, papan=False)
    for x in (-1.2, -.42, .42, 1.2): b.balok((x, .1, .82), (x, 1.36, .82), .09)
    b.balok((-1.3, 1.36, .82), (1.3, 1.36, .82), .1); b.pintu((0, .1, z0 + d/2 + .08), batu=False, tangga=1); b.jendela((-.85, .8, z0 + d/2 + .07), (0, 0, 1), .32, .34, True, False, (.8, .5, .4)); b.jendela((.85, .8, z0 + d/2 + .07), (0, 0, 1), .32, .34, True, False, (.8, .5, .4))
    b.jendela((w/2 + .08, .8, z0), (1, 0, 0), .3, .32, False); b.cerobong((.9, .5, z0 - d/2 - .05), 2.45, .34); b.lentera((.42, 1.24, .87)); b.kotak((.6, .06, .2), (-.8, .34, .62), KT, None, COK, bagi=0, serat=0)
    for x in (-1.02, -.58): b.kotak((.06, .3, .18), (x, .17, .62), KG, None, COK, bagi=0, serat=1)
def toko(b):          # toko ramuan: tinggi, sempit, miring, atap sirap curam, menara kecil
    w, d = 2.6, 1.7; dasar(b, w, d, .2, "batu_lumut"); b.dinding(w, d, .2, 1.30, "plester", rona=(.80, .90, .80)); b.rangka(w, d, .2, 1.34, n=(4, 2), lubang=(("d", 2), ("d", 1), ("d", "x", 0)), rona=TUA)
    b.dinding(w + .22, d + .2, 1.34, 2.25, "plester", rona=(.86, .94, .84)); b.rangka(w + .22, d + .2, 1.32, 2.28, n=(4, 2), rona=TUA)
    b.pelana(w + .22, d + .2, 2.26, 1.55, "sirap", muka="plester", rm=(.86, .94, .84), rona=(.75, .85, .80), lekuk=.08, lumut=.6, lekung=.07); b.pintu((0, .02, d/2 + .02), rona=(.55, .8, .62))
    x, y = -.82, .80; b.kotak((.78, .60, .22), (x, y, d/2 + .1), KG, None, TUA, bagi=0, serat=1)                          # etalase botol
    b.empat((x - .34, y - .24, d/2 + .215), (x + .34, y - .24, d/2 + .215), (x + .34, y + .24, d/2 + .215), (x - .34, y + .24, d/2 + .215), "polos", None, (.28, .3, .22), 0, 1)
    for i, c in enumerate(((.25, .75, .35), (.75, .2, .3), (.3, .45, .9), (.85, .65, .2), (.6, .3, .8))):
        for t in (0, 1):
            q = V(x - .27 + i * .135, y - .2 + t * .23, d/2 + .26); b.bola(.042, q, "polos", 7, 5, rona=c, nyala=0); b.tabung(.016, .012, .05, q + V(0, .055, 0), 6, "polos", rona=c)
    for t in (-.245, -.015): b.kotak((.78, .025, .12), (x, y + t, d/2 + .26), KT, None, COK, bagi=0, serat=0)
    b.jendela((.85, .8, d/2 + .01), (0, 0, 1), rona=(.45, .7, .55)); b.jendela((-.7, 1.82, d/2 + .11), (0, 0, 1), rona=(.45, .7, .55)); b.jendela((.7, 1.82, d/2 + .11), (0, 0, 1), rona=(.45, .7, .55)); b.jendela((w/2 + .12, 1.8, 0), (1, 0, 0)); b.jendela((-w/2 - .12, 1.8, 0), (-1, 0, 0))
    b.tabung(.34, .34, .9, (1.05, 2.45, .72), 10, "plester", rona=(.86, .94, .84)); b.tabung(.50, .02, 1.0, (1.05, 3.38, .72), 10, "sirap", rona=(.7, .82, .78)); b.jendela((1.05, 2.5, 1.06), (0, 0, 1), .22, .3, False); b.tabung(.1, .34, .3, (1.05, 1.86, .72), 10, KG, rona=TUA)
    b.cerobong((-.9, 1.6, -.4), 2.35, .26, "batu_bata"); b.lentera((.45, 1.24, d/2 + .03))
    for i in range(5): b.tabung(.012, .05, .2, (.62 + i * .1, 1.22, d/2 + .14), 5, "lumut", rona=(1.1, 1, .7))
    b.tong((1.15, 0, d/2 + .2), .14, .32); b.info["papan"] = [-1.0, 0]
def dapur(b):         # rumah makan: batu bawah, plester hangat atas, genteng, dua cerobong
    w, d = 2.95, 1.8; dasar(b, w, d, .14); b.dinding(w, d, .1, 1.28, "batu_dinding", rona=(1.05, 1.0, .92), am=.15); b.dinding(w + .2, d + .24, 1.3, 2.2, "plester", rona=(1.05, .92, .70)); b.rangka(w + .2, d + .24, 1.28, 2.24, n=(5, 2))
    for i in range(7): x = (i / 6 - .5) * w; b.balok((x, 1.27, -d/2 - .1), (x, 1.27, d/2 + .2), .09)
    b.pelana(w + .2, d + .24, 2.22, 1.3, "genteng", muka="plester", rm=(1.05, .92, .70), lekuk=.04, lumut=.3); b.pintu((0, .02, d/2 + .02), w=.62)
    for x in (-.95, .95): b.jendela((x, .74, d/2 + .01), (0, 0, 1), .5, .46, False); b.jendela((x, 1.76, d/2 + .13), (0, 0, 1), .36, .42, True, True, (.85, .45, .3))
    b.jendela((0, 1.76, d/2 + .13), (0, 0, 1), .36, .42, False); b.jendela((w/2 + .11, 1.76, 0), (1, 0, 0)); b.jendela((-w/2 - .11, 1.76, 0), (-1, 0, 0)); b.cerobong((1.0, 1.4, -.55), 2.35, .36, "batu_dinding"); b.cerobong((-1.1, 1.6, -.5), 1.95, .28, "batu_bata")
    b.lentera((-.5, 1.22, d/2 + .03)); b.lentera((.5, 1.22, d/2 + .03)); b.tong((-1.28, 0, d/2 + .24)); b.tong((-.98, 0, d/2 + .26)); b.tong((-1.13, .44, d/2 + .24), .16, .4); b.karung((1.2, 0, d/2 + .26)); b.karung((.95, 0, d/2 + .3), .15)
def rumah_sakit(b):   # rumah sehat: plester putih, kayu terang, menara lonceng kecil
    w, d = 2.8, 1.75; dasar(b, w, d, .22, "batu_balok"); b.dinding(w, d, .2, 1.48, "plester", rona=(.98, .99, .97)); b.rangka(w, d, .2, 1.5, n=(4, 2), silang=False, rona=(1.0, .9, .78), lubang=(("d", 2),)); b.pelana(w, d, 1.48, 1.45, "sirap", muka="plester", rm=(.98, .99, .97), rona=(.95, .92, .95), lumut=.2)
    # pelana depan kecil di atas pintu
    b.kotak((1.05, .5, .3), (0, 1.62, d/2 - .02), "plester", None, (.98, .99, .97), bagi=.4); b.pelana(.55, 1.05, 1.85, .62, "sirap", c=(0, d/2 - .16), sumbu="z", muka="plester", rm=(.98, .99, .97), rona=(.95, .92, .95), juntai=.12, sorong=.14, lekuk=0, lumut=.2)
    z = d/2 + .16; b.kotak((.09, .32, .03), (0, 1.80, z), "polos", None, (.14, .36, .20), bagi=0); b.kotak((.32, .09, .031), (0, 1.80, z), "polos", None, (.14, .36, .20), bagi=0)
    b.pintu((0, .02, d/2 + .02), rona=(.8, .95, .98)); [b.jendela((x, .84, d/2 + .01), (0, 0, 1), .36, .48, True, True, (.75, .95, .95)) for x in (-.92, .92)]; b.jendela((w/2 + .01, .84, 0), (1, 0, 0)); b.jendela((-w/2 - .01, .84, 0), (-1, 0, 0))
    b.kotak((.46, .5, .46), (-.75, 2.95, 0), "plester", None, (.96, .97, .95), bagi=.3)
    for a in range(4): b.balok(V(-.75, 3.2, 0) + ry(a * 1.5708) @ V(.2, 0, .2), V(-.75, 3.58, 0) + ry(a * 1.5708) @ V(.2, 0, .2), .06)
    b.tabung(.42, .01, .6, (-.75, 3.86, 0), 4, "sirap", ry(math.pi/4), rona=(.95, .92, .95)); b.tabung(.11, .05, .16, (-.75, 3.42, 0), 9, "besi", rona=(1.3, 1.0, .5)); b.cerobong((.95, 1.6, -.45), 1.7, .28); b.lentera((.46, 1.26, d/2 + .03)); b.lentera((-.46, 1.26, d/2 + .03)); b.kotak((.7, .06, .22), (-1.0, .3, d/2 + .3), KT, None, COK, bagi=0, serat=0); [b.kotak((.06, .28, .2), (x, .15, d/2 + .3), KG, None, COK, bagi=0) for x in (-1.25, -.75)]
def tenda_kain(b, x0, x1, y, z0, z1, r1, r2, turun=.28, n=8):
    for i in range(n): a, c = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n; q = [(a, y - turun, z1), (c, y - turun, z1), (c, y, z0), (a, y, z0)]; r = r1 if i % 2 else r2; b.empat(*q, "kain", None, r); b.empat(*[np.array(p) - V(0, .012, 0) for p in (q[1], q[0], q[3], q[2])], "kain", None, np.array(r) * .6); b.empat((a, y - turun - .09, z1 + .01), (c, y - turun - .09, z1 + .01), q[1], q[0], "kain", None, np.array(r) * .9)
def perisai(b, p, r=.17, rona=(.7, .2, .15), n=(0, 0, 1)):
    n = sat(n); t = np.cross(V(0, 1, 0), n); R = np.stack([t, n, -V(0, 1, 0)], 1); p = np.asarray(p, float); b.tabung(r, r, .03, p, 14, KT, R, rona=rona); b.pipa([p - n * .02, p + n * .025], r + .008, 14, "besi", rona=(.8, .8, .85)); b.bola(r * .28, p + n * .02, "besi", 8, 5, rona=(1.0, .95, .85))
def peralatan(b):     # toko peralatan: papan, kanopi kain, perisai & perkakas
    w, d = 2.85, 1.7; dasar(b, w, d, .18); b.dinding(w, d, .15, 1.5, KT, rona=(.85, .72, .58)); b.rangka(w, d, .15, 1.52, n=(4, 2), silang=False, lubang=(("d", 2),)); b.pelana(w, d, 1.5, 1.3, "sirap", muka=KT, rm=(.85, .72, .58), rona=(.85, .78, .72), lekuk=.05)
    b.pintu((0, .02, d/2 + .02), batu=False); tenda_kain(b, -1.42, -.42, 1.36, d/2 + .02, d/2 + .52, (.36, .13, .10), (.66, .60, .48)); tenda_kain(b, .42, 1.42, 1.36, d/2 + .02, d/2 + .52, (.36, .13, .10), (.66, .60, .48))
    for sx in (-1, 1):
        for x in (.46, 1.38): b.balok((sx * x, 0, d/2 + .48), (sx * x, 1.08, d/2 + .48), .05)
        b.kotak((.86, .05, .3), (sx * .92, .5, d/2 + .26), KT, None, COK, bagi=0, serat=0); [b.kotak((.05, .48, .26), (sx * q, .24, d/2 + .26), KG, None, COK, bagi=0) for q in (.55, 1.29)]
    for i in range(3): perisai(b, (-1.2 + i * .29, .9, d/2 + .06), .13, [(.6, .16, .12), (.2, .32, .6), (.75, .6, .2)][i])
    for i in range(5): x = .6 + i * .16; b.balok((x, .56, d/2 + .3), (x, .56 + .42, d/2 + .08), .025); b.kotak((.06, .16, .015), (x, 1.02, d/2 + .06), "besi", None, (1.1, 1.1, 1.15), bagi=0)
    b.peti((-.95, .53, d/2 + .26), (.3, .16, .2)); b.tong((1.2, 0, d/2 + .75), .15, .36); b.cerobong((.9, 1.6, -.45), 1.6, .28); b.lentera((.42, 1.24, d/2 + .03)); b.jendela((w/2 + .01, .85, 0), (1, 0, 0)); b.jendela((-w/2 - .01, .85, 0), (-1, 0, 0)); b.jendela((w/2 + .02, 1.9, 0), (1, 0, 0), .26, .3, False)
def pandai_besi(b):   # bengkel tempa: separuh terbuka, tungku menyala
    w, d = 2.85, 1.75; dasar(b, w, d, .1, "kobel"); b.dinding(1.5, d - .1, .05, 1.42, "batu_dinding", c=(.65, 0), rona=(.85, .83, .82)); b.dinding(1.3, .1, .05, 1.42, "batu_dinding", c=(-.75, -d/2 + .08), rona=(.85, .83, .82)); b.dinding(.1, .8, .05, 1.42, "batu_dinding", c=(-w/2 + .06, -.42), rona=(.85, .83, .82))
    for x, z in ((-w/2 + .06, d/2 - .06), (-.12, d/2 - .06)): b.balok((x, .1, z), (x, 1.44, z), .11, rona=TUA)
    b.balok((-w/2, 1.44, d/2 - .06), (w/2, 1.44, d/2 - .06), .12, rona=TUA); b.pelana(w, d, 1.48, 1.2, "sirap", muka=KG, rm=TUA, rona=(.62, .58, .56), lumut=.25, lekuk=.06)
    b.pintu((0 + .0, .02, d/2 - .02), batu=False, tangga=0); b.jendela((.95, .82, d/2 - .04), (0, 0, 1), .34, .36, False, nyala=1)
    b.kotak((.62, .55, .5), (-.95, .3, -.5), "batu_bata", None, (.7, .62, .6), bagi=.3); b.kotak((.44, .06, .32), (-.95, .59, -.48), "polos", None, (1.2, .5, .15), 0, 2, bagi=0); b.tabung(.36, .17, .5, (-.95, 1.05, -.52), 4, "batu_bata", ry(math.pi/4), rona=(.6, .54, .52)); b.cerobong((-.95, 1.2, -.55), 2.0, .40, "batu_dinding")
    b.tabung(.14, .17, .3, (-.45, .22, .2), 9, "kulit_ek", rona=(1.3, 1.1, .9)); b.kotak((.34, .07, .13), (-.45, .47, .2), "besi", None, (.8, .8, .85), bagi=0, bev=.012); b.kotak((.14, .1, .09), (-.45, .40, .2), "besi", None, (.7, .7, .75), bagi=0); b.tabung(.035, .005, .16, (-.22, .47, .2), 7, "besi", putar((0, 0, 1), 1.5708), rona=(.8, .8, .85))
    for i in range(4): b.balok((-1.25 + i * .12, 1.0, -d/2 + .15), (-1.25 + i * .12, 1.3, -d/2 + .15), .02, lapis="besi")
    b.tong((-1.25, 0, .55), .15, .36); b.kayu_bakar((1.15, 0, d/2 + .1), 4); b.lentera((.45, 1.24, d/2 - .02)); b.info["bara"] = [-.95, .7, -.3]
def kuil(b):          # kuil desa: batu, jendela tinggi, menara lonceng di depan
    w, d = 2.4, 1.8; dasar(b, w + .1, d, .2, "batu_balok"); b.dinding(w, d - .2, .2, 1.62, "batu_balok", c=(0, -.1), rona=(1.02, 1.0, .95), am=.2); b.pelana(w, d - .2, 1.6, 1.35, "genteng", c=(0, -.1), muka="batu_balok", rm=(1.02, 1, .95), rona=(.72, .62, .60), lekuk=.02)
    for sx in (-1, 1):
        for x in (.62, 1.2): b.kotak((.16, 1.3, .22), (sx * x, .75, d/2 - .14), "batu_balok", None, (.95, .93, .9), .2, bagi=.4, bev=.02); b.kotak((.16, .16, .16), (sx * x, 1.44, d/2 - .18), "batu_balok", putar((1, 0, 0), .7), (.9, .88, .85), bagi=0)
        b.jendela((sx * .92, .95, d/2 - .19), (0, 0, 1), .22, .72, False); b.jendela((sx * (w/2 + .01), .95, 0), (sx, 0, 0), .22, .7, False)
    b.kotak((.98, 2.55, .74), (0, 1.35, d/2 - .33), "batu_balok", None, (1.05, 1.02, .97), .15, bagi=.45, bev=.03); b.kotak((1.08, .09, .84), (0, 2.62, d/2 - .33), "batu_balok", None, (.9, .88, .85), bagi=0, bev=.02)
    for sx in (-1, 1):
        for sz in (-1, 1): b.kotak((.15, .62, .15), (sx * .38, 2.96, d/2 - .33 + sz * .26), "batu_balok", None, (1, .98, .93), bagi=0, bev=.015)
    b.tabung(.78, .01, 1.25, (0, 3.9, d/2 - .33), 4, "genteng", ry(math.pi/4), rona=(.72, .62, .60)); b.tabung(.16, .07, .22, (0, 2.95, d/2 - .33), 10, "besi", rona=(1.5, 1.15, .5)); b.tabung(.02, .012, .4, (0, 4.6, d/2 - .33), 6, "besi", rona=(1.4, 1.1, .5)); b.bola(.05, (0, 4.72, d/2 - .33), "besi", 8, 5, rona=(1.5, 1.2, .5))
    b.pintu((0, .02, d/2 + .06), rona=(.9, .72, .55), tangga=2); z = d/2 + .045; b.tabung(.19, .19, .03, (0, 1.88, z), 14, "polos", putar((1, 0, 0), 1.5708), rona=(.35, .30, .5), nyala=1); b.pipa([(0, 1.88, z - .01), (0, 1.88, z + .04)], .215, 14, "batu_balok", rona=(.9, .88, .85))
    for a in range(4): q = putar((0, 0, 1), a * math.pi/4) @ V(.19, 0, 0); b.balok(V(0, 1.88, z + .02) - q, V(0, 1.88, z + .02) + q, .022, lapis="batu_balok", rona=(.9, .88, .85))
    b.lentera((.5, 1.2, d/2 + .05)); b.lentera((-.5, 1.2, d/2 + .05))
def bangsawan(b):     # rumah bangsawan: tiga lantai, sudut batu, atap batu tulis biru, balkon
    w, d = 2.7, 1.75; dasar(b, w, d, .22, "batu_balok"); b.dinding(w, d, .2, 1.42, "batu_balok", rona=(1.05, 1.02, .98)); b.dinding(w, d, 1.42, 3.3, "plester", rona=(1.05, .96, .86)); b.kotak((w + .1, .09, d + .1), (0, 1.44, 0), "batu_balok", None, (.9, .88, .86), bagi=.6, bev=.015); b.kotak((w + .12, .1, d + .12), (0, 3.3, 0), "batu_balok", None, (.9, .88, .86), bagi=.6, bev=.015)
    for sx in (-1, 1):
        for i in range(12): b.kotak((.2 if i % 2 else .13, .15, .2 if i % 2 == 0 else .13), (sx * (w/2 - .05), 1.57 + i * .15, d/2 - .05), "batu_balok", None, np.array((.95, .92, .88)) * b.rg.uniform(.9, 1.08), bagi=0, bev=.012)
    b.pelana(w, d, 3.34, 1.35, "sirap", muka="plester", rm=(1.05, .96, .86), rona=(.55, .66, .85), lekuk=.02, lumut=.1); b.pintu((0, .02, d/2 + .02), w=.62, rona=(.75, .45, .4), tangga=2)
    for y, h in ((.86, .46), (2.0, .56), (2.85, .44)):
        for x in (-.88, .88): b.jendela((x, y, d/2 + .01), (0, 0, 1), .36, h, y > 1, y > 2.5, (.42, .5, .75))
        for sx in (-1, 1): b.jendela((sx * (w/2 + .01), y, 0), (sx, 0, 0), .34, h, y > 1, False, (.42, .5, .75))
    b.jendela((0, 2.85, d/2 + .01), (0, 0, 1), .36, .44, True, False, (.42, .5, .75)); b.kotak((1.1, .08, .42), (0, 1.52, d/2 + .2), "batu_balok", None, (.95, .92, .9), bagi=.4, bev=.015); b.jendela((0, 1.98, d/2 + .01), (0, 0, 1), .44, .7, False)
    for i in range(8): b.tabung(.02, .028, .3, (-.49 + i * .14, 1.7, d/2 + .37), 6, "batu_balok"); 
    b.balok((-.54, 1.86, d/2 + .37), (.54, 1.86, d/2 + .37), .06, lapis="batu_balok", rona=(1, .97, .93))
    for sx in (-1, 1): b.kotak((.09, .26, .3), (sx * .42, 1.36, d/2 + .14), "batu_balok", None, (.9, .88, .85), bagi=0); b.kain((sx * .42 - .13, 1.3, d/2 + .22), (sx * .42 + .13, 1.3, d/2 + .22), .01, (.3, .2, .5)) if False else None
    b.cerobong((.95, 3.6, -.45), 1.5, .3, "batu_bata"); b.cerobong((-.95, 3.6, -.45), 1.5, .3, "batu_bata", False); b.lentera((.5, 1.18, d/2 + .03)); b.lentera((-.5, 1.18, d/2 + .03)); b.tabung(.025, .01, .7, (0, 4.95, 0), 6, "besi", rona=(1.4, 1.1, .5))
def lumbung(b):       # kincir angin batu dengan lumbung papan
    b.dinding(2.7, 1.5, .05, 1.0, KT, c=(0, .05), rona=(.92, .78, .62)); dasar(b, 2.75, 1.55, .12); b.pelana(2.7, 1.5, 1.0, .72, "jerami", c=(0, .05), tebal=.16, juntai=.18, sorong=.12, muka=KT, rm=(.92, .78, .62), papan=False, lekuk=.05); n = 14
    b.pipa([(0, y, -.12) for y in (0, .5, 1.2, 2.0, 2.8, 3.3)], [.96, .92, .84, .76, .69, .66], n, "batu_dinding", rona=(1.08, 1.04, .96), a=[.6, .5, .3, .15, .1, .05]); b.kotak((1.5, .1, 1.5), (0, 3.32, -.12), KG, None, COK, bagi=.5)
    b.pipa([(0, 3.36, -.12), (0, 3.62, -.12), (0, 4.0, -.12), (0, 4.28, -.12), (0, 4.40, -.12)], [.80, .74, .52, .24, .02], n, "sirap", rona=(.9, .82, .74), a=.2)
    for y, a in ((1.7, 0), (2.6, 0), (2.1, 1.5), (2.1, -1.5)): q = ry(a) @ V(0, 0, 1); r = np.interp(y, [0, 3.3], [.96, .66]); b.jendela(V(0, y, -.12) + q * (r - .02), q, .26, .36, False)
    b.pintu((0, .02, .83), w=.62, batu=False, rona=(.95, .75, .55)); b.balok((0, 3.78, .4), (0, 3.78, 1.02), .13); b.info["baling"] = [0, 3.78, 1.04]; b.lentera((.45, 1.18, .82)); b.karung((-.85, 0, 1.0)); b.karung((-1.1, 0, .98), .16); b.karung((-.97, .24, .96), .15); b.kotak((.8, .4, .5), (1.0, .2, 1.0), "jerami", None, (1.15, 1.05, .8), bagi=.3, bev=.04)
def markas(b):        # markas penjaga: menara batu bergigi, panji merah
    w, d = 2.8, 1.75; dasar(b, w, d, .2, "batu_balok"); b.dinding(w, d, .15, 1.95, "batu_dinding", rona=(.98, .96, .94), am=.15); b.kotak((w + .16, .1, d + .16), (0, 1.98, 0), "batu_balok", None, (.88, .86, .84), bagi=.6, bev=.015); b.kotak((w + .1, .06, d + .1), (0, 2.03, 0), KG, None, COK, bagi=.7)
    for i in range(8):
        for sz in (-1, 1): b.kotak((.2, .28, .13), ((i / 7 - .5) * (w - .05), 2.2, sz * (d/2 + .0)), "batu_dinding", None, (.98, .96, .94), .3, bagi=0, bev=.012)
    for i in range(5):
        for sx in (-1, 1): b.kotak((.13, .28, .2), (sx * (w/2), 2.2, (i / 4 - .5) * (d - .1)), "batu_dinding", None, (.98, .96, .94), .3, bagi=0, bev=.012)
    b.kotak((1.0, 1.6, 1.0), (-.8, 2.8, -.2), "batu_dinding", None, (1, .98, .95), .1, bagi=.45); b.pelana(1.0, 1.0, 3.6, .85, "genteng", c=(-.8, -.2), muka="papan", rm=(.8, .7, .6), juntai=.16, sorong=.16, rona=(.8, .7, .68)); b.jendela((-.8, 3.1, .31), (0, 0, 1), .26, .36, False)
    b.pintu((0, .02, d/2 + .02), w=.64, rona=(.8, .6, .45), tangga=2)
    for x in (-.95, .95): b.jendela((x, 1.0, d/2 + .01), (0, 0, 1), .2, .5, False); b.balok((x - .2, 1.86, d/2 + .06), (x + .2, 1.86, d/2 + .06), .03, lapis="besi"); 
    for x in (-.52, .52): b.kain((x - .14, 1.86, d/2 + .05), (x + .14, 1.86, d/2 + .05), .72, (.55, .10, .08))
    for sx in (-1, 1): b.jendela((sx * (w/2 + .01), 1.0, 0), (sx, 0, 0), .2, .5, False)
    b.lentera((.36, 1.3, d/2 + .06)); b.lentera((-.36, 1.3, d/2 + .06)); b.balok((.75, 2.0, 0), (.75, 3.5, 0), .05); b.kain((.78, 3.45, 0), (1.35, 3.40, .05), .42, (.6, .11, .09)); [b.balok((1.0 + i * .1, 0, d/2 + .22), (1.0 + i * .1, 1.15, d/2 + .06), .025) for i in range(4)]; [b.tabung(.028, 0.0, .13, (1.0 + i * .1, 1.2, d/2 + .055), 5, "besi", rona=(1.1, 1.1, 1.15)) for i in range(4)]
def penginapan(b):    # penginapan dua lantai berbalkon kayu, genteng
    w, d = 2.9, 1.7; dasar(b, w, d, .18); b.dinding(w, d, .15, 1.3, "batu_bata", rona=(1.05, .95, .88), am=.1); b.dinding(w, d, 1.3, 2.35, "plester", rona=(1.05, 1.0, .9)); b.rangka(w, d, 1.28, 2.38, n=(5, 2), silang=True); b.kotak((w + .1, .07, .55), (0, 1.32, d/2 + .22), KT, None, COK, bagi=.5, serat=0)
    b.pelana(w + .1, d + .7, 2.36, 1.45, "genteng", c=(0, .14), muka="plester", rm=(1.05, 1, .9), rona=(.92, .82, .78), juntai=.14, lekuk=.04, lumut=.3)
    for x in (-1.42, -.62, .62, 1.42): b.balok((x, 0, d/2 + .44), (x, 2.4, d/2 + .44), .085)
    b.balok((-1.45, 1.72, d/2 + .44), (1.45, 1.72, d/2 + .44), .06); b.balok((-1.5, 2.36, d/2 + .44), (1.5, 2.36, d/2 + .44), .09); [b.balok((-1.36 + i * .17, 1.36, d/2 + .44), (-1.36 + i * .17, 1.7, d/2 + .44), .03) for i in range(17)]
    b.pintu((0, .02, d/2 + .02), w=.6, rona=(.7, .85, .95)); [b.jendela((x, .8, d/2 + .01), (0, 0, 1), .4, .44, True, False, (.45, .62, .75)) for x in (-.95, .95)]; [b.jendela((x, 1.86, d/2 + .01), (0, 0, 1), .34, .5, False) for x in (-1.0, -.35, .35, 1.0)]; [b.jendela((sx * (w/2 + .01), y, 0), (sx, 0, 0), .34, .44) for sx in (-1, 1) for y in (.8, 1.84)]
    b.cerobong((-1.0, 2.6, -.4), 1.75, .32); b.lentera((-.5, 1.18, d/2 + .03)); b.lentera((.62, 1.2, d/2 + .48)); b.tong((1.2, 0, d/2 + .2), .15, .4); b.kotak((.7, .06, .22), (-1.0, .32, d/2 + .24), KT, None, COK, bagi=0, serat=0); [b.kotak((.05, .3, .2), (x, .16, d/2 + .24), KG, None, COK, bagi=0) for x in (-1.28, -.72)]
def rumah_pemain(b):  # rumah petualang: batu lumut & jerami, taman bunga, sulur
    w, d = 2.7, 1.75; dasar(b, w, d, .2, "batu_lumut"); b.dinding(w, d, .18, 1.36, "batu_dinding", rona=(1.08, 1.04, .96), am=.3); b.pelana(w, d, 1.36, 1.5, "jerami", tebal=.22, juntai=.28, sorong=.2, muka="papan", rm=(1, .88, .72), lekuk=.08, papan=False, rona=(1.1, 1.04, .92)); b.pintu((0, .02, d/2 + .02), rona=(.55, .75, .5))
    b.kotak((.62, .5, .5), (0, 1.86, d/2 - .22), "papan", None, (1, .88, .72), bagi=0, serat=1); b.pelana(.5, .66, 2.08, .42, "jerami", c=(0, d/2 - .16), sumbu="z", tebal=.13, juntai=.12, sorong=.12, lekuk=0, muka="papan", rm=(1, .88, .72), papan=False, rona=(1.1, 1.04, .92)); b.jendela((0, 1.88, d/2 + .04), (0, 0, 1), .3, .3, False)
    for x in (-.88, .88): b.jendela((x, .8, d/2 + .01), (0, 0, 1), .38, .42, True, True, (.5, .72, .45))
    b.jendela((w/2 + .01, .8, 0), (1, 0, 0)); b.jendela((-w/2 - .01, .8, 0), (-1, 0, 0)); b.cerobong((.95, .3, -.55), 2.8, .38, "batu_dinding"); b.lentera((.46, 1.24, d/2 + .03)); [b.bola(.10 + .05 * b.rg.random(), (-1.3 + b.rg.uniform(-.06, .1), .15 + i * .14, d/2 + .06), "lumut", 7, 5, derau=.2, benih=i, rona=(1.1, 1.15, 1)) for i in range(8)]; b.kayu_bakar((1.1, 0, d/2 + .22), 4)
def aula(b):          # aula pelatihan: balai panjang beratap sirap melengkung, ukiran, perisai
    w, d = 2.95, 1.8; dasar(b, w, d, .3, "batu_balok"); b.dinding(w, d, .28, 1.5, "papan_gelap", rona=(1.0, .88, .74)); b.rangka(w, d, .28, 1.54, n=(6, 3), silang=False, t=.11, rona=TUA, lubang=(("d", 3),)); b.pelana(w, d, 1.5, 1.95, "sirap", muka="papan_gelap", rm=(1, .88, .74), rona=(.82, .72, .64), juntai=.3, sorong=.24, lekuk=.10, lekung=.10, lumut=.5)
    b.pelana(.7, 1.1, 1.42, 1.0, "sirap", c=(0, d/2 + .12), sumbu="z", muka="papan_gelap", rm=(1, .88, .74), rona=(.82, .72, .64), juntai=.14, sorong=.16, lekuk=0, lekung=.06)
    for sx in (-1, 1):
        b.balok((sx * .46, 0, d/2 + .42), (sx * .46, 1.44, d/2 + .42), .13, rona=TUA); b.pipa([(sx * (w/2 + .2), 3.3, 0), (sx * (w/2 + .42), 3.62, 0), (sx * (w/2 + .40), 3.86, 0), (sx * (w/2 + .24), 3.92, 0)], [.08, .065, .05, .03], 7, KG, rona=TUA, tutup=True)
        for x, r in ((.78, (.6, .14, .1)), (1.16, (.2, .3, .5))): perisai(b, (sx * x, 1.02, d/2 + .07), .165, r)
        b.jendela((sx * (w/2 + .01), .95, .35), (sx, 0, 0), .24, .4, False); b.jendela((sx * (w/2 + .01), .95, -.35), (sx, 0, 0), .24, .4, False); b.lentera((sx * .46, 1.24, d/2 + .50))
    b.pintu((0, .02, d/2 + .03), w=.68, h=1.16, batu=False, rona=(.8, .6, .45), tangga=2)
def kepala_suku(b):   # griya kepala desa 5x3: balai batu-kayu, sayap depan, panji
    w, d = 4.7, 2.3; z = -.2; b.kotak((w + .1, .6, d + .1), (0, .0, z), "batu_balok", None, (.98, .95, .92), .3, bagi=.5, bev=.03); b.kotak((w, 1.2, d), (0, .85, z), "batu_dinding", None, (1.05, 1.02, .96), .1, bagi=.5, buang="b"); b.kotak((w + .2, 1.15, d + .2), (0, 2.02, z), "plester", None, (1.06, .98, .84), bagi=.5); 
    B0 = b.rangka; B0(w + .2, d + .2, 1.42, 2.62, c=(0, z), n=(8, 4)); b.pelana(w + .2, d + .2, 2.6, 1.75, "genteng", c=(0, z), muka="plester", rm=(1.06, .98, .84), rona=(.85, .68, .64), lekuk=.05, juntai=.24, lumut=.3)
    b.kotak((1.7, 2.45, .7), (0, 1.38, d/2 + z + .28), "batu_balok", None, (1.06, 1.03, .97), .1, bagi=.45, bev=.03); b.pelana(1.1, 1.7, 2.6, 1.35, "genteng", c=(0, d/2 + z + .12), sumbu="z", muka="plester", rm=(1.06, .98, .84), rona=(.85, .68, .64), lekuk=0, juntai=.18, sorong=.2, lumut=.25); zz = d/2 + z + .64
    b.pintu((0, .02, zz + .01), w=.8, h=1.25, rona=(.85, .6, .42), tangga=3); b.jendela((0, 2.2, zz), (0, 0, 1), .6, .55, False); b.jendela((0, 3.05, zz + .02), (0, 0, 1), .3, .34, False)
    for sx in (-1, 1):
        for x in (1.25, 1.95): b.jendela((sx * x, .92, d/2 + z + .01), (0, 0, 1), .4, .5, False); b.jendela((sx * x, 2.06, d/2 + z + .11), (0, 0, 1), .38, .5, True, True, (.35, .5, .38))
        b.jendela((sx * (w/2 + .11), 2.06, z), (sx, 0, 0), .4, .5); b.jendela((sx * (w/2 + .01), .92, z), (sx, 0, 0), .4, .5, False); b.balok((sx * .68 - .2, 2.35, zz + .05), (sx * .68 + .2, 2.35, zz + .05), .03, lapis="besi"); b.kain((sx * .68 - .15, 2.35, zz + .02), (sx * .68 + .15, 2.35, zz + .02), 1.05, (.16, .34, .18)); b.lentera((sx * .58, 1.35, zz + .01)); b.kotak((.3, .5, .3), (sx * 1.05, .25, zz + .15), "batu_balok", None, (.95, .92, .9), .4, bagi=0, bev=.02); b.bola(.2, (sx * 1.05, .62, zz + .15), "lumut", 9, 6, derau=.12, rona=(1.1, 1.15, 1))
        b.cerobong((sx * 1.7, 3.0, z - .6), 1.8, .38, "batu_dinding", sx > 0)
SEMUA = dict(rumah_a=rumah_a, rumah_b=rumah_b, rumah_c=rumah_c, toko=toko, dapur=dapur, rumah_sakit=rumah_sakit, peralatan=peralatan, pandai_besi=pandai_besi, kuil=kuil, bangsawan=bangsawan, lumbung=lumbung, markas=markas, penginapan=penginapan, rumah_pemain=rumah_pemain, aula=aula, kepala_suku=kepala_suku)
if __name__ == "__main__":
    fj = f"{OUT}/bangunan.json"; INFO.update(json.load(open(fj)) if os.path.exists(fj) else {})
    for i, (n, f) in enumerate(SEMUA.items()):
        if PILIH and n not in PILIH: continue
        b = B(100 + i); f(b); b.selesai(n)
    json.dump(INFO, open(fj, "w"))
