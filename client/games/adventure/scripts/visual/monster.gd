extends RefCounted
## Musuh & makhluk realistis (The Last Dragon 3.0.0). Pintu tunggal: ada(id), buat(id, map_id), tinggi(id).
## Jala + rangka + klip di assets/monster/<jala>.glb, tekstur di assets/monster/tek/, dibuat oleh tools/tld_aset/monster/.
## Arah depan +Z, kaki di y=0, satuan = petak.

const RigMonster := preload("res://games/adventure/scripts/visual/monster_rig.gd")
const DIR := "res://games/adventure/assets/monster/"
const LAVA := Color("ff6a1a")
const UNGU := Color("a050ff")

## id -> resep. jala = berkas GLB; t = tinggi (petak) atau p = panjang (petak); kulit = nama tekstur (bawaan: jala);
## warna = pengali; pendar = [warna, kuat]; alat = [[nama, tulang], ...]; bos, naga = perilaku.
const DAFTAR := {
	"rubah_tulang": {"jala": "rubah_tulang", "t": 0.62, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"babi_tulang": {"jala": "babi_tulang", "t": 0.72, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"serigala_tulang": {"jala": "serigala_tulang", "t": 0.82, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"beruang_tulang": {"jala": "beruang_tulang", "t": 1.05, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"rubah_tulang_penyerbu": {"jala": "rubah_tulang", "t": 0.60, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"babi_tulang_penyerbu": {"jala": "babi_tulang", "t": 0.70, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"serigala_tulang_penyerbu": {"jala": "serigala_tulang", "t": 0.79, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"beruang_tulang_penyerbu": {"jala": "beruang_tulang", "t": 1.0, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"belalang_raksasa": {"jala": "belalang", "p": 1.5},
	"ular_sawah": {"jala": "ular", "p": 2.0},
	"ular_hutan": {"jala": "ular", "p": 2.3, "kulit": "ular_hutan"},
	"ular_belang": {"jala": "ular", "p": 2.2, "kulit": "ular_belang"},
	"ular_lava": {"jala": "ular", "p": 2.3, "kulit": "ular_lava", "pendar": [Color.WHITE, 2.2]},
	"ular_batu": {"jala": "ular", "p": 2.3, "kulit": "ular_batu"},
	"ular_bayangan": {"jala": "ular", "p": 2.4, "kulit": "ular_bayangan", "pendar": [Color.WHITE, 2.0]},
}

static var _bahan := {}
static var _meta := {}


## Id model khas peta (Lereng Gunung Berapi: goblin & orc batu berkulit lava).
static func _resep(id: String, map_id := "") -> Dictionary:
	if map_id == "gunung_batu" and DAFTAR.has(id + "_lava"):
		return DAFTAR[id + "_lava"]
	return DAFTAR.get(id, {})


static func ada(id: String) -> bool:
	var r := _resep(id)
	return not r.is_empty() and ResourceLoader.exists(DIR + str(r.jala) + ".glb")


## Tinggi tampak (petak), untuk letak nama & bar nyawa.
static func tinggi(id: String, map_id := "") -> float:
	var r := _resep(id, map_id)
	if r.is_empty():
		return 1.0
	return float(meta(str(r.jala)).get("tinggi", 1.0)) * _skala(r)


static func meta(jala: String) -> Dictionary:
	if not _meta.has(jala):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + jala + ".json"))
		_meta[jala] = j if j is Dictionary else {"klip": {}}
	return _meta[jala]


static func _skala(r: Dictionary) -> float:
	var m := meta(str(r.jala))
	if r.has("p"):
		return float(r.p) / maxf(0.01, float(m.get("panjang", 1.0)))
	return float(r.get("t", 1.0)) / maxf(0.01, float(m.get("tinggi", 1.0)))


static func buat(id: String, map_id := "") -> Node3D:
	var r := _resep(id, map_id)
	if r.is_empty():
		return null
	var ps := load(DIR + str(r.jala) + ".glb") as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	var rig: Node3D = RigMonster.new()
	rig.name = id
	var badan := Node3D.new()
	badan.name = "body"
	rig.add_child(badan)
	badan.add_child(inst)
	var s := _skala(r)
	inst.scale = Vector3.ONE * s
	var mat := bahan(r)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, mat)
		mi.lod_bias = 1.0
		mi.extra_cull_margin = 0.6 * float(meta(str(r.jala)).get("panjang", 1.0))
	for a: Array in r.get("alat", []):
		_pasang_alat(inst, a)
	rig.bos = bool(r.get("bos", false))
	rig.naga = bool(r.get("naga", false))
	if r.has("api"):
		rig.api_warna = r.api
	var aps := inst.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		rig.siapkan(aps[0], meta(str(r.jala)), s)
	return rig


static func _tek(nama: String) -> Texture2D:
	for e: String in [".jpg", ".png"]:
		var p := DIR + "tek/" + nama + e
		if ResourceLoader.exists(p):
			return load(p)
	return null


## Bahan PBR bersama (satu per resep kulit), jadi musuh sejenis digambar dengan bahan yang sama.
static func bahan(r: Dictionary) -> StandardMaterial3D:
	var k := str(r.get("kulit", r.jala))
	var kunci := "%s|%s|%s" % [k, r.get("warna", ""), r.get("pendar", "")]
	if _bahan.has(kunci):
		return _bahan[kunci]
	var m := StandardMaterial3D.new()
	m.resource_name = "monster_" + k
	m.albedo_texture = _tek(k + "_a")
	m.albedo_color = r.get("warna", Color.WHITE)
	var n := _tek(k + "_n")
	if n == null:
		n = _tek(str(r.jala) + "_n")
	if n != null:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = float(r.get("normal", 1.0))
	var o := _tek(k + "_o")
	if o == null:
		o = _tek(str(r.jala) + "_o")
	if o != null:
		m.ao_enabled = true
		m.ao_texture = o
		m.ao_light_affect = 0.45
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = o
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic = 1.0
		m.metallic_texture = o
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	var e := _tek(k + "_e")
	if e != null:
		var p: Array = r.get("pendar", [Color.WHITE, 1.6])
		m.emission_enabled = true
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_texture = e
		m.emission = p[0]
		m.emission_energy_multiplier = float(p[1])
	m.rim_enabled = true  # tepi tipis supaya siluet terbaca di hutan/gua
	m.rim = float(r.get("tepi", 0.18))
	m.rim_tint = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED if bool(r.get("dua_sisi", false)) else BaseMaterial3D.CULL_BACK
	_bahan[kunci] = m
	return m


## Senjata/perlengkapan di tulang: [nama alat, tulang, geser, putar(derajat), skala]
static func _pasang_alat(inst: Node3D, a: Array) -> void:
	var sk := inst.find_children("*", "Skeleton3D", true, false)
	var ps := load(DIR + "alat_" + str(a[0]) + ".glb") as PackedScene if ResourceLoader.exists(DIR + "alat_" + str(a[0]) + ".glb") else null
	if sk.is_empty() or ps == null:
		return
	var b := BoneAttachment3D.new()
	b.bone_name = str(a[1])
	sk[0].add_child(b)
	var n := ps.instantiate() as Node3D
	b.add_child(n)
	n.position = a[2]
	n.rotation_degrees = a[3]
	n.scale = Vector3.ONE * float(a[4])
	var m := bahan({"jala": "senjata"})
	for q in n.find_children("*", "MeshInstance3D", true, false):
		(q as MeshInstance3D).set_surface_override_material(0, m)
