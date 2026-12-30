extends Node3D
## Muatan semifisik di bak: tiap barang bergeser menurut percepatan bak dan gesekan, tertahan dinding, bisa
## terpental dan jatuh menjadi benda fisik sungguhan. Anak dari kendaraan (ruang lokal kendaraan).

signal jatuh(sisa: int)

const J := "res://games/juragan_cargo/assets/model/"
const G := 9.8

var kendaraan: RigidBody3D
var jenis: Dictionary = {}
var id := ""
var barang: Array[Dictionary] = []      # {p, v, slot, lapis, ada, rusak, miring}
var terlepas: Array[Dictionary] = []    # {badan, indeks}
var gerak := true
var longgar := 0.0                      # > 0: tali kendur karena guncangan keras, barang bisa bergeser/jatuh
var _keras := 0.0
var _tali: MeshInstance3D
var _mm: MultiMeshInstance3D
var _mesh: ArrayMesh
var _ukuran := Vector3.ONE
var _x := 0.7
var _z0 := 0.0
var _z1 := 2.0
var _lantai := 1.0
var _dinding := 0.35
var _boks := false                      # bak tertutup: barang tidak bisa keluar
var _massa_lalu := -1
var _acak := RandomNumberGenerator.new()


static func mesh_barang(idm: String) -> ArrayMesh:
	return load(J + "muatan_%s.res" % idm)


## Susunan slot: [Vector3 posisi alas, lapis]. Kosong bila tidak muat.
static func susun(bak: Dictionary, uk: Vector3, jumlah: int) -> Array:
	var lebar: float = bak.lebar
	var panjang: float = float(bak.belakang) - float(bak.depan)
	var alas: float = bak.lantai
	var lebih := maxf(0.0, uk.z - panjang) * 0.5      # barang panjang menjulur ke belakang, di atas pintu bak
	if lebih > 0.0:
		alas += float(bak.dinding) + 0.02
	var nx := maxi(1, int((lebar + 0.01) / (uk.x + 0.01)))
	var nz := maxi(1, int((panjang + 0.01) / (uk.z + 0.01)))
	var o := []
	for i in jumlah:
		var lp := i / (nx * nz)
		var s := i % (nx * nz)
		var ix := s % nx
		var iz := s / nx
		var gx := minf(uk.x + 0.02, lebar / nx)
		var gz := minf(uk.z + 0.02, panjang / nz)
		o.append([Vector3((ix - (nx - 1) * 0.5) * gx, alas + lp * uk.y, float(bak.depan) + (iz + 0.5) * gz + 0.01 + lebih), lp])
	return o


func isi(k: RigidBody3D, bak: Dictionary, idm: String, jns: Dictionary, jumlah: int, terpal := false) -> void:
	kosongkan()
	kendaraan = k
	id = idm
	jenis = jns
	_ukuran = Vector3(jns.ukuran[0], jns.ukuran[1], jns.ukuran[2])
	_x = float(bak.lebar) * 0.5
	_z0 = bak.depan
	_z1 = bak.belakang
	_lantai = bak.lantai
	_dinding = bak.dinding
	_boks = bak.get("tertutup", false) or terpal
	if _ukuran.z > _z1 - _z0:
		_lantai += _dinding + 0.02
		_dinding = 0.12
	_mesh = mesh_barang(idm)
	for s in susun(bak, _ukuran, jumlah):
		barang.append({"p": s[0], "v": Vector3.ZERO, "slot": s[0], "lapis": s[1], "ada": true, "rusak": false, "miring": _acak.randf_range(-0.04, 0.04)})
	_mm = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh
	mm.instance_count = barang.size()
	_mm.multimesh = mm
	_mm.extra_cull_margin = 3.0
	add_child(_mm)
	_buat_tali(bak)
	if _boks:      # di dalam boks atau di bawah terpal tidak perlu tali
		_tali.mesh = null
	_terapkan()


func kosongkan() -> void:
	barang.clear()
	for t in terlepas:
		if is_instance_valid(t.badan):
			t.badan.queue_free()
	terlepas.clear()
	if _mm != null:
		_mm.queue_free()
		_mm = null
		_tali.queue_free()
		_tali = null
	longgar = 0.0
	_keras = 0.0
	_massa_lalu = -1
	if kendaraan != null:
		kendaraan.atur_muatan(0.0, Vector3(0, 1, 1))


func di_bak() -> int:
	return barang.reduce(func(n: int, b: Dictionary) -> int: return n + (1 if b.ada else 0), 0)


func utuh() -> int:
	return barang.reduce(func(n: int, b: Dictionary) -> int: return n + (1 if b.ada and not b.rusak else 0), 0)


func rusak() -> int:
	return barang.reduce(func(n: int, b: Dictionary) -> int: return n + (1 if b.ada and b.rusak else 0), 0)


## Tampilkan sebagian barang (animasi muat/bongkar): n barang pertama terlihat.
func tampil(n: int) -> void:
	if _mm != null:
		_mm.multimesh.visible_instance_count = clampi(n, 0, barang.size())
		_tali.visible = n >= barang.size()


func _physics_process(dt: float) -> void:
	if barang.is_empty() or not gerak:
		return
	langkah(dt)


func langkah(dt: float) -> void:
	var b: Basis = kendaraan.global_transform.basis
	# percepatan semu di ruang lokal bak
	var a: Vector3 = b.inverse() * (Vector3.DOWN * G - kendaraan.percepatan.limit_length(40.0))
	var w: Vector3 = b.inverse() * kendaraan.angular_velocity
	var nor := clampf(-a.y, 0.0, 30.0)
	var datar := Vector3(a.x, 0, a.z)
	# tali menahan muatan pada jalan biasa; kendur sebentar bila disetir ugal-ugalan atau terbentur
	_keras = move_toward(_keras, 1.0 if datar.length() > 9.0 else 0.0, dt * 9.0)
	if _keras >= 1.0 or kendaraan.percepatan.length() > 26.0:
		longgar = 1.6
	longgar = maxf(0.0, longgar - dt)
	if longgar <= 0.0:
		var tetap := true
		for q in barang:
			if q.ada and (q.v != Vector3.ZERO or not q.p.is_equal_approx(q.slot)):
				tetap = false
				q.v = Vector3.ZERO
				q.p = q.p.move_toward(Vector3(q.slot.x, _lantai + q.lapis * _ukuran.y, q.slot.z), dt * 1.5)
				if q.p.distance_to(Vector3(q.slot.x, _lantai + q.lapis * _ukuran.y, q.slot.z)) < 0.002 and q.lapis == int(round((q.slot.y - _lantai) / _ukuran.y)):
					q.p = q.slot
		if not tetap or _massa_lalu < 0:
			_terapkan()
		return
	var hx := _ukuran.x * 0.5
	var hz := _ukuran.z * 0.5
	var tepi := _lantai + _dinding
	for i in barang.size():
		var q := barang[i]
		if not q.ada:
			continue
		var alas: float = _lantai + q.lapis * _ukuran.y
		var p: Vector3 = q.p
		var v: Vector3 = q.v
		var aa := datar + Vector3(-w.y * w.y * -p.x, 0, 0)
		var menapak := p.y <= alas + 0.004
		if menapak:
			var mu := 0.62 if q.lapis == 0 else 0.55
			var lat := Vector3(v.x, 0, v.z)
			if lat.length() < 0.03 and aa.length() < mu * nor:
				v.x = 0.0
				v.z = 0.0
				# perlahan kembali ke susunan (barang saling menopang)
				p.x = lerpf(p.x, q.slot.x, dt * 0.25)
				p.z = lerpf(p.z, q.slot.z, dt * 0.25)
			else:
				var ges := lat.normalized() * minf(mu * 0.8 * nor, lat.length() / dt + aa.length())
				v += (aa - ges) * dt
			v.y = maxf(v.y, 0.0)
			if a.y > 0.5:      # terlempar karena guncangan
				v.y += a.y * dt
		else:
			v += Vector3(aa.x * 0.2, a.y, aa.z * 0.2) * dt
		p += v * dt
		if p.y < alas:
			p.y = alas
			v.y = -v.y * 0.15 if v.y < -0.6 else 0.0
		# dinding bak menahan bagian yang lebih rendah dari bibirnya
		var tertahan := p.y < tepi - 0.03 or _boks
		if tertahan:
			if absf(p.x) > _x - hx:
				p.x = signf(p.x) * maxf(_x - hx, 0.0)
				v.x *= -0.2
			if p.z < _z0 + hz or p.z > _z1 - hz:
				p.z = clampf(p.z, _z0 + hz, maxf(_z0 + hz, _z1 - hz))
				v.z *= -0.2
		elif p.z < _z0 + hz and p.y < tepi + 0.9:
			p.z = _z0 + hz
			v.z = absf(v.z) * 0.2
		q.p = p
		q.v = v
		if not tertahan and not _boks and (absf(p.x) > _x + 0.06 or p.z > maxf(_z1, _z0 + hz) + 0.06):
			_lepas(i)
	# barang selapis tidak saling menembus
	for i in barang.size():
		var q := barang[i]
		if not q.ada or (q.v as Vector3).length_squared() < 0.0004:
			continue
		for j in barang.size():
			var r := barang[j]
			if i == j or not r.ada or r.lapis != q.lapis:
				continue
			var d: Vector3 = q.p - r.p
			var ox := _ukuran.x * 0.97 - absf(d.x)
			var oz := _ukuran.z * 0.97 - absf(d.z)
			if ox > 0.0 and oz > 0.0:
				if ox < oz:
					var g := signf(d.x) * ox * 0.5
					q.p.x += g
					r.p.x -= g
					var vv: float = (q.v.x + r.v.x) * 0.5
					q.v.x = vv
					r.v.x = vv
				else:
					var g := signf(d.z) * oz * 0.5
					q.p.z += g
					r.p.z -= g
					var vv: float = (q.v.z + r.v.z) * 0.5
					q.v.z = vv
					r.v.z = vv
	_terapkan()


## Tali oranye melintang di atas muatan (dua sampai empat jalur) dengan pengencang di sisi bak.
func _buat_tali(bak: Dictionary) -> void:
	var lp := 0
	var zb := _z0
	for q in barang:
		lp = maxi(lp, q.lapis)
		zb = maxf(zb, q.p.z + _ukuran.z * 0.5)
	zb = minf(zb, _z1)
	var atas := maxf(_lantai + (lp + 1) * _ukuran.y + 0.012, float(bak.lantai) + float(bak.dinding) + 0.03)
	var tepi: float = float(bak.lantai) + float(bak.dinding) + 0.02
	var isi := 0.0
	for q in barang:
		isi = maxf(isi, absf(q.p.x) + _ukuran.x * 0.5)
	isi = minf(isi + 0.012, _x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := clampi(int(ceil((zb - _z0) / 0.95)), 2, 4)
	for i in n:
		var z := lerpf(_z0, zb, (i + 0.5) / n)
		var jalur := [Vector3(-_x - 0.02, tepi - 0.10, z), Vector3(-_x - 0.02, tepi, z), Vector3(-isi, maxf(atas - 0.03, tepi), z), Vector3(-isi + 0.04, atas, z), Vector3(isi - 0.04, atas, z), Vector3(isi, maxf(atas - 0.03, tepi), z), Vector3(_x + 0.02, tepi, z), Vector3(_x + 0.02, tepi - 0.10, z)]
		for k in jalur.size() - 1:
			var a: Vector3 = jalur[k]
			var b: Vector3 = jalur[k + 1]
			var d := Vector3(0, 0, 0.026)
			var nr := (b - a).cross(Vector3.BACK).normalized() * -1.0
			for v: Vector3 in [a - d, b - d, b + d, a - d, b + d, a + d, a - d, b + d, b - d, a - d, a + d, b + d]:
				st.set_normal(nr if nr.y >= -0.01 else -nr)
				st.set_color(Color("e8740c") if k > 0 and k < jalur.size() - 2 else Color("3a3c40"))
				st.add_vertex(v)
	_tali = MeshInstance3D.new()
	_tali.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.8
	m.cull_mode = BaseMaterial3D.CULL_BACK
	_tali.material_override = m
	_tali.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tali.visibility_range_end = 40.0
	add_child(_tali)


func _terapkan() -> void:
	var n := 0
	var pusat := Vector3.ZERO
	for i in barang.size():
		var q := barang[i]
		if q.ada:
			n += 1
			pusat += q.p + Vector3.UP * _ukuran.y * 0.5
			var g: Vector3 = q.p - q.slot
			_mm.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q.miring + g.x * 0.5) * Basis(Vector3.BACK, clampf(-q.v.x * 0.05, -0.15, 0.15)), q.p))
		else:
			_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
	if n != _massa_lalu:
		_massa_lalu = n
		kendaraan.atur_muatan(n * float(jenis.massa), pusat / n if n > 0 else Vector3(0, 1, 1))


func _lepas(i: int) -> void:
	var q := barang[i]
	q.ada = false
	# barang di atasnya ikut kehilangan tumpuan: turun satu lapis
	for r in barang:
		if r.ada and r.lapis > q.lapis and Vector2(r.p.x - q.p.x, r.p.z - q.p.z).length() < _ukuran.x * 0.6:
			r.lapis -= 1
	var rb := RigidBody3D.new()
	rb.mass = jenis.massa
	rb.collision_layer = 4
	rb.collision_mask = 1 | 2 | 4
	rb.set_meta("permukaan", "kayu")
	rb.set_meta("muatan", true)
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = _ukuran * 0.94
	cs.shape = bx
	cs.position.y = _ukuran.y * 0.5
	rb.add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh
	rb.add_child(mi)
	kendaraan.get_parent().add_child(rb)
	var pos := kendaraan.to_global(q.p)
	rb.global_transform = Transform3D(kendaraan.global_transform.basis, pos)
	rb.linear_velocity = kendaraan.linear_velocity + kendaraan.angular_velocity.cross(pos - kendaraan.global_position) + kendaraan.global_transform.basis * q.v
	rb.angular_velocity = Vector3(_acak.randf_range(-2, 2), _acak.randf_range(-1, 1), _acak.randf_range(-2, 2))
	rb.add_collision_exception_with(kendaraan)
	get_tree().create_timer(1.2).timeout.connect(func() -> void:
		if is_instance_valid(rb) and is_instance_valid(kendaraan):
			rb.remove_collision_exception_with(kendaraan))
	terlepas.append({"badan": rb, "indeks": i})
	jatuh.emit(di_bak())


## Paksa n barang jatuh (uji & kecelakaan keras).
func jatuhkan(n: int) -> void:
	for i in range(barang.size() - 1, -1, -1):
		if n <= 0:
			return
		if barang[i].ada:
			barang[i].v = Vector3(2.5, 1.5, 0)
			_lepas(i)
			n -= 1


## Barang jatuh dalam jarak tertentu yang bisa dimuat kembali.
func dekat(jarak := 9.0) -> int:
	var n := 0
	for t in terlepas:
		if is_instance_valid(t.badan) and t.badan.global_position.distance_to(kendaraan.global_position) < jarak:
			n += 1
	return n


## Muat kembali barang di sekitar; barang rapuh menjadi rusak (dibayar separuh).
func muat_kembali(jarak := 9.0) -> int:
	var n := 0
	for t in terlepas.duplicate():
		if is_instance_valid(t.badan) and t.badan.global_position.distance_to(kendaraan.global_position) < jarak:
			var q := barang[t.indeks]
			q.ada = true
			q.rusak = q.rusak or bool(jenis.rapuh)
			q.p = q.slot
			q.v = Vector3.ZERO
			q.lapis = int(round((q.slot.y - _lantai) / _ukuran.y))
			t.badan.queue_free()
			terlepas.erase(t)
			n += 1
	if n > 0:
		_terapkan()
	return n
