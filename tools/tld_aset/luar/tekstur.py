"""Susun tekstur dunia luar dari sumber CC0 (unduh.py): larik bahan bersama, larik tanah.
Pakai: python3 tekstur.py <mentah> <assets/bahan> <assets/alam>
Larik = satu gambar kisi (kolom x baris), diimpor Godot sebagai Texture2DArray.  _d = warna, _n = (normal x, normal y, kasar)."""
import json, os, sys
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter
RAW, BHN, ALM = sys.argv[1:4]
N = 1024

# nama: (sumber, pengali rgb, saturasi)
BAHAN = [
 ("batu_dinding", "castle_wall_slates", (.92, .92, .95), .75), ("batu_balok", "medieval_blocks_03", (1.05, 1.05, 1.08), .7),
 ("batu_lumut", "mossy_stone_wall", (1.45, 1.45, 1.4), .9), ("batu_bata", "castle_brick_01", (.95, .92, .92), .85),
 ("plester", "patterned_clay_plaster", (1.18, 1.15, 1.10), .9), ("papan", "brown_planks_03", (1.05, .92, .78), 1.0),
 ("papan_gelap", "weathered_planks", (1.25, 1.15, 1.02), 1.1), ("papan_datar", "weathered_brown_planks", (1.2, 1.12, 1.05), .9),
 ("jerami", "reed_roof_04", (.92, .86, .74), 1.0), ("sirap", "roof_slates_02", (.88, .80, .72), .9),
 ("genteng", "roof_07", (1.25, 1.05, .95), 1.0), ("tebing", "rock_wall_02", (1.35, 1.35, 1.4), .7),
 ("basal", "lichen_rock", (1.0, .98, 1.0), .55), ("besi", "metal_plate_02", (1.05, 1.08, 1.15), .4),
 ("besi_karat", "rusty_metal_04", (1.1, 1.05, 1.0), .8), ("kain", "rough_linen", None, 0),
 ("kulit_ek", "bark_brown_02", (1.0, .93, .85), .75), ("kulit_pinus", "pine_bark", (1.05, .98, .9), .8),
 ("kulit_birch", "japanese_sycamore", (1.25, 1.28, 1.28), .5), ("kobel", "cobblestone_floor_04", (.9, .9, .92), .8),
 ("lantai_batu", "monastery_stone_floor", (1.15, 1.15, 1.15), .7), ("kulit_hewan", "brown_leather", (1.3, 1.4, 1.7), .8),
 ("polos", None, None, 0), ("lumut", "forrest_ground_01", (.58, .66, .40), 1.05),
 ("m_bongkah", "model:boulder_01", (1.0, 1.0, 1.02), .6), ("m_batu_lumut", "model:rock_moss_set_01", (1.0, 1.0, 1.0), .85),
 ("m_batu_abu", "model:rock_moss_set_02", (1.0, 1.0, 1.0), .8), ("m_tebing", "model:namaqualand_cliff_01", (1.0, 1.0, 1.02), .65),
 ("m_tunggul", "model:tree_stump_01", (1.0, 1.0, .95), .9), ("m_batang", "model:dead_tree_trunk", (1.1, 1.1, 1.1), .9),
 ("m_akar", "model:root_cluster_01", (1.0, 1.1, 1.15), .6), ("m_barang", "atlas:wine_barrel_01,wooden_crate_01,wooden_bucket_01,wicker_basket_01", (1.0, 1.0, 1.0), .9),
]
TANAH = [
 ("rumput", "leafy_grass", (.60, .70, .46), .85), ("jalan", "dirt_floor", (.66, .66, .68), .75), ("lumpur", "brown_mud_03", (1.05, 1.0, .95), 1.0),
 ("kerikil", "rocky_trail", (.86, .86, .86), .8), ("hutan", "forest_leaves_03", (1.05, 1.0, .95), .9), ("lumut", "forrest_ground_01", (.56, .64, .42), 1.05),
 ("abu", "burned_ground_01", (.62, .62, .66), .45), ("pasir", "coast_sand_01", (1.1, 1.05, .98), .9), ("ladang", "farm_soil", (.95, .92, .9), .9),
 ("basal", "lichen_rock", (.95, .92, .92), .5), ("kobel", "cobblestone_floor_04", (.82, .80, .78), .8), ("rumput_kering", "grass_path_2", (.86, .84, .70), 1.0),
]


def baca(src, k, mode):
    if src.startswith("model:"):
        m = src[6:]
        d = f"{RAW}/model/{m}/textures/{m}"
        for f in {"d": ["_diff_1k.jpg"], "n": ["_nor_gl_1k.jpg"], "r": ["_rough_1k.jpg", "_arm_1k.jpg"], "a": ["_arm_1k.jpg"]}[k]:
            if os.path.exists(d + f):
                im = Image.open(d + f).convert("RGB")
                if f == "_arm_1k.jpg":
                    im = im.getchannel(1 if k == "r" else 0)
                return im.convert(mode)
        return None
    f = f"{RAW}/tex/{src}_{k}.jpg"
    return Image.open(f).convert(mode) if os.path.exists(f) else None


def sumber(src):
    """-> warna, normal, kasar, ao sebagai larik uint8 NxN"""
    if src.startswith("atlas:"):
        out = [np.zeros((N, N, 3), "uint8"), np.zeros((N, N, 3), "uint8"), np.zeros((N, N), "uint8"), np.full((N, N), 255, "uint8")]
        for i, m in enumerate(src[6:].split(",")):
            x, y, h = (i % 2) * N // 2, (i // 2) * N // 2, N // 2
            for o, k, md in zip(out, "dnra", ("RGB", "RGB", "L", "L")):
                im = baca("model:" + m, k, md)
                if im: o[y:y + h, x:x + h] = np.asarray(im.resize((h, h), Image.LANCZOS))
        return out
    r = []
    for k, md in zip("dnra", ("RGB", "RGB", "L", "L")):
        im = baca(src, k, md)
        if im is None: r.append(np.full((N, N), 255, "uint8")); continue
        a = np.asarray(im.resize((N, N), Image.LANCZOS))
        if src == "reed_roof_04":   # buang pita bubungan, sambung halus
            t = 130
            b = a[t:].astype(float)
            a = np.asarray(Image.fromarray(b.astype("uint8")).resize((N, N), Image.LANCZOS)).astype(float)
            s = np.roll(a, N // 2, 0); y = np.abs(np.arange(N) - N / 2) / (N / 2)       # campur dengan salinan bergeser di tepi
            m = np.clip((y - .8) / .2, 0, 1); m = m[:, None, None] if a.ndim == 3 else m[:, None]
            a = (a * (1 - m) + s * m).clip(0, 255).astype("uint8")
        r.append(a)
    return r


def proses(daftar, tanah=False):
    rng = np.random.default_rng(5)
    D, NR, satu = [], [], {}
    for nama, src, mul, sat in daftar:
        if src is None:
            g = np.asarray(Image.fromarray(rng.integers(0, 255, (N, N), "uint8")).filter(ImageFilter.GaussianBlur(1.2))).astype(float)
            d = np.repeat((200 + (g - g.mean()) * .8)[..., None], 3, 2); n = np.full((N, N, 3), 128.); n[..., 2] = 255; r = np.full((N, N), 200.)
        else:
            d, n, r, a = [q.astype(float) for q in sumber(src)]
            if nama == "kain":
                l = d.mean(-1, keepdims=True); d = np.repeat(205 * (l / l.mean()), 3, 2)
            else:
                l = d @ np.array([.3, .59, .11]); d = l[..., None] + (d - l[..., None]) * sat; d = d * np.array(mul)
            d = d * (.45 + .55 * a[..., None] / 255)
            if tanah:   # ratakan terang-gelap besar supaya pengulangan tidak terlihat
                rata = np.asarray(Image.fromarray(np.pad(d.mean(-1).clip(0, 255).astype("uint8"), 200, mode="wrap")).filter(ImageFilter.GaussianBlur(90))).astype(float)[200:-200, 200:-200]
                d = d * (.35 + .65 * rata.mean() / np.maximum(rata, 8))[..., None]
        if nama == "kulit_birch":   # kertas putih krem bergaris lentisel hitam mendatar + luka cabang
            l = d.mean(-1); hal = np.asarray(Image.fromarray(l.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(14))).astype(float)
            d = (np.array([176, 168, 150]) * (.80 + .35 * (hal - hal.min()) / max(np.ptp(hal), 1))[..., None]); im = Image.new("L", (N, N), 0); from PIL import ImageDraw; g = ImageDraw.Draw(im)
            for _ in range(420):
                x, y = rng.integers(0, N, 2); w = int(rng.gamma(2, 26)) + 10; h = int(rng.integers(2, 7)); [g.ellipse((x + o, y, x + o + w, y + h), fill=int(rng.integers(120, 235))) for o in (0, -N)]
            for _ in range(9):
                x, y = rng.integers(60, N - 60, 2); w = int(rng.integers(34, 70)); g.polygon([(x - w, y + w // 2), (x, y - w // 2), (x + w, y + w // 2), (x, y + w // 5)], fill=245); g.ellipse((x - w // 3, y - w // 4, x + w // 3, y + w // 3), fill=225)
            mk = np.asarray(im.filter(ImageFilter.GaussianBlur(1.6))).astype(float)[..., None] / 255; d = d * (1 - mk) + np.array([34, 29, 25]) * mk
        d = d.clip(0, 255).astype("uint8")
        if tanah:       # biru = tinggi (untuk campuran berdasarkan tinggi)
            h = baca(src, "h", "L"); h = np.asarray(h.resize((N, N))).astype(float) if h else d.mean(-1)
            lo, hi = np.percentile(h, [2, 98]); b = ((h - lo) / max(hi - lo, 1) * 255).clip(0, 255)
        else: b = r
        nr = np.stack([n[..., 0], n[..., 1], b], -1).clip(0, 255).astype("uint8")
        D.append(d); NR.append(nr); satu[nama] = (d, n.clip(0, 255).astype("uint8"), r.clip(0, 255).astype("uint8"))
        print(nama, d.mean((0, 1)).astype(int), "kasar", int(np.mean(r)))
    return D, NR, satu


def kisi(L, kol, f):
    br = (len(L) + kol - 1) // kol
    W = np.zeros((br * N, kol * N, 3), "uint8")
    for i, a in enumerate(L): W[(i // kol) * N:(i // kol + 1) * N, (i % kol) * N:(i % kol + 1) * N] = a
    Image.fromarray(W).save(f, quality=93, subsampling=0) if f.endswith("jpg") else Image.fromarray(W).save(f)


D, NR, satu = proses(BAHAN)
kisi(D, 8, f"{BHN}/larik_d.jpg"); kisi(NR, 8, f"{BHN}/larik_n.jpg")
for n, (d, nn, r) in satu.items():
    if n.startswith("m_"): continue
    Image.fromarray(d).save(f"{BHN}/{n}_d.jpg", quality=92)
    if n != "polos":
        Image.fromarray(nn).save(f"{BHN}/{n}_n.jpg", quality=93); Image.fromarray(r).resize((512, 512)).save(f"{BHN}/{n}_r.jpg", quality=90)
D, NR, _ = proses(TANAH, True)
kisi(D, 4, f"{ALM}/tanah_d.jpg"); kisi(NR, 4, f"{ALM}/tanah_n.jpg")
json.dump({"bahan": [b[0] for b in BAHAN], "tanah": [b[0] for b in TANAH]}, open(f"{BHN}/lapis.json", "w"))
