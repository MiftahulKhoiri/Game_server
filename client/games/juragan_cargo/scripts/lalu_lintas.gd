extends Node3D
## Lalu lintas sederhana: kendaraan mengikuti lajur melingkar, menjaga jarak (model IDM), menyalip pelan bila
## pemain berhenti di lajurnya, dan tidak pernah menumpuk.

const Gabung := preload("res://games/juragan_cargo/scripts/gabung.gd")
const J := "res://games/juragan_cargo/assets/model/"
# panjang depan/belakang, lebar, tinggi, poros, jari roda, laju maks (m/s)
const JENIS := {
	"hatch": {"depan": 1.95, "belakang": 1.9, "lebar": 1.72, "tinggi": 1.5, "poros": [-1.20, 1.24], "x": 0.74, "r": 0.29, "maks": 13.5},
	"minibus": {"depan": 2.05, "belakang": 1.95, "lebar": 1.68, "tinggi": 1.95, "poros": [-1.32, 1.28], "x": 0.72, "r": 0.29, "maks": 11.5},
	"truk": {"depan": 2.75, "belakang": 2.9, "lebar": 2.05, "tinggi": 2.65, "poros": [-2.02, 1.75], "x": 0.82, "r": 0.40, "maks": 9.0},
	"sepedamotor": {"depan": 0.95, "belakang": 0.95, "lebar": 0.62, "tinggi": 1.75, "poros": [-0.62, 0.62], "x": 0.0, "r": 0.29, "maks": 12.5},
}
const WARNA := ["d8d8d4", "1c1d20", "8a1410", "23446e", "9a9c9e", "2f5a3a", "c8a028", "5a5048"]

var jalur
var semua: Array = []                # semua jalan yang dilalui kendaraan ini (jalan memutar)
var lampu = null                     # lampu_lalin.gd (peta kota)
var _sp: Dictionary = {}             # nomor jalan -> s pemain
var mobil: Array[Dictionary] = []
var pemain: RigidBody3D
var s_pemain := 0.0
var malam := false
var klakson_pemain := 0.0
var campur: Array = []               # urutan jenis kendaraan khas peta
var rintangan: Array = []            # hewan di jalan: [[s, geser lateral], ...]
var _rng := RandomNumberGenerator.new()


func siapkan(j, jumlah: int, bibit := 7, lain := []) -> void:
	jalur = j
	semua = [j]
	_sp.clear()
	_rng.seed = bibit
	for c in get_children():
		c.queue_free()
	mobil.clear()
	var urut := campur if not campur.is_empty() else ["hatch", "minibus", "truk", "hatch", "minibus", "hatch", "truk", "minibus"]
	for i in jumlah:
		var jn: String = urut[i % urut.size()]
		var arah := 1 if i % 2 == 0 else -1
		var s: float = fposmod(jalur.panjang * (i + 0.35) / jumlah + 40.0, jalur.panjang)
		_tambah(jn, s, arah, Color(WARNA[i % WARNA.size()]))
	for e: Array in lain:      # [jalan, jumlah]
		semua.append(e[0])
		for i in int(e[1]):
			var pj: float = e[0].panjang
			_tambah(urut[(i * 3 + 1) % urut.size()], fposmod(pj * (i + 0.6) / int(e[1]) + 25.0, pj), 1 if i % 2 == 0 else -1, Color(WARNA[(i * 3 + 2) % WARNA.size()]), semua.size() - 1)


func _tambah(jn: String, s: float, arah: int, warna: Color, nj := 0) -> void:
	var d: Dictionary = JENIS[jn]
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	b.collision_layer = 2
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(d.lebar, d.tinggi - 0.35, d.depan + d.belakang)
	cs.shape = bx
	cs.position = Vector3(0, 0.35 + bx.size.y * 0.5, (d.belakang - d.depan) * 0.5)
	b.add_child(cs)
	var bh := Gabung.baru()
	bh.set_shader_parameter("cat", warna)
	var bodi := MeshInstance3D.new()
	bodi.mesh = load(J + jn + "_bodi.res")
	bodi.material_override = bh
	bodi.visibility_range_end = 240.0
	b.add_child(bodi)
	var mm := MultiMesh.new()      # empat roda = satu gambar
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = load(J + jn + "_roda.res")
	mm.instance_count = 4
	var roda := MultiMeshInstance3D.new()
	roda.multimesh = mm
	roda.material_override = bh
	roda.visibility_range_end = 60.0
	roda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(roda)
	var bs := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(d.lebar * 1.45, (d.depan + d.belakang) * 1.15)
	bs.mesh = q
	bs.material_override = ShaderMaterial.new()
	(bs.material_override as ShaderMaterial).shader = preload("res://games/juragan_cargo/shader/bayang.gdshader")
	bs.position = Vector3(0, 0.03, (d.belakang - d.depan) * 0.5)
	bs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bs.visibility_range_end = 90.0
	b.add_child(bs)
	add_child(b)
	mobil.append({"nj": nj, "j": semua[nj], "badan": b, "d": d, "s": s, "arah": arah, "v": 6.0, "maks": d.maks * _rng.randf_range(0.88, 1.08), "geser": 0.0, "salip": 0.0,
		"tunggu": 0.0, "roda": roda, "bahan": bh, "putar": 0.0, "tempuh": 0.0, "rem": false, "lampu": PackedFloat32Array()})
	_letak(mobil[-1], 0.0)


func _physics_process(dt: float) -> void:
	if jalur == null:
		return
	klakson_pemain = maxf(0.0, klakson_pemain - dt)
	var ada_p := pemain != null
	var pjg_p := 5.0
	var pmn: Array = []                  # per jalan: [s, geser, laju, ada]
	for nj in semua.size() if ada_p else 0:
		var ja = semua[nj]
		var sq: float = ja.terdekat(pemain.global_position, _sp.get(nj, -1.0))
		if ja.di(sq).distance_to(pemain.global_position) > 30.0:
			sq = ja.terdekat(pemain.global_position)
		_sp[nj] = sq
		var a: Vector3 = ja.arah(sq)
		var o: Vector3 = pemain.global_position - ja.di(sq)
		pmn.append([sq, o.dot(Vector3(-a.z, 0, a.x).normalized()), pemain.linear_velocity.dot(a), absf(o.y) < 3.0])      # geser + = kanan arah s
		pjg_p = pemain.data.ukuran[2]
	if ada_p:
		s_pemain = pmn[0][0]
	var ada_semua := ada_p
	for m in mobil:
		var arah: int = m.arah
		var jl = m.j
		var jarak := 999.0
		var lat: float = pmn[m.nj][1] if ada_semua else 0.0
		var vp: float = pmn[m.nj][2] if ada_semua else 0.0
		var sp: float = pmn[m.nj][0] if ada_semua else 0.0
		ada_p = ada_semua and pmn[m.nj][3]
		var v_dpn := 0.0
		var hadang_p := false
		for q in mobil:
			if q == m or q.arah != arah or q.nj != m.nj:
				continue
			var g: float = jl.beda(m.s, q.s) * arah
			if g > 0.0:
				g -= m.d.depan + q.d.belakang
				if g < jarak:
					jarak = g
					v_dpn = q.v
		# lajur kiri arah gerak: posisi lateral pusat lajur
		var pusat: float = -arah * jl.geser_lajur(sp if absf(jl.beda(m.s, sp)) < 40.0 else m.s) + arah * m.geser
		if ada_p and absf(lat - pusat) < 1.95 + (0.25 if m.salip > 0.0 else 0.0):
			var g: float = jl.beda(m.s, sp) * arah
			if g > -1.0:
				g -= m.d.depan + pjg_p * 0.5 + (5.5 if m.salip <= 0.0 else 0.0)      # beri ruang untuk kamera pemain
				if g < jarak:
					jarak = g
					v_dpn = vp * arah
					hadang_p = true
		if lampu != null:      # garis henti di lampu merah; jangan masuk simpang bila di seberang masih penuh
			var g: float = lampu.henti(m.nj, m.s, arah, m.v, jarak + float(m.d.depan)) - float(m.d.depan)
			if g < jarak:
				jarak = maxf(g, 0.0)
				v_dpn = 0.0
				hadang_p = false
		for h: Array in rintangan if m.nj == 0 else []:
			if absf(float(h[1]) - pusat) < 3.4:
				var g: float = jl.beda(m.s, h[0]) * arah - float(m.d.depan) - 2.5
				if g > -4.0 and g < jarak:
					jarak = maxf(g, 0.0)
					v_dpn = 0.0
					hadang_p = false
		# laju aman tikungan
		var v0: float = m.maks
		for d in [5.0, 16.0, 28.0]:
			v0 = minf(v0, sqrt(2.4 / maxf(jl.lengkung(m.s + d * arah, 6.0), 0.004)) + d * 0.06)
		for b: float in jl.bundar:
			if absf(jl.beda(m.s, b)) < 32.0:
				v0 = minf(v0, 4.8)
		if m.salip > 0.0:
			v0 = minf(v0, 5.0)
		var v: float = m.v
		var ingin := 2.6 + maxf(0.0, v * 1.25 + v * (v - v_dpn) / (2.0 * sqrt(1.5 * 2.6)))
		var a: float = 1.5 * (1.0 - pow(v / maxf(v0, 0.5), 4.0) - (pow(ingin / maxf(jarak, 0.3), 2.0) if jarak < 80.0 else 0.0))
		a = clampf(a, -8.0, 1.5)
		m.rem = a < -0.8
		m.v = maxf(0.0, v + a * dt)
		if jarak < 0.4:
			m.v = 0.0
		# menyalip pemain yang berhenti
		if hadang_p and m.v < 0.4 and absf(vp) < 1.0:
			m.tunggu += dt * (2.5 if klakson_pemain > 0.0 else 1.0)
		elif not hadang_p:
			m.tunggu = maxf(0.0, m.tunggu - dt)
		if m.tunggu > 4.0 and m.salip <= 0.0 and _lawan_kosong(m):
			m.salip = 1.0
			m.tunggu = 0.0
		if m.salip > 0.0:
			var lewat: float = jl.beda(sp, m.s) * arah
			if not ada_p or lewat > pjg_p + 5.0 or absf(vp) > 3.0 and lewat > pjg_p:
				m.salip = 0.0
		var g_tuju: float = clampf(lat * arah + jl.geser_lajur(m.s) + 2.6, 0.0, jl.lebar * 0.5 + 0.6) if m.salip > 0.0 else 0.0
		m.geser = move_toward(m.geser, g_tuju, dt * clampf(0.7 + m.v * 0.35, 0.7, 2.2))
		if m.salip > 0.0 and absf(m.geser - g_tuju) > 0.8 and jarak < 3.0:
			m.v = maxf(m.v, 0.9)      # maju pelan sambil bergeser
		m.s = fposmod(m.s + m.v * dt * arah, jl.panjang)
		m.tempuh += m.v * dt
		_letak(m, dt)


## Jalur lawan kosong sepanjang jarak menyalip.
func _lawan_kosong(m: Dictionary) -> bool:
	for q in mobil:
		if q == m or q.nj != m.nj:
			continue
		var g: float = m.j.beda(m.s, q.s) * m.arah
		if q.arah != m.arah and g > -8.0 and g < 60.0:
			return false
		if q.arah == m.arah and q.salip > 0.0 and absf(g) < 30.0:
			return false
	return true


func _letak(m: Dictionary, dt: float) -> void:
	var arah: int = m.arah
	var pd: Array = m.d.poros
	var a: Vector3 = _titik(m.j, m.s - pd[0] * arah, arah, m.geser)
	var b: Vector3 = _titik(m.j, m.s - pd[1] * arah, arah, m.geser)
	var maju := (a - b).normalized()
	var bs := Basis.looking_at(maju, Vector3.UP)
	var t := Transform3D(bs, a + bs.z * -float(pd[0]) + Vector3.UP * 0.03)
	m.badan.global_transform = t
	if dt > 0.0:
		m.putar = fmod(m.putar - m.v * dt / m.d.r, TAU)
		_roda(m)
		var ld := PackedFloat32Array([3.0 if malam else 0.0, 0.0, 3.0 if m.rem else (0.8 if malam else 0.0), 0.0, 0.0, 0.0])
		if ld != m.lampu:
			m.lampu = ld
			m.bahan.set_shader_parameter("lampu", ld)
	else:
		_roda(m)


func _roda(m: Dictionary) -> void:
	var i := 0
	for z in m.d.poros:
		for x in [-1.0, 1.0]:
			m.roda.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, m.putar) * Basis(Vector3.UP, PI if x < 0 else 0.0), Vector3(x * m.d.x, m.d.r, z)))
			i += 1


func _titik(j, s: float, arah: int, geser: float) -> Vector3:
	var t: Vector3 = j.arah(s) * float(arah)
	return j.di(s) + Vector3(t.z, 0, -t.x).normalized() * (j.geser_lajur(s) - geser)
