"""Atur berkas .import tekstur: VRAM (ETC2) + mipmap untuk tekstur 3D, tanpa kehilangan untuk UI/ikon.
Jalankan setelah `godot --import` pertama, lalu impor ulang. Pakai: python3 impor.py <folder game>"""
import os
import re
import sys

root = sys.argv[1]
n = 0
for d, _, fs in os.walk(os.path.join(root, "assets")):
    for f in fs:
        if not re.search(r"\.(png|jpg)\.import$", f):
            continue
        p = os.path.join(d, f)
        s = open(p).read()
        tex3d = os.path.basename(d) in ("tekstur", "orang")
        base = f.split(".")[0]
        want = {"compress/mode": "2" if tex3d else "0", "mipmaps/generate": "true", "detect_3d/compress_to": "0",
                "compress/normal_map": "1" if base.endswith("_n") else "0", "compress/high_quality": "false"}
        t = s
        for k, v in want.items():
            t = re.sub(r"^%s=.*$" % re.escape(k), f"{k}={v}", t, flags=re.M)
        if t != s:
            open(p, "w").write(t)
            n += 1
print("diubah:", n)
