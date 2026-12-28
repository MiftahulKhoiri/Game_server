extends RefCounted
## Data statis server (peta, barang, musuh, cerita, ...) dari data/lokal/data.json, dimuat sekali.
## Berkas itu diekspor dari sumber Go (internal/game/ekspor_lokal_test.go); jangan diubah manual.

const Bentuk = preload("res://games/the_last_dragon_2/scripts/lokal/bentuk.gd")
const BERKAS := "res://games/the_last_dragon_2/data/lokal/data.json"

static var d := {}          ## seluruh data (bilangan bulat = int)
static var musuh := {}      ## id -> musuh (yang pertama di daftar)
static var barang := {}     ## id -> ItemDef lengkap
static var kosmetik := {}   ## id -> Cosmetic lengkap
static var misi := {}       ## id -> QuestDef lengkap
static var cerita := []     ## StoryStep lengkap
static var pahlawan := {}   ## id -> HeroDef
static var formasi := {}    ## id -> FormationDef
static var kemampuan := {}  ## id -> TalentDef (needs/need_rank selalu ada)
static var pencapaian := {} ## id -> AchievementDef
static var resep := {}      ## id -> Recipe
static var peti := {}       ## id -> ChestDef
static var ujian := {}      ## peta -> TrialDef
static var rahasia := {}    ## id -> Secret
static var warga := {}      ## id -> true
static var bos_ujian := {}  ## id bos wilayah ujian -> true


static func muat() -> bool:
	if not d.is_empty():
		return true
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(BERKAS))
	if not v is Dictionary:
		push_error("Data mesin lokal tidak terbaca: " + BERKAS)
		return false
	var semua: Dictionary = Bentuk.bulatkan(v)
	Bentuk.siapkan(semua.skema)
	for e: Dictionary in semua.musuh:
		if not musuh.has(e.ID):
			musuh[e.ID] = e
	for x: Dictionary in semua.barang:
		if not barang.has(x.id):
			barang[x.id] = Bentuk.isi("ItemDef", x)
	for x: Dictionary in semua.kosmetik:
		kosmetik[x.id] = Bentuk.isi("Cosmetic", x)
	for x: Dictionary in semua.misi:
		misi[x.id] = Bentuk.isi("QuestDef", x)
	for x: Dictionary in semua.cerita:
		cerita.append(Bentuk.isi("StoryStep", x))
	for x: Dictionary in semua.kemampuan:
		var t := x.duplicate()
		t["needs"] = x.get("needs", "")
		t["need_rank"] = x.get("need_rank", 0)
		kemampuan[x.id] = t
	_indeks(semua.pahlawan, "id", pahlawan)
	_indeks(semua.formasi, "id", formasi)
	_indeks(semua.pencapaian, "id", pencapaian)
	_indeks(semua.resep, "id", resep)
	_indeks(semua.peti, "id", peti)
	_indeks(semua.rahasia, "id", rahasia)
	_indeks(semua.ujian, "Map", ujian)
	for t: Dictionary in semua.ujian:
		for i: int in range(1, semua.tahap.size() + 1):
			bos_ujian["%s%d" % [t.BossPrefix, i]] = true
	for w: String in semua.warga:
		warga[w] = true
	d = semua
	return true


static func _indeks(list: Array, kunci: String, ke: Dictionary) -> void:
	for x: Dictionary in list:
		ke[x[kunci]] = x
