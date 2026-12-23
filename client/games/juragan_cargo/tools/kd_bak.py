"""Bak dan sasis pickup, berparameter. c: AF, AR, R (poros & jari roda), TX (x roda), Y0, Y1, W, FZ, H (bak)."""
import math

import bmesh
import bpy
from mathutils import Vector

from kd_dasar import box, lathe, link, mirror, new_obj, rrect, sweep, tube
from kd_shell import potong_roda


def lantai(c, w):
    y0, y1, fz = c["Y0"], c["Y1"], c["FZ"]
    box((0, (y0 + y1) / 2, fz - .02), (2 * w, y0 - y1, .04), "lantai_bak")
    n = int(2 * w / .14)
    for i in range(n):
        box((-w + .07 + i * (2 * w - .14) / (n - 1), (y0 + y1) / 2, fz + .004), (.05, y0 - y1 - .06, .012), "lantai_bak", .004, 1)


def bak_papan(c, ribs=6, tangga=True):
    """Bak tiga sisi bukaan (dinding rata berusuk) — gaya pickup niaga."""
    y0, y1, W, fz, H = c["Y0"], c["Y1"], c["W"], c["FZ"], c["H"]
    L, yc = y0 - y1, (y0 + y1) / 2
    lantai(c, W - .02)
    for sg in (1, -1):
        x = sg * W
        box((x, yc, fz + H / 2 - .02), (.034, L, H + .04), "cat", .006, 2)
        sweep([(x, y0, fz + H), (x, y1, fz + H)], rrect(.052, .034, .012, 2), "cat")
        for i in range(ribs):
            box((x + sg * .022, y0 - .17 - i * (L - .34) / (ribs - 1), fz + H / 2 - .02), (.022, .055, H - .05), "cat", .009, 2)
        sweep([(x + sg * .019, y0 - .03, fz + .02), (x + sg * .019, y1 + .03, fz + .02)], rrect(.02, .05, .006, 1), "cat")
        for i in range(3):
            box((x + sg * .035, y0 - .35 - i * (L - .7) / 2, fz - .02), (.02, .09, .045), "besi", .005, 1)
        for y in (y0 - .03, y1 + .03):
            box((sg * (W + .002), y, fz + H / 2), (.05, .05, H + .05), "besi", .008, 2)
        box((x + sg * .035, y1 + .09, fz + H - .06), (.018, .11, .025), "krom", .006, 1)
    box((0, y1, fz + H / 2 - .02), (2 * W - .06, .034, H + .04), "cat", .006, 2)
    sweep([(-W + .03, y1, fz + H), (W - .03, y1, fz + H)], rrect(.052, .034, .012, 2), "cat")
    box((0, y1 - .020, fz + H / 2 - .01), (W * 1.4, .014, H * .55), "cat", .006, 2)
    for x in (-W * .85, W * .85):
        box((x, y1 - .022, fz + H / 2 - .02), (.06, .022, H - .05), "cat", .009, 2)
    box((0, y0, fz + H / 2), (2 * W, .034, H), "cat", .006, 2)
    if tangga:      # rangka pelindung kabin
        ry, zt, w = y0 - .015, c["ZT"], W - .09
        for x in (-w, w):
            tube([(x, ry, fz + H), (x, ry, zt - .04), (x * .985, ry, zt - .01), (x * .94, ry, zt)], .021, "besi", 10)
        tube([(-w * .95, ry, zt), (w * .95, ry, zt)], .021, "besi", 10)
        zm = fz + H + (zt - fz - H) * .42
        tube([(-w, ry, zm), (w, ry, zm)], .015, "besi", 8)
        for i in range(7):
            x = -w * .75 + i * w * .25
            tube([(x, ry, fz + H), (x, ry, zt)], .008, "besi", 6)
    _lampu_kolong(c)


def _lampu_kolong(c):
    y1, W, z = c["Y1"], c["W"], c["FZ"] - .125
    box((0, y1 - .02, z - .155), (W * 1.83, .07, .11), "besi", .014, 2)
    for sg, sein in ((1, "sein_kanan"), (-1, "sein_kiri")):
        x = sg * (W - .13)
        box((x, y1 - .015, z), (.27, .075, .135), "karet", .012, 2)
        box((x + sg * .065, y1 - .056, z), (.105, .018, .108), "lampu_rem", .008, 2)
        box((x - sg * .025, y1 - .056, z), (.062, .018, .108), sein, .008, 2)
        box((x - sg * .088, y1 - .056, z), (.050, .018, .108), "lampu_mundur", .008, 2)
        box((x - sg * .15, y1 - .02, z - .065), (.02, .04, .12), "besi")
    box((0, y1 - .04, z - .02), (.42, .012, .13), "pelat", .003, 1)
    box((0, y1 - .02, z + .06), (.30, .05, .03), "karet", .008, 1)


def bak_menyatu(c, prof, arch_r):
    """Bak bergaya menyatu: dinding ganda mengikuti penampang bodi prof [(x,z)], ada lengkung roda."""
    y0, y1, W, fz, H = c["Y0"], c["Y1"], c["W"], c["FZ"], c["H"]
    zt = fz + H
    lantai(c, W)

    def xz(z):
        for (xa, za), (xb, zb) in zip(prof[:-1], prof[1:]):
            if z <= zb:
                t = max(0, (z - za) / (zb - za))
                t = t * t * (3 - 2 * t) if za == prof[0][1] else t
                return xa + (xb - xa) * t
        return prof[-1][0]
    bm = bmesh.new()
    ny, nz = 36, 14
    z0 = prof[0][1]
    g = [[bm.verts.new((xz(z0 + (zt - z0) * j / nz) - (.018 if abs(j / nz - .72) < .05 else 0), y0 + (y1 - y0) * i / ny, z0 + (zt - z0) * j / nz)) for j in range(nz + 1)] for i in range(ny + 1)]
    for i in range(ny):
        for j in range(nz):
            bm.faces.new((g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]))
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    potong_roda(bm, c["AR"], c["R"] + .03, arch_r, .5, z0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    if sum(f.normal.x * f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    mirror(new_obj("sisi", bm, "cat", True, 35))
    xo = prof[-1][0]
    for sg in (1, -1):
        box((sg * W, (y0 + y1) / 2, fz + H / 2), (.03, y0 - y1, H), "cat", .004, 1)
        xm = (xo + W) / 2 - .003
        box((sg * xm, (y0 + y1) / 2, zt + .008), (xo - W + .035, y0 - y1, .035), "plastik", .012, 2)
        box((sg * (xo - .03), y1 + .02, (zt + z0) / 2 + .05), (.10, .05, zt - z0 - .10), "cat", .015, 2)
        sein = "sein_kanan" if sg > 0 else "sein_kiri"
        zc = zt - .23
        box((sg * (xo - .035), y1 - .012, zc), (.115, .06, .40), "karet", .012, 2)
        box((sg * (xo - .035), y1 - .040, zc + .085), (.09, .03, .19), "lampu_rem", .012, 2)
        box((sg * (xo - .035), y1 - .040, zc - .055), (.09, .03, .070), sein, .010, 2)
        box((sg * (xo - .035), y1 - .040, zc - .135), (.09, .03, .065), "lampu_mundur", .010, 2)
    box((0, y0, fz + H / 2 - .05), (2 * W + .1, .04, H + .1), "cat", .006, 2)
    # pintu belakang tebal
    box((0, y1, fz + H / 2 - .05), (2 * (xo - .10), .06, H + .08), "cat", .014, 2)
    box((0, y1 - .028, fz + H * .52), (1.20, .018, H * .42), "cat", .008, 2)
    box((0, y1 - .02, zt - .01), (2 * (xo - .10), .085, .035), "plastik", .012, 2)
    box((0, y1 - .036, zt - .07), (.24, .02, .055), "karet", .010, 2)
    box((0, y1 + .01, (z0 + fz) / 2 + .02), (2 * (xo - .08), .03, fz - z0 - .04), "cat", .008, 2)
    # bumper belakang baja
    box((0, y1 - .10, z0 + .03), (1.60, .17, .17), "besi", .03, 3)
    for sg in (1, -1):
        box((sg * .84, y1 - .06, z0 + .03), (.20, .16, .16), "besi", .03, 2, rot=(0, 0, sg * .35))
    box((0, y1 - .10, z0 + .122), (.95, .14, .012), "karet", .003, 1)
    box((0, y1 - .190, z0 + .03), (.42, .012, .125), "pelat", .003, 1)


def batang_gagah(c, zt):
    """Rangka guling dengan lampu sorot di belakang kabin."""
    y0, W, z0 = c["Y0"], c["W"] + .06, c["FZ"] + c["H"]
    for dy in (-.10, -.34):
        tube([(-W, y0 + dy - .05, z0), (-W, y0 + dy - .03, zt - .16), (-W + .05, y0 + dy - .02, zt - .05), (-W + .17, y0 + dy - .02, zt),
              (W - .17, y0 + dy - .02, zt), (W - .05, y0 + dy - .02, zt - .05), (W, y0 + dy - .03, zt - .16), (W, y0 + dy - .05, z0)], .034, "besi", 12)
    for sg in (1, -1):
        tube([(sg * (W - .04), y0 - .36, zt - .06), (sg * W, y0 - .62, zt - .22), (sg * W, y0 - 1.25, z0 + .02)], .030, "besi", 10)
        for y in (y0 - .15, y0 - .39, y0 - 1.25):
            box((sg * W, y, z0 + .03), (.11, .13, .02), "besi", .005, 1)
        for y in (-.03, -.27):
            tube([(sg * W, y0 - .13, z0 + .30), (sg * W, y0 - .37, z0 + .30)], .018, "besi", 8)
    for x in (-.45, -.15, .15, .45):
        lathe([(0, -.05), (.06, -.045), (.085, .0), (.09, .035), (.08, .035)], "besi", 18, axis='Z').data.transform(_ke_depan(x, y0 - .10, zt + .11))
        lathe([(.08, .03), (.05, .042), (0, .046)], "lampu_sorot", 18, axis='Z').data.transform(_ke_depan(x, y0 - .10, zt + .11))
        box((x, y0 - .12, zt + .03), (.03, .03, .06), "besi")


def _ke_depan(x, y, z):
    from mathutils import Matrix
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(-math.pi / 2, 4, 'X')


def rongga(ay, R, x0, x1, r):
    for sg in (1, -1):
        bm = bmesh.new()
        rows = []
        for i in range(13):
            a = math.radians(-20 + 220 * i / 12)
            rows.append([bm.verts.new((sg * x, ay + r * math.cos(a), R + .03 + r * math.sin(a))) for x in (x0, x1)])
        for a, b in zip(rows[:-1], rows[1:]):
            bm.faces.new((a[0], a[1], b[1], b[0]))
        bm.faces.new([q[0] for q in rows])
        me = new_obj("well", bm, "karet", True, 40).data.copy()
        me.flip_normals()
        link(bpy.data.objects.new("well2", me))


def fender(ay, R, x, r, w=.085):
    """Lis lengkung roda plastik hitam menonjol."""
    pts = [math.radians(-12 + 204 * i / 24) for i in range(25)]
    for sg in (1, -1):
        path = [(sg * x, ay + r * math.cos(a), R + .03 + r * math.sin(a)) for a in pts]
        bm = bmesh.new()
        rows = []
        for (px, py, pz) in path:
            d = Vector((0, py - ay, pz - R - .03)).normalized()
            p = Vector((px, py, pz))
            rows.append([bm.verts.new(p + d * o + Vector((sg * q, 0, 0))) for o, q in ((w, .0), (w * .8, .030), (.0, .055), (-.02, .045), (-.02, -.06))])
        for a, b in zip(rows[:-1], rows[1:]):
            for j in range(4):
                bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
        for q in (rows[0], rows[-1]):
            bm.faces.new(q)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.normal_update()
        if sum(f.normal.x * f.calc_area() for f in bm.faces) * sg < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        new_obj("fender", bm, "plastik", True, 35)


def sasis(c, yf, spatbor=True):
    AF, AR, R, tx, y1 = c["AF"], c["AR"], c["R"], c["TX"], c["Y1"]
    zr = c["FZ"] - .22
    L = yf - y1
    for sg in (1, -1):
        box((sg * .42, (yf + y1) / 2, zr), (.07, L - .2, .12), "besi", .008, 1)
        for k in range(3):
            l, z = .58 - k * .14, R + .06 - k * .012
            sweep([(sg * .57, AR + l, z + .09), (sg * .57, AR + l * .5, z + .02), (sg * .57, AR, z), (sg * .57, AR - l * .5, z + .02), (sg * .57, AR - l, z + .09)],
                  [(-.03, -.005), (.03, -.005), (.03, .005), (-.03, .005)], "besi")
        if spatbor:
            sweep([(sg * tx, AR + (R + .10) * math.cos(a), R + .02 + (R + .07) * math.sin(a)) for a in [math.radians(8 + 164 * i / 12) for i in range(13)]],
                  [(-.12, -.004), (.12, -.004), (.12, .008), (-.12, .008)], "karet")
        box((sg * tx, AR - R - .11, R - .02), (.26, .012, R * .95), "karet", .003, 1)
        box((sg * tx, AF - R - .12, R - .04), (.20, .012, R * .70), "karet", .003, 1)
        tube([(sg * .30, AF, R + .04), (sg * (tx - .05), AF, R)], .030, "besi")
        tube([(sg * .45, AF - .05, R + .35), (sg * .60, AF, R + .02)], .028, "krom")   # peredam kejut
    for t in (.04, .30, .55, .78, .96):
        box((0, yf - .1 - (L - .2) * t, zr), (.80, .06, .09), "besi", .006, 1)
    tube([(-tx + .05, AR, R), (tx - .05, AR, R)], .045, "besi", 10)
    lathe([(0, -.11), (.10, -.08), (.145, 0), (.10, .08), (0, .11)], "besi", 14, center=(0, AR, R))
    tube([(0, AR, R + .02), (0, AF - 1.2, zr - .04)], .034, "besi")
    ym = (AF + AR) / 2
    box((-.62, ym - .5, zr - .03), (.32, .60, .24), "besi", .03, 2)
    tube([(.25, AF - .5, zr - .16), (.28, ym - .3, zr - .16), (.52, AR + .3, zr - .12), (.54, y1 + .1, zr - .14)], .026, "besi", 8)
    box((.27, ym - .3, zr - .15), (.20, .50, .12), "besi", .04, 3)
