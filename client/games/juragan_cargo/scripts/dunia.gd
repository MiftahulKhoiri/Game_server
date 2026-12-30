extends Node3D
## Dunia satu peta: adegan peta hasil bangun_peta.gd + jaringan jalan + suasana + lampu malam + tingkat grafis.

const Jalur := preload("res://games/juragan_cargo/scripts/jalur.gd")
const Suasana := preload("res://games/juragan_cargo/scripts/suasana.gd")
const D := "res://games/juragan_cargo/"
# jarak tampil per kelompok petak (m) untuk grafis hemat, seimbang, tinggi
const JAUH := {"besar": [185.0, 290.0, 520.0], "kecil": [72.0, 115.0, 230.0], "rendah": [56.0, 78.0, 115.0]}
const RUMAH := [62.0, 105.0, 170.0]     # di luar ini rumah dan ruko memakai bentuk sederhana
const POHON := [35.0, 66.0, 110.0]       # di luar ini pohon menjadi papan
const MEDAN := [130.0, 190.0, 260.0]

var id := ""
var info: Dictionary
var jalur := Jalur.new()                 # jalan utama melingkar
var jalan: Array = []                    # [jalan utama, cabang 1, ...]
var suasana: Node3D
var peta: Node3D
var lampu_jalan: Array[Vector3] = []
var _bola: Array[OmniLight3D] = []
var _pendar: MultiMeshInstance3D
var _t := 0.0
var _bahan: Dictionary = {}              # nama -> ShaderMaterial
var _mutu := -1


func muat(id_peta: String) -> void:
	id = id_peta
	info = JSON.parse_string(FileAccess.get_file_as_string(D + "peta/%s/jalur.json" % id))
	jalur.muat(info)
	jalan = [jalur]
	for c: Dictionary in info.get("cabang", []):
		var j := Jalur.new()
		j.muat(c)
		jalan.append(j)
	peta = (load(D + "peta/%s/dunia.scn" % id) as PackedScene).instantiate()
	add_child(peta)
	suasana = Suasana.new()
	add_child(suasana)
	for mi: MeshInstance3D in peta.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as ShaderMaterial
			if m != null and not _bahan.has(m.resource_name):
				_bahan[m.resource_name] = m
	for n in ["medan", "jalan_aspal", "jalan_tanah", "jalan_cabang", "gabung", "jalan_kota"]:
		if _bahan.has(n):
			suasana.bahan_basah.append(_bahan[n])
	for n in ["air", "laut"]:
		if _bahan.has(n):
			suasana.bahan_air.append(_bahan[n])
	suasana.wajah = info.get("wajah", {})
	for l: Array in info.get("lampu", []):
		lampu_jalan.append(Vector3(l[0], l[1], l[2]))
	if _bahan.has("air_terjun"):
		suasana.bahan_terjun = _bahan.air_terjun
	suasana.malam_berubah.connect(_malam)
	suasana.terapkan()
	_malam(suasana.malam)


func _malam(m: bool) -> void:
	if _bahan.has("gabung"):
		_bahan.gabung.set_shader_parameter("malam", 1.0 if m else 0.0)
	if m and _bola.is_empty() and not lampu_jalan.is_empty():
		for i in 4:
			var o := OmniLight3D.new()
			o.light_color = Color("ffd29a")
			o.light_energy = 6.5
			o.omni_range = 16.0
			o.omni_attenuation = 0.8
			o.shadow_enabled = false
			add_child(o)
			_bola.append(o)
	if m and _pendar == null and not lampu_jalan.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var q := QuadMesh.new()
		q.size = Vector2(1.7, 1.7)
		mm.mesh = q
		mm.instance_count = lampu_jalan.size()
		for i in lampu_jalan.size():
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, lampu_jalan[i] + Vector3.UP * 0.3))
		_pendar = MultiMeshInstance3D.new()
		_pendar.multimesh = mm
		var pm := ShaderMaterial.new()
		pm.shader = load(D + "shader/pendar.gdshader")
		_pendar.material_override = pm
		_pendar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pendar)
	if _pendar != null:
		_pendar.visible = m
	for i in _bola.size():
		_bola[i].visible = m and (i < 2 or _mutu > 0)


## Lampu jalan nyata hanya yang terdekat (hemat untuk HP).
func _process(dt: float) -> void:
	_t += dt
	if _t < 0.4 or _bola.is_empty() or not _bola[0].visible:
		return
	_t = 0.0
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var p := k.global_position - k.global_transform.basis.z * 14.0
	var urut := lampu_jalan.duplicate()
	urut.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(p) < b.distance_squared_to(p))
	for i in _bola.size():
		if i < urut.size():
			_bola[i].global_position = urut[i]


## Jalan memutar lain yang juga ramai (kota): [[jalan, jumlah kendaraan], ...]
func lalu_lain(kali: float) -> Array:
	var o := []
	for i in range(1, jalan.size()):
		if jalan[i].tutup:
			o.append([jalan[i], int(6 * kali)])
	return o


func tempat(idt: String) -> Dictionary:
	return info.tempat.get(idt, {})


func pos_tempat(idt: String) -> Vector3:
	var t := tempat(idt)
	return Vector3(t.pos[0], t.pos[1], t.pos[2])


## Jalan tempat suatu titik berada: [indeks jalan, s, jarak dari tengah]. lalu = hasil sebelumnya (pencarian murah).
func cari_jalan(p: Vector3, lama: Array = []) -> Array:
	var best := []
	for i in jalan.size():
		var j = jalan[i]
		var s: float = j.terdekat(p, lama[1] if not lama.is_empty() and lama[0] == i else -1.0)
		var d: float = j.jarak_ke(p, s) + maxf(0.0, absf(j.di(s).y - p.y) - 2.5) * 2.0      # jalan layang: pilih yang setinggi kendaraan
		if i > 0 and not j.tutup and (s < 6.0 or (j.tembus and s > j.panjang - 6.0)):
			d += 4.0             # di mulut simpang jalan utama didahulukan
		if best.is_empty() or d < best[2] - (1.5 if not lama.is_empty() and lama[0] != i else 0.0):
			best = [i, s, d]
	return best


## Titik parkir di lapak (dekat sisi jalan) dan arah hadap kendaraan sejajar jalan.
func parkir(idt: String) -> Transform3D:
	var t := tempat(idt)
	var a := Vector3(t.arah[0], 0, t.arah[1])
	var p := pos_tempat(idt) + a * (float(t.uk[1]) * 0.5 - 4.2)
	var maju: Vector3 = jalan[int(t.jalan)].arah(t.s)
	maju.y = 0
	return Transform3D(Basis.looking_at(maju.normalized() * (1.0 if t.sisi < 0 else -1.0), Vector3.UP), p)


## Titik mulai: di halaman garasi, menghadap jalan.
func awal() -> Transform3D:
	var t := tempat(info.awal)
	var a := Vector3(t.arah[0], 0, t.arah[1])
	return Transform3D(Basis.looking_at(a, Vector3.UP), pos_tempat(info.awal) + a * (float(t.uk[1]) * 0.5 - 8.0))


## Jarak pohon berganti papan; di pantai kelapanya sangat banyak sehingga lebih dekat untuk grafis hemat.
func _pohon() -> float:
	return POHON[_mutu] - (7.0 if id == "pantai" and _mutu == 0 else (18.0 if id != "desa" and _mutu == 1 else 0.0))


## Kota sangat padat: rumah lebih cepat berganti bentuk sederhana.
func _rumah() -> float:
	return RUMAH[_mutu] - ([10.0, 33.0, 40.0][_mutu] if id == "kota" else 0.0)


func grafis(mutu: int) -> void:     # 0 hemat, 1 seimbang, 2 tinggi
	_mutu = clampi(mutu, 0, 2)
	var m: DirectionalLight3D = suasana.matahari
	m.shadow_enabled = _mutu > 0
	m.directional_shadow_max_distance = 34.0 if _mutu == 1 else 80.0
	suasana.jarak_kabut = [1.3, 1.12, 1.0][_mutu]
	for n in {"medan": "medan", "jalan_aspal": "jalan", "jalan_tanah": "jalan_tanah", "jalan_cabang": "jalan_tanah"}:
		if _bahan.has(n):
			var f: String = "jalan" if n == "jalan_aspal" else ("jalan_tanah" if n.begins_with("jalan") else n)
			_bahan[n].shader = load(D + "shader/%s%s.gdshader" % [f, "_ringan" if _mutu == 0 else ""])
	for n in ["daun_dekat", "daun_rendah"]:
		if _bahan.has(n):
			_bahan[n].shader = load(D + ("shader/daun_halus.gdshader" if _mutu == 2 else "shader/daun.gdshader"))
	for n in ["daun_dekat", "pohon_jauh"]:
		if _bahan.has(n):
			_bahan[n].set_shader_parameter("batas", _pohon())
	for mi: GeometryInstance3D in peta.find_children("*", "GeometryInstance3D", true, false):
		var k: String = mi.get_meta("kel", "")
		if JAUH.has(k):
			mi.visibility_range_end = JAUH[k][_mutu] + (15.0 if id == "kota" and k == "besar" else 0.0)
		elif k == "rumah":
			mi.visibility_range_end = _rumah()
		elif k == "rumahj":
			mi.visibility_range_begin = _rumah()
			mi.visibility_range_end = JAUH.besar[_mutu] + (40.0 if _mutu == 0 else 0.0)
		elif k == "dekat":
			mi.visibility_range_end = _pohon() + {"pantai": 33.0, "kota": 44.0}.get(id, 54.0)
		elif k == "medan_dekat":
			mi.visibility_range_end = MEDAN[_mutu]
		elif k == "medan_jauh":
			mi.visibility_range_begin = MEDAN[_mutu]
	suasana.terapkan()
