"""Lukisan tiap lapisan tekstur busana (dari badan pria)."""
from perlengkapan import *
import lukis
from scipy.ndimage import gaussian_filter

BAJA2, HITAM = (.52, .53, .56), (.16, .15, .19)


def lokal(K_, petak):
    """Koordinat setempat (m) dalam petak panel: u dari kiri, v dari atas; + ukuran petak."""
    uk = K_.uk; yy, xx = np.mgrid[0:uk, 0:uk]; a, b, W_m, H_m = (np.zeros((uk, uk), "f4") for _ in range(4)); no = np.full((uk, uk), -1)
    for i, (n, X, Y, w, h, W, H, mt, info) in enumerate(petak):
        s = (slice(Y, Y + h), slice(X, X + w)); a[s] = (xx[s] - X) / w * W; b[s] = (yy[s] - Y) / h * H; W_m[s], H_m[s] = W, H; no[s] = i
    return a, b, W_m, H_m, no


def lamela_(K_, m, a, b, warna=(.40, .13, .10), logam=False, lw=.021, lh=.034):
    """Kepingan persegi panjang bertumpuk, diikat tali."""
    r = np.floor(b / lh); x = a / lw + .5 * (r % 2); c = np.floor(x); fx, fy = x - c, b / lh - r
    d = np.minimum(np.minimum(fx, 1 - fx) * lw, np.minimum(fy, 1 - fy) * lh); acak = lukis._L[(c.astype(int) * 7) % 48, (r.astype(int) * 13) % 48, 3]
    h = .0030 * fy + .0016 * np.clip(d / .003, 0, 1); p = K_.pos; g = bising(p, 200, 3, 81); lb = bising(p, 12, 3, 83); sela = np.clip(1 - K_.ao * 1.1, 0, 1)
    L = (1 + .18 * (acak - .5) + .08 * g + .12 * lb) * (1 - .62 * np.exp(-(d / .0011) ** 2)) * (.80 + .28 * fy) * (1 - .5 * sela) + .22 * np.exp(-((d - .0022) / .0009) ** 2)
    K_.isi_(m, np.clip(L[..., None] * np.array(warna), .02, 1), .42 + .1 * g, 1.0 if logam else .15, 0, h)
    for ty in (.22, .78):
        k = np.exp(-(((fx - .5) * lw) / .0035) ** 2) * np.exp(-(((fy - ty) * lh) / .0020) ** 2); k = np.where(m, np.clip(k * 1.6, 0, 1), 0); K_.tempel(k, np.array([.50, .40, .24]), .85); K_.h += .0012 * k


def bulu_burung(K_, m, a, b, W_m, H_m, warna=None):
    """Bulu sayap: tulang tengah + duri miring; bertopeng warna bila warna None."""
    x = a / np.maximum(W_m, 1e-6) - .5; y = b / np.maximum(H_m, 1e-6)
    s = np.sin((np.abs(x) * 1.5 + y * 2.2) * 2 * np.pi * 26 * np.maximum(H_m, .05) / .3); q = np.exp(-(x / .035) ** 2); g = bising(K_.pos, 90, 3, 91)
    L = 1.0 + .07 * s + .10 * g - .22 * np.clip(y - .7, 0, 1) * (warna is None) - .25 * np.exp(-((np.abs(x) - .5) / .06) ** 2) + .1 * q; L *= .75 + .25 * K_.ao
    base = np.array([.5, .5, .5] if warna is None else warna); K_.isi_(m, np.clip(L[..., None] * base, 0, 1), .72, 0, 1.0 if warna is None else 0, .0003 * s + .0012 * q)


def bahan(K_, petak=None):
    """Bahan baku menurut nama."""
    P_ = petak or []; a, b, Wm, Hm, no = lokal(K_, P_) if P_ else (None,) * 5; p = K_.pos
    for n in K_.nm:
        m = K_.m(n)
        if n == "baja": K_.baja(m, topeng=1.0, kusam=.40)
        elif n == "baja2": K_.baja(m, BAJA2, 0.0, .42); K_.rgb[m] *= .95
        elif n == "baja_hitam": K_.baja(m, HITAM, 0.0, .45); K_.rgb[m] = K_.rgb[m] * np.array([.42, .36, .55])
        elif n in ("emas", "perak"):
            K_.baja(m, EMAS if n == "emas" else (.84, .86, .90), 0.0, .30, penyok=.0003, goresan=.5); K_.rgb[m] = np.clip(K_.rgb[m] * (1.45 if n == "emas" else 1.35), 0, 1)
        elif n == "kulit": K_.kulit(m, topeng=1.0)
        elif n == "kulit2": K_.kulit(m, KULIT_G)
        elif n == "kain": K_.kain(m)
        elif n == "kain_t": K_.kain(m, wol=.6)
        elif n == "rantai": K_.rantai(m)
        elif n == "bulu": K_.bulu(m)
        elif n == "kayu": K_.kayu(m, (.44, .30, .18))
        elif n == "kayu_gelap": K_.kayu(m, (.22, .14, .10))
        elif n == "kristal":
            g = bising(p, 60, 4, 101); f = np.abs(bising(p, 45, 2, 103)); L = .52 + .22 * g + .30 * np.exp(-(f / .05) ** 2); K_.isi_(m, np.repeat(np.clip(L, .1, 1)[..., None], 3, -1), .12, 0, 1.0, .0006 * g); K_.pd[m] = 1
        elif n == "lilit":
            s = np.sin((b * 1.0 + a * .35) / .0075 * 2 * np.pi); K_.kulit(m, KULIT_G, jahit=False); K_.h[m] += (.0014 * np.abs(s) ** .6)[m]; K_.rgb[m] *= (.55 + .55 * np.abs(s) ** .5)[m][:, None]
        elif n == "tali": K_.isi_(m, np.array([.80, .76, .66]), .8)
        elif n == "jumbai": K_.bulu(m, (.62, .12, .10))
        elif n == "bulu_jambul": K_.bulu(m, (.62, .10, .09)); K_.rgb[m] *= (.75 + .5 * np.clip(1 - b / np.maximum(Hm, 1e-5), 0, 1))[m][:, None]
        elif n == "sayap": bulu_burung(K_, m, a, b, Wm, Hm)
        elif n == "sayap_merah": bulu_burung(K_, m, a, b, Wm, Hm, (.70, .14, .10))
        elif n == "jerami":
            s = np.sin(b / .010 * 2 * np.pi); t = np.sin((a + .5 * b) / .004 * 2 * np.pi) * np.sign(s); g = bising(p, 150, 3, 111); K_.isi_(m, np.clip((1 + .16 * s + .10 * t + .20 * g - .4 * (1 - K_.ao))[..., None] * np.array([.78, .62, .34]), 0, 1), .85, 0, 0, .0010 * s + .0006 * t)
        elif n in ("papan", "papan_b"):
            K_.kayu(m, (.40, .27, .16), 1); lb = .058; x = p[..., 0] * .8 + p[..., 2] * .6 if n == "papan_b" else a; q = (x / lb) % 1; d = np.minimum(q, 1 - q) * lb; ac = lukis._L[(np.floor(x / lb).astype(int) * 5) % 48, 7, 9]
            if n == "papan_b":
                K_.rgb[m] = K_.rgb[m] * np.array([.50, .46, .44]); t = K_.tepi; bb = np.clip((.022 - t) / .002, 0, 1) * m; K_.tempel(bb, np.array([.42, .44, .47]) * (1 + .15 * bising(p, 60, 3, 5))[..., None], .42, 1.0)      # bingkai baja
                y_ = b - Hm * .5; tl = np.maximum(np.exp(-((y_ - .07) / .013) ** 4), np.exp(-((y_ + .07) / .013) ** 4)) * (t > .03) * m; K_.tempel(np.clip(tl, 0, 1), np.array([.46, .31, .19]), .7); K_.h += .004 * tl       # tali pegangan
            K_.rgb[m] *= ((.82 + .4 * ac) * (1 - .75 * np.exp(-(d / .0016) ** 2)))[m][:, None]; K_.h[m] -= (.003 * np.exp(-(d / .0018) ** 2))[m]
        elif n == "tameng": K_.baja(m, topeng=1.0, kusam=.42)
        elif n == "rantai_perak":
            s = np.abs(np.sin(b / .0095 * np.pi)); K_.baja(m, (.9, .9, .92), 1.0, .28, bibir=False); K_.h[m] += (.0016 * s)[m]; K_.rgb[m] *= (.35 + .8 * s)[m][:, None]
        elif n == "lamela": lamela_(K_, m, a, b)
        elif n in ("sisik", "selaput"):
            g = bising(p, 30, 4, 121); f = np.abs(bising(p, 38, 2, 123)); L = (1 + .30 * g - .5 * np.exp(-(f / .08) ** 2)) * (.6 + .4 * K_.ao)
            if n == "selaput":
                x = a / np.maximum(Wm, 1e-5); y = b / np.maximum(Hm, 1e-5); L = L * (.62 + .5 * np.sin(np.pi * x)) * (1.1 - .35 * y)
            K_.isi_(m, np.clip(L[..., None] * .5, .03, 1), .62, 0, 1.0, .0016 * g - .001 * np.exp(-(f / .1) ** 2))
        else: raise SystemExit("bahan tidak dikenal " + n)


def permata_warna(K_, *_): pass


def bintang(K_, m, titik, r, warna, pendar=False):
    """Bintang bersulam empat sudut pada piksel (x, y)."""
    for x, y in titik:
        xi, yi = int(x), int(y)
        if not (0 <= xi < K_.uk and 0 <= yi < K_.uk and m[yi, xi]): continue
        R = r / K_.mpt[yi, xi]; n = int(R) + 2; y0, y1, x0, x1 = max(yi - n, 0), min(yi + n, K_.uk), max(xi - n, 0), min(xi + n, K_.uk); Y, X = np.mgrid[y0:y1, x0:x1]; u_, v_ = np.abs(X - x) / R, np.abs(Y - y) / R
        k = np.clip((1 - (u_ ** .55 + v_ ** .55)) * 6, 0, 1); s = (slice(y0, y1), slice(x0, x1))
        K_.rgb[s] = K_.rgb[s] * (1 - k[..., None]) + np.array(warna) * k[..., None]; K_.topeng[s] *= 1 - k; K_.kasar[s] = K_.kasar[s] * (1 - k) + .4 * k; K_.logam[s] = np.maximum(K_.logam[s], .8 * k); K_.h[s] += .0009 * k


def sulur(K_, m, jarak, lebar, warna, logam=.8):
    """Pita bersulam ombak & titik mengikuti tepi."""
    t = K_.tepi; gy, gx = np.gradient(gaussian_filter(t, 2)); yy, xx = np.mgrid[0:K_.uk, 0:K_.uk]; s = (-gy * xx + gx * yy) / (np.hypot(gx, gy) + 1e-9) * K_.mpt
    c = jarak + lebar / 2; o = np.abs(t - c - lebar * .26 * np.sin(s / .022 * 2 * np.pi)); k = np.exp(-(o / .0016) ** 2) + np.exp(-((np.abs(t - c) - lebar / 2) / .0014) ** 2)
    o2 = np.hypot((s / .022 % 1 - .25) * .022, t - c + lebar * .10); k = np.clip(k + np.exp(-(o2 / .0026) ** 2), 0, 1) * m
    K_.tempel(k, np.array(warna) * (.85 + .2 * bising(K_.pos, 300, 2, 5))[..., None], .42, logam); K_.h += .0008 * k


def L(nama, dari, f=None): LAPIS[nama] = (f or (lambda K_, pt, U: bahan(K_, pt)), dari, 1024)


# --- dalam ---
def _(K_, pt, U): K_.kain(K_.isi, lipat=1.1)
L("k_linen", "kemeja", _)
def _(K_, pt, U): K_.kain(K_.isi, lipat=.4); K_.tikar(K_.isi)
L("k_gambeson", "kemeja", _)
def _(K_, pt, U):
    K_.rantai(K_.isi); m = K_.isi & (K_.tepi < .014); K_.kulit(m, KULIT_G, jahit=False)
L("k_rantai", "kemeja", _)
def _(K_, pt, U): K_.kain(K_.isi, lipat=1.3, kasar=.9)
L("c_kain", "celana", _)
def _(K_, pt, U): K_.kulit(K_.isi, topeng=1.0)
L("c_kulit", "celana", _)
def _(K_, pt, U):
    K_.kain(K_.isi, lipat=1.0); kn = U.b.kepala["lowerleg.l"][1]; p = K_.pos; m = K_.isi & (np.abs(p[..., 1] - kn - .01) < .10) & (p[..., 2] > -.02)
    K_.tikar(m, s=.030, dalam=.005); d = np.abs(np.abs(p[..., 1] - kn - .01) - .10); K_.rgb *= (1 - .45 * np.exp(-(d / .003) ** 2) * K_.isi)[..., None]; K_.rgb[m] *= .82
L("c_tempur", "celana", _)
def _(K_, pt, U):
    K_.kain(K_.isi, lipat=.9); sulur(K_, K_.isi, .010, .026, (.74, .60, .34), .3)
L("t_kain", "tunik", _)
L("rp_kain", "rok_panjang", lambda K_, pt, U: K_.kain(K_.isi, lipat=1.0, wol=.3))
def _(K_, pt, U):
    K_.kain(K_.isi, lipat=1.2, wol=.35); s = U.s; k = np.clip((.075 * s - K_.pos[..., 1]) / .002, 0, 1) * np.clip((K_.pos[..., 1] - .028 * s) / .002, 0, 1)
    K_.tempel(k * K_.isi * .9, np.array([.80, .62, .28]) * (.8 + .25 * np.sin(np.arctan2(K_.pos[..., 0], K_.pos[..., 2]) * 60))[..., None], .5, .6)
L("j_kain", "jubah_badan", _)
def _(K_, pt, U):
    LAPIS["j_kain"][0](K_, pt, U); rg = np.random.default_rng(5); yy, xx = np.nonzero(K_.isi & (K_.pos[..., 1] < U.ypg)); i = rg.choice(len(yy), 60, replace=False); bintang(K_, K_.isi, list(zip(xx[i], yy[i])), .017, (.93, .80, .42))
    yy, xx = np.nonzero(K_.isi & (K_.pos[..., 1] >= U.ypg)); i = rg.choice(len(yy), 34, replace=False); bintang(K_, K_.isi, list(zip(xx[i], yy[i])), .012, (.93, .80, .42))
L("j_bintang", "jubah_badan", _)


# --- kaki & tangan ---
def _sepatu(K_, pt, U):
    K_.kulit(K_.isi, topeng=1.0, usang=1.1); p = K_.pos; s = U.s
    sol = K_.isi & (p[..., 1] < .016 * s); K_.kulit(sol, (.16, .11, .08), jahit=False); g = np.exp(-((p[..., 1] - .020 * s) / .0022) ** 2) * K_.isi; K_.rgb *= (1 - .55 * g)[..., None]; K_.h -= .0015 * g
    an = U.b.kepala["foot.l"]; tl = K_.isi & (np.abs(np.abs(p[..., 0]) - abs(an[0]) - .004) < .020 * s) & (p[..., 2] > an[2]) & (p[..., 1] > .055 * s) & (p[..., 1] < an[1] + .30 * s)
    w = np.abs(np.sin((p[..., 1] * 1.0 + np.abs(np.abs(p[..., 0]) - abs(an[0])) * .8 - p[..., 2] * .8) / .017 * np.pi)); k = np.clip((w - .90) * 14, 0, 1) * tl; K_.tempel(k, np.array([.20, .14, .10]), .8); K_.h += .0022 * k
L("sr_kulit", "sepatu_rendah", _sepatu)
L("st_kulit", "sepatu_tinggi", _sepatu)
def _(K_, pt, U):
    K_.baja(K_.isi, topeng=1.0, kusam=.42, bibir=False); p = K_.pos; an = U.b.kepala["foot.l"]; s = U.s
    q = np.where(p[..., 1] > an[1] + .03 * s, 9, (p[..., 2] - an[2] - p[..., 1] * .5) / (.026 * s)); f = q - np.floor(q); st = (q > 0) & (q < 9)
    K_.h += np.where(st, .0030 * (1 - f), 0) * K_.isi; K_.rgb *= (1 - .55 * st * np.exp(-(np.minimum(f, 1 - f) / .07) ** 2))[..., None]
    for y in (an[1] + .035 * s, an[1] + .070 * s): g = np.exp(-((p[..., 1] - y) / .002) ** 2) * K_.isi; K_.h -= .002 * g; K_.rgb *= (1 - .5 * g)[..., None]
    sol = K_.isi & (p[..., 1] < .012 * s); K_.kulit(sol, (.14, .10, .08), jahit=False)
L("st_besi", "sepatu_tinggi", _)
def _(K_, pt, U):
    K_.baja(K_.isi, (.60, .62, .66), 1.0, .34, bibir=False); p = K_.pos; an = U.b.kepala["foot.l"]; s = U.s; q = (p[..., 2] - an[2] + .02 + (p[..., 1] - .05) * .55) / (.030 * s); q = np.where(p[..., 1] > an[1] + .035 * s, 20 + (p[..., 1] - an[1]) / (.034 * s), q); f = q - np.floor(q)
    K_.h += .0045 * (1 - f) * K_.isi; K_.rgb *= (.86 + .20 * (1 - f))[..., None]; g = np.exp(-(np.minimum(f, 1 - f) / .075) ** 2) * K_.isi; K_.rgb *= (1 - .72 * g)[..., None]; e = np.exp(-((f - .16) / .05) ** 2) * K_.isi; K_.rgb = np.clip(K_.rgb * (1 + .35 * e)[..., None], 0, 1)
    sol = K_.isi & (p[..., 1] < .010 * s); K_.kulit(sol, (.10, .08, .07), jahit=False)
L("sr_besi", "sepatu_rendah", _)
L("sg_kulit", "sarung", lambda K_, pt, U: K_.kulit(K_.isi, topeng=1.0, tebal=.7))
def _jari(K_, U, langkah):
    b = U.b; p = K_.pos.copy(); p[..., 0] = np.abs(p[..., 0]); H, M = b.kepala["hand.l"], b.ujung["mid2.l"]; ax = u(M - H); return ((p - H) @ ax) / langkah
def _(K_, pt, U):
    K_.kulit(K_.isi, KULIT_G, jahit=False); t = -U.b.telapak("l"); n = K_.n.copy(); n[..., 0] *= np.sign(K_.pos[..., 0] + 1e-9); m = K_.isi & ((n @ t) > .10); q = _jari(K_, U, .0165); f = q - np.floor(q)
    K_.baja(m, topeng=1.0, kusam=.40, bibir=False); K_.h[m] += (.0024 * (1 - f))[m]; K_.rgb[m] *= (1 - .6 * np.exp(-(np.minimum(f, 1 - f) / .09) ** 2))[m][:, None]
L("sg_besi", "sarung", _)
def _(K_, pt, U):
    p = K_.pos; q = _jari(K_, U, .011); e = np.cross(u(U.b.ujung["mid2.l"] - U.b.kepala["hand.l"]), U.b.telapak("l")); pp = p.copy(); pp[..., 0] = np.abs(pp[..., 0]); v = (pp @ e) / .011; r = np.floor(q); fx = v + .5 * (r % 2); fx = fx - np.floor(fx) - .5; fy = q - r
    d = np.clip(1 - np.hypot(fx * 1.6, fy - .1) * .9, 0, 1); K_.kulit(K_.isi, topeng=1.0, jahit=False); K_.h += .0030 * d * K_.isi; K_.rgb *= (.45 + .85 * d)[..., None]; K_.kasar[:] = .42
L("sg_naga", "sarung", _)

# --- zirah ---
def _z(g): return lambda K_, pt, U: lukis_zirah_ke(K_, pt, g)
def lukis_zirah_ke(K_, pt, g):
    import zirah as Z
    asl = Z.Kanvas; Z.Kanvas = lambda *a: K_
    try: Z.lukis_zirah(None, pt, g, None)
    finally: Z.Kanvas = asl
for g in ("ksatria", "besi", "berat", "legenda"): L("z_" + g, "zirah_" + g, _z(g))
def _paku_tepi(K_, pt, warna, jarak=.017, langkah=.034, r=.0036, awalan=None):
    for (n, X, Y, w, h, W, H, mt, info) in pt:
        if awalan and not n.startswith(awalan): continue
        px = w / W; j = jarak * px; nx, ny = max(2, int(W / langkah)), max(2, int(H / langkah))
        K_.paku([(X + j + (w - 2 * j) * i / (nx - 1), y) for i in range(nx) for y in (Y + j, Y + h - j)] + [(x, Y + j + (h - 2 * j) * i / (ny - 1)) for i in range(ny) for x in (X + j, X + w - j)], r, warna)
def _(K_, pt, U): bahan(K_, pt); K_.garis(K_.isi, .026, .0014, .0012); _paku_tepi(K_, pt, PERUNGGU)
L("z_kulit", "zirah_kulit", _)
def _(K_, pt, U): bahan(K_, pt); K_.pita(K_.m("lamela"), 0, .009, KULIT_G, 0, .7); 
L("z_lamela", "lamela", _)

# --- pakaian ---
def _(K_, pt, U):
    K_.kulit(K_.isi, topeng=1.0); p = K_.pos; g = np.exp(-(p[..., 0] / .0025) ** 2) * (p[..., 2] > 0) * K_.isi; K_.rgb *= (1 - .7 * g)[..., None]; K_.h -= .002 * g
    w = np.abs(np.sin((p[..., 1] + np.abs(p[..., 0]) * .9) / .020 * np.pi)); k = np.clip((w - .91) * 14, 0, 1) * (np.abs(p[..., 0]) < .020) * (p[..., 2] > 0) * (p[..., 1] > U.ypg + .02) * K_.isi; K_.tempel(k, np.array([.62, .50, .32]), .85); K_.h += .002 * k
    for sx in (-1, 1): g = np.exp(-((np.abs(p[..., 0]) - .085) / .0016) ** 2) * K_.isi; K_.h -= .0009 * g; K_.rgb *= (1 - .15 * g)[..., None]
L("r_kulit", "rompi", _)
L("rr_kulit", "rok_rompi", lambda K_, pt, U: (bahan(K_, pt), _paku_tepi(K_, pt, PERUNGGU, .020, .05, .003)))
def _(K_, pt, U): K_.kain(K_.isi, wol=.7, lipat=1.2); sulur(K_, K_.isi & (K_.pos[..., 1] < U.b.kepala["neck"][1] - .06), .008, .028, (.80, .64, .34), .5)
L("mt_kain", "mantel_bahu", _)
L("mp_kain", "mantel_panjang", lambda K_, pt, U: K_.kain(K_.isi, wol=.6, lipat=1.1))
def _(K_, pt, U):
    K_.kain(K_.isi, wol=.9, lipat=1.0, kasar=.78); p = K_.pos; m = K_.isi; th = np.arctan2(p[..., 0], p[..., 2] + .02) * .15; q = np.abs(np.sin(th / .040 * np.pi + .6 * np.sin(p[..., 1] / .055 * np.pi * 2))); K_.rgb *= (1 + .16 * np.exp(-(q / .22) ** 2))[..., None]
    g = np.clip((.011 - np.abs(p[..., 0])) / .0015, 0, 1) * (p[..., 2] > .02) * m; K_.tempel(g, np.array([.84, .66, .30]) * (.85 + .3 * np.abs(np.sin(p[..., 1] / .006 * np.pi)))[..., None], .42, .8); K_.h += .0012 * g
    K_.pita(m, .003, .016, (.84, .66, .30), .8, .42)
    sy = [U.ypg + .05 * i for i in range(7)]
    for y in sy: d = np.hypot(p[..., 0], p[..., 1] - y); k = np.clip((.0075 - d) / .001, 0, 1) * (p[..., 2] > .02) * m; K_.tempel(k, np.array([.95, .80, .42]), .28, 1.0); K_.h += np.sqrt(np.clip(1 - (d / .0075) ** 2, 0, 1)) * .004 * m * (p[..., 2] > .02)
L("d_beludru", "dublet", _)
def _(K_, pt, U):
    bahan(K_, pt); sulur(K_, K_.m("kain"), .010, .030, (.86, .68, .32))
    n, X, Y, w, h, W, H, mt, info = pt[0]; px = w / W        # lambang perisai bermahkota di kain depan
    yy, xx = np.mgrid[0:K_.uk, 0:K_.uk]; a, b_ = (xx - X - w / 2) / px / .055, (yy - Y - h * .40) / px / .060; bn = np.where(b_ < 0, np.maximum(np.abs(a) - .82, -b_ - .95), np.abs(a) - .82 * np.cos(np.clip(b_ / 1.35, 0, 1) * np.pi / 2) ** .7)
    r = (yy >= Y) & (yy < Y + h) & (xx >= X) & (xx < X + w) & (b_ < 1.35); k = np.exp(-(bn / .06) ** 2) * r; k = np.maximum(k, np.clip((.09 - np.abs(a)) * 20, 0, 1) * (np.abs(b_) < .62) * r); k = np.maximum(k, np.clip((.09 - np.abs(b_ + .15)) * 20, 0, 1) * (np.abs(a) < .50) * r); K_.tempel(np.clip(k, 0, 1), np.array([.90, .72, .36]), .42, .8)
L("tb_kain", "tabir", _)
def _(K_, pt, U):
    bahan(K_, pt); sulur(K_, K_.isi, .006, .022, (.90, .74, .38)); 
    for (n, X, Y, w, h, W, H, mt, info) in pt: bintang(K_, K_.isi, [(X + w / 2, Y + h * t) for t in np.linspace(.12, .93, 9)], .024, (.93, .80, .45))
L("sl_kain", "selempang", _)
L("bb_bulu", "bulu_bahu")
def _(K_, pt, U):
    bahan(K_, pt); _paku_tepi(K_, pt, PERUNGGU, .016, .042, .0042, ("depan", "k2", "k3"))
L("kl_kulit", "kilt", _)

# --- jubah ---
def _jb(gaya):
    def f(K_, pt, U):
        bahan(K_, pt); m = K_.m("kain"); a, b, Wm, Hm, no = lokal(K_, pt); p = K_.pos; h_ = b / np.maximum(Hm, 1e-5)
        fr = bising(np.stack([p[..., 0] * 1.0, p[..., 1] * .10, p[..., 2] * 0], -1), 26, 3, 151); K_.h[m] += (.0045 * fr * (.3 + h_))[m]; K_.rgb[m] *= (1 + .13 * fr)[m][:, None]        # lipatan tegak halus
        kot = np.clip((h_ - .80) / .20 + .35 * bising(p, 14, 4, 153), 0, 1); K_.rgb[m] *= (1 - .42 * kot)[m][:, None]      # keliman kotor
        us = np.clip(1.6 * np.exp(-(K_.tepi / .010) ** 2) * (bising(p, 90, 3, 155) * .8 + .5), 0, 1); K_.rgb[m] = K_.rgb[m] * (1 - .35 * us[m])[:, None]
        if gaya == "polos": sulur(K_, m, .010, .026, (.50, .40, .24), .3)
        if gaya == "bangsawan": sulur(K_, m, .012, .050, (.92, .74, .36)); K_.pita(m, .002, .010, (.92, .74, .36)); K_.pita(m, .068, .074, (.92, .74, .36))
        if gaya == "bintang":
            rg = np.random.default_rng(9); yy, xx = np.nonzero(m); i = rg.choice(len(yy), 150, replace=False); r = rg.random(150) ** 3 * .022 + .005
            for x, y, q in zip(xx[i], yy[i], r): bintang(K_, m, [(x, y)], q, (.80, .88, 1.0))
    return f
for g in ("polos", "bangsawan", "bintang"): L("jb_" + g, "jubah", _jb(g))
def _(K_, pt, U): K_.kain(K_.isi, wol=.5, lipat=1.2); K_.pita(K_.isi, .004, .013, (.60, .50, .32), 0, .8, .0006)
L("td_kain", "tudung", _)
L("tt_kain", "tudung_turun", _)
L("tp", "tabung_panah", lambda K_, pt, U: bahan(K_, pt))

# --- kelompok ---
def _(K_, pt, U):
    bahan(K_, pt); a, b, Wm, Hm, no = lokal(K_, pt)
    for i, (n, *q) in enumerate(pt):
        if "/bilah" in n:
            m = no == i; x = np.abs(a / np.maximum(Wm, 1e-6) - .5); y = b / np.maximum(Hm, 1e-6); f = np.exp(-(x / .10) ** 2) * (y < .72); K_.h[m] -= (.0014 * f)[m]; K_.rgb[m] *= (1 - .22 * f)[m][:, None]; aj = np.clip((x - .40) / .02, 0, 1); K_.rgb[m] = np.clip(K_.rgb[m] * (1 + .32 * aj[m])[:, None], 0, 1); K_.kasar[m] = np.clip(K_.kasar[m] - .12 * aj[m], .1, 1)
            if "legenda" in n or "naga" in n:      # rune di alur
                r = np.abs(np.sin(b / .030 * np.pi)) * np.abs(np.sin(b / .013 * np.pi + 2 * np.sin(b / .05))); k = np.clip((r - .55) * 5, 0, 1) * np.exp(-(x / .055) ** 2) * (y < .66) * m; K_.h -= .001 * k; K_.rgb = K_.rgb * (1 - .6 * k[..., None]) + np.array([1., 1., 1.]) * .6 * k[..., None]
L("senjata_a", "senjata_a", _)
def _(K_, pt, U):
    bahan(K_, pt); a, b, Wm, Hm, no = lokal(K_, pt)
    for i, (n, *q) in enumerate(pt):
        if "/mata" in n and "kapak" in n: m = no == i; aj = np.clip((b / np.maximum(Hm, 1e-6) - .86) / .03, 0, 1); K_.rgb[m] = np.clip(K_.rgb[m] * (1 + .5 * aj[m])[:, None], 0, 1); K_.kasar[m] -= .15 * aj[m]; g = np.exp(-((b / np.maximum(Hm, 1e-6) - .84) / .012) ** 2); K_.rgb[m] *= (1 - .3 * g[m])[:, None]
L("senjata_b", "senjata_b", _)
L("senjata_c", "senjata_c")
def _(K_, pt, U):
    bahan(K_, pt); yy, xx = np.mgrid[0:K_.uk, 0:K_.uk]
    for (n, X, Y, w, h, W, H, mt, info) in pt:
        r = (xx >= X) & (xx < X + w) & (yy >= Y) & (yy < Y + h); a, b_ = (xx - X - w / 2) / (w / 2), (yy - Y - h / 2) / (h / 2); px = w / W
        if n == "perisai_besi/muka":        # bidang cat bersilang dengan lambang
            k = np.clip((np.abs(a) - .10) * 40, 0, 1) * np.clip((np.abs(b_ + .25) - .07) * 40, 0, 1) * np.clip((K_.tepi - .020) / .002, 0, 1) * r; us = np.clip(bising(K_.pos, 22, 4, 131) * 1.1 + 1.12, .35, 1) * np.clip((K_.tepi - .014) / .02, .3, 1); q = ((a > 0) ^ (b_ > -.25)); K_.tempel(k * us, np.where(q[..., None], np.array([.46, .10, .09]), np.array([.80, .76, .66])) * (1 + .1 * bising(K_.pos, 60, 3, 133))[..., None], .62)
            K_.paku([(X + w * (.5 + x), Y + h * y) for x, y in ((0, .10), (0, .375), (0, .62), (.30, .375), (-.30, .375), (0, .86))], .009, EMAS)
        if n == "perisai_legenda/muka":
            K_.pita(r & K_.isi, .0, .022, (.98, .82, .46), 1, .28); f = np.zeros_like(a)
            for s_ in range(9): t = s_ / 9 * 2 * np.pi; an_ = np.arctan2(a, -(b_ + .20)); f = np.maximum(f, np.exp(-((((an_ - t + np.pi) % (2 * np.pi) - np.pi) * np.hypot(a, b_ + .2)) / .045) ** 2))
            f *= (np.hypot(a, b_ + .20) > .24) * (np.hypot(a, b_ + .2) < .78) * r; K_.tempel(f * .85, np.array([.98, .82, .46]), .3, 1); K_.h += .0015 * f
        if n in ("perisai_kayu/muka", "perisai_punggung/muka"):
            R = np.hypot(a, b_); k = np.clip(bising(K_.pos, 18, 4, 135) * 1.5 + .7, 0, 1) * r * (R < .99) * (((np.floor((np.arctan2(a, b_) / np.pi + 1) * 2) % 2) == 0)) * .85; K_.tempel(k, np.array([.45, .12, .10]) if "kayu" in n else np.array([.14, .24, .34]), .75)
L("perisai", "perisai", _)
def _(K_, pt, U):
    bahan(K_, pt); m = K_.m("baja"); K_.garis(m, .016, .001, .001); _paku_tepi(K_, [x for x in pt if "pita" in x[0]], BAJA2, .009, .030, .0032)
L("helm", "helm", _)
L("topi", "topi"); L("aksesori", "aksesori"); L("sayap", "sayap")

# potongan kecil: 4 per lapisan (kuadran 512)
KECIL = {"kecil_a": ["sabuk", "kantong", "tali_silang", "kerah"], "kecil_b": ["lipatan_sepatu", "gelang_kulit", "manset_besi", "bulu_betis"], "kecil_c": ["celemek", "kerah_tinggi", None, None]}
KECIL_F = {"kerah": lambda K_, pt, U: (bahan(K_, pt), K_.pita(K_.isi, .002, .012, (.84, .66, .30), .8, .42)), "manset_besi": lambda K_, pt, U: (bahan(K_, pt), K_.garis(K_.isi, .012, .001, .001)),
           "kerah_tinggi": lambda K_, pt, U: (bahan(K_, pt), sulur(K_, K_.isi, .006, .024, (.70, .50, .85), .7))}
