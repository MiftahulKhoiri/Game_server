extends Node3D
## Lalu lintas pelan: kendaraan mengikuti lajur melingkar, menjaga jarak (model IDM), mematuhi lampu merah, dan SELALU
## mengalah pada pejalan kaki: melambat bila pemain dekat lajurnya, berhenti bila pemain di depan, tidak pernah menabrak.

const Bahan := preload("res://games/education_smp/scripts/dunia/bahan.gd")
const J := "res://games/education_smp/assets/dunia/model/"
# panjang depan/belakang, lebar, tinggi, poros, jari roda, laju maks (m/s)
const JENIS := {
	"hatch": {"depan": 1.95, "belakang": 1.9, "lebar": 1.72, "tinggi": 1.5, "poros": [-1.20, 1.24], "x": 0.74, "r": 0.29, "maks": 8.5},
	"minibus": {"depan": 2.05, "belakang": 1.95, "lebar": 1.68, "tinggi": 1.95, "poros": [-1.32, 1.28], "x": 0.72, "r": 0.29, "maks": 7.8},
	"truk": {"depan": 2.75, "belakang": 2.9, "lebar": 2.05, "tinggi": 2.65, "poros": [-2.02, 1.75], "x": 0.82, "r": 0.40, "maks": 6.8},
	"sepedamotor": {"depan": 0.95, "belakang": 0.95, "lebar": 0.62, "tinggi": 1.75, "poros": [-0.62, 0.62], "x": 0.0, "r": 0.29, "maks": 8.0},
}
const WARNA := ["d8d8d4", "1c1d20", "8a1410", "23446e", "9a9c9e", "2f5a3a", "c8a028", "5a5048"]

var jalur
var semua: Array = []                # semua jalan yang dilalui kendaraan ini (jalan memutar)
var jauh := 170.0
var lampu = null                     # lampu_lalin.gd (peta kota)
var _sp: Dictionary = {}             # nomor jalan -> s pemain
var mobil: Array[Dictionary] = []
signal klakson(tempat: Vector3)
var pemain: CharacterBody3D
var s_pemain := 0.0
var malam := false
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
	var bh := Bahan.gabung()
	bh.set_shader_parameter("cat", warna)
	var bodi := MeshInstance3D.new()
	bodi.mesh = load(J + jn + "_bodi.res")
	bodi.material_override = bh
	bodi.visibility_range_end = jauh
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
	(bs.material_override as ShaderMaterial).shader = preload("res://games/education_smp/assets/dunia/shader/bayang.gdshader")
	bs.position = Vector3(0, 0.03, (d.belakang - d.depan) * 0.5)
	bs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bs.visibility_range_end = 90.0
	b.add_child(bs)
	add_child(b)
	mobil.append({"nj": nj, "j": semua[nj], "badan": b, "d": d, "s": s, "arah": arah, "v": 6.0, "maks": d.maks * _rng.randf_range(0.88, 1.08), "geser": 0.0,
		"tunggu": 0.0, "roda": roda, "bahan": bh, "putar": 0.0, "tempuh": 0.0, "rem": false, "lampu": PackedFloat32Array()})
	_letak(mobil[-1], 0.0)


func _physics_process(dt: float) -> void:
	if jalur == null:
		return
	var ada_p := pemain != null
	var pmn: Array = []                  # per jalan: [s, geser, laju, ada]
	for nj in (semua.size() if ada_p else 0):
		var ja = semua[nj]
		var sq: float = ja.terdekat(pemain.global_position, _sp.get(nj, -1.0))
		if ja.di(sq).distance_to(pemain.global_position) > 30.0:
			sq = ja.terdekat(pemain.global_position)
		_sp[nj] = sq
		var a: Vector3 = ja.arah(sq)
		var o: Vector3 = pemain.global_position - ja.di(sq)
		var kn := Vector3(-a.z, 0, a.x).normalized()
		pmn.append([sq, o.dot(kn), pemain.velocity.dot(a), absf(o.y) < 3.0, pemain.velocity.dot(kn)])      # geser + = kanan arah s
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
		var pusat: float = -arah * jl.geser_lajur(m.s)
		var v_batas := 99.0
		if ada_p:
			var g: float = jl.beda(m.s, sp) * arah
			var lj: float = pmn[m.nj][4]
			var lebar: float = float(m.d.lebar) * 0.5
			var sisi := absf(lat - pusat) - lebar                       # jarak pemain dari badan kendaraan (samping)
			var nanti := absf(lat + lj * 1.3 - pusat) - lebar            # 1,3 detik lagi
			if g > -float(m.d.belakang) - 0.6:
				var depan := g - float(m.d.depan)
				if sisi < 0.95 or (nanti < 0.8 and depan < 26.0):
					if depan < jarak - 2.4:
						jarak = maxf(depan - 2.4, 0.0)
						v_dpn = 0.0
						hadang_p = true
				if sisi < 5.0 and depan < 24.0:      # siap berhenti kapan pun
					v_batas = 2.4 + maxf(0.0, sisi - 0.9) * 0.7 + maxf(0.0, depan) * 0.12
				if sisi < 0.75 and depan < 2.0:
					v_batas = 0.0
		if lampu != null:      # garis henti di lampu merah; jangan masuk simpang bila di seberang masih penuh
			var g: float = lampu.henti(m.nj, m.s, arah, m.v, jarak + float(m.d.depan)) - float(m.d.depan)
			if g < jarak:
				jarak = maxf(g, 0.0)
				v_dpn = 0.0
				hadang_p = false
		for h: Array in (rintangan if m.nj == 0 else []):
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
		v0 = minf(v0, maxf(v_batas, 0.01))
		var v: float = m.v
		var ingin := 2.6 + maxf(0.0, v * 1.25 + v * (v - v_dpn) / (2.0 * sqrt(1.5 * 2.6)))
		var a: float = 1.5 * (1.0 - pow(v / maxf(v0, 0.5), 4.0) - (pow(ingin / maxf(jarak, 0.3), 2.0) if jarak < 80.0 else 0.0))
		a = clampf(a, -9.0, 1.3)
		m.rem = a < -0.8
		m.v = maxf(0.0, v + a * dt)
		m.v = minf(m.v, maxf(v_batas, v - 11.0 * dt))
		if jarak < 0.3 or v_batas <= 0.0:
			m.v = 0.0
		if hadang_p and m.v < 0.2:      # membunyikan klakson pelan sekali-sekali, tetap menunggu
			m.tunggu += dt
			if m.tunggu > 5.0:
				m.tunggu = -7.0
				klakson.emit(m.badan.global_position)
		else:
			m.tunggu = move_toward(m.tunggu, 0.0, dt)
		m.s = fposmod(m.s + m.v * dt * arah, jl.panjang)
		m.tempuh += m.v * dt
		_letak(m, dt)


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
