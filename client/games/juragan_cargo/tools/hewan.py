"""Hewan ORISINAL (Blender, metabola + tabung): sapi, kambing, ayam, burung. Hadap +Y (Godot -Z).
Bagian yang bergerak ditandai lewat UV: u = kode (1-4 kaki, 5 kepala, 6 ekor, 7/8 sayap), v = tinggi poros (m).
Pakai: blender -b -P hewan.py -- <folder>"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bmesh
import bpy
from mathutils import Vector, noise

import kd_dasar as k
from bg_dasar import m, reset

OUT = sys.argv[sys.argv.index("--") + 1:][0]


def warna(ob, f):
    me = ob.data
    while me.color_attributes:
        me.color_attributes.remove(me.color_attributes[0])
    ca = me.color_attributes.new("Col", 'BYTE_COLOR', 'CORNER')
    for p in me.polygons:
        for li in p.loop_indices:
            c = f(me.vertices[me.loops[li].vertex_index].co)
            ca.data[li].color = (c[0], c[1], c[2], 1)


def tandai(ob, kode, poros):
    me = ob.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    uv = me.uv_layers.new(name="UVMap")
    for d in uv.data:
        d.uv = (kode, 1.0 - poros)      # glTF membalik v


def h(x):
    return tuple(((int(x[i:i + 2], 16) / 255) ** 2.2) for i in (0, 2, 4))


def badan(bola, res, tris, f, kode=0, poros=0.0):
    """Gabungan bola lonjong halus -> satu kulit: [(x,y,z,rx,ry,rz)]."""
    mb = bpy.data.metaballs.new("mb")
    mb.resolution = res
    mb.threshold = .35
    for x, y, z, rx, ry, rz in bola:
        e = mb.elements.new(type='ELLIPSOID')
        e.co = (x, y, z)
        e.radius = 1.0
        e.size_x, e.size_y, e.size_z = rx * 1.28, ry * 1.28, rz * 1.28
        e.stiffness = 2.0
    o = bpy.data.objects.new("mb", mb)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(o)
    ob = bpy.data.objects.new("b", me)
    bpy.context.collection.objects.link(ob)
    n = sum(len(p.vertices) - 2 for p in me.polygons)
    d = ob.modifiers.new("d", 'DECIMATE')
    d.ratio = min(1.0, tris / n)
    me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    ob.modifiers.clear()
    ob.data = me2
    for p in me2.polygons:
        p.use_smooth = True
    me2.materials.clear()
    me2.materials.append(bpy.data.materials[m("polos")])
    warna(ob, f)
    tandai(ob, kode, poros)
    return ob


def tabung(path, rs, f, kode, poros, n=7):
    P = [Vector(p) for p in path]
    bm = bmesh.new()
    rows = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        u = t.cross(Vector((0, 1, 0)) if abs(t.y) < .9 else Vector((1, 0, 0))).normalized()
        v = t.cross(u)
        rows.append([bm.verts.new(p + u * rs[i] * math.cos(2 * math.pi * j / n) + v * rs[i] * math.sin(2 * math.pi * j / n)) for j in range(n)])
    for a, b in zip(rows[:-1], rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    ob = k.new_obj("t", bm, m("polos"), True, 60)
    warna(ob, f)
    tandai(ob, kode, poros)
    return ob


def lembar(titik, w, kode, poros):
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in titik])
    bm.faces.new([bm.verts.new(p) for p in titik][::-1])
    ob = k.new_obj("l", bm, m("polos"), False, 0)
    warna(ob, lambda c: w)
    tandai(ob, kode, poros)
    return ob


def simpan(nama):
    ob = k.join(list(bpy.data.objects), nama)
    ob.data.color_attributes.active_color = ob.data.color_attributes["Col"]
    ob.data.color_attributes.render_color_index = ob.data.color_attributes.active_color_index
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/hewan_{nama}.glb", export_format='GLB', use_selection=True, export_apply=True, export_yup=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_image_format='NONE')
    print("MODEL", nama, sum(len(p.vertices) - 2 for p in ob.data.polygons))


def bayang(c, dasar, tinggi, kuat=.45):
    """Rona gelap di perut supaya bentuk terbaca tanpa bayangan."""
    t = max(0, min(1, (c.z - dasar) / tinggi))
    return 1 - kuat * (1 - t)


def sapi(nama, a, b, tutul):
    """a = warna utama, b = warna kedua; tutul: True belang, False pucat di kaki/pantat (sapi cokelat)."""
    reset()
    A, C = h(a), h(b)

    def f(c):
        if tutul:
            q = C if noise.noise(Vector((c.x * 2.2 + 3, c.y * 2.0 + 1, c.z * 2.4 + 2))) > .02 else A
        else:
            t = max(0, min(1, (c.z - .55) / .35))
            q = C if c.y < -.78 and c.z < 1.1 else tuple(C[i] * (1 - t) * .55 + A[i] * (1 - (1 - t) * .55) for i in range(3))
        s = bayang(c, .65, .55)
        return tuple(v * s for v in q)

    def g(c):
        return h("caa898") if c.y > 1.40 else f(Vector((c.x, c.y, max(c.z, 1.0))))
    badan([(0, .50, 1.02, .30, .38, .36), (0, .05, .98, .33, .48, .38), (0, -.45, 1.02, .31, .42, .35), (0, -.70, 1.08, .24, .24, .25), (0, .62, 1.22, .20, .26, .24), (0, .74, .92, .16, .20, .22),
           (.16, .50, .72, .11, .14, .26), (-.16, .50, .72, .11, .14, .26), (.17, -.66, .78, .13, .19, .28), (-.17, -.66, .78, .13, .19, .28), (0, -.35, .70, .10, .13, .08)], .07, 900, f)
    badan([(0, .82, 1.26, .14, .24, .18), (0, 1.02, 1.36, .13, .17, .15), (0, 1.20, 1.31, .105, .17, .115), (0, 1.38, 1.24, .09, .10, .085)], .055, 420, g, 5, 1.2)
    for s in (-1, 1):
        for y, kd in ((.52, 1 if s < 0 else 2), (-.68, 3 if s < 0 else 4)):
            tabung([(s * .16, y, .78), (s * .16, y + .02, .46), (s * .16, y - .01, .44), (s * .16, y, .12), (s * .16, y + .03, .0)], [.095, .062, .060, .045, .062],
                   lambda c: h("1c1712") if c.z < .09 else tuple(v * .8 for v in (f(c) if tutul else C)), kd, .80)
        tabung([(s * .10, 1.02, 1.48), (s * .20, 1.03, 1.55), (s * .23, 1.05, 1.66)], [.030, .022, .006], lambda c: h("d8ccb0"), 5, 1.2, 6)
        lembar([(s * .11, .99, 1.43), (s * .20, .96, 1.47), (s * .32, .95, 1.41), (s * .22, .98, 1.35)], tuple(v * .8 for v in A), 5, 1.2)
        tabung([(s * .108, 1.10, 1.39), (s * .125, 1.10, 1.39)], [.024, .010], lambda c: h("0a0806"), 5, 1.2, 6)
    tabung([(0, -.90, 1.22), (0, -1.02, 1.05), (0, -1.03, .72), (0, -1.02, .60)], [.030, .022, .018, .03], lambda c: h("241a14") if c.z < .70 else A, 6, 1.22, 6)
    simpan(nama)


def kambing(nama, a, b):
    reset()
    A, C = h(a), h(b)

    def f(c):
        s = bayang(c, .40, .35)
        q = C if noise.noise(Vector((c.x * 3 + 9, c.y * 2.4 + 4, c.z * 3 + 1))) > .12 else A
        return tuple(v * s for v in q)
    badan([(0, .26, .62, .155, .22, .18), (0, -.02, .60, .17, .26, .19), (0, -.30, .62, .16, .22, .18), (0, .36, .72, .11, .13, .14), (.08, .27, .46, .06, .08, .14), (-.08, .27, .46, .06, .08, .14),
           (.08, -.34, .48, .07, .10, .15), (-.08, -.34, .48, .07, .10, .15)], .042, 560, f)
    badan([(0, .44, .80, .075, .13, .13), (0, .52, .92, .075, .10, .085), (0, .62, .89, .055, .10, .06), (0, .70, .85, .042, .05, .042)], .034, 300, lambda c: f(Vector((c.x, c.y, .8))), 5, .74)
    for s in (-1, 1):
        for y, kd in ((.28, 1 if s < 0 else 2), (-.34, 3 if s < 0 else 4)):
            tabung([(s * .085, y, .48), (s * .085, y + .01, .27), (s * .085, y, .06), (s * .085, y + .015, 0)], [.050, .030, .022, .030], lambda c: h("1a1410") if c.z < .05 else tuple(v * .8 for v in A), kd, .50)
        tabung([(s * .035, .51, 1.0), (s * .05, .47, 1.09), (s * .075, .39, 1.13)], [.018, .014, .004], lambda c: h("8a7c68"), 5, .74, 5)
        lembar([(s * .06, .50, .95), (s * .11, .47, .96), (s * .18, .47, .88), (s * .10, .49, .89)], tuple(v * .8 for v in A), 5, .74)
        tabung([(s * .062, .57, .935), (s * .072, .57, .935)], [.014, .006], lambda c: h("0a0806"), 5, .74, 5)
    tabung([(0, .70, .82), (0, .68, .73)], [.018, .004], lambda c: h("e0d8c8"), 5, .74, 5)
    tabung([(0, -.50, .72), (0, -.58, .78)], [.025, .012], lambda c: A, 6, .72, 5)
    simpan(nama)


def ayam():
    reset()
    A, L, K = h("9a4a1c"), h("1a2a22"), h("d8a030")

    def f(c):
        return tuple(v * bayang(c, .12, .18) for v in (A if c.y > -.08 else L))
    badan([(0, .02, .22, .075, .12, .085), (0, -.10, .25, .05, .09, .07), (0, .11, .29, .04, .05, .07)], .022, 220, f)
    badan([(0, .15, .37, .032, .038, .036)], .016, 70, lambda c: h("a85a24"), 5, .30)
    tabung([(0, .18, .37), (0, .225, .36)], [.012, .002], lambda c: K, 5, .30, 5)
    lembar([(0, .13, .39), (0, .20, .39), (0, .19, .44), (0, .14, .45)], h("c01818"), 5, .30)
    for i in range(3):
        lembar([(.01 * (i - 1), -.14, .24), (.015 * (i - 1), -.26, .34 + i * .03), (.02 * (i - 1), -.33, .30 + i * .04), (.01 * (i - 1), -.17, .30)], L, 6, .24)
    for s in (-1, 1):
        kd = 1 if s < 0 else 2
        tabung([(s * .03, .01, .16), (s * .03, .0, .01)], [.008, .007], lambda c: K, kd, .16, 4)
        lembar([(s * .03, .03, .005), (s * .06, .06, .005), (s * .03, .075, .005), (s * .005, .06, .005)], K, kd, .16)
    simpan("ayam")


def burung():
    reset()
    W = h("ece8de")
    badan([(0, 0, 0, .05, .16, .05), (0, .14, .02, .035, .06, .035)], .03, 110, lambda c: W)
    tabung([(0, .18, .02), (0, .27, .01)], [.012, .002], lambda c: h("d89020"), 0, 0, 4)
    lembar([(-.03, -.13, 0), (.03, -.13, 0), (.06, -.27, 0), (-.06, -.27, 0)], h("c8c4ba"), 0, 0)
    for s in (-1, 1):
        lembar([(s * .03, .09, .015), (s * .22, .10, .02), (s * .48, -.02, .02), (s * .24, -.09, .02), (s * .03, -.09, .015)], h("f4f2ea"), 7 if s < 0 else 8, 0)
    simpan("burung")


def camar():
    """Burung camar: putih, sayap abu-abu panjang berujung hitam."""
    reset()
    W, G = h("f6f6f2"), h("9aa4ac")
    badan([(0, 0, 0, .075, .23, .075), (0, .20, .035, .05, .085, .05)], .04, 130, lambda c: W)
    tabung([(0, .27, .035), (0, .37, .015)], [.016, .003], lambda c: h("e8a820"), 0, 0, 4)
    lembar([(-.04, -.20, 0), (.04, -.20, 0), (.07, -.36, 0), (-.07, -.36, 0)], W, 0, 0)
    for s in (-1, 1):
        kd = 7 if s < 0 else 8
        lembar([(s * .04, .13, .02), (s * .30, .17, .03), (s * .58, .05, .03), (s * .32, -.08, .03), (s * .04, -.12, .02)], G, kd, 0)
        lembar([(s * .58, .05, .03), (s * .80, -.10, .03), (s * .55, -.04, .03), (s * .32, -.08, .03)], h("1c1e22"), kd, 0)
    simpan("camar")


def kucing():
    """Kucing kampung belang jingga."""
    reset()
    A, C = h("c87a34"), h("f0e4d0")

    def f(c):
        q = C if c.z < .15 else (A if math.sin(c.y * 46) > -.35 else tuple(v * .55 for v in A))
        return tuple(v * bayang(c, .10, .14) for v in q)
    badan([(0, .08, .21, .062, .10, .070), (0, -.05, .21, .060, .12, .066), (0, -.14, .21, .062, .075, .075)], .02, 240, f)
    badan([(0, .16, .27, .040, .05, .045), (0, .22, .31, .052, .055, .050), (0, .265, .295, .028, .028, .024)], .016, 170, f, 5, .26)
    for s in (-1, 1):
        lembar([(s * .012, .215, .35), (s * .050, .215, .34), (s * .040, .215, .395)], A, 5, .26)
        tabung([(s * .024, .262, .318), (s * .025, .272, .318)], [.009, .004], lambda c: h("1a2a10"), 5, .26, 5)
        for y, kd in ((.11, 1 if s < 0 else 2), (-.15, 3 if s < 0 else 4)):
            tabung([(s * .036, y, .18), (s * .036, y - .008, .09), (s * .036, y + .012, .0)], [.022, .015, .018], lambda c: C if c.z < .05 else A, kd, .18, 5)
    tabung([(0, -.20, .24), (0, -.29, .28), (0, -.34, .37), (0, -.32, .45)], [.016, .015, .014, .008], lambda c: A if math.sin(c.z * 60) > -.3 else tuple(v * .5 for v in A), 6, .24, 5)
    simpan("kucing")


camar()
kucing()
sapi("sapi_a", "7a4a28", "d8c8b0", False)
sapi("sapi_b", "ece6dc", "18140f", True)
kambing("kambing_a", "e8e2d4", "6a4024")
kambing("kambing_b", "2a201a", "c8b498")
ayam()
burung()
