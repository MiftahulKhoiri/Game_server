extends Camera3D
## Kamera pemain: 0 luar (mengikuti), 1 kabin (bisa menoleh), 2 bebas (mengitari).

const NAMA := ["Luar", "Kabin", "Bebas"]

var sasaran: RigidBody3D
var data: Dictionary
var mode := 0
var ayun: Node3D                  # badan truk yang bergoyang: kamera kabin ikut mengayun
var geser := Vector2.ZERO         # putaran dari usapan jari (radian)
var _yaw := 0.0
var _pos := Vector3.ZERO
var _lepas := 0.0                 # waktu sejak usapan terakhir
var _halus_y := 0.0
var _fov := 62.0


func pasang(k: RigidBody3D, d: Dictionary) -> void:
	sasaran = k
	data = d
	near = 0.08
	far = 1500.0
	_reset()


func _reset() -> void:
	geser = Vector2.ZERO
	var t := sasaran.global_transform
	_yaw = atan2(t.basis.z.x, t.basis.z.z)
	_pos = t.origin
	_halus_y = t.origin.y
	_lepas = 9.0


func ganti() -> int:
	mode = (mode + 1) % 3
	geser = Vector2.ZERO
	if mode == 2:
		geser = Vector2(0.6, 0.12)
	_lepas = 9.0
	return mode


func usap(d: Vector2) -> void:
	_lepas = 0.0
	geser.x -= d.x * 0.0055
	geser.y = clampf(geser.y + d.y * 0.004, -0.55, 1.15)
	if mode == 1:
		geser.x = clampf(geser.x, -2.5, 2.5)
		geser.y = clampf(geser.y, -0.6, 0.6)


func _process(dt: float) -> void:
	if sasaran == null or data.is_empty():
		return
	_lepas += dt
	var t := sasaran.get_global_transform_interpolated() if sasaran.is_physics_interpolated_and_enabled() else sasaran.global_transform
	if mode == 1:
		if ayun != null and is_instance_valid(ayun):
			t = t * ayun.transform
		if _lepas > 2.5:
			geser = geser.lerp(Vector2.ZERO, 1.0 - exp(-dt * 3.0))
		var m: Array = data.kamera.mata
		# sedikit menoleh ke arah belokan
		var toleh: float = -sasaran.sudut_setir * 0.35 + geser.x
		var b := t.basis * Basis(Vector3.UP, toleh) * Basis(Vector3.RIGHT, -0.13 - geser.y)
		global_transform = Transform3D(b.orthonormalized(), t * Vector3(m[0] * 0.86, m[1] + 0.035, m[2] + 0.10))
		_fov = lerpf(_fov, 77.0, 1.0 - exp(-dt * 6.0))
		fov = _fov
		return
	var laju: float = sasaran.laju
	if mode == 0 and _lepas > 1.8 and absf(laju) > 1.5:
		geser = geser.lerp(Vector2.ZERO, 1.0 - exp(-dt * 2.5))
	var tuju := atan2(t.basis.z.x, t.basis.z.z)
	if mode == 0 and laju < -1.5 and false:
		tuju += PI
	_yaw = lerp_angle(_yaw, tuju, 1.0 - exp(-dt * (4.2 if mode == 0 else 1.2)))
	_halus_y = lerpf(_halus_y, t.origin.y, 1.0 - exp(-dt * 9.0))
	var pusat := Vector3(t.origin.x, _halus_y, t.origin.z)
	var jauh: float = data.kamera.jauh + clampf(laju, 0, 30) * 0.045
	var naik: float = data.kamera.tinggi
	var pitch := 0.17 + geser.y
	var a := _yaw + geser.x
	var arah := Vector3(sin(a) * cos(pitch), sin(pitch), cos(a) * cos(pitch))
	var lihat := pusat + Vector3.UP * (naik * 0.58)
	var ingin := lihat + arah * jauh
	# jangan menembus tanah/bangunan
	var q := PhysicsRayQueryParameters3D.create(lihat, ingin, 1, [sasaran.get_rid()])
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	if not h.is_empty():
		ingin = lihat + (h.position - lihat) * 0.92 + Vector3.UP * 0.15
	global_position = ingin
	look_at(lihat, Vector3.UP)
	_fov = lerpf(_fov, 60.0 + clampf(absf(laju), 0, 33) * 0.42, 1.0 - exp(-dt * 3.0))
	fov = _fov


func kejut() -> void:
	_reset()
