extends Node3D
## Lampu lalu lintas: tiap simpang bergantian hijau untuk dua jalan yang berpotongan. Dipatuhi lalu_lintas.gd;
## pemain yang menerobos hanya ditegur ringan (permainan.gd).

const HIJAU := 11.0
const KUNING := 2.5
const JEDA := 1.8
const PUTARAN := 2.0 * (HIJAU + KUNING + JEDA)
const WARNA := [Color(1.0, 0.10, 0.05), Color(1.0, 0.72, 0.05), Color(0.15, 1.0, 0.30)]
const PADAM := [Color(0.10, 0.02, 0.02), Color(0.10, 0.07, 0.02), Color(0.02, 0.09, 0.03)]

var simpang: Array = []              # [{"j": [a, b], "s": [sa, sb], "muka": [jarak garis henti a, b], "geser": detik}]
var jalan: Array = []
var _t := 0.0
var _mm: MultiMesh
var _lampu: Array = []               # [nomor simpang, sisi (0/1)] tiap tiang; tiga bola per tiang
var _lalu: Array = []


func siapkan(dunia: Node3D) -> void:
	jalan = dunia.jalan
	simpang = dunia.info.get("lampu_lalin", [])
	_lampu.clear()
	_lalu.clear()
	var tiang: Array = []
	for i in simpang.size():
		_lalu.append([-1, -1])
		for t: Array in simpang[i].tiang:      # [x, y, z, yaw, sisi]
			_lampu.append([i, int(t[4])])
			tiang.append(t)
	var q := SphereMesh.new()
	q.radius = 0.19
	q.height = 0.38
	q.radial_segments = 10
	q.rings = 5
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = q
	_mm.instance_count = tiang.size() * 3
	for i in tiang.size():
		var t: Array = tiang[i]
		var b := Basis(Vector3.UP, t[3])
		for k in 3:
			_mm.set_instance_transform(i * 3 + k, Transform3D(b.scaled_local(Vector3(1, 1, 0.5)), Vector3(t[0], t[1] + 0.42 - k * 0.42, t[2]) - b.z * 0.17))
			_mm.set_instance_color(i * 3 + k, PADAM[k])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 200.0
	mi.custom_aabb = AABB(Vector3(-600, -20, -600), Vector3(1200, 80, 1200))
	add_child(mi)
	_warnai()


## 0 merah, 1 kuning, 2 hijau untuk sisi (0/1) simpang i.
func keadaan(i: int, sisi: int) -> int:
	var t := fposmod(_t + float(simpang[i].geser) + (PUTARAN * 0.5 if sisi == 1 else 0.0), PUTARAN)
	return 2 if t < HIJAU else (1 if t < HIJAU + KUNING else 0)


func _physics_process(dt: float) -> void:
	_t += dt
	_warnai()


func _warnai() -> void:
	for i in simpang.size():
		for s in 2:
			var k := keadaan(i, s)
			if _lalu[i][s] == k:
				continue
			_lalu[i][s] = k
			for n in _lampu.size():
				if _lampu[n][0] == i and _lampu[n][1] == s:
					for w in 3:
						_mm.set_instance_color(n * 3 + w, WARNA[w] if w == k else PADAM[w])


## Jarak dari s ke garis henti yang harus dipatuhi (999 = jalan terus). ruang = jarak ke ekor kendaraan di depan.
func henti(nj: int, s: float, arah: int, v: float, ruang: float) -> float:
	for i in simpang.size():
		var p: Dictionary = simpang[i]
		for sisi in 2:
			if int(p.j[sisi]) != nj:
				continue
			var d: float = jalan[nj].beda(s, p.s[sisi]) * arah - float(p.muka[sisi])
			if d < -1.0 or d > 60.0:
				continue
			var k := keadaan(i, sisi)
			if k == 0 or (k == 1 and d > v * v / 7.0) or ruang < d + float(p.muka[sisi]) * 2.0 + 2.0:
				return maxf(d, 0.0) if d > 0.6 or v < 1.0 or k == 0 else 999.0
	return 999.0


## Simpang yang garis hentinya baru saja dilewati saat merah, -1 bila tidak ada. Dipanggil dengan s lalu dan sekarang.
func terobos(nj: int, s0: float, s1: float) -> int:
	var g: float = jalan[nj].beda(s0, s1)
	if absf(g) < 0.05 or absf(g) > 12.0:
		return -1
	var arah := signf(g)
	for i in simpang.size():
		for sisi in 2:
			if int(simpang[i].j[sisi]) != nj or keadaan(i, sisi) != 0:
				continue
			var m: float = simpang[i].muka[sisi]
			var a: float = jalan[nj].beda(s0, simpang[i].s[sisi]) * arah - m
			var b: float = jalan[nj].beda(s1, simpang[i].s[sisi]) * arah - m
			if a > 0.0 and b <= 0.0 and a < 13.0:
				return i
	return -1
