extends RefCounted
## Bahan bersama dunia The Last Dragon 3.0.0 (dipakai DUNIA-LUAR dan DUNIA-DALAM). Semua tekstur CC0 1024 (ASSETS.md).
##
## Dua cara memakai:
##  1. padat(): SATU ShaderMaterial untuk semua benda (larik tekstur). Tiap titik mesh membawa nomor lapis, rona, dan nyala, jadi
##     ratusan benda berbeda bahan bisa digabung menjadi satu mesh = satu panggilan gambar. Rakit mesh-nya dengan rakit_bahan.gd.
##  2. mat("batu_balok", ...): StandardMaterial3D biasa dari berkas terpisah (albedo/normal/roughness), untuk benda tunggal.

const DIR := "res://games/the_last_dragon_2/assets/bahan/"
const LAPIS := {"batu_dinding": 0, "batu_balok": 1, "batu_lumut": 2, "batu_bata": 3, "plester": 4, "papan": 5, "papan_gelap": 6, "papan_datar": 7,
	"jerami": 8, "sirap": 9, "genteng": 10, "tebing": 11, "basal": 12, "besi": 13, "besi_karat": 14, "kain": 15,
	"kulit_ek": 16, "kulit_pinus": 17, "kulit_birch": 18, "kobel": 19, "lantai_batu": 20, "kulit_hewan": 21, "polos": 22, "lumut": 23,
	"m_bongkah": 24, "m_batu_lumut": 25, "m_batu_abu": 26, "m_tebing": 27, "m_tunggul": 28, "m_batang": 29, "m_akar": 30, "m_barang": 31}
## Ukuran satu ulangan tekstur dalam petak (1 petak = 1,75 m). Pakai sebagai pembagi UV supaya batu/papan seukuran nyata.
const UKURAN := {"batu_dinding": 1.5, "batu_balok": 1.6, "batu_lumut": 1.4, "batu_bata": 1.1, "plester": 1.6, "papan": 1.1, "papan_gelap": 1.1, "papan_datar": 1.2,
	"jerami": 1.6, "sirap": 1.5, "genteng": 1.6, "tebing": 2.2, "basal": 2.0, "besi": 1.0, "besi_karat": 1.0, "kain": 0.8,
	"kulit_ek": 0.9, "kulit_pinus": 0.8, "kulit_birch": 0.9, "kobel": 1.5, "lantai_batu": 1.8, "kulit_hewan": 0.7, "polos": 0.6, "lumut": 1.2}

static var _padat: ShaderMaterial
static var _mats: Dictionary = {}


## Bahan tunggal untuk semua mesh rakitan (lihat padat.gdshader).
static func padat() -> ShaderMaterial:
	if _padat == null:
		_padat = ShaderMaterial.new()
		_padat.shader = load("res://games/the_last_dragon_2/scripts/visual/padat.gdshader")
		_padat.set_shader_parameter("warna_l", load(DIR + "larik_d.jpg"))
		_padat.set_shader_parameter("rinci_l", load(DIR + "larik_n.jpg"))
	return _padat


## Salinan padat() dengan parameter sendiri (mis. ruangan: nyala tetap, tanpa pudar kamera).
static func padat_baru() -> ShaderMaterial:
	return padat().duplicate() as ShaderMaterial


## StandardMaterial3D dari tekstur terpisah. `skala` = ulangan per satuan UV; `triplanar` = tanpa UV (koordinat dunia, per petak).
static func mat(nama: String, rona := Color.WHITE, skala := 1.0, triplanar := false, logam := 0.0) -> StandardMaterial3D:
	var key := "%s|%s|%.3f|%s|%.2f" % [nama, rona.to_html(), skala, triplanar, logam]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(DIR + nama + "_d.jpg")
	m.albedo_color = rona
	if ResourceLoader.exists(DIR + nama + "_n.jpg"):
		m.normal_enabled = true
		m.normal_texture = load(DIR + nama + "_n.jpg")
		m.roughness_texture = load(DIR + nama + "_r.jpg")
	m.metallic = logam
	m.uv1_scale = Vector3.ONE * skala
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * (skala / float(UKURAN.get(nama, 1.0)))
	_mats[key] = m
	return m


## Dipanggil penyalur dunia: 0 siang .. 1 malam (jendela & lentera), dan basah hujan 0..1.
static func set_malam(n: float) -> void:
	padat().set_shader_parameter("malam", n)


static func set_basah(v: float) -> void:
	padat().set_shader_parameter("basah", v)
