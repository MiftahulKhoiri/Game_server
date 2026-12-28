extends RefCounted
## Tanah, air, lava, dan rumput padang empat peta luar. Mesh & peta campurannya dipanggang tools/tld_aset/luar/tanah.py + panggang.gd
## ke assets/alam/peta/<peta>.res (MeshLibrary). Kaki pemain tetap di y = 0: semua petak yang bisa dilewati datar.

const Perf = preload("res://scripts/perf.gd")
const DIR := "res://games/the_last_dragon_2/assets/alam/"
const SH := "res://games/the_last_dragon_2/scripts/visual/"
const PINGGIR := 12.0
## lapis larik tanah: rumput 0, jalan 1, lumpur 2, kerikil 3, hutan 4, lumut 5, abu 6, pasir 7, ladang 8, basal 9, kobel 10, rumput_kering 11
const LAPIS := {
	"desa_awal": [Vector4(0, 1, 4, 7), Vector2(10, 8)],
	"perbatasan": [Vector4(0, 1, 4, 7), Vector2(3, 8)],
	"hutan_lebat": [Vector4(0, 1, 4, 2), Vector2(3, 5)],
	"gunung_batu": [Vector4(6, 1, 9, 3), Vector2(3, 8)],
}
const RONA := {
	"desa_awal": [Vector3(1.0, 1.0, 1.0), Vector3(1.0, 0.97, 0.92)],
	"perbatasan": [Vector3(1.08, 1.0, 0.86), Vector3(0.98, 0.94, 0.88)],
	"hutan_lebat": [Vector3(0.74, 0.80, 0.70), Vector3(0.80, 0.78, 0.74)],
	"gunung_batu": [Vector3(1.15, 1.10, 1.10), Vector3(0.58, 0.64, 0.68)],
}

static var _mats: Dictionary = {}      # peta -> bahan tanah
static var _air: ShaderMaterial
static var _lava: ShaderMaterial
static var _padang: Dictionary = {}
static var _tinggi: Dictionary = {}    # peta -> Image tinggi


static func ada(map_id: String) -> bool:
	return LAPIS.has(map_id)


static func derau() -> Texture2D:
	return load(DIR + "derau.png")


static func tekstur(map_id: String, akhir: String) -> Texture2D:
	return load(DIR + "peta/" + map_id + akhir + ".png")


static func ukuran(map_id: String) -> Vector2:
	return tekstur(map_id, "_s1").get_size() / 6.0


static func bahan(map_id: String) -> ShaderMaterial:
	if not _mats.has(map_id):
		var m := ShaderMaterial.new()
		m.shader = load(SH + "tanah.gdshader")
		m.set_shader_parameter("warna_t", load(DIR + "tanah_d.jpg"))
		m.set_shader_parameter("rinci_t", load(DIR + "tanah_n.jpg"))
		m.set_shader_parameter("derau", derau())
		m.set_shader_parameter("s1", tekstur(map_id, "_s1"))
		m.set_shader_parameter("s2", tekstur(map_id, "_s2"))
		m.set_shader_parameter("ukuran", ukuran(map_id))
		m.set_shader_parameter("pinggir", PINGGIR)
		m.set_shader_parameter("lapis", LAPIS[map_id][0])
		m.set_shader_parameter("lapis2", LAPIS[map_id][1])
		m.set_shader_parameter("rona_dasar", RONA[map_id][0])
		m.set_shader_parameter("rona_jalan", RONA[map_id][1])
		var gn := map_id == "gunung_batu"
		m.set_shader_parameter("bara", 1.0 if gn else 0.0)
		if gn:
			m.set_shader_parameter("rona_a", Vector3(0.62, 0.62, 0.64))
		m.set_shader_parameter("cadas", 1.0 if gn else 0.0)
		_mats[map_id] = m
	return _mats[map_id]


static func bahan_air() -> ShaderMaterial:
	if _air == null:
		_air = ShaderMaterial.new()
		_air.shader = load(SH + "air.gdshader")
		_air.set_shader_parameter("derau", derau())
	return _air


static func bahan_lava() -> ShaderMaterial:
	if _lava == null:
		_lava = ShaderMaterial.new()
		_lava.shader = load(SH + "lava.gdshader")
		_lava.set_shader_parameter("derau", derau())
		_lava.set_shader_parameter("warna_t", load(DIR + "tanah_d.jpg"))
	return _lava


## Tinggi tanah di titik (petak). 0 di semua petak yang bisa dilewati (selisih < 0,03).
static func tinggi(map_id: String, x: float, z: float) -> float:
	if not ada(map_id):
		return 0.0
	if not _tinggi.has(map_id):
		_tinggi[map_id] = tekstur(map_id, "_t").get_image()
	var im: Image = _tinggi[map_id]
	var c := im.get_pixel(clampi(roundi((x + PINGGIR) * 2.0), 0, im.get_width() - 1), clampi(roundi((z + PINGGIR) * 2.0), 0, im.get_height() - 1))
	return (roundf(c.r * 255.0) * 256.0 + roundf(c.g * 255.0)) / 65535.0 * 16.0 - 2.0


## Rumput rapat mengikuti kamera (satu panggilan gambar per jenis). Jumlah menurut mutu.
static func padang(root: Node3D, map_id: String) -> int:
	if map_id == "gunung_batu":
		return 0
	var q := Perf.q()
	var total := 0
	for jenis in 3:   # 0 helai rapat, 1 pakis lantai hutan, 2 rumpun tinggi & bunga jarang
		var hutan := jenis == 1
		var n: int = [[30, 42, 70], [12, 20, 28], [12, 22, 32]][jenis][q]
		var sisi: float = [[10.0, 13.0, 19.0], [17.0, 21.0, 26.0], [18.0, 27.0, 36.0]][jenis][q]
		var Flora: GDScript = load(SH + "flora.gd")
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Flora.mesh(["helai", "pakis", "rumput"][jenis])
		mm.instance_count = n * n
		var rng := RandomNumberGenerator.new()
		rng.seed = 91 + jenis
		for i in n * n:
			var s := rng.randf_range(0.8, 1.2) * (0.95 if hutan else 0.85)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s),
				Vector3((i % n + rng.randf()) * sisi / n, 0.0, (i / n + rng.randf()) * sisi / n)))
		mm.custom_aabb = AABB(Vector3(-1000, -10, -1000), Vector3(3000, 60, 3000))
		var key := "%s|%d" % [map_id, jenis]
		if not _padang.has(key):
			var m := ShaderMaterial.new()
			m.shader = load(SH + "padang.gdshader")
			m.set_shader_parameter("gambar", load(DIR + "flora.webp"))
			m.set_shader_parameter("s1", tekstur(map_id, "_s1"))
			m.set_shader_parameter("s2", tekstur(map_id, "_s2"))
			m.set_shader_parameter("tinggi_t", tekstur(map_id, "_t"))
			m.set_shader_parameter("derau", derau())
			m.set_shader_parameter("ukuran", ukuran(map_id))
			m.set_shader_parameter("hutan", 1.0 if hutan else 0.0)
			_padang[key] = m
		(_padang[key] as ShaderMaterial).set_shader_parameter("sisi", sisi)
		var mi := MultiMeshInstance3D.new()
		mi.name = ["Padang", "Pakis", "Rumpun"][jenis]
		mi.multimesh = mm
		mi.material_override = _padang[key]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = mm.custom_aabb
		root.add_child(mi)
		total += n * n
	return total


static func set_angin(v: float) -> void:
	for m: ShaderMaterial in _padang.values():
		m.set_shader_parameter("angin", v)


## Warna langit untuk pantulan, dan basah hujan 0..1.
static func suasana(langit: Color, atas: Color, basah: float) -> void:
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("langit", langit)
		m.set_shader_parameter("basah", basah)
	for m: ShaderMaterial in _padang.values():
		m.set_shader_parameter("basah", basah)
	if _air != null:
		_air.set_shader_parameter("langit", langit)
		_air.set_shader_parameter("langit_atas", atas)
		_air.set_shader_parameter("hujan", basah)
