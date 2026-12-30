"""Pembuat model kendaraan ORISINAL Juragan Cargo (Blender, prosedural; tidak memakai model orang lain).
Pakai: blender -b -P kendaraan.py -- <folder_keluar> [nama ...] [--render folder] [--cepat]
Sumbu Blender: +Y depan, +X kanan, +Z atas  ->  Godot: -Z depan, +X kanan, +Y atas."""
import importlib
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kd_kabin
from bg_dasar import satukan_warna
from kd_dasar import bake_ao, box, join, link, new_obj, new_since, objs, reset, uv_box, uv_pelat
from kd_roda import wheel
from kd_shell import Shell, inner_lining

args = sys.argv[sys.argv.index("--") + 1:]
OUT = args[0]
RENDER = args[args.index("--render") + 1] if "--render" in args else ""
PICKUP = ["badak", "tupai", "kerbau", "banteng", "gajah", "kudanil", "rusa"]
LALU = ["hatch", "minibus", "truk"]
WHICH = [a for a in args[1:] if a in PICKUP + LALU] or PICKUP + LALU


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def finish(name, parts, others, gabung=False):
    for p in parts:
        if not p.data.uv_layers:
            (uv_pelat if p.data.materials and p.data.materials[0].name == "pelat" else uv_box)(p)
    body = join(parts, "bodi")
    for o in others:
        uv_box(o)
    if gabung:       # hemat draw call: bahan polos menjadi warna titik
        for a, b in GABUNG.items():
            bpy.data.materials[a].name = b
    st = [o for o in others if o.name in ("setir", "roda")]
    bpy.context.view_layer.update()
    if "--cepat" not in args:
        bake_ao([body] + [o for o in others if o not in st])
        for o in st:
            bake_ao([o], ground=False, dist=0.12, strength=0.9)
    if gabung:
        satukan_warna([body] + others)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format='GLB', use_selection=True, export_apply=True,
                              export_yup=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_image_format='NONE')
    print("MODEL", name, {o.name: tris(o) for o in [body] + others})


def pickup(name):
    m = importlib.import_module("kd_" + name)
    reset()
    base = objs()
    sh = Shell(m.ST, level=2, **m.SHELL)
    inner_lining(sh.ob, "interior", max(v[1] for v in m.ST[m.SHELL["ws"]]) + .05)
    m.detail(sh)
    kd_kabin.interior(m.KABIN, m.KABIN.get("baris2", 0))
    parts = new_since(base)
    c = m.C
    others = [kd_kabin.setir(m.KABIN), wheel(c["R"], c["WB"], gaya=m.KABIN["roda"])]
    others += kd_kabin.wiper(sh, *m.KABIN.get("wiper", (m.ST[3][8][2] + .045,)))
    if hasattr(m, "tambahan"):      # bagian bergerak lain, mis. daun pintu boks
        others += m.tambahan(sh)
    finish(name, parts, others)
    k = m.KABIN
    return c["TX"], c["AF"], c["AR"], c["R"], (.37 * k["sx"], .30 + k["dy"], 1.42 + k["dz"])


GABUNG = {"karet": "polos#0d0d0f", "plastik": "polos#17171a", "besi": "polos#141517", "ban": "polos#111112", "interior": "polos#232428", "velg": "plastik#a4a7ac",
          "krom": "plastik#d4d6da", "boks": "plastik#cfd2d4", "sein_kiri": "plastik#c85a08", "sein_kanan": "plastik#c85a08", "lampu_mundur": "plastik#d8d8d8"}


def lalu(name):
    import kd_lalu
    S, sg, ws, rear, af, ar, r, wx, ax, groups, detail, lvl = kd_lalu.JENIS[name]
    reset()
    base = objs()
    arches = [(af, r + .02)] + ([] if name == "truk" else [(ar, r + .02)])
    sh = Shell(S, sg, ws, rear, level=lvl, arches=arches, arch_r=r + .065, arch_x=ax, groups=groups)
    detail(sh)
    ys = [p[1] for s in S for p in s]
    wid = max(p[0] for s in S for p in s)
    z = S[0][0][2]
    box((0, (max(ys) + min(ys)) / 2, z + .02), (wid * 1.5, (max(ys) - min(ys)) * .9, .06), "besi")
    for s in (1, -1):
        for ay in (af, ar):
            box((s * (wid - .30), ay, r + .12), (.10, 2 * r + .1, .55), "karet")
        box((s * (wid + .09), S[ws][4][1] - .08, S[ws][4][2] + .09), (.15, .07, .11), "karet", .025, 2)
    finish(name, new_since(base), [wheel(r, .18, lod=True)], True)
    return wx, af, ar, r, None


def render(name, tw):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 14
    sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 800, 500
    wd = bpy.data.worlds.new("w")
    sc.world = wd
    wd.use_nodes = True
    sky = wd.node_tree.nodes.new("ShaderNodeTexSky")
    sky.sun_elevation, sky.sun_rotation = .7, 2.4
    wd.node_tree.links.new(sky.outputs[0], wd.node_tree.nodes["Background"].inputs[0])
    wd.node_tree.nodes["Background"].inputs[1].default_value = .2
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=30)
    new_obj("g", bm, "lantai_bak")
    wh = bpy.data.objects["roda"]
    for sx in (1, -1):
        for y in tw[1:3]:
            o = link(bpy.data.objects.new("rr", wh.data))
            o.location = (sx * tw[0], y, tw[3])
            o.rotation_euler = (0, 0, 0 if sx > 0 else math.pi)
    wh.hide_render = True
    cam = link(bpy.data.objects.new("c", bpy.data.cameras.new("c")))
    sc.camera = cam
    cam.data.clip_start = .02
    views = {"a": ((3.9, 5.4, 1.8), (0, 0, .95), 44), "b": ((-4.2, -5.3, 2.5), (0, -.2, .9), 44), "c": ((8.5, 0, 1.3), (0, -.1, 1.0), 48), "e": ((3.2, 2.2, 1.9), (.5, .7, 1.45), 60)}
    if tw[4]:
        e = Vector(tw[4])
        views["d"] = (e, e + Vector((-.10, 1.3, -.32)), 17)
    for k, (p, t, f) in (views.items() if "--dekat" not in args else [("e", views["e"])]):
        cam.location = p
        cam.data.lens = f
        cam.rotation_euler = (Vector(t) - Vector(p)).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(RENDER, f"{name}_{k}.png")
        bpy.ops.render.render(write_still=True)


for w in WHICH:
    dims = pickup(w) if w in PICKUP else lalu(w)
    if RENDER:
        render(w, dims)
print("SELESAI")
