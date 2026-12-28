"""Render kartu daun/rumput (RGBA 1024) dari model CC0 Poly Haven dengan Blender Cycles, cahaya langit rata (terang-gelap alami di dalam rumpun).
Pakai: python3 kartu.py <mentah> <keluar> [nama ...]"""
import bpy, sys, os, math, json, random
import numpy as np
from mathutils import Matrix, Vector
RAW, OUT = sys.argv[1:3]
S = 1024
# nama: model, daftar node (awalan) atau None, pusat (pecahan kotak pembatas x,y,z Blender: z ke atas), jari (m) atau None = seluruhnya, arah pandang (derajat azimut, elevasi), pengali, saturasi
K = {
 "ek_a": ("island_tree_02", None, (.62, .35, .80), .85, (30, 25), (1, 1, 1), 1),
 "ek_b": ("island_tree_02", None, (.35, .75, .72), .80, (200, 20), (1, 1, 1), 1),
 "ek_c": ("island_tree_01", None, (.22, .5, .72), .85, (250, 15), (1, 1, 1), 1),
 "rimbun": ("jacaranda_tree", None, (.20, .35, .72), 1.9, (270, 20), (1, 1, 1), 1),
 "birch": ("tree_small_02", None, (.45, .4, .84), .75, (0, 25), (1, 1, 1), 1),
 "cemara": ("fir_sapling", ["fir_sapling_a"], None, None, (0, 5), (1, 1, 1), 1),
 "cemara_b": ("fir_sapling", ["fir_sapling_b"], None, None, (90, 5), (1, 1, 1), 1),
 "pinus": ("pine_sapling_small", ["pine_sapling_small_a"], None, None, (0, 5), (1, 1, 1), 1),
 "pohon_cemara": ("fir_sapling_medium", ["fir_sapling_medium_a"], None, None, (0, 5), (1, 1, 1), 1),
 "pohon_cemara_b": ("fir_sapling_medium", ["fir_sapling_medium_b"], None, None, (90, 5), (1, 1, 1), 1),
 "pakis": ("fern_02", ["fern_02_b"], None, None, (0, 12), (1, 1, 1), 1),
 "pakis_b": ("fern_02", ["fern_02_c"], None, None, (0, 12), (1, 1, 1), 1),
 "semak": ("shrub_04", None, None, None, (0, 5), (1, 1, 1), 1, 14, .55),
 "rumput": ("grass_medium_01", ["grass_medium_01_large", "grass_medium_01_mid"], None, None, (0, 6), (1, 1, 1), 1, 26, .55),
 "rumput_tinggi": ("grass_medium_01", ["grass_medium_01_large", "grass_medium_01_tall"], None, None, (0, 4), (1, 1, 1), 1, 22, .42),
 "semanggi": ("celandine_01", ["celandine_01_a", "celandine_01_b", "celandine_01_d", "celandine_01_e"], None, None, (0, 30), (1, 1, 1), 1, 16, .5),
 "jelatang": ("nettle_plant", None, None, None, (0, 5), (1, 1, 1), 1, 14, .42),
 "bunga_kuning": ("dandelion_01", None, None, None, (0, 10), (1, 1, 1), 1, 9, .35),
 "bunga_ungu": ("periwinkle_plant", None, None, None, (0, 8), (1, 1, 1), 1, 9, .5),
}


def muat(m, nodes):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f"{RAW}/model/{m}/{m}.gltf")
    obs = [o for o in bpy.data.objects if o.type == "MESH"]
    if nodes:
        for o in list(obs):
            if not any(o.name.startswith(n) for n in nodes): bpy.data.objects.remove(o); obs.remove(o)
    return obs


def titik(o):
    a = np.empty(len(o.data.vertices) * 3, "f"); o.data.vertices.foreach_get("co", a)
    a = a.reshape(-1, 3); M = np.array(o.matrix_world)
    return a @ M[:3, :3].T + M[:3, 3]


def saring(o, P, c, r):
    """sisakan segitiga yang seluruh titiknya di dalam bola"""
    me = o.data
    n = len(me.polygons); idx = np.empty(len(me.loops), "i"); me.loops.foreach_get("vertex_index", idx)
    if len(idx) != n * 3: raise SystemExit("bukan segitiga")
    idx = idx.reshape(-1, 3); d = np.linalg.norm(P - c, axis=1)
    k = (d[idx] < r).all(1)
    btg = [i for i, mt in enumerate(me.materials) if mt.name.split('.')[0] in ('island_tree_01', 'island_tree_02', 'jacaranda_tree_trunk', 'tree_small_02_trunk')]
    mq = np.empty(n, 'i'); me.polygons.foreach_get('material_index', mq); k &= ~np.isin(mq, btg); idx = idx[k]
    if len(idx) == 0: return None
    uv = np.empty(n * 6, "f"); me.uv_layers[0].data.foreach_get("uv", uv); uv = uv.reshape(-1, 3, 2)[k]
    mi = np.empty(n, "i"); me.polygons.foreach_get("material_index", mi); mi = mi[k]
    u, inv = np.unique(idx, return_inverse=True)
    m2 = bpy.data.meshes.new("s"); m2.from_pydata(P[u].tolist(), [], inv.reshape(-1, 3).tolist())
    for mt in me.materials: m2.materials.append(mt)
    m2.polygons.foreach_set("material_index", mi); l = m2.uv_layers.new(); l.data.foreach_set("uv", uv.ravel()); m2.update()
    q = bpy.data.objects.new("s", m2); bpy.context.collection.objects.link(q); return q


def bahan():
    for m in bpy.data.materials:
        if not m.use_nodes: continue
        t = m.node_tree; b = [n for n in t.nodes if n.type == "BSDF_PRINCIPLED"]
        if not b: continue
        b = b[0]; b.inputs["Roughness"].default_value = 1; b.inputs["Specular IOR Level"].default_value = 0
        for n in ("Metallic", "Roughness"):
            for l in list(b.inputs[n].links): t.links.remove(l)
        b.inputs["Metallic"].default_value = 0
        f = f"{RAW}/alfa/{m.name.split('.')[0]}.png"
        if os.path.exists(f):
            im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(f); im.image.colorspace_settings.name = "Non-Color"
            for l in list(b.inputs["Alpha"].links): t.links.remove(l)
            t.links.new(im.outputs["Color"], b.inputs["Alpha"])
        for v in list(b.inputs["Base Color"].links):
            if v.from_node.type != "TEX_IMAGE":      # warna titik/campuran: ambil gambarnya langsung
                g = [n for n in t.nodes if n.type == "TEX_IMAGE" and n.image and "diff" in n.image.name]
                if g: t.links.new(g[0].outputs["Color"], b.inputs["Base Color"])


def tabur(obs, n, lebar):
    """rumpun: salinan acak dalam lingkaran selebar `lebar` meter"""
    rnd = random.Random(3); out = []
    for i in range(n):
        o = obs[i % len(obs)]; q = o.copy(); bpy.context.collection.objects.link(q)
        a = rnd.uniform(0, 6.283); t = math.sqrt(rnd.random()) * lebar / 2
        q.matrix_world = Matrix.Translation((math.cos(a) * t, math.sin(a) * t * .5, 0)) @ Matrix.Rotation(rnd.uniform(0, 6.28), 4, "Z") @ Matrix.Scale(rnd.uniform(.75, 1.15) * (1.1 - .45 * t / lebar * 2), 4) @ Matrix.Diagonal((*o.matrix_world.to_scale(), 1)) @ o.matrix_world.to_quaternion().to_matrix().to_4x4()
        out.append(q)
    for o in obs: bpy.data.objects.remove(o)
    bpy.context.view_layer.update()
    return out


def render(nama):
    m, nodes, pc, r, (az, el), mul, sat = K[nama][:7]
    obs = muat(m, nodes)
    if len(K[nama]) > 7: obs = tabur(obs, *K[nama][7:])
    P = [titik(o) for o in obs]; A = np.concatenate(P); lo, hi = A.min(0), A.max(0)
    print(nama, "kotak", lo.round(2), hi.round(2))
    if r:
        c = lo + (hi - lo) * np.array(pc)
        baru = [saring(o, p, c, r) for o, p in zip(obs, P)]
        for o in obs: bpy.data.objects.remove(o)
        obs = [o for o in baru if o]; A = np.concatenate([titik(o) for o in obs])
    bahan()
    lo, hi = A.min(0), A.max(0); c = (lo + hi) / 2
    a, e = math.radians(az), math.radians(el)
    d = np.array([math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)])
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
    cam.type = "ORTHO"; cam.clip_end = 1000
    R = Vector(d).to_track_quat("Z", "Y").to_matrix(); Rn = np.array(R)
    Q = (A - c) @ Rn; q0, q1 = Q[:, :2].min(0), Q[:, :2].max(0); uk = float((q1 - q0).max()) * 1.02
    pusat = Rn @ np.array([*((q0 + q1) / 2), 0]) + c
    if not r: pusat = Rn @ np.array([(q0[0] + q1[0]) / 2, q0[1] + uk / 2 - uk * .005, 0]) + c      # berdiri di tepi bawah kartu
    cam.ortho_scale = uk
    co.matrix_world = Matrix.Translation(Vector(pusat + d * 100)) @ R.to_4x4()
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    su = bpy.data.lights.new("s", "SUN"); su.energy = 1.2; so = bpy.data.objects.new("s", su); so.rotation_euler = (math.radians(35), math.radians(15), 0); sc.collection.objects.link(so)
    sc.render.engine = "CYCLES"; sc.cycles.samples = 20; sc.cycles.use_denoising = False; sc.cycles.device = "CPU"
    sc.cycles.max_bounces = 3; sc.cycles.transparent_max_bounces = 16
    sc.render.resolution_x = sc.render.resolution_y = S; sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"; sc.render.image_settings.color_mode = "RGBA"
    sc.render.filepath = f"{OUT}/{nama}.png"; bpy.ops.render.render(write_still=True)
    json.dump({"uk": uk, "mul": mul, "sat": sat}, open(f"{OUT}/{nama}.json", "w"))


for n in (sys.argv[3:] or K): render(n)
