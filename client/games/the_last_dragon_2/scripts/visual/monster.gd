extends RefCounted
## Musuh & makhluk realistis (The Last Dragon 3.0.0). Pintu tunggal: ada(id), buat(id, map_id), tinggi(id).
## Jala + rangka + klip di assets/monster/<jala>.glb, tekstur di assets/monster/tek/, dibuat oleh tools/tld_aset/monster/.
## Arah depan +Z, kaki di y=0, satuan = petak.

const RigMonster := preload("res://games/the_last_dragon_2/scripts/visual/monster_rig.gd")
const DIR := "res://games/the_last_dragon_2/assets/monster/"
const LAVA := Color("ff6a1a")
const UNGU := Color("a050ff")

## Alat genggam: [nama, tulang, geser, putar (derajat), skala] dalam ruang tulang tangan (satuan jala).
const G_GOLOK := ["golok", "tangan.r", Vector3(0, 0.055, 0.0), Vector3(0, 0, 0), 0.75]
const G_PENTUNG := ["pentung", "tangan.r", Vector3(0, 0.055, 0.0), Vector3(0, 0, 0), 0.75]
const G_KAPAK := ["kapak", "tangan.r", Vector3(0, 0.055, 0.0), Vector3(0, 0, 0), 0.8]
const G_TOMBAK := ["tombak", "tangan.r", Vector3(0, 0.055, 0.0), Vector3(0, 0, 0), 0.8]
const G_PALU := ["palu", "tangan.r", Vector3(0, 0.055, 0.0), Vector3(0, 0, 0), 0.8]

## Pelindung (mode "R": letak di ruang jala, y = atas, +z = depan).
const G_HELM := ["helm", "kepala", Vector3(-0.005, 0.862, 0.045), Vector3(8, 0, 0), Vector3(0.078, 0.082, 0.084), "R"]
const G_MAHKOTA := ["mahkota", "kepala", Vector3(-0.005, 0.862, 0.040), Vector3(6, 0, 0), Vector3(0.074, 0.075, 0.080), "R"]
const G_BAHU_L := ["pauldron", "bahu.l", Vector3(0.175, 0.775, -0.055), Vector3(0, 0, -12), Vector3(0.088, 0.086, 0.092), "R"]
const G_BAHU_R := ["pauldron", "bahu.r", Vector3(-0.175, 0.775, -0.055), Vector3(0, 180, 12), Vector3(0.088, 0.086, 0.092), "R"]

const G_TANDUK := ["tanduk_iblis", "kepala", Vector3(-0.004, 0.930, 0.030), Vector3(0, 0, 0), Vector3(0.098, 0.105, 0.098), "R", Color(0.34, 0.27, 0.24)]
const G_DURI_L := ["duri_batu", "bahu.l", Vector3(0.200, 0.835, -0.055), Vector3(0, 0, 0), Vector3(0.10, 0.10, 0.10), "R", Color(0.24, 0.2, 0.19)]
const G_DURI_R := ["duri_batu", "bahu.r", Vector3(-0.200, 0.835, -0.055), Vector3(0, 180, 0), Vector3(0.10, 0.10, 0.10), "R", Color(0.24, 0.2, 0.19)]

const BESI_TUA := Color(0.55, 0.52, 0.5)
const BESI_GELAP := Color(0.36, 0.33, 0.44)
const EMAS := Color(1.35, 1.0, 0.5)
const O_HELM := ["helm", "kepala", Vector3(0, 0.905, 0.060), Vector3(4, 0, 0), Vector3(0.083, 0.080, 0.090), "R", BESI_TUA]
const O_BAHU_L := ["pauldron", "bahu.l", Vector3(0.165, 0.760, 0.0), Vector3(0, 0, -10), Vector3(0.105, 0.10, 0.115), "R", BESI_TUA]
const O_BAHU_R := ["pauldron", "bahu.r", Vector3(-0.165, 0.760, 0.0), Vector3(0, 180, 10), Vector3(0.105, 0.10, 0.115), "R", BESI_TUA]
const O_KAPAK := ["kapak", "tangan.r", Vector3(0, 0.06, 0.0), Vector3(0, 0, 0), 0.95]
const O_PENTUNG := ["pentung", "tangan.r", Vector3(0, 0.06, 0.0), Vector3(0, 0, 0), 0.9]
const O_GOLOK := ["golok", "tangan.r", Vector3(0, 0.06, 0.0), Vector3(0, 0, 0), 1.0]
const O_PEDANG := ["pedang", "tangan.r", Vector3(0, 0.06, 0.0), Vector3(0, 0, 0), 0.9]
const O_PALU := ["palu", "tangan.r", Vector3(0, 0.06, 0.0), Vector3(0, 0, 0), 0.78]
const B_DURI_L := ["duri_batu", "bahu.l", Vector3(0.200, 0.760, 0.01), Vector3(0, 0, 0), Vector3(0.105, 0.09, 0.12), "R", Color(0.7, 0.7, 0.66)]
const B_DURI_R := ["duri_batu", "bahu.r", Vector3(-0.200, 0.760, 0.01), Vector3(0, 180, 0), Vector3(0.105, 0.09, 0.12), "R", Color(0.7, 0.7, 0.66)]
const B_MAHKOTA := ["mahkota", "kepala", Vector3(0, 0.835, 0.075), Vector3(4, 0, 0), Vector3(0.080, 0.075, 0.088), "R"]
const B_HELM := ["helm", "kepala", Vector3(0, 0.825, 0.078), Vector3(4, 0, 0), Vector3(0.088, 0.085, 0.095), "R", EMAS]
const B_BAHU_L := ["pauldron", "bahu.l", Vector3(0.215, 0.720, 0.0), Vector3(0, 0, -10), Vector3(0.135, 0.12, 0.15), "R", Color(0.42, 0.4, 0.4)]
const B_BAHU_R := ["pauldron", "bahu.r", Vector3(-0.215, 0.720, 0.0), Vector3(0, 180, 10), Vector3(0.135, 0.12, 0.15), "R", Color(0.42, 0.4, 0.4)]

## id -> resep. jala = berkas GLB; t = tinggi (petak) atau p = panjang (petak); kulit = nama tekstur (bawaan: jala);
## warna = pengali; pendar = [warna, kuat]; alat = [[nama, tulang], ...]; bos, naga = perilaku.
const DAFTAR := {
	"aldragor": {"jala": "naga", "t": 3.3, "kulit": "naga_kutuk", "pendar": [Color.WHITE, 2.0], "naga": true, "bos": true, "api": Color("b060ff"), "tepi": 0.3},
	"aldragor_bebas": {"jala": "naga", "t": 3.3, "pendar": [Color.WHITE, 1.2], "naga": true, "bos": true, "tepi": 0.3},
	"ogre_gunung_1": {"jala": "naga_berat", "t": 2.7, "kulit": "naga_lava", "pendar": [Color.WHITE, 1.3], "naga": true, "bos": true},
	"ogre_gunung_2": {"jala": "naga_berat", "t": 3.1, "kulit": "naga_lava", "pendar": [Color(1.0, 0.9, 0.8), 1.5], "naga": true, "bos": true},
	"ogre_gunung_3": {"jala": "naga_berat", "t": 3.6, "kulit": "naga_lava", "pendar": [Color(1.0, 0.8, 0.7), 1.8], "naga": true, "bos": true},
	"naga_bayangan": {"jala": "naga_ramping", "t": 1.45, "kulit": "naga_bayangan", "pendar": [Color.WHITE, 1.8], "naga": true, "api": Color("a050ff"), "tepi": 0.35},
	"naga_api": {"jala": "naga_ramping", "t": 1.6, "kulit": "naga_api", "pendar": [Color.WHITE, 1.4], "naga": true},
	"goblin": {"jala": "goblin", "t": 0.80, "alat": [G_GOLOK]},
	"goblin_pemburu": {"jala": "goblin_kurus", "t": 0.92, "kulit": "goblin_kurus", "alat": [G_TOMBAK]},
	"goblin_penjaga": {"jala": "goblin_kuat", "t": 0.90, "kulit": "goblin_kuat", "alat": [G_KAPAK, G_HELM, G_BAHU_L, G_BAHU_R]},
	"goblin_penyerbu": {"jala": "goblin", "t": 0.86, "kulit": "goblin_merah", "alat": [G_PENTUNG]},
	"goblin_hutan_1": {"jala": "goblin_raja", "t": 1.35, "kulit": "goblin_raja", "alat": [G_PENTUNG, G_MAHKOTA, G_BAHU_L, G_BAHU_R], "bos": true},
	"goblin_hutan_2": {"jala": "goblin_raja", "t": 1.6, "kulit": "goblin_raja", "warna": Color(1.0, 0.95, 0.82), "alat": [G_KAPAK, G_MAHKOTA, G_BAHU_L, G_BAHU_R], "bos": true},
	"goblin_hutan_3": {"jala": "goblin_raja", "t": 1.9, "kulit": "goblin_raja", "warna": Color(1.0, 0.82, 0.74), "alat": [G_PALU, G_MAHKOTA, G_BAHU_L, G_BAHU_R], "bos": true},
	"goblin_lava": {"jala": "goblin", "t": 0.84, "kulit": "goblin_lava", "pendar": [Color.WHITE, 1.3], "alat": [G_GOLOK]},
	"goblin_pemburu_lava": {"jala": "goblin_kurus", "t": 0.96, "kulit": "goblin_lava", "pendar": [Color.WHITE, 1.3], "alat": [G_TOMBAK]},
	"goblin_penjaga_lava": {"jala": "goblin_kuat", "t": 0.94, "kulit": "goblin_lava", "pendar": [Color.WHITE, 1.3], "alat": [G_KAPAK, G_HELM, G_BAHU_L, G_BAHU_R]},
	"serigala_hutan": {"jala": "serigala", "t": 0.86, "pendar": [Color.WHITE, 1.2]},
	"serigala_hitam": {"jala": "serigala", "t": 0.95, "kulit": "serigala_hitam", "tepi": 0.3},
	"serigala_alfa": {"jala": "serigala_besar", "t": 1.12, "kulit": "serigala_alfa", "pendar": [Color.WHITE, 1.4]},
	"rubah_hutan": {"jala": "rubah", "t": 0.60, "pendar": [Color.WHITE, 1.2]},
	"serigala_lava": {"jala": "serigala", "t": 0.95, "kulit": "serigala_lava", "pendar": [Color.WHITE, 1.4]},
	"serigala_batu": {"jala": "serigala", "t": 0.95, "kulit": "serigala_batu", "pendar": [Color.WHITE, 1.4]},
	"serigala_bayangan": {"jala": "serigala_besar", "t": 1.05, "kulit": "serigala_bayangan", "pendar": [Color.WHITE, 1.8], "tepi": 0.35},
	"rubah_lava": {"jala": "rubah", "t": 0.66, "kulit": "serigala_lava", "pendar": [Color.WHITE, 1.4]},
	"rubah_batu": {"jala": "rubah", "t": 0.66, "kulit": "serigala_batu", "pendar": [Color.WHITE, 1.4]},
	"rubah_bayangan": {"jala": "rubah", "t": 0.72, "kulit": "serigala_bayangan", "pendar": [Color.WHITE, 1.8], "tepi": 0.35},
	"ogre_rawa": {"jala": "ogre", "t": 1.30, "kulit": "ogre_rawa", "alat": [G_PENTUNG]},
	"golem_lava": {"jala": "iblis", "t": 1.40, "kulit": "iblis_lava", "pendar": [Color.WHITE, 1.5], "alat": [G_TANDUK, G_DURI_L, G_DURI_R]},
	"iblis_bayangan": {"jala": "iblis", "t": 1.55, "kulit": "iblis_bayangan", "pendar": [Color.WHITE, 1.9], "tepi": 0.35, "alat": [G_TANDUK, G_DURI_L, G_DURI_R]},
	"iblis_biru": {"jala": "iblis", "t": 1.55, "kulit": "iblis_bayangan", "pendar": [Color.WHITE, 1.9], "tepi": 0.35, "alat": [G_TANDUK, G_DURI_L, G_DURI_R]},
	"orc_gua": {"jala": "orc", "t": 1.30, "kulit": "orc_gua", "pendar": [Color.WHITE, 1.4], "alat": [O_PENTUNG]},
	"orc_penyerbu": {"jala": "orc", "t": 1.35, "kulit": "orc_merah", "pendar": [Color.WHITE, 1.4], "alat": [O_GOLOK]},
	"orc_penjaga": {"jala": "orc_penjaga", "t": 1.40, "kulit": "orc", "pendar": [Color.WHITE, 1.4], "alat": [O_KAPAK, O_HELM, O_BAHU_L, O_BAHU_R]},
	"orc_buas": {"jala": "orc_buas", "t": 1.45, "kulit": "orc_merah", "pendar": [Color.WHITE, 1.4]},
	"orc_kegelapan": {"jala": "orc_penjaga", "t": 1.5, "kulit": "orc_gelap", "pendar": [Color.WHITE, 1.9], "tepi": 0.35, "alat": [O_PEDANG, O_HELM, O_BAHU_L, O_BAHU_R]},
	"ogre_batu": {"jala": "orc_batu", "t": 1.35, "pendar": [Color.WHITE, 1.5], "alat": [O_PALU]},
	"orc_batu_lava": {"jala": "orc_batu", "t": 1.40, "kulit": "orc_lava", "pendar": [Color.WHITE, 1.4], "alat": [O_PALU]},
	"kepala_goblin_1": {"jala": "orc_batu", "t": 1.8, "pendar": [Color.WHITE, 1.6], "alat": [O_PALU, B_DURI_L, B_DURI_R], "bos": true},
	"kepala_goblin_2": {"jala": "orc_batu", "t": 2.1, "pendar": [Color.WHITE, 1.6], "warna": Color(0.86, 0.9, 1.0), "alat": [O_KAPAK, B_BAHU_L, B_BAHU_R], "bos": true},
	"kepala_goblin_3": {"jala": "orc_batu", "t": 2.45, "pendar": [Color.WHITE, 1.6], "warna": Color(1.0, 0.86, 0.76), "alat": [O_PALU, B_DURI_L, B_DURI_R, B_MAHKOTA], "bos": true},
	"raja_goblin": {"jala": "orc_batu", "t": 2.5, "kulit": "panglima", "warna": Color(0.62, 0.58, 0.6), "pendar": [Color.WHITE, 1.8], "alat": [O_PALU, B_HELM, B_BAHU_L, B_BAHU_R], "bos": true},
	"babi_hutan": {"jala": "babi", "t": 0.72, "pendar": [Color.WHITE, 1.2]},
	"babi_bertaring": {"jala": "babi_taring", "t": 0.88, "kulit": "babi_taring", "pendar": [Color.WHITE, 1.3]},
	"babi_lava": {"jala": "babi", "t": 0.80, "kulit": "babi_lava", "pendar": [Color.WHITE, 1.4]},
	"babi_batu": {"jala": "babi", "t": 0.80, "kulit": "babi_batu", "pendar": [Color.WHITE, 1.4]},
	"babi_bayangan": {"jala": "babi_taring", "t": 0.90, "kulit": "babi_bayangan", "pendar": [Color.WHITE, 1.8], "tepi": 0.35},
	"kelelawar_hutan": {"jala": "kelelawar", "t": 0.75, "pendar": [Color.WHITE, 1.5]},
	"kelelawar_gua": {"jala": "kelelawar", "t": 0.85, "kulit": "kelelawar_gua", "pendar": [Color.WHITE, 1.5]},
	"kelelawar_istana": {"jala": "kelelawar", "t": 1.0, "kulit": "kelelawar_istana", "pendar": [Color.WHITE, 2.0]},
	"beruang_hutan": {"jala": "beruang", "t": 1.15, "pendar": [Color.WHITE, 1.2]},
	"beruang_lava": {"jala": "beruang", "t": 1.20, "kulit": "beruang_lava", "pendar": [Color.WHITE, 1.4]},
	"beruang_batu": {"jala": "beruang", "t": 1.20, "kulit": "beruang_batu", "pendar": [Color.WHITE, 1.4]},
	"beruang_bayangan": {"jala": "beruang", "t": 1.30, "kulit": "beruang_bayangan", "pendar": [Color.WHITE, 1.8], "tepi": 0.35},
	"ular_tulang": {"jala": "ular_tulang", "p": 2.7, "pendar": [Color(1, 0.4, 0.25), 1.6]},
	"prajurit_kutukan": {"jala": "kerangka", "t": 1.18, "warna": Color(0.52, 0.46, 0.62), "pendar": [Color(0.75, 0.35, 1.0), 2.6], "tepi": 0.4, "alat": [["pedang", "tangan.r", Vector3(0, 0.05, 0.0), Vector3(0, 0, 0), 0.85], ["helm", "kepala", Vector3(0, 0.945, -0.004), Vector3(-6, 0, 0), Vector3(0.060, 0.064, 0.066), "R", BESI_GELAP], ["pauldron", "bahu.l", Vector3(0.112, 0.800, -0.020), Vector3(0, 0, -10), Vector3(0.066, 0.062, 0.070), "R", BESI_GELAP], ["pauldron", "bahu.r", Vector3(-0.112, 0.800, -0.020), Vector3(0, 180, 10), Vector3(0.066, 0.062, 0.070), "R", BESI_GELAP]]},
	"tikus_sawah": {"jala": "tikus", "t": 0.52, "pendar": [Color.WHITE, 1.2]},
	"kancil_hutan": {"jala": "kancil", "t": 0.60},
	"anak_ayam": {"jala": "ayam", "t": 0.30},
	"golem_kerikil": {"jala": "kerangka", "t": 1.0, "pendar": [Color(0.5, 0.8, 1.0), 1.8], "alat": [["pedang", "tangan.r", Vector3(0, 0.05, 0.0), Vector3(0, 0, 0), 0.7], ["helm", "kepala", Vector3(0, 0.945, -0.004), Vector3(-6, 0, 0), Vector3(0.058, 0.060, 0.064), "R"]]},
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
		var q: int = load("res://games/the_last_dragon_2/scripts/visual/orang.gd")._mutu()
		mi.lod_bias = [0.4, 0.6, 1.0][q]
		mi.visibility_range_end = [26.0, 36.0, 55.0][q]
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
	n.scale = a[4] if a[4] is Vector3 else Vector3.ONE * float(a[4])
	if a.size() > 5:  # "R": letak dalam ruang jala saat pose istirahat (bukan ruang tulang)
		var bi: int = (sk[0] as Skeleton3D).find_bone(str(a[1]))
		if bi >= 0:
			n.transform = (sk[0] as Skeleton3D).get_bone_global_rest(bi).affine_inverse() * n.transform
	var m := bahan({"jala": "senjata", "warna": a[6]} if a.size() > 6 else {"jala": "senjata"})
	for q in n.find_children("*", "MeshInstance3D", true, false):
		(q as MeshInstance3D).set_surface_override_material(0, m)
