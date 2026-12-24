extends CharacterBody3D
## Pemain orang ketiga: berjalan, berlari, melompat, bersepeda. Naik undakan kecil, tidak masuk air dalam, dan kembali
## sendiri ke titik aman terakhir bila jatuh atau terkurung.

signal pulih(sebab: String)
signal langkah(lari: bool)

const Warga := preload("res://games/education_smp/scripts/dunia/warga.gd")
const Sepeda := preload("res://games/education_smp/scripts/dunia/sepeda.gd")
const Bahan := preload("res://games/education_smp/scripts/dunia/bahan.gd")
const JALAN := 3.1
const LARI := 6.0
const SEPEDA := 9.2
const LOMPAT := 6.6
const G := 20.0
const UNDAK := 0.42

var arahan := Vector2.ZERO           # -1..1 (x kanan, y maju) relatif kamera
var yaw_kamera := 0.0
var lari := false
var minta_lompat := false
var diam := false                    # percakapan/jeda
var air := -INF                      # tinggi muka air peta
var bersepeda := false
var orang: Node3D
var sepeda: Node3D
var bayang: MeshInstance3D
var _aman: Array[Vector3] = []
var _t_aman := 0.0
var _t_periksa := 0.0
var _t_macet := 0.0
var _laju := 0.0
var _hadap := 0.0
var _dalam := 0.0
var _langkah := 0.0
var _di_udara := 0.0
var _y_halus := 0.0


func siapkan(hero: String) -> void:
	collision_layer = 4
	collision_mask = 1 | 2
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.45
	floor_constant_speed = true
	safe_margin = 0.02
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.27
	c.height = 1.55
	cs.shape = c
	cs.position.y = 0.775
	add_child(cs)
	orang = Warga.new()
	orang.selalu = true
	orang.putar_sendiri = false
	add_child(orang)
	orang.siapkan(hero, 0.0)
	orang.dari_dekat(true)
	orang.badan.visibility_range_end = 0.0
	sepeda = Sepeda.new()
	add_child(sepeda)
	sepeda.bangun(Color("1f6f8c"))
	sepeda.visible = false
	bayang = Bahan.noda(0.42)
	bayang.position.y = 0.04
	add_child(bayang)


func taruh(p: Vector3, yaw := INF) -> void:
	global_position = p
	velocity = Vector3.ZERO
	_laju = 0.0
	_aman = [p]
	_t_macet = 0.0
	_y_halus = 0.0
	if yaw != INF:
		_hadap = yaw
		orang.rotation.y = yaw
		sepeda.rotation.y = yaw
	reset_physics_interpolation()


func hadap() -> float:
	return _hadap


func atur_sepeda(v: bool) -> void:
	bersepeda = v
	sepeda.visible = v
	orang.sepeda = v
	bayang.scale = Vector3(1.0, 1.0, 1.0) if not v else Vector3(1.3, 1.0, 2.0)


func laju() -> float:
	return Vector2(velocity.x, velocity.z).length()


func _tanah(p: Vector3, atas := 1.3, bawah := 6.0) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * atas, p + Vector3.DOWN * bawah, 1))


func _physics_process(dt: float) -> void:
	var tuju := Vector3.ZERO
	var kuat := minf(arahan.length(), 1.0)
	if diam:
		kuat = 0.0
	if kuat > 0.08:
		tuju = Basis(Vector3.UP, yaw_kamera) * Vector3(arahan.x, 0, -arahan.y).normalized()
	else:
		kuat = 0.0
	var lantai := is_on_floor()
	var maks := SEPEDA * (1.0 if lari else 0.68) if bersepeda else (LARI if lari else JALAN)
	var v_tuju := maks * (clampf(kuat, 0.45, 1.0) if kuat > 0.0 else 0.0)
	var hadap_lama := _hadap
	if bersepeda:
		# sepeda membelok seperti sepeda: arah berubah bertahap, melambat saat menikung tajam
		if kuat > 0.0:
			var t := atan2(-tuju.x, -tuju.z)
			var beda := wrapf(t - _hadap, -PI, PI)
			_hadap += clampf(beda, -1.0, 1.0) * minf(1.0, dt * lerpf(5.0, 2.6, clampf(_laju / SEPEDA, 0.0, 1.0)))
			v_tuju *= lerpf(1.0, 0.30, clampf(absf(beda) / 2.0, 0.0, 1.0))
		_laju = move_toward(_laju, v_tuju, dt * (5.0 if v_tuju > _laju else 8.0))
		var d := Vector3(-sin(_hadap), 0, -cos(_hadap))
		velocity.x = d.x * _laju
		velocity.z = d.z * _laju
	else:
		var v := Vector3(velocity.x, 0, velocity.z)
		v = v.move_toward(tuju * v_tuju, dt * ((22.0 if kuat > 0.0 else 26.0) if lantai else 7.0))
		velocity.x = v.x
		velocity.z = v.z
		_laju = v.length()
		if v.length() > 0.4:
			_hadap = lerp_angle(_hadap, atan2(-v.x, -v.z), 1.0 - exp(-dt * 13.0))
	# lompat (sedikit toleransi setelah meninggalkan tepi)
	_di_udara = 0.0 if lantai else _di_udara + dt
	if minta_lompat and not diam and _di_udara < 0.12:
		velocity.y = LOMPAT * (0.72 if bersepeda else 1.0)
		_di_udara = 1.0
		floor_snap_length = 0.0
	elif lantai:
		floor_snap_length = 0.45
	minta_lompat = false
	if not lantai:
		velocity.y = maxf(velocity.y - G * dt, -30.0)
	_cegah_air()
	var sebelum := global_position
	_naik_undakan(dt)
	move_and_slide()
	# haluskan loncatan tinggi akibat undakan
	var dy := global_position.y - sebelum.y
	if lantai and is_on_floor() and absf(dy) > 0.06:
		_y_halus = clampf(_y_halus - dy, -0.5, 0.5)
	_y_halus = lerpf(_y_halus, 0.0, 1.0 - exp(-dt * 14.0))
	var maju := Vector2(global_position.x - sebelum.x, global_position.z - sebelum.z).length()
	if bersepeda and maju < _laju * dt * 0.4 and _laju > 1.0:
		_laju = move_toward(_laju, maju / dt, dt * 30.0)
	_rupa(dt, maju, hadap_lama, kuat)
	_jaga(dt, maju, kuat)


func _rupa(dt: float, maju: float, hadap_lama: float, kuat: float) -> void:
	orang.rotation.y = _hadap
	var belok := wrapf(_hadap - hadap_lama, -PI, PI) / maxf(dt, 0.001)
	orang.udara = move_toward(orang.udara, 1.0 if _di_udara > 0.10 and not bersepeda else 0.0, dt * 7.0)
	if bersepeda:
		sepeda.rotation.y = _hadap
		sepeda.gerak(maju, clampf(belok * 0.5, -1.0, 1.0), kuat > 0.0 and _laju > 0.3)
		var miring := clampf(belok * _laju * 0.022, -0.32, 0.32)
		sepeda.rotation.z = lerpf(sepeda.rotation.z, miring, 1.0 - exp(-dt * 8.0))
		# ikuti kemiringan jalan
		var n := get_floor_normal() if is_on_floor() else Vector3.UP
		var d := Vector3(-sin(_hadap), 0, -cos(_hadap))
		sepeda.rotation.x = lerpf(sepeda.rotation.x, clampf(-atan2(n.dot(d), n.y), -0.45, 0.45), 1.0 - exp(-dt * 8.0))
		sepeda.position.y = _y_halus
		orang.laju = 0.0
		orang.kayuh = sepeda.kayuh
		orang.rotation = Vector3(sepeda.rotation.x, _hadap, sepeda.rotation.z)
		var b := Basis.from_euler(sepeda.rotation)
		orang.position = b * Vector3(0, 0.955 - orang._y_panggul, 0.22) + Vector3.UP * _y_halus
	else:
		orang.rotation = Vector3(0, _hadap, 0)
		orang.position = Vector3(0, _y_halus, 0)
		orang.laju = maju / maxf(dt, 0.001) if _di_udara < 0.1 else 0.0
		_langkah += maju
		if _langkah > (1.15 if lari else 0.72) and is_on_floor():
			_langkah = 0.0
			langkah.emit(lari)
	bayang.visible = _di_udara < 0.6


## Undakan (trotoar, teras, tangga) dinaiki tanpa melompat.
func _naik_undakan(dt: float) -> void:
	if not is_on_floor() or _laju < 0.2:
		return
	var g := Vector3(velocity.x, 0, velocity.z) * dt
	g = g.normalized() * maxf(g.length(), 0.06)
	var k := KinematicCollision3D.new()
	if not test_move(global_transform, g, k):
		return
	if k.get_normal().y > cos(floor_max_angle):
		return
	var t := global_transform
	if test_move(t, Vector3.UP * UNDAK):
		return
	t.origin.y += UNDAK
	var maju := g + g.normalized() * 0.10
	if test_move(t, maju):
		return
	t.origin += maju
	if not test_move(t, Vector3.DOWN * UNDAK, k):
		return
	if k.get_normal().y < cos(floor_max_angle):
		return
	var naik := UNDAK - k.get_travel().length()
	if naik > 0.02:
		global_position.y += naik + 0.01


## Air dalam ditolak: hanya boleh berjalan di air setinggi betis.
func _cegah_air() -> void:
	if air == -INF or global_position.y > air + 1.6:
		_dalam = 0.0
		return
	var v := Vector3(velocity.x, 0, velocity.z)
	var h := _tanah(global_position)
	_dalam = maxf(0.0, air - h.position.y) if not h.is_empty() else 9.0
	if v.length() < 0.05:
		return
	for coba in [v, Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
		if coba.length() < 0.05:
			continue
		var q := _tanah(global_position + coba.normalized() * (0.45 + coba.length() * 0.06))
		var d := maxf(0.0, air - q.position.y) if not q.is_empty() else 9.0
		if d < 0.42 or d < _dalam - 0.01:
			velocity.x = coba.x
			velocity.z = coba.z
			return
	velocity.x = 0.0
	velocity.z = 0.0
	_laju = 0.0


func _jaga(dt: float, maju: float, kuat: float) -> void:
	_t_aman += dt
	_t_periksa += dt
	if _t_aman > 0.4 and is_on_floor() and _dalam < 0.4:
		_t_aman = 0.0
		if _aman.is_empty() or _aman[-1].distance_to(global_position) > 1.2:
			_aman.append(global_position)
			if _aman.size() > 12:
				_aman.pop_front()
	if _t_periksa > 0.35:
		_t_periksa = 0.0
		if _dalam > 0.95:
			_kembali("air")
			return
		if not is_on_floor() and _di_udara > 0.8 and _tanah(global_position, 0.5, 80.0).is_empty():
			_kembali("jatuh")
			return
		if _di_udara > 5.0:
			_kembali("jatuh")
			return
	# terkurung: ingin bergerak tetapi tertahan dari segala arah
	if kuat > 0.0 and maju < 0.004:
		_t_macet += dt
		if _t_macet > 1.2:
			_t_macet = 0.0
			var bebas := 0
			for i in 8:
				var a := TAU * i / 8.0
				if not test_move(global_transform.translated(Vector3.UP * 0.1), Vector3(cos(a), 0, sin(a)) * 0.35):
					bebas += 1
			if bebas <= 1:
				_kembali("macet")
	else:
		_t_macet = 0.0


func _kembali(sebab: String) -> void:
	var p: Vector3 = _aman[0]
	for i in range(_aman.size() - 1, -1, -1):
		if _aman[i].distance_to(global_position) > 2.0:
			p = _aman[i]
			break
	taruh(p + Vector3.UP * 0.05)
	_dalam = 0.0
	pulih.emit(sebab)
