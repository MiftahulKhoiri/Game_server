extends RefCounted
## Isi peta: bangunan, benda, dan tumbuhan. Semuanya digabung per petak menjadi sedikit mesh:
##   besar  (100 m) bangunan, pagar, tiang     kecil  (100 m) benda halaman
##   dekat  (75 m)  pohon & semak dekat        rendah (45 m)  rumput, padi, sayur
##   jauh   (220 m) papan pohon jauh

const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const Gabung := preload("res://games/juragan_cargo/scripts/gabung.gd")
const Tumbuh := preload("res://games/juragan_cargo/tools/tumbuhan.gd")
const GLB := "res://games/juragan_cargo/tools/glb/"
const JAUHAN := ["ruko_a", "ruko_b", "ruko_c", "ruko_d", "ruko_e", "rumah_a", "rumah_b", "rumah_d", "rumah_n", "rumah_p", "rumah_gunung"]      # punya versi jauh <nama>_j
const PETAK := {"rumah": 62.0, "rumahj": 62.0, "besar": 62.0, "kecil": 62.0, "dekat": 75.0, "rendah": 45.0, "jauh": 220.0}
const RENDAH := ["padi", "padi_tua", "sayur", "rumput", "bunga"]

var p                                  # bangun_peta.gd
var rng := RandomNumberGenerator.new()
var tb := Tumbuh.new()
var lampu: Array = []
var _mesh: Dictionary = {}
var _larik: Dictionary = {}            # nama mesh -> larik permukaan (tumbuhan)
var _tanam: Array = []                 # [jenis, Transform3D, Color]
var _petak: Dictionary = {}            # kel -> {Vector2i -> Gabung / Dictionary larik}
var _hitung: Dictionary = {}
var _tab := PackedVector3Array()       # tabrakan benda kotak
var _tiang_f := PackedVector3Array()


## Tahap 1 (sebelum tanah dibuat): tentukan letak tumbuhan, lalu gelapkan tanah di bawah pohon.
func rencana(peta) -> void:
	p = peta
	rng.seed = 42
	_tumbuhan()
	_sawah()
	_rumput()
	for e in _tanam:
		if e[0] in RENDAH:
			continue
		var o: Vector3 = e[1].origin
		var r := 2.4 if e[0] in ["semak", "kembang"] else 5.0
		var ix := int((o.x - p.x0) / p.SEL)
		var iz := int((o.z - p.z0) / p.SEL)
		for dx in range(-1, 3):
			for dz in range(-1, 3):
				var jx := ix + dx
				var jz := iz + dz
				if jx < 0 or jz < 0 or jx >= p.nx or jz >= p.nz:
					continue
				var d := Vector2(p.x0 + jx * p.SEL - o.x, p.z0 + jz * p.SEL - o.z).length()
				var c: Color = p.warna[jz * p.nx + jx]
				c.a = maxf(0.52, c.a - 0.34 * maxf(0.0, 1.0 - d / r))
				p.warna[jz * p.nx + jx] = c


func bangun() -> void:
	var ind := Node3D.new()
	ind.name = "Bangunan"
	p.tambah(ind)
	_bangunan(ind)
	_tepi_jalan(ind)
	_simpang()
	if p.jemb_b > 0.0:
		_jembatan(ind)
	_batas()
	for e in _tanam:
		_tanam_ke_petak(e)
	for f in [_tab, _tiang_f]:
		if not f.is_empty():
			p._tabrakan(f, "kayu", ind)
	_tulis()
	p.akar.set_meta("lampu", lampu)
	p.akar.set_meta("gembala", p.spek.get("gembala", []).map(func(g: Array) -> Array: return [g[0], p.h_di(g[0], g[1]), g[1], g[2], g[3]]))
	print("tumbuhan: ", _hitung)


func mesh_glb(nama: String) -> ArrayMesh:
	if _mesh.has(nama):
		return _mesh[nama]
	if not FileAccess.file_exists(GLB + nama + ".glb"):
		print("BELUM ADA MODEL: ", nama)
		_mesh[nama] = ArrayMesh.new()
		return _mesh[nama]
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var e := doc.append_from_file(ProjectSettings.globalize_path(GLB + nama + ".glb"), st)
	assert(e == OK, nama)
	var n := doc.generate_scene(st)
	_mesh[nama] = (n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	n.free()
	var rs: float = {"pasar": 0.28, "depot_air": 0.35, "toko_sayur": 0.40, "toko_kelontong": 0.5, "motor": 0.5, "tumpukan_peti": 0.5, "gudang": 0.6, "pagar_bambu": 0.5, "tumpukan_sayur": 0.6, "tiang_listrik": 0.6, "lampu_jalan": 0.6, "rumah_a": 0.7,
		"pasar_ikan": 0.5, "toko_alat": 0.5, "pondok_rumput": 0.5, "pondok_kelapa": 0.3, "tpi": 0.6, "rumah_n": 0.7, "jaring_jemur": 0.45, "rak_ikan": 0.6, "dermaga_kayu": 0.6, "rm_laut": 0.7, "perahu_a0": 0.6, "perahu_a1": 0.6, "perahu_a2": 0.6, "perahu_b0": 0.6, "perahu_b1": 0.6, "perahu_b2": 0.6,
		"pasar_induk": 0.35, "terminal_sayur": 0.4, "swalayan": 0.7, "mebel": 0.7, "sekolah_kota": 0.7, "masjid_raya": 0.6, "ruko_a": 0.7, "ruko_b": 0.7, "ruko_c": 0.6, "ruko_d": 0.7, "ruko_e": 0.7, "rumah_kota": 0.6, "rumah_kota2": 0.7, "hotel": 0.7, "rusun": 0.7, "lampu_kota": 0.7}.get(nama, 1.0)
	if rs < 1.0:
		_mesh[nama] = Gabung.ringkas(_mesh[nama], rs)
	return _mesh[nama]


func _sel(kel: String, o: Vector3):
	var u: float = p.spek.get("petak", {}).get(kel, PETAK[kel])
	var k := Vector2i(floori(o.x / u), floori(o.z / u))
	if not _petak.has(kel):
		_petak[kel] = {}
	if not _petak[kel].has(k):
		_petak[kel][k] = Gabung.new() if kel in ["besar", "kecil", "rumah", "rumahj"] else {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "w": PackedVector2Array(), "i": PackedInt32Array()}
	return _petak[kel][k]


## Letakkan model ke petak. tabrak: "" tidak ada, "mesh" bentuk asli, "kotak" kotak pembatas.
func taruh(nama: String, t: Transform3D, kel := "besar", tabrak := "mesh", dinding := "", ind: Node = null, papan := -1) -> void:
	var m := mesh_glb(nama)
	if kel == "kecil" and nama != "lampu_jalan" and p.dari_tepi(t.origin.x, t.origin.z) < (1.5 if nama == "umbul" else 0.9):
		return      # benda halaman tidak boleh berdiri di badan jalan
	Gabung.papan_ganti = [p.spek.papan_bahan if papan < 100 else ("papan_nama" if papan >= 200 else p.spek.rambu_bahan), papan % 100, p.spek.rambu_bahan] if p.spek.has("papan_bahan") else []
	if kel == "besar" and nama in JAUHAN:
		_sel("rumah", t.origin).tambah(m, t, dinding)
		_sel("rumahj", t.origin).tambah(mesh_glb(nama + "_j"), t, dinding)
	else:
		_sel(kel, t.origin).tambah(m, t, dinding)
	Gabung.papan_ganti = []
	if tabrak == "mesh":
		var f := m.get_faces()
		var o := PackedVector3Array()
		for i in range(0, f.size(), 3):
			if minf(f[i].y, minf(f[i + 1].y, f[i + 2].y)) > 3.2 or (f[i + 1] - f[i]).cross(f[i + 2] - f[i]).length() < 0.10:
				continue
			o.append_array([t * f[i], t * f[i + 1], t * f[i + 2]])
		if not o.is_empty():
			p._tabrakan(o, "beton", ind)
	elif tabrak == "kotak":
		var b := m.get_aabb()
		var a := b.position
		var z := b.end
		var q := [Vector3(a.x, a.y - 0.2, a.z), Vector3(z.x, a.y - 0.2, a.z), Vector3(z.x, a.y - 0.2, z.z), Vector3(a.x, a.y - 0.2, z.z)]
		var h := Vector3.UP * minf(b.size.y + 0.2, 2.4)
		for i in 4:
			var u: Vector3 = t * q[i]
			var v: Vector3 = t * q[(i + 1) % 4]
			_tab.append_array([u, v, v + h, u, v + h, u + h])


func _t_pad(q: Dictionary, geser: Vector3, putar := 0.0) -> Transform3D:
	var b := Basis.looking_at(q.arah, Vector3.UP)
	return Transform3D(b * Basis(Vector3.UP, putar), q.pos + b * geser)


func _bangunan(ind: Node) -> void:
	var mundur: Dictionary = p.spek.get("mundur", {}).duplicate()
	mundur.merge({"pasar": 5.0, "pom": 1.5, "gudang": 9.0, "tobong": 5.5, "gergaji": 6.5, "garasi": 7.0, "proyek": 6.5, "sekolah": 7.0, "masjid": 3.5, "kandang": 2.0})
	for q: Dictionary in p.pads:
		var t: Dictionary = q.t
		var uk: Vector2 = q.uk
		var model: String = t.bangunan
		if model == "toko":
			model = t.jenis
		elif model == "pondok":
			model = "pondok_apel" if t.jenis == "kebun_apel" else "pondok_sayur"
		var z: float = mundur.get(t.bangunan, uk.y * 0.5 - 6.2)
		if q.hias:
			z = 2.0
		if model != "":
			taruh(model, _t_pad(q, Vector3(0, 0, z)), "besar", "mesh", t.get("warna", ""), ind, int(t.get("papan", -1)))
		if q.hias:
			_halaman(q)
		elif not q.umum:
			# warga berdiri di samping area bongkar muat
			var np := _t_pad(q, Vector3(3.4 if t.jenis == "pasar" else uk.x * 0.5 - 8.5, 0, 4.0 - uk.y * 0.5 if t.jenis == "pom" else 9.2 - uk.y * 0.5))
			q["npc_pos"] = [np.origin.x, np.origin.y, np.origin.z]
			_hiasan_tempat(q)
		elif t.id == "lapangan":
			for s in [-1.0, 1.0]:
				taruh("gawang", _t_pad(q, Vector3(s * (uk.x * 0.5 - 3.5), 0, 1.0), -PI * 0.5 * s), "besar", "kotak")
			for i in 4:
				taruh("bangku_jalan", _t_pad(q, Vector3(-9.0 + i * 6.0, 0, uk.y * 0.5 - 1.2)), "kecil", "kotak")
			_papan(13, _t_pad(q, Vector3(-uk.x * 0.5 + 3.0, 0, -uk.y * 0.5 + 0.8)), 3.4, 0.85, 2.2)
		elif t.id == "sekolah":
			taruh("tiang_bendera", _t_pad(q, Vector3(4.0, 0, -3.5)), "besar", "kotak")
			taruh("gerobak", _t_pad(q, Vector3(-uk.x * 0.5 + 4.0, 0, -uk.y * 0.5 + 2.6), 0.4), "kecil", "kotak")
			for i in 6:
				tanam("kembang", _t_pad(q, Vector3(-9.0 + i * 3.6, 0, 0.6)), _rona(0.1))
			for i in 9:
				if i != 4:
					taruh("pagar_bambu", _t_pad(q, Vector3(-uk.x * 0.5 + 2.0 + i * 4.0, 0, -uk.y * 0.5 + 0.7)), "kecil", "kotak")
		elif t.id == "masjid":
			for s in [-1.0, 1.0]:
				tanam("kelapa", _t_pad(q, Vector3(s * 12.5, -0.1, -7.0), s), _rona(0.1))
			for i in 2:
				taruh("motor", _t_pad(q, Vector3(-8.5 - i * 1.2, 0, -6.0), 0.3), "kecil", "kotak")
	_tambahan(ind)


func _tambahan(ind: Node) -> void:
	for h in [["musholla", 0.62, -1, 13.0], ["pos_ronda", 1.72, -1, 7.5], ["pos_ronda", 17.5, 1, 7.5]]:
		var s: float = p.s_dari_t(h[1])
		var c: Vector3 = p.jalur.di(s)
		var a: Vector3 = p.jalur.arah(s)
		var k := Vector3(-a.z, 0, a.x).normalized() * float(h[2])
		var pos: Vector3 = c + k * (p.jalur.lebar * 0.5 + float(h[3]))
		pos.y = p.h_di(pos.x, pos.z)
		if _bebas(pos, 6.0):
			taruh(h[0], Transform3D(Basis.looking_at(-k, Vector3.UP), pos), "besar", "mesh", "", ind)
	for tt in [18.9, 2.75]:
		var s: float = p.s_dari_t(tt)
		taruh("gapura", Transform3D(p.jalur.basis_di(s, 1 if tt > 10 else -1), p.jalur.di(s) - Vector3(0, 0.1, 0)), "besar", "mesh", "", ind)
	var g: Array = p.spek.gantung
	var yb: float = maxf(p.h_di(g[0] - 19, g[1]), p.h_di(g[0] + 19, g[1])) + 0.35
	taruh("jembatan_gantung", Transform3D(Basis(Vector3.UP, g[2]), Vector3(g[0], maxf(yb, 5.2), g[1])), "besar", "")


## Halaman rumah: motor, jemuran, pagar, kembang, kios (acak tetapi tetap sama tiap dibangun).
func _halaman(q: Dictionary) -> void:
	var u: Vector2 = q.uk
	var s := 1.0 if rng.randf() < 0.5 else -1.0
	if rng.randf() < 0.28:
		taruh("kios", _t_pad(q, Vector3(s * (u.x * 0.5 - 2.4), 0, -u.y * 0.5 + 2.6)), "besar", "kotak")
	else:
		for i in 4:
			var x := -u.x * 0.5 + 1.9 + i * 3.9
			if i != (1 if s > 0 else 2) and rng.randf() < 0.85:
				taruh("pagar_bambu", _t_pad(q, Vector3(x, 0, -u.y * 0.5 + 0.9)), "kecil", "kotak")
	if rng.randf() < 0.65:
		for i in rng.randi_range(1, 2):
			taruh("motor", _t_pad(q, Vector3(-s * (2.2 + i * 1.1), 0, -u.y * 0.5 + 3.6), rng.randf_range(-0.5, 0.5)), "kecil", "kotak")
	if rng.randf() < 0.55:
		taruh("jemuran", _t_pad(q, Vector3(s * (u.x * 0.5 - 1.6), 0, 1.5 + rng.randf() * 3.0), PI * 0.5), "kecil", "kotak")
	if rng.randf() < 0.3:
		taruh("bangku_jalan", _t_pad(q, Vector3(-s * 5.0, 0, -u.y * 0.5 + 4.4)), "kecil", "kotak")
	for i in rng.randi_range(2, 4):
		tanam("kembang" if rng.randf() < 0.6 else "semak", _t_pad(q, Vector3(-u.x * 0.5 + 1.0 + rng.randf() * (u.x - 2.0), 0, -u.y * 0.5 + 1.8), rng.randf() * TAU).scaled_local(Vector3.ONE * rng.randf_range(0.5, 0.9)), _rona(0.12))
	var r := rng.randf()
	var j: String = "mangga" if r < 0.3 else ("pisang" if r < 0.62 else ("kelapa" if r < 0.78 else "bambu"))
	var pos := _t_pad(q, Vector3(-s * (u.x * 0.5 - 1.2), -0.1, u.y * 0.5 - 0.6), rng.randf() * TAU)
	tanam(j, pos.scaled_local(Vector3.ONE * rng.randf_range(0.7, 0.95)), _rona(0.1))


## Barang yang menunjukkan jenis tempat: tumpukan peti, sayur, motor pembeli, umbul-umbul.
func _hiasan_tempat(q: Dictionary) -> void:
	var u: Vector2 = q.uk
	var j: String = q.t.jenis
	var kiri := -u.x * 0.5
	if j == "kebun_apel":
		for i in 3:
			taruh("tumpukan_peti", _t_pad(q, Vector3(kiri + 4.0 + i * 3.4, 0, 1.0 + i * 0.8), 0.15 * i), "kecil", "kotak")
	elif j in ["kebun_sayur", "toko_sayur"]:
		for i in 2:
			taruh("tumpukan_sayur", _t_pad(q, Vector3(kiri + 3.4 + i * 3.0, 0, -1.0 + i), 0.2 * i), "kecil", "kotak")
	elif j == "pasar":
		var isi := ["gerobak", "motor", "motor", "tumpukan_sayur", "gerobak", "motor", "motor", "tumpukan_peti", "motor"]
		for i in 9:
			taruh(isi[i], _t_pad(q, Vector3(kiri + 3.0 + i * 1.7 + (17.0 if i > 4 else 0.0), 0, 5.2 - u.y * 0.5 + (i % 2) * 0.9), 0.2 * (i % 3) - 0.2), "kecil", "kotak")
		for i in 8:
			taruh("umbul", _t_pad(q, Vector3(kiri + 1.0 + i * (u.x - 2.0) / 7.0, 0, -u.y * 0.5 + 0.7)), "kecil", "")
	if j in ["toko_kelontong", "depot_air", "toko_sayur", "toko_bangunan", "garasi", "pom"]:
		for i in 2:
			taruh("motor", _t_pad(q, Vector3(kiri + 2.6 + i * 1.2, 0, 1.5), 0.25), "kecil", "kotak")
		if j != "pom":
			taruh("umbul", _t_pad(q, Vector3(kiri + 1.0, 0, -u.y * 0.5 + 0.8)), "kecil", "")
			taruh("bangku_jalan", _t_pad(q, Vector3(kiri + 6.5, 0, 2.2)), "kecil", "kotak")
	elif j == "rumah_warga":
		taruh("motor", _t_pad(q, Vector3(-5.5, 0, 2.0), 0.3), "kecil", "kotak")
		taruh("jemuran", _t_pad(q, Vector3(kiri + 3.0, 0, u.y * 0.5 - 5.0), 1.2), "kecil", "kotak")


## Papan rambu (atlas kedua, scripts/gabung.gd lapisan 80) bertiang; muka menghadap -Z transform.
func _papan(idx: int, t: Transform3D, w: float, h: float, tinggi: float) -> void:
	for i in 16:      # lapak di tikungan: sudut depannya bisa menjorok ke jalan
		var a: Vector3 = t * Vector3(-w * 0.5, 0, 0)
		var b: Vector3 = t * Vector3(w * 0.5, 0, 0)
		if minf(p.dari_tepi(a.x, a.z), p.dari_tepi(b.x, b.z)) > 0.35:
			break
		t.origin += t.basis.z * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u0 := (idx % 2) * 0.5 + 0.004
	var v0 := (idx / 2) / 8.0 + 0.004
	var y := tinggi
	var q := [Vector3(w * 0.5, y - h * 0.5, -0.05), Vector3(-w * 0.5, y - h * 0.5, -0.05), Vector3(-w * 0.5, y + h * 0.5, -0.05), Vector3(w * 0.5, y + h * 0.5, -0.05)]
	var uv := [Vector2(u0, v0 + 0.117), Vector2(u0 + 0.492, v0 + 0.117), Vector2(u0 + 0.492, v0), Vector2(u0, v0)]
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_normal(Vector3.FORWARD)
		st.set_color(Color.WHITE)
		st.set_uv(uv[i])
		st.add_vertex(q[i])
	var m := st.commit()
	m.surface_set_material(0, _nama(p.spek.get("rambu_bahan", "rambu")))
	var g = _sel("besar", t.origin)
	g.tambah(m, t)
	for e in [[Vector3(0, y, 0), Vector3(w + 0.08, h + 0.08, 0.06)], [Vector3(-w * 0.36, y * 0.5, 0.05), Vector3(0.07, y, 0.07)], [Vector3(w * 0.36, y * 0.5, 0.05), Vector3(0.07, y, 0.07)]]:
		var b := BoxMesh.new()
		b.size = e[1]
		b.material = _nama("logam#8a8e94")
		g.tambah(b, t * Transform3D(Basis.IDENTITY, e[0]))


func _nama(n: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = n
	return m


## Penunjuk arah di tiap simpang + rambu awas hewan/anak.
func _simpang() -> void:
	for i in p.cabang.size():
		var c = p.cabang[i]
		var a: Vector3 = p.jalur.arah(c.simpang)
		a.y = 0
		a = a.normalized()
		var kanan := Vector3(-a.z, 0, a.x)
		var sisi := 1.0 if (c.di(12.0) - c.di(0.0)).dot(kanan) > 0.0 else -1.0
		for arah in [1.0, -1.0]:
			var o := Vector3.ZERO
			var mundur := 10.8
			while mundur < 60.0:      # cabang yang miring: papan mundur sampai seluruhnya di luar kedua jalan
				var s: float = c.simpang - arah * (mundur if mundur < 26.0 else mundur - 3.0)
				o = p.jalur.di(s) + kanan * sisi * (p.jalur.lebar * 0.5 + 2.2) * (1.0 if mundur < 26.0 else -1.0)      # cabang sejajar: pindah ke seberang, jauh dari tempat truk berputar
				if [-1.6, 0.0, 1.6].all(func(g: float) -> bool: return p.dari_tepi(o.x + kanan.x * g, o.z + kanan.z * g) > 0.4):
					break
				mundur += 1.0
			o.y = p.h_di(o.x, o.z)
			var ke_kanan: bool = sisi * arah > 0.0
			_papan(int(p.spek.cabang[i].papan) + (1 if ke_kanan else 0), Transform3D(Basis.looking_at(-a * arah, Vector3.UP), o), 3.0, 0.75, 2.5)
	for e in p.spek.get("rambu_awas", [[14, p.spek.lintas[0]], [14, p.spek.lintas[1]], [15, 1.05]] if p.spek.has("lintas") else []):
		for arah in [1.0, -1.0]:
			var s: float = p.s_dari_t(e[1]) - arah * 26.0
			var a: Vector3 = p.jalur.arah(s) * arah
			a.y = 0
			a = a.normalized()
			var o: Vector3 = p.jalur.di(s) - Vector3(-a.z, 0, a.x) * (p.jalur.lebar * 0.5 + 1.5)
			o.y = p.h_di(o.x, o.z)
			if not _di_muka(o, -1.0):
				_papan(e[0], Transform3D(Basis.looking_at(-a, Vector3.UP), o), 1.9, 0.5, 2.3)


func _bebas(pos: Vector3, r: float) -> bool:
	if p.dari_tepi(pos.x, pos.z) < 2.6 or p.jarak_sungai(pos.x, pos.z) < r * 0.6 + 1.0:
		return false
	for q in p.pads:
		if p.jarak_pad(q, pos.x, pos.z) < r:
			return false
	return true


func _di_muka(pos: Vector3, r := 1.0) -> bool:
	for q in p.pads:
		if p.jarak_pad(q, pos.x, pos.z) < r + 1.5:
			return true
	return false


## Dekat mulut simpang (jangan pasang tiang/pagar di sini).
func _mulut(s: float, r := 9.0) -> bool:
	for c in p.cabang:
		if absf(p.jalur.beda(s, c.simpang)) < r:
			return true
	return false


func _tepi_jalan(ind: Node) -> void:
	var j = p.jalur
	var s := 6.0
	var n := 0
	var kabel: Array[Vector3] = []
	while s < j.panjang - 6.0:
		var c: Vector3 = j.di(s)
		var a: Vector3 = j.arah(s)
		a.y = 0
		a = a.normalized()
		var kanan := Vector3(-a.z, 0, a.x)
		var desa: bool = p.di_rentang(s, p.spek.get("lampu_t", [[0, 5.0], [16.6, 99]]))
		if n % 9 == 0:       # tiang listrik kiri jalan
			var dekat_simpang: bool = p.cabang.any(func(q) -> bool: return absf(j.beda(s, q.simpang)) < 26.0)      # beri ruang truk panjang berputar
			var pos: Vector3 = c - kanan * (j.lebar * 0.5 + (6.5 if dekat_simpang else 1.5))
			if dekat_simpang and _di_muka(pos, 1.5):      # halaman tempat tetap kosong
				pos = c - kanan * (j.lebar * 0.5 + 1.5)
			pos.y = p.h_di(pos.x, pos.z) - 0.1
			if p.di_rentang(s, p.spek.get("listrik_t", [[0, 5.6], [14.6, 99]])) and p.jarak_sungai(pos.x, pos.z) > 1.0 and not _mulut(s, 8.0):
				taruh("tiang_listrik", Transform3D(Basis.looking_at(a, Vector3.UP), pos), "besar", "")
				_kotak_tiang(pos, 0.16)
				kabel.append(pos)
			else:
				kabel.append(Vector3.INF)
		if desa and n % 9 == 5 and not _mulut(s, 8.0):
			var pos: Vector3 = c + kanan * (j.lebar * 0.5 + 1.5)
			pos.y = p.h_di(pos.x, pos.z) - 0.05
			if p.jarak_sungai(pos.x, pos.z) > 1.0:
				taruh("lampu_jalan", Transform3D(Basis.looking_at(-kanan, Vector3.UP), pos), "kecil", "")
				_kotak_tiang(pos, 0.12)
				lampu.append([pos.x - kanan.x * 1.7, pos.y + 5.6, pos.z - kanan.z * 1.7])
		if c.y > 11.0:       # pagar besi di sisi jurang
			for sisi in [-1.0, 1.0]:
				var luar: Vector3 = c + kanan * sisi * (j.lebar * 0.5 + 11.0)
				var pos: Vector3 = c + kanan * sisi * (j.lebar * 0.5 + 1.5)
				if _mulut(s, 10.5) or _di_muka(pos, 1.0):
					continue
				if p.h_di(luar.x, luar.z) < c.y - float(p.spek.get("pagar_turun", 2.4)):
					var k2: Vector3 = kanan * sisi
					var naik: Vector3 = j.arah(s)
					# sumbu X searah jalan, sisi gelombang (+Y Blender = -Z) menghadap jalan
					var bx: Vector3 = naik if naik.cross(Vector3.UP).dot(k2) > 0.0 else -naik
					var bz: Vector3 = bx.cross(Vector3.UP).normalized()
					taruh("pagar_besi", Transform3D(Basis(bx, bz.cross(bx), bz), pos), "besar", "")
					_dinding(pos, naik, ind)
				elif n % 5 == 0:
					taruh("patok", Transform3D(Basis.IDENTITY, Vector3(pos.x, c.y - 0.12, pos.z)), "kecil", "")
		if j.lengkung(s + 34.0, 10.0) > 0.034 and j.lengkung(s + 30.0, 10.0) <= 0.034 and c.y > 12.0:
			var pos: Vector3 = c - kanan * (j.lebar * 0.5 + 2.4)
			pos.y = p.h_di(pos.x, pos.z)
			if not _di_muka(pos):
				taruh("rambu", Transform3D(Basis.looking_at(-a, Vector3.UP), pos), "besar", "")
		s += 4.0
		n += 1
	_kabel(kabel)


func _kotak_tiang(o: Vector3, r: float) -> void:
	_tiang(o, r)


func _kabel(kabel: Array[Vector3]) -> void:
	for i in kabel.size() - 1:
		var a := kabel[i]
		var b := kabel[i + 1]
		if a == Vector3.INF or b == Vector3.INF or a.distance_to(b) > 48.0:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sm := (b - a).cross(Vector3.UP).normalized()
		for g in [-0.75, 0.75]:
			var lalu := Vector3.ZERO
			for k in 7:
				var t := k / 6.0
				var v: Vector3 = a.lerp(b, t) + sm * g + Vector3.UP * (7.82 - 3.0 * t * (1.0 - t))
				if k > 0:
					var w := Vector3.UP * 0.016
					for q: Vector3 in [lalu - w, v - w, v + w, lalu - w, v + w, lalu + w, lalu - w, v + w, v - w, lalu - w, lalu + w, v + w]:
						st.set_normal(Vector3.UP)
						st.set_color(Color(0.03, 0.03, 0.03))
						st.add_vertex(q)
				lalu = v
		var m := st.commit()
		m.surface_set_material(0, _nama("warna"))
		_sel("besar", (a + b) * 0.5).tambah(m)


## Dinding tak terlihat rendah supaya kendaraan tertahan pagar besi.
func _dinding(q: Vector3, a: Vector3, ind: Node) -> void:
	var e := a.normalized() * 2.1
	var d := Vector3.UP * 0.3
	var t := Vector3.UP * 1.05
	_tab.append_array([q - e - d, q + e - d, q + e + t, q - e - d, q + e + t, q - e + t])


var _jst: SurfaceTool
var _jtab := PackedVector3Array()


func _balok(a: Vector3, b: Vector3, lebar: float, tinggi: float, naik: Vector3) -> void:
	var k := (b - a).cross(Vector3.UP).normalized() * lebar * 0.5
	var u := Vector3.UP * tinggi * 0.5
	a += naik
	b += naik
	var v := [a - k - u, a + k - u, a + k + u, a - k + u, b - k - u, b + k - u, b + k + u, b - k + u]
	for q in [[0, 1, 2, 3], [5, 4, 7, 6], [3, 2, 6, 7], [4, 5, 1, 0], [1, 5, 6, 2], [4, 0, 3, 7]]:
		var nr: Vector3 = (v[q[2]] - v[q[0]]).cross(v[q[1]] - v[q[0]]).normalized()
		var luar: Vector3 = (v[q[0]] + v[q[2]]) * 0.5 - (a + b) * 0.5
		var ur := [0, 1, 2, 0, 2, 3]
		if nr.dot(luar) < 0.0:
			nr = -nr
			ur = [0, 2, 1, 0, 3, 2]
		for i in ur:
			_jst.set_normal(nr)
			_jst.set_color(Color.WHITE)
			_jst.set_uv(Vector2(v[q[i]].x + v[q[i]].z, v[q[i]].y))
			_jst.add_vertex(v[q[i]])
			_jtab.append(v[q[i]])


func _jembatan(ind: Node) -> void:
	for q: Array in p.jembs:
		_satu_jembatan(ind, q[0], q[1])


func _satu_jembatan(ind: Node, sa: float, sb: float) -> void:
	var j = p.jalur
	_jst = SurfaceTool.new()
	_jst.begin(Mesh.PRIMITIVE_TRIANGLES)
	_jtab = PackedVector3Array()
	var w: float = j.lebar * 0.5 + 0.4
	var s: float = sa - 3.0
	var i := 0
	while s < sb + 3.0:
		var a: Vector3 = j.di(s)
		var b: Vector3 = j.di(s + 2.0)
		var t: Vector3 = j.arah(s)
		var t2: Vector3 = j.arah(s + 2.0)
		var kn := Vector3(-t.z, 0, t.x).normalized()
		var kn2 := Vector3(-t2.z, 0, t2.x).normalized()
		_balok(a, b, w * 2.0 + 0.5, 0.55, Vector3.DOWN * 0.36)
		for sisi in [-1.0, 1.0]:
			var ka: Vector3 = a + kn * sisi * w
			var kb: Vector3 = b + kn2 * sisi * w
			_balok(ka, kb, 0.32, 0.36, Vector3.UP * 0.10)
			_balok(ka, kb, 0.10, 0.10, Vector3.UP * 1.02)
			_balok(ka, kb, 0.07, 0.07, Vector3.UP * 0.66)
			_balok(ka - t * 0.09, ka + t * 0.09, 0.18, 1.0, Vector3.UP * 0.6)
			if i % 6 == 3 and a.y - p.h_di(a.x, a.z) < 9.0:      # jurang dalam memakai lengkung baja, bukan tiang
				var pl: Vector3 = a + kn * sisi * 0.6 * w
				_balok(pl - t * 0.4, pl + t * 0.4, 0.8, 7.5, Vector3.DOWN * 4.3)
		s += 2.0
		i += 1
	var m := _jst.commit()
	m.surface_set_material(0, _nama("beton"))
	_sel("besar", j.di((sa + sb) * 0.5)).tambah(m)
	p._tabrakan(_jtab, "beton", ind)


# --- Tumbuhan ---------------------------------------------------------------------------------------

func tanam(jenis: String, t: Transform3D, warna := Color.WHITE) -> void:
	if jenis in ["pohon_a", "pohon_b", "pohon_c", "kelapa", "mangga", "bambu", "cemara", "pisang"] and p.dari_tepi(t.origin.x, t.origin.z) < 9.0:
		for c in p.cabang:      # seberang simpang tajam dibiarkan lapang untuk truk panjang yang berputar
			var o: Vector3 = p.jalur.di(c.simpang)
			if Vector2(o.x - t.origin.x, o.z - t.origin.z).length() < 24.0:
				return
	_tanam.append([jenis, t, warna])


func _acak(pos: Vector3, a := 0.8, b := 1.2, miring := 0.06) -> Transform3D:
	var s := rng.randf_range(a, b)
	var bs := Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3(1, 0, 0), rng.randf_range(-miring, miring))
	return Transform3D(bs.scaled(Vector3(s, s * rng.randf_range(0.92, 1.1), s)), pos)


func _rona(v := 0.16) -> Color:
	var g := rng.randf_range(1.0 - v, 1.0 + v)
	return Color(g * rng.randf_range(0.92, 1.12), g, g * rng.randf_range(0.86, 1.0))


func _tumbuhan() -> void:
	var b: Array = p.spek.batas
	var n := {}
	for q: Dictionary in p.pads:
		var jenis: String = q.t.get("jenis", "")
		if jenis == "kebun_apel":
			for i in range(-7, 8):
				for r in 7:
					var pos: Vector3 = q.pos - q.arah * (q.uk.y * 0.5 + 3.0 + r * 5.0) + q.kiri * (i * 5.0)
					pos += Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
					if _bebas(pos, 2.0):
						pos.y = p.h_di(pos.x, pos.z) - 0.05
						tanam("apel", _acak(pos, 0.85, 1.15), _rona(0.1))
						_dekat(n, pos, 3.6)
			for i in 4:      # beberapa pohon berbuah di tepi halaman supaya terlihat jelas
				var pos: Vector3 = q.pos + q.kiri * (q.uk.x * 0.5 - 1.5) * (1.0 if i < 2 else -1.0) - q.arah * (2.0 + (i % 2) * 5.5)
				tanam("apel", _acak(pos, 0.9, 1.1), _rona(0.08))
		if jenis == "kebun_sayur":
			for i in range(-26, 27):
				for r in 17:
					var pos: Vector3 = q.pos - q.arah * (q.uk.y * 0.5 + 2.0 + r * 1.3) + q.kiri * (i * 0.8)
					if _bebas(pos, 1.0) and p.di_teras(pos.x, pos.z) < 0.0:
						pos.y = p.h_di(pos.x, pos.z) - 0.02
						tanam("sayur", _acak(pos, 0.7, 1.05), [Color(1.0, 1.2, 0.8), Color(0.85, 1.05, 0.9), Color(1.2, 1.2, 0.7)][(r / 3) % 3])
	for i in 6200:
		var x := rng.randf_range(b[0] + 8, b[2] - 8)
		var z := rng.randf_range(b[1] + 8, b[3] - 8)
		if p.di_teras(x, z) >= 0.0 or p.jarak_sungai(x, z) < 1.5:
			continue
		var dj: float = p.dekat_jalan(x, z)[0]
		var y: float = p.h_di(x, z)
		var pos: Vector3 = Vector3(x, y - 0.1, z)
		if p.normal_di(x, z).y < 0.58 or not _bebas(pos, 3.4):
			continue
		var hutan := smoothstep(0.0, 0.28, p.noise.get_noise_2d(x * 2.2 + 300, z * 2.2)) * smoothstep(8.0, 26.0, y)
		var tepi := maxf(maxf(b[0] + 100 - x, x - b[2] + 100), maxf(b[1] + 100 - z, z - b[3] + 100))
		hutan = maxf(hutan, smoothstep(0.0, 60.0, tepi) * 0.85)
		var r := rng.randf()
		if r < (0.13 if y > 16.0 or dj > 90.0 else 0.24) + hutan * 0.55:
			var k := rng.randf()
			var jn := "pohon_a" if k < 0.34 else ("pohon_b" if k < 0.66 else "pohon_c")
			if tepi < 40.0 and y < 16.0:
				k = rng.randf()
				jn = "kelapa" if k < 0.34 else ("mangga" if k < 0.62 else ("bambu" if k < 0.76 else jn))
			if (dj < p.jalur.lebar * 0.5 + 2.7 and jn != "kelapa") or _dekat(n, pos, 4.0):
				continue
			tanam(jn, _acak(pos, 0.75, 1.25), _rona())
		elif r < 0.25 + hutan * 0.6 and y < 22.0 and dj < 90.0 and rng.randf() < 0.30:
			for k in rng.randi_range(1, 3):
				var q := pos + Vector3(rng.randf_range(-2.4, 2.4), 0, rng.randf_range(-2.4, 2.4))
				if _bebas(q, 2.5):
					q.y = p.h_di(q.x, q.z) - 0.1
					tanam("pisang", _acak(q, 0.75, 1.1, 0.10), _rona(0.1))
		elif r < 0.62 and dj < 120.0:
			tanam("kembang" if rng.randf() < 0.12 else "semak", _acak(pos, 0.6, 1.5), _rona(0.2))
		elif r > 0.985:
			_batu.append(_acak(pos, 0.5, 1.8, 0.4))
	for i in 70:      # tepi telaga: kelapa, semak, dan gelagah
		var a := TAU * i / 70.0
		var rt: float = p.spek.air.telaga[2] * rng.randf_range(0.7, 1.5)
		var pos: Vector3 = Vector3(p.spek.air.telaga[0] + cos(a) * rt, 0, p.spek.air.telaga[1] + sin(a) * rt)
		var d: float = p.jarak_sungai(pos.x, pos.z)
		if d > 6.0 and d < 26.0 and _bebas(pos, 3.0) and not _dekat(n, pos, 4.0):
			pos.y = p.h_di(pos.x, pos.z) - 0.1
			tanam("kelapa" if rng.randf() < 0.6 else "semak", _acak(pos, 0.8, 1.15), _rona(0.1))
	for i in 1500:
		var a := rng.randf() * TAU
		var pos: Vector3 = Vector3(p.spek.air.telaga[0] + cos(a) * rng.randf_range(34, 66), 0, p.spek.air.telaga[1] + sin(a) * rng.randf_range(34, 66))
		var d: float = p.jarak_sungai(pos.x, pos.z)
		if d > -1.0 and d < 3.5 and p.noise.get_noise_2d(pos.x * 9.0, pos.z * 9.0) > -0.05:
			pos.y = p.h_di(pos.x, pos.z) - 0.05
			tanam("rumput", _acak(pos, 1.2, 2.2), Color(1.0, 1.1, 0.8))


var _batu: Array[Transform3D] = []


func _dekat(n: Dictionary, pos: Vector3, r: float) -> bool:
	var k := Vector2i(floori(pos.x / 4.0), floori(pos.z / 4.0))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q: Vector3 in n.get(k + Vector2i(dx, dz), []):
				if q.distance_to(pos) < r:
					return true
	if not n.has(k):
		n[k] = []
	n[k].append(pos)
	return false


func _sawah() -> void:
	var t: Dictionary = p.spek.teras
	for k in int(t.jumlah):
		var lev: float = t.atas - k * float(t.turun)
		var x: float = t.x0 + 1.0
		while x < t.x1 - 1.0:
			var z: float = p._teras_z(k, x) + 0.7
			var zb: float = p._teras_z(k + 1, x) - 1.5
			var air: bool = p.petak_air(k, x)
			var kuning := (k * 5 + int(floorf((x + 200.0) / 36.0))) % 4 == 1
			while z < zb:
				if not air or rng.randf() < 0.7:
					var tt := _acak(Vector3(x + rng.randf_range(-0.12, 0.12), lev + 0.02, z + rng.randf_range(-0.1, 0.1)), 0.85, 1.1, 0.03)
					if air:
						tt.basis = tt.basis.scaled(Vector3(0.32, 0.40, 0.32))
					tanam("padi_tua" if kuning and not air else "padi", tt, Color(1.0, 1.12, 0.8) * rng.randf_range(0.92, 1.1))
				z += 1.0 if not air else 1.35
			x += 1.3 if not air else 1.6


## Rumput: rapat di bahu jalan, menipis menjauh; warnanya mendekati tanah berumput.
func _rumput() -> void:
	for ji in p.cabang.size() + 1:
		var j = p.jalan_ke(ji)
		var i := 2.0
		while i < j.panjang:
			var c: Vector3 = j.di(i)
			var a: Vector3 = j.arah(i)
			var k := Vector3(-a.z, 0, a.x).normalized()
			for q in 13:
				var sisi := 1.0 if q % 2 == 0 else -1.0
				var pos: Vector3 = c + k * sisi * (j.lebar * 0.5 + 1.25 + pow(rng.randf(), 1.9) * 17.0) + a * rng.randf_range(-1, 1)
				if p.di_teras(pos.x, pos.z) >= 0.0 or p.jarak_sungai(pos.x, pos.z) < 0.6 or p.dari_tepi(pos.x, pos.z) < 1.1 or p.jurang(pos.x, pos.z)[1] < 11.0 or _di_muka(pos, -1.6):
					continue
				pos.y = p.h_di(pos.x, pos.z) - 0.04
				var w := _rona(0.14) * 1.12
				tanam("bunga" if rng.randf() < 0.07 else "rumput", _acak(pos, 0.55, 1.15), w)
			i += 2.0


# --- Menulis petak ------------------------------------------------------------------------------------

func _tanam_ke_petak(e: Array) -> void:
	var jenis: String = e[0]
	var t: Transform3D = e[1]
	_hitung[jenis] = int(_hitung.get(jenis, 0)) + 1
	if not _larik.has(jenis):
		_larik[jenis] = tb.bentuk(jenis).surface_get_arrays(0)
	var a: Array = _larik[jenis]
	var s: Dictionary = _sel("rendah" if jenis in RENDAH else "dekat", t.origin)
	var o: int = s.v.size()
	var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var an: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ac: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var w: Color = e[2]
	var nb := t.basis.orthonormalized()
	s.v.append_array(t * av)
	s.n.append_array(Transform3D(nb, Vector3.ZERO) * an)
	for i in ac.size():
		var c := ac[i]
		s.c.append(Color(minf(c.r * w.r * 0.62, 1.0), minf(c.g * w.g * 0.62, 1.0), minf(c.b * w.b * 0.62, 1.0), minf(c.a * 0.7, 1.0)))
	s.u.append_array(a[Mesh.ARRAY_TEX_UV])
	for i: int in a[Mesh.ARRAY_INDEX]:
		s.i.append(o + i)
	if Tumbuh.JAUH.has(jenis):
		var j: Array = Tumbuh.JAUH[jenis]
		var q: Dictionary = _sel("jauh", t.origin)
		o = q.v.size()
		var sk := t.basis.get_scale()
		for k in 4:
			var kx := -0.5 if k in [0, 3] else 0.5
			var ky := 0.0 if k < 2 else 1.0
			q.v.append(t.origin)
			q.n.append(Vector3.UP)
			q.c.append(Color(minf(w.r * 0.62, 1.0), minf(w.g * 0.62, 1.0), minf(w.b * 0.62, 1.0)))
			q.u.append(Vector2((j[0] + 0.5 + kx * 0.98) / 8.0, 1.0 - ky * 0.995))
			q.w.append(Vector2(kx * j[1] * sk.x, ky * j[2] * sk.y))
		for k in [0, 1, 2, 0, 2, 3]:
			q.i.append(o + k)
		if p.dekat_jalan(t.origin.x, t.origin.z)[0] < 24.0 and jenis != "pisang":
			_tiang(t.origin, 0.12 if jenis == "apel" else (0.6 if jenis == "bambu" else 0.22))


func _tulis() -> void:
	for t in _batu:
		taruh("batu_alam", t, "besar", "")
		_tiang(t.origin, 0.5 * t.basis.get_scale().x)
	var daun: ShaderMaterial = p.mat_shader("daun", {"gambar": "flora"})
	daun.resource_name = "daun_dekat"
	var rendah: ShaderMaterial = daun.duplicate()
	rendah.resource_name = "daun_rendah"
	var jauh: ShaderMaterial = p.mat_shader("pohon_jauh", {"gambar": "pohon_jauh"})
	jauh.resource_name = "pohon_jauh"
	var bh := {"dekat": daun, "rendah": rendah, "jauh": jauh}
	for kel: String in _petak:
		var ind := Node3D.new()
		ind.name = kel.capitalize()
		p.tambah(ind)
		var tri := 0
		for k: Vector2i in _petak[kel]:
			var s = _petak[kel][k]
			var m: ArrayMesh
			if s is Dictionary:
				if s.v.is_empty():
					continue
				var a := []
				a.resize(Mesh.ARRAY_MAX)
				a[Mesh.ARRAY_VERTEX] = s.v
				a[Mesh.ARRAY_NORMAL] = s.n
				a[Mesh.ARRAY_COLOR] = s.c
				a[Mesh.ARRAY_TEX_UV] = s.u
				if not s.w.is_empty():
					a[Mesh.ARRAY_TEX_UV2] = s.w
				a[Mesh.ARRAY_INDEX] = s.i
				m = ArrayMesh.new()
				m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
				m.surface_set_material(0, bh[kel])
				tri += s.i.size() / 3
			else:
				if s.kosong():
					continue
				tri += s.ix.size() / 3
				m = s.jadi({}, null, true)
			var mi := MeshInstance3D.new()
			mi.mesh = m
			mi.name = "%s_%d_%d" % [kel, k.x + 20, k.y + 20]
			mi.set_meta("kel", kel)
			if kel == "jauh":
				mi.extra_cull_margin = 9.0
			if kel in ["rumah", "rumahj"]:      # kotak batas sama supaya pergantian jauh-dekat tepat
				mi.custom_aabb = AABB(Vector3(k.x * _uk_rumah() - 6.0, _dasar_y(k), k.y * _uk_rumah() - 6.0), Vector3(_uk_rumah() + 12.0, 40.0, _uk_rumah() + 12.0))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if kel in ["besar", "dekat", "rumah"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p.tambah(mi, ind)
		print("  petak %s: %d mesh, %d segitiga" % [kel, _petak[kel].size(), tri])


func _tiang(o: Vector3, r: float) -> void:
	var h := Vector3.UP * 3.0
	for i in 4:
		var a := TAU * i / 4.0
		var b := TAU * (i + 1) / 4.0
		var u := o + Vector3(cos(a) * r, -0.3, sin(a) * r)
		var v := o + Vector3(cos(b) * r, -0.3, sin(b) * r)
		_tiang_f.append_array([u, v, v + h, u, v + h, u + h])


func _batas() -> void:
	var b: Array = p.spek.batas
	var f := PackedVector3Array()
	var q := [Vector3(b[0] + 6, -20, b[1] + 6), Vector3(b[2] - 6, -20, b[1] + 6), Vector3(b[2] - 6, -20, b[3] - 6), Vector3(b[0] + 6, -20, b[3] - 6)]
	var h := Vector3.UP * 240.0
	for i in 4:
		var u: Vector3 = q[i]
		var v: Vector3 = q[(i + 1) % 4]
		f.append_array([u, v, v + h, u, v + h, u + h])
	p._tabrakan(f, "beton")


## Dasar kotak batas petak rumah: sama untuk versi dekat dan jauh.
func _dasar_y(k: Vector2i) -> float:
	var u := _uk_rumah()
	return minf(p.h_di(k.x * u + u * 0.5, k.y * u + u * 0.5), minf(p.h_di(k.x * u, k.y * u), p.h_di(k.x * u + u, k.y * u + u))) - 8.0


func _uk_rumah() -> float:
	return p.spek.get("petak", {}).get("rumah", PETAK.rumah)
