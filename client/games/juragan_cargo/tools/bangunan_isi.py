"""Benda pengisi halaman dan jalan, ORISINAL: kendaraan parkir sederhana, drum, peti, jaring, pedagang, pagar, sepeda motor lalu lintas.
Pakai: blender -b -P bangunan_isi.py -- <folder> [nama...]"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_dasar as k
from bg_dasar import B, BB, T, m, poli, reset, satukan_warna, silinder, simpan

a = sys.argv[sys.argv.index("--") + 1:]
OUT, WHICH = a[0], a[1:]
R = random.Random(77)
KR = "karet#141416"


def roda4(x, ys, r=.30, w=.2):
    for s in (-1, 1):
        for y in ys:
            k.lathe([(0, -w / 2), (r * .9, -w / 2), (r, -w * .3), (r, w * .3), (r * .9, w / 2), (0, w / 2)], m(KR), 12, 'X', (s * x, y, r))
            k.lathe([(0, 0), (r * .58, 0)], m("logam#b0b4b8"), 10, 'X', (s * (x + w / 2 + .005), y, r))


def badan_mobil(prof, W, warna, kaca):
    """prof: titik (y, z) keliling samping mobil; kaca: jendela samping [(y0, y1, z0, z1, geser)]."""
    n = len(prof)
    L = [(-W / 2, y, z) for y, z in prof]
    P = [(W / 2, y, z) for y, z in prof]
    q = [[L[i], P[i], P[(i + 1) % n], L[(i + 1) % n]] for i in range(n)]
    cy, cz = sum(p[0] for p in prof) / n, sum(p[1] for p in prof) / n
    out = []
    for f in q:
        ax, ay = f[3][1] - f[0][1], f[3][2] - f[0][2]
        mx, mz = (f[0][1] + f[3][1]) / 2 - cy, (f[0][2] + f[3][2]) / 2 - cz
        nr = (-ay, ax)
        # normal bidang [L,P,P',L'] = (0, -dz, dy)*W -> arahkan keluar
        out.append(f if nr[0] * mx + nr[1] * mz > 0 else f[::-1])
    poli(out, "plastik#" + warna)
    poli([L if _luas(L) < 0 else L[::-1], P[::-1] if _luas(P) < 0 else P], "plastik#" + warna)
    for y0, y1, z0, z1, g in kaca:
        for s in (-1, 1):
            v = [(s * (W / 2 + .012), y0, z0), (s * (W / 2 + .012), y1, z0), (s * (W / 2 + .012), y1 - g, z1), (s * (W / 2 + .012), y0 + g * .6, z1)]
            poli([v if s > 0 else v[::-1]], "kaca_rumah")


def _luas(p):
    return sum(p[i][1] * p[(i + 1) % len(p)][2] - p[(i + 1) % len(p)][1] * p[i][2] for i in range(len(p)))


def lampu(W, y, z, depan=1):
    for s in (-1, 1):
        B((s * W * .34, y, z), (.30, .05, .16), "plastik#f0f0e8" if depan > 0 else "plastik#b01410")


def parkir_a(warna="3a5f8a"):
    """Mobil keluarga kecil, hadap +Y."""
    W = 1.66
    badan_mobil([(1.85, .32), (1.90, .62), (1.70, .80), (.95, .92), (.35, 1.42), (-1.05, 1.46), (-1.65, 1.02), (-1.85, .92), (-1.88, .34)], W, warna, [(-.98, -.22, .95, 1.36, .10), (-.14, .72, .95, 1.36, .34)])
    poli([[(-W * .42, .93, .96), (W * .42, .93, .96), (W * .40, .38, 1.41), (-W * .40, .38, 1.41)][::-1]], "kaca_rumah")
    v = [(-W * .40, .945, .945), (W * .40, .945, .945), (W * .38, .39, 1.415), (-W * .38, .39, 1.415)]
    poli([v[::-1]], "kaca_rumah")
    v = [(-W * .40, -1.63, 1.05), (W * .40, -1.63, 1.05), (W * .38, -1.10, 1.45), (-W * .38, -1.10, 1.45)]
    poli([v], "kaca_rumah")
    lampu(W, 1.86, .66)
    lampu(W, -1.88, .78, -1)
    B((0, 1.89, .42), (1.5, .08, .16), KR)
    B((0, -1.89, .42), (1.5, .08, .16), KR)
    roda4(W / 2 - .10, (1.15, -1.18))


def parkir_b(warna="d8d4c8"):
    """Pikap kecil parkir."""
    W = 1.62
    badan_mobil([(2.05, .36), (2.08, .85), (1.72, 1.10), (1.35, 1.72), (.45, 1.76), (.42, .55), (.42, .36)], W, warna, [(.55, 1.42, 1.12, 1.64, .30)])
    v = [(-W * .42, 1.735, 1.12), (W * .42, 1.735, 1.12), (W * .40, 1.375, 1.69), (-W * .40, 1.375, 1.69)]
    poli([v[::-1]], "kaca_rumah")
    BB(-W / 2, W / 2, -2.05, .40, .62, .70, "logam#6a6e74")
    for s in (-1, 1):
        BB(min(s * W / 2, s * (W / 2 - .05)), max(s * W / 2, s * (W / 2 - .05)), -2.05, .40, .70, 1.10, "plastik#" + warna)
    BB(-W / 2, W / 2, -2.05, -2.0, .70, 1.10, "plastik#" + warna)
    lampu(W, 2.07, .72)
    B((0, 2.08, .44), (1.5, .08, .16), KR)
    for i in range(5):
        B((-.45 + (i % 3) * .45, -.3 - (i // 3) * .7, .95), (.42, .6, .45), "papan" if i % 2 else "polos#b08850")
    roda4(W / 2 - .10, (1.35, -1.25))


def parkir_c(warna="2f8a5a"):
    """Angkot (angkutan kota) fiktif, garis putih."""
    W = 1.64
    badan_mobil([(1.95, .34), (2.0, .85), (1.78, 1.05), (1.25, 1.82), (-1.80, 1.86), (-1.95, 1.0), (-1.93, .34)], W, warna, [(-1.70, -.75, 1.05, 1.66, .06), (-.65, .30, 1.05, 1.66, .06), (.40, 1.42, 1.05, 1.66, .32)])
    v = [(-W * .42, 1.80, 1.07), (W * .42, 1.80, 1.07), (W * .40, 1.28, 1.80), (-W * .40, 1.28, 1.80)]
    poli([v[::-1]], "kaca_rumah")
    for s in (-1, 1):
        B((s * (W / 2 + .006), 0, .80), (.012, 3.6, .14), "plastik#f0ede4")
    B((0, .7, 1.92), (.8, .35, .16), "plastik#f0ede4")
    lampu(W, 1.98, .72)
    lampu(W, -1.95, .85, -1)
    B((0, 1.99, .42), (1.5, .08, .16), KR)
    roda4(W / 2 - .10, (1.30, -1.28))


def motor_parkir(warna="b01818"):
    """Motor parkir ringan (pengisi)."""
    for y in (-.62, .62):
        k.lathe([(0, -.04), (.29, -.03), (.29, .03), (0, .04)], m(KR), 10, 'X', (0, y, .29))
    c = "plastik#" + warna
    B((0, -.28, .72), (.22, .80, .22), c)
    B((0, .02, .44), (.18, .55, .22), "logam#6a6e74")
    B((0, .38, .68), (.26, .10, .60), c, 0, (.28, 0, 0))
    B((0, -.30, .86), (.22, .72, .07), KR)
    B((0, .47, .97), (.20, .15, .16), c)
    B((0, .40, 1.05), (.60, .04, .04), KR)
    for s in (-1, 1):
        B((s * .07, .54, .62), (.04, .05, .7), "logam#b8bcc0", 0, (.26, 0, 0))


def drum():
    for i, (x, y, c) in enumerate(((0, 0, "2a5f9a"), (.62, .08, "c8501a"), (.28, .58, "2a5f9a"))):
        k.lathe([(0, 0), (.28, 0), (.29, .28), (.275, .30), (.29, .32), (.29, .58), (.275, .60), (.29, .62), (.28, .88), (0, .88)], m("logam#" + c), 12, 'Z', (x, y, 0))


def peti_susun():
    for i, (x, y, z) in enumerate(((0, 0, 0), (.75, .05, 0), (1.5, 0, 0), (.35, .02, .5), (1.1, .03, .5), (.7, 0, 1.0))):
        c = ["2f7fb0", "e8ecec", "d85020"][i % 3]
        B((x, y, z + .25), (.68, .5, .46), "plastik#" + c, .02)
        B((x, y, z + .485), (.58, .4, .02), "plastik#d8e8ee")


def jaring_susun():
    for i, (x, y, r, w) in enumerate(((0, 0, .75, "2f7f7a"), (1.2, .3, .6, "3a7ab0"), (.5, .9, .55, "3a8a4a"))):
        k.lathe([(r, 0), (r * .85, .22), (r * .45, .42), (0, .5)], m("kain#" + w), 11, 'Z', (x, y, 0))
        for j in range(5):
            an = j * 1.26 + i
            k.lathe([(0, -.09), (.08, 0), (0, .09)], m("plastik#e0641a"), 6, 'Z', (x + r * .7 * math.cos(an), y + r * .7 * math.sin(an), .32))
    T([(-1.0, .4, .05), (-.4, 1.4, .06), (.6, 1.7, .05), (1.8, 1.2, .05)], .03, "kain#c8a868", 5)


def jangkar():
    T([(0, 0, .1), (0, 0, 1.6)], .06, "logam#4a4e54", 6)
    T([(-.7, 0, .55), (-.45, 0, .18), (0, 0, .08), (.45, 0, .18), (.7, 0, .55)], .07, "logam#4a4e54", 6)
    T([(-.4, 0, 1.35), (.4, 0, 1.35)], .045, "logam#4a4e54", 6)
    B((0, 0, .06), (1.6, .8, .12), "batu")


def kursi_meja():
    B((0, 0, .72), (.9, .9, .05), "plastik#e8e4d8")
    B((0, 0, .36), (.08, .08, .7), "plastik#c8c4b8")
    for i, c in enumerate(("c83028", "2a6ab0", "c83028", "2a6ab0")):
        an = i * math.pi / 2
        x, y = .78 * math.cos(an), .78 * math.sin(an)
        B((x, y, .42), (.38, .38, .05), "plastik#" + c)
        B((x, y, .20), (.30, .30, .40), "plastik#" + c)


def pedagang(i=0):
    """Gerobak pedagang berpayung."""
    c = ("2a7ac0", "d8482a", "2f9a5a")[i]
    B((0, 0, .82), (1.5, .75, .62), "plastik#" + c)
    B((0, 0, 1.16), (1.6, .85, .06), "papan")
    B((0, -.1, 1.45), (1.3, .5, .5), "kaca_rumah")
    B((0, -.1, 1.73), (1.4, .6, .06), "plastik#f0ede4")
    for s in (-1, 1):
        k.lathe([(0, -.04), (.30, -.04), (.30, .04), (0, .04)], m(KR), 12, 'X', (s * .80, .1, .30))
    for j in range(5):
        k.lathe([(0, 0), (.08, .02), (.08, .18), (0, .22)], m("plastik#" + R.choice(["e0a020", "e8e4d8", "c8401a", "7aa040"])), 7, 'Z', (-.5 + j * .25, .28, 1.19))
    T([(0, -.1, 1.7), (0, -.1, 2.5)], .03, "logam#8a8e94", 6)
    n = 8
    for j in range(n):
        a0, a1 = math.tau * j / n, math.tau * (j + 1) / n
        p = [(1.3 * math.cos(a0), 1.3 * math.sin(a0) - .1, 2.25), (1.3 * math.cos(a1), 1.3 * math.sin(a1) - .1, 2.25), (0, -.1, 2.7)]
        w = "kain#" + (c if j % 2 else "f0ede4")
        poli([p], w)
        poli([p[::-1]], w)
    B((1.35, .1, .28), (.35, .35, .5), "plastik#d8a020")


def pagar_kota():
    """Pagar tembok rendah berjeruji, panjang 4 m sepanjang X."""
    BB(-2, 2, -.09, .09, 0, .55, "plester#e0dcd0")
    for x in (-1.95, 0, 1.95):
        BB(x - .13, x + .13, -.13, .13, 0, 1.75, "plester#e0dcd0")
    for i in range(15):
        if i not in (0, 7, 14):
            B((-1.95 + i * .279, 0, 1.08), (.035, .035, 1.05), "polos#2c3036")
    for z in (.68, 1.52):
        BB(-2, 2, -.02, .02, z, z + .05, "polos#2c3036")


def tong():
    for i, c in enumerate(("2f8a4a", "d8a020")):
        k.lathe([(0, 0), (.22, 0), (.27, .75), (.29, .78), (.24, .92), (0, .95)], m("plastik#" + c), 10, 'Z', (i * .65, 0, .05))


def sepedamotor():
    """Sepeda motor lalu lintas dengan pengendara berhelm. Dua bagian: bodi dan roda."""
    c = "cat"
    B((0, -.30, .72), (.24, .80, .22), c, .05)
    B((0, .02, .42), (.20, .55, .24), "logam#6a6e74", .03)
    B((0, .38, .68), (.28, .10, .60), c, .03, (.28, 0, 0))
    B((0, -.30, .86), (.24, .74, .08), KR, .03)
    B((0, .47, .97), (.22, .16, .18), c, .04)
    B((0, .56, .97), (.14, .03, .10), "lampu_depan")
    B((0, -.73, .74), (.14, .04, .08), "lampu_rem")
    B((0, .40, 1.05), (.62, .04, .04), KR)
    for s in (-1, 1):
        B((s * .07, .54, .62), (.045, .05, .7), "logam#b8bcc0", 0, (.26, 0, 0))
        B((s * .27, .40, 1.22), (.11, .02, .07), KR)
        # kaki dan lengan
        T([(s * .10, -.22, .92), (s * .17, .16, .86), (s * .16, .10, .42)], .075, "kain#2a3a5a", 7)
        B((s * .16, .16, .36), (.10, .26, .09), "karet#1a1a1c", .02)
        T([(s * .19, -.20, 1.40), (s * .30, .05, 1.18), (s * .27, .36, 1.10)], .055, "kain#8a2a2a", 7)
    k.lathe([(0, 0), (.17, .02), (.16, .30), (.20, .52), (.10, .60), (0, .62)], m("kain#8a2a2a"), 10, 'Z', (0, -.24, .90))
    k.lathe([(0, 0), (.13, .05), (.155, .16), (.12, .28), (0, .32)], m("plastik#e8e4d8"), 12, 'Z', (0, -.20, 1.50))
    B((0, -.07, 1.65), (.20, .06, .10), "kaca")
    obs = list(bpy.data.objects)
    for o in obs:
        if not o.data.uv_layers:
            k.uv_box(o)
    bodi = k.join(obs, "bodi")
    bpy.context.view_layer.update()
    k.bake_ao([bodi], samples=24, dist=.6, ground=True, strength=.6)
    r1 = k.lathe([(.18, -.035), (.27, -.05), (.29, 0), (.27, .05), (.18, .035)], m(KR), 16, 'X')
    r2 = k.lathe([(0, -.03), (.18, -.02), (.18, .02), (0, .03)], m("logam#a8acb0"), 10, 'X')
    for o in (r1, r2):
        if not o.data.uv_layers:
            k.uv_box(o)
    roda = k.join([r1, r2], "roda")
    k.bake_ao([roda], samples=8, dist=.2, ground=False, strength=.2)
    satukan_warna([bodi, roda])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/sepedamotor.glb", export_format='GLB', use_selection=True, export_apply=True, export_yup=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_image_format='NONE')
    print("MODEL sepedamotor", sum(len(p.vertices) - 2 for o in (bodi, roda) for p in o.data.polygons))


D = {n: globals()[n] for n in "drum peti_susun jaring_susun jangkar kursi_meja pagar_kota tong".split()}
for i, w in enumerate(("3a5f8a", "a82a20", "d8d8d4")):
    D["parkir_a%d" % i] = lambda w=w: parkir_a(w)
for i, w in enumerate(("d8d4c8", "2a4a6a")):
    D["parkir_b%d" % i] = lambda w=w: parkir_b(w)
for i, w in enumerate(("2f8a5a", "c8781a")):
    D["parkir_c%d" % i] = lambda w=w: parkir_c(w)
for i, w in enumerate(("b01818", "1a4a8a", "22252a")):
    D["motor%d" % i] = lambda w=w: motor_parkir(w)
for i in range(3):
    D["pedagang%d" % i] = lambda i=i: pedagang(i)
for n, f in D.items():
    if WHICH and n not in WHICH:
        continue
    reset()
    f()
    simpan(n, OUT, .9, .55)
if not WHICH or "sepedamotor" in WHICH:
    reset()
    sepedamotor()
