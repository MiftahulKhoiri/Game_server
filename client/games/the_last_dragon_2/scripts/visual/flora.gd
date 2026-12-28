extends RefCounted
## Bahan & mesh tumbuhan dunia luar (larik flora.webp, assets/alam/flora/*.res). Semua mesh satu permukaan, satu bahan.
const DIR := "res://games/the_last_dragon_2/assets/alam/"
const Bahan = preload("res://games/the_last_dragon_2/scripts/visual/bahan.gd")

static var _mats: Dictionary = {}
static var _mesh: Dictionary = {}
static var _angin := 1.0


static func mesh(id: String) -> Mesh:
	if not _mesh.has(id):
		_mesh[id] = load(DIR + "flora/" + id + ".res")
	return _mesh[id]


## Bahan pohon (`batas` 0) atau tumbuhan bawah yang menghilang di jarak `batas`.
static func bahan(batas := 0.0, tembus := 0.35) -> ShaderMaterial:
	var key := "%.1f|%.2f" % [batas, tembus]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://games/the_last_dragon_2/scripts/visual/flora.gdshader")
		m.set_shader_parameter("gambar", load(DIR + "flora.webp"))
		m.set_shader_parameter("rinci_l", load(Bahan.DIR + "larik_n.jpg"))
		m.set_shader_parameter("batas", batas)
		m.set_shader_parameter("tembus", tembus)
		m.set_shader_parameter("lembar", 1.0 if batas <= 0.0 else 0.0)
		m.set_shader_parameter("angin", _angin)
		_mats[key] = m
	return _mats[key]


static func set_angin(v: float) -> void:
	_angin = v
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("angin", v)


static func set_basah(v: float) -> void:
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("basah", v)


static func set_jarak_pahlawan(v: float) -> void:
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("jarak_pahlawan", v)
