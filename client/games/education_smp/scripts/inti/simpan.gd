extends RefCounted
## Bentuk simpanan "Petualangan Hidup SMP" (skema 2) + migrasi dari game kuis 1.x (skema 1: levels/history/last_answers).
## Seluruh data lama disimpan utuh di `legacy.kuis_v1`; tidak pernah dibuang. Semua fungsi statis, hanya mengubah Dictionary.

const SCHEMA := 2
const HEROES := ["putra", "putri", "putri_kerudung"]
const MAX_NAME := 16
const NILAI := ["tabungan", "energi", "kepercayaan", "wawasan"]
const NILAI_AWAL := 8
const NILAI_MAKS := 20


static func bawaan() -> Dictionary:
	return {
		"schema": SCHEMA,
		"profile": {"name": "", "grade": 7, "hero": "putra", "created": ""},
		"rpg": {"xp": 0, "uang": 5000, "didapat": 0, "punya": ["seragam", "sepeda_hitam"], "pakai": {"kostum": "seragam", "sepeda": "sepeda_hitam"}},
		"nilai": {"tabungan": NILAI_AWAL, "energi": NILAI_AWAL, "kepercayaan": NILAI_AWAL, "wawasan": NILAI_AWAL},
		"cerita": {"peta": "", "bab": {}, "misi": {}, "lacak": {}, "pos": {}, "jam": {}, "tamat": ""},
		"album": {}, "rahasia": {}, "keputusan": {}, "jejak": 0, "proyek": {}, "duel": {"main": 0, "menang": 0}, "prestasi": {},
		"learning": {"totals": {"answered": 0, "correct": 0, "wrong": 0, "streak": 0, "best_streak": 0},
			"topics": {}, "history": [], "daily": {}},
		"academy": {},
		"waktu": {"total": 0, "harian": {}},
		"settings": {"music": true, "sfx": true, "gfx": "seimbang", "voice": "auto", "voice_id": "", "voice_rate": "normal",
			"voice_pitch": "normal", "song": "acak", "teks": "normal"},
		"seen": {},
		"migrated_from": 0,
		"legacy": {},
		"diag": [],
	}


## Dikenali dari isinya, bukan nomor skema saja: data dari server bisa datang tanpa melewati migrasi GameManager.
static func lama(d: Dictionary) -> bool:
	return not d.has("profile") and (d.has("levels") or d.has("history") or d.has("last_answers"))


static func migrations() -> Dictionary:
	return {1: func(d: Dictionary) -> Dictionary: return dari_v1(d) if lama(d) or d.is_empty() else lengkapi(d)}


static func naikkan(d: Dictionary) -> Dictionary:
	if d.is_empty():
		return bawaan()
	return dari_v1(d) if lama(d) else lengkapi(d)


static func dari_v1(old: Dictionary) -> Dictionary:
	var d := bawaan()
	d.legacy = {"kuis_v1": old.duplicate(true)}
	d.migrated_from = 1
	var lv: Dictionary = old.get("levels", {}) if typeof(old.get("levels")) == TYPE_DICTIONARY else {}
	var hist: Array = old.get("history", []) if typeof(old.get("history")) == TYPE_ARRAY else []
	var kelas := 7
	var lulus := 0
	for k in lv:
		var rec = lv[k]
		if typeof(rec) != TYPE_DICTIONARY:
			continue
		if int(rec.get("best", 0)) >= 70:
			lulus += 1
		for g in [8, 9]:
			if str(k).ends_with("/k%d" % g):
				kelas = maxi(kelas, g)
	d.profile.grade = kelas
	# Hadiah sambutan untuk usaha di game lama (tidak dihitung sebagai penguasaan materi baru).
	d.rpg.xp = mini(lulus * 20, 240)
	d.rpg.uang = 5000 + lulus * 1000
	for h in hist.slice(0, 30):
		if typeof(h) == TYPE_DICTIONARY:
			d.learning.history.append({"at": str(h.get("at", "")), "mode": "kuis lama", "subject": str(h.get("subject", "")), "topic": "",
				"grade": kelas, "correct": int(h.get("correct", 0)), "total": int(h.get("total", 0)), "score": int(h.get("score", 0))})
	return d


## Lengkapi kunci yang belum ada dan rapikan nilai yang rusak tanpa membuang isi.
static func lengkapi(d: Dictionary) -> Dictionary:
	_isi(d, bawaan())
	d.schema = SCHEMA
	d.profile.name = str(d.profile.name).substr(0, MAX_NAME)
	d.profile.grade = clampi(int(d.profile.grade), 7, 9)
	if not HEROES.has(str(d.profile.hero)):
		d.profile.hero = "putra"
	for k in NILAI:
		d.nilai[k] = clampi(int(d.nilai[k]), 0, NILAI_MAKS)
	d.rpg.uang = maxi(0, int(d.rpg.uang))
	return d


static func _isi(d: Dictionary, asal: Dictionary) -> void:
	for k in asal:
		if not d.has(k) or (typeof(asal[k]) == TYPE_DICTIONARY and typeof(d[k]) != TYPE_DICTIONARY) \
				or (typeof(asal[k]) == TYPE_ARRAY and typeof(d[k]) != TYPE_ARRAY):
			d[k] = asal[k]
		elif typeof(asal[k]) == TYPE_DICTIONARY:
			_isi(d[k], asal[k])


static func punya_profil(d: Dictionary) -> bool:
	return str(d.profile.name).strip_edges() != ""
