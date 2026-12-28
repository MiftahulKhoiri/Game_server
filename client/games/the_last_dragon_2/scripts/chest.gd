extends Node3D
## Peti harta: badan kayu berukir berpita besi dan tutup berengsel (model Poly Haven CC0, tools/tld_aset/dalam/peti.py).
## Warna pita menurut tingkat (1 kayu-emas, 2 perak, 3 biru, 4 ungu). Isi diundi server.

const DIR := "res://games/the_last_dragon_2/assets/dalam/"

## Ukuran peti dibuat lebih kecil supaya pas di dunia (hitbox dan jangkauan buka tidak berubah).
const SIZE := 1.05
const ENGSEL := Vector3(0.0, 0.240, -0.1486)  # dari peti.py
const BAND_COLORS := [Color("e0b13a"), Color("c9ced8"), Color("6aa7ff"), Color("c07bff")]

var chest_id := ""
var is_open := false

var _lid: Node3D
var _treasure: MeshInstance3D
var _sparkle: CPUParticles3D
var _label: Label3D


func build(id: String, tier: int) -> void:
	chest_id = id
	var band_col: Color = BAND_COLORS[clampi(tier, 1, 4) - 1]
	var bahan := _bahan_peti(clampi(tier, 1, 4))
	_pasang(self, "peti_badan", bahan)
	_lid = Node3D.new()  # titik asal mesh tutup = engsel di tepi belakang
	_lid.set_meta("no_merge", true)
	_lid.position = ENGSEL
	add_child(_lid)
	_pasang(_lid, "peti_tutup", bahan)
	if tier >= 3:  # permata menyala di kunci peti tingkat tinggi
		var gem := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.022
		sm.height = 0.05
		sm.radial_segments = 8
		sm.rings = 4
		gem.mesh = sm
		var gm := StandardMaterial3D.new()
		gm.albedo_color = band_col
		gm.emission_enabled = true
		gm.emission = band_col
		gm.emission_energy_multiplier = 0.7
		gem.material_override = gm
		gem.position = Vector3(0, 0.03, 0.31)
		_lid.add_child(gem)

	_treasure = _pasang(self, "peti_emas", _bahan_emas())  # tumpukan koin yang terlihat saat terbuka
	_treasure.position = Vector3(0, 0.15, 0.0)
	_treasure.visible = false

	_sparkle = CPUParticles3D.new()  # kilau pelan saat masih tertutup
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.035)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.albedo_color = Color("fff0a0")
	q.material = qm
	_sparkle.mesh = q
	_sparkle.amount = 5
	_sparkle.lifetime = 1.4
	_sparkle.direction = Vector3.UP
	_sparkle.spread = 20.0
	_sparkle.initial_velocity_min = 0.12
	_sparkle.initial_velocity_max = 0.3
	_sparkle.gravity = Vector3.ZERO
	_sparkle.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_sparkle.emission_sphere_radius = 0.24
	_sparkle.position = Vector3(0, 0.34, 0)
	add_child(_sparkle)

	_label = Label3D.new()
	_label.text = "Peti Harta"
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.pixel_size = 0.006 / SIZE
	_label.font_size = 40
	_label.outline_size = 10
	_label.modulate = band_col.lightened(0.3)
	_label.position = Vector3(0, 0.62, 0)
	_label.visible = false
	add_child(_label)
	scale = Vector3.ONE * SIZE


static var _mats: Dictionary = {}


func _pasang(induk: Node3D, nama: String, bahan: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = load(DIR + "peta/%s.res" % nama)
	mi.material_override = bahan
	induk.add_child(mi)
	return mi


## Kayu berukir berpita besi; rona pita menurut tingkat.
static func _bahan_peti(tier: int) -> StandardMaterial3D:
	if not _mats.has(tier):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(DIR + "bahan/peti_a.webp")
		m.albedo_color = Color(0.74, 0.80, 0.86).lerp(BAND_COLORS[tier - 1], 0.16)  # rona dingin: kayu aslinya terlalu jingga
		m.normal_enabled = true
		m.normal_texture = load(DIR + "bahan/peti_n.webp")
		m.roughness_texture = load(DIR + "bahan/peti_r.webp")
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_mats[tier] = m
	return _mats[tier]


static func _bahan_emas() -> StandardMaterial3D:
	if not _mats.has("emas"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("d99a2b")
		m.roughness = 0.32
		m.metallic = 0.35
		m.emission_enabled = true
		m.emission = Color("c98008")
		m.emission_energy_multiplier = 0.18
		_mats["emas"] = m
	return _mats["emas"]


## Buka / tutup tutupnya (animasi halus bila `animate`).
func set_open(on: bool, animate := true) -> void:
	is_open = on
	_sparkle.emitting = not on
	_treasure.visible = on
	var angle := deg_to_rad(-112.0) if on else 0.0
	if animate and is_inside_tree():
		create_tween().tween_property(_lid, "rotation:x", angle, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_lid.rotation.x = angle


## Nama peti muncul saat pemain dekat.
func set_hint(on: bool) -> void:
	_label.visible = on and not is_open
