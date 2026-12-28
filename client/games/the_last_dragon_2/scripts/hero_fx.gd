extends RefCounted
## Efek pertarungan The Last Dragon 3.0.0: percikan pijar, debu, tebasan bercahaya, gelombang kejut, lingkaran mantra, api, es,
## petir, dan kristal ungu Ametis. Tanpa darah. Semua membersihkan dirinya sendiri. Jumlah partikel mengikuti mutu (perf.gd).
## jurus() = efek khas tiap pahlawan ("Tebasan Kuat", "Badai Kristal", "Tirai Ungu", ...), dipakai dunia dan layar pertarungan.

const Perf = preload("res://scripts/perf.gd")
const SH := "res://games/the_last_dragon_2/scripts/visual/"
const DERAU := "res://games/the_last_dragon_2/assets/alam/derau.png"
const UNGU := Color("a45cff")
const ES := Color("9fe0ff")
const API := Color("ff7a22")

static var _shader := {}
static var _jala := {}


static func _bahan(nama: String, param := {}) -> ShaderMaterial:
	if not _shader.has(nama):
		_shader[nama] = load(SH + nama + ".gdshader")
	var m := ShaderMaterial.new()
	m.shader = _shader[nama]
	if nama in ["asap_efek", "tebas", "cincin", "selubung", "api"]:
		m.set_shader_parameter("derau", load(DERAU))
	for k: String in param:
		m.set_shader_parameter(k, param[k])
	return m


static func _rgb(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func _ramp(titik: Array, warna: Array) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(titik)
	g.colors = PackedColorArray(warna)
	return g


## Pemancar sekali ledak yang membuang dirinya sendiri.
static func _semprot(parent: Node, pos: Vector3, mesh: Mesh, jumlah: int, umur: float, laju: float, warna: Gradient) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = Perf.fx(jumlah)
	p.lifetime = umur
	p.one_shot = true
	p.explosiveness = 0.96
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = laju * 0.35
	p.initial_velocity_max = laju
	p.gravity = Vector3(0, -7.0, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.color_ramp = warna
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = pos
	p.emitting = true
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	return p


static func _kartu(nama: String, ukuran: Vector2, param := {}) -> QuadMesh:
	var kunci := "%s|%s|%s" % [nama, ukuran, param]
	if not _jala.has(kunci):
		var q := QuadMesh.new()
		q.size = ukuran
		q.material = _bahan(nama, param)
		_jala[kunci] = q
	return _jala[kunci]


## Kilatan cahaya singkat (mati di mutu Hemat).
static func _lampu(parent: Node, at: Vector3, warna: Color, kuat := 2.5, jangkau := 4.0, waktu := 0.3) -> void:
	if Perf.q() < 1:
		return
	var l := OmniLight3D.new()
	l.light_color = warna
	l.light_energy = kuat
	l.omni_range = jangkau
	l.shadow_enabled = false
	l.position = at
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, waktu).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)


## Bintang silau sekejap di titik benturan.
static func kilat_kena(parent: Node, at: Vector3, warna: Color, besar := 1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _kartu("titik_lembut", Vector2(0.5, 0.5), {"pijar": 0.0})
	var m := _bahan("titik_lembut", {"pijar": 0.0, "terang": 1.6})
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	mi.scale = Vector3.ONE * 0.5 * besar
	parent.add_child(mi)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 2.6 * besar, 0.07)
	tw.tween_property(mi, "scale", Vector3.ONE * 0.05, 0.13)
	tw.tween_callback(mi.queue_free)
	_lampu(parent, at, warna, 2.2 * besar, 3.2, 0.22)


## Semburan serpihan kecil (kayu, batu, daun, kilau emas): kepingan nyata, percikan pijar bila warnanya terang, dan debu.
static func burst(parent: Node3D, pos: Vector3, color: Color, amount := 10, speed := 2.6) -> void:
	var pijar := color.v > 0.92 or color.s > 0.72 and color.v > 0.75
	if pijar:
		var c := color.lightened(0.15)
		var p := _semprot(parent, pos, _kartu("percik", Vector2(0.020, 0.26)), amount + 4, 0.45, speed * 1.7,
			_ramp([0.0, 0.6, 1.0], [Color(c, 1.0), Color(color, 0.8), Color(color.darkened(0.5), 0.0)]))
		p.particle_flag_align_y = true
		p.damping_min = 2.0
		p.damping_max = 5.0
	else:
		var kunci := "keping" + color.to_html()
		if not _jala.has(kunci):
			var b := PrismMesh.new()
			b.size = Vector3(0.075, 0.055, 0.035)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = color.darkened(0.15)
			mat.roughness = 1.0
			b.material = mat
			_jala[kunci] = b
		var p := _semprot(parent, pos, _jala[kunci], amount, 0.75, speed, null)
		p.angular_velocity_min = -500.0
		p.angular_velocity_max = 500.0
		p.particle_flag_rotate_y = true
		p.gravity = Vector3(0, -9.0, 0)
	var d := color.lerp(Color("8f8068"), 0.75)
	debu(parent, pos, d, maxi(2, amount / 4), 0.35 if pijar else 0.5)


## Kepulan debu lembut.
static func debu(parent: Node3D, pos: Vector3, warna := Color("9c8a6c"), jumlah := 5, pekat := 0.5, besar := 0.55) -> void:
	var p := _semprot(parent, pos, _kartu("asap_efek", Vector2(0.6, 0.6)), jumlah, 0.9, 1.1,
		_ramp([0.0, 0.15, 1.0], [Color(warna, 0.0), Color(warna, pekat), Color(warna, 0.0)]))
	p.gravity = Vector3(0, 0.35, 0)
	p.damping_min = 1.5
	p.damping_max = 2.5
	p.scale_amount_min = besar
	p.scale_amount_max = besar * 1.9
	var k := Curve.new()
	k.add_point(Vector2(0, 0.45))
	k.add_point(Vector2(1, 1.0))
	p.scale_amount_curve = k


static func _bidang(parent: Node3D, pos: Vector3, warna: Color, radius: float, waktu: float, jenis: int, nama: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nama
	if not _jala.has("bidang"):
		var pl := PlaneMesh.new()
		pl.size = Vector2(2, 2)
		_jala["bidang"] = pl
	mi.mesh = _jala["bidang"]
	var m := _bahan("cincin", {"warna": _rgb(warna), "jenis": jenis, "maju": 0.0})
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(pos.x, maxf(pos.y, 0.0) + 0.07, pos.z)
	mi.scale = Vector3(radius * 1.08, 1.0, radius * 1.08)
	parent.add_child(mi)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("maju", v), 0.0, 1.0, waktu)
	tw.tween_callback(mi.queue_free)
	return mi


## Gelombang kejut yang melebar di tanah.
static func ring(parent: Node3D, pos: Vector3, color: Color, radius: float, time := 0.45) -> void:
	_bidang(parent, pos, color, radius, time * 1.25, 0, "Gelombang")


## Tanda bahaya di tanah: lingkaran merah yang terisi sampai serangan mendarat.
static func tanda(parent: Node3D, pos: Vector3, color: Color, radius: float, time: float) -> void:
	_bidang(parent, pos, color, radius, time, 2, "Tanda")


## Busur (juring) untuk jejak tebasan: 170 derajat di bidang datar, -Z..+Z menghadap ke +Z (depan).
static func _busur() -> ArrayMesh:
	if _jala.has("busur"):
		return _jala["busur"]
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var n := 26
	for i in n + 1:
		var t := float(i) / n
		var a := deg_to_rad(lerpf(-95.0, 95.0, t))
		var dir := Vector3(sin(a), 0, cos(a))
		v.append(dir * lerpf(0.62, 0.42, absf(t - 0.5) * 2.0))
		v.append(dir)
		uv.append(Vector2(t, 0))
		uv.append(Vector2(t, 1))
		if i < n:
			var b := i * 2
			ix.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_jala["busur"] = m
	return m


## Tebasan bercahaya: busur yang menyapu di depan penyerang. `roll` memiringkan bidangnya (tandanya = arah sapuan);
## roll 0 = tusukan (sinar lurus ke depan).
static func swoosh(parent: Node3D, from: Vector3, yaw: float, length: float, color: Color, roll := 0.0) -> void:
	if absf(roll) < 0.05:
		var fwd := Vector3(sin(yaw), 0, cos(yaw))
		_sinar(parent, from + fwd * 0.35, from + fwd * (length + 0.45), color, 0.10, 0.17)
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _busur()
	var m := _bahan("tebas", {"warna": _rgb(color), "maju": 0.0, "kuat": 1.0})
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var r := maxf(0.85, length * 0.6)
	mi.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, clampf(roll * 0.6, -1.2, 1.2)) * Basis.from_scale(Vector3(r if roll > 0.0 else -r, r, r))
	mi.position = from + Vector3(0, 0.12, 0)
	parent.add_child(mi)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("maju", v), 0.12, 1.0, 0.24).set_ease(Tween.EASE_OUT)
	tw.tween_callback(mi.queue_free)


## Selubung tenaga di sekitar pahlawan (perisai terangkat, mode Boost). Pemanggil menyalakan `visible`.
static func aura(color: Color, radius := 0.62) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 28
	s.rings = 14
	mi.mesh = s
	mi.material_override = _bahan("selubung", {"warna": color, "tirai": 0.0})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0, 0.55, 0)
	mi.visible = false
	return mi


## Kubah sekejap (Perisai Cahaya, Perisai Mantra).
static func kubah(parent: Node3D, at: Vector3, warna: Color, radius := 0.95, waktu := 1.1) -> void:
	var mi := aura(Color(warna, 0.42), radius)
	mi.visible = true
	mi.position = at + Vector3(0, 0.55, 0)
	parent.add_child(mi)
	_hidup(mi, waktu)


## Tirai cahaya tegak mengelilingi `at` ("Tirai Ungu").
static func tirai(parent: Node3D, at: Vector3, warna := UNGU, radius := 0.95, waktu := 1.6) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Tirai"
	if not _jala.has("tabung"):
		var c := CylinderMesh.new()
		c.top_radius = 1.12
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = 32
		c.rings = 1
		c.cap_top = false
		c.cap_bottom = false
		_jala["tabung"] = c
	mi.mesh = _jala["tabung"]
	mi.material_override = _bahan("selubung", {"warna": Color(warna, 0.6), "tirai": 1.0})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale = Vector3(radius, 2.0, radius)
	mi.position = at + Vector3(0, 0.98, 0)
	parent.add_child(mi)
	_hidup(mi, waktu)
	magic_circle(parent, at, warna, radius * 1.15, waktu)
	kilau(parent, at, warna, 16, radius, waktu * 0.7)
	_lampu(parent, at + Vector3(0, 0.8, 0), warna, 2.0, 3.5, waktu)


static func _hidup(mi: MeshInstance3D, waktu: float) -> void:
	var m := mi.material_override as ShaderMaterial
	m.set_shader_parameter("ada", 0.0)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("ada", v), 0.0, 1.0, waktu * 0.18)
	tw.tween_interval(waktu * 0.42)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("ada", v), 1.0, 0.0, waktu * 0.4)
	tw.tween_callback(mi.queue_free)


## Butir cahaya yang naik pelan dari tanah.
static func kilau(parent: Node3D, at: Vector3, warna: Color, jumlah := 14, radius := 0.8, umur := 0.9) -> void:
	var p := _semprot(parent, at + Vector3(0, 0.1, 0), _kartu("titik_lembut", Vector2(0.05, 0.05), {"pijar": 1.0}), jumlah, umur, 1.5,
		_ramp([0.0, 0.2, 1.0], [Color(warna, 0.0), Color(warna.lightened(0.2), 1.0), Color(warna, 0.0)]))
	p.explosiveness = 0.35
	p.spread = 12.0
	p.gravity = Vector3(0, 0.4, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_height = 0.1
	p.emission_ring_radius = radius
	p.emission_ring_inner_radius = radius * 0.4


## Peluru yang terbang dari `from` ke `to` (roadmap no. 157-158, 164, 166): panah bersayap dengan ekor angin; sihir = bola
## berpijar; api = bola api berlidah; es/kristal = pecahan tajam. Meledak kecil di sasaran.
static func bolt(parent: Node3D, from: Vector3, to: Vector3, color: Color, kind := "panah") -> void:
	var dist := from.distance_to(to)
	if dist < 0.05:
		return
	var magic := not kind.begins_with("panah")
	var big := kind.ends_with("besar") or kind == "api"
	var speed := 14.0 if not magic else 9.0
	var time := clampf(dist / speed, 0.06, 0.6)
	var node := Node3D.new()
	parent.add_child(node)
	node.position = from
	if dist > 0.01:
		node.look_at_from_position(from, to, Vector3.UP if absf((to - from).normalized().y) < 0.98 else Vector3.RIGHT)
	if magic:
		var orb := MeshInstance3D.new()
		if kind.begins_with("kristal") or kind.begins_with("es"):
			orb.mesh = _kristal()
			orb.material_override = _bahan("kristal_efek", {"warna": _rgb(color), "pijar": 1.6})
			orb.rotation.x = -PI / 2.0
			orb.scale = Vector3(0.09, 0.42, 0.09)
			orb.position.z = 0.2
		else:
			orb.mesh = _kartu("titik_lembut", Vector2(1, 1), {"pijar": 1.0})
			orb.material_override = _bahan("titik_lembut", {"pijar": 0.0, "terang": 1.5})
			orb.scale = Vector3.ONE * (0.62 if big else 0.42)
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(orb)
		for lapis in 2:  # ekor: butir pijar dan (untuk api) lidah api
			var t := CPUParticles3D.new()
			t.mesh = _kartu("titik_lembut", Vector2(0.10, 0.10) if lapis == 0 else Vector2(0.34, 0.34), {"pijar": 1.0 - lapis})
			t.amount = Perf.fx(18 if lapis == 0 else 14)
			t.lifetime = 0.38 if lapis == 0 else 0.24
			t.local_coords = false
			t.spread = 180.0
			t.initial_velocity_min = 0.2
			t.initial_velocity_max = 0.9
			t.gravity = Vector3(0, 0.8 if kind == "api" else 0.0, 0)
			t.color_ramp = _ramp([0.0, 0.4, 1.0], [Color(color.lightened(0.45), 1.0), Color(color, 0.7), Color(color.darkened(0.5), 0.0)])
			t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.add_child(t)
	else:
		var kayu := StandardMaterial3D.new()
		kayu.albedo_color = Color("7a5a36")
		var shaft := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.011
		bm.bottom_radius = 0.011
		bm.height = 0.72 if big else 0.56
		bm.radial_segments = 6
		bm.rings = 1
		shaft.mesh = bm
		shaft.rotation.x = PI / 2.0
		shaft.material_override = kayu
		node.add_child(shaft)
		var baja := StandardMaterial3D.new()
		baja.albedo_color = Color("c8ccd4")
		baja.metallic = 0.8
		baja.roughness = 0.3
		var tip := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(0.05, 0.11, 0.012)
		tip.mesh = pm
		tip.material_override = baja
		tip.rotation = Vector3(-PI / 2.0, 0, 0)
		tip.position = Vector3(0, 0, -bm.height * 0.5 - 0.05)  # look_at: depan = -Z
		node.add_child(tip)
		for k in 2:
			var bulu := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(0.075, 0.13)
			bulu.mesh = q
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color("d8d2c4")
			bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			bulu.material_override = bmat
			bulu.basis = Basis(Vector3.BACK, k * PI / 2.0) * Basis(Vector3.RIGHT, PI / 2.0)
			bulu.position.z = bm.height * 0.42
			node.add_child(bulu)
		_sinar(parent, from, to, color, 0.05 if not big else 0.13, time + 0.12)
	var tw := node.create_tween()
	tw.tween_property(node, "position", to, time)
	tw.tween_callback(func() -> void:
		var p := node.get_parent() as Node3D
		if p != null:
			if kind == "api":
				ledakan_api(p, to, 1.0)
			elif kind.begins_with("kristal"):
				pecahan(p, to, color, 12)
				kilat_kena(p, to, color, 1.0)
			else:
				kilat_kena(p, to, color, 1.2 if big else 0.7)
				burst(p, to, color, 14 if big else 7, 2.4 if magic else 1.6)
			if magic:
				ring(p, Vector3(to.x, 0.02, to.z), color, 1.5 if big else 0.9, 0.3)
		node.queue_free())


## Percikan saat musuh terkena (tanpa darah): butir pijar dan debu; makhluk batu/kerangka memercikkan serpihan abu-abu.
static func blood(parent: Node3D, pos: Vector3, amount := 8, stone := false) -> void:
	if stone:
		burst(parent, pos, Color("8f8d86"), amount, 2.4)
	else:
		var p := _semprot(parent, pos, _kartu("percik", Vector2(0.026, 0.20)), amount, 0.35, 3.6,
			_ramp([0.0, 1.0], [Color(1.0, 0.86, 0.6, 1.0), Color(0.9, 0.4, 0.1, 0.0)]))
		p.particle_flag_align_y = true


## Lingkaran mantra berukir rune di tanah (roadmap no. 166): muncul, berputar, lalu memudar, dengan butir cahaya.
static func magic_circle(parent: Node3D, pos: Vector3, color: Color, radius := 1.0, time := 0.9) -> void:
	_bidang(parent, pos, color, radius, time, 1, "Mantra")
	kilau(parent, pos, color, 14, radius * 0.9, time * 0.8)


## Kobaran di titik benturan: lidah api, bara, dan asap.
static func ledakan_api(parent: Node3D, at: Vector3, besar := 1.0) -> void:
	kilat_kena(parent, at, API, 1.6 * besar)
	var p := _semprot(parent, at, _kartu("titik_lembut", Vector2(0.55, 0.55), {"pijar": 0.0}), 16, 0.45, 2.4 * besar,
		_ramp([0.0, 0.3, 0.7, 1.0], [Color(1.0, 0.85, 0.5, 1.0), Color(1.0, 0.5, 0.12, 0.9), Color(0.8, 0.16, 0.03, 0.5), Color(0.2, 0.02, 0.0, 0.0)]))
	p.gravity = Vector3(0, 2.2, 0)
	p.damping_min = 3.0
	p.damping_max = 5.0
	p.scale_amount_max = 1.7 * besar
	burst(parent, at, Color("ffa040"), int(14 * besar), 4.2)
	debu(parent, at + Vector3(0, 0.2, 0), Color("2c2622"), 6, 0.55, 0.9 * besar)


## Semburan api naga (v0.76.0): kobaran dari mulut `from` ke arah `to` (putih-kuning -> jingga -> merah -> asap), cahaya
## jingga yang berkedip, dan gelombang api di tanah tempat semburan mendarat.
static func fire_breath(parent: Node3D, from: Vector3, to: Vector3, length := 0.0) -> void:
	var dir := to - from
	var dist := maxf(1.0, length if length > 0.0 else dir.length())
	dir = dir.normalized() if dir.length() > 0.001 else Vector3(0, 0, 1)
	var v := dist / 0.5
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.22))
	grow.add_point(Vector2(0.5, 0.9))
	grow.add_point(Vector2(1.0, 1.7))
	for lapis in 3:  # inti terang, kobaran jingga, asap gelap di ujung
		var mesh: Mesh = [_kartu("titik_lembut", Vector2(0.42, 0.42), {"pijar": 0.0}), _kartu("titik_lembut", Vector2(0.75, 0.75), {"pijar": 0.0}), _kartu("asap_efek", Vector2(0.9, 0.9))][lapis]
		var r: Gradient = [
			_ramp([0.0, 0.5, 1.0], [Color(1.0, 0.95, 0.72, 1.0), Color(1.0, 0.72, 0.25, 0.9), Color(1.0, 0.3, 0.05, 0.0)]),
			_ramp([0.0, 0.35, 0.75, 1.0], [Color(1.0, 0.62, 0.18, 0.9), Color(1.0, 0.36, 0.06, 0.85), Color(0.7, 0.12, 0.02, 0.45), Color(0.2, 0.02, 0.0, 0.0)]),
			_ramp([0.0, 0.55, 0.8, 1.0], [Color(0.1, 0.07, 0.06, 0.0), Color(0.12, 0.09, 0.08, 0.0), Color(0.14, 0.11, 0.1, 0.45), Color(0.18, 0.16, 0.15, 0.0)])][lapis]
		var p := _semprot(parent, from, mesh, [34, 44, 14][lapis], [0.5, 0.6, 1.0][lapis], v * [1.05, 1.0, 0.8][lapis], r)
		p.explosiveness = 0.0
		p.direction = dir
		p.spread = [6.0, 12.0, 14.0][lapis]
		p.initial_velocity_min = v * 0.72
		p.gravity = Vector3(0, 1.3, 0)
		p.damping_min = 1.0
		p.damping_max = 3.0
		p.scale_amount_curve = grow
	var land := from + dir * dist
	_lampu(parent, from.lerp(land, 0.5), Color("ff8a2a"), 3.4, 5.5, 0.8)
	ring(parent, Vector3(land.x, 0.0, land.z), Color("ff6a1a"), 1.5, 0.6)
	burst(parent, Vector3(land.x, 0.2, land.z), Color("ffa040"), 12, 3.0)


# --- kristal & es ---

## Batang kristal enam sisi berujung lancip, tinggi 1, alas di y = 0 (normal datar: muka tajam).
static func _kristal() -> ArrayMesh:
	if _jala.has("kristal"):
		return _jala["kristal"]
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	for i in 6:
		var a := TAU * i / 6.0
		var b := TAU * (i + 1) / 6.0
		var p := [Vector3(cos(a) * 0.72, 0, sin(a) * 0.72), Vector3(cos(b) * 0.72, 0, sin(b) * 0.72), Vector3(cos(b), 0.66, sin(b)), Vector3(cos(a), 0.66, sin(a)), Vector3(0.12, 1.0, -0.08)]
		for tri: Array in [[0, 2, 1], [0, 3, 2], [3, 4, 2]]:
			var n: Vector3 = ((p[tri[2]] - p[tri[0]]) as Vector3).cross(p[tri[1]] - p[tri[0]]).normalized()
			for k: int in tri:
				v.append(p[k])
				nr.append(n)
				uv.append(Vector2(0, 1.0 - (p[k] as Vector3).y))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nr
	arr[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_jala["kristal"] = m
	return m


## Kristal/es yang mencuat dari tanah di sekeliling `at`, berdiri sejenak, lalu pecah.
static func kristal(parent: Node3D, at: Vector3, warna := UNGU, radius := 0.75, jumlah := 9, tinggi := 1.1) -> void:
	var root := Node3D.new()
	root.name = "Kristal"
	root.position = Vector3(at.x, 0.0, at.z)
	parent.add_child(root)
	var mat := _bahan("kristal_efek", {"warna": _rgb(warna), "pijar": 1.0})
	for i in jumlah:
		var mi := MeshInstance3D.new()
		mi.mesh = _kristal()
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a := TAU * i / float(jumlah) + randf_range(-0.25, 0.25)
		var luar := i % 3 != 0
		var r := radius * (randf_range(0.75, 1.05) if luar else randf_range(0.25, 0.5))
		var h := tinggi * (randf_range(0.45, 0.8) if luar else randf_range(0.8, 1.15))
		var tebal := h * randf_range(0.10, 0.16)
		mi.position = Vector3(cos(a) * r, -0.05, sin(a) * r)
		mi.rotation = Vector3(sin(a) * 0.42 * r / radius, randf() * TAU, -cos(a) * 0.42 * r / radius)
		mi.scale = Vector3(tebal, 0.02, tebal)
		root.add_child(mi)
		var tw := mi.create_tween()
		tw.tween_interval(0.022 * i)
		tw.tween_property(mi, "scale", Vector3(tebal, h, tebal), 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tr := root.create_tween()
	tr.tween_interval(0.62)
	tr.tween_method(func(k: float) -> void: mat.set_shader_parameter("pijar", k), 1.0, 3.2, 0.12)
	tr.tween_callback(func() -> void:
		pecahan(parent, root.position + Vector3(0, tinggi * 0.45, 0), warna, 22, radius)
		root.queue_free())
	debu(parent, root.position + Vector3(0, 0.1, 0), warna.lerp(Color("8a7f78"), 0.6), 6, 0.45, 0.8)
	_lampu(parent, root.position + Vector3(0, 0.7, 0), warna, 3.0, 4.0, 0.9)


## Pecahan kristal/es beterbangan.
static func pecahan(parent: Node3D, at: Vector3, warna := UNGU, jumlah := 16, radius := 0.2) -> void:
	var kunci := "keping_kristal" + warna.to_html()
	if not _jala.has(kunci):
		var m := (_kristal() as ArrayMesh).duplicate() as ArrayMesh
		m.surface_set_material(0, _bahan("kristal_efek", {"warna": _rgb(warna), "pijar": 1.5}))
		_jala[kunci] = m
	var p := _semprot(parent, at, _jala[kunci], jumlah, 0.7, 3.4, null)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius
	p.spread = 180.0
	p.scale_amount_min = 0.035
	p.scale_amount_max = 0.11
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	var k := Curve.new()
	k.add_point(Vector2(0, 1))
	k.add_point(Vector2(0.7, 0.9))
	k.add_point(Vector2(1, 0))
	p.scale_amount_curve = k
	kilau(parent, at - Vector3(0, 0.3, 0), warna, 10, radius + 0.2, 0.7)


# --- petir & serangan udara (paket adventure 1.4.0) ---

## Titik-titik kilat berzigzag dari `from` ke `to`.
static func _zigzag(from: Vector3, to: Vector3, n: int, lebar: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in n + 1:
		var t := float(i) / float(n)
		var p := from.lerp(to, t)
		if i > 0 and i < n:
			p += Vector3(randf_range(-1.0, 1.0), randf_range(-0.3, 0.3), randf_range(-1.0, 1.0)) * lebar * (1.0 - absf(t - 0.5))
		pts.append(p)
	return pts


## Gabungkan beberapa jalur [titik, separuh lebar] menjadi satu jala pita (satu panggilan gambar).
static func _pita(jalur: Array) -> ArrayMesh:
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var wr := PackedColorArray()
	var ix := PackedInt32Array()
	for j: Array in jalur:
		var pts: PackedVector3Array = j[0]
		var lebar: float = j[1]
		for i in pts.size():
			var b := v.size()
			var arah := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var t := float(i) / maxf(1.0, pts.size() - 1.0)
			for s in 2:
				v.append(pts[i])
				nr.append(arah)
				uv.append(Vector2(s, t))
				uv2.append(Vector2(lebar * (1.0 - 0.45 * t), 0))
				wr.append(Color(1, 1, 1, 1.0 if j.size() < 3 else smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.8, 1.0, t))))
			if i < pts.size() - 1:
				ix.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nr
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = wr
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _jala_pita(parent: Node, jalur: Array, warna: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _pita(jalur)
	mi.material_override = _bahan("kilat", {"warna": _rgb(warna), "ada": 1.0})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 1.0
	parent.add_child(mi)
	return mi


## Sinar lurus yang cepat memudar (tusukan, jejak panah).
static func _sinar(parent: Node3D, a: Vector3, b: Vector3, warna: Color, lebar: float, waktu: float) -> void:
	var pts := PackedVector3Array()
	for i in 7:
		pts.append(a.lerp(b, i / 6.0))
	var mi := _jala_pita(parent, [[pts, lebar, true]], warna)
	var m := mi.material_override as ShaderMaterial
	var tw := mi.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("ada", v), 1.0, 0.0, waktu).set_ease(Tween.EASE_IN)
	tw.tween_callback(mi.queue_free)


## Sambaran petir dari langit ke titik `at`: kilat bercabang yang berkedip, cahaya kilat, gelombang dan percikan di tanah.
static func lightning(parent: Node3D, at: Vector3, height := 9.0, color := Color("6fb8ff")) -> void:
	var root := Node3D.new()
	root.name = "Petir"
	parent.add_child(root)
	var top := at + Vector3(randf_range(-1.2, 1.2), height, randf_range(-1.2, 1.2))
	var pts := _zigzag(top, at, 13, 0.9)
	var jalur: Array = [[pts, 0.30]]
	for k in 4:  # cabang
		var s := pts[2 + k * 2]
		jalur.append([_zigzag(s, s + Vector3(randf_range(-2.0, 2.0), -randf_range(1.0, 2.4), randf_range(-2.0, 2.0)), 6, 0.45), 0.13])
	var mi := _jala_pita(root, jalur, color)
	var m := mi.material_override as ShaderMaterial
	var lampu := OmniLight3D.new()
	lampu.light_color = color
	lampu.light_energy = 6.0
	lampu.omni_range = 9.0
	lampu.position = at + Vector3(0, 1.5, 0)
	root.add_child(lampu)
	ring(parent, at + Vector3(0, 0.02, 0), color, 2.8, 0.5)
	kilat_kena(parent, at + Vector3(0, 0.3, 0), color, 2.2)
	burst(parent, at + Vector3(0, 0.3, 0), Color("e8f6ff"), 22, 5.0)
	debu(parent, at + Vector3(0, 0.1, 0), Color("6a6460"), 7, 0.5, 0.9)
	var tw := root.create_tween()  # berkedip: tampil - hilang - tampil, lalu cahaya meredup
	tw.tween_interval(0.12)
	tw.tween_callback(func() -> void: root.visible = false)
	tw.tween_interval(0.04)
	tw.tween_callback(func() -> void: root.visible = true)
	tw.tween_method(func(v: float) -> void:
		m.set_shader_parameter("ada", v)
		lampu.light_energy = 6.0 * v, 1.0, 0.0, 0.32)
	tw.tween_callback(root.queue_free)


## Percikan listrik kecil di sekitar `at` (pukulan selama Boost).
static func sparks(parent: Node3D, at: Vector3, color := Color("9fdcff")) -> void:
	var jalur: Array = []
	for k in 4:
		var a := randf() * TAU
		var from := at + Vector3(cos(a), randf_range(-0.2, 0.3), sin(a)) * 0.2
		var to := at + Vector3(cos(a), randf_range(-0.3, 0.5), sin(a)) * randf_range(0.6, 1.0)
		jalur.append([_zigzag(from, to, 5, 0.16), 0.045])
	var mi := _jala_pita(parent, jalur, color)
	var tw := mi.create_tween()
	tw.tween_interval(0.12)
	tw.tween_callback(mi.queue_free)


## Jejak menukik serangan udara dari `from` ke `to` (tinju meteor: api; tendangan terbang: angin).
static func dive_trail(parent: Node3D, from: Vector3, to: Vector3, color: Color) -> void:
	_sinar(parent, from, to, color, 0.34, 0.3)
	kilat_kena(parent, to, color, 1.4)
	debu(parent, to - Vector3(0, 0.3, 0), Color("9c8a6c"), 8, 0.55, 0.9)


# --- jurus khas pahlawan ---

## Efek jurus `aksi` ("skill1" / "skill2") milik pahlawan `hero`. `dari` = kaki penyerang, `ke` = kaki sasaran,
## `tinggi` = tinggi badan sasaran. Hanya tampilan; hasil tetap dihitung aturan.
static func jurus(parent: Node3D, hero: String, aksi: String, dari: Vector3, ke: Vector3, tinggi := 1.0) -> void:
	var arah := ke - dari
	var yaw := atan2(arah.x, arah.z)
	var dada := ke + Vector3(0, tinggi * 0.55, 0)
	if aksi == "skill1":
		match hero:
			"pendekar_kapak":
				swoosh(parent, dari + Vector3(0, 0.7, 0), yaw, 2.2, Color("ff9440"), 1.35)
				ring(parent, ke, Color("ff8a3c"), 2.2, 0.45)
				burst(parent, ke + Vector3(0, 0.1, 0), Color("7a6a58"), 18, 4.0)
				kilat_kena(parent, dada, Color("ff9440"), 1.4)
			"pemanah":
				bolt(parent, dari + Vector3(0, 0.8, 0), dada, Color("ffe27a"), "panah_besar")
				ring(parent, dari, Color("bfe8b0"), 1.0, 0.3)
			"pendekar_tombak":
				for k in 3:
					var geser := Vector3(cos(yaw), 0, -sin(yaw)) * (k - 1) * 0.16 + Vector3(0, (k % 2) * 0.12, 0)
					_sinar(parent, dari + Vector3(0, 0.65, 0) + geser, dada + arah.normalized() * 0.5 + geser, Color("9fd4ff"), 0.10, 0.2 + k * 0.05)
				sparks(parent, dada, Color("9fdcff"))
				kilat_kena(parent, dada, Color("9fd4ff"), 1.2)
			"penyihir":
				ledakan_api(parent, dada, 1.35)
				ring(parent, ke, API, 2.0, 0.45)
			"ametis":  # Badai Kristal
				magic_circle(parent, ke, UNGU, 1.35, 1.0)
				kristal(parent, ke, UNGU, 0.85, 11, maxf(1.0, tinggi * 0.95))
				ring(parent, ke, UNGU, 2.2, 0.5)
			_:  # Tebasan Kuat
				swoosh(parent, dari + Vector3(0, 0.7, 0), yaw, 2.2, Color("ffcf6a"), 0.75)
				swoosh(parent, dari + Vector3(0, 0.7, 0), yaw, 2.4, Color("fff0c0"), -0.75)
				kilat_kena(parent, dada, Color("ffd88a"), 1.4)
		return
	match hero:
		"pendekar_kapak":  # Teriakan Perang
			ring(parent, dari, Color("ff5a34"), 2.8, 0.6)
			ring(parent, dari, Color("ffb060"), 1.7, 0.45)
			debu(parent, dari + Vector3(0, 0.1, 0), Color("8f7a5e"), 9, 0.5, 0.9)
		"pemanah":  # Kabut Pelindung
			debu(parent, dari + Vector3(0, 0.4, 0), Color("c9d6cf"), 16, 0.6, 1.3)
			kilau(parent, dari, Color("bfe8b0"), 14, 0.7, 1.0)
		"pendekar_tombak":  # Putaran Tombak
			swoosh(parent, dari + Vector3(0, 0.6, 0), yaw, 2.0, Color("9fd4ff"), 0.12)
			swoosh(parent, dari + Vector3(0, 0.6, 0), yaw + PI, 2.0, Color("d8ecff"), 0.12)
			ring(parent, dari, Color("9fd4ff"), 1.6, 0.4)
		"penyihir":
			kubah(parent, dari, Color("6aa8ff"), 0.95, 1.3)
			magic_circle(parent, dari, Color("6aa8ff"), 1.1, 1.2)
		"ametis":
			tirai(parent, dari, UNGU, 0.95, 1.7)
		_:  # Perisai Cahaya
			kubah(parent, dari, Color("ffd27a"), 0.95, 1.3)
			kilau(parent, dari, Color("ffe0a0"), 16, 0.8, 1.0)
			_lampu(parent, dari + Vector3(0, 0.8, 0), Color("ffd27a"), 2.0, 3.5, 1.0)
