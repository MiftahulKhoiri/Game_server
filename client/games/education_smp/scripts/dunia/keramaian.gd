extends Node3D
## Keramaian desa: pembeli di pasar, anak bermain bola di lapangan, murid di sekolah, pejalan kaki di bahu jalan.
## Hanya yang dekat yang ditampilkan dan digerakkan; pejalan memberi jalan kepada pemain.

const Warga := preload("res://games/education_smp/scripts/dunia/warga.gd")

var dunia: Node3D
var pemain: CharacterBody3D
var diam: Array[Node3D] = []
var pejalan: Array[Dictionary] = []
var anak: Array[Dictionary] = []
var bola: MeshInstance3D
var _pusat := Vector3.ZERO           # tengah lapangan
var _sumbu := Basis.IDENTITY
var _vb := Vector3.ZERO
var _giliran := 0
var _t := 0.0
var _ringan := false
var _rng := RandomNumberGenerator.new()


func siapkan(d: Node3D, p: CharacterBody3D, mutu: int) -> void:
	dunia = d
	pemain = p
	_rng.seed = 21
	var ringan := mutu == 0
	_ringan = ringan
	# pembeli dan penunggu: [tempat, geser samping, geser depan(+ ke jalan), orang, hadap relatif]
	var isi := [["pasar", -7.0, 1.0, "ibu", 2.8], ["pasar", -3.0, 0.4, "bapak", 3.4], ["pasar", 8.0, 0.6, "nenek", 3.0], ["pasar", 10.5, 1.4, "pemuda", 1.2], ["pasar", 0.5, 1.2, "ibu_b", 3.1],
		["kelontong", -6.0, 3.0, "anak_b", 0.4], ["depot_air", -7.0, 1.0, "bapak_b", 1.8], ["toko_sayur", -6.5, 2.0, "ibu", 0.9], ["warung_puncak", -4.0, 1.5, "tukang_b", 2.4]]
	if not dunia.info.get("orang", []).is_empty():
		isi = dunia.info.orang
	for q in isi:
		if ringan and diam.size() % 2 == 1 and not (q[0] as String).begins_with("pasar"):
			continue
		var t: Dictionary = dunia.tempat(q[0])
		if t.is_empty():
			continue
		var a := Vector3(t.arah[0], 0, t.arah[1])
		_berdiri(q[3], dunia.pos_tempat(q[0]) + a.cross(Vector3.UP) * float(q[1]) + a * float(q[2]), atan2(-a.x, -a.z) + float(q[4]))
	var um: Dictionary = dunia.info.get("umum", {})
	if um.has("sekolah"):
		var t: Dictionary = um.sekolah
		var a := Vector3(t.arah[0], 0, t.arah[1])
		var o := Vector3(t.pos[0], t.pos[1], t.pos[2])
		for i in (2 if ringan else 4):
			_berdiri(["putri", "putra", "putri_kerudung", "bima"][i], o + a * (3.0 + (i % 2) * 1.4) + a.cross(Vector3.UP) * (i * 1.7 - 5.0), i * 1.7)
	if um.has("lapangan"):
		var t: Dictionary = um.lapangan
		var a := Vector3(t.arah[0], 0, t.arah[1])
		_pusat = Vector3(t.pos[0], t.pos[1], t.pos[2])
		_sumbu = Basis(a.cross(Vector3.UP), Vector3.UP, a)
		for i in (3 if ringan else 5):
			var w := _buat(["anak_a", "anak_b", "anak_c", "anak_b", "anak_a"][i])
			var r := Vector3((i % 3 - 1) * 7.0, 0, (i / 3) * 7.0 - 3.0 + (i % 2) * 5.0)
			w.position = _pusat + _sumbu * r
			anak.append({"w": w, "rumah": r, "tuju": r})
		bola = MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.12
		s.height = 0.24
		s.radial_segments = 12
		s.rings = 6
		bola.mesh = s
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("f2f2ee")
		bola.material_override = m
		bola.visibility_range_end = 70.0
		bola.position = _pusat + Vector3.UP * 0.12
		add_child(bola)
	var j = dunia.jalur
	var jl: Array = dunia.info.get("pejalan", [])
	if jl.is_empty():
		jl = [90.0, 215.0, 300.0, 40.0, 1980.0, 150.0, 2080.0]
	for i in (3 if ringan else 7):
		var w := _buat(["pemuda", "bapak", "anak_b", "ibu_b", "petani", "anak_c", "bapak_c"][i])
		var s: float = jl[i % jl.size()]
		pejalan.append({"w": w, "s": s, "awal": s, "arah": 1 if i % 2 == 0 else -1, "sisi": 1.0 if i % 3 else -1.0, "laju": _rng.randf_range(1.0, 1.4), "minggir": 0.0})
		w.position = _tepi(j, pejalan[-1])
	var pl: Array = dunia.info.get("pejalan_lain", [])      # kota: pejalan kaki di jalan-jalan lain
	for i in pl.size():
		if ringan and i % 3 != 0:
			continue
		var w := _buat(["ibu", "pemuda", "bapak_b", "anak_a", "ibu_b", "bapak", "nenek", "tukang", "anak_c", "bapak_c"][i % 10])
		var jl2 = dunia.jalan[int(pl[i][0])]
		pejalan.append({"w": w, "j": jl2, "s": float(pl[i][1]), "awal": float(pl[i][1]), "arah": 1 if i % 2 == 0 else -1, "sisi": 1.0 if i % 3 else -1.0, "laju": _rng.randf_range(1.0, 1.4), "minggir": 0.0})
		w.position = _tepi(jl2, pejalan[-1])
	for q: Array in dunia.info.get("warga_jalan", []):      # pedagang dan pembelinya
		if ringan and diam.size() % 2 == 1:
			continue
		_berdiri(q[4], Vector3(q[0], q[1], q[2]), q[3])


func _buat(n: String) -> Node3D:
	var w := Warga.new()
	w.rinci = 0.3 if _ringan else 1.0
	add_child(w)
	w.siapkan(n, 0.0)
	return w


func _berdiri(n: String, p: Vector3, yaw: float) -> void:
	var w := _buat(n)
	w.position = p
	w.arah = yaw
	w.rotation.y = yaw
	w.lihat = pemain
	diam.append(w)


func _tepi(j, e: Dictionary) -> Vector3:
	var a: Vector3 = j.arah(e.s)
	var kn := Vector3(-a.z, 0, a.x).normalized() * float(e.sisi)
	var p: Vector3 = j.di(e.s) + kn * (j.lebar * 0.5 + 1.15 + float(e.minggir) * (0.5 if dunia.info.has("simpul") else 1.0))
	p.y += -0.08 if not dunia.info.has("simpul") else 0.14      # di kota: di atas trotoar
	return p


func _process(dt: float) -> void:
	if dunia == null:
		return
	_t += dt
	var kam := get_viewport().get_camera_3d()
	var o: Vector3 = kam.global_position if kam != null else Vector3.ZERO
	for w in diam:
		_dekat(w, o)
	_jalan_kaki(dt, o)
	_main_bola(dt, o)


func _dekat(w: Node3D, o: Vector3) -> bool:
	var v := w.position.distance_squared_to(o) < 70.0 * 70.0
	if w.visible != v:
		w.visible = v
		w.set_process(v)
	return v


func _jalan_kaki(dt: float, o: Vector3) -> void:
	var j = dunia.jalur
	for e in pejalan:
		var w: Node3D = e.w
		j = e.j if e.has("j") else dunia.jalur
		if not j.tutup:
			e.s = clampf(e.s + e.arah * e.laju * dt, 16.0, j.panjang - 16.0)
			if e.s <= 16.0 or e.s >= j.panjang - 16.0:
				e.arah = -e.arah
		else:
			e.s = fposmod(e.s + e.arah * e.laju * dt, j.panjang)
		if absf(j.beda(e.awal, e.s)) > 70.0:
			e.arah = -int(signf(j.beda(e.awal, e.s)))
		var dkt := false
		if pemain != null:
			var o2: Vector3 = pemain.global_position - w.position
			dkt = absf(o2.y) < 2.0 and Vector2(o2.x, o2.z).length() < 1.7
			if dkt and (o2 as Vector3).dot(j.arah(e.s) * float(e.arah)) > 0.2:      # pemain tepat di depan: tunggu sebentar
				e.s = fposmod(e.s - e.arah * e.laju * dt, j.panjang) if j.tutup else e.s - e.arah * e.laju * dt
				w.laju = 0.0
				if _dekat(w, o):
					continue
		e.minggir = move_toward(e.minggir, 0.8 if dkt else 0.0, dt * 1.6)
		var p := _tepi(j, e)
		w.position = w.position.lerp(p, 1.0 - exp(-dt * 6.0)) if w.position.distance_to(p) < 6.0 else p
		if _dekat(w, o):
			var a: Vector3 = j.arah(e.s) * float(e.arah)
			w.arah = atan2(-a.x, -a.z)
			w.laju = e.laju


## Anak-anak mengoper bola: yang mendapat giliran berlari ke bola lalu menendangnya ke teman berikutnya.
func _main_bola(dt: float, o: Vector3) -> void:
	if anak.is_empty() or _pusat.distance_to(o) > 90.0:
		for e in anak:
			_dekat(e.w, o)
		return
	bola.position += _vb * dt
	_vb = _vb.move_toward(Vector3.ZERO, dt * 3.2)
	bola.rotate_object_local(Vector3.RIGHT, _vb.length() * dt * 6.0)
	var bl := _sumbu.inverse() * (bola.position - _pusat)
	if absf(bl.x) > 16.0 or absf(bl.z) > 9.0:
		_vb = (_pusat - bola.position).normalized() * 4.0
		_vb.y = 0.0
	for i in anak.size():
		var e := anak[i]
		var w: Node3D = e.w
		if not _dekat(w, o):
			continue
		var tuju: Vector3
		var laju := 2.8
		if i == _giliran:
			tuju = bola.position
		else:
			tuju = _pusat + _sumbu * (e.rumah + Vector3(sin(_t * 0.5 + i * 2.0) * 2.5, 0, cos(_t * 0.4 + i) * 2.0))
			laju = 1.5
		var g := Vector3(tuju.x - w.position.x, 0, tuju.z - w.position.z)
		var hdp := bola.position - w.position
		w.arah = atan2(-hdp.x, -hdp.z)
		if g.length() > 0.55:
			w.position += g.normalized() * minf(laju, g.length() * 2.0) * dt
			w.laju = laju
			if i == _giliran:
				w.arah = atan2(-g.x, -g.z)
		else:
			w.laju = 0.0
			if i == _giliran and _vb.length() < 1.6:
				var n := (_giliran + 1 + _rng.randi() % (anak.size() - 1)) % anak.size()
				var k: Vector3 = anak[n].w.position - bola.position
				k.y = 0.0
				_vb = k.normalized() * clampf(sqrt(2.0 * 3.2 * k.length()), 3.0, 9.0)
				w.tendang = 0.5
				_giliran = n
