"""Roda (pusat di titik asal, poros X, sisi luar +X). gaya: 'gagah' (ban lumpur, pelek gelap), 'baja', 'ganda'."""
import math

import bmesh
from mathutils import Matrix

from kd_dasar import box, join, lathe, new_obj, new_since, objs


def _piringan(rr, h, k, seg, lebar, mat, x0=0.0):
    """Piringan pelek dengan k lubang; lebar = banyak ruas lubang dari seg ruas."""
    bm = bmesh.new()
    N = k * seg
    fr = [rr - 0.022, rr * 0.86, rr * 0.80, rr * 0.52, rr * 0.46, rr * 0.36, rr * 0.30]
    xs = [h * 0.25, h * 0.50, h * 0.56, h * 0.62, h * 0.60, h * 0.45, h * 0.44]
    rows = [[bm.verts.new((x + x0, r * math.cos(2 * math.pi * i / N), r * math.sin(2 * math.pi * i / N))) for i in range(N)] for r, x in zip(fr, xs)]
    holes = []
    for i in range(len(rows) - 1):
        for j in range(N):
            f = bm.faces.new((rows[i][j], rows[i][(j + 1) % N], rows[i + 1][(j + 1) % N], rows[i + 1][j]))
            if i == 2 and (j % seg) < lebar:
                holes.append(f)
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.delete(bm, geom=holes, context='FACES')

    def rad(v):
        return math.hypot(v.co.y, v.co.z)
    be = [e for e in bm.edges if e.is_boundary and rr * .5 < min(map(rad, e.verts)) and max(map(rad, e.verts)) < rr * .83]
    for v in bmesh.ops.extrude_edge_only(bm, edges=be)["geom"]:
        if isinstance(v, bmesh.types.BMVert):
            v.co.x -= 0.03
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    new_obj("disc", bm, mat, True, 40)


def wheel(R=0.32, W=0.19, lod=False, gaya="baja"):
    before = objs()
    n = 20 if lod else 40
    h = W / 2
    gagah = gaya == "gagah"
    rr = R * (0.56 if gagah else 0.62)
    if lod:
        tyre = [(rr, -h * .8), (R * 0.82, -h * 1.04), (R, -h * 0.7), (R, h * 0.7), (R * 0.82, h * 1.04), (rr, h * 0.8)]
    elif gagah:
        g = R - 0.016
        tyre = [(rr, -h * .8), (rr + .012, -h), (R * .80, -h * 1.08), (R * .92, -h * 1.02), (g, -h * .80), (g, h * .80), (R * .92, h * 1.02), (R * .80, h * 1.08),
                (R * .74, h * 1.06), (R * .72, h * 1.08), (rr + .012, h), (rr, h * .8)]
    else:
        g = R - 0.008
        tyre = [(rr, -h * 0.8), (rr + 0.01, -h * 0.98), (R * 0.82, -h * 1.04), (R * 0.93, -h * 0.98), (R * 0.985, -h * 0.82), (R, -h * 0.6),
                (R, -h * 0.33), (g, -h * 0.30), (g, -h * 0.24), (R, -h * 0.21), (R, h * 0.21), (g, h * 0.24), (g, h * 0.30), (R, h * 0.33),
                (R, h * 0.6), (R * 0.985, h * 0.82), (R * 0.93, h * 0.98), (R * 0.82, h * 1.04), (rr + 0.01, h * 0.98), (rr, h * 0.8)]
    lathe(tyre, "ban", n)
    if gagah and not lod:      # kembang ban lumpur
        for i in range(22):
            a = 2 * math.pi * i / 22
            for s in (-1, 1):
                o = box((s * h * .62, 0, R - .012), (h * .62, .062, .030), "ban", .006, 1, rot=(0, s * .16, s * .22))
                o2 = box((s * h * .16, .05, R - .010), (h * .26, .050, .026), "ban", .005, 1, rot=(0, 0, -s * .3))
                for q in (o, o2):
                    q.data.transform(Matrix.Rotation(a + (0 if s > 0 else math.pi / 22), 4, 'X'))
    lathe([(rr + 0.004, h * 0.86), (rr - 0.006, h * 0.93), (rr - 0.018, h * 0.86), (rr - 0.022, h * 0.35), (rr - 0.03, -h * 0.6), (rr, -h * .8)], "velg", n)
    if gagah:
        _piringan(rr, h, 6, 4 if lod else 8, 3 if lod else 6, "besi", -.01)
        lathe([(rr - .012, h * .80), (rr * .93, h * .84), (rr * .90, h * .66)], "krom", n)
    else:
        _piringan(rr, h, 6 if gaya == "baja" else 8, 4 if lod else 8, 3 if lod else 4, "velg")
    lathe([(rr * 0.27, h * 0.43), (rr * 0.26, h * 0.62), (rr * 0.20, h * 0.72), (0.0, h * 0.74)], "krom", 16)
    lathe([(rr * 0.9, -h * 0.5), (rr * 0.9, h * 0.10), (0.0, h * 0.12)], "besi", 16)
    if not lod:
        for i in range(6):
            a = 2 * math.pi * (i + 0.5) / 6
            q = rr * 0.35
            lathe([(0.011, 0), (0.011, 0.016), (0, 0.018)], "krom", 6, center=(h * 0.45, q * math.cos(a), q * math.sin(a)))
    return join(new_since(before), "roda")
