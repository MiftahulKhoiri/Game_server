"""Ikon game dari foto kendaraan sendiri. Pakai: python3 konsep.py <folder assets> <gambar_kendaraan.png>"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

A = sys.argv[1]
if len(sys.argv) > 2:       # ikon: kendaraan game sendiri di atas latar senja + pita nama
    S = 512
    y = np.linspace(0, 1, S)[:, None]
    c = np.stack([np.interp(y[:, 0], [0, .62, 1], v) for v in ((246, 255, 120), (138, 196, 60), (40, 92, 30))], -1)
    ik = Image.fromarray(np.repeat(c[:, None], S, 1).astype("uint8"))
    d = ImageDraw.Draw(ik)
    d.ellipse((330, 60, 440, 170), fill=(255, 236, 190))
    d.polygon([(0, 330), (120, 230), (230, 320), (340, 210), (512, 330), (512, 400), (0, 400)], fill=(92, 78, 62))
    d.rectangle((0, 372, S, S), fill=(58, 60, 66))
    m = Image.open(sys.argv[2]).convert("RGBA")
    m = m.crop(m.getbbox())
    k = 486 / m.width
    m = m.resize((486, int(m.height * k)), Image.LANCZOS)
    ik.paste(m, (13, 462 - m.height), m)
    d.rectangle((0, 470, S, S), fill=(214, 92, 16))
    from PIL import ImageFont
    f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 34)
    d.text((S / 2, 491), "JURAGAN CARGO", font=f, fill="white", anchor="mm")
    ik.save(f"{A}/ikon/ikon_512.png")
print("SELESAI")
