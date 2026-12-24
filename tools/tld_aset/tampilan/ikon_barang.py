#!/usr/bin/env python3
"""Ikon barang yang bukan perlengkapan (ramuan, makanan, harta, bahan), dimodelkan & dirender sendiri dengan Blender (bpy, Cycles).
   python3 ikon_barang.py <keluar> [id ...]   -> PNG transparan 320"""
import bpy, sys, math, random
from mathutils import Vector, noise
OUT = sys.argv[1]; HANYA = sys.argv[2:]
def bersih():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = False
    try: sc.cycles.use_denoising = True
    except Exception: pass
    sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 320; sc.view_settings.view_transform = "AgX" if False else "Standard"
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.30, .33, .42, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
    for p, e, c, s in (((-3, -3.2, 4.5), 330, (1, .87, .68), 1.6), ((3.6, 2.6, 2.6), 300, (.55, .72, 1), 1.4), ((2.5, -3.5, .6), 50, (1, .75, .5), 2.5)):
        l = bpy.data.lights.new("l", "AREA"); l.energy = e; l.color = c; l.size = s; o = bpy.data.objects.new("l", l); o.location = p; o.rotation_euler = (-Vector(p)).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(o)
    c = bpy.data.cameras.new("c"); c.type = "ORTHO"; c.ortho_scale = 2.5; o = bpy.data.objects.new("c", c); o.location = (0, -6, 2.6); o.rotation_euler = (Vector((0, 0, 0)) - o.location).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(o); sc.camera = o
def bahan(warna, kasar=.5, logam=0., tembus=0., pijar=0., ior=1.45, bintik=0., skala=6., warna2=None, benjol=0.):
    m = bpy.data.materials.new("m"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*warna, 1); b.inputs["Roughness"].default_value = kasar; b.inputs["Metallic"].default_value = logam
    b.inputs["Transmission Weight"].default_value = tembus; b.inputs["IOR"].default_value = ior
    if pijar: b.inputs["Emission Color"].default_value = (*warna, 1); b.inputs["Emission Strength"].default_value = pijar
    if warna2 or benjol:
        co = t.nodes.new("ShaderNodeTexCoord"); n = t.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value = skala; n.inputs["Detail"].default_value = 8; t.links.new(co.outputs["Object"], n.inputs["Vector"])
        if warna2:
            r = t.nodes.new("ShaderNodeValToRGB"); r.color_ramp.elements[0].position = .35; r.color_ramp.elements[1].position = .68; r.color_ramp.elements[0].color = (*warna, 1); r.color_ramp.elements[1].color = (*warna2, 1); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs["Base Color"])
        if benjol:
            u = t.nodes.new("ShaderNodeBump"); u.inputs["Strength"].default_value = benjol; u.inputs["Distance"].default_value = .06; t.links.new(n.outputs[0], u.inputs["Height"]); t.links.new(u.outputs[0], b.inputs["Normal"])
    return m
def obj(v, f, m, halus=True, lok=(0, 0, 0), rot=(0, 0, 0), sk=(1, 1, 1), sub=0, bevel=0.):
    me = bpy.data.meshes.new("o"); me.from_pydata(v, [], f); me.update(); o = bpy.data.objects.new("o", me); bpy.context.scene.collection.objects.link(o); o.data.materials.append(m); o.location = lok; o.rotation_euler = [math.radians(a) for a in rot]; o.scale = sk
    if halus:
        for p in me.polygons: p.use_smooth = True
    if bevel: b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = 3
    if sub: s = o.modifiers.new("s", "SUBSURF"); s.levels = s.render_levels = sub
    return o
def putar(prof, m, n=64, **k):
    v, f = [], []
    for r, z in prof:
        for i in range(n): a = 2 * math.pi * i / n; v.append((r * math.cos(a), r * math.sin(a), z))
    for j in range(len(prof) - 1):
        for i in range(n): a, b = j * n + i, j * n + (i + 1) % n; f.append((a, b, b + n, a + n))
    f.append(tuple(range(n))[::-1]); f.append(tuple(range((len(prof) - 1) * n, len(prof) * n))); return obj(v, f, m, **k)
def bola(m, r=1., ub=None, seg=48, **k):
    v, f = [], []
    for j in range(seg // 2 + 1):
        for i in range(seg):
            t, a = math.pi * j / (seg // 2), 2 * math.pi * i / seg; p = Vector((math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t))) * r
            v.append(tuple(ub(p) if ub else p))
    for j in range(seg // 2):
        for i in range(seg): a, b = j * seg + i, j * seg + (i + 1) % seg; f.append((a, a + seg, b + seg, b))
    return obj(v, f, m, **k)
def kotak(s, m, **k):
    x, y, z = (q / 2 for q in s); v = [(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)]
    return obj(v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], m, halus=False, **k)
def permata(m, n=8, **k):
    v = [(0, 0, -.95)]; r1 = [(.98 * math.cos(2 * math.pi * i / n), .98 * math.sin(2 * math.pi * i / n), .12) for i in range(n)]; r2 = [(.60 * math.cos(2 * math.pi * (i + .5) / n), .60 * math.sin(2 * math.pi * (i + .5) / n), .50) for i in range(n)]; v += r1 + r2
    f = [(0, 1 + (i + 1) % n, 1 + i) for i in range(n)] + [(1 + i, 1 + (i + 1) % n, 1 + n + i) for i in range(n)] + [(1 + (i + 1) % n, 1 + n + (i + 1) % n, 1 + n + i) for i in range(n)] + [tuple(range(1 + n, 1 + 2 * n))]
    return obj(v, f, m, halus=False, **k)
EMAS = lambda: bahan((.83, .52, .15), .28, 1., benjol=.12, skala=9)
KAYU = lambda: bahan((.20, .10, .045), .7, warna2=(.36, .20, .09), skala=5, benjol=.4)
def botol(c, kilau):
    kaca = bahan((.93, .97, 1), .02, tembus=1.); pr = [(.02, -1.0), (.55, -1.0), (.74, -.86), (.80, -.60), (.72, -.28), (.46, .06), (.27, .26), (.24, .62), (.33, .70), (.33, .80), (.24, .80)]
    putar(pr, kaca); putar([(.02, -.93), (.50, -.93), (.68, -.82), (.735, -.60), (.665, -.30), (.52, -.12), (.02, -.12)], bahan(c, .1, pijar=kilau)); putar([(.21, .62), (.23, .82), (.25, 1.05), (.02, 1.05)], bahan((.45, .28, .14), .9, warna2=(.30, .17, .08), skala=14, benjol=.5))
    putar([(.262, .40), (.285, .42), (.285, .50), (.262, .52)], EMAS()); permata(EMAS(), 6, lok=(0, -.80, -.52), sk=(.13, .06, .16), rot=(0, 0, 0))
def ramuan(): botol((.62, .015, .02), .55)
def ramuan_kekuatan(): botol((.95, .34, .02), .9)
def taring_goblin():
    n, k = 24, 26; v, f = [], []
    for j in range(k + 1):
        t = j / k; r = .36 * (1 - t ** 1.7) + .012; a0 = t * 1.25; c = Vector((-.55 + 1.35 * math.sin(a0), 0, -.85 + 1.75 * t))
        for i in range(n): a = 2 * math.pi * i / n; v.append((c.x + r * math.cos(a), r * .8 * math.sin(a), c.z + r * .25 * math.sin(a0) * math.cos(a)))
    for j in range(k):
        for i in range(n): a, b = j * n + i, j * n + (i + 1) % n; f.append((a, b, b + n, a + n))
    f.append(tuple(range(n))[::-1]); obj(v, f, bahan((.80, .72, .55), .35, warna2=(.93, .89, .78), skala=3, benjol=.15)); putar([(.36, -.98), (.43, -.95), (.43, -.72), (.36, -.68)], EMAS(), lok=(-.53, 0, 0), rot=(0, 6, 0))
def koin(lok=(0, 0, 0), rot=(62, 0, -18), s=.95):
    m = bahan((.70, .42, .12), .34, 1., benjol=.35, skala=5, warna2=(.86, .58, .22)); o = putar([(.02, -.07), (.98, -.07), (1.0, -.04), (1.0, .06), (.97, .09), (.86, .09), (.84, .04), (.02, .04)], m, lok=lok, rot=rot, sk=(s,) * 3)
    for k in range(8): a = k * math.pi / 4; b = kotak((.34 if k % 2 else .46, .07, .09), m, bevel=.02); b.parent = o; b.location = (.42 * math.cos(a), .42 * math.sin(a), .05); b.rotation_euler = (0, 0, a)
    b = bola(m, .20); b.parent = o; b.location = (0, 0, .03); b.scale = (1, 1, .5)
def koin_kuno(): koin((-.12, .2, .14)); koin((.34, -.5, -.72), (80, 0, 14), .62)
def lambang_malzareth():
    g = bahan((.05, .045, .06), .35, 1., benjol=.4); putar([(.02, -.08), (.95, -.08), (1.0, 0), (.95, .09), (.78, .09), (.74, .03), (.02, .03)], g, 8, rot=(78, 0, 0), halus=False)
    permata(bahan((.30, .03, .75), .04, pijar=.9), 6, rot=(90, 0, 0), sk=(.34, .52, .30), lok=(0, -.14, 0))
    for k in range(8):
        a = k * math.pi / 4; L = .60 if k % 2 == 0 else .42; obj([(-.09, 0, .92), (.09, 0, .92), (0, 0, .92 + L * .5), (0, -.09, .95), (0, .09, .95)], [(0, 3, 2), (3, 1, 2), (1, 4, 2), (4, 0, 2), (0, 4, 1, 3)], bahan((.45, .30, .62), .25, 1.), halus=False, rot=(0, math.degrees(a), 0))
def permata_merah(): permata(bahan((.80, .012, .03), .02, tembus=.35, pijar=.30, ior=1.76), rot=(18, 0, 10), lok=(0, 0, .12))
def berlian(): permata(bahan((.50, .84, 1.), .01, tembus=.55, pijar=.16, ior=2.2), rot=(18, 0, 10), lok=(0, 0, .12))
def roti():
    def ub(p): return Vector((p.x * 1.08, p.y * .62, (p.z * .52 if p.z > 0 else p.z * .22) + noise.noise(p * 2.2) * .05))
    bola(bahan((.42, .19, .055), .62, warna2=(.68, .38, .13), skala=3.4, benjol=.35), ub=ub, lok=(0, 0, -.12), rot=(0, 0, 22))
    for k in (-1, 0, 1): bola(bahan((.86, .66, .38), .85, warna2=(.94, .80, .55), skala=12, benjol=.6), ub=lambda p: Vector((p.x * .085, p.y * .40, p.z * .06)), lok=(.42 * k * .93, .42 * k * .37, .335 - .07 * abs(k)), rot=(0, 14 * k, 48))
def sup_ayam():
    putar([(.02, -.62), (.42, -.62), (.46, -.52), (.72, -.32), (.98, .08), (1.04, .20), (.98, .22), (.92, .10), (.02, .08)], KAYU()); putar([(.02, .06), (.925, .06), (.925, .125), (.02, .13)], bahan((.72, .36, .06), .12, warna2=(.86, .52, .13), skala=3))
    random.seed(3)
    for c, n in (((.86, .30, .04), 7), ((.12, .34, .05), 9), ((.88, .72, .50), 6)):
        for _ in range(n): a, r = random.random() * 6.28, .78 * math.sqrt(random.random()); bola(bahan(c, .5), .10 + .06 * random.random(), lok=(r * math.cos(a), r * math.sin(a), .14), sk=(1, 1, .6), seg=20)
    bola(KAYU(), 1, ub=lambda p: Vector((p.x * .05, p.y * .05, p.z * .72)), lok=(.62, .20, .55), rot=(0, 34, 0))
def daging_bakar():
    def ub(p): return Vector((p.x * (.80 - .22 * p.x), p.y * .60, p.z * .62)) + Vector((1, 1, 1)) * noise.noise(p * 2.6) * .09
    bola(bahan((.16, .045, .018), .38, warna2=(.46, .17, .055), skala=3.6, benjol=.8), ub=ub, lok=(-.22, 0, .12), rot=(0, 24, 0)); t = bahan((.86, .78, .62), .5, benjol=.2)
    bola(t, 1, ub=lambda p: Vector((p.x * .52, p.y * .10, p.z * .10)), lok=(.66, 0, -.30), rot=(0, 24, 0))
    for d in (-.09, .09): bola(t, .14, lok=(1.08, d, -.49 + abs(d)))
def kartu_keahlian():
    o = kotak((1.30, .05, 1.85), bahan((.30, .035, .03), .6, benjol=.3, skala=20), bevel=.05, rot=(-8, 0, -16)); 
    for s, m, y in (((1.14, .03, 1.68), EMAS(), -.02), ((1.05, .03, 1.58), bahan((.62, .48, .28), .8, warna2=(.76, .62, .40), skala=4), -.03)): b = kotak(s, m, bevel=.02); b.parent = o; b.location = (0, y, 0)
    m = bahan((.50, .05, .04), .5)
    for q in range(5): a = q * 2 * math.pi / 5; b = obj([(-.11, 0, .10), (.11, 0, .10), (0, 0, .55), (0, -.07, .15)], [(0, 1, 3), (1, 2, 3), (2, 0, 3), (0, 2, 1)], EMAS(), halus=False); b.parent = o; b.location = (0, -.05, .05); b.rotation_euler = (0, a, 0)
def radar_musuh():
    putar([(.02, -.16), (.92, -.16), (1.0, -.08), (1.0, .10), (.93, .15), (.82, .15), (.80, .08), (.02, .08)], EMAS(), rot=(58, 0, -12)); 
    e = bpy.data.objects.new("e", None); bpy.context.scene.collection.objects.link(e); e.rotation_euler = [math.radians(a) for a in (58, 0, -12)]
    def t(o, l, r=(0, 0, 0)): o.parent = e; o.location = l; o.rotation_euler = [math.radians(a) for a in r]
    t(putar([(.02, 0), (.79, 0), (.79, .02), (.02, .02)], bahan((.72, .62, .42), .7, warna2=(.82, .74, .55), skala=5)), (0, 0, .085))
    for k in range(12): t(kotak((.12 if k % 3 == 0 else .06, .025, .012), bahan((.10, .05, .02), .6)), (.68 * math.cos(k * math.pi / 6), .68 * math.sin(k * math.pi / 6), .11), (0, 0, k * 30))
    for s, c in ((1, (.62, .03, .02)), (-1, (.12, .12, .14))): t(obj([(0, -.085, 0), (0, .085, 0), (.56 * s, 0, .0), (0, 0, .05)], [(0, 2, 3), (2, 1, 3), (1, 0, 3), (0, 1, 2)], bahan(c, .3, .7), halus=False), (0, 0, .17), (0, 0, 38))
    t(bola(EMAS(), .075), (0, 0, .19)); t(bola(bahan((1, 1, 1), .0, tembus=1.), .79, ub=lambda p: Vector((p.x, p.y, abs(p.z) * .14))), (0, 0, .12))
def kayu():
    for k, (l, r) in enumerate((((0, .1, -.42), 4), ((.02, -.42, -.40), -6), ((-.02, -.16, .08), 12))):
        def ub(j): return
        o = putar([(.02, -.95), (.27, -.95), (.30, -.93), (.31, 0), (.29, .93), (.27, .95), (.02, .95)], bahan((.10, .055, .028), .9, warna2=(.26, .15, .075), skala=7, benjol=1.), 28, lok=l, rot=(0, 90, r)); p = putar([(.02, 0), (.255, 0), (.255, .02), (.02, .02)], bahan((.60, .38, .18), .8, warna2=(.74, .52, .28), skala=9), 28); p.parent = o; p.location = (0, 0, .945); q = p.copy(); q.location = (0, 0, -.965); bpy.context.scene.collection.objects.link(q)
def bongkah_batu():
    for l, r, s in (((-.12, 0, -.02), .78, 1), ((.62, -.42, -.44), .36, 5), ((-.60, -.52, -.50), .28, 9)):
        def ub(p, s=s): q = p * (1 + .34 * noise.noise(p * 1.5 + Vector((s, s, s))) + .10 * noise.noise(p * 5)); return Vector((round(q.x * 5) / 5 * .35 + q.x * .65, round(q.y * 5) / 5 * .35 + q.y * .65, (round(q.z * 5) / 5 * .35 + q.z * .65) * .86))
        o = bola(bahan((.20, .19, .18), .9, warna2=(.42, .40, .37), skala=4, benjol=.9), 1, ub=ub, seg=28, lok=l, sk=(r,) * 3); [setattr(p, "use_smooth", False) for p in o.data.polygons]
def serat():
    random.seed(5); m1, m2 = bahan((.30, .34, .08), .8, warna2=(.52, .50, .18), skala=3), bahan((.55, .42, .16), .8)
    for k in range(110):
        a, r = random.random() * 6.28, .20 * math.sqrt(random.random()); x, y = r * math.cos(a), r * math.sin(a); e = 2.1 + random.random() * .6; h = .8 + random.random() * .3; w = .028; g = random.uniform(-.12, .12); v = []; n = 9
        for j in range(n): t = j / (n - 1) * 2 - 1; q = 1 + e * abs(t) ** 2.2 * .9; v += [(x * q + g * t * t - w * (1 - .7 * t * t), y * q, t * h), (x * q + g * t * t + w * (1 - .7 * t * t), y * q, t * h)]
        obj(v, [(2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2) for j in range(n - 1)], m1 if k % 3 else m2, rot=(0, 22, 0))
    for d in (-.06, 0, .06): putar([(.225, d - .035), (.262, d), (.225, d + .035)], KAYU(), rot=(0, 22, 0))
def cincin_emas():
    e = bpy.data.objects.new("e", None); bpy.context.scene.collection.objects.link(e); e.rotation_euler = [math.radians(a) for a in (6, 0, 28)]
    n = 72; pr = [(.70, -.13), (.78, -.16), (.86, -.12), (.88, 0), (.86, .12), (.78, .16), (.70, .13), (.70, -.13)]; g = bahan((.90, .58, .18), .16, 1.); o = putar(pr[:-1], g, n, rot=(90, 0, 0)); o.parent = e; o.data.polygons[-1].use_smooth = False
    me = o.data; import bmesh; bm = bmesh.new(); bm.from_mesh(me); [bm.faces.remove(f) for f in [f for f in bm.faces if len(f.verts) > 4]]; b0 = [ed for ed in bm.edges if ed.is_boundary]; bmesh.ops.bridge_loops(bm, edges=b0); [setattr(f, "smooth", True) for f in bm.faces]; bm.to_mesh(me); bm.free(); o.location = (0, 0, -.22)
    k = putar([(.02, -.10), (.17, -.10), (.27, .06), (.29, .16), (.24, .16), (.22, .06), (.02, .02)], g, 8, halus=False); k.parent = e; k.location = (0, 0, .70)
    for q in range(4): a = math.pi / 4 + q * math.pi / 2; c = bola(g, .055, seg=16); c.parent = e; c.location = (.25 * math.cos(a), .25 * math.sin(a), .90)
    p = permata(bahan((.80, .015, .06), .02, tembus=.3, pijar=.35, ior=1.76)); p.parent = e; p.scale = (.27, .27, .22); p.location = (0, 0, .88)
def sayap_malaikat():
    bpy.context.scene.camera.data.ortho_scale = 3.9
    random.seed(8)
    def bulu(L, w, m):
        v, f = [], []; n = 12
        for j in range(n + 1): t = j / n; b = w * min(1, 3.2 * t + .25) * (1 - max(0, (t - .72) / .28) ** 2) ** .5; v += [(-b, .035 * t * t * L, -t * L), (0, -.045 * (1 - t * .6), -t * L), (b * .72, .03 * t * t * L, -t * L)]
        for j in range(n): a = 3 * j; f += [(a, a + 3, a + 4, a + 1), (a + 1, a + 4, a + 5, a + 2)]
        return obj(v, f, m, halus=False)
    ms = [bahan(c, .7, benjol=.25, skala=14) for c in ((.80, .80, .84), (.88, .87, .86), (.70, .72, .80), (.93, .88, .78))]
    for s in (-1, 1):
        for row, (n, L0, L1, w, d) in enumerate(((12, .72, 1.42, .105, .0), (11, .46, .82, .095, -.07), (10, .28, .44, .085, -.13))):
            for k in range(n):
                t = k / (n - 1); x = .10 + .92 * t ** .9; z = .28 + .52 * math.sin(t * 2.1) - .10 * t; o = bulu(L0 + (L1 - L0) * t, w * (1 + .25 * t), ms[(k + row) % 4]); o.location = (s * x, d - .012 * k, z - .04 * row); o.rotation_euler = (math.radians(-4), math.radians(-s * (4 + 58 * t ** 1.25)), 0)
                if s < 0: o.scale = (-1, 1, 1)
        bola(ms[1], 1, ub=lambda p: Vector((p.x * .10, p.y * .10, p.z * .10)), lok=(s * .10, -.12, .28))
        for k in range(14): t = k / 13; bola(ms[k % 2], .085 - .035 * t, lok=(s * (.10 + .92 * t ** .9), -.16, .30 + .52 * math.sin(t * 2.1) - .10 * t), seg=16)
SEMUA = [cincin_emas, sayap_malaikat, ramuan, ramuan_kekuatan, taring_goblin, lambang_malzareth, koin_kuno, permata_merah, berlian, roti, sup_ayam, daging_bakar, kartu_keahlian, radar_musuh, kayu, bongkah_batu, serat]
for fn in SEMUA:
    if HANYA and fn.__name__ not in HANYA: continue
    bersih(); fn(); bpy.context.scene.render.filepath = f"{OUT}/{fn.__name__}.png"; bpy.ops.render.render(write_still=True); print("OK", fn.__name__, flush=True)
