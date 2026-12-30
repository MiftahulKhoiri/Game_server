"""Kendaraan 6: "Kuda Nil" - truk boks rancangan sendiri: boks tertutup besar, corong angin, dua daun pintu belakang."""
import bmesh
from mathutils import Vector

import kd_bak
import kd_banteng
from kd_dasar import box, join, lathe, mirror, new_obj, new_since, objs, rrect, set_origin, sweep, tube
from kd_geser import pakai

G = (1.10, .12, .20)
C = dict(AF=2.10, AR=-2.25, R=.44, TX=.90, Y0=1.00, Y1=-3.70, W=1.16, FZ=1.10, H=2.16, WB=.23)
ST = [[(x * G[0], y + G[1], z + G[2]) for x, y, z in s] for s in kd_banteng.KAB]
SHELL = dict(side_glass=(1, 2, 3), ws=1, rear="cap", arches=[(C["AF"], C["R"] + .03)], arch_r=.53, arch_x=.5)
KABIN = dict(sx=1.26, dy=1.41, dz=.42, y_sekat=2.58, roda="ganda", wiper=(1.65, (-.54, .14), .50), z_spion=1.72, y_belakang=1.32, rak=1.5, rak_y=.20)


def _wajah(sh):
    fd = (0, -1, 0)
    # mulut lebar: bidang hitam rendah dengan empat palang tebal
    sh.patch(9, (0, 0, 1.12), 1.50, .40, "besi", fd, .006, 24, 9)
    for z in (1.00, 1.08, 1.16, 1.24):
        sweep([sh.hit((-.66 + k * .132, 5, z), fd)[0] + Vector((0, .018, 0)) for k in range(11)], rrect(.03, .034, .010, 2), "velg")
    sweep([sh.hit((-.74 + k * .148, 5, 1.36), fd)[0] + Vector((0, .016, 0)) for k in range(11)], rrect(.03, .05, .012, 2), "krom")
    y = sh.hit((0, 5, 1.12), fd)[0].y
    box((0, y + .045, 1.12), (.34, .016, .11), "cat", .012, 2)
    for sg, sein in ((1, "sein_kanan"), (-1, "sein_kiri")):
        d = Vector((-sg * .24, -1, 0)).normalized()
        q = Vector((sg * .80, 2.7, .90))
        sh.patch(6, q, .36, .19, "karet", d, .010, 12, 8)
        for dx in (-.075, .075):
            sh.patch(4, q + Vector((sg * dx, 0, .012)), .125, .125, "krom", d, .018, 8, 8)
            sh.patch(3, q + Vector((sg * dx, 0, .012)), .100, .100, "lampu_depan", d, .026, 8, 8, thick=.016)
        sh.patch(6, q - Vector((0, 0, .075)), .31, .028, sein, d, .020, 10, 3)
    path = [(-1.09, 2.58, .62), (-1.07, 2.76, .62), (-.96, 2.90, .62), (-.5, 2.96, .62), (0, 2.97, .62), (.5, 2.96, .62), (.96, 2.90, .62), (1.07, 2.76, .62), (1.09, 2.58, .62)]
    sweep(path, [(.03, -.15), (-.06, -.14), (-.10, -.05), (-.10, .07), (-.06, .13), (.03, .13)], "cat")
    sweep([(p[0] * .93, p[1] + .006, .56) for p in path[2:-2]], [(0, -.06), (-.10, -.05), (-.10, .03), (0, .04)], "karet")
    box((0, 3.075, .66), (.46, .012, .13), "pelat", .003, 1)
    for sg in (1, -1):
        lathe([(0, .030), (.046, .026), (.056, 0), (.066, -.01)], "lampu_sorot", 14, axis='Z').data.transform(kd_bak._ke_depan(sg * .70, 3.045, .58))


def _corong():
    """Penahan angin dari atap kabin naik ke atap boks."""
    bm = bmesh.new()
    pr = [(2.22, 2.40), (2.00, 2.62), (1.72, 2.86), (1.42, 3.06), (1.12, 3.17)]
    rows = []
    for y, z in pr:
        w = .80 + .22 * (2.22 - y) / 1.1
        rows.append([bm.verts.new(p) for p in ((-w, y - .10, 2.34), (-w * .98, y - .03, z - .10), (-w * .84, y, z), (0, y + .02, z + .025), (w * .84, y, z), (w * .98, y - .03, z - .10), (w, y - .10, 2.34))])
    for a, b in zip(rows[:-1], rows[1:]):
        for i in range(6):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.normal_update()
    if sum(f.normal.z for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    ob = new_obj("corong", bm, "cat", True, 45)
    dalam = ob.data.copy()
    dalam.flip_normals()
    from kd_dasar import M, link
    import bpy
    q = link(bpy.data.objects.new("corong_d", dalam))
    q.data.materials.clear()
    q.data.materials.append(M("plastik"))
    for v in q.data.vertices:
        v.co.z -= .012


def boks(c):
    y0, y1, W, fz, H = c["Y0"], c["Y1"], c["W"], c["FZ"], c["H"]
    L, yc, zt = y0 - y1, (y0 + y1) / 2, fz + H
    kd_bak.lantai(c, W - .03)
    zs = fz + .78                                   # batas bidang bercat dan bidang terang
    for sg in (1, -1):
        x = sg * W
        box((x, yc, (fz + zs) / 2), (.05, L, zs - fz), "cat", .004, 1)
        box((x, yc, (zs + zt) / 2), (.05, L, zt - zs), "boks", .004, 1)
        n = 15
        for i in range(n):                          # rusuk panel
            y = y0 - .16 - i * (L - .32) / (n - 1)
            box((x + sg * .030, y, (zs + zt) / 2), (.018, .05, zt - zs - .10), "boks", .006, 1)
        for i in range(8):
            y = y0 - .16 - i * (L - .32) / 7
            box((x + sg * .030, y, (fz + zs) / 2), (.018, .06, zs - fz - .10), "cat", .006, 1)
        sweep([(x + sg * .032, y0, zs), (x + sg * .032, y1, zs)], rrect(.03, .07, .008, 1), "velg")
        for z, m in ((fz + .02, "besi"), (zt - .02, "velg")):
            sweep([(x + sg * .012, y0 + .02, z), (x + sg * .012, y1 - .01, z)], rrect(.09, .10, .014, 1), m)
        for y in (y0, y1):
            box((x + sg * .008, y, (fz + zt) / 2), (.085, .085, H), "velg", .012, 1)
        for i in range(3):                          # lampu tepi
            box((x + sg * .062, y0 - .5 - i * (L - 1) / 2, fz + .02), (.016, .09, .035), "sein_kanan" if sg > 0 else "sein_kiri", .004, 1)
    box((0, y0, (fz + zt) / 2), (2 * W, .05, H), "boks", .004, 1)
    box((0, yc, zt), (2 * W, L, .05), "boks", .006, 1)
    for i in range(9):
        box((0, y0 - .3 - i * (L - .6) / 8, zt + .03), (2 * W - .2, .05, .014), "boks", .004, 1)
    # bingkai pintu belakang
    box((0, y1 - .005, zt - .11), (2 * W + .08, .09, .26), "cat", .012, 2)
    box((0, y1 - .02, fz - .02), (2 * W + .06, .11, .12), "velg", .010, 1)
    for x in (-.70, -.35, 0, .35, .70):
        box((x, y1 - .055, zt + .01), (.11, .016, .030), "lampu_rem", .004, 1)
    kd_bak._lampu_kolong(dict(c, FZ=fz - .05))


def _pintu(c, sg):
    """Satu daun pintu; engsel di tepi luar supaya bisa diayun terbuka di game."""
    a = objs()
    y, W, z0, z1 = c["Y1"] - .025, c["W"] - .045, c["FZ"] + .05, c["FZ"] + c["H"] - .25
    m = W / 2
    box((sg * m, y, (z0 + z1) / 2), (W - .012, .045, z1 - z0), "boks", .008, 1)
    box((sg * m, y - .026, z0 + .34), (W - .16, .012, .56), "cat", .006, 1)
    for z in (z0 + .72, z1 - .10):
        box((sg * m, y - .026, z), (W - .12, .012, .035), "velg", .004, 1)
    for k in (.16, .46):                            # batang pengunci dan gagang
        x = sg * k
        tube([(x, y - .050, z0 + .02), (x, y - .050, z1 - .02)], .017, "krom", 8)
        for z in (z0 + .10, (z0 + z1) / 2, z1 - .10):
            box((x, y - .036, z), (.075, .035, .05), "besi", .006, 1)
        box((x + sg * .09, y - .062, z0 + .95), (.22, .018, .035), "krom", .006, 1)
    for i in range(4):
        box((sg * (W - .01), y - .02, z0 + .15 + i * (z1 - z0 - .3) / 3), (.09, .05, .10), "besi", .008, 1)
    o = join(new_since(a), "pintu_kanan" if sg > 0 else "pintu_kiri")
    set_origin(o, (sg * W, y, z0))
    return o


def tambahan(sh):
    return [_pintu(C, 1), _pintu(C, -1)]


def detail(sh):
    c = C
    pakai(sh, *G, lambda g: kd_banteng.kabin(g, c))
    _wajah(sh)
    _corong()
    kd_bak.rongga(c["AF"], c["R"], .46, 1.02, .55)
    boks(c)
    kd_bak.sasis(c, 2.70)
    box((-.78, -.45, .74), (.34, 1.05, .42), "velg", .09, 3)         # tangki
    for y in (-.15, -.75):
        box((-.78, y, .74), (.36, .05, .44), "besi", .09, 3)
    box((.80, -.20, .74), (.32, .66, .38), "besi", .02, 2)
    for sg in (1, -1):                                               # pelindung samping
        for z in (.60, .80):
            sweep([(sg * 1.09, .62, z), (sg * 1.09, -1.62, z)], rrect(.03, .09, .008, 1), "boks")
        for y in (.45, -.5, -1.5):
            box((sg * 1.05, y, .78), (.04, .06, .46), "besi", .004, 1)
        box((sg * .72, c["Y1"] + .12, .62), (.10, .05, .40), "besi", .006, 1)
    box((0, c["Y1"] + .10, .50), (2.0, .08, .10), "boks", .012, 1)       # palang kolong belakang
    box((0, c["Y1"] - .02, .98 - .12), (.90, .22, .03), "besi", .006, 1)     # pijakan
