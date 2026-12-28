#!/usr/bin/env python3
"""Susun ikon barang: render transparan + pelat logam gelap dengan pendar menurut tingkat barang.
   python3 susun_ikon.py <folder render> [<folder render> ...] <data.json> <assets/items>"""
import sys, json, glob, os
import numpy as np
from PIL import Image, ImageFilter
*DIR, DATA, OUT = sys.argv[1:]; d = json.load(open(DATA)); T = {b["id"]: b.get("tier", "common") for b in d["barang"] + d["kosmetik"]}
W = {"common": (120, 108, 94), "uncommon": (84, 134, 74), "rare": (70, 122, 176), "epic": (132, 82, 186), "legendary": (206, 148, 48), "mythic": (198, 60, 40)}
N, S = 160, 480; y, x = np.mgrid[0:S, 0:S] + .5; c = S / 2
hx = np.maximum(np.abs(x - c), np.abs(y - c)); d1 = np.maximum(hx - (c - 12), (np.abs(x - c) + np.abs(y - c) - (2 * c - 24 - 54)) / 1.4142)
rng = np.random.default_rng(2); n = np.asarray(Image.fromarray((rng.random((60, 60)) * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC), float) / 255
for f in sorted(q for D in DIR for q in glob.glob(D + "/*.png")):
    i = os.path.basename(f)[:-4]; w = np.array(W[T.get(i, "common")], float) / 255
    r = np.hypot(x - c, y - c * .92) / c; a = np.clip(.5 - d1 / 1.5, 0, 1)
    bg = np.array([.105, .090, .080]) * (.8 + .35 * n[..., None]) + w * (np.clip(1 - r, 0, 1) ** 1.3)[..., None] * .62
    t = np.clip(-d1 / 11, 0, 1); b = (t < 1) & (d1 < 0); l = np.clip(.45 + .55 * ((c - y) / c * .8 + (c - x) / c * .2) * np.where(t < .5, 1, -1), 0, 1)
    em = np.array([.30, .20, .08]) * (1 - l[..., None]) + (np.array([.93, .76, .42]) * .75 + w * .35) * l[..., None]; bg = np.where(b[..., None], em, bg)
    dl = np.clip(1 - (-d1 - 11) / 22, 0, 1) * (d1 < -11); bg *= (1 - .55 * dl)[..., None]
    p = Image.fromarray((np.clip(np.dstack([bg, a]), 0, 1) * 255).astype(np.uint8), "RGBA")
    im = Image.open(f).convert("RGBA"); bb = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox(); im = im.crop(bb); penuh = i.startswith("rambut") or i.startswith("skin") or i.startswith("zirah") or i in ("baju_kulit", "baju_petualang", "jubah_penyihir", "jubah_petualang", "pakaian_bangsawan", "baju_biasa")
    m = 440 if penuh else (520 if i.startswith("pedang") else (470 if i.startswith(("tombak", "tongkat", "kapak", "palu")) else 380)); k = m / max(im.size); im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)
    L = Image.new("RGBA", (S, S)); L.paste(im, ((S - im.width) // 2, S - 14 - im.height if penuh else (S - im.height) // 2))
    q = np.asarray(L, float).copy(); q[..., 3] *= np.clip(.5 - (d1 + 12) / 1.5, 0, 1); q[..., :3] = np.clip(((q[..., :3] / 255) ** .95) * 1.04 * 255, 0, 255); L = Image.fromarray(q.astype(np.uint8), "RGBA")
    sh = Image.new("RGBA", (S, S)); sh.putalpha(L.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: int(v * .75))); shq = Image.new("RGBA", (S, S)); shq.paste(sh, (6, 12))
    aa = np.asarray(shq, float).copy(); aa[..., 3] *= (d1 < -12); p.alpha_composite(Image.fromarray(aa.astype(np.uint8), "RGBA")); p.alpha_composite(L); p.resize((N, N), Image.LANCZOS).save(f"{OUT}/{i}.png", optimize=True)
