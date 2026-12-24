#!/usr/bin/env python3
"""Melukis seragam tokoh Petualangan Hidup SMP (jalankan sesudah smp_peta.tokoh.gd). Warna ditentukan dari letak 3D tiap piksel baju:
kemeja putih + kancing + saku + dasi biru tua, celana/rok biru tua; guru seragam cokelat muda. Hasil: assets/tokoh/<nama>.png (1024x512).
Kulit remaja diambil dari tekstur kulit muda. Sumber: juragan_cargo/assets/orang (MakeHuman CC0)."""
import json
import os

import numpy as np
from PIL import Image, ImageFilter

R = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../client/games"))
S, O = R + "/juragan_cargo/assets/orang/%s.png", R + "/education_smp/assets/tokoh/%s.png"
PUTIH, NAVY, KHAKI, KHAKI2 = (224, 227, 232), (24, 31, 60), (172, 146, 104), (150, 124, 86)
# kulit: sumber lain; nada: pengali kulit; dasi; guru
T = {"putra": {}, "raka": {"nada": (.95, .93, .90)}, "bima": {"nada": (.90, .87, .84)}, "putri": {}, "naya": {"kulit": "anak_c", "nada": (.95, .92, .89)},
     "putri_kerudung": {"kulit": "anak_c"}, "guru_putri": {"guru": True}, "guru_putra": {"guru": True}}


def letak(tri):
    """Peta letak 3D per piksel atlas (x, y, z, normal z) untuk kotak baju 640x640."""
    P = np.full((640, 640, 4), np.nan)
    a = np.array(tri, float).reshape(-1, 3, 6)
    for t in a:
        q = np.stack([t[:, 0] * 2048 - 1024, t[:, 1] * 1024], 1)
        lo, hi = np.floor(q.min(0) - 1.5).astype(int), np.ceil(q.max(0) + 1.5).astype(int)
        lo, hi = np.maximum(lo, 0), np.minimum(hi, 639)
        if (hi < lo).any():
            continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1))
        d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-6:
            continue
        u = ((q[1, 1] - q[2, 1]) * (X + .5 - q[2, 0]) + (q[2, 0] - q[1, 0]) * (Y + .5 - q[2, 1])) / d
        v = ((q[2, 1] - q[0, 1]) * (X + .5 - q[2, 0]) + (q[0, 0] - q[2, 0]) * (Y + .5 - q[2, 1])) / d
        w = 1 - u - v
        m = (u > -.12) & (v > -.12) & (w > -.12)
        isi = u[..., None] * t[0, 2:] + v[..., None] * t[1, 2:] + w[..., None] * t[2, 2:]
        sub = P[lo[1]:hi[1] + 1, lo[0]:hi[0] + 1]
        m &= np.isnan(sub[..., 0]) | ((u >= 0) & (v >= 0) & (w >= 0))
        sub[m] = isi[m]
    return P


def garis(d, tebal, halus):
    return np.clip((tebal - np.abs(d)) / halus + .5, 0, 1)


for nama, o in T.items():
    d = json.load(open(f"/tmp/smp_tokoh/{nama}.json"))
    im = np.asarray(Image.open(S % d["dari"]).convert("RGBA")).astype(float).copy()
    if o.get("kulit"):
        im[:, :1024] = np.asarray(Image.open(S % o["kulit"]).convert("RGBA")).astype(float)[:, :1024]
    im[:, :1024, :3] *= np.array(o.get("nada", (1, 1, 1)))
    P = letak(d["segitiga"])
    x, y, z, nz = (P[..., i] for i in range(4))
    ok = ~np.isnan(x)
    x, y, z, nz = (np.nan_to_num(q) for q in (x, y, z, nz))
    L = im[:640, 1024:1664, :3].mean(-1)
    # serat kain dari gambar asal: hanya bila polos (bukan garis-garis)
    polos = d["dari"] in ("anak_a", "anak_b", "anak_c", "pemuda", "ibu_b")
    bl = np.asarray(Image.fromarray(L.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(9))).astype(float)
    serat = np.clip(L / np.maximum(bl, 8), .90, 1.06) if polos else 1.0
    s = d["leher"] / 1.284
    # celana: pisah menurut kotak uv untuk kaus + jins, menurut letak untuk yang lain
    V, U = np.mgrid[0:640, 0:640]
    if d["dari"] in ("anak_c", "ibu_b"):
        kemeja = y > d["panggul"]      # sisanya tertutup rok
    elif polos:
        kemeja = V < 264
    else:
        kemeja = np.ones((640, 640), bool)
    if o.get("guru"):
        c = np.where(((y < d["panggul"] - .02) & (np.abs(x) < d["bahu"] * 1.6))[..., None], np.array(KHAKI2, float), np.array(KHAKI, float))
    else:
        c = np.where(kemeja[..., None], np.array(PUTIH, float), np.array(NAVY, float))
    lipat = 1 + .035 * np.sin(y * 60 + 5 * np.sin(x * 23)) * np.sin(x * 31 + 1.3)      # bayangan kain lembut
    ketiak = 1 - .10 * np.exp(-((np.abs(x) - d["bahu"]) ** 2 + (y - d["leher"] + .20 * s) ** 2) / (.05 * s) ** 2)
    c = c * (serat * lipat * ketiak)[..., None]
    dpn = kemeja & (nz > .15) & (z > 0)
    lh = d["leher"]

    def cat(m, w, kuat=1.0):
        global c
        m = (m * dpn * kuat)[..., None]
        c = c * (1 - m) + np.array(w, float) * m
    if d["dari"] != "ibu":
        cat(garis(np.abs(x) - .013 * s, .0011 * s, .0014 * s), (178, 182, 190) if not o.get("guru") else (120, 98, 66), .9)       # lipatan kancing
        for k in range(6):
            yy = lh - (.075 + k * .062) * s
            cat(np.clip((.0052 * s - np.hypot(x, y - yy)) / (.0016 * s) + .5, 0, 1), (196, 198, 204) if not o.get("guru") else (92, 74, 48))
        sx = .072 * s      # saku dada kiri pemakai
        px, py = np.abs(x - sx) - .034 * s, np.abs(y - (lh - .135 * s)) - .038 * s
        kt = np.maximum(px, py)
        cat(garis(kt, .0012 * s, .0014 * s), (176, 180, 190) if not o.get("guru") else (118, 96, 64))
        cat(garis(y - (lh - .112 * s), .0010 * s, .0014 * s) * (px < 0), (182, 186, 196) if not o.get("guru") else (118, 96, 64))
        if not o.get("guru"):
            # dasi biru tua
            ya = lh - .030 * s
            t = np.clip((ya - y) / (.245 * s), 0, 1.2)
            lb = np.where(t < .13, .0135 + .004 * np.sin(np.clip(t / .13, 0, 1) * np.pi), .0085 + .0155 * t) * s
            lb = np.where(t > .9, lb * np.clip((1.04 - t) / .14, 0, 1), lb)
            m = np.clip((lb - np.abs(x)) / (.0018 * s) + .5, 0, 1) * (y < ya) * (t < 1.04)
            cat(m, (28, 38, 82))
            cat(m * garis(t - .13, .006, .006), (14, 20, 48))
            # lencana sekolah: perisai kuning kecil di saku
            e = np.maximum(np.abs(x - sx) / .015, np.abs(y - (lh - .143 * s)) / .017) / s
            cat(np.clip((1 - e) * 6, 0, 1), (206, 158, 40))
            cat(np.clip((.55 - e) * 6, 0, 1), (120, 54, 34))
    # lengan pendek: garis jahitan tepi
    dasar = np.array(PUTIH if not o.get("guru") else KHAKI, float)
    c[~ok] = np.where(kemeja[..., None], dasar, dasar if o.get("guru") else np.array(NAVY, float))[~ok]
    im[:640, 1024:1664, :3] = c.clip(0, 255)
    # hapus tulisan sumber di pinggir kulit; sepatu hitam
    im[1000 - 260:1024, 1000:1024, :3] = im[700, 960, :3]
    if not o.get("guru"):
        sp = im[384:640, 1664:2048, :3]
        l = sp.mean(-1, keepdims=True)
        im[384:640, 1664:2048, :3] = np.clip(l * .22 + 8, 0, 64) if nama != "raka" else np.clip(l * .8, 0, 220)
    g = Image.fromarray(im.clip(0, 255).astype("uint8"), "RGBA").resize((1024, 512), Image.LANCZOS)
    g.save(O % nama, optimize=True)
    g.resize((512, 256), Image.LANCZOS).save(O % (nama + "_k"), optimize=True)
    print(nama, os.path.getsize(O % nama) // 1024, "KB")
