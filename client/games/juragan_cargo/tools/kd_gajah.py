"""Kendaraan 5: "Gajah" — truk bak kayu tinggi rancangan sendiri: papan kayu berbingkai, topi kabin, roda belakang ganda."""
import bpy
from mathutils import Matrix, Vector

import kd_bak
import kd_banteng
from kd_dasar import box, lathe, rrect, sweep, tube

C = dict(AF=2.08, AR=-2.20, R=.45, TX=.86, Y0=.98, Y1=-3.62, W=1.12, FZ=1.18, H=1.05, WB=.24, ZT=2.60)
ST = [[(x * 1.06, y + .10, z + .14) for x, y, z in s] for s in kd_banteng.KAB]
SHELL = dict(side_glass=(1, 2, 3), ws=1, rear="cap", arches=[(C["AF"], C["R"] + .03)], arch_r=.53, arch_x=.5)
KABIN = dict(sx=1.22, dy=1.39, dz=.36, y_sekat=2.56, roda="ganda", wiper=(1.59, (-.52, .14), .48), z_spion=1.72, y_belakang=1.30, rak=1.5, rak_y=.20)


class Geser:
    """Memakai detail kabin Banteng pada kabin yang digeser: koordinat masuk dipindah ke badan Gajah."""

    def __init__(self, s):
        self.s = s

    def line(self, pts, w, mat="karet", d=(-1, 0, 0), **k):
        g = .10 if abs(d[0]) > .5 else 0
        return self.s.line([(p[0] + g, p[1] + .14) for p in pts], w, mat, d, **k)

    def patch(self, bentuk, c, *a, **k):
        return self.s.patch(bentuk, (c[0], c[1] + .10, c[2] + .14), *a, **k)

    def hit(self, o, d):
        return self.s.hit((o[0], o[1] + .10, o[2] + .14), d)


def _wajah(sh):
    fd = (0, -1, 0)
    sh.patch(10, (0, 0, 1.17), 1.46, .30, "besi", fd, .006, 24, 7)
    for i in range(9):
        x = -.60 + i * .15
        h, _ = sh.hit((x, 5, 1.17), fd)
        box((x, h.y + .018, 1.17), (.035, .022, .26), "krom", .008, 1)
    sweep([sh.hit((-.70 + k * .14, 5, 1.345), fd)[0] + Vector((0, .018, 0)) for k in range(11)], rrect(.03, .05, .012, 2), "cat")
    for sg, sein in ((1, "sein_kanan"), (-1, "sein_kiri")):
        d = Vector((-sg * .24, -1, 0)).normalized()
        for dx, r in ((.74, .155), (.56, .125)):
            q = Vector((sg * dx, 2.7, .90))
            sh.patch(2, q, r + .03, r + .03, "krom", d, .012, 12, 12)
            sh.patch(2, q, r, r, "lampu_depan", d, .022, 12, 12, thick=.028)
        sh.patch(5, Vector((sg * .87, 2.7, .90)), .07, .15, sein, d, .012, 5, 6, thick=.010)
    path = [(-1.04, 2.56, .64), (-1.01, 2.74, .64), (-.90, 2.86, .64), (-.5, 2.92, .64), (0, 2.93, .64), (.5, 2.92, .64), (.90, 2.86, .64), (1.01, 2.74, .64), (1.04, 2.56, .64)]
    sweep(path, [(.03, -.13), (-.06, -.12), (-.085, -.04), (-.085, .08), (-.05, .13), (.03, .13)], "cat")
    sweep([(p[0] * .96, p[1] + .008, .60) for p in path[2:-2]], [(0, -.03), (-.09, -.026), (-.09, .026), (0, .03)], "boks")
    box((0, 3.03, .66), (.46, .012, .13), "pelat", .003, 1)
    for sg in (1, -1):
        lathe([(0, .030), (.048, .026), (.060, 0), (.068, -.01)], "lampu_sorot", 14, axis='Z').data.transform(kd_bak._ke_depan(sg * .64, 3.00, .64))
    sweep([(-.86, 2.30, 2.20), (-.4, 2.38, 2.30), (0, 2.40, 2.32), (.4, 2.38, 2.30), (.86, 2.30, 2.20)], [(-.12, -.05), (.02, -.01), (.02, .02), (-.12, -.02)], "cat")


def bak_kayu(c):
    y0, y1, W, fz, H = c["Y0"], c["Y1"], c["W"], c["FZ"], c["H"]
    L, yc = y0 - y1, (y0 + y1) / 2
    kd_bak.lantai(c, W - .03)
    n = 5
    t = (H - .10) / n
    papan = lambda i: "papan" if i % 2 else "papan2"
    for sg in (1, -1):
        for i in range(n):
            box((sg * W, yc, fz + .17 + i * t), (.035, L, t - .035), papan(i), .004, 1)
        for i in range(8):
            box((sg * (W + .035), y0 - .06 - i * (L - .12) / 7, fz + H / 2 - .02), (.05, .075, H + .14), "cat", .006, 1)
        for z in (fz + .02, fz + H + .02):
            sweep([(sg * (W + .01), y0, z), (sg * (W + .01), y1, z)], rrect(.085, .07, .012, 1), "cat")
        for i in range(7):       # hiasan wajik
            y = y0 - .06 - (i + .5) * (L - .12) / 7
            box((sg * (W + .024), y, fz + H * .55), (.014, .16, .16), "boks", .003, 1, rot=(.785, 0, 0))
            box((sg * (W + .032), y, fz + H * .55), (.012, .09, .09), "cat", .003, 1, rot=(.785, 0, 0))
    for y, m in ((y0, 1), (y1, -1)):
        for i in range(n):
            box((0, y, fz + .17 + i * t), (2 * W, .035, t - .035), papan(i), .004, 1)
        for x in (-W + .03, -W * .5, 0, W * .5, W - .03):
            box((x, y + m * .035, fz + H / 2 - .02), (.075, .05, H + .14), "cat", .006, 1)
        sweep([(-W, y, fz + H + .02), (W, y, fz + H + .02)], rrect(.085, .07, .012, 1), "cat")
    for i in range(3):           # sekat tinggi di atas kabin
        box((0, y0 + .02, fz + H + .14 + i * .15), (2 * W, .04, .12), papan(i), .004, 1)
    for x in (-W + .03, 0, W - .03):
        box((x, y0 + .055, fz + H + .26), (.08, .05, .54), "cat", .006, 1)
    zt = fz + H + .53
    sweep([(-W - .02, y0 + .02, zt), (W + .02, y0 + .02, zt)], rrect(.09, .07, .012, 1), "cat")
    kd_bak._lampu_kolong(dict(c, FZ=fz - .03))


def detail(sh):
    c = C
    lama = set(bpy.data.objects)
    kd_banteng.kabin(Geser(sh), c)
    for o in set(bpy.data.objects) - lama:
        if not o.name.startswith(("ln", "pt")):       # yang diproyeksikan sudah di tempatnya
            o.data.transform(Matrix.Translation((0, .10, .14)) @ Matrix.Diagonal((1.05, 1, 1, 1)))
    _wajah(sh)
    kd_bak.rongga(c["AF"], c["R"], .44, .98, .55)
    bak_kayu(c)
    kd_bak.sasis(c, 2.65)
    box((-.74, -.35, .76), (.34, .95, .40), "velg", .08, 3)
    box((.76, -.10, .76), (.32, .60, .36), "besi", .02, 2)
    for sg in (1, -1):
        for z in (.62, .80):
            tube([(sg * 1.02, .55, z), (sg * 1.02, -1.55, z)], .018, "boks", 6)
