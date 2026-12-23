"""Alat bantu bangunan (Blender). Depan bangunan = +Y (di Godot -Z, menghadap jalan). UV dalam meter."""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector

import kd_dasar as k


def m(n):
    if n not in bpy.data.materials:
        q = bpy.data.materials.new(n)
        q.use_nodes = True
    return n


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def B(c, s, mat, bevel=0.0, rot=None):
    return k.box(c, s, m(mat), bevel, 1, rot)


def BB(x0, x1, y0, y1, z0, z1, mat, bevel=0.0):
    return B(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), mat, bevel)


def T(path, r, mat, n=8):
    return k.tube(path, r, m(mat), n)


def silinder(c, r, h, mat, n=14, r2=None, tutup=True):
    r2 = r if r2 is None else r2
    p = [(r, 0), (r2, h)]
    if tutup:
        p = [(0, 0)] + p + [(0, h)]
    return k.lathe(p, m(mat), n, 'Z', c)


def poli(quads, mat, uvs=None):
    """Bidang-bidang bebas [[v0..v3], ...] dengan UV per bidang (meter)."""
    bm = bmesh.new()
    ly = bm.loops.layers.uv.new("UVMap")
    for i, q in enumerate(quads):
        f = bm.faces.new([bm.verts.new(v) for v in q])
        if uvs:
            for l, u in zip(f.loops, uvs[i]):
                l[ly].uv = u
    ob = k.new_obj("p", bm, m(mat), False, 0)
    if not uvs:
        k.uv_box(ob)
    return ob


def atap_miring(a, b, c, d, mat, tebal=.09):
    """Lembar atap: a,b = tepi atas (kiri->kanan), c,d = tepi bawah (kanan->kiri). Genteng searah lereng."""
    a, b, c, d = map(Vector, (a, b, c, d))
    ax = (b - a) if (b - a).length > .01 else (c - d)
    ax = ax.normalized()
    n = (b - a).cross(d - a) if (b - a).length > .01 else (c - a).cross(d - a)
    n = n.normalized()
    if n.z < 0:
        n = -n
    dn = n.cross(ax).normalized()
    if dn.z > 0:
        dn = -dn
    uv = [((p - a).dot(ax), -(p - a).dot(dn)) for p in (a, b, c, d)]
    q = [a, b, c, d]
    if (q[1] - q[0]).length < .01:
        q, uv = [a, c, d], [uv[0], uv[2], uv[3]]
    elif (q[2] - q[3]).length < .01:
        q, uv = [a, b, c], uv[:3]
    if (q[1] - q[0]).cross(q[2] - q[0]).dot(n) < 0:
        q, uv = q[::-1], uv[::-1]
    lo = [p - n * tebal for p in q]
    poli([q], mat, [uv])
    poli([lo[::-1]] + [[q[i], lo[i], lo[(i + 1) % len(q)], q[(i + 1) % len(q)]] for i in range(len(q))], "papan_tua")


def pelana(x0, x1, y0, y1, z, naik, mat, tris=.7, dinding=None):
    """Atap pelana, bubungan sepanjang X."""
    ym = (y0 + y1) / 2
    s = naik / ((y1 - y0) / 2)
    zb = z - s * tris
    atap_miring((x0 - tris, ym, z + naik), (x1 + tris, ym, z + naik), (x1 + tris, y1 + tris, zb), (x0 - tris, y1 + tris, zb), mat)
    atap_miring((x0 - tris, ym, z + naik), (x1 + tris, ym, z + naik), (x1 + tris, y0 - tris, zb), (x0 - tris, y0 - tris, zb), mat)
    T([(x0 - tris, ym, z + naik + .02), (x1 + tris, ym, z + naik + .02)], .09, mat, 6)
    if dinding:
        for x, f in ((x0, -1), (x1, 1)):
            t = [(x, y0, z), (x, y1, z), (x, ym, z + naik - .1)]
            poli([t if f > 0 else t[::-1]], dinding)


def limasan(x0, x1, y0, y1, z, naik, mat, tris=.8):
    ym, hy = (y0 + y1) / 2, (y1 - y0) / 2
    s = naik / hy
    zb = z - s * tris
    ra, rb = x0 + hy * .85, x1 - hy * .85
    X0, X1, Y0, Y1 = x0 - tris, x1 + tris, y0 - tris, y1 + tris
    zt = z + naik
    atap_miring((ra, ym, zt), (rb, ym, zt), (X1, Y1, zb), (X0, Y1, zb), mat)
    atap_miring((ra, ym, zt), (rb, ym, zt), (X1, Y0, zb), (X0, Y0, zb), mat)
    atap_miring((rb, ym, zt), (rb, ym, zt), (X1, Y0, zb), (X1, Y1, zb), mat)
    atap_miring((ra, ym, zt), (ra, ym, zt), (X0, Y0, zb), (X0, Y1, zb), mat)
    T([(ra, ym, zt + .02), (rb, ym, zt + .02)], .09, mat, 6)
    for a, b in (((ra, ym, zt), (X0, Y1, zb)), ((ra, ym, zt), (X0, Y0, zb)), ((rb, ym, zt), (X1, Y1, zb)), ((rb, ym, zt), (X1, Y0, zb))):
        T([Vector(a) + Vector((0, 0, .02)), Vector(b) + Vector((0, 0, .03))], .07, mat, 6)


def sandar(x0, x1, yt, yb, zt, zb, mat):
    """Atap sandar (kanopi) condong ke depan/belakang."""
    atap_miring((x0, yt, zt), (x1, yt, zt), (x1, yb, zb), (x0, yb, zb), mat, .04)


def jendela(x, y, z, w=1.1, h=1.2, muka=1, kusen="kayu", nyala=True):
    """Jendela pada dinding menghadap +Y (muka=1) / -Y."""
    B((x, y + muka * .02, z), (w, .05, h), "jendela_nyala" if nyala else "kaca_rumah")
    for a, b, c, d in ((x, z + h / 2, w + .16, .09), (x, z - h / 2, w + .24, .09), (x - w / 2, z, .08, h), (x + w / 2, z, .08, h), (x, z, .05, h), (x, z + h * .18, w, .05)):
        B((a, y + muka * .04, b), (c, .09, d), kusen)


def jendela_x(x, y, z, w=1.1, h=1.2, muka=1, kusen="kayu"):
    B((x + muka * .02, y, z), (.05, w, h), "jendela_nyala")
    for a, b, c, d in ((y, z + h / 2, w + .16, .09), (y, z - h / 2, w + .24, .09), (y - w / 2, z, .08, h), (y + w / 2, z, .08, h), (y, z, .05, h)):
        B((x + muka * .04, a, b), (.09, c, d), kusen)


def pintu(x, y, w=.95, h=2.1, muka=1, mat="papan_tua", z0=0.0):
    B((x, y + muka * .03, z0 + h / 2), (w, .06, h), mat)
    for a, b, c, d in ((x, z0 + h + .04, w + .2, .1), (x - w / 2 - .04, z0 + h / 2, .1, h), (x + w / 2 + .04, z0 + h / 2, .1, h)):
        B((a, y + muka * .04, b), (c, .1, d), "kayu")
    B((x + w * .36, y + muka * .08, z0 + h * .48), (.03, .05, .12), "logam#8a8e94")


def papan_nama(idx, c, w, h, tiang=True, mat_tiang="logam#8a8e94"):
    """Papan nama dari atlas (2 kolom x 8 baris); terbaca dari depan dan belakang."""
    x, y, z = c
    u0, v1 = (idx % 2) * .5, 1 - (idx // 2) / 8
    u1, v0 = u0 + .5, v1 - 1 / 8
    e = .004
    u0, u1, v0, v1 = u0 + e, u1 - e, v0 + e, v1 - e
    a, b = x - w / 2, x + w / 2
    # muka depan (+Y): penonton melihat ke -Y sehingga kanan layar = -X
    poli([[(b, y + .04, z - h / 2), (a, y + .04, z - h / 2), (a, y + .04, z + h / 2), (b, y + .04, z + h / 2)]], "papan_nama", [[(u0, v0), (u1, v0), (u1, v1), (u0, v1)]])
    poli([[(a, y - .04, z - h / 2), (b, y - .04, z - h / 2), (b, y - .04, z + h / 2), (a, y - .04, z + h / 2)]], "papan_nama", [[(u0, v0), (u1, v0), (u1, v1), (u0, v1)]])
    B(c, (w + .08, .07, h + .08), "logam#8a8e94")
    if tiang:
        for q in (x - w * .38, x + w * .38):
            T([(q, y - .06, 0), (q, y - .06, z + h / 2)], .045, mat_tiang, 8)


def tumpuk_bata(c, nx, ny, nz):
    x, y, z = c
    B((x, y, z + nz * .055 / 2), (nx * .21, ny * .10, nz * .055), "bata")


def karung(c, warna="kain#c9b48a", s=1.0, rz=0.0):
    x, y, z = c
    o = k.lathe([(0, 0), (.20 * s, .02), (.26 * s, .16 * s), (.25 * s, .40 * s), (.17 * s, .58 * s), (.07 * s, .64 * s), (.10 * s, .74 * s), (0, .74 * s)], m(warna), 10, 'Z')
    o.data.transform(Matrix.Translation((x, y, z)) @ Matrix.Rotation(rz, 4, 'Z') @ Matrix.Diagonal((1.15, .85, 1, 1)))
    return o


def satukan_warna(obs):
    """Bahan polos berwarna digabung menjadi tiga bahan (warnanya sudah ada di titik) supaya draw call sedikit."""
    jenis = {"plastik": "warna_licin", "logam": "warna_logam"}
    for ob in obs:
        me = ob.data
        nm = []
        for q in me.materials:
            b, _, h = q.name.partition("#")
            nm.append(jenis.get(b, "warna") if b in k.POLOS and h else q.name)
        uniq = list(dict.fromkeys(nm))
        idx = [uniq.index(nm[p.material_index]) for p in me.polygons]
        me.materials.clear()
        for n in uniq:
            me.materials.append(bpy.data.materials[m(n)])
        me.polygons.foreach_set("material_index", idx)
        me.update()


def simpan(nama, folder, ao=1.3, kuat=.62, lantai=True):
    obs = list(bpy.data.objects)
    for o in obs:
        if not o.data.uv_layers:
            k.uv_box(o)
    ob = k.join(obs, nama)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.context.view_layer.update()
    k.bake_ao([ob], samples=28, dist=ao, ground=lantai, strength=kuat)
    satukan_warna([ob])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=f"{folder}/{nama}.glb", export_format='GLB', use_selection=True, export_apply=True, export_yup=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_image_format='NONE')
    print("MODEL", nama, sum(len(p.vertices) - 2 for p in ob.data.polygons), len(ob.data.materials))
