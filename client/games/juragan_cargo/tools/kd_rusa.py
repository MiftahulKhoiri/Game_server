"""Kendaraan 7: "Rusa Gunung" - truk sayur bergaya truk hias rancangan sendiri: kabin tegak, bak tinggi bergambar, lampu hias,
penahan lumpur panjang. Terpalnya dibuat di game (scripts/terpal.gd) supaya bentuk dan warnanya bisa dipilih."""
import bpy
from mathutils import Vector

import kd_bak
import kd_banteng
from kd_dasar import M, box, lathe, new_obj, rrect, sweep, tube
from kd_geser import pakai

G = (1.07, .14, .06)
C = dict(AF=2.10, AR=-2.10, R=.42, TX=.89, Y0=1.02, Y1=-3.48, W=1.13, FZ=1.03, H=1.26, WB=.23)
# kaca depan lebih tegak daripada Banteng: tepi depan atap dimajukan
_K = [list(s) for s in kd_banteng.KAB]
_K[2] = [p if i < 5 else (p[0], p[1] + .17, p[2] + .02) for i, p in enumerate(_K[2])]
_K[1] = [(x, y + (.03 if i > 4 else 0), z - (.03 if i > 4 else 0)) for i, (x, y, z) in enumerate(_K[1])]
ST = [[(x * G[0], y + G[1], z + G[2]) for x, y, z in s] for s in _K]
SHELL = dict(side_glass=(1, 2, 3), ws=1, rear="cap", arches=[(C["AF"], C["R"] + .03)], arch_r=.51, arch_x=.5)
KABIN = dict(sx=1.23, dy=1.43, dz=.28, y_sekat=2.60, roda="ganda", wiper=(1.49, (-.52, .14), .48), z_spion=1.72, y_belakang=1.34, rak=1.5, rak_y=.20)


def lukis(quad, uv):
    """Bidang bergambar: uv = (u0, u1, y atas, y bawah) dalam piksel lembar 1024."""
    import bmesh
    bm = bmesh.new()
    ly = bm.loops.layers.uv.new("UVMap")
    f = bm.faces.new([bm.verts.new(v) for v in quad])       # kiri-bawah, kanan-bawah, kanan-atas, kiri-atas (dilihat dari luar)
    u0, u1, a, b = (q / 1024 for q in uv)
    for l, q in zip(f.loops, ((u0, 1 - b), (u1, 1 - b), (u1, 1 - a), (u0, 1 - a))):
        l[ly].uv = q
    return new_obj("lk", bm, "lukis", False, 0)


def _wajah(sh):
    fd = (0, -1, 0)
    sh.patch(8, (0, 0, 1.10), 1.44, .22, "karet", fd, .006, 24, 6)
    for z in (1.04, 1.10, 1.16):
        sweep([sh.hit((-.64 + k * .128, 5, z), fd)[0] + Vector((0, .016, 0)) for k in range(11)], rrect(.022, .024, .008, 1), "krom")
    y = sh.hit((0, 5, 1.10), fd)[0].y
    lathe([(0, .060), (.090, .054), (.104, .038), (.104, 0)], "krom", 20, axis='Z').data.transform(kd_bak._ke_depan(0, y, 1.10))
    lathe([(0, .066), (.074, .062), (.080, .050)], "cat", 20, axis='Z').data.transform(kd_bak._ke_depan(0, y, 1.10))
    for sg, sein in ((1, "sein_kanan"), (-1, "sein_kiri")):
        d = Vector((-sg * .24, -1, 0)).normalized()
        q = Vector((sg * .78, 2.75, .84))
        sh.patch(4, q, .34, .22, "krom", d, .012, 12, 10)
        sh.patch(3, q + Vector((-sg * .055, 0, 0)), .17, .165, "lampu_depan", d, .024, 10, 8, thick=.022)
        sh.patch(3, q + Vector((sg * .105, 0, 0)), .085, .150, sein, d, .022, 6, 8, thick=.012)
    # bumper rendah menyambung ke bawah, dengan lampu hias berjajar
    path = [(-1.05, 2.56, .50), (-1.03, 2.75, .50), (-.93, 2.89, .50), (-.5, 2.95, .50), (0, 2.96, .50), (.5, 2.95, .50), (.93, 2.89, .50), (1.03, 2.75, .50), (1.05, 2.56, .50)]
    sweep(path, [(.03, -.21), (-.07, -.20), (-.10, -.10), (-.09, .06), (-.05, .13), (.03, .13)], "cat")
    sweep([(p[0] * .97, p[1] + .012, .60) for p in path[1:-1]], [(0, -.022), (-.092, -.018), (-.092, .018), (0, .022)], "krom")
    box((0, 3.068, .50), (.46, .012, .13), "pelat", .003, 1)
    for i in range(9):
        x = -.80 + i * .20
        if abs(x) > .30:
            box((x, 3.05 - .07 * abs(x) ** 3, .36), (.055, .03, .032), "lampu_sorot", .008, 1)
    for sg in (1, -1):
        lathe([(0, .030), (.050, .026), (.060, 0), (.070, -.01)], "lampu_sorot", 14, axis='Z').data.transform(kd_bak._ke_depan(sg * .66, 3.035, .50))
    # topi kabin bertulisan
    w, z0, z1 = .92, 2.06, 2.36
    lukis([(w, 2.565, z0), (-w, 2.565, z0), (-w * .98, 2.665, z1), (w * .98, 2.665, z1)], (0, 1024, 884, 954))
    box((0, 2.545, (z0 + z1) / 2 + .005), (2 * w + .03, .03, z1 - z0 + .02), "karet", .008, 1, rot=(-.32, 0, 0))
    for i in range(7):
        box((-.78 + i * .26, 2.66, z1 + .03), (.075, .05, .035), "lampu_sorot" if i % 2 else "lampu_rem", .010, 1)
    for x in (-.80, 0, .80):
        tube([(x, 2.62, z1 - .02), (x, 2.30, 2.29)], .012, "krom", 6)
    # dua terompet udara di atap
    for sg in (1, -1):
        lathe([(0, 0), (.016, 0), (.018, .34), (.030, .42), (.062, .50), (.056, .50), (.02, .42)], "krom", 12, axis='Z').data.transform(kd_bak._ke_depan(sg * .30, 1.98, 2.40))


def bak_hias(c):
    y0, y1, W, fz, H = c["Y0"], c["Y1"], c["W"], c["FZ"], c["H"]
    L, yc = y0 - y1, (y0 + y1) / 2
    kd_bak.lantai(c, W - .03)
    papan = lambda i: "papan" if i % 2 else "papan2"
    zg = fz + .70                                                         # batas atas dinding bergambar
    celah = [fz + .82, fz + .98, fz + 1.14]
    n = 8
    tiang = [y0 - .04 - i * (L - .08) / n for i in range(n + 1)]
    for sg in (1, -1):
        box((sg * W, yc, (fz + zg) / 2 + .02), (.034, L, zg - fz - .02), "papan2", .004, 1)
        x = sg * (W + .0185)
        ym = yc
        # gambar dibaca kiri ke kanan di kedua sisi
        for a, b, uv in (((y0, ym, (0, 1024, 0, 282)), (ym, y1, (0, 1024, 282, 564))) if sg < 0 else ((y1, ym, (0, 1024, 0, 282)), (ym, y0, (0, 1024, 282, 564)))):
            lukis([(x, a, fz + .05), (x, b, fz + .05), (x, b, zg), (x, a, zg)], uv)
        for i, z in enumerate(celah):
            box((sg * W, yc, z), (.030, L, .090), papan(i), .004, 1)
        for i, y in enumerate(tiang):
            box((sg * (W + .038), y, fz + H / 2 - .02), (.042, .050 if 0 < i < n else .080, H + .08), "cat", .006, 1)
        for z, m in ((fz + .01, "cat"), (zg + .02, "krom"), (fz + H, "cat")):
            sweep([(sg * (W + .014), y0, z), (sg * (W + .014), y1, z)], rrect(.080, .055 if m != "krom" else .030, .010, 1), m)
        for i in range(n):                                                # lampu hias kecil dan kait tali
            y = (tiang[i] + tiang[i + 1]) / 2
            box((sg * (W + .058), y, fz + .010), (.016, .050, .026), ["lampu_rem", "lampu_sorot"][i % 2], .004, 1)
            tube([(sg * (W + .05), y - .04, fz - .035), (sg * (W + .085), y, fz - .055), (sg * (W + .05), y + .04, fz - .035)], .007, "krom", 5)
    for y, m in ((y0, 1), (y1, -1)):
        box((0, y, (fz + zg) / 2 + .02), (2 * W, .034, zg - fz - .02), "papan2", .004, 1)
        for i, z in enumerate(celah):
            box((0, y, z), (2 * W, .030, .090), papan(i), .004, 1)
        for x in (-W + .02, -W * .36, W * .36, W - .02):
            box((x, y + m * .036, (zg + fz + H) / 2 + .01 if m < 0 and abs(x) < 1 else fz + H / 2 - .02), (.070, .045, H - (zg - fz) if m < 0 and abs(x) < 1 else H + .08), "cat", .006, 1)
        for z, q in ((fz + .01, "cat"), (zg + .02, "krom"), (fz + H, "cat")):
            sweep([(-W, y + m * .010, z), (W, y + m * .010, z)], rrect(.080, .055 if q != "krom" else .030, .010, 1), q)
    lukis([(-W + .06, y1 - .0185, fz + .05), (W - .06, y1 - .0185, fz + .05), (W - .06, y1 - .0185, zg), (-W + .06, y1 - .0185, zg)], (0, 1024, 564, 884))
    # papan kepala bak di belakang kabin
    for i in range(2):
        box((0, y0 + .01, fz + H + .10 + i * .13), (2 * W, .035, .11), papan(i), .004, 1)
    for x in (-W + .03, 0, W - .03):
        box((x, y0 + .040, fz + H + .13), (.07, .045, .32), "cat", .006, 1)
    kd_bak._lampu_kolong(dict(c, FZ=fz - .02))
    for i in range(11):                                                   # deret lampu ekor
        box((-W + .13 + i * (2 * W - .26) / 10, y1 - .058, fz + H), (.06, .014, .028), "lampu_rem" if i % 2 else "lampu_sorot", .004, 1)


def detail(sh):
    c = C
    lama = set(bpy.data.objects)
    pakai(sh, *G, lambda g: kd_banteng.kabin(g, c))
    _wajah(sh)
    kd_bak.rongga(c["AF"], c["R"], .46, 1.00, .53)
    bak_hias(c)
    kd_bak.sasis(c, 2.68)
    box((-.76, -.45, .70), (.34, .95, .38), "krom", .10, 4)               # tangki mengilap
    box((.78, -.35, .70), (.32, .60, .36), "velg", .02, 2)
    y1 = c["Y1"]
    for sg in (1, -1):
        for z in (.54, .72):                                              # pelindung samping
            sweep([(sg * 1.07, .62, z), (sg * 1.07, -1.45, z)], rrect(.026, .06, .008, 1), "cat" if z < .6 else "krom")
        for i in range(6):
            box((sg * 1.09, .45 - i * .36, .54), (.014, .045, .026), "lampu_sorot" if i % 2 else "lampu_rem", .004, 1)
        # penahan lumpur panjang bergambar di belakang roda
        yb = c["AR"] - c["R"] - .30
        x0, x1 = sg * .62, sg * 1.12
        a, b = min(x0, x1), max(x0, x1)
        box(((a + b) / 2, yb, .53), (b - a, .014, .74), "karet", .003, 1)
        lukis([(a + .02, yb - .009, .19), (b - .02, yb - .009, .19), (b - .02, yb - .009, .36), (a + .02, yb - .009, .36)], (0, 128, 954, 1024))
        box(((a + b) / 2, yb - .008, .175), (b - a, .02, .03), "krom", .004, 1)
