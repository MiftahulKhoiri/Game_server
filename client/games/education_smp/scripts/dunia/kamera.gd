extends Camera3D
## Kamera orang ketiga: berputar mengikuti usapan, pelan-pelan kembali ke belakang pemain, tidak menembus dinding, dan
## membingkai dua orang saat bercakap.

var pemain: CharacterBody3D
var yaw := 0.0
var pitch := -0.20
var jarak := 3.5
var lawan: Node3D = null             # teman bicara
var _j := 3.5
var _tahan := 0.0                    # detik sejak usapan terakhir
var _pusat := Vector3.ZERO
var _w := 0.0                        # 0 jelajah .. 1 bicara
var _bentuk := SphereShape3D.new()
var _sisi := 1.0
var _pos_b := Vector3.ZERO
var _lihat_b := Vector3.ZERO


func siapkan(p: CharacterBody3D) -> void:
	pemain = p
	fov = 60.0
	near = 0.12
	far = 1500.0
	_bentuk.radius = 0.20
	process_priority = 10
	langsung()


func langsung() -> void:
	_pusat = pemain.global_position
	yaw = pemain.hadap()
	pitch = -0.20
	_w = 0.0
	_j = jarak
	_letak(1.0)


func usap(d: Vector2) -> void:
	yaw = wrapf(yaw - d.x * 0.0052, -PI, PI)
	pitch = clampf(pitch - d.y * 0.0040, -1.05, 0.42)
	_tahan = 0.0


func _physics_process(dt: float) -> void:
	if pemain == null:
		return
	_tahan += dt
	var v: float = pemain.laju()
	if _tahan > 1.1 and v > 1.2 and lawan == null and pemain.arahan.y > -0.35:
		var b: float = wrapf(pemain.hadap() - yaw, -PI, PI)
		yaw = wrapf(yaw + b * (1.0 - exp(-dt * clampf(v * 0.24, 0.3, 1.7))), -PI, PI)
		pitch = lerpf(pitch, -0.20, 1.0 - exp(-dt * 0.7))
	pemain.yaw_kamera = yaw
	_letak(dt)


func _letak(dt: float) -> void:
	var p: Vector3 = pemain.global_position
	var e := 1.0 - exp(-dt * 16.0)
	_pusat = Vector3(p.x, lerpf(_pusat.y, p.y, e if absf(p.y - _pusat.y) < 3.0 else 1.0), p.z)
	var tuju_j: float = jarak + (1.1 if pemain.bersepeda else 0.0) + clampf(pemain.laju() - 3.0, 0.0, 6.0) * 0.10
	var poros := _pusat + Vector3.UP * (1.42 if not pemain.bersepeda else 1.62)
	var b := Basis.from_euler(Vector3(pitch, yaw, 0))
	poros += b.x * _bebas(poros, b.x, 0.34)      # sedikit di atas bahu kanan supaya yang di depan terlihat
	var arah := b * Vector3(0.10, 0.04, 1.0).normalized()
	var bebas: float = _bebas(poros, arah, tuju_j)
	# mendekat seketika, menjauh perlahan
	_j = bebas if bebas < _j else lerpf(_j, bebas, 1.0 - exp(-dt * 4.0))
	var t := Transform3D(b, poros + arah * _j)
	_w = move_toward(_w, 1.0 if lawan != null else 0.0, dt * 2.4)
	if lawan != null and is_instance_valid(lawan):
		_bingkai()
	if _w > 0.001:
		var w := smoothstep(0.0, 1.0, _w)
		var tb := Transform3D(Basis.looking_at(_lihat_b - _pos_b, Vector3.UP), _pos_b)
		t = t.interpolate_with(tb, w)
	global_transform = t
	fov = lerpf(60.0, 29.0, smoothstep(0.0, 1.0, _w))
	pemain.orang.visible = _j > 0.75 or _w > 0.5
	pemain.sepeda.visible = pemain.bersepeda and pemain.orang.visible


## Dari balik bahu pemain, menghadap lawan bicara; pilih sisi yang tidak terhalang.
func _bingkai() -> void:
	var a: Vector3 = pemain.global_position
	var l := lawan.global_position
	var d := l - a
	d.y = 0.0
	if d.length() < 0.2:
		d = Vector3.FORWARD
	d = d.normalized()
	var kn := d.cross(Vector3.UP)
	_lihat_b = l + Vector3.UP * 1.12 - d * 0.25
	var best := -1.0
	for s in [_sisi, -_sisi]:
		var o := a + Vector3.UP * 1.45
		var ar: Vector3 = (kn * s * 0.90 - d * 0.95 + Vector3.UP * 0.08)
		var f := _bebas(o, ar.normalized(), ar.length())
		if f > best + 0.25:
			best = f
			_sisi = s
			_pos_b = o + ar.normalized() * f


func _bebas(o: Vector3, arah: Vector3, j: float) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _bentuk
	q.transform = Transform3D(Basis.IDENTITY, o)
	q.motion = arah * j
	q.collision_mask = 1
	var h := get_world_3d().direct_space_state.cast_motion(q)
	return maxf(0.15, h[0] * j) if not h.is_empty() else j
