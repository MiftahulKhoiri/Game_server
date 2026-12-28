extends RefCounted
## Pembangun empat wilayah luar The Last Dragon 3.0.0: Desa Awal, Perbatasan, Hutan Binatang, Lereng Gunung Berapi, dan arenanya.
## Petak maps.gd tetap sumber kebenaran; di sini hanya tampilannya. Bagian yang diam (pagar, palisade, reruntuhan, tanah) sudah digabung
## per petak-besar 16x16 oleh tools/tld_aset/luar/panggang.gd -> assets/alam/peta/<peta>.res. Pohon, batu, dan bunga tetap MultiMesh
## karena bisa dihancurkan (breakables.gd).

const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")
const Perf = preload("res://scripts/perf.gd")
const Bahan = preload("res://games/the_last_dragon_2/scripts/visual/bahan.gd")
const RakitBahan = preload("res://games/the_last_dragon_2/scripts/visual/rakit_bahan.gd")
const Flora = preload("res://games/the_last_dragon_2/scripts/visual/flora.gd")
const Tanah = preload("res://games/the_last_dragon_2/scripts/visual/tanah.gd")
const Langit = preload("res://games/the_last_dragon_2/scripts/visual/langit.gd")
const Plang = preload("res://games/the_last_dragon_2/scripts/plang.gd")
const Putar = preload("res://games/the_last_dragon_2/scripts/visual/putar.gd")
const SH := "res://games/the_last_dragon_2/scripts/visual/"
const BGN := "res://games/the_last_dragon_2/assets/bangunan/"
const PETA := "res://games/the_last_dragon_2/assets/alam/peta/"
const FONT := "res://games/the_last_dragon_2/assets/fonts/LilitaOne-Regular.ttf"
const WB_PATH := "res://games/the_last_dragon_2/scripts/world_build.gd"

const SEL := 12.0                             # petak-besar MultiMesh
const JARAK_DEKAT := [8.0, 12.5, 22.0]       # pohon mesh penuh; lebih jauh = papan
const JARAK_BATU := [22.0, 34.0, 50.0]
const JARAK_KECIL := [13.0, 20.0, 28.0]
const JARAK_BANGUNAN := [40.0, 60.0, 90.0]
const LOD := [0.05, 0.12, 0.6]               # ketelitian LOD bangunan & benda diam
const JARAK_STATIK := [30.0, 46.0, 64.0]
## Papan pohon jauh: sel atlas & ukuran papan (jauh.gd).
const JAUH := {"ek_tua": [0, 7.93], "ek_tua_b": [1, 8.28], "ek_sedang": [2, 6.41], "rimbun": [3, 7.61], "birch": [4, 6.48], "birch_b": [5, 5.72],
	"cemara": [6, 8.80], "cemara_b": [7, 7.40], "pinus": [8, 8.20], "ek_muda": [9, 3.44], "cemara_muda": [10, 3.60], "semak": [11, 1.70], "semak_b": [12, 1.76]}

static var _benda: Dictionary = {}
static var _info: Dictionary = {}
static var _jauh_mat: ShaderMaterial
static var _jauh_mesh: ArrayMesh
static var _asap_mat: ShaderMaterial
static var _api_mat: ShaderMaterial


static func ada(map_id: String) -> bool:
	return Tanah.ada(map_id) and ResourceLoader.exists(PETA + map_id + ".res")


static func benda(id: String) -> Mesh:
	if not _benda.has(id):
		var p := BGN + "benda/" + id + ".res"
		_benda[id] = load(p if ResourceLoader.exists(p) else BGN + id + ".res")
	return _benda[id]


static func info(id: String) -> Dictionary:
	if _info.is_empty():
		for f: String in [BGN + "bangunan.json", BGN + "benda.json"]:
			_info.merge(JSON.parse_string(FileAccess.get_file_as_string(f)))
	return _info.get(id, {})


static func _j(x: int, z: int, salt := 0) -> float:
	var h := (x * 73856093) ^ (z * 19349663) ^ (salt * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 0xFFFF) / 65535.0


static func _t(rows: Array[String], x: int, z: int) -> String:
	if z < 0 or z >= rows.size() or x < 0 or x >= rows[z].length():
		return ""
	return rows[z][x]


static func _xf(p: Vector3, s := Vector3.ONE, r := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, r).scaled(s) if s.x == s.z and s.x == s.y else Basis(Vector3.UP, r) * Basis.from_scale(s), p)


# ---------------------------------------------------------------- benda diam (dipanggang)

## Daftar benda diam peta: [id mesh, Transform3D, rona]. Dipakai panggang.gd (dan sebagai cadangan bila panggangan tidak cocok).
static func statik(map_id: String) -> Array:
	var rows := Maps.rows(map_id)
	var out: Array = []
	var gn := map_id == Maps.GUNUNG
	var hutan := map_id == Maps.HUTAN
	for z in rows.size():
		for x in rows[z].length():
			var t: String = rows[z][x]
			var c := Vector3(x + 0.5, 0.0, z + 0.5)
			var j := _j(x, z)
			match t:
				"P":
					var kr := "PN".contains(_t(rows, x - 1, z)) and _t(rows, x - 1, z) != ""
					var kn := "PN".contains(_t(rows, x + 1, z)) and _t(rows, x + 1, z) != ""
					var ut := _t(rows, x, z - 1) == "P"
					var sl := _t(rows, x, z + 1) == "P"
					var datar := kr or kn
					var tegak := ut or sl
					if hutan:
						out.append(["tembok_hutan", _xf(c, Vector3(1, 0.92 + 0.16 * j, 1), PI if _j(x, z, 1) < 0.5 else 0.0), Color.WHITE])
					elif datar and tegak:
						out.append(["palisade_sudut", _xf(c, Vector3.ONE, j * TAU), Color.WHITE])
					else:
						out.append(["palisade_a" if j < 0.5 else "palisade_b", _xf(c, Vector3.ONE, (0.0 if datar else PI * 0.5) + (PI if _j(x, z, 1) < 0.5 else 0.0)), Color.WHITE])
				"F":
					out.append(["pagar_tiang", _xf(c, Vector3(1, 0.94 + 0.12 * j, 1), j * TAU), Color.WHITE])
					if _t(rows, x + 1, z) == "F":
						out.append(["pagar_x", _xf(c + Vector3(0.5, 0, 0)), Color.WHITE])
					if _t(rows, x, z + 1) == "F":
						out.append(["pagar_x", _xf(c + Vector3(0, 0, 0.5), Vector3.ONE, PI * 0.5), Color.WHITE])
				"S":
					var dt := _t(rows, x - 1, z) == "S" or _t(rows, x + 1, z) == "S"
					var id: String = ["reruntuhan_a", "reruntuhan_b", "reruntuhan_c"][int(j * 2.99)]
					out.append([id, _xf(c, Vector3.ONE, (0.0 if dt else PI * 0.5) + (PI if _j(x, z, 2) < 0.5 else 0.0)), Color.WHITE])
				"B":
					var basah := func(a: String) -> bool: return a == "~" or a == "L" or a == "B"
					var sx: bool = basah.call(_t(rows, x, z - 1)) and basah.call(_t(rows, x, z + 1)) and not (basah.call(_t(rows, x - 1, z)) and basah.call(_t(rows, x + 1, z)))
					var rot := PI * 0.5 if sx else 0.0
					var rona := Color(0.72, 0.62, 0.58) if gn else Color.WHITE
					out.append(["jembatan", _xf(c + Vector3(0, 0.015, 0), Vector3.ONE, rot + (PI if j < 0.5 else 0.0)), rona])
					for s: int in [-1, 1]:
						var tt := _t(rows, x, z + s) if sx else _t(rows, x + s, z)
						if tt == "B":
							continue
						out.append(["jembatan_pegangan", _xf(c + (Vector3(0, 0, 0.47 * s) if sx else Vector3(0.47 * s, 0, 0)), Vector3.ONE, rot), rona])
				"=":
					# obor jalur di hutan: di sisi jalan, berjarak ±9 petak
					if hutan and obor_di(rows, x, z) != Vector3.ZERO:
						out.append(["obor", _xf(obor_di(rows, x, z), Vector3.ONE * 1.25, j * TAU), Color.WHITE])
				"X":
					out.append(["tumpukan_tengkorak", _xf(c, Vector3.ONE * (0.8 + 0.35 * j), j * TAU), Color(0.8, 0.74, 0.7)])
				".":
					if hutan and _j(x, z, 96) > 0.965 and _dekat(rows, x, z, "#"):
						out.append(["jamur", _xf(c + Vector3(_j(x, z, 97) - 0.5, 0, _j(x, z, 98) - 0.5) * 0.5, Vector3.ONE * (0.9 + 0.8 * j), j * TAU), Color.WHITE])
				"#":
					if map_id != Maps.DEFAULT_MAP and _j(x, z, 40) > 0.93 and _t(rows, x + 1, z) == "#" and _t(rows, x - 1, z) == "#":
						out.append(["batang_tumbang" if j < 0.6 else "akar", _xf(Vector3(c.x, Tanah.tinggi(map_id, c.x, c.z), c.z), Vector3.ONE * (0.9 + 0.3 * j), (j - 0.5) * 1.2), Color.WHITE])
	return out


## Tempat obor untuk petak jalan (x, z): di petak rumput sebelah luarnya; ZERO bila tidak ada.
static func obor_di(rows: Array[String], x: int, z: int) -> Vector3:
	if posmod(x + z * 3, 9) != 4 or _j(floori(x / 4.0), floori(z / 4.0), 88) < 0.25:
		return Vector3.ZERO
	for d: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		if ".f".contains(_t(rows, x + d.x, z + d.y)) and _t(rows, x + d.x, z + d.y) != "":
			return Vector3(x + 0.5 + d.x * 0.72, 0, z + 0.5 + d.y * 0.72)
	return Vector3.ZERO


static func _obor(root: Node3D, rows: Array[String], glow: Array) -> void:
	var xs: Array = []
	for z in rows.size():
		for x in rows[z].length():
			if rows[z][x] == "=":
				var p := obor_di(rows, x, z)
				if p != Vector3.ZERO:
					xs.append(_xf(p + Vector3(0, 1.38, 0), Vector3(0.30, 0.46, 0.30)))
					glow.append(_xf(p + Vector3(0, 0.05, 0), Vector3.ONE * 4.6))
					_wb()._lampu_cahaya(root, p + Vector3(0, 1.7, 0), 6.0, 1.9)
	if xs.is_empty():
		return
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE
	qm.center_offset = Vector3(0, 0.5, 0)
	_mm(root, qm, bahan_api(), xs, 0.0, false, [], 0.0, "ApiObor")


## Kunang-kunang malam (satu MultiMesh yang mengikuti kamera, dimatikan siang).
static func _kunang(root: Node3D) -> void:
	var m := ShaderMaterial.new()
	m.shader = load(SH + "kunang.gdshader")
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE
	var xs: Array = []
	for i in [50, 90, 150][Perf.q()]:
		xs.append(_xf(Vector3(_j(i, 1, 3) * 18.0, 0.35 + 1.7 * _j(i, 2, 3), _j(i, 3, 3) * 18.0), Vector3.ONE * (0.06 + 0.05 * _j(i, 4, 3))))
	var mm := _mm(root, qm, m, xs, 0.0, false, [], 0.0, "Kunang")
	mm.custom_aabb = AABB(Vector3(-1000, -10, -1000), Vector3(3000, 60, 3000))
	root.get_node("Kunang").visible = false


static func _dekat(rows: Array[String], x: int, z: int, jenis: String) -> bool:
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var t := _t(rows, x + dx, z + dz)
			if t != "" and jenis.contains(t):
				return true
	return false


## Gabungkan daftar benda menjadi mesh per petak-besar. -> {Vector2i: ArrayMesh}
static func gabung(daftar: Array, sel := 16.0) -> Dictionary:
	var per := {}
	for d: Array in daftar:
		var o: Vector3 = (d[1] as Transform3D).origin
		var k := Vector2i(floori(o.x / sel), floori(o.z / sel))
		if not per.has(k):
			per[k] = RakitBahan.new()
		(per[k] as RakitBahan).mesh(benda(d[0]), d[1], d[2])
	for k: Vector2i in per:
		per[k] = (per[k] as RakitBahan).jadi()
	return per


static func sidik(map_id: String) -> int:
	return hash("\n".join(Maps.rows(map_id)))


# ---------------------------------------------------------------- MultiMesh

static func _mm(root: Node3D, mesh: Mesh, mat: Material, xs: Array, akhir := 0.0, bayangan := true, custom: Array = [], awal := 0.0, nama := "") -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = not custom.is_empty()
	mm.mesh = mesh
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
		if mm.use_custom_data:
			mm.set_instance_custom_data(i, custom[i])
	var mi := MultiMeshInstance3D.new()
	if nama != "":
		mi.name = nama
	mi.multimesh = mm
	mi.lod_bias = LOD[Perf.q()]
	mi.material_override = mat
	if not bayangan:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if akhir > 0.0:
		mi.visibility_range_end = akhir
	if awal > 0.0:
		mi.visibility_range_begin = awal
	root.add_child(mi)
	return mm


static func _kunci(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / SEL), floori(p.z / SEL))


static func bahan_jauh() -> ShaderMaterial:
	if _jauh_mat == null:
		_jauh_mat = ShaderMaterial.new()
		_jauh_mat.shader = load(SH + "pohon_jauh.gdshader")
		_jauh_mat.set_shader_parameter("gambar", load("res://games/the_last_dragon_2/assets/alam/pohon_jauh.webp"))
	return _jauh_mat


## Papan 1x1 berpangkal di 0; kotak batasnya dilebarkan supaya tidak terpotong saat menghadap kamera.
static func mesh_jauh() -> ArrayMesh:
	if _jauh_mesh == null:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 1, 0), Vector3(-0.5, 1, 0)])
		a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
		a[Mesh.ARRAY_COLOR] = PackedColorArray([Color(0, 0, 0), Color(1, 0, 0), Color(1, 0, 0), Color(0, 0, 0)])
		a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
		_jauh_mesh = ArrayMesh.new()
		_jauh_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_jauh_mesh.custom_aabb = AABB(Vector3(-4, 0, -4), Vector3(8, 9, 8))
	return _jauh_mesh


## Batasi jumlah jenis per petak-besar (tiap jenis = satu panggilan gambar): yang sedikit digabung ke jenis terbanyak.
static func _ringkas(kel: Dictionary, saring: Callable, maks: int) -> void:
	var ids: Array = kel.keys().filter(saring)
	if ids.size() <= maks:
		return
	ids.sort_custom(func(a: String, b: String) -> bool: return kel[a].size() > kel[b].size())
	for i in range(maks, ids.size()):
		(kel[ids[i % maks]] as Array).append_array(kel[ids[i]])
		kel.erase(ids[i])


# ---------------------------------------------------------------- pohon

## Petak '#' (dan pinggiran peta) -> pohon besar, pohon muda, semak. Tiap petak '#' di dalam peta tercatat sebagai benda "pohon".
static func _pohon(root: Node3D, map_id: String, rows: Array[String], reg: Array) -> int:
	var w: int = rows[0].length()
	var h := rows.size()
	var q := Perf.q()
	var dekat_d: float = JARAK_DEKAT[q]
	var fn := FastNoiseLite.new()
	fn.seed = 77
	fn.frequency = 0.035
	var desa := map_id == Maps.DEFAULT_MAP
	var pg := 11
	var kel := {}     # petak-besar -> {jenis: [[xf, petak|null], ...]}
	var n := 0
	for z in range(-pg, h + pg):
		for x in range(-pg, w + pg):
			var luar := x < 0 or z < 0 or x >= w or z >= h
			if luar:
				if absi(x - 22) <= 3 or (map_id == Maps.HUTAN and absi(x - 146) <= 3):
					continue  # lorong jalan di luar gerbang
			elif rows[z][x] != "#":
				continue
			var p := _j(x, z, 200)
			var besar := true
			var sepi := 0
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var tt := _t(rows, x + dx, z + dz)
					if tt == "#" or tt == "":
						if _j(x + dx, z + dz, 200) > p:
							besar = false
					else:
						sepi += 1
			var dalam_desa := desa and x < 44
			if luar and not besar and p < 0.75:
				continue
			if sepi == 0 and not besar and not luar and _j(x, z, 201) < 0.35 and map_id != Maps.DEFAULT_MAP:
				pass  # di tengah rimba: tetap ada (bisa ditebang) tetapi kecil
			var pusat := Vector2(floorf(x / SEL) * SEL, floorf(z / SEL) * SEL)
			var zn := fn.get_noise_2d(x, z)
			var r := _j(x, z, 202)
			var id: String
			var s: float
			if besar:
				if zn > 0.16 and not dalam_desa:
					id = "cemara" if r < 0.45 else ("cemara_b" if r < 0.8 else "pinus")
					s = 0.62 + 0.34 * _j(x, z, 203)
				elif zn < (-0.24 if not dalam_desa else -0.42):
					id = "birch" if r < 0.55 else "birch_b"
					s = 0.72 + 0.28 * _j(x, z, 203)
				elif dalam_desa:
					id = "ek_sedang" if r < 0.5 else "rimbun"
					s = 0.60 + 0.16 * _j(x, z, 203)
				else:
					id = "ek_tua" if r < 0.3 else ("ek_tua_b" if r < 0.5 else ("ek_sedang" if r < 0.75 else "rimbun"))
					s = 0.66 + 0.30 * _j(x, z, 203)
				if map_id == Maps.HUTAN:
					s *= 1.18
			else:
				if zn > 0.16 and r < 0.5:
					id = "cemara_muda"
					s = 0.65 + 0.55 * _j(x, z, 203)
				elif r < 0.30:
					id = "ek_muda"
					s = 0.75 + 0.45 * _j(x, z, 203)
				else:
					id = "semak" if r < 0.68 else "semak_b"
					s = 0.85 + 0.5 * _j(x, z, 203)
			var o := Vector3(x + 0.5, 0, z + 0.5)
			var gs := 0.18 if not luar else 0.8
			o += Vector3(_j(x, z, 204) - 0.5, 0, _j(x, z, 205) - 0.5) * 2.0 * gs
			o.y = Tanah.tinggi(map_id, o.x, o.z) - 0.02
			var xf := Transform3D(Basis(Vector3.UP, _j(x, z, 206) * TAU).scaled(Vector3(s, s * (0.92 + 0.16 * r), s)), o)
			var k := Vector2i(floori(x / SEL), floori(z / SEL))
			if not kel.has(k):
				kel[k] = {}
			if not kel[k].has(id):
				kel[k][id] = []
			kel[k][id].append([xf, not luar])
			n += 1
	for k: Vector2i in kel:
		_ringkas(kel[k], func(id: String) -> bool: return not (id.begins_with("semak") or id.ends_with("muda")), 2)
		_ringkas(kel[k], func(id: String) -> bool: return id.begins_with("semak") or id.ends_with("muda"), 2)
		var jx: Array = []
		var jc: Array = []
		var tunda: Array = []
		for id: String in kel[k]:
			var xs: Array = []
			for e: Array in kel[k][id]:
				xs.append(e[0])
			var kecil := id.begins_with("semak")
			var mm := _mm(root, Flora.mesh(id), Flora.bahan(), xs, dekat_d + SEL * 0.55, false)
			var mb: MultiMesh = null
			if not kecil and q > 0:   # bayangan dari mesh ringkas (seperlima segitiga)
				mb = _mm(root, Flora.mesh(id + "_bayang"), Flora.bahan(), xs, dekat_d + SEL * 0.55)
				(root.get_child(-1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			for i in xs.size():
				var u: Array = JAUH[id]
				jx.append(xs[i])
				jc.append(Color(float(int(u[0]) % 4), float(int(u[0]) / 4), u[1], u[1]))
				if kel[k][id][i][1]:
					tunda.append({"kind": "pohon", "model": id, "mm": mm, "idx": i, "xf": xs[i], "sisa_mat": Bahan.padat(),
						"sisa": benda("tunggul_mini" if kecil or id.ends_with("muda") else "tunggul_kecil"), "j": jx.size() - 1, "b": mb})
		var mj := _mm(root, mesh_jauh(), bahan_jauh(), jx, 0.0, false, jc, dekat_d + SEL * 0.55)
		for e: Dictionary in tunda:
			e.lod = [[mj, int(e.j)]]
			if e.b != null:
				e.lod.append([e.b, int(e.idx)])
			e.erase("j")
			e.erase("b")
			reg.append(e)
	return n


# ---------------------------------------------------------------- batu

static func _batu(root: Node3D, map_id: String, rows: Array[String], reg: Array) -> void:
	var gn := map_id == Maps.GUNUNG
	var jenis: Array = ["basal_a", "basal_b", "basal_c", "basal_d"] if gn else ["bongkah", "batu_lumut_0", "batu_lumut_2", "batu_abu_0"]
	var kel := {}
	for z in rows.size():
		for x in rows[z].length():
			if rows[z][x] != "R":
				continue
			var j := _j(x, z, 9)
			var tepi := false
			var tepi2 := false
			if gn:
				for dz in range(-2, 3):
					for dx in range(-2, 3):
						var tt := _t(rows, x + dx, z + dz)
						if tt != "" and tt != "R" and tt != "L":
							tepi2 = true
							if absi(dx) <= 1 and absi(dz) <= 1:
								tepi = true
				if not tepi and not (tepi2 and _j(x, z, 14) < 0.35):
					continue
			var id: String = jenis[(int(_j(floori(x / 5.0), floori(z / 5.0), 12) * 3.99) + int(j * 1.99)) % jenis.size()]
			var s := 0.92 + 0.35 * _j(x, z, 13)
			var tg := 1.0 + 0.45 * _j(x, z, 15)
			if gn:
				s = 0.80 + 0.25 * _j(x, z, 13) if tepi else 1.25 + 0.6 * _j(x, z, 13)
				tg = 1.25 + 0.8 * _j(x, z, 15)
			var o := Vector3(x + 0.5, 0, z + 0.5) + Vector3(_j(x, z, 16) - 0.5, 0, _j(x, z, 17) - 0.5) * 0.16
			o.y = Tanah.tinggi(map_id, o.x, o.z) * 0.8
			var xf := Transform3D(Basis(Vector3.UP, _j(x, z, 18) * TAU).scaled(Vector3(s, s * tg, s)), o)
			var k := Vector2i(floori(o.x / 14.0), floori(o.z / 14.0))
			if not kel.has(k):
				kel[k] = {}
			if not kel[k].has(id):
				kel[k][id] = []
			kel[k][id].append(xf)
	for k: Vector2i in kel:
		_ringkas(kel[k], func(_id: String) -> bool: return true, 2)
		for id: String in kel[k]:
			var xs: Array = kel[k][id]
			var dkt: float = JARAK_DEKAT[Perf.q()] + 4.0
			var mm := _mm(root, benda(id), Bahan.padat(), xs, dkt)
			var mr := _mm(root, benda(id + "_ringan"), Bahan.padat(), xs, JARAK_BATU[Perf.q()] + SEL * 0.5, false, [], dkt)
			for i in xs.size():
				reg.append({"kind": "batu", "model": id, "mm": mm, "idx": i, "xf": xs[i], "lod": [[mr, i]], "sisa": benda("puing_basal" if gn else "puing_batu"), "sisa_mat": Bahan.padat()})


# ---------------------------------------------------------------- bunga, rumput tinggi, ilalang, gandum

static func _kecil(root: Node3D, map_id: String, rows: Array[String], reg: Array) -> Dictionary:
	var kel := {}     # petak-besar -> {jenis: [xf]}
	var hitung := {"pasir": 0, "ilalang": 0, "semak": 0, "jamur": 0}
	var taruh := func(id: String, xf: Transform3D) -> void:
		var k := _kunci(xf.origin)
		if not kel.has(k):
			kel[k] = {}
		if not kel[k].has(id):
			kel[k][id] = []
		kel[k][id].append(xf)
	for z in rows.size():
		for x in rows[z].length():
			var t: String = rows[z][x]
			var c := Vector3(x + 0.5, 0, z + 0.5)
			match t:
				"f":
					var bg: String = ["bunga_kuning", "bunga_ungu", "semanggi"][int(_j(floori(x / 3.0), floori(z / 3.0), 41) * 2.99)]
					for i in 3:
						var o := Vector3(_j(x, z, 42 + i) - 0.5, 0, _j(x, z, 52 + i) - 0.5) * 0.8
						taruh.call(bg if i < 2 else "rumput_tinggi", _xf(c + o, Vector3.ONE * (0.9 + 0.5 * _j(x, z, 55 + i)), _j(x, z, 58 + i) * TAU))
				".":
					if _dekat(rows, x, z, "~"):
						hitung.pasir += 1
						if _j(x, z, 91) < 0.5:
							taruh.call("ilalang", _xf(c + Vector3(_j(x, z, 92) - 0.5, 0, _j(x, z, 93) - 0.5) * 0.6, Vector3.ONE * (0.7 + 0.5 * _j(x, z, 94)), _j(x, z, 95) * TAU))
							hitung.ilalang += 1
					elif _j(x, z, 70) < 0.30:
						taruh.call("rumput_tinggi", _xf(c + Vector3(_j(x, z, 72) - 0.5, 0, _j(x, z, 73) - 0.5) * 0.7, Vector3.ONE * (0.75 + 0.45 * _j(x, z, 74)), _j(x, z, 75) * TAU))
					elif _dekat(rows, x, z, "#") and _j(x, z, 96) < 0.30:
						var kd := "pakis" if map_id == Maps.HUTAN or _j(x, z, 97) < 0.5 else "jelatang"
						taruh.call(kd, _xf(c + Vector3(_j(x, z, 98) - 0.5, 0, _j(x, z, 99) - 0.5) * 0.6, Vector3.ONE * (0.8 + 0.5 * _j(x, z, 100)), _j(x, z, 101) * TAU))
						hitung.semak += 1
					if map_id == Maps.HUTAN and _j(x, z, 96) > 0.965 and _dekat(rows, x, z, "#"):
						hitung.jamur += 1
				"T":
					if map_id != Maps.DEFAULT_MAP:   # ladang liar; di desa tanamannya tumbuh menurut hari (world_life.gd)
						for i in 2:
							taruh.call("gandum" if _j(x, z, 59) < 0.6 else "gandum_hijau", _xf(c + Vector3((_j(x, z, 60 + i) - 0.5) * 0.7, 0, -0.25 + i * 0.5), Vector3.ONE * (0.75 + 0.3 * _j(x, z, 63 + i)), _j(x, z, 66 + i) * TAU))
	var jr: float = JARAK_KECIL[Perf.q()]
	var bh := Flora.bahan(jr)
	for k: Vector2i in kel:
		_ringkas(kel[k], func(id: String) -> bool: return not id.begins_with("gandum") and id != "ilalang", 3)
		for id: String in kel[k]:
			var xs: Array = kel[k][id]
			var mm := _mm(root, Flora.mesh(id), bh, xs, jr + SEL * 0.75, false)
			if not id.begins_with("gandum"):
				for i in xs.size():
					reg.append({"kind": "rumput", "model": id, "mm": mm, "idx": i, "xf": xs[i]})
	return hitung


# ---------------------------------------------------------------- lampu, tulisan, asap, api

static func _wb() -> GDScript:
	return load(WB_PATH)


static func tulisan(root: Node3D, teks: String, xf: Transform3D, ukuran := 34, px := 0.0034, jauh := 17.0) -> Label3D:
	var l := Label3D.new()
	l.text = teks
	l.font = load(FONT)
	l.font_size = ukuran
	l.pixel_size = px
	l.outline_size = 5
	l.modulate = Color(0.93, 0.82, 0.58)
	l.outline_modulate = Color(0.10, 0.055, 0.02)
	l.line_spacing = -4.0
	l.transform = xf
	l.visibility_range_end = jauh
	root.add_child(l)
	return l


static func _pasang(root: Node3D, id: String, xf: Transform3D, nama := "", jauh := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if nama != "":
		mi.name = nama
	mi.mesh = benda(id)
	mi.material_override = Bahan.padat()
	mi.transform = xf
	mi.set_meta("no_merge", true)
	mi.lod_bias = LOD[Perf.q()]
	if jauh > 0.0:
		mi.visibility_range_end = jauh
	root.add_child(mi)
	return mi


static func bahan_asap() -> ShaderMaterial:
	if _asap_mat == null:
		_asap_mat = ShaderMaterial.new()
		_asap_mat.shader = load(SH + "asap.gdshader")
		_asap_mat.set_shader_parameter("derau", Tanah.derau())
	return _asap_mat


static func bahan_api() -> ShaderMaterial:
	if _api_mat == null:
		_api_mat = ShaderMaterial.new()
		_api_mat.shader = load(SH + "api.gdshader")
		_api_mat.set_shader_parameter("derau", Tanah.derau())
	return _api_mat


## Pita bertingkat (asap): 6 ruas supaya bisa melengkung tertiup angin.
static func _pita_asap() -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	for i in 7:
		for s in 2:
			v.append(Vector3(s - 0.5, i / 6.0, 0))
			c.append(Color(s, 0, 0))
		if i < 6:
			idx.append_array([i * 2, i * 2 + 3, i * 2 + 1, i * 2, i * 2 + 2, i * 2 + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.custom_aabb = AABB(Vector3(-2, 0, -2), Vector3(4, 1.2, 4))
	return m


static func nyala(root: Node3D, p: Vector3, lebar: float, tinggi: float, nama := "") -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE
	qm.center_offset = Vector3(0, 0.5, 0)
	var mi := MeshInstance3D.new()
	if nama != "":
		mi.name = nama
	mi.mesh = qm
	mi.material_override = bahan_api()
	mi.transform = Transform3D(Basis.from_scale(Vector3(lebar, tinggi, lebar)), p)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 1.1, 2))
	root.add_child(mi)
	return mi


# ---------------------------------------------------------------- bangunan

static func _bangunan(root: Node3D, map_id: String, rows: Array[String], asap: Array, glow: Array) -> void:
	var WB := _wb()
	var ubin: Array = []
	for z in rows.size():
		for x in rows[z].length():
			if rows[z][x] == "H" or rows[z][x] == "D":
				ubin.append(Vector2i(x, z))
	var daftar: Array = []
	var n := 0
	for r: Dictionary in WB._kelompok(ubin):
		var jn: String = WB._jenis_bangunan(map_id, r.x0, r.z0)
		daftar.append(jn)
		var id := jn
		if jn == "rumah_a" or jn == "rumah_b":
			id = ["rumah_a", "rumah_b", "rumah_c"][n % 3]
			n += 1
		var cx := (float(r.x0) + float(r.x1) + 1.0) / 2.0
		var cz := (float(r.z0) + float(r.z1) + 1.0) / 2.0
		var pintu := Vector2i(int(cx), int(r.z1))
		for x in range(r.x0, r.x1 + 1):
			if rows[r.z1][x] == "D":
				pintu = Vector2i(x, r.z1)
		var dasar := Vector3(pintu.x + 0.5, 0, cz)
		var mi := _pasang(root, id, Transform3D(Basis(), dasar), "Bangunan_" + id, JARAK_BANGUNAN[Perf.q()])
		mi.set_meta("jenis", jn)
		var inf := info(id)
		for a: Array in inf.get("asap", []):
			asap.append(dasar + Vector3(a[0], a[1], a[2]))
		var depan := float(r.z1) + 1.0
		var besar := jn == "kepala_suku"
		WB._lampu_cahaya(root, Vector3(dasar.x, 1.35, depan + (0.9 if besar else 0.55)), 7.0 if besar else 4.6, 1.9 if besar else 1.35)
		glow.append(_xf(Vector3(dasar.x, 0.05, depan + 1.0), Vector3.ONE * (5.0 if besar else 3.8)))
		if inf.has("baling"):
			var b: Array = inf.baling
			var bl := MeshInstance3D.new()
			bl.set_script(Putar)
			bl.name = "Baling"
			bl.mesh = benda("baling")
			bl.material_override = Bahan.padat()
			bl.position = dasar + Vector3(b[0], b[1], b[2])
			bl.visibility_range_end = JARAK_BANGUNAN[Perf.q()]
			root.add_child(bl)
		if inf.has("bara"):
			var br: Array = inf.bara
			nyala(root, dasar + Vector3(br[0], br[1] - 0.12, br[2] - 0.12), 0.42, 0.42)
		var teks := "GRIYA\nKEPALA DESA" if besar else str((Plang.PLANG.get(jn, {}) as Dictionary).get("teks", ""))
		if teks != "":   # papan nama di kanan jalan menuju pintu
			var p := Vector3(dasar.x + (2.2 if besar else 1.5), 0, depan + (1.3 if besar else 0.85))
			_pasang(root, "papan_nama", _xf(p, Vector3.ONE * 0.92, 0.0), "", 40.0)
			var lb := tulisan(root, teks, Transform3D(Basis(Vector3.UP, 0.0), p + Vector3(0, 0.94, 0) + Basis(Vector3.UP, 0.0) * Vector3(0, 0, 0.034)))
			lb.set_meta("plang", jn)
	root.set_meta("bangunan", daftar)


static func _kecil_kecil(root: Node3D, map_id: String, rows: Array[String], asap: Array, glow: Array) -> void:
	var WB := _wb()
	var u := {"J": [], "C": [], "A": [], "U": [], "Q": [], "Y": [], "N": [], "W": [], "K": [], "Z": []}
	for z in rows.size():
		for x in rows[z].length():
			if u.has(rows[z][x]):
				u[rows[z][x]].append(Vector2i(x, z))
	var idx := 0
	for ch: String in ["J", "C", "A"]:
		for r: Dictionary in WB._kelompok(u[ch]):
			var ar: Vector2i = WB.arah_kecil(ch, r)
			var c := Vector3((float(r.x0) + float(r.x1) + 1.0) / 2.0, 0, (float(r.z0) + float(r.z1) + 1.0) / 2.0)
			var dp := Vector3(ar.x, 0, ar.y)
			var id: String = {"J": "pos_jaga", "C": "kandang_ayam"}.get(ch, ["tenda_merah", "tenda_hijau", "tenda_kuning"][idx % 3])
			_pasang(root, id, _xf(c, Vector3.ONE, atan2(dp.x, dp.z)), "BangkuPos" if ch == "J" else "", JARAK_BANGUNAN[Perf.q()])
			match ch:
				"J":
					tulisan(root, "POS JAGA", Transform3D(Basis(Vector3.UP, atan2(dp.x, dp.z)), c + Vector3(0, 1.84, 0) + dp * 0.99), 32)
					WB._lampu_cahaya(root, c + Vector3(0, 1.75, 0) + dp * 0.7, 5.0, 1.4)
					glow.append(_xf(c + Vector3(0, 0.05, 0) + dp * 1.7, Vector3.ONE * 3.4))
				"C":
					var pk: Vector2i = WB.pintu_kecil(r)
					WB._lampu_cahaya(root, Vector3(pk.x + 0.5, 1.0, float(r.z1) + 1.3), 3.2, 0.8)
				"A":
					idx += 1
	for t: Vector2i in u.U:
		var c := Vector3(t.x + 0.5, 0, t.y + 0.5)
		_pasang(root, "api_unggun", _xf(c))
		nyala(root, c + Vector3(0, 0.02, 0), 0.62, 0.86, "ApiUnggun")
		asap.append(c + Vector3(0, 0.75, 0))
		WB._lampu_cahaya(root, c + Vector3(0, 0.8, 0), 7.0, 1.15)
		glow.append(_xf(c + Vector3(0, 0.05, 0), Vector3.ONE * 5.0))
	for t: Vector2i in u.Q:
		_pasang(root, "dummy", _xf(Vector3(t.x + 0.5, 0, t.y + 0.5), Vector3.ONE, 0.3), "", 40.0)
	for t: Vector2i in u.Y:
		var c := Vector3(t.x + 0.5, 0, t.y + 0.5)
		_pasang(root, "panji", _xf(c), "", JARAK_BANGUNAN[Perf.q()])
		tulisan(root, "KEM\nHUTAN" if Maps.KEM_ZONES.has(map_id) else "BASECAMP\nPAHLAWAN", Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(0.105, 1.42, 0)), 38)
	for t: Vector2i in u.W:
		var c := Vector3(t.x + 0.5, 0, t.y + 0.5)
		_pasang(root, "menara_lampu", _xf(c))
		var bola := SphereMesh.new()
		bola.radius = 0.13
		bola.height = 0.26
		bola.radial_segments = 8
		bola.rings = 4
		var lp := MeshInstance3D.new()
		lp.name = "LampuMenara"
		lp.mesh = bola
		lp.material_override = WB._lampu_mat(root)
		lp.position = c + Vector3(0, 3.62, 0)
		root.add_child(lp)
		WB._lampu_cahaya(root, c + Vector3(0, 3.4, 0.4), 11.0, 2.6)
		glow.append(_xf(c + Vector3(0, 0.16, 0), Vector3.ONE * 9.0))
	for t: Vector2i in u.K:
		_pasang(root, "singgasana_goblin", _xf(Vector3(t.x + 0.5, 0, t.y + 0.5), Vector3.ONE * 1.25, 0.0))
	for t: Vector2i in u.Z:
		_pasang(root, "takhta_basal", _xf(Vector3(t.x + 0.5, 0, t.y + 0.5), Vector3.ONE * 1.35, 0.0))
	_gapura(root, map_id, u.N, glow)


static func _gapura(root: Node3D, map_id: String, ubin: Array, glow: Array) -> void:
	if ubin.is_empty():
		return
	var WB := _wb()
	var x0 := 999
	var x1 := -1
	var z: int = ubin[0].y
	for t: Vector2i in ubin:
		x0 = mini(x0, t.x)
		x1 = maxi(x1, t.x)
	var hutan := map_id == Maps.HUTAN
	var celah := float(x1 - x0 + 1) - 4.0
	var c := Vector3((x0 + x1 + 1) / 2.0, 0, z + 0.5)
	var sd := 1.0 if z == 0 else -1.0
	var putar := 0.0 if sd > 0.0 else PI
	_pasang(root, "gapura_hutan" if hutan else "gapura_desa", _xf(c, Vector3.ONE, putar))
	var dp := Vector3(0, 0, sd)
	_pasang(root, "papan_nama", Transform3D(Basis(Vector3.UP, putar) * Basis.from_scale(Vector3(celah * 0.56, 0.86, 1.0)), c + Vector3(0, 2.28, 0) + dp * 0.55), "PapanGapura")
	tulisan(root, "GUA GOBLIN" if hutan else "DESA AWAL", Transform3D(Basis(Vector3.UP, putar), c + Vector3(0, 3.16, 0) + dp * 0.595), 54, 0.0040 if not hutan else 0.0032, 30.0)
	var bola := SphereMesh.new()
	bola.radius = 0.065
	bola.height = 0.15
	bola.radial_segments = 8
	bola.rings = 4
	for lx: float in ([-0.36, 0.36] if celah < 1.5 else [-celah * 0.36, 0.0, celah * 0.36]):
		var lp := MeshInstance3D.new()
		lp.name = "LampuGapura%d" % root.get_child_count()   # nama unik: dihitung uji lewat awalannya
		lp.mesh = bola
		lp.material_override = WB._lampu_mat(root)
		lp.position = c + Vector3(lx, 2.36, 0) + dp * 0.66
		root.add_child(lp)
	WB._lampu_cahaya(root, c + Vector3(0, 2.4, 0) + dp * 1.0, 8.5, 2.2)
	glow.append(_xf(c + Vector3(0, 0.05, 0) + dp * 1.8, Vector3.ONE * 6.5))


static func _pasar(root: Node3D) -> void:
	_pasang(root, "lapak_biru", _xf(Vector3(22.5, 0, 11.1), Vector3.ONE * 1.12), "", 45.0)
	_pasang(root, "lapak_kuning", _xf(Vector3(25.5, 0, 11.1), Vector3.ONE * 1.12), "", 45.0)
	var barang := [["tong", Vector3(21.2, 0, 9.3)], ["karung", Vector3(21.6, 0, 9.6)], ["peti", Vector3(26.9, 0, 9.4)], ["peti", Vector3(27.3, 0, 9.9)],
		["gerobak", Vector3(24.0, 0, 9.1)], ["karung", Vector3(19.7, 0, 9.2)], ["tong", Vector3(26.7, 0, 12.4)]]
	var r := RakitBahan.new()
	for i in barang.size():
		r.mesh(benda(barang[i][0]), _xf(barang[i][1], Vector3.ONE, i * 1.3))
	var mi := r.pasang(root, "Pasar")
	mi.visibility_range_end = 45.0
	_pasang(root, "papan_nama", _xf(Vector3(18.2, 0, 8.75), Vector3.ONE * 0.92, 0.0), "", 40.0)
	tulisan(root, "PASAR\nDESA", Transform3D(Basis(Vector3.UP, 0.0), Vector3(18.2, 0.94, 8.75) + Basis(Vector3.UP, 0.0) * Vector3(0, 0, 0.034)))
	root.set_meta("pasar", barang.size() + 2)


## Palang gerbang ujian (node "KunciGerbang", disembunyikan world3d setelah semua bos kalah).
static func kunci(root: Node3D, map_id: String) -> void:
	if not Maps.TRIALS.has(map_id):
		return
	var t: Dictionary = Maps.TRIALS[map_id]
	var lock := Node3D.new()
	lock.name = "KunciGerbang"
	lock.position = t.lock
	root.add_child(lock)
	_pasang(lock, "palang", _xf(Vector3.ZERO, Vector3(float(t.lock_w) / 2.0, 1.0, 1.0)))
	var l := tulisan(lock, "TERKUNCI", Transform3D(Basis(), Vector3(0, 2.62, -0.2)), 40, 0.0045, 24.0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.visibility_range_begin = 4.5


# ---------------------------------------------------------------- gunung berapi

static func _gunung(root: Node3D, rows: Array[String], asap: Array) -> void:
	var w := float(rows[0].length())
	var h := float(rows.size())
	var jauh := Node3D.new()
	jauh.name = "GunungJauh"
	root.add_child(jauh)
	var n := 0
	for z in rows.size():
		for x in rows[z].length():
			if (rows[z][x] == "M" or rows[z][x] == "G") and _j(x, z, 5) < 0.09:
				n += 1
	root.set_meta("retak_lava", n)
	_retak(root, rows)
	var m: Mesh = benda("gunung_api") if ResourceLoader.exists(BGN + "benda/gunung_api.res") else null
	for p: Array in [[Vector3(w * 0.42, -1, -30.0), 1.0], [Vector3(w * 0.86, -1, -36.0), 0.82], [Vector3(w * 0.12, -1, -24.0), 0.6], [Vector3(w * 0.64, -1, h + 34.0), 0.85]]:
		if m != null:
			var mi := MeshInstance3D.new()
			mi.mesh = m
			mi.material_override = Bahan.padat()
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.transform = _xf(p[0], Vector3.ONE * float(p[1]), float(p[1]) * 5.0)
			jauh.add_child(mi)
		asap.append([(p[0] as Vector3) + Vector3(0, 21.5 * float(p[1]), 0), 9.0 * float(p[1]), 16.0 * float(p[1])])


## Retakan bara di tanah abu: tempelan datar bercahaya (satu MultiMesh per petak-besar).
static func _retak(root: Node3D, rows: Array[String]) -> void:
	var m := ShaderMaterial.new()
	m.shader = load(SH + "retak.gdshader")
	m.set_shader_parameter("derau", Tanah.derau())
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	var kel := {}
	for z in rows.size():
		for x in rows[z].length():
			if (rows[z][x] != "M" and rows[z][x] != "G") or _j(x, z, 5) >= 0.09:
				continue
			var p := Vector3(x + 0.5, 0.012, z + 0.5)
			var k := Vector2i(floori(p.x / 26.0), floori(p.z / 26.0))
			if not kel.has(k):
				kel[k] = []
			kel[k].append(_xf(p, Vector3(1.6 + _j(x, z, 6), 1, 1.6 + _j(x, z, 6)), _j(x, z, 7) * TAU))
	for k: Vector2i in kel:
		_mm(root, pm, m, kel[k], JARAK_BATU[Perf.q()] + 14.0, false)


# ---------------------------------------------------------------- peta utuh

static func bangun(map_id: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Medan"
	root.set_meta("luar", map_id)
	var rows := Maps.rows(map_id)
	var q := Perf.q()
	var lib := load(PETA + map_id + ".res") as MeshLibrary
	var cocok := int(lib.get_meta("sidik", 0)) == sidik(map_id)
	if not cocok:
		push_warning("peta %s berubah sejak dipanggang: jalankan tools/tld_aset/luar/panggang.sh" % map_id)
	var n_statik := 0
	var pad := Bahan.padat()
	for id in lib.get_item_list():
		var nm := lib.get_item_name(id)
		var mi := MeshInstance3D.new()
		mi.mesh = lib.get_item_mesh(id)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if nm.begins_with("tanah"):
			mi.name = "Tanah"
			mi.lod_bias = LOD[q] * 1.4
			mi.material_override = Tanah.bahan(map_id)
		elif nm.begins_with("air"):
			mi.name = "Air"
			mi.material_override = Tanah.bahan_air()
		elif nm.begins_with("lava"):
			mi.name = "Lava"
			mi.material_override = Tanah.bahan_lava()
		else:
			if not cocok:
				mi.free()
				continue
			mi.name = "Statik"
			mi.material_override = pad
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = JARAK_STATIK[q] + 11.0
			mi.lod_bias = LOD[q]
			n_statik += 1
		root.add_child(mi)
	if not cocok:
		var g := gabung(statik(map_id))
		for k: Vector2i in g:
			var mi := MeshInstance3D.new()
			mi.name = "Statik"
			mi.mesh = g[k]
			mi.material_override = pad
			root.add_child(mi)
	root.set_meta("digabung", int(lib.get_meta("benda", n_statik)))
	var reg: Array = []
	var asap: Array = []
	var glow: Array = []
	if map_id != Maps.GUNUNG:
		_pohon(root, map_id, rows, reg)
	_batu(root, map_id, rows, reg)
	root.set_meta("hiasan", _kecil(root, map_id, rows, reg))
	root.set_meta("rumput_hias", {"tufts": Tanah.padang(root, map_id), "bunga": 0})
	root.set_meta("breakables", reg)
	_wb()._malam(root)
	_bangunan(root, map_id, rows, asap, glow)
	_kecil_kecil(root, map_id, rows, asap, glow)
	if map_id == Maps.DEFAULT_MAP:
		_pasar(root)
	if map_id == Maps.GUNUNG:
		_gunung(root, rows, asap)
	if map_id == Maps.HUTAN:
		_obor(root, rows, glow)
	if map_id != Maps.GUNUNG:
		_kunang(root)
	kunci(root, map_id)
	if not glow.is_empty():
		var pm := PlaneMesh.new()
		pm.size = Vector2.ONE
		_mm(root, pm, _wb()._malam(root).glow, glow, 0.0, false, [], 0.0, "PendarTanah")
	if not asap.is_empty():
		var ax: Array = []
		var ac: Array = []
		for i in asap.size():
			if asap[i] is Array:
				ax.append(_xf(asap[i][0], Vector3(asap[i][1], asap[i][2], asap[i][1])))
				ac.append(Color(fposmod(i * 0.37, 1.0), 0.75, 0, 0))
			else:
				ax.append(_xf(asap[i], Vector3(0.55, 2.1, 0.55)))
				ac.append(Color(fposmod(i * 0.37, 1.0), 0.0, 0, 0))
		_mm(root, _pita_asap(), bahan_asap(), ax, 0.0, false, ac, 0.0, "Asap")
	Langit.pasang(root, map_id)
	fokus(5.2)
	return root


## Jarak kamera-pahlawan: daun dan dinding di antara keduanya memudar (0 = mati). world3d boleh memanggilnya tiap kamera berubah.
static func fokus(jarak: float) -> void:
	Flora.bahan().set_shader_parameter("jarak_pahlawan", jarak)
	Bahan.padat().set_shader_parameter("jarak_pahlawan", jarak)


static func set_angin(v: float) -> void:
	Flora.set_angin(v)
	Tanah.set_angin(v)
	bahan_asap().set_shader_parameter("angin", v)


## Dipanggil WorldBuild.set_night: `n` = kekuatan malam 0..1. Hujan & warna langit dibaca dari Atmosphere dan Environment aktif.
static func suasana(root: Node3D, n: float) -> void:
	Bahan.set_malam(n)
	Bahan.padat().set_shader_parameter("pijar_bawah", Vector3(0.95, 0.24, 0.05) if str(root.get_meta("luar")) == Maps.GUNUNG else Vector3.ZERO)
	fokus(0.0 if root.has_meta("arena") else float(Session.cam_dist))
	var Atmo: GDScript = load("res://games/the_last_dragon_2/scripts/atmosphere.gd")
	var hujan: float = Atmo.rain
	Bahan.set_basah(hujan)
	Flora.set_basah(hujan)
	bahan_jauh().set_shader_parameter("basah", hujan)
	bahan_asap().set_shader_parameter("warna", Color(0.62, 0.62, 0.62).lerp(Color(0.13, 0.14, 0.18), n))
	var kn := root.get_node_or_null("Kunang") as Node3D
	if kn != null:
		kn.visible = n > 0.55 and hujan < 0.5
	if not root.is_inside_tree():
		return
	var w := root.get_world_3d()
	var env := w.environment if w != null else null
	if env == null:
		return
	var lg := root.get_node_or_null("Langit") as MeshInstance3D
	if lg == null:
		return
	var arah := Vector3(0.4, 0.5, 0.3)
	var warna := Color(1, 0.92, 0.8)
	for d in root.get_parent().get_children():
		if d is DirectionalLight3D:
			arah = (d as DirectionalLight3D).global_basis.z
			warna = (d as DirectionalLight3D).light_color
			break
	env.fog_density = minf(env.fog_density, 0.92)
	env.tonemap_exposure = lerpf(0.95, 2.1 if str(root.get_meta("luar")) == Maps.HUTAN else (2.3 if str(root.get_meta("luar")) == Maps.GUNUNG else 1.75), n) * (1.0 + 0.45 * hujan * (1.0 - n))   # mata menyesuaikan gelap: malam tetap terbaca
	var ps := Langit.perbarui(lg, env, arah, warna, n, hujan)
	Bahan.padat().set_shader_parameter("langit_kaca", ps[0])
	Tanah.suasana(ps[0], ps[1], hujan)


# ---------------------------------------------------------------- arena

static func arena(map_id: String) -> Node3D:
	return load(SH + "luar_arena.gd").bangun(map_id)
