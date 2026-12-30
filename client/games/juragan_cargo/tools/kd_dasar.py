"""Alat bantu bentuk dasar untuk pembuat kendaraan (Blender). Sumbu: +Y depan, +X kanan, +Z atas."""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

# nama: (warna, metalik, kasar) — bahan sebenarnya dipasang ulang di Godot lewat nama
MATS = {
    "cat": ((0.62, 0.03, 0.02), 0.0, 0.32), "kaca": ((0.02, 0.03, 0.035), 0.0, 0.05),
    "karet": ((0.018, 0.018, 0.02), 0.0, 0.7), "plastik": ((0.05, 0.05, 0.055), 0.0, 0.55),
    "krom": ((0.75, 0.76, 0.78), 1.0, 0.18), "besi": ((0.045, 0.045, 0.05), 0.5, 0.6),
    "lampu_depan": ((0.9, 0.9, 0.86), 0.2, 0.1), "lampu_rem": ((0.45, 0.01, 0.01), 0.0, 0.15),
    "sein_kiri": ((0.85, 0.32, 0.02), 0.0, 0.15), "sein_kanan": ((0.85, 0.32, 0.02), 0.0, 0.15),
    "lampu_mundur": ((0.8, 0.8, 0.8), 0.0, 0.15), "velg": ((0.55, 0.56, 0.58), 0.8, 0.35),
    "ban": ((0.022, 0.022, 0.023), 0.0, 0.85), "interior": ((0.09, 0.09, 0.1), 0.0, 0.75),
    "interior_terang": ((0.34, 0.32, 0.29), 0.0, 0.8), "jok": ((0.14, 0.13, 0.13), 0.0, 0.85),
    "lantai_bak": ((0.33, 0.34, 0.35), 0.6, 0.5), "pelat": ((0.85, 0.85, 0.85), 0.0, 0.5),
    "papan": ((0.45, 0.30, 0.17), 0.0, 0.8), "papan2": ((0.36, 0.23, 0.13), 0.0, 0.8), "lampu_sorot": ((0.8, 0.8, 0.75), 0.2, 0.1), "panel": ((0.02, 0.02, 0.02), 0.0, 0.4), "boks": ((0.75, 0.76, 0.77), 0.3, 0.4),
    "terpal": ((0.03, 0.12, 0.33), 0.0, 0.9), "terpal2": ((0.02, 0.07, 0.18), 0.0, 0.95), "tali": ((0.75, 0.55, 0.12), 0.0, 0.9), "lukis": ((0.8, 0.4, 0.2), 0.0, 0.6),
}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for n, (c, m, r) in MATS.items():
        mat = bpy.data.materials.new(n)
        mat.use_nodes = True
        b = mat.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*c, 1)
        b.inputs["Metallic"].default_value = m
        b.inputs["Roughness"].default_value = r
        if n == "cat":
            b.inputs["Coat Weight"].default_value = 1.0


def M(name):
    return bpy.data.materials[name]


def link(ob):
    bpy.context.collection.objects.link(ob)
    return ob


def new_obj(name, bm, mat=None, smooth=True, angle=38):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = link(bpy.data.objects.new(name, me))
    if mat:
        me.materials.append(M(mat))
    for p in me.polygons:
        p.use_smooth = smooth
    if smooth and angle:
        me.set_sharp_from_angle(angle=math.radians(angle))
    return ob


def box(c, s, mat, bevel=0.0, seg=2, rot=None):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * s[0], v.co.y * s[1], v.co.z * s[2]))
    if bevel:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=seg, affect='EDGES', profile=0.5)
    m = Matrix.Translation(c)
    if rot:
        m = m @ Matrix.Rotation(rot[2], 4, 'Z') @ Matrix.Rotation(rot[1], 4, 'Y') @ Matrix.Rotation(rot[0], 4, 'X')
    bm.transform(m)
    return new_obj("b", bm, mat)


def sweep(path, sec, mat, up=Vector((0, 0, 1))):
    """Sapu penampang tertutup sec [(samping, atas)] sepanjang path."""
    bm = bmesh.new()
    rings = []
    P = [Vector(p) for p in path]
    n = len(P)
    side = Vector((1, 0, 0))
    for i, p in enumerate(P):
        t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        s = t.cross(up)
        if s.length > 0.05:
            side = s.normalized()
        u = side.cross(t).normalized()
        rings.append([bm.verts.new(p + side * a + u * b) for a, b in sec])
    k = len(sec)
    for i in range(n - 1):
        for j in range(k):
            bm.faces.new((rings[i][j], rings[i][(j + 1) % k], rings[i + 1][(j + 1) % k], rings[i + 1][j]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return new_obj("s", bm, mat)


def circle(r, n=8):
    return [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def rrect(w, h, r, n=3):
    pts = []
    for cx, cy, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def tube(path, r, mat, n=8):
    return sweep(path, circle(r, n), mat)


def lathe(prof, mat, n=32, axis='X', center=(0, 0, 0)):
    """prof [(jari-jari, posisi sepanjang sumbu)]"""
    bm = bmesh.new()
    rows = []
    for r, a in prof:
        row = []
        for i in range(n):
            t = 2 * math.pi * i / n
            row.append(bm.verts.new((a, r * math.cos(t), r * math.sin(t)) if axis == 'X' else (r * math.cos(t), r * math.sin(t), a)))
        rows.append(row)
    for i in range(len(rows) - 1):
        for j in range(n):
            bm.faces.new((rows[i][j], rows[i][(j + 1) % n], rows[i + 1][(j + 1) % n], rows[i + 1][j]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.transform(Matrix.Translation(center))
    return new_obj("l", bm, mat)


def mirror(ob):
    me = ob.data.copy()
    bm = bmesh.new()
    bm.from_mesh(me)
    for v in bm.verts:
        v.co.x = -v.co.x
    bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    bm.to_mesh(me)
    bm.free()
    return link(bpy.data.objects.new(ob.name + "_m", me))


def objs():
    return set(bpy.data.objects)


def new_since(before):
    return [o for o in bpy.data.objects if o not in before]


def join(obs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = name
    o.data.name = name
    return o


def set_origin(ob, p):
    p = Vector(p)
    ob.data.transform(Matrix.Translation(-p))
    ob.location = p


def uv_box(ob, scale=1.0):
    me = ob.data
    uv = me.uv_layers.new(name="UVMap") if not me.uv_layers else me.uv_layers[0]
    for p in me.polygons:
        n = p.normal
        a = max(range(3), key=lambda i: abs(n[i]))
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co
            q = (c.y, c.z) if a == 0 else ((c.x, c.z) if a == 1 else (c.x, c.y))
            uv.data[li].uv = (q[0] * scale, q[1] * scale)


POLOS = ("plastik", "polos", "kain", "logam", "kulit", "karet")


def _rona(n):
    """Warna linear dari nama bahan tanpa tekstur "dasar#rrggbb" (dipanggang ke warna titik)."""
    b, _, h = n.partition("#")
    h = h.split(".")[0]
    if b not in POLOS or len(h) != 6:
        return (1, 1, 1)
    f = lambda v: v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4
    return tuple(f(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4))


def bake_ao(obs, samples=40, dist=0.5, ground=True, strength=0.72):
    """AO per titik (warna titik): kontak dan celah tampak nyata tanpa biaya di HP."""
    verts, polys = [], []
    for ob in obs:
        off = len(verts)
        verts += [ob.matrix_world @ v.co for v in ob.data.vertices]
        polys += [[off + i for i in p.vertices] for p in ob.data.polygons]
    if ground:
        o = len(verts)
        verts += [Vector((-99, -99, 0)), Vector((99, -99, 0)), Vector((99, 99, 0)), Vector((-99, 99, 0))]
        polys.append([o, o + 1, o + 2, o + 3])
    tree = BVHTree.FromPolygons(verts, polys)
    dirs = []
    for i in range(samples):
        z = (i + 0.5) / samples
        r = math.sqrt(1 - z * z)
        dirs.append(Vector((r * math.cos(i * 2.399963), r * math.sin(i * 2.399963), z)))
    for ob in obs:
        me = ob.data
        ca = me.color_attributes.new("Col", 'BYTE_COLOR', 'CORNER')
        cache = {}
        normals = me.corner_normals
        rona = [_rona(m.name) for m in me.materials] or [(1, 1, 1)]
        dalam = [m.name in ("interior", "interior_terang", "jok") for m in me.materials] or [False]
        for p in me.polygons:
            for li in p.loop_indices:
                vi = me.loops[li].vertex_index
                no = Vector(normals[li].vector)
                key = (vi, round(no.x, 1), round(no.y, 1), round(no.z, 1))
                if key not in cache:
                    co = ob.matrix_world @ me.vertices[vi].co
                    q = Vector((0, 0, 1)).rotation_difference(no)
                    occ = 0.0
                    for d in dirs:
                        h = tree.ray_cast(co + no * 0.006, q @ d, dist)
                        if h[0] is not None:
                            occ += 1 - 0.5 * h[3] / dist
                    cache[key] = max(0.0, 1 - strength * occ / samples) ** 0.62
                c = cache[key]
                if dalam[p.material_index]:
                    c = .55 + .45 * c
                w = rona[p.material_index]
                ca.data[li].color = (c * w[0], c * w[1], c * w[2], 1)


def uv_pelat(ob):
    """Pelat nomor: seluruh gambar mengisi bidang pelat, terbaca dari depan maupun belakang."""
    me = ob.data
    uv = me.uv_layers.new(name="UVMap") if not me.uv_layers else me.uv_layers[0]
    xs = [v.co.x for v in me.vertices]
    zs = [v.co.z for v in me.vertices]
    a, b, c, d = min(xs), max(xs), min(zs), max(zs)
    ym = sum(v.co.y for v in me.vertices)
    for p in me.polygons:
        for li in p.loop_indices:
            q = me.vertices[me.loops[li].vertex_index].co
            u = (q.x - a) / (b - a)
            uv.data[li].uv = (1 - u if ym > 0 else u, (q.z - c) / (d - c))
