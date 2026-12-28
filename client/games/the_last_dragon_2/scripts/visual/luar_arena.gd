extends RefCounted
## Arena pertarungan di wilayah luar: pusat (0,0,0), kamera dari +Z, petarung di x = -1 dan 1. Tanah, rumput, pohon, langit, dan bahannya
## sama dengan dunianya; peta campuran tanah dibuat kecil di sini (40x40 petak). Isi dekat petarung sengaja kosong.

const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")
const Perf = preload("res://scripts/perf.gd")
const SH := "res://games/the_last_dragon_2/scripts/visual/"
const S := 40.0          # sisi arena (petak)
const PX := 4            # piksel per petak
const Penyelaras := preload("res://games/the_last_dragon_2/scripts/visual/arena_selaras.gd")

static var _tek: Dictionary = {}


static func _h(x: float, z: float) -> float:
	var r := Vector2(x, z * 1.05).length()
	return smoothstep(8.5, 19.0, r) * 1.8


## Peta campuran s1/s2/tinggi untuk arena (disimpan per peta).
static func _campuran(map_id: String, L: GDScript) -> Array:
	if _tek.has(map_id):
		return _tek[map_id]
	var n := int(S) * PX
	var a := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var b := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var t := Image.create(n, n, false, Image.FORMAT_RGB8)
	var gn := map_id == Maps.GUNUNG
	var hutan := map_id == Maps.HUTAN
	var fn := FastNoiseLite.new()
	fn.seed = 5
	fn.frequency = 0.05
	for j in n:
		for i in n:
			var x := (i + 0.5) / PX - S * 0.5
			var z := (j + 0.5) / PX - S * 0.5
			var d := fn.get_noise_2d(i, j)
			var jalan := 1.0 - smoothstep(0.9, 1.9, absf(z - 0.1 - 0.5 * sin(x * 0.45)) + d * 0.8)
			var rimba := smoothstep(4.0, 7.0, Vector2(x * 0.75, minf(z, 0.0)).length() + d * 2.0)
			if gn:
				rimba = smoothstep(4.5, 7.0, Vector2(x, minf(z, 0.0)).length() + d * 2.0)
			elif not hutan:
				rimba *= 0.55
			var bara := clampf(1.0 - absf(z + 6.0) / 2.6, 0.0, 1.0) if gn else 0.0
			a.set_pixel(i, j, Color(jalan * 0.95, rimba * (1.0 - bara), (0.5 + d * 0.5) * 0.6 if gn else 0.0, bara))
			var teduh := 1.0 - (0.32 if hutan else 0.18) * smoothstep(3.0, 7.0, Vector2(x, z).length())
			b.set_pixel(i, j, Color(teduh, 0.0, 0.0, clampf(d * 0.8, 0.0, 0.5) if hutan else 0.0))
			var tg := int((_h(x, z) + 2.0) / 16.0 * 65535.0)
			t.set_pixel(i, j, Color8(tg / 256, tg % 256, 0))
	_tek[map_id] = [ImageTexture.create_from_image(a), ImageTexture.create_from_image(b), ImageTexture.create_from_image(t)]
	return _tek[map_id]


static func _tanah(root: Node3D, map_id: String, L: GDScript, tk: Array) -> void:
	var n := 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in n + 1:
		for i in n + 1:
			var x := i * S / n - S * 0.5
			var z := j * S / n - S * 0.5
			var y := _h(x, z)
			if map_id == Maps.GUNUNG and absf(z + 6.0) < 1.6:
				y -= 0.5
			st.add_vertex(Vector3(x, y, z))
	for j in n:
		for i in n:
			var k := j * (n + 1) + i
			for o: int in [k, k + 1, k + n + 2, k, k + n + 2, k + n + 1]:
				st.add_index(o)
	st.generate_normals()
	var m := (L.Tanah.bahan(map_id) as ShaderMaterial).duplicate() as ShaderMaterial
	for p: Array in [["s1", tk[0]], ["s2", tk[1]], ["ukuran", Vector2(S, S)], ["pinggir", S * 0.5]]:
		m.set_shader_parameter(p[0], p[1])
	var mi := MeshInstance3D.new()
	mi.name = "Tanah"
	mi.mesh = st.commit()
	mi.material_override = m
	root.add_child(mi)


static func _padang(root: Node3D, map_id: String, L: GDScript, tk: Array) -> void:
	L.Tanah.padang(root, map_id)
	for nm: String in ["Padang", "Pakis", "Rumpun"]:
		var mi := root.get_node_or_null(nm) as MultiMeshInstance3D
		if mi == null:
			continue
		var m := (mi.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		for p: Array in [["s1", tk[0]], ["s2", tk[1]], ["tinggi_t", tk[2]], ["ukuran", Vector2(S, S)], ["pinggir", S * 0.5]]:
			m.set_shader_parameter(p[0], p[1])
		mi.material_override = m


static func bangun(map_id: String) -> Node3D:
	var L: GDScript = load(SH + "luar.gd")
	var root := Node3D.new()
	root.name = "Arena"
	root.set_script(Penyelaras)
	root.set_meta("luar", map_id)
	root.set_meta("arena", true)
	var tk := _campuran(map_id, L)
	_tanah(root, map_id, L, tk)
	var gn := map_id == Maps.GUNUNG
	var hutan := map_id == Maps.HUTAN
	var desa := map_id == Maps.DEFAULT_MAP
	if not gn:
		_padang(root, map_id, L, tk)
	var kel := {}
	var taruh := func(id: String, p: Vector3, s: float) -> void:
		p.y = _h(p.x, p.z) - 0.03
		if not kel.has(id):
			kel[id] = []
		kel[id].append(L._xf(p, Vector3.ONE * s, L._j(int(p.x * 31.0), int(p.z * 17.0), 7) * TAU))
	var j := func(i: int, s: int) -> float: return L._j(i, 7, 900 + s)
	if gn:
		for i in 26:
			var a := lerpf(-0.10, 1.10, (i + j.call(i, 0)) / 26.0) * PI
			var r := lerpf(6.2, 13.0, j.call(i, 1))
			var p := Vector3(cos(a) * r, 0, -sin(a) * r)
			if absf(p.z + 6.0) < 2.2:
				p.z = -9.2 - 2.0 * j.call(i, 2)
			taruh.call(["basal_a", "basal_b", "basal_c", "basal_d"][i % 4], p, lerpf(1.1, 2.7, j.call(i, 3)) * (0.7 + r * 0.05))
		for i in 7:
			taruh.call("puing_basal", Vector3(lerpf(-5.0, 5.0, j.call(i, 4)), 0, lerpf(-4.0, -2.2, j.call(i, 5))), 1.0)
		taruh.call("tumpukan_tengkorak", Vector3(-2.7, 0, -1.9), 0.9)
		var lv := PlaneMesh.new()
		lv.size = Vector2(S, 3.4)
		lv.subdivide_width = 1
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector3 in [Vector3(-18, -0.12, -7.9), Vector3(18, -0.12, -7.9), Vector3(18, -0.12, -4.1), Vector3(-18, -0.12, -7.9), Vector3(18, -0.12, -4.1), Vector3(-18, -0.12, -4.1)]:
			st.set_color(Color(0.7, 0, 0))
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		var ml := MeshInstance3D.new()
		ml.name = "Lava"
		ml.mesh = st.commit()
		ml.material_override = L.Tanah.bahan_lava()
		root.add_child(ml)
		var pj := OmniLight3D.new()
		pj.light_color = Color("ff7a36")
		pj.light_energy = 1.6
		pj.omni_range = 7.0
		pj.position = Vector3(0, 0.7, -5.2)
		root.add_child(pj)
		var ga: MeshInstance3D = L._pasang(root, "gunung_api", L._xf(Vector3(-7, -1.0, -46.0), Vector3.ONE * 0.9, 2.1))
		ga.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		var besar: Array = ["ek_tua", "rimbun", "ek_tua_b", "cemara"] if hutan else (["ek_sedang", "rimbun", "birch"] if desa else ["ek_tua", "cemara", "ek_sedang", "birch_b"])
		var n := 26 if hutan else (11 if desa else 17)
		for i in n:
			var a := lerpf(-0.05, 1.05, (i + j.call(i, 0)) / n) * PI
			var r := lerpf(5.4 if hutan else 6.4, 15.0, pow(j.call(i, 1), 0.8))
			taruh.call(besar[i % besar.size()], Vector3(cos(a) * r, 0, -sin(a) * r * 0.95), lerpf(0.75, 1.1, j.call(i, 2)))
		for i in 22 if hutan else 14:
			var a := lerpf(-0.02, 1.02, (i + j.call(i, 3)) / (22.0 if hutan else 14.0)) * PI
			var r := lerpf(5.0, 11.0, j.call(i, 4))
			taruh.call(["semak", "semak_b", "ek_muda"][i % 3], Vector3(cos(a) * r, 0, -sin(a) * r), lerpf(0.9, 1.4, j.call(i, 5)))
		for i in 5:
			taruh.call(["batu_lumut_0", "bongkah", "batu_abu_0"][i % 3], Vector3(lerpf(-6.0, 6.0, (i + j.call(i, 6)) / 5.0), 0, lerpf(-5.0, -3.0, j.call(i, 7))), lerpf(0.55, 1.1, j.call(i, 8)))
		if hutan:
			taruh.call("batang_tumbang", Vector3(3.0, 0, -3.5), 1.25)
			taruh.call("akar", Vector3(-3.6, 0, -3.8), 1.0)
			for sx: float in [-2.6, 2.6]:
				L._pasang(root, "obor", L._xf(Vector3(sx, 0, -1.9), Vector3.ONE * 1.25))
				L.nyala(root, Vector3(sx, 1.38, -1.9), 0.30, 0.46)
			L._kunang(root)
		elif desa:
			L._pasang(root, "rumah_a", L._xf(Vector3(-5.6, 0, -9.0), Vector3.ONE, 0.45))
			L._pasang(root, "rumah_pemain", L._xf(Vector3(4.6, 0, -10.0), Vector3.ONE, -0.3))
			for i in 9:
				L._pasang(root, "pagar_tiang", L._xf(Vector3(-4 + i, 0, -4.2)))
				L._pasang(root, "pagar_x", L._xf(Vector3(-3.5 + i, 0, -4.2)))
		else:
			for i in 6:
				L._pasang(root, ["reruntuhan_a", "reruntuhan_c", "reruntuhan_b"][i % 3], L._xf(Vector3(1.6 + i, 0, -5.4), Vector3.ONE, 0.0 if i % 2 else PI))
			L._pasang(root, "tenda_hijau", L._xf(Vector3(-4.6, 0, -6.2), Vector3.ONE, 0.6))
			L._pasang(root, "panji", L._xf(Vector3(-2.9, 0, -4.6), Vector3.ONE, -PI * 0.5))
	for id: String in kel:
		var daun: bool = L.JAUH.has(id)
		L._mm(root, L.Flora.mesh(id) if daun else L.benda(id), L.Flora.bahan() if daun else L.Bahan.padat(), kel[id])
	L.Langit.pasang(root, map_id)
	L.fokus(0.0)
	return root
