"""Interior pickup (setir di kanan) + bagian bergerak: setir dan wiper. Digeser/dilebarkan per kendaraan."""
import math

from mathutils import Matrix

from kd_dasar import box, join, lathe, new_since, objs, rrect, set_origin, sweep, tube


def interior(k, baris2=0.0):
    """k: sx, dy, dz, y_sekat. baris2: geser jok baris kedua (kabin ganda), 0 = tidak ada."""
    before = objs()
    sec = [(-.16, -.19), (.05, -.20), (.17, -.18), (.17, .06), (.15, .09), (-.03, .10), (-.17, .055), (-.21, -.04)]
    sweep([(-.77, .98, 1.0), (-.4, 1.0, 1.0), (0, 1.0, 1.0), (.4, 1.0, 1.0), (.77, .98, 1.0)], sec, "interior")
    sweep([(-.76, .812, .965), (0, .826, .965), (.76, .812, .965)], rrect(.022, .10, .008, 2), "interior_terang")
    box((.37, .91, 1.11), (.36, .20, .10), "interior", .03, 3)
    pb = box((.37, .806, 1.112), (.30, .004, .082), "panel")
    uv = pb.data.uv_layers.new(name="UVMap")
    for p in pb.data.polygons:
        for li in p.loop_indices:
            c = pb.data.vertices[pb.data.loops[li].vertex_index].co
            uv.data[li].uv = ((c.x - .22) / .30, (c.z - 1.071) / .082)
    box((0, .815, 1.035), (.22, .03, .075), "karet", .006)
    box((0, .798, 1.045), (.10, .006, .030), "lampu_mundur", .002, 1)
    for x in (-.09, .09):
        lathe([(.016, 0), (.014, .02), (0, .022)], "krom", 10, axis='Z').data.transform(Matrix.Translation((x, .802, 1.02)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    for x in (-.60, -.22, .67):
        box((x, .822, 1.06), (.13, .02, .055), "karet", .008)
        for q in (-1, 0, 1):
            box((x, .810, 1.06 + q * .015), (.115, .008, .003), "plastik")
    ry = k.get("rak_y", .36)
    box((0, 1.06 + ry / 2, 1.075 + ry * .06), (k.get("rak", 1.44), ry, .02), "interior", rot=(.12, 0, 0))
    box((0, .62, .50), (.20, .55, .18), "interior", .04, 3)
    tube([(0, .66, .58), (0, .62, .70), (0, .60, .80)], .009, "krom")
    lathe([(0, .03), (.022, .02), (.026, 0), (.018, -.025), (0, -.03)], "karet", 12, axis='Z', center=(0, .60, .81))
    for dy in ([0] if not baris2 else [0, baris2]):
        for x in (-.37, .37):
            box((x, .40 + dy, .60), (.50, .50, .16), "jok", .055, 3)
            box((x, .145 + dy, .92), (.48, .13, .60), "jok", .055, 3, rot=(.16, 0, 0))
            box((x, .085 + dy, 1.30), (.26, .09, .17), "jok", .035, 3, rot=(.12, 0, 0))
    tube([(.37, .98, .93), (.37, .73, 1.06)], .028, "interior")
    tube([(.24, .77, 1.06), (.37, .77, 1.04), (.50, .77, 1.06)], .006, "karet", 6)
    zr = k.get("z_spion", 1.63)
    box((0, .70, zr), (.22, .02, .06), "karet", .012, 2)
    box((0, .688, zr), (.20, .003, .048), "krom", .001, 1)
    for x in (.27, .37, .47):
        box((x, 1.0, .56), (.05, .02, .09), "karet", .006, 1, rot=(-.4, 0, 0))
    m = Matrix.Translation((0, k["dy"], k["dz"])) @ Matrix.Diagonal((k["sx"], 1, 1, 1))
    for o in new_since(before):
        o.data.transform(m)
    yb, yd = k.get("y_belakang", -.10 + k["dy"]), k["y_sekat"]
    box((0, (yb + yd) / 2, .40 + k["dz"]), (1.5 * k["sx"], yd - yb, .05), "interior", .01)
    box((0, yd, .70 + k["dz"]), (1.50 * k["sx"], .04, .75), "interior", .01)


def setir(k):
    before = objs()
    lathe([(.185 + .014 * math.cos(a), .014 * math.sin(a)) for a in [2 * math.pi * i / 10 for i in range(11)]], "karet", 36, axis='Z')
    for a in (90, 210, 330):
        a = math.radians(a + 180)
        box((.10 * math.cos(a), .10 * math.sin(a), -.012), (.18, .032, .014), "interior", .005, 1, rot=(0, 0, a))
    lathe([(0, .022), (.045, .018), (.060, 0), (.055, -.03), (0, -.035)], "interior", 20, axis='Z')
    lathe([(0, .027), (.022, .024), (.024, .018)], "krom", 14, axis='Z')
    st = join(new_since(before), "setir")
    st.location = (.37 * k["sx"], .69 + k["dy"], 1.07 + k["dz"])
    st.rotation_euler = (math.radians(62), 0, 0)
    return st


def wiper(sh, z0, xs=(-.42, .12), ln=.40):
    """Dua wiper; titik putar di bawah kaca depan. z0 = tinggi pangkal."""
    out = []
    fd = (0, -1, 0)
    for nm, x in zip(("wiper_kiri", "wiper_kanan"), xs):
        before = objs()
        p0, n0 = sh.hit((x, 4, z0), fd)
        p1, _ = sh.hit((x + ln, 4, z0 + .02), fd)
        n0 = n0 if n0.y > 0 else -n0
        tube([p0 + n0 * .012, p0.lerp(p1, .5) + n0 * .026, p1.lerp(p0, .25) + n0 * .018], .006, "karet", 6)
        sweep([sh.hit((x + ln * (.2 + .2 * q), 4, z0 + .007 + .003 * q), fd)[0] + n0 * .010 for q in range(6)], rrect(.008, .014, .002, 1), "karet")
        w = join(new_since(before), nm)
        set_origin(w, p0)
        print("WIPER", nm, [round(c, 4) for c in p0], "normal", [round(c, 4) for c in n0])
        out.append(w)
    return out
