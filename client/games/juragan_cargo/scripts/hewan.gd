extends Node3D
## Hewan desa: sapi dan kambing merumput, kawanan menyeberang di tempat tertentu, ayam di halaman, burung terbang/hinggap.
## Satu MultiMesh per jenis (gerak kaki/kepala/sayap di shader hewan). Hewan selalu menghindar; tidak bisa tertabrak.

const J := "res://games/juragan_cargo/"
# laju jalan, laju lari, letak leher (z), lebar badan
const JENIS := {
	"sapi_a": [0.7, 3.2, -0.72, 1.3], "sapi_b": [0.7, 3.2, -0.72, 1.3], "kambing_a": [0.8, 4.2, -0.40, 0.9], "kambing_b": [0.8, 4.2, -0.40, 0.9],
	"ayam": [0.5, 3.0, -0.12, 0.5], "burung": [7.0, 9.0, 0.0, 0.4], "camar": [7.0, 9.0, 0.0, 0.4], "kucing": [0.6, 4.0, -0.14, 0.4],
}

signal bunyi(jenis: String, tempat: Vector3)

var dunia: Node3D
var pemain: RigidBody3D
var lalu: Node3D
var klakson := 0.0
var ekor: Array[Dictionary] = []        # semua hewan darat
var burung: Array[Dictionary] = []
var kawanan: Array[Dictionary] = []     # kelompok penyeberang jalan
var _mm: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _t_bunyi := 6.0
var _giliran := 0
var unggas := "burung"


func siapkan(d: Node3D, p: RigidBody3D, l: Node3D, mutu: int) -> void:
	dunia = d
	pemain = p
	lalu = l
	_rng.seed = 5
	var sedikit := mutu == 0
	for g: Array in dunia.info.get("gembala", []):
		for i in 3 if sedikit else 6:
			_tambah(_varian(g[4]), _acak_di(Vector3(g[0], g[1], g[2]), g[3]), Vector3(g[0], g[1], g[2]), g[3])
	var kd: Dictionary = dunia.info.get("umum", {}).get("kandang", {})
	if not kd.is_empty():
		var o := Vector3(kd.pos[0], kd.pos[1], kd.pos[2])
		var a := Vector3(kd.arah[0], 0, kd.arah[1])
		for i in 3:
			_tambah(_varian("sapi"), o - a * 2.2 + a.cross(Vector3.UP) * (i - 1) * 2.4, o - a * 2.2 + a.cross(Vector3.UP) * (i - 1) * 2.4, 0.0, atan2(-a.x, -a.z))
		for i in 2 if sedikit else 4:
			_tambah(_varian("kambing"), _acak_di(o + a * 5.0, 5.0), o + a * 5.0, 5.0)
	var kc: Array = dunia.info.get("kucing", [])
	for id in kc:
		var o: Vector3 = dunia.pos_tempat(id)
		for i in 1 if sedikit else 3:
			_tambah("kucing", _acak_di(o, 8.0), o, 8.0)
	var ay: Array = dunia.info.get("ayam", [])
	unggas = dunia.info.get("unggas", "burung")
	for id in ay if not ay.is_empty() else ["rumah_ratna", "rumah_harjo", "rumah_lastri", "kelontong", "warung_puncak"]:
		var t: Dictionary = dunia.tempat(id)
		if t.is_empty():
			continue
		var o: Vector3 = dunia.pos_tempat(id)
		for i in 2 if sedikit else 4:
			_tambah("ayam", _acak_di(o, 7.0), o, 7.0)
	for s: float in dunia.info.get("lintas", []):
		var j = dunia.jalur
		var kn: Vector3 = j.arah(s).cross(Vector3.UP).normalized()
		var k := {"s": s, "kanan": kn, "sisi": 1.0, "tunggu": 12.0, "jalan": false, "lama": 0.0, "anggota": []}
		for i in 4:
			var o: Vector3 = j.di(s + (i - 1.5) * 1.9) + kn * (j.lebar * 0.5 + 5.0 + (i % 2) * 1.6)
			_tambah(_varian("kambing" if kawanan.is_empty() else "sapi"), o, o, 1.2)
			ekor[-1]["kawan"] = k
			k.anggota.append(ekor[-1])
		kawanan.append(k)
	var hinggap: Array = dunia.lampu_jalan
	for i in 10 if sedikit else 22:
		var b := {"jenis": unggas, "fase": _rng.randf() * TAU, "hinggap": Vector3.INF, "p": Vector3.ZERO, "yaw": 0.0, "terbang": 1.0, "geser": Vector3(_rng.randf_range(-7, 7), _rng.randf_range(-2, 2), _rng.randf_range(-7, 7))}
		if i % 2 == 0 and not hinggap.is_empty():
			var q: Vector3 = hinggap[(i * 3) % hinggap.size()]
			b.hinggap = q + Vector3(_rng.randf_range(-0.5, 0.5), 0.42, 0)
			b.p = b.hinggap
			b.terbang = 0.0
		burung.append(b)
	var jml := {}
	for e in ekor + burung:
		jml[e.jenis] = int(jml.get(e.jenis, 0)) + 1
	for n: String in jml:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load(J + "assets/model/hewan_%s.res" % n)
		mm.instance_count = jml[n]
		for i in int(jml[n]):
			mm.set_instance_color(i, Color.WHITE)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var bh := ShaderMaterial.new()
		bh.shader = load(J + "shader/hewan.gdshader")
		bh.set_shader_parameter("leher", JENIS[n][2])
		mi.material_override = bh
		mi.custom_aabb = AABB(Vector3(-600, -50, -600), Vector3(1200, 200, 1200))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_mm[n] = mm
	for e in ekor:
		_turun(e)


func _varian(j: String) -> String:
	return j + ("_a" if _rng.randf() < 0.55 else "_b")


func _acak_di(o: Vector3, r: float) -> Vector3:
	var a := _rng.randf() * TAU
	return o + Vector3(cos(a), 0, sin(a)) * r * sqrt(_rng.randf())


func _tambah(j: String, p: Vector3, rumah: Vector3, r: float, yaw := INF) -> void:
	ekor.append({"jenis": j, "p": p, "yaw": _rng.randf() * TAU if yaw == INF else yaw, "v": 0.0, "tuju": p, "diam": _rng.randf() * 8.0, "rumah": rumah, "r": r, "fase": _rng.randf() * TAU,
		"tunduk": 0.0, "lari": 0.0, "arah_lari": Vector3.ZERO, "besar": _rng.randf_range(0.9, 1.08), "tetap": yaw != INF})


## Turunkan ke permukaan tanah.
func _turun(e: Dictionary) -> void:
	var q := PhysicsRayQueryParameters3D.create(e.p + Vector3.UP * 1.5, e.p + Vector3.DOWN * 6.0, 1)
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	if not h.is_empty():
		e.p.y = h.position.y


func _physics_process(dt: float) -> void:
	if dunia == null:
		return
	_t += dt
	klakson = maxf(0.0, klakson - dt)
	var kam := get_viewport().get_camera_3d()
	var pusat: Vector3 = pemain.global_position if pemain != null else (kam.global_position if kam != null else Vector3.ZERO)
	_kawanan(dt, pusat)
	_giliran += 1
	var urut := {}
	for i in ekor.size():
		var e := ekor[i]
		var n: int = urut.get(e.jenis, 0)
		urut[e.jenis] = n + 1
		var dekat: bool = e.p.distance_squared_to(pusat) < 130.0 * 130.0
		if not dekat and _giliran > 2:
			continue
		_gerak(e, dt)
		if (e.v > 0.05 or _giliran < 3) and (i + _giliran) % 6 == 0:
			_turun(e)
		var b := Basis(Vector3.UP, e.yaw).scaled(Vector3.ONE * float(e.besar))
		_mm[e.jenis].set_instance_transform(n, Transform3D(b, e.p))
		_mm[e.jenis].set_instance_custom_data(n, Color(e.fase, clampf(e.v / 0.8, 0.0, 1.4), e.tunduk, float(i)))
	_burung(dt, pusat, urut)
	_t_bunyi -= dt
	if _t_bunyi <= 0.0:
		_t_bunyi = _rng.randf_range(5.0, 12.0)
		var e := ekor[_rng.randi() % ekor.size()]
		if e.p.distance_to(pusat) < 60.0:
			bunyi.emit(e.jenis.split("_")[0], e.p)
		elif unggas == "camar" and pusat.y < 14.0:
			bunyi.emit("camar", pusat + Vector3(20, 0, 12))


func _gerak(e: Dictionary, dt: float) -> void:
	var d: Array = JENIS[e.jenis]
	var laju := 0.0
	var tuju: Vector3 = e.tuju
	# menghindar dari kendaraan yang mendekat (dan klakson)
	if pemain != null and not e.tetap:
		var o: Vector3 = e.p - pemain.global_position
		o.y = 0.0
		var jr := o.length()
		var v: Vector3 = pemain.linear_velocity
		var cepat := Vector2(v.x, v.z).length()
		var bahaya := 3.0 + cepat * 0.75
		if (jr < bahaya and cepat > 1.0 and o.dot(v) > 0.0) or (klakson > 0.0 and jr < 22.0) or jr < 2.6:
			var maju: Vector3 = -pemain.global_transform.basis.z if cepat < 1.0 else v.normalized()
			var kn := maju.cross(Vector3.UP).normalized()
			var sisi := signf(o.dot(kn))
			if sisi == 0.0:
				sisi = 1.0
			if e.has("kawan") and e.kawan.jalan:      # penyeberang: lari terus ke seberang
				e.arah_lari = (e.tuju - e.p).normalized()
			else:
				e.arah_lari = (kn * sisi + o.normalized() * 0.3).normalized()
			e.lari = 1.2
		if jr < 2.3 + float(d[3]) * 0.5 and jr > 0.01:   # jangan pernah menembus badan kendaraan
			var l: Vector3 = pemain.global_transform.basis.inverse() * o
			var hx: float = pemain.data.ukuran[0] * 0.5 + float(d[3]) * 0.5
			var hz: float = pemain.data.ukuran[2] * 0.5 + float(d[3]) * 0.5
			if absf(l.x) < hx and absf(l.z) < hz:
				l.x = hx * (1.0 if l.x >= 0.0 else -1.0)
				var g: Vector3 = pemain.global_position + pemain.global_transform.basis * l
				e.p.x = g.x
				e.p.z = g.z
	if e.lari > 0.0:
		e.lari -= dt
		laju = d[1]
		tuju = e.p + e.arah_lari * 4.0
		if e.lari <= 0.0 and not (e.has("kawan") and e.kawan.jalan):
			e.tuju = e.p
			e.diam = 2.0
	elif Vector2(tuju.x - e.p.x, tuju.z - e.p.z).length() > 0.35:
		laju = d[0] * (1.7 if e.has("kawan") and e.kawan.jalan else 1.0)
	elif not e.tetap:
		e.diam -= dt
		if e.diam <= 0.0:
			e.diam = _rng.randf_range(4.0, 13.0)
			e.tuju = _acak_di(e.rumah, e.r)
	e.v = move_toward(e.v, laju, dt * 6.0)
	if e.v > 0.05:
		var a := Vector3(tuju.x - e.p.x, 0, tuju.z - e.p.z).normalized()
		e.yaw = lerp_angle(e.yaw, atan2(-a.x, -a.z), 1.0 - exp(-dt * 5.0))
		e.p += Vector3(-sin(e.yaw), 0, -cos(e.yaw)) * e.v * dt
		e.fase = fmod(e.fase + e.v * dt * (9.0 if e.jenis in ["ayam", "kucing"] else 4.2), TAU)
	e.tunduk = move_toward(e.tunduk, 1.0 if e.jenis != "kucing" and e.v < 0.05 and (e.tetap or sin(_t * 0.35 + float(e.besar) * 90.0) > -0.35) else 0.0, dt * 0.9)


## Kelompok menyeberang bila jalan aman; lalu lintas melihatnya lewat lalu_lintas.rintangan.
func _kawanan(dt: float, pusat: Vector3) -> void:
	var hal: Array = []
	for k in kawanan:
		var j = dunia.jalur
		var o: Vector3 = j.di(k.s)
		if not k.jalan:
			k.tunggu -= dt
			if k.tunggu <= 0.0 and o.distance_to(pusat) < 170.0 and _aman(k.s, pusat, o):
				k.jalan = true
				k.lama = 0.0
				k.sisi = -k.sisi
				for i in k.anggota.size():
					var e: Dictionary = k.anggota[i]
					e.tuju = j.di(k.s + (i - 1.5) * 1.9) + k.kanan * k.sisi * (j.lebar * 0.5 + 5.0 + (i % 2) * 1.6)
					e.rumah = e.tuju
					e.lari = 0.0
		else:
			k.lama += dt
			var selesai := true
			for e: Dictionary in k.anggota:
				var lat: float = (e.p - j.di(j.terdekat(e.p, k.s))).dot(k.kanan)
				if absf(lat) < j.lebar * 0.5 + 0.6:
					hal.append([j.terdekat(e.p, k.s), lat])
				if lat * k.sisi < j.lebar * 0.5 + 1.5:
					selesai = false
				if k.lama > 14.0 and not selesai:      # jangan pernah menahan jalan terlalu lama
					e.lari = 0.5
					e.arah_lari = (e.tuju - e.p).normalized()
			if selesai:
				k.jalan = false
				k.tunggu = _rng.randf_range(45.0, 90.0)
	if lalu != null:
		lalu.rintangan = hal


func _aman(s: float, pusat: Vector3, o: Vector3) -> bool:
	if o.distance_to(pusat) < 26.0:
		return false
	if lalu != null:
		for m in lalu.mobil:
			var g: float = dunia.jalur.beda(m.s, s) * m.arah
			if g > -6.0 and g < 24.0:
				return false
	return true


func _burung(dt: float, pusat: Vector3, urut: Dictionary) -> void:
	if not _mm.has(unggas):
		return
	var tengah := pusat + Vector3(sin(_t * 0.05) * 55.0, 17.0 + sin(_t * 0.11) * 5.0, cos(_t * 0.043) * 55.0)
	for i in burung.size():
		var b := burung[i]
		var tuju: Vector3
		if b.hinggap != Vector3.INF:
			var kaget: bool = b.hinggap.distance_to(pusat) < 16.0 and (pemain == null or pemain.linear_velocity.length() > 2.0)
			b.terbang = minf(b.terbang + dt, 1.0) if kaget or klakson > 0.0 and b.hinggap.distance_to(pusat) < 40.0 else maxf(b.terbang - dt * 0.12, 0.0)
			tuju = b.hinggap + Vector3(sin(_t + b.fase) * 9.0, 6.0, cos(_t + b.fase) * 9.0) * b.terbang
		else:
			var a: float = _t * 0.42 + b.fase * 0.25
			tuju = tengah + Vector3(cos(a), 0, sin(a)) * 13.0 + b.geser + Vector3.UP * sin(_t * 0.9 + b.fase)
		if b.p == Vector3.ZERO or b.p.distance_to(tuju) > 220.0:
			b.p = tuju
		var g: Vector3 = tuju - b.p
		var maks := 9.0 * dt
		var l := g.limit_length(maks) if g.length() > maks else g * minf(1.0, dt * 4.0)
		b.p += l
		var sibuk := l.length() / maxf(dt, 0.001)
		if sibuk > 0.6:
			b.yaw = lerp_angle(b.yaw, atan2(-l.x, -l.z), 1.0 - exp(-dt * 5.0))
		var kepak := clampf(sibuk / 3.0, 0.0, 1.0)
		_mm[unggas].set_instance_transform(i, Transform3D(Basis(Vector3.UP, b.yaw), b.p))
		_mm[unggas].set_instance_custom_data(i, Color(b.fase, kepak, 0.0, float(i)))
