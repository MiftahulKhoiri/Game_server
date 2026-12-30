extends Node3D
## Suasana: matahari, langit berawan, kabut, siang-malam, hujan. jam 0..24.

signal malam_berubah(malam: bool)

const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
# jam: [atas, kaki, awan terang, awan gelap, cahaya, kuat cahaya, sekitar, kuat sekitar]
const KUNCI := [
	[0.0, "0b142a", "1c2a4a", "1a2233", "0a0f1a", "a4bcec", 1.40, "8a9cca", 2.05],
	[4.8, "0a1224", "1c2440", "2a3048", "121828", "a4bcec", 1.40, "8a9cca", 2.05],
	[5.8, "27406e", "d98a5c", "f0b08a", "5a4a5c", "ffb070", 0.45, "8a7a80", 0.50],
	[7.5, "2c5fa8", "b4cbe0", "fff4e4", "8c98a8", "ffe2b8", 1.25, "a8b4c4", 0.62],
	[12.0, "215099", "a9c6e2", "ffffff", "8f9cab", "fff6e6", 1.55, "aebccb", 0.68],
	[15.8, "29589e", "b9c9d8", "fff6e8", "8c97a6", "ffe6c0", 1.35, "aab4c0", 0.64],
	[17.6, "2f4478", "e58a4c", "ffb27a", "64505c", "ff9a50", 0.75, "90787a", 0.52],
	[18.6, "15203e", "54465e", "4a4058", "1a1c2c", "a4bcec", 1.32, "8c98c4", 1.95],
	[24.0, "0b142a", "1c2a4a", "1a2233", "0a0f1a", "a4bcec", 1.40, "8a9cca", 2.05],
]

var jam := 9.0
var laju_jam := 24.0 / (60.0 * 24.0)   # satu hari = 24 menit
var jalan := true
var hujan := 0.0
var hujan_tuju := 0.0
var basah := 0.0
var malam := false
var bahan_basah: Array[ShaderMaterial] = []
var bahan_air: Array[ShaderMaterial] = []
var bahan_terjun: ShaderMaterial        # air terjun peta gunung
var matahari: DirectionalLight3D
var env: Environment
var langit: ShaderMaterial
var tirai: MeshInstance3D
var jarak_kabut := 1.0
var terang_malam := 1.0          # pilihan pemain: 0,65 gelap, 1 sedang, 1,5 terang
var wajah: Dictionary = {}       # rona khas peta: atas, kaki, surya (pengali RGB siang), kabut, awan
var _t := 99.0
var _t_cuaca := 60.0
var cuaca_acak := true
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	matahari = DirectionalLight3D.new()
	matahari.shadow_enabled = true
	matahari.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	matahari.directional_shadow_max_distance = 55.0
	matahari.directional_shadow_fade_start = 0.75
	matahari.shadow_bias = 0.06
	matahari.shadow_normal_bias = 1.6
	matahari.shadow_blur = 1.2
	add_child(matahari)
	langit = ShaderMaterial.new()
	langit.shader = load("res://games/juragan_cargo/shader/langit.gdshader")
	langit.set_shader_parameter("derau", Bahan._tex("derau"))
	var sk := Sky.new()
	sk.sky_material = langit
	sk.radiance_size = Sky.RADIANCE_SIZE_128
	sk.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sk
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.45
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 5.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	tirai = MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 1.0
	cy.bottom_radius = 1.0
	cy.height = 1.0
	cy.radial_segments = 20
	cy.rings = 1
	cy.cap_bottom = false
	cy.cap_top = false
	tirai.mesh = cy
	var hm := ShaderMaterial.new()
	hm.shader = load("res://games/juragan_cargo/shader/hujan.gdshader")
	tirai.material_override = hm
	tirai.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tirai.extra_cull_margin = 100.0
	tirai.visible = false
	add_child(tirai)
	_rng.randomize()
	terapkan()


func _process(dt: float) -> void:
	if jalan:
		jam = fposmod(jam + laju_jam * dt, 24.0)
		if cuaca_acak:
			_t_cuaca -= dt
			if _t_cuaca <= 0.0:
				_ganti_cuaca()
	hujan = move_toward(hujan, hujan_tuju, dt / 9.0)
	basah = move_toward(basah, 1.0 if hujan > 0.15 else 0.0, dt / (14.0 if hujan > 0.15 else 55.0))
	_t += dt
	if _t > 0.5:
		_t = 0.0
		terapkan()
	tirai.visible = hujan > 0.02
	if tirai.visible:
		var k := get_viewport().get_camera_3d()
		if k != null:
			tirai.global_transform = Transform3D(Basis.IDENTITY, k.global_position)
		(tirai.material_override as ShaderMaterial).set_shader_parameter("kuat", hujan)


## Cuaca acak: hujan atau cerah berganti. Setelah satu menit pertama peluang hujan 45%, lalu tiap 2 sampai 5 menit.
func _ganti_cuaca() -> void:
	hujan_tuju = 0.0 if hujan_tuju > 0.0 else (_rng.randf_range(0.55, 1.0) if _rng.randf() < 0.45 else 0.0)
	_t_cuaca = _rng.randf_range(100, 170) if hujan_tuju > 0.0 else _rng.randf_range(120, 260)


func atur_hujan(v: float, langsung := false) -> void:
	hujan_tuju = v
	if langsung:
		hujan = v
		basah = 1.0 if v > 0.0 else 0.0
	terapkan()


func terapkan() -> void:
	var i := 0
	while KUNCI[i + 1][0] < jam:
		i += 1
	var a: Array = KUNCI[i]
	var b: Array = KUNCI[i + 1]
	var f: float = clampf((jam - a[0]) / (b[0] - a[0]), 0, 1)
	var c := []
	for k in range(1, 9):
		if k == 6 or k == 8:
			c.append(lerpf(a[k], b[k], f))
		else:
			c.append(Color(a[k]).lerp(Color(b[k]), f))
	if not wajah.is_empty():
		var siang := 1.0 - clampf(maxf((6.2 - jam) / 0.9, (jam - 17.7) / 0.9), 0.0, 1.0)
		for q in [[0, "atas"], [1, "kaki"], [4, "surya"]]:
			var w: Array = wajah.get(q[1], [1, 1, 1])
			c[q[0]] = (c[q[0]] as Color) * Color(lerpf(1, w[0], siang), lerpf(1, w[1], siang), lerpf(1, w[2], siang))
	var h := hujan
	var abu: float = (c[1] as Color).get_luminance()
	var mendung := Color(abu * 0.80, abu * 0.84, abu * 0.90)
	langit.set_shader_parameter("atas", (c[0] as Color).lerp(mendung * 0.8, h))
	langit.set_shader_parameter("kaki", (c[1] as Color).lerp(mendung, h))
	langit.set_shader_parameter("bawah", (c[1] as Color).lerp(mendung, h) * 0.55)
	langit.set_shader_parameter("awan_terang", (c[2] as Color).lerp(mendung, h * 0.9))
	langit.set_shader_parameter("awan_gelap", (c[3] as Color).lerp(mendung * 0.65, h * 0.8))
	langit.set_shader_parameter("tutup", lerpf(wajah.get("awan", 0.46), 1.0, h))
	langit.set_shader_parameter("geser", fmod(jam * 0.06, 1.0))
	var m := jam < 5.4 or jam > 18.3
	langit.set_shader_parameter("bintang", clampf(1.0 - abu * 8.0, 0.0, 1.0) * (1.0 - h))
	langit.set_shader_parameter("matahari_warna", (c[4] as Color) * (0.12 if m else 1.0) * (1.0 - h))
	# arah: matahari terbit timur (+X) tenggelam barat, bulan di malam hari
	var sd := (jam - 5.6) / 12.8 * PI if not m else fposmod(jam - 18.3, 24.0) / 11.1 * PI
	var ar := Vector3(cos(sd), sin(sd) * 0.92 + 0.10, 0.42).normalized()
	matahari.look_at_from_position(Vector3.ZERO, -ar, Vector3.UP)
	langit.set_shader_parameter("matahari_arah", ar)
	matahari.light_color = (c[4] as Color).lerp(Color(0.8, 0.85, 0.92), h * 0.7)
	# seberapa malam (0 siang .. 1 malam), supaya pilihan terang malam tidak mengubah siang
	var mlm := clampf(maxf((6.2 - jam) / 0.9, (jam - 17.7) / 0.9), 0.0, 1.0)
	var tm := lerpf(1.0, terang_malam * float(wajah.get("malam", 1.0)), mlm)
	matahari.light_energy = c[5] * lerpf(1.0, 0.28, h) * tm
	env.ambient_light_color = (c[6] as Color)
	env.ambient_light_energy = c[7] * 2.05 * tm * lerpf(1.0, 0.95, h)
	env.fog_light_color = (c[1] as Color).lerp(mendung, h)
	env.fog_light_energy = 1.0
	var pagi := smoothstep(5.0, 6.2, jam) * (1.0 - smoothstep(7.2, 9.4, jam)) * float(wajah.get("kabut_pagi", 0.0))
	env.fog_density = lerpf(0.0011 * float(wajah.get("kabut", 1.0)) * (1.0 + 3.4 * pagi), 0.0062, h) * jarak_kabut
	if wajah.has("kabut_pagi"):      # lautan kabut di lembah, selalu di bawah kamera sehingga jalan tetap jelas
		env.fog_height_density = 0.010 + 0.035 * pagi + 0.012 * h
		_kabut_lembah()
	if bahan_terjun != null:
		bahan_terjun.set_shader_parameter("terang", lerpf(1.0, 0.30, mlm) * lerpf(1.0, 0.72, h))
	for bm in bahan_basah:
		bm.set_shader_parameter("basah", basah)
	for bm in bahan_air:
		bm.set_shader_parameter("hujan", hujan)
	if m != malam:
		malam = m
		malam_berubah.emit(m)


func _kabut_lembah() -> void:
	var k := get_viewport().get_camera_3d() if is_inside_tree() else null
	env.fog_height = minf(k.global_position.y - 11.0, 60.0) if k != null else 0.0


func gelap() -> bool:
	return jam < 5.9 or jam > 17.7 or hujan > 0.6
