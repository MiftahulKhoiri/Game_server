"""Cangkang bodi kendaraan: kandang (stasiun x titik) + subdivisi, lubang roda, garis celah, tempelan lampu."""
import math

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

from kd_dasar import M, link, mirror, new_obj


def potong_roda(bm, ay, az, r, ax, zmin):
    """Lubang roda: buang muka di dalam lingkaran, tarik tepinya ke lingkaran, beri bibir."""
    def dist(c):
        return math.hypot(c.y - ay, c.z - az)
    dead = [f for f in bm.faces if abs(f.calc_center_median().x) > ax and dist(f.calc_center_median()) < r]
    bmesh.ops.delete(bm, geom=dead, context='FACES')
    rim = [e for e in bm.edges if e.is_boundary and all(abs(v.co.x) > ax and dist(v.co) < r + 0.11 for v in e.verts)
           and max(v.co.z for v in e.verts) > zmin + 0.015]
    for v in {v for e in rim for v in e.verts}:
        d = Vector((v.co.y - ay, v.co.z - az)).normalized() * r
        v.co.y, v.co.z = ay + d.x, az + d.y
    g = bmesh.ops.extrude_edge_only(bm, edges=rim)["geom"]
    for v in g:
        if isinstance(v, bmesh.types.BMVert):
            d = Vector((v.co.y - ay, v.co.z - az)).normalized()
            v.co.x += math.copysign(0.012, v.co.x)
            v.co.y -= d.x * 0.018
            v.co.z -= d.y * 0.018
    g = bmesh.ops.extrude_edge_only(bm, edges=[e for e in g if isinstance(e, bmesh.types.BMEdge) and e.is_boundary])["geom"]
    for v in g:
        if isinstance(v, bmesh.types.BMVert):
            v.co.x -= math.copysign(0.09, v.co.x)


class Shell:
    """st: stasiun depan->belakang; tiap stasiun 9 titik (x,y,z) setengah kanan (0..4 sisi, 5..8 atap/kap).
    side_glass: selang stasiun berjendela; ws: selang kaca depan; rear: 'cap' (dinding belakang), selang, atau None."""

    def __init__(self, st, side_glass, ws, rear, level=2, arches=(), arch_r=0.4, arch_x=0.5, groups=None):
        bm = bmesh.new()
        crease = bm.edges.layers.float.new("crease_edge")
        R = [[bm.verts.new(p) for p in s] for s in st]
        L = [[(bm.verts.new((-p[0], p[1], p[2])) if p[0] > 1e-6 else R[i][j]) for j, p in enumerate(s)] for i, s in enumerate(st)]
        tags = {}

        def quad(vs, tag=None):
            f = bm.faces.new(list(dict.fromkeys(vs)))
            if tag:
                tags.setdefault(tag, []).append(f)
        n = len(st)
        for i in range(n - 1):
            for j in range(8):
                for S, nm in ((R, "R"), (L, "L")):
                    tag = None
                    if j == 4 and i in side_glass:
                        tag = "sg%d%s" % (groups[i] if groups else 0, nm)
                    elif i == ws and j >= 6:
                        tag = "ws"
                    elif rear == i and j >= 6:
                        tag = "rg"
                    quad((S[i][j], S[i + 1][j], S[i + 1][j + 1], S[i][j + 1]), tag)

        def cap(i, rows, front):
            cols = list(range(rows + 1, 9))
            s = st[i]
            F = {}
            for r in range(rows):
                for c in cols:
                    x, y = s[c][0], s[c][1] + (0.012 * (rows - r) if front else 0)
                    v = bm.verts.new((x, y, s[r][2]))
                    F[r, c] = (v, bm.verts.new((-x, y, s[r][2])) if x > 1e-6 else v)
            for r in range(rows):
                for side, S in ((0, R), (1, L)):
                    seq = [S[i][r]] + [F[r, c][side] for c in cols]
                    nxt = ([S[i][r + 1]] + [F[r + 1, c][side] for c in cols]) if r + 1 < rows else ([S[i][rows]] + [S[i][c] for c in cols])
                    for k in range(len(seq) - 1):
                        quad((seq[k], seq[k + 1], nxt[k + 1], nxt[k]), "rg" if rear == "cap" and not front and r == rows - 1 and k >= 1 else None)
        cap(0, 4, True)
        cap(n - 1, 5 if rear == "cap" else 4, False)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        for fs in tags.values():
            bmesh.ops.inset_region(bm, faces=fs, thickness=0.028, use_even_offset=True)
            for f in fs:
                f.material_index = 1
                for e in f.edges:
                    if any(g.material_index != 1 and g not in fs for g in e.link_faces):
                        e[crease] = 0.35
        me = bpy.data.meshes.new("shell")
        bm.to_mesh(me)
        bm.free()
        ob = link(bpy.data.objects.new("shell", me))
        for m in ("cat", "kaca", "karet"):
            me.materials.append(M(m))
        md = ob.modifiers.new("s", 'SUBSURF')
        md.levels = md.render_levels = level
        dg = bpy.context.evaluated_depsgraph_get()
        me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
        ob.data = me2
        bm = bmesh.new()
        bm.from_mesh(me2)
        # karet kaca dibuat setelah subdivisi supaya lebarnya rata
        bm.normal_update()
        kaca = [f for f in bm.faces if f.material_index == 1]
        for f in bmesh.ops.inset_region(bm, faces=kaca, thickness=0.016, depth=-0.009, use_even_offset=True)["faces"]:
            f.material_index = 2
        for ay, az in arches:
            potong_roda(bm, ay, az, arch_r, arch_x, min(s[0][2] for s in st))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        self.bvh = BVHTree.FromBMesh(bm)
        bm.to_mesh(me2)
        bm.free()
        for p in me2.polygons:
            p.use_smooth = True
        me2.set_sharp_from_angle(angle=math.radians(50))
        self.ob = ob

    def hit(self, o, d):
        h = self.bvh.ray_cast(Vector(o), Vector(d).normalized())
        return h[0], h[1]

    def line(self, pts, w, mat="karet", d=(-1, 0, 0), off=0.0022, both=True, step=0.03):
        """Garis (celah pintu, lis) diproyeksikan ke bodi. pts (y,z) dari samping, atau (x,z) dari depan."""
        d = Vector(d)
        P = [Vector(p) for p in pts]
        dense = []
        for a, b in zip(P[:-1], P[1:]):
            k = max(1, int((b - a).length / step))
            dense += [a.lerp(b, i / k) for i in range(k)]
        dense.append(P[-1])
        bm = bmesh.new()
        prev = None
        for i, p in enumerate(dense):
            t = (dense[min(i + 1, len(dense) - 1)] - dense[max(i - 1, 0)]).normalized()
            nr = Vector((-t.y, t.x)) * w / 2
            row = []
            for q in (p + nr, p - nr):
                h, _ = self.hit((1.8, q.x, q.y) if abs(d.x) > .5 else (q.x, -5 * d.y, q.y), d)
                row.append(None if h is None else h - d * off)
            if None in row:
                prev = None
                continue
            row = [bm.verts.new(v) for v in row]
            if prev:
                f = bm.faces.new((prev[0], prev[1], row[1], row[0]))
                f.normal_update()
                if f.normal.dot(d) > 0:
                    f.normal_flip()
            prev = row
        ob = new_obj("ln", bm, mat, True, 0)
        if both:
            mirror(ob)
        return ob

    def patch(self, shape, center, w, h, mat, d, off=0.004, nu=10, nv=6, both=False, thick=0.0):
        """Tempelan superelips yang mengikuti lengkung bodi, dilihat dari arah d."""
        d = Vector(d).normalized()
        ax = Vector((0, 0, 1)).cross(d).normalized()
        c = Vector(center)
        bm = bmesh.new()
        grid = []
        for i in range(nv + 1):
            row = []
            for j in range(nu + 1):
                u, v = -1 + 2 * j / nu, -1 + 2 * i / nv
                k = max(abs(u), abs(v))
                m = (abs(u / k) ** shape + abs(v / k) ** shape) ** (1 / shape) if k > 0 else 1
                p = c + ax * (u / m * w / 2) + Vector((0, 0, v / m * h / 2))
                hh, _ = self.hit(p - d * 3, d)
                row.append(bm.verts.new((hh if hh is not None else p) - d * (off + thick * (1 - k ** 4))))
            grid.append(row)
        for i in range(nv):
            for j in range(nu):
                bm.faces.new((grid[i][j], grid[i][j + 1], grid[i + 1][j + 1], grid[i + 1][j]))
        bm.normal_update()
        if sum(f.normal.dot(d) for f in bm.faces) > 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        for g in bmesh.ops.extrude_edge_only(bm, edges=[e for e in bm.edges if e.is_boundary])["geom"]:
            if isinstance(g, bmesh.types.BMVert):
                g.co += d * (off + 0.01)
        ob = new_obj("pt", bm, mat, True, 40)
        if both:
            mirror(ob)
        return ob


def inner_lining(shell_ob, mat, y_max, thick=0.03):
    """Lapisan dalam kabin: salinan bodi tanpa kaca, digeser ke dalam dan dibalik."""
    bm = bmesh.new()
    bm.from_mesh(shell_ob.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in (1, 2) or f.calc_center_median().y > y_max], context='FACES')
    bm.normal_update()
    for v, no in [(v, v.normal.copy()) for v in bm.verts]:
        v.co -= no * thick
    bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    for f in bm.faces:
        f.material_index = 0
    return new_obj("lining", bm, mat, True, 0)
