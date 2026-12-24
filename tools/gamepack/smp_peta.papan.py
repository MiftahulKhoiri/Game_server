#!/usr/bin/env python3
"""Papan nama pengganti untuk dunia SMP (12 kotak 512x128) -> smp_peta.papan.png. Hasilnya masuk git; jalankan lagi hanya bila teks berubah.
Perlu Pillow dan huruf DejaVu Sans Bold. Pakai: python3 tools/gamepack/smp_peta.papan.py [huruf.ttf]"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

F = sys.argv[1] if len(sys.argv) > 1 else "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
GELAP, JINGGA, BIRU = ((22, 74, 82), (255, 214, 110)), ((206, 92, 24), (255, 255, 255)), ((24, 84, 120), (255, 255, 245))
P = [("MARKAS TIM JEJAK", "belajar - menjelajah - membantu", GELAP), ("POM SUKAJATI", "isi bensin di sini", JINGGA), ("SMP NEGERI SUKAJATI", "belajar - berkarya - berbagi", BIRU),
     ("MARKAS TIM JEJAK", "Teluk Biru", GELAP), ("POM PESISIR", "isi bensin di sini", JINGGA), ("SMP NEGERI TELUK BIRU", "belajar - berkarya - berbagi", BIRU), ("SELAMAT DATANG", "TELUK BIRU", BIRU),
     ("MARKAS TIM JEJAK", "Kota Tunas", GELAP), ("POM KOTA TUNAS", "isi bensin di sini", JINGGA), ("SMP TUNAS KOTA", "belajar dengan gembira", BIRU), ("SMP TUNAS KOTA", "belajar dengan gembira", BIRU),
     ("SELAMAT DATANG", "KOTA TUNAS", BIRU), ("TOKO KELONTONG PAK EKO", "sembako - air galon", ((176, 32, 30), (255, 238, 120)))]
im = Image.new("RGB", (512, 128 * len(P)))
for i, (a, b, (bg, fg)) in enumerate(P):
    t = Image.new("RGB", (1024, 256), bg)
    d = ImageDraw.Draw(t)
    d.rectangle((10, 10, 1013, 245), outline=fg, width=7)
    s = 108
    while d.textlength(a, font=ImageFont.truetype(F, s)) > 940:
        s -= 2
    d.text((512, 102), a, font=ImageFont.truetype(F, s), fill=fg, anchor="mm")
    d.text((512, 198), b, font=ImageFont.truetype(F, 50), fill=fg, anchor="mm")
    im.paste(t.resize((512, 128), Image.LANCZOS), (0, i * 128))
im.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "smp_peta.papan.png"), optimize=True)
