"""Warga desa: badan dasar, kulit, rambut, dan pakaian dari aset MakeHuman (CC0) lewat add-on MPFB (hanya alat bantu,
tidak ikut paket), lalu diberi kerudung, caping, helm, rompi, celemek, rok, dan peci buatan sendiri.
Pakai: BLENDER_USER_RESOURCES=<folder mpfb> blender -b -P orang.py -- <aset_mh> <folder glb> <folder tekstur> [nama...]"""
import glob
import math
import os
import re
import sys

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
from bl_ext.user_default.mpfb.services.humanservice import HumanService  # noqa: E402

sys.path.append("/usr/lib/python3/dist-packages")
from PIL import Image, ImageFilter  # noqa: E402
import numpy as np  # noqa: E402

A = sys.argv[sys.argv.index("--") + 1:]
MH, OUT, TEX, WHICH = A[0], A[1], A[2], A[3:]
# letak tiap bagian di atlas 2048x1024: x, y, w, h (piksel dari kiri atas)
PETAK = {"kulit": (0, 0, 1024, 1024), "baju": (1024, 0, 640, 640), "rambut": (1664, 0, 384, 384), "sepatu": (1664, 384, 384, 256), "alis": (1024, 640, 256, 256), "bulu": (1280, 640, 256, 128),
         "mata": (1536, 640, 256, 256), "polos": (1984, 960, 64, 64)}


def warna(x):
    return tuple(int(x[i:i + 2], 16) for i in (0, 2, 4))


def difus(folder):
    for f in glob.glob(folder + "/*.mhmat"):
        for b in open(f, errors="ignore"):
            q = b.split()
            if q and q[0] == "diffuseTexture":
                p = os.path.join(folder, os.path.basename(q[1]))
                if os.path.exists(p):
                    return p
    return sorted(glob.glob(folder + "/*diffuse*.png") + glob.glob(folder + "/*.png"))[0]


def hapus_logo(im):
    """Kaus: gambar di dada ditutup warna kain di sekitarnya."""
    a = np.asarray(im.convert("RGB")).astype(float)
    hsv = np.asarray(im.convert("RGB").convert("HSV")).astype(int)
    biru = (hsv[..., 0] > 140) & (hsv[..., 0] < 172) & (hsv[..., 1] > 130)
    dekat = np.asarray(Image.fromarray((biru * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(30))).astype(float) / 255
    lubang = ~biru & (dekat > .42)
    acc, wt = a * biru[..., None], biru.astype(float)
    b = np.stack([np.asarray(Image.fromarray((acc[..., i]).astype("uint8")).filter(ImageFilter.GaussianBlur(26))).astype(float) for i in range(3)], -1)
    w = np.asarray(Image.fromarray((wt * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(26))).astype(float)[..., None] / 255
    isi = b / np.maximum(w, .02)
    lb = np.asarray(Image.fromarray((lubang * 255).astype("uint8")).filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(3))).astype(float)[..., None] / 255
    return Image.fromarray((a * (1 - lb) + isi * lb).clip(0, 255).astype("uint8"))


def hapus_gambar_putih(im):
    """Kaus putih: gambar kecil di dada ditutup putih kain."""
    a = np.asarray(im.convert("RGB")).astype(float)
    hsv = np.asarray(im.convert("RGB").convert("HSV")).astype(int)
    putih = (hsv[..., 2] > 150) & (hsv[..., 1] < 34)
    m = putih.astype(float)
    dk = np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(24))).astype(float) / 255
    lb = np.asarray(Image.fromarray(((~putih & (dk > .62)) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(3))).astype(float)[..., None] / 255
    b = np.stack([np.asarray(Image.fromarray((a[..., i] * m).astype("uint8")).filter(ImageFilter.GaussianBlur(24))).astype(float) for i in range(3)], -1) / np.maximum(dk[..., None], .05)
    return Image.fromarray((a * (1 - lb) + b * lb).clip(0, 255).astype("uint8"))


def ganti_kain(im, atas, asal):
    """Ganti warna bagian baju yang ronanya `asal` (hue min, max, sat min) menjadi `atas`, lipatan tetap."""
    a = np.asarray(im.convert("RGB")).astype(float)
    hsv = np.asarray(im.convert("RGB").convert("HSV")).astype(int)
    lo, hi, st = asal
    k = ((hsv[..., 0] >= lo) & (hsv[..., 0] <= hi)) if lo <= hi else ((hsv[..., 0] >= lo) | (hsv[..., 0] <= hi))
    k = k & (hsv[..., 1] >= st)
    if st > 100:      # kaus: inti warna terang dulu, supaya celana jins biru tua tidak ikut berganti
        inti = ((k & (hsv[..., 2] > 118)) * 255).astype("uint8")
        k = k & (np.asarray(Image.fromarray(inti).filter(ImageFilter.GaussianBlur(22))) > 105)
    k = np.asarray(Image.fromarray((k * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1.5))).astype(float)[..., None] / 255
    l = a @ np.array([.3, .59, .11])
    ref = np.percentile(l[k[..., 0] > .5], 70) if (k > .5).any() else 128
    c = np.array(warna(atas)) * (l / ref)[..., None]
    return Image.fromarray((a * (1 - k) + c * k).clip(0, 255).astype("uint8"))


def objek(nama, verts, faces, warna_v, tebal=0.0):
    me = bpy.data.meshes.new(nama)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(me)
    ob = bpy.data.objects.new(nama, me)
    bpy.context.collection.objects.link(ob)
    if tebal:
        s = ob.modifiers.new("s", 'SOLIDIFY')
        s.thickness = tebal
        s.offset = 1
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier="s")
    for p in ob.data.polygons:
        p.use_smooth = True
    cat(ob, warna_v)
    uv = ob.data.uv_layers.new(name="UVMap")
    for d in uv.data:
        d.uv = (.5, .5)
    ob["petak"] = "polos"
    return ob


def cat(ob, w):
    while ob.data.color_attributes:
        ob.data.color_attributes.remove(ob.data.color_attributes[0])
    ca = ob.data.color_attributes.new("Col", 'BYTE_COLOR', 'CORNER')
    c = [(v / 255) ** 1.65 for v in w] + [1.0]
    for d in ca.data:
        d.color = c


class Sinar:
    """Jari-jari permukaan badan+baju dari sumbu tegak, untuk kain yang mengikuti badan."""

    def __init__(self, obs):
        V, F = [], []
        for o in obs:
            n = len(V)
            V += [o.matrix_world @ v.co for v in o.data.vertices]
            F += [[n + i for i in p.vertices] for p in o.data.polygons]
        self.t = BVHTree.FromPolygons(V, F)

    def luar(self, cy, z, a, r0):
        d = Vector((math.sin(a), -math.cos(a), 0))
        h = self.t.ray_cast(Vector((0, cy, z)) + d * r0, -d, r0)
        return r0 - h[3] if h[0] else 0.0

    def dalam(self, cy, z, a):
        d = Vector((math.sin(a), -math.cos(a), 0))
        h = self.t.ray_cast(Vector((0, cy, z)), d, .5)
        return h[3] if h[0] else 0.0


def halus(r, n=2):
    """Ratakan kisi jari-jari [tinggi][sudut] (sudut melingkar)."""
    for _ in range(n):
        H, W = len(r), len(r[0])
        r = [[(r[i][j] * 4 + r[i][(j + 1) % W] * 2 + r[i][j - 1] * 2 + r[max(i - 1, 0)][j] + r[min(i + 1, H - 1)][j]) / 10 for j in range(W)] for i in range(H)]
    return r


def kisi(zs, r, cy, N, buang=None, tambah=.0):
    V, F = [], []
    for i, z in enumerate(zs):
        for j in range(N):
            a = 2 * math.pi * j / N
            q = r[i][j] + tambah
            V.append(Vector((math.sin(a) * q, cy - math.cos(a) * q, z(a) if callable(z) else z)))
    for i in range(len(zs) - 1):
        for j in range(N):
            q = (i * N + j, i * N + (j + 1) % N, (i + 1) * N + (j + 1) % N, (i + 1) * N + j)
            if buang is None or not buang(i, j, sum((V[e] for e in q), Vector()) / 4):
                F.append(q)
    return V, F


def bekukan(ob, petak, tris):
    """Mesh jadi (bentuk badan + topeng pakaian diterapkan), bobot tulang tetap; segitiga dikurangi."""
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    q = bpy.data.objects.new("b_" + petak, me)
    q.matrix_world = ob.matrix_world.copy()
    bpy.context.collection.objects.link(q)
    for g in ob.vertex_groups:
        q.vertex_groups.new(name=g.name)
    n = sum(len(p.vertices) - 2 for p in me.polygons)
    if n > tris:
        bpy.context.view_layer.objects.active = q
        d = q.modifiers.new("d", 'DECIMATE')
        d.ratio = tris / n
        bpy.ops.object.modifier_apply(modifier="d")
    for p in q.data.polygons:
        p.use_smooth = True
    q["petak"] = petak
    cat(q, (255, 255, 255))
    return q


def bobot(ob, sumber=None, tulang=None):
    """Bobot tulang benda buatan sendiri: satu tulang tetap, atau disalin dari titik badan/baju terdekat."""
    if tulang:
        ob.vertex_groups.new(name=tulang).add(range(len(ob.data.vertices)), 1.0, 'REPLACE')
        return
    kd = KDTree(sum(len(s.data.vertices) for s in sumber))
    ref = []
    for s in sumber:
        nm = [g.name for g in s.vertex_groups]
        for v in s.data.vertices:
            kd.insert(v.co, len(ref))
            ref.append([(nm[g.group], g.weight) for g in v.groups if nm[g.group] in TULANG and g.weight > .02])
    kd.balance()
    for v in ob.data.vertices:
        for n, w in ref[kd.find(v.co)[1]]:
            g = ob.vertex_groups.get(n) or ob.vertex_groups.new(name=n)
            g.add([v.index], w, 'REPLACE')


TULANG = set()
N = 40


def kerudung(S, k, w):
    cy, zt, s = k["cy"], k["zt"], k["s"]
    dagu = zt - .222 * s
    zs = [zt + .012] + [zt - .006 * s - i * (zt - .006 * s - dagu) / 12 for i in range(13)] + [dagu - (i + 1) * .026 * s for i in range(9)]
    r = [[(S.luar(cy, z, 2 * math.pi * j / N, .30) if 0 < i else 0) for j in range(N)] for i, z in enumerate(zs)]
    r[0] = [.012] * N
    for i in range(1, len(zs)):
        for j in range(N):
            q = min(r[i][j], .215 * s)
            if i > 12:
                t = (i - 12) / 9
                q = max(q, r[i - 1][j] * (1.0 + .035 * (1 - t))) + .0018 * math.sin(j * 2 * math.pi * 5 / N + i * .5) * t
            r[i][j] = q
    for i in range(6, 13):
        for j in range(N):      # sisi kepala sampai dagu lurus, tidak mengikuti leher
            r[i][j] = max(r[i][j], r[5][j] * .93)
    r = halus(r, 5)
    zc, hw, hh = zt - .140 * s, .066 * s, .094 * s

    def e(c):
        return math.sqrt((c.x / hw) ** 2 + ((c.z - zc) / hh) ** 2)
    V, F = kisi(zs, r, cy, N, lambda i, j, c: c.y < cy and e(c) < 1.0, .014 * s)
    for v in V:
        if v.y < cy and .55 < e(v) < 1.35:
            q = e(v)
            f = 1 / q if q < 1.0 else 1 / (1 + (q - 1) * .35)
            v.x, v.z = v.x * f, zc + (v.z - zc) * f
    ob = objek("ker", V, F, warna(w), .004)
    bobot(ob, k["dasar"])
    return ob


def kubah(S, k, w, tinggi, tambah, visor=0.0, pinggir=0.0, ujung=.6):
    """Topi/helm: lingkar kepala nyata lalu kubah; visor = lidah topi di depan."""
    cy, zt, s = k["cy"], k["zt"], k["s"]
    zf = zt - .082 * s
    dasar = [max(S.luar(cy, zf, 2 * math.pi * j / N, .3), S.luar(cy, zf + .02 * s, 2 * math.pi * j / N, .3), .06 * s) + tambah for j in range(N)]
    dasar = halus([dasar, dasar, dasar], 2)[1]
    h = zt - zf + tinggi
    zs, r = [], []
    if visor or pinggir:
        zs.append(lambda a: zf - .006 - (.018 if abs(math.atan2(math.sin(a), math.cos(a))) < .9 else 0))
        r.append([dasar[j] + pinggir + visor * max(0, math.cos(2 * math.pi * j / N)) ** 3 for j in range(N)])
    for i in range(8):
        t = i / 7
        zs.append(zf + h * math.sin(t * math.pi / 2))
        r.append([dasar[j] * max(.02, math.cos(t * math.pi / 2)) ** ujung for j in range(N)])
    V, F = kisi(zs, r, cy, N)
    ob = objek("topi", V, F, warna(w), .004)
    bobot(ob, tulang="head")
    return ob


def peci(S, k, w="101012"):
    cy, zt, s = k["cy"], k["zt"], k["s"]
    zf = zt - .072 * s
    d = [S.luar(cy, zf, 2 * math.pi * j / N, .3) + .008 for j in range(N)]
    d = halus([d, d, d], 2)[1]
    V, F = kisi([zf, zt + .012 * s, zt + .020 * s, zt + .022 * s], [d, [q * .98 for q in d], [q * .90 for q in d], [.01] * N], cy, N)
    ob = objek("peci", V, F, warna(w), .003)
    bobot(ob, tulang="head")
    return ob


def caping(S, k):
    cy, zt, s = k["cy"], k["zt"], k["s"]
    V, F = kisi([zt - .055 * s, zt - .020 * s, zt + .030 * s, zt + .085 * s, zt + .105 * s], [[q] * N for q in (.265, .195, .115, .035, .006)], cy, N)
    ob = objek("caping", V, F, warna("d2b070"), .006)
    for p in ob.data.polygons:      # anyaman: belang halus
        for li in p.loop_indices:
            v = ob.data.vertices[ob.data.loops[li].vertex_index].co
            q = .78 + .22 * (int(math.atan2(v.x, v.y - cy) * 12) % 2)
            c = ob.data.color_attributes["Col"].data[li]
            c.color = (c.color[0] * q, c.color[1] * q, c.color[2] * q, 1)
    bobot(ob, tulang="head")
    return ob


def rompi(S, k, w="e8641a"):
    s, cy = k["s"], k["cb"]
    zs = [(.93 + i * .037) * s for i in range(14)]
    r = halus([[S.dalam(cy, z, 2 * math.pi * j / N) for j in range(N)] for z in zs], 1)

    def buang(i, j, c):
        a = math.degrees(math.atan2(abs(c.x), abs(c.y - cy)))
        return zs[i] > 1.21 * s and a > 66 or (zs[i] > 1.30 * s and a < 14 and c.y < cy)
    V, F = kisi(zs, r, cy, N, buang, .016)
    ob = objek("rompi", V, F, warna(w), .003)
    for p in ob.data.polygons:
        z = p.center.z / s
        if 1.035 < z < 1.075 or 1.145 < z < 1.185:
            for li in p.loop_indices:
                ob.data.color_attributes["Col"].data[li].color = (.80, .82, .62, 1)
    bobot(ob, k["dasar"])
    return ob


def celemek(S, k, w):
    s, cy = k["s"], k["cb"]
    zs = [(.60 + i * .052) * s for i in range(11)]
    r = [[max(S.dalam(cy, z, 2 * math.pi * j / N), S.luar(cy, z, 2 * math.pi * j / N, .24)) if z > .80 * s else S.luar(cy, z, 2 * math.pi * j / N, .25) for j in range(N)] for z in zs]
    for i in range(len(zs) - 2, -1, -1):
        r[i] = [max(r[i][j], r[i + 1][j] * .985) if zs[i] < .95 * s else r[i][j] for j in range(N)]
    r = halus(r, 2)

    def buang(i, j, c):
        a = math.degrees(math.atan2(abs(c.x), cy - c.y))
        return a > (64 if zs[i] < 1.0 * s else 34)
    V, F = kisi(zs, r, cy, N, buang, .018)
    ob = objek("cel", V, F, warna(w), .003)
    bobot(ob, k["dasar"])
    return ob


def rok(S, k, w):
    s, cy = k["s"], k["cb"]
    zs = [(1.02 - i * .0585) * s for i in range(17)]
    r = [[S.luar(cy, z, 2 * math.pi * j / N, .27) for j in range(N)] for z in zs]
    for i in range(1, len(zs)):
        t = i / len(zs)
        r[i] = [max(min(r[i][j], .21), r[i - 1][j] * 1.003) + .0022 * t * math.sin(j * 2 * math.pi * 8 / N) for j in range(N)]
    V, F = kisi(zs, halus(r, 2), cy, N, None, .012)
    ob = objek("rok", V, F, warna(w), .003)
    bobot(ob, tulang="pelvis")
    return ob


def bahan_gambar(folder, kunci, uk, olah=None):
    im = Image.open(difus(folder) if os.path.isdir(folder) else folder).convert("RGBA")
    if olah:
        al = im.getchannel("A")
        im = olah(im)
        im = im.convert("RGBA")
        im.putalpha(al)
    a = np.asarray(im.resize(uk, Image.LANCZOS)).astype(float)
    return a


def isi_alfa(a):
    """Warna di luar alfa diisi rata-rata supaya tepi rambut tidak pucat."""
    k = a[..., 3] > 40
    if k.any() and not k.all():
        m = a[..., :3][k].mean(0)
        t = (a[..., 3:] / 255)
        a[..., :3] = a[..., :3] * t + m * (1 - t)
    return a


TUA = {"grey": True}


def orang(nama, jk, umur, kulit, baju, rambut=None, sepatu="shoes04", nada=(.93, .80, .70), berat=.5, tinggi=.66, otot=.5, alis="eyebrow001", kain=(), wr=None, tambah=()):
    """jk 0 perempuan .. 1 laki-laki; umur MakeHuman (.19 = 10 th, .5 = 25 th); kain: [(warna, (hue0, hue1, sat))]."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
    b = HumanService.create_human(macro_detail_dict={"gender": jk, "age": umur, "muscle": otot, "weight": berat, "proportions": .6, "height": tinggi, "cupsize": .4, "firmness": .5,
                                                     "race": {"asian": 1.0, "caucasian": 0.0, "african": 0.0}})
    rig = HumanService.add_builtin_rig(b, "game_engine")
    TULANG.clear()
    TULANG.update(n.name for n in rig.data.bones)

    def pasang(sub, tipe="Clothes"):
        f = [p for p in glob.glob(f"{MH}/{sub}/*.mhclo")][0]
        return HumanService.add_mhclo_asset(f, b, asset_type=tipe, subdiv_levels=0)
    bagian = []
    for sub, petak, tipe, tris in ((f"clothes/{baju}", "baju", "Clothes", 3600), (f"clothes/{sepatu}" if sepatu else None, "sepatu", "Clothes", 700), (f"hair/{rambut}" if rambut else None, "rambut", "Hair", 1900),
                                   (f"eyebrows/{alis}", "alis", "Eyebrows", 200), ("eyelashes/eyelashes01", "bulu", "Eyelashes", 200), ("eyes/low-poly", "mata", "Eyes", 200)):
        if sub:
            bagian.append((pasang(sub, tipe), petak, tris))
    beku = [bekukan(b, "kulit", 4200)] + [bekukan(o, p, t) for o, p, t in bagian]
    asli = [b] + [o for o, _, _ in bagian]
    badan, kain_ob = beku[0], beku[1]
    zt = max(v.co.z for v in badan.data.vertices)
    s = zt / 1.66
    kp = [v.co for v in badan.data.vertices if v.co.z > zt - .16 * s]
    dada = [v.co for v in kain_ob.data.vertices if 1.0 * s < v.co.z < 1.2 * s and abs(v.co.x) < .12 * s]
    k = {"zt": zt, "s": s, "cy": (min(p.y for p in kp) + max(p.y for p in kp)) / 2, "cb": (min(p.y for p in dada) + max(p.y for p in dada)) / 2, "dasar": [badan, kain_ob]}
    S = Sinar([badan, kain_ob])
    for t in tambah:
        beku.append(t[0](S, k, *t[1:]))
        if t[0] is rok:      # celemek dipasang di atas rok
            S = Sinar([badan, kain_ob, beku[-1]])
    # uv ke atlas
    for o in beku:
        x, y, w, h = PETAK[o["petak"]]
        uv = o.data.uv_layers[0]
        uv.name = "UVMap"
        for d in uv.data:
            u, v = d.uv[0], d.uv[1]
            u, v = min(max(u, 0.0), 1.0), min(max(v, 0.0), 1.0)
            d.uv = ((x + 1 + u * (w - 2)) / 2048, 1 - (y + 1 + (1 - v) * (h - 2)) / 1024)
        while len(o.data.uv_layers) > 1:
            o.data.uv_layers.remove(o.data.uv_layers[1])
        o.data.materials.clear()
        for g in [g for g in o.vertex_groups if g.name not in TULANG]:
            o.vertex_groups.remove(g)
    for o in asli:
        bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in beku:
        o.select_set(True)
    bpy.context.view_layer.objects.active = badan
    bpy.ops.object.join()
    badan.name = "badan"
    mt = bpy.data.materials.new("orang")
    mt.use_nodes = True
    badan.data.materials.append(mt)
    for p in badan.data.polygons:
        p.material_index = 0
    badan.data.color_attributes.active_color = badan.data.color_attributes["Col"]
    bpy.ops.object.vertex_group_limit_total(limit=4)
    bpy.ops.object.vertex_group_normalize_all(lock_active=False)
    badan.parent = rig
    ar = badan.modifiers.new("Armature", 'ARMATURE')
    ar.object = rig
    # atlas
    at = np.zeros((1024, 2048, 4))

    def tempel(petak, a):
        x, y, w, h = PETAK[petak]
        at[y:y + h, x:x + w] = a[:h, :w]
    a = bahan_gambar(f"{MH}/skins/{kulit}", None, (1024, 1024))
    a[..., :3] *= np.array(nada)
    a[..., 3] = 255
    tempel("kulit", a)

    def olah(im):
        if "casualsuit02" in baju or "casualsuit04" in baju or baju == "female_casualsuit01":
            im = hapus_logo(im)
        if "casualsuit06" in baju:
            im = hapus_gambar_putih(im)
        for w, asal in kain:
            im = ganti_kain(im, w, asal)
        return im
    a = bahan_gambar(f"{MH}/clothes/{baju}", None, (640, 640), olah)
    a[..., 3] = 255
    tempel("baju", a)
    if sepatu:
        a = bahan_gambar(f"{MH}/clothes/{sepatu}", None, (384, 256))
        a[..., 3] = 255
        tempel("sepatu", a)
    if rambut:
        a = isi_alfa(bahan_gambar(f"{MH}/hair/{rambut}", None, (384, 384)))
        l = a[..., :3].mean(-1, keepdims=True)
        a[..., :3] = l * np.array(warna(wr)) / max(l[a[..., 3] > 128].mean(), 1) if wr else l * np.array((.50, .44, .40))
        tempel("rambut", a)
    for p, f in (("alis", f"{MH}/eyebrows/{alis}"), ("bulu", f"{MH}/eyelashes/eyelashes01")):
        a = isi_alfa(bahan_gambar(f, None, PETAK[p][2:]))
        a[..., :3] = np.array(warna(wr)) * .8 if wr and p == "alis" else a[..., :3] * .5
        tempel(p, a)
    a = bahan_gambar(f"{MH}/eyes/materials/brown_eye.png", None, (256, 256))
    a[..., 3] = 255
    tempel("mata", a)
    x, y, w, h = PETAK["polos"]
    at[y:y + h, x:x + w] = 255
    im = Image.fromarray(at.clip(0, 255).astype("uint8"), "RGBA")
    im.save(f"{TEX}/{nama}.png")
    im.resize((512, 256), Image.LANCZOS).save(f"{TEX}/{nama}_k.png")
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/orang_{nama}.glb", export_format='GLB', use_selection=True, export_apply=False, export_yup=True, export_skins=True, export_animations=False,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_image_format='NONE', export_def_bones=False)
    print("MODEL", nama, sum(len(p.vertices) - 2 for p in badan.data.polygons), "tinggi %.2f" % zt)


BIRU, DENIM, MERAH = (140, 172, 130), (125, 185, 12), (225, 25, 40)
MAM, MAF = "middleage_asian_male", "middleage_asian_female"
YAM, YAF, OAM, OAF = "young_asian_male", "young_asian_female", "old_asian_male", "old_asian_female"
D = {
    "bapak": dict(jk=1, umur=.62, kulit=MAM, baju="male_casualsuit03", rambut="short02", berat=.6),
    "bapak_b": dict(jk=1, umur=.82, kulit=OAM, baju="male_casualsuit01", rambut="short04", wr="8a8884", kain=[("6a4a34", DENIM)], tambah=[(peci,)], nada=(.90, .77, .66)),
    "bapak_c": dict(jk=1, umur=.60, kulit=MAM, baju="male_casualsuit06", rambut="short04", berat=.78, nada=(.86, .72, .60), alis="eyebrow003"),
    "ibu": dict(jk=0, umur=.55, kulit=MAF, baju="female_elegantsuit01", kain=[("d890a0", MERAH)], tambah=[(rok, "94647e"), (kerudung, "d8a0b0")], alis="eyebrow006"),
    "ibu_b": dict(jk=0, umur=.58, kulit=MAF, baju="female_casualsuit01", rambut="ponytail01", kain=[("c87830", BIRU)], berat=.6, tambah=[(celemek, "a83a2a")], alis="eyebrow006", nada=(.88, .74, .62)),
    "nenek": dict(jk=0, umur=.80, kulit=OAF, baju="female_elegantsuit01", kain=[("7a7090", MERAH)], tambah=[(rok, "867a6a"), (kerudung, "e8e2d6")], tinggi=.52, alis="eyebrow006", wr="9a9690"),
    "bu_sayur": dict(jk=0, umur=.56, kulit=MAF, baju="female_elegantsuit01", kain=[("6a9a50", MERAH)], berat=.62, tambah=[(rok, "5a8a62"), (celemek, "d8b040"), (kerudung, "4a8a52")], alis="eyebrow006", nada=(.90, .76, .64)),
    "bu_pasar": dict(jk=0, umur=.60, kulit=MAF, baju="female_casualsuit01", kain=[("8a4a9a", BIRU)], berat=.7, tambah=[(celemek, "3a7ab0"), (kerudung, "e0b43c")], alis="eyebrow006", nada=(.88, .75, .63)),
    "pemuda": dict(jk=1, umur=.46, kulit=YAM, baju="male_casualsuit04", rambut="short01", kain=[("1a7a8a", BIRU)], sepatu="shoes05"),
    "petugas": dict(jk=1, umur=.48, kulit=YAM, baju="male_casualsuit04", rambut="short04", kain=[("c02418", BIRU)], tambah=[(kubah, "b01c14", .022, .008, .075)], sepatu="shoes05", nada=(.88, .74, .62)),
    "penjaga": dict(jk=1, umur=.60, kulit=MAM, baju="male_casualsuit01", rambut="short04", kain=[("8a7a58", DENIM)], tambah=[(kubah, "3a3428", .022, .008, .075)], otot=.6, nada=(.84, .70, .58), alis="eyebrow003"),
    "tukang": dict(jk=1, umur=.56, kulit=MAM, baju="male_worksuit01", rambut="short01", otot=.65, nada=(.80, .65, .53), alis="eyebrow003"),
    "tukang_b": dict(jk=1, umur=.64, kulit=MAM, baju="male_casualsuit06", rambut="short02", otot=.62, nada=(.80, .66, .54), tambah=[(caping,)]),
    "petani": dict(jk=1, umur=.68, kulit=MAM, baju="male_casualsuit01", rambut="short04", kain=[("4a6a4a", DENIM)], tambah=[(caping,)], berat=.4, nada=(.78, .63, .51)),
    "petani_b": dict(jk=1, umur=.80, kulit=OAM, baju="male_casualsuit01", rambut="short04", wr="8a8884", kain=[("5a5668", DENIM)], tambah=[(caping,)], berat=.42, nada=(.80, .66, .55)),
    "mandor": dict(jk=1, umur=.60, kulit=MAM, baju="male_casualsuit03", rambut="short04", berat=.66, tambah=[(rompi,), (kubah, "f0c020", .040, .016, .035, .012)], nada=(.86, .72, .60)),
    "mandor_b": dict(jk=1, umur=.54, kulit=YAM, baju="male_casualsuit01", rambut="short04", kain=[("50607a", DENIM)], tambah=[(rompi, "c8d820"), (kubah, "e8e8e4", .040, .016, .035, .012)], nada=(.84, .70, .58)),
    "anak_a": dict(jk=1, umur=.19, kulit=YAM, baju="male_casualsuit04", rambut="short03", kain=[("d83020", BIRU)], sepatu="shoes06", nada=(.90, .77, .66)),
    "anak_b": dict(jk=1, umur=.21, kulit=YAM, baju="male_casualsuit04", rambut="short01", kain=[("e8b020", BIRU)], sepatu="shoes05", nada=(.84, .70, .58)),
    "anak_c": dict(jk=0, umur=.19, kulit=YAF, baju="female_casualsuit01", rambut="braid01", kain=[("e07090", BIRU)], sepatu="shoes05", alis="eyebrow006"),
}
for n in WHICH or D:
    orang(n, **D[n])
