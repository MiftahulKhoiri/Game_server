extends RefCounted
## Dunia dalam The Last Dragon 3.0.0: gua, Benteng Orc, Istana Kegelapan, Ruang Takhta, ruangan desa, dan arenanya.
## Bangunannya dirakit di komputer dari petak maps.gd (tools/tld_aset/dalam/*.py), cahayanya dipanggang (obor, jendela patri, lava),
## lalu disimpan sebagai assets/dalam/peta/<peta>.scn. Di sini hanya dipasang bahan, nyala api, lampu untuk tokoh, dan benda hidup.
## Dipanggil world_build.gd. Peta yang belum punya berkas memakai jalan lama (ada() = false).

const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")
const DIR := "res://games/the_last_dragon_2/assets/dalam/"
const WB := "res://games/the_last_dragon_2/scripts/world_build.gd"
const LAPIS_DUNIA := 2   # lapis gambar bangunan: lampu titik (cull_mask 1) hanya menerangi tokoh, bukan bangunan yang sudah dipanggang

## Suasana: latar, warna & kuat cahaya sekitar tokoh, kabut, matahari (bayangan tokoh), warna matahari, cahaya dasar bangunan.
const SUASANA := {
	"ruang_takhta": {"latar": "05070c", "amb": "b8c4e6", "amb_e": 0.68, "kabut": "141a2a", "kabut_d": 0.016, "mat": 0.6, "mat_w": "f2ecff", "dasar": "080a10"},
	"istana_kegelapan": {"latar": "12152a", "amb": "aebbe0", "amb_e": 0.66, "kabut": "1e2440", "kabut_d": 0.014, "mat": 0.62, "mat_w": "dfe8ff", "dasar": "080a10"},
	"gua_goblin": {"latar": "0a0f14", "amb": "a8b4c8", "amb_e": 0.72, "kabut": "1a242c", "kabut_d": 0.026, "mat": 0.6, "mat_w": "ffe0b8", "dasar": "13171d", "terang": 1.35, "pantul": 3.0, "jarak": 34.0},
	"gua_batu": {"latar": "0c0a0a", "amb": "bcaea4", "amb_e": 0.68, "kabut": "241c1a", "kabut_d": 0.022, "mat": 0.6, "mat_w": "ffe0c0", "dasar": "11100f", "terang": 1.1},
	"ruangan": {"latar": "0b0807", "amb": "e8cfae", "amb_e": 0.55, "kabut": "0b0807", "kabut_d": 0.0, "mat": 0.45, "mat_w": "ffe2b8", "dasar": "120e0a"},
}

## Peta yang dinding batunya memudar bila berada di antara kamera dan pahlawan.
const PUDAR := {"gua_goblin": true, "gua_batu": true, "istana_kegelapan": true, "ruang_takhta": true}
## Model batu yang bisa dihancurkan (urutannya sama dengan meta "bongkah" dari gua_dasar.py) dan puingnya.
const BONGKAH := ["bongkah_0", "bongkah_1", "bongkah_2", "bongkah_3"]

static var _bahan: Dictionary = {}
static var _sh: Dictionary = {}


static func ada(map_id: String) -> bool:
	return ResourceLoader.exists(DIR + "peta/%s.scn" % map_id)


static func _sua(map_id: String) -> Dictionary:
	if map_id.begins_with("arena_"):  # arena: suasana petanya, cahaya panggang diredupkan supaya petarung menonjol
		var a: Dictionary = (SUASANA.get(map_id.trim_prefix("arena_"), SUASANA["ruangan"]) as Dictionary).duplicate()
		a.terang = 0.8 if map_id.contains("gua") else 0.62
		a.jarak = 0.0
		return a
	return SUASANA.get(map_id, SUASANA["ruangan"])


## Mutu gambar 0 Hemat, 1 Seimbang, 2 Tinggi.
static func _mutu() -> int:
	return clampi(int(Session.quality), 0, 2)


static func _shader(nama: String, tambah := "") -> Shader:
	var def := ""
	if nama in ["larik", "lantai", "barang", "air"]:
		if _mutu() == 0:
			def += "#define HEMAT\n"
		if tambah != "" and not (nama == "lantai" and tambah == "PUDAR") and not (nama != "lantai" and tambah == "CAMPUR"):
			def += "#define %s\n" % tambah
	var k := nama + def
	if not _sh.has(k):
		var s: Shader = load(DIR + "shader/%s.gdshader" % nama)
		if def != "":
			var h := Shader.new()
			h.code = s.code.replace("shader_type spatial;", "shader_type spatial;\n" + def)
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
	var tambah := ""
	if nama == "lantai" and meta.has("campur"):
		tambah = "CAMPUR"
	elif nama != "lantai" and PUDAR.has(peta):
		tambah = "PUDAR"
	m.shader = _shader(sh, tambah)
	match nama:
		"larik", "lantai":
			m.set_shader_parameter("warna_l", load(DIR + "bahan/larik_a.webp"))
			m.set_shader_parameter("rinci_l", load(DIR + "bahan/larik_n.webp"))
		"barang", "bongkah":
			m.set_shader_parameter("warna_l", load(DIR + "bahan/barang_a.webp"))
			m.set_shader_parameter("rinci_l", load(DIR + "bahan/barang_n.webp"))
		"kaca", "kaca2", "mawar":
			m.set_shader_parameter("gambar", load(DIR + "bahan/%s_a.webp" % nama))
		"lingkar":
			m.set_shader_parameter("gambar", load(DIR + "bahan/lingkar_a.webp"))
	if nama in ["larik", "lantai", "barang", "air"]:
		m.set_shader_parameter("dasar", Color(str(_sua(peta).dasar)))
		m.set_shader_parameter("pantul", float(_sua(peta).get("pantul", 1.0)))
		m.set_shader_parameter("terang", float(_sua(peta).get("terang", 1.0)))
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
			if meta.has("campur"):
				m.set_shader_parameter("campur_l", load(DIR + "bahan/terang_campur_%s.webp" % peta))
				m.set_shader_parameter("kuat_genang", 0.4 if peta.contains("gua_batu") else 1.0)
				m.set_shader_parameter("lapis_kerikil", float(meta.get("lapis2", 9)))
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
		var bag := str(mi.name).split("__")[0].split("_AT_")
		mi.layers = LAPIS_DUNIA
		mi.set_meta("no_merge", true)
		mi.material_override = _mat(bag[0], peta, meta)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # bayangan bangunan sudah dipanggang
		if bag[0] == "sinar" and _mutu() == 0:
			mi.visible = false
		if bag[0] != "air":  # sungai membentang sepanjang peta
			_batas_jarak(mi, float(_sua(peta).get("jarak", 0.0)), bag[0] in ["larik", "lantai", "air", "lava", "sinar"])
	_kelompok_sebutan(root)
	_papan(root, root.get_meta("api", []), "api", Vector2(0.72, 1.25), float(_sua(peta).get("jarak", 0.0)))
	if _mutu() > 0:
		_papan(root, root.get_meta("halo", []), "halo", Vector2.ONE, float(_sua(peta).get("jarak", 0.0)))
	for l: Dictionary in root.get_meta("lampu", []):
		var o := OmniLight3D.new()
		o.position = _v3(l.p, 0)
		o.light_color = Color(l.c[0], l.c[1], l.c[2]).linear_to_srgb()
		o.light_energy = clampf(sqrt(float(l.e)) * 0.17, 0.35, 1.5)
		o.omni_range = clampf(2.6 + sqrt(float(l.e)) * 0.55, 3.0, 8.0)
		o.light_cull_mask = 1
		o.light_specular = 0.4
		root.add_child(o)
	return root


## Gua luas: potongan jauh (tertutup dinding & kabut) tidak digambar; benda kecil lebih dekat daripada dinding.
static func _batas_jarak(g: GeometryInstance3D, jarak: float, besar: bool) -> void:
	if jarak <= 0.0:
		return
	var k: float = [0.62, 1.0, 1.35][_mutu()]
	g.visibility_range_end = (jarak if besar else jarak * 0.62) * k


## Nama "larik_AT_SangkarElara__3" -> dikumpulkan di bawah node "SangkarElara".
static func _kelompok_sebutan(root: Node3D) -> void:
	for n in root.get_children():
		var s := str(n.name)
		if not s.contains("_AT_"):
			continue
		var g := s.split("__")[0].split("_AT_")[1]
		var w := root.get_node_or_null(g)
		if w == null:
			w = Node3D.new()
			w.name = g
			root.add_child(w)
		root.remove_child(n)
		n.owner = null
		w.add_child(n)


static func _papan(root: Node3D, titik: Array, nama: String, uk: Vector2, jarak := 0.0) -> void:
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
		_batas_jarak(mi, jarak, true)
		root.add_child(mi)


static func build(map_id: String) -> Node3D:
	var root := muat(map_id)
	root.name = "Medan"
	if not root.has_meta("breakables"):
		root.set_meta("breakables", [])
	if root.has_meta("meta") and (root.get_meta("meta") as Dictionary).has("bongkah"):
		_pasang_bongkah(root, (root.get_meta("meta") as Dictionary).bongkah, map_id)
	var sk := root.get_node_or_null("SangkarElara")
	if sk != null and Session.story() != int(Maps.STORY_BOSS_STEP.get(Maps.TAKHTA, 10)):
		root.remove_child(sk)
		sk.free()
	if Maps.is_interior(map_id):
		_tulisan_ruangan(root, map_id)
	if Maps.TRIALS.has(map_id):
		load(WB)._add_kunci_gerbang(root, map_id)
	return root


const NAMA_RUANG := {"toko_ramuan": "TOKO RAMUAN", "rumah_makan": "RUMAH MAKAN", "rumah_sehat": "RUMAH SEHAT", "toko_peralatan": "TOKO PERALATAN",
	"aula_pelatihan": "AULA PELATIHAN", "penginapan": "PENGINAPAN", "rumah_pemain": "RUMAHKU"}


## Papan nama di dinding belakang dan tulisan "Keluar" di ambang pintu.
static func _tulisan_ruangan(root: Node3D, map_id: String) -> void:
	var rows := Maps.rows(map_id)
	var huruf: Font = load("res://games/the_last_dragon_2/assets/fonts/LilitaOne-Regular.ttf")
	var t := Label3D.new()
	t.name = "PapanNama"
	t.text = str(NAMA_RUANG.get(map_id, ""))
	t.font = huruf
	t.font_size = 44
	t.pixel_size = 0.0050
	t.outline_size = 8
	t.modulate = Color("f2cf86")
	t.outline_modulate = Color("2a1608")
	t.position = Vector3(rows[0].length() / 2.0, 2.14, 1.17)
	root.add_child(t)
	for x in rows[rows.size() - 1].length():
		if rows[rows.size() - 1][x] != "D":
			continue
		var k := Label3D.new()
		k.name = "TulisanKeluar"
		k.text = "Keluar"
		k.font = huruf
		k.font_size = 40
		k.pixel_size = 0.0045
		k.outline_size = 6
		k.modulate = Color("ffe9b8")
		k.outline_modulate = Color("3a2412")
		k.rotation_degrees = Vector3(-90, 0, 0)  # tertulis di ambang, terbaca dari kamera
		k.position = Vector3(x + 0.5, 0.03, rows.size() - 0.45)
		root.add_child(k)


## Batu di kaki dinding gua: satu per petak R yang menempel lantai, bisa dipukul (breakables.gd) seperti batu lama.
static func _pasang_bongkah(root: Node3D, daftar: Array, peta: String) -> void:
	var reg: Array = root.get_meta("breakables", [])
	var sel := {}
	for b: Array in daftar:
		var k := Vector3i(int(b[0]), floori(float(b[1]) / 14.0), floori(float(b[3]) / 14.0))
		if not sel.has(k):
			sel[k] = []
		sel[k].append(b)
	var puing: Mesh = load(DIR + "peta/puing.res")
	for k: Vector3i in sel:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load(DIR + "peta/%s.res" % BONGKAH[k.x])
		mm.instance_count = sel[k].size()
		for i in mm.instance_count:
			var b: Array = sel[k][i]
			var xf := Transform3D(Basis(Vector3.UP, float(b[4])).scaled(Vector3.ONE * float(b[5])), _v3(b, 1))
			mm.set_instance_transform(i, xf)
			mm.set_instance_color(i, Color(sqrt(float(b[6]) / 4.0), sqrt(float(b[7]) / 4.0), sqrt(float(b[8]) / 4.0)))
			mm.set_instance_custom_data(i, Color(float(b[9]) * 0.5 + 0.5, float(b[10]) * 0.5 + 0.5, float(b[11]) * 0.5 + 0.5))
			reg.append({"kind": "batu", "model": BONGKAH[k.x], "mm": mm, "idx": i, "xf": xf, "sisa": puing, "sisa_mat": _mat_puing(peta)})
		var mi := MultiMeshInstance3D.new()
		mi.name = "Bongkah_%d_%d_%d" % [k.x, k.y, k.z]
		mi.multimesh = mm
		mi.material_override = _mat("bongkah", peta)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = LAPIS_DUNIA
		_batas_jarak(mi, float(_sua(peta).get("jarak", 0.0)), false)
		root.add_child(mi)
	root.set_meta("breakables", reg)


static func _mat_puing(peta: String) -> Material:
	var k := "puing|" + peta
	if not _bahan.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(DIR + "bahan/barang_a.webp")
		m.albedo_color = Color(0.75, 0.75, 0.78)
		m.roughness = 1.0
		_bahan[k] = m
	return _bahan[k]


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
