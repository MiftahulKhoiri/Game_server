extends RefCounted
## Bahan (material) bersama untuk kendaraan, bangunan, dan benda. Model GLB hanya membawa NAMA bahan;
## bahan sebenarnya dibuat di sini supaya tekstur tidak dobel. Nama boleh berakhiran "#rrggbb" untuk warna.

const T := "res://games/juragan_cargo/assets/tekstur/"

# nama: [tekstur dasar, skala uv per meter, warna, kasar, logam, normal?, orm?]
const DUNIA := {
	"plester": ["plester", 0.4, "ffffff", 0.9, 0.0, true, true],
	"bata": ["bata", 0.5, "ffffff", 0.95, 0.0, true, true],
	"beton": ["beton", 0.35, "ffffff", 0.9, 0.0, true, true],
	"genteng": ["genteng", 0.33, "ffffff", 0.85, 0.0, true, true],
	"genteng_tua": ["genteng_tua", 0.33, "ffffff", 0.9, 0.0, true, true],
	"seng": ["seng", 0.5, "ffffff", 0.45, 0.5, true, true],
	"papan": ["papan", 0.5, "ffffff", 0.8, 0.0, true, true],
	"papan_tua": ["papan_tua", 0.5, "ffffff", 0.9, 0.0, true, true],
	"kayu": ["kayu", 0.6, "ffffff", 0.75, 0.0, true, true],
	"ubin": ["ubin", 0.5, "ffffff", 0.4, 0.0, false, true],
	"tanah": ["tanah", 0.3, "ffffff", 1.0, 0.0, false, false],
	"tanah_jalan": ["tanah_jalan", 0.2, "ffffff", 1.0, 0.0, true, true],
	"batu": ["batu", 0.3, "ffffff", 0.95, 0.0, false, false],
	"kulit_kayu": ["kulit_kayu", 0.8, "ffffff", 1.0, 0.0, true, false],
	"kulit_kelapa": ["kulit_kelapa", 0.8, "ffffff", 1.0, 0.0, false, false],
	"paving": ["paving", 0.45, "ffffff", 0.92, 0.0, false, false],
	"kaca_gedung": ["kaca_gedung", 0.083, "ffffff", 0.12, 0.2, false, false],
	"keramik": ["keramik", 0.42, "ffffff", 0.35, 0.0, false, false],
	"daun_teh": ["daun_teh", 0.5, "ffffff", 0.9, 0.0, false, false],
	"kebun_petak": ["kebun_petak", 0.25, "ffffff", 0.95, 0.0, false, false],
	"samping": ["samping", 0.104, "ffffff", 0.92, 0.0, false, false],
	"warna": ["", 1.0, "ffffff", 0.85, 0.0, false, false],
	"warna_licin": ["", 1.0, "ffffff", 0.35, 0.0, false, false],
	"warna_logam": ["", 1.0, "ffffff", 0.42, 0.6, false, false],
	"polos": ["", 1.0, "ffffff", 0.7, 0.0, false, false],
	"logam": ["", 1.0, "8a8e94", 0.45, 0.7, false, false],
	"kain": ["", 1.0, "ffffff", 0.95, 0.0, false, false],
	"kulit": ["", 1.0, "9a6a48", 0.6, 0.0, false, false],
	"plastik": ["", 1.0, "ffffff", 0.35, 0.0, false, false],
	"kaca_rumah": ["", 1.0, "20303a", 0.08, 0.3, false, false],
	"jendela_nyala": ["", 1.0, "26323a", 0.15, 0.2, false, false],
}
# nama: [warna, logam, kasar, cahaya?]
const MOBIL := {
	"karet": ["0d0d0f", 0.0, 0.75], "plastik": ["17171a", 0.0, 0.55], "krom": ["d4d6da", 1.0, 0.12],
	"besi": ["141517", 0.35, 0.5], "velg": ["a4a7ac", 0.85, 0.32], "ban": ["111112", 0.0, 0.9],
	"interior": ["3a3c42", 0.0, 0.75], "interior_terang": ["8c8477", 0.0, 0.8], "jok": ["4a4240", 0.0, 0.9],
	"lantai_bak": ["6a6d70", 0.55, 0.5], "boks": ["cfd2d4", 0.15, 0.45],
	"terpal": ["1c5796", 0.0, 0.92], "terpal2": ["123a63", 0.0, 0.95], "tali": ["d8a83a", 0.0, 0.9],
}
const LAMPU := {
	"lampu_depan": ["f2f2ea", "fff1d0"], "lampu_sorot": ["e8e8dc", "fff6e0"], "lampu_rem": ["8a0a0a", "ff1a10"],
	"sein_kiri": ["c85a08", "ff8a10"], "sein_kanan": ["c85a08", "ff8a10"], "lampu_mundur": ["d8d8d8", "ffffff"],
}

static var _cache: Dictionary = {}


static func _tex(n: String) -> Texture2D:
	for e in [".jpg", ".png"]:
		if ResourceLoader.exists(T + n + e):
			return load(T + n + e)
	push_warning("tekstur tidak ada: " + n)
	return null


static func dunia(nama: String) -> StandardMaterial3D:
	if _cache.has(nama):
		return _cache[nama]
	var p := nama.split("#")
	var d: Array = DUNIA.get(p[0], DUNIA.polos)
	var m := StandardMaterial3D.new()
	m.resource_name = nama
	m.albedo_color = Color(p[1] if p.size() > 1 else d[2])
	m.roughness = d[3]
	m.metallic = d[4]
	m.vertex_color_use_as_albedo = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC if p[0] in ["genteng", "beton"] else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if d[0] != "":
		m.albedo_texture = _tex(d[0] + "_d")
		m.uv1_scale = Vector3(d[1], d[1], d[1])
		if d[5]:
			m.normal_enabled = true
			m.normal_texture = _tex(d[0] + "_n")
		if d[6]:
			var orm := _tex(d[0] + "_orm")
			m.roughness_texture = orm
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			m.roughness = 1.0
			m.ao_enabled = true
			m.ao_texture = orm
	_cache[nama] = m
	return m


## Bahan satu kendaraan (tidak dibagi: warna cat dan lampu berbeda tiap kendaraan).
static func mobil(warna: Color, tembus: bool) -> Dictionary:
	var h := {}
	for n in MOBIL:
		var key := "mobil_" + str(n)
		if not _cache.has(key):
			var d: Array = MOBIL[n]
			var m := StandardMaterial3D.new()
			m.resource_name = n
			m.albedo_color = Color(d[0])
			m.metallic = d[1]
			m.roughness = d[2]
			m.vertex_color_use_as_albedo = true
			_cache[key] = m
		h[n] = _cache[key]
	var cat := StandardMaterial3D.new()
	cat.resource_name = "cat"
	cat.albedo_color = warna
	cat.metallic = 0.15
	cat.metallic_specular = 0.6
	cat.roughness = 0.38
	cat.clearcoat_enabled = true
	cat.clearcoat = 1.0
	cat.clearcoat_roughness = 0.03
	cat.vertex_color_use_as_albedo = true
	h["cat"] = cat
	var k := StandardMaterial3D.new()
	k.resource_name = "kaca"
	k.albedo_color = Color(0.03, 0.05, 0.055, 0.42) if tembus else Color(0.02, 0.028, 0.032)
	k.metallic = 0.4
	k.metallic_specular = 0.9
	k.roughness = 0.03
	if tembus:
		k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	h["kaca"] = k
	for n in LAMPU:
		var l := StandardMaterial3D.new()
		l.resource_name = n
		l.albedo_color = Color(LAMPU[n][0])
		l.roughness = 0.12
		l.metallic = 0.1
		l.emission_enabled = true
		l.emission = Color(LAMPU[n][1])
		l.emission_energy_multiplier = 0.0
		h[n] = l
	if not _cache.has("pelat"):
		var pl := StandardMaterial3D.new()
		pl.albedo_texture = _tex("pelat")
		pl.uv1_triplanar = false
		pl.roughness = 0.5
		_cache["pelat"] = pl
		var pn := StandardMaterial3D.new()
		pn.albedo_texture = _tex("panel")
		pn.emission_enabled = true
		pn.emission_texture = _tex("panel")
		pn.emission_energy_multiplier = 0.6
		pn.roughness = 0.4
		_cache["panel"] = pn
	h["pelat"] = _cache["pelat"]
	h["panel"] = _cache["panel"]
	return h


## Pasang bahan ke semua permukaan mesh menurut nama bahan di GLB.
static func pasang(akar: Node, peta: Dictionary) -> void:
	for mi: MeshInstance3D in akar.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			var n := m.resource_name if m != null else ""
			if peta.has(n):
				mi.set_surface_override_material(i, peta[n])
