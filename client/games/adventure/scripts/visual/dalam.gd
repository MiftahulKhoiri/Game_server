extends RefCounted
## Dunia dalam The Last Dragon 3.0.0: gua, Benteng Orc, Istana Kegelapan, Ruang Takhta, ruangan desa, dan arenanya.
## Bangunannya dirakit di komputer dari petak maps.gd (tools/tld_aset/dalam/*.py), cahayanya dipanggang (obor, jendela patri, lava),
## lalu disimpan sebagai assets/dalam/peta/<peta>.scn. Di sini hanya dipasang bahan, nyala api, lampu untuk tokoh, dan benda hidup.
## Dipanggil world_build.gd. Peta yang belum punya berkas memakai jalan lama (ada() = false).

const Maps = preload("res://games/adventure/scripts/maps.gd")
const DIR := "res://games/adventure/assets/dalam/"
const WB := "res://games/adventure/scripts/world_build.gd"
const LAPIS_DUNIA := 2   # lapis gambar bangunan: lampu titik (cull_mask 1) hanya menerangi tokoh, bukan bangunan yang sudah dipanggang

## Suasana: latar, warna & kuat cahaya sekitar tokoh, kabut, matahari (bayangan tokoh), warna matahari, cahaya dasar bangunan.
const SUASANA := {
	"ruang_takhta": {"latar": "07050c", "amb": "9a86d8", "amb_e": 0.55, "kabut": "1c1030", "kabut_d": 0.022, "mat": 0.42, "mat_w": "cdb6ff", "dasar": "0c0914"},
	"istana_kegelapan": {"latar": "1a1030", "amb": "8d80c8", "amb_e": 0.55, "kabut": "34204e", "kabut_d": 0.016, "mat": 0.5, "mat_w": "c4b4ff", "dasar": "0c0a14"},
	"gua_goblin": {"latar": "0a0d10", "amb": "8a90a0", "amb_e": 0.5, "kabut": "1c2226", "kabut_d": 0.035, "mat": 0.35, "mat_w": "ffc890", "dasar": "0b0d10"},
	"gua_batu": {"latar": "0c0806", "amb": "b08a70", "amb_e": 0.5, "kabut": "2a1a12", "kabut_d": 0.03, "mat": 0.4, "mat_w": "ffb070", "dasar": "0f0b09"},
	"ruangan": {"latar": "0b0807", "amb": "e8cfae", "amb_e": 0.55, "kabut": "0b0807", "kabut_d": 0.0, "mat": 0.45, "mat_w": "ffe2b8", "dasar": "120e0a"},
}

static var _bahan: Dictionary = {}
static var _sh: Dictionary = {}


static func ada(map_id: String) -> bool:
	return ResourceLoader.exists(DIR + "peta/%s.scn" % map_id)


static func _sua(map_id: String) -> Dictionary:
	return SUASANA.get(map_id, SUASANA["ruangan"])


## Mutu gambar 0 Hemat, 1 Seimbang, 2 Tinggi.
static func _mutu() -> int:
	return clampi(int(Session.quality), 0, 2)


static func _shader(nama: String) -> Shader:
	var hemat := _mutu() == 0 and nama in ["larik", "lantai", "barang"]
	var k := nama + ("_h" if hemat else "")
	if not _sh.has(k):
		var s: Shader = load(DIR + "shader/%s.gdshader" % nama)
		if hemat:
			var h := Shader.new()
			h.code = s.code.replace("shader_type spatial;", "shader_type spatial;\n#define HEMAT")
			s = h
		_sh[k] = s
	return _sh[k]


static func _mat(nama: String, peta := "", meta: Dictionary = {}) -> ShaderMaterial:
	var kunci := "%s|%s|%d" % [nama, peta, 0 if _mutu() == 0 else 1]
	if _bahan.has(kunci):
		return _bahan[kunci]
	var m := ShaderMaterial.new()
	var sh := nama
	if nama in ["kaca", "kaca2", "mawar"]:
		sh = "kaca"
	m.shader = _shader(sh)
	match nama:
		"larik", "lantai":
			m.set_shader_parameter("warna_l", load(DIR + "bahan/larik_a.webp"))
			m.set_shader_parameter("rinci_l", load(DIR + "bahan/larik_n.webp"))
		"barang":
			m.set_shader_parameter("warna_l", load(DIR + "bahan/barang_a.webp"))
			m.set_shader_parameter("rinci_l", load(DIR + "bahan/barang_n.webp"))
		"kaca", "kaca2", "mawar":
			m.set_shader_parameter("gambar", load(DIR + "bahan/%s_a.webp" % nama))
		"lingkar":
			m.set_shader_parameter("gambar", load(DIR + "bahan/lingkar_a.webp"))
	if nama in ["larik", "lantai", "barang"]:
		m.set_shader_parameter("dasar", Color(str(_sua(peta).dasar)))
		if meta.has("pano"):
			m.set_shader_parameter("pano", load(DIR + "bahan/pano_%s.webp" % peta))
			m.set_shader_parameter("pusat", _v3(meta.pano, 0))
			var k: Array = meta.get("kotak", [0, 0, 0, 20, 7, 20])
			m.set_shader_parameter("kotak_a", _v3(k, 0))
			m.set_shader_parameter("kotak_b", _v3(k, 3))
		else:
			m.set_shader_parameter("pantul", 0.0)
		if nama == "lantai" and meta.has("lantai"):
			m.set_shader_parameter("terang_l", load(DIR + "bahan/terang_%s.webp" % peta))
			var b: Array = meta.lantai
			m.set_shader_parameter("bidang", Vector4(b[0], b[1], b[2], b[3]))
	_bahan[kunci] = m
	return m


static func _v3(a: Array, i: int) -> Vector3:
	return Vector3(float(a[i]), float(a[i + 1]), float(a[i + 2]))


## Muat adegan panggang + bahan + api + lampu.
static func muat(peta: String) -> Node3D:
	var root: Node3D = (load(DIR + "peta/%s.scn" % peta) as PackedScene).instantiate()
	var meta: Dictionary = root.get_meta("meta", {})
	for n in root.get_children():
		var mi := n as MeshInstance3D
		var bag := str(mi.name).split("__")[0].split("@")
		mi.layers = LAPIS_DUNIA
		mi.set_meta("no_merge", true)
		mi.material_override = _mat(bag[0], peta, meta)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # bayangan bangunan sudah dipanggang
		if bag[0] == "sinar" and _mutu() == 0:
			mi.visible = false
	_kelompok_sebutan(root)
	_papan(root, root.get_meta("api", []), "api", Vector2(0.72, 1.25))
	if _mutu() > 0:
		_papan(root, root.get_meta("halo", []), "halo", Vector2.ONE)
	for l: Dictionary in root.get_meta("lampu", []):
		var o := OmniLight3D.new()
		o.position = _v3(l.p, 0)
		o.light_color = Color(l.c[0], l.c[1], l.c[2]).linear_to_srgb()
		o.light_energy = clampf(sqrt(float(l.e)) * 0.28, 0.4, 2.6)
		o.omni_range = clampf(2.6 + sqrt(float(l.e)) * 0.55, 3.0, 8.0)
		o.light_cull_mask = 1
		o.light_specular = 0.4
		root.add_child(o)
	return root


## Nama "larik@SangkarElara__3" -> dikumpulkan di bawah node "SangkarElara".
static func _kelompok_sebutan(root: Node3D) -> void:
	for n in root.get_children():
		var s := str(n.name)
		if not s.contains("@") and not s.contains("_AT_"):
			continue
		var g := s.split("__")[0].split("@")[1]
		var w := root.get_node_or_null(g)
		if w == null:
			w = Node3D.new()
			w.name = g
			root.add_child(w)
		root.remove_child(n)
		n.owner = null
		w.add_child(n)


static func _papan(root: Node3D, titik: Array, nama: String, uk: Vector2) -> void:
	if titik.is_empty():
		return
	# per sel 11 m supaya yang di luar layar tidak digambar
	var sel := {}
	for t: Array in titik:
		var k := Vector2i(floori(float(t[0]) / 11.0), floori(float(t[2]) / 11.0))
		if not sel.has(k):
			sel[k] = []
		sel[k].append(t)
	for k: Vector2i in sel:
		var q := QuadMesh.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = q
		mm.instance_count = sel[k].size()
		for i in mm.instance_count:
			var t: Array = sel[k][i]
			var s := float(t[3])
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s * uk.x, s * uk.y, s)), _v3(t, 0)))
			mm.set_instance_color(i, Color(t[4], t[5], t[6]))
		var mi := MultiMeshInstance3D.new()
		mi.name = "Nyala_%s_%d_%d" % [nama, k.x, k.y]
		mi.multimesh = mm
		mi.material_override = _mat(nama)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = LAPIS_DUNIA
		root.add_child(mi)


static func build(map_id: String) -> Node3D:
	var root := muat(map_id)
	root.name = "Medan"
	if not root.has_meta("breakables"):
		root.set_meta("breakables", [])
	var sk := root.get_node_or_null("SangkarElara")
	if sk != null and Session.story() != int(Maps.STORY_BOSS_STEP.get(Maps.TAKHTA, 10)):
		root.remove_child(sk)
		sk.free()
	if Maps.TRIALS.has(map_id):
		load(WB)._add_kunci_gerbang(root, map_id)
	return root


static func ada_arena(map_id: String) -> bool:
	return ada("arena_" + map_id)


static func build_arena(map_id: String) -> Node3D:
	var r := muat("arena_" + map_id)
	r.name = "Arena"
	return r


static func environment_for(map_id: String) -> Environment:
	var s := _sua(map_id)
	var env := Environment.new()
	var sm := ProceduralSkyMaterial.new()
	var latar := Color(str(s.latar))
	sm.sky_top_color = latar
	sm.sky_horizon_color = latar
	sm.ground_horizon_color = latar
	sm.ground_bottom_color = latar
	sm.sun_angle_max = 0.0
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(str(s.amb))
	env.ambient_light_energy = float(s.amb_e)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = float(s.kabut_d) > 0.0
	env.fog_light_color = Color(str(s.kabut))
	env.fog_density = float(s.kabut_d)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.25
	env.tonemap_white = 2.2
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.06
	env.adjustment_contrast = 1.04
	return env


static func light_energy_for(map_id: String) -> float:
	return float(_sua(map_id).mat)


static func light_color_for(map_id: String) -> Color:
	return Color(str(_sua(map_id).mat_w))
