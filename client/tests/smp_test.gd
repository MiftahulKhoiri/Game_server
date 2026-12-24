extends SceneTree
## Uji inti "Petualangan Hidup SMP" (headless): bank soal & semua tipe soal, adaptasi, data cerita (rujukan sah, tidak ada
## misi buntu), simpanan skema 2 + migrasi kuis 1.x, ekonomi, laporan, lalu main otomatis TIGA BAB dari profil baru
## sampai tamat — sekali dengan dunia & proyek tiruan (cepat), sekali dengan dunia 3D & 20 proyek asli.
## Jalankan: GODOT=... scripts/smp-test.sh     Hanya bagian cepat: SMP_CEPAT=1

const D := "res://games/education_smp/scripts/"
const SmpData := preload("res://games/education_smp/scripts/belajar/smp_data.gd")
const SmpGen := preload("res://games/education_smp/scripts/belajar/smp_gen.gd")
const SmpQuestion := preload("res://games/education_smp/scripts/belajar/smp_question.gd")
const Adaptive := preload("res://games/education_smp/scripts/belajar/adaptive.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")
const BankAudit := preload("res://games/education_smp/scripts/belajar/bank_audit.gd")
const ChallengeView := preload("res://games/education_smp/scripts/belajar/challenge_view.gd")
const LessonView := preload("res://games/education_smp/scripts/belajar/lesson_view.gd")
const Simpan := preload("res://games/education_smp/scripts/inti/simpan.gd")
const Cerita := preload("res://games/education_smp/scripts/inti/cerita.gd")
const Ekonomi := preload("res://games/education_smp/scripts/inti/ekonomi.gd")
const Duel := preload("res://games/education_smp/scripts/inti/duel.gd")
const Keputusan := preload("res://games/education_smp/scripts/inti/keputusan.gd")
const Ponsel := preload("res://games/education_smp/scripts/inti/ponsel.gd")
const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const SaveManager := preload("res://core/save_manager.gd")
const SCENE := "res://games/education_smp/main.tscn"
const ID := "education_smp"

var _gagal := false
var _n := 0
var app: Node
var catatan := {}


## Dunia tiruan: API Kontrak 4 tanpa 3D.
class DuniaTiruan extends Node3D:
	signal interaksi(jenis: String, id: String)
	signal fokus(teks: String)
	signal tempat_masuk(id: String)
	var kendali: Control
	var peta_mini: Control
	var tokoh := {}
	var barang := {}
	var pos := Vector3(1, 0, 1)
	var salah: Array = []
	var tempat: Dictionary = {}

	func bangun(peta: String, _c: Dictionary) -> void:
		tempat = JSON.parse_string(FileAccess.get_file_as_string("res://games/education_smp/data/tokoh.json")).tempat[peta]
	func tambah_tokoh(id: String, d: Dictionary) -> void:
		if not tempat.has(str(d.tempat)):
			salah.append("tokoh %s di %s" % [id, d.tempat])
		tokoh[id] = d
	func buang_tokoh(id: String) -> void: tokoh.erase(id)
	func ada_tokoh(id: String) -> bool: return tokoh.has(id) or str(tempat.get(id, {}).get("warga", "")) != ""
	func atur_tanda(id: String, _t: String) -> void:
		if not ada_tokoh(id):
			salah.append("tanda " + id)
	func tambah_barang(uid: String, d: Dictionary) -> void:
		if not tempat.has(str(d.tempat)):
			salah.append("barang %s di %s" % [uid, d.tempat])
		barang[uid] = d
	func buang_barang(uid: String) -> void: barang.erase(uid)
	func atur_tujuan(t) -> void:
		if t is String and not tempat.has(t) and not ada_tokoh(t):
			salah.append("tujuan " + t)
	func posisi_pemain() -> Vector3: return pos
	func pindah(id: String) -> void:
		pos += Vector3(5, 0, 0)
		tempat_masuk.emit(id)
	func bicara(_id: String, _v: bool) -> void: pass
	func jeda(_v: bool) -> void: pass
	func atur_mutu(_m: int) -> void: pass


class ProyekTiruan extends Control:
	signal selesai(hasil: Dictionary)
	signal batal
	var id := ""
	func mulai(_t: int, _c: Dictionary) -> void: pass
	func uji_selesaikan() -> void: selesai.emit({"id": id, "lulus": true, "bintang": 3, "coba": 1})


func _initialize() -> void:
	await process_frame
	_hapus_simpanan()
	_uji_bank()
	await _uji_soal()
	_uji_adaptif()
	_uji_cerita()
	_uji_simpanan()
	_uji_ekonomi()
	_uji_laporan()
	_uji_tanpa_jaringan()
	await _uji_layar()
	await _main_semua(false)
	if OS.get_environment("SMP_CEPAT") != "1":
		await _main_semua(true)
	print("SMP: %d pemeriksaan, %s" % [_n, "GAGAL" if _gagal else "LULUS"])
	print("HASIL: " + ("GAGAL" if _gagal else "LULUS"))
	quit(1 if _gagal else 0)


func _cek(ok: bool, t: String) -> void:
	_n += 1
	print(("  ok   " if ok else "  GAGAL ") + t)
	if not ok:
		_gagal = true


func _tunggu(n := 2) -> void:
	for i in n:
		await process_frame


func _hapus_simpanan() -> void:
	for f in ["save.json", "save.json.bak"]:
		DirAccess.remove_absolute(SaveManager.dir_for(ID) + "/" + f)
	DirAccess.remove_absolute("user://education_smp_trail.txt")


# --- Bank soal ------------------------------------------------------------------------------------------------------------

func _uji_bank() -> void:
	print("== Bank soal & materi")
	var d := SmpData.new()
	_cek(d.load_data(), "bank_smp.json termuat tanpa galat (%d galat) %s" % [d.errors.size(), str(d.errors.slice(0, 3))])
	_cek(d.topics.size() == 92, "92 topik (%d)" % d.topics.size())
	var mapel := {}
	var tipe := {}
	for q in d.questions:
		mapel[str(q.subject)] = int(mapel.get(str(q.subject), 0)) + 1
		tipe[str(q.type)] = int(tipe.get(str(q.type), 0)) + 1
	_cek(mapel.size() == 7, "tujuh mapel: " + str(mapel))
	_cek(tipe.size() == 8, "delapan tipe soal: " + str(tipe))
	var tipis: Array = []
	for t in d.topics.values():
		for g in t.grades:
			if (d.by_topic_grade.get("%s/%d" % [t.id, int(g)], []) as Array).size() < 5:
				tipis.append(t.id)
	_cek(tipis.is_empty(), "tiap topik minimal 5 soal %s" % str(tipis))
	var l := Learning.new()
	_cek(l.setup(d), "materi untuk semua topik %s" % str(l.errors.slice(0, 3)))
	var a := BankAudit.audit(d.questions, d)
	_cek((a.errors as Array).is_empty(), "audit bank: %d galat, %d peringatan %s" % [a.errors.size(), a.warnings.size(), str(a.errors.slice(0, 3))])
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var buruk := 0
	var jml := 0
	for t in SmpGen.BAWAAN:
		for g in SmpGen.BAWAAN[t]:
			for k in SmpGen.BAWAAN[t][g]:
				for i in 60:
					var q := SmpGen.make(k, t, int(g), rng)
					jml += 1
					if q.is_empty() or d.validate_question(q) != "" or not is_equal_approx(float(q.answer), snappedf(float(q.answer), 0.001)):
						buruk += 1
	_cek(buruk == 0, "%d soal hitungan buatan mesin sah" % jml)


# --- Tampilan soal -----------------------------------------------------------------------------------------------------------

func jawab(v: Node, benar: bool) -> void:
	var q: Dictionary = v.q
	match str(q.type):
		"mc", "fill", "tf":
			var i: int = v._answer
			if not benar:
				i = (i + 1) % v._options.size()
			v._choose(i)
		"angka":
			v.kirim_angka(str(float(q.answer) if benar else float(q.answer) + 7.0 + float(q.get("tolerance", 0)) * 3.0).replace(".", ","))
		"order_words", "sort_numbers":
			var sasaran: Array = v._target.duplicate()
			if not benar:
				sasaran.reverse()
			for x in sasaran:
				if v._done:
					break
				v._place(v._pool.find(x))
		"match":
			for i in (q.pairs as Array).size():
				if v._left_btns[i].disabled:
					continue
				if not benar:
					v._pick_left(i)
					v._pick_right(v._right_vals.find(str(q.pairs[(i + 1) % q.pairs.size()][1])))
				if not v._done:
					v._pick_left(i)
					v._pick_right(v._right_vals.find(str(q.pairs[i][1])))
		"classify":
			while not v._done:
				var w := int(v._items[v._item_i][1])
				v._put(w if benar else (w + 1) % (q.bins as Array).size())


func _uji_soal() -> void:
	print("== Delapan tipe soal, tiga mode")
	var d := SmpData.new()
	d.load_data()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var per := {}
	for q in d.questions:
		if not per.has(q.type):
			per[q.type] = []
		if per[q.type].size() < 6:
			per[q.type].append(q)
	for tipe in per:
		var salah: Array = []
		for mode in ["latihan", "petualangan", "kuis"]:
			for q in per[tipe]:
				for benar in [true, false]:
					var v := SmpQuestion.new()
					root.add_child(v)
					v.setup(q, mode, rng, {}, null)
					var hasil := []
					v.finished.connect(func(r: Dictionary) -> void: hasil.append(r))
					for k in 4:
						if not v._done:
							jawab(v, benar)
					if mode != "kuis":
						v._emit_finish()
					await process_frame
					if hasil.is_empty() or bool(hasil[0].first_try) != benar:
						salah.append("%s/%s/%s" % [q.id, mode, benar])
					v.queue_free()
		_cek(salah.is_empty(), "tipe %s: benar & salah dinilai tepat %s" % [tipe, str(salah.slice(0, 3))])
	var v := SmpQuestion.new()
	root.add_child(v)
	v.setup({"id": "x", "type": "angka", "q": "?", "answer": -2.5, "tolerance": 0.05, "unit": "m", "explain": "e", "topic": "t", "grade": 7}, "latihan", rng, {}, null)
	for t in ["2", ",", "5", "−"]:
		v._ketik(t)
	_cek(v._isian == "-2,5" and v._angka_tepat("-2,5") and v._angka_tepat("−2,54") and not v._angka_tepat("2,5"), "papan angka: koma, minus, toleransi")
	v.queue_free()


func _uji_adaptif() -> void:
	print("== Adaptasi")
	var st := {"recent": [], "seen": []}
	Adaptive.ensure(st)
	st.at_level = [1, 1, 1, 1, 0]
	_cek(int(Adaptive.decide(st).level) == 2, "4 dari 5 benar: level naik")
	st.at_level = [0, 0, 0]
	_cek(str(Adaptive.decide(st).mode) == "normal", "3 salah belum menurunkan apa pun")
	st.at_level = [0, 0, 0, 0, 0, 0, 1, 0]
	_cek(str(Adaptive.decide(st).mode) == "mudah", "8 jawaban, sering salah: soal lebih dasar")
	_cek(Adaptive.error_kind({"type": "angka", "q": "x", "answer": 12}, "-12") == "tanda", "salah tanda dikenali")
	_cek(Adaptive.error_kind({"type": "angka", "q": "x", "answer": 1.5}, "1500") == "satuan", "salah satuan dikenali")
	var d := SmpData.new()
	d.load_data()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var kurang: Array = []
	for t in d.topics.values():
		for g in t.grades:
			for mode in ["normal", "mudah", "tantang"]:
				var r: Dictionary = d.pick(str(t.id), int(g), 5, {"seen": []}, rng, {"mode": mode, "level": 2})
				var ids := {}
				for q in r.questions:
					ids[str(q.q)] = true
				if r.questions.size() < 5 or ids.size() < r.questions.size():
					kurang.append("%s/%s" % [t.id, mode])
	_cek(kurang.is_empty(), "5 soal berbeda untuk setiap topik dan mode %s" % str(kurang.slice(0, 4)))


# --- Cerita -------------------------------------------------------------------------------------------------------------------

func _uji_cerita() -> void:
	print("== Data cerita")
	var c := Cerita.new()
	_cek(c.muat(), "semua data cerita termuat %s" % str(c.errors))
	var d := SmpData.new()
	d.load_data()
	var salah: Array = []
	var proyek := {}
	for peta in c.PETA:
		var utama: Array = c.bab[peta].misi.filter(func(m): return m.jenis == "utama")
		var samping: Array = c.bab[peta].misi.filter(func(m): return m.jenis == "sampingan")
		var kp := 0
		for m in c.bab[peta].misi:
			for l in m.langkah:
				if l.has("di") and not c.tempat[peta].has(l.di):
					salah.append("%s: tempat %s" % [m.id, l.di])
				match str(l.j):
					"soal":
						if not d.topics.has(l.topik):
							salah.append("%s: topik %s" % [m.id, l.topik])
						elif int(d.topics[l.topik].grades[0]) != int(c.KELAS[peta]):
							salah.append("%s: topik %s bukan kelas bab" % [m.id, l.topik])
					"proyek":
						proyek[l.id] = true
						if not ResourceLoader.exists(D + "proyek/%s.gd" % l.id):
							salah.append("proyek %s belum ada" % l.id)
					"keputusan":
						kp += 1
						if c.keputusan_urut(peta, int(l.urut)).is_empty():
							salah.append("%s: keputusan ke-%d bab %s tidak ada" % [m.id, int(l.urut), peta])
					"foto":
						if not c.kartu.has(l.kartu):
							salah.append("%s: kartu %s" % [m.id, l.kartu])
				for x in Cerita._pembicara(l.get("d", [])):
					if x != "aku" and x != "-" and c.nama_tokoh(x, peta) == x:
						salah.append("%s: pembicara %s" % [m.id, x])
		_cek(utama.size() >= 8 and samping.size() >= 6 and kp >= 2, "%s: %d misi utama, %d sampingan, %d keputusan wajib" % [peta, utama.size(), samping.size(), kp])
	_cek(salah.is_empty(), "semua rujukan sah %s" % str(salah.slice(0, 6)))
	_cek(proyek.size() == 20, "20 proyek dipakai dalam cerita (%d)" % proyek.size())
	_cek(c.kartu.size() == 30 and c.rahasia.size() == 15, "30 kartu foto, 15 benda rahasia")
	_cek(c.jejak.size() == 9, "9 kutipan jejak terbaca; yang ke-10 ditulis pemain (%d)" % c.jejak.size())
	# Mesin murni: tiap misi bisa diselesaikan hanya dengan langkah yang ditawarkan.
	var p := Simpan.bawaan()
	p.profile.name = "Uji"
	for peta in c.PETA:
		c.masuk(p, peta)
		var jaga := 0
		while jaga < 600 and not (c.daftar(p, peta, "", "aktif").is_empty() and c.daftar(p, peta, "", "tersedia").is_empty()):
			jaga += 1
			for m in c.daftar(p, peta, "", "tersedia"):
				c.terima(p, str(m.id))
			for m in c.daftar(p, peta, "", "aktif"):
				c.maju(p, str(m.id))
		_cek(c.daftar(p, peta, "", "selesai").size() == c.bab[peta].misi.size() and c.bab_tamat(p, peta), "%s: tidak ada misi buntu" % peta)
	var q := Simpan.bawaan()
	_cek(c.bab_terbuka(q, "desa") and not c.bab_terbuka(q, "pantai"), "kelas 7: hanya desa terbuka")
	q.profile.grade = 9
	_cek(c.bab_terbuka(q, "kota"), "kelas 9: semua bab terbuka")
	c.ulang_bab(p, "desa")
	_cek(c.status(p, "d01") == "aktif" and c.bab_tamat(p, "desa"), "bab bisa diulang tanpa mengunci yang lain")


# --- Simpanan --------------------------------------------------------------------------------------------------------------------

func _uji_simpanan() -> void:
	print("== Simpanan & migrasi")
	var lama := {"levels": {"matematika/k8": {"best": 90, "last": 80, "attempts": 3}, "ipa/k7": {"best": 60, "last": 60, "attempts": 1}},
		"history": [{"at": "2026-11-01 10:00:00", "subject": "Matematika", "level": "Kelas 8", "mode": "kuis", "score": 90, "correct": 9, "total": 10}],
		"last_answers": [{"q": "1+1", "chosen": "2", "answer": "2", "correct": true}]}
	SaveManager.save(ID, lama, 1)
	var r := SaveManager.load_progress(ID, Simpan.SCHEMA, Simpan.migrations())
	var p: Dictionary = Simpan.naikkan(r.get("data", {}))
	_cek(int(r.schema_version) == 2 and int(p.migrated_from) == 1, "skema 1 naik ke 2")
	_cek(JSON.stringify(p.legacy.kuis_v1.levels) == JSON.stringify(JSON.parse_string(JSON.stringify(lama.levels))) and p.legacy.kuis_v1.last_answers.size() == 1, "seluruh data kuis lama utuh di legacy")
	_cek(int(p.profile.grade) == 8 and int(p.rpg.uang) == 6000 and p.learning.history.size() == 1, "kelas, bekal, riwayat dari data lama")
	_cek(FileAccess.file_exists(SaveManager.path_for(ID) + ".bak"), "salinan .bak skema 1 masih ada")
	var ulang: Dictionary = Simpan.naikkan(SaveManager.load_progress(ID, Simpan.SCHEMA, Simpan.migrations()).data)
	_cek(ulang.legacy.kuis_v1.levels.size() == 2, "dibuka kedua kali: legacy tetap ada")
	_cek(Simpan.naikkan({}).profile.grade == 7 and Simpan.naikkan(lama).has("legacy"), "data kosong & data server tanpa migrasi")
	var rusak := Simpan.naikkan({"profile": {"name": "Nama yang sangat panjang sekali", "grade": 99, "hero": "robot"}, "nilai": {"energi": 900}, "rpg": {"uang": -5}, "album": []})
	_cek(str(rusak.profile.name).length() <= 16 and int(rusak.profile.grade) == 9 and rusak.profile.hero == "putra" and int(rusak.nilai.energi) == 20
		and int(rusak.rpg.uang) == 0 and rusak.album is Dictionary, "nilai rusak dirapikan")
	_hapus_simpanan()


func _uji_ekonomi() -> void:
	print("== Ekonomi")
	var e := Ekonomi.new()
	_cek(e.muat(), "toko & prestasi termuat")
	_cek(Ekonomi.level(0) == 1 and Ekonomi.level(59) == 1 and Ekonomi.level(60) == 2 and Ekonomi.level(Ekonomi.xp_untuk(9)) == 9, "ambang level")
	var p := Simpan.bawaan()
	_cek(e.beli(p, "kaus_jejak") != "" and int(p.rpg.uang) == 5000, "uang kurang: tidak jadi beli, uang tetap")
	Ekonomi.tambah(p, 50000, 0)
	_cek(e.beli(p, "kaus_jejak") == "" and int(p.rpg.uang) == 40000 and e.gaya(p).baju == "2f8f6b", "beli & pakai kaus")
	_cek(e.beli(p, "kaus_jejak") != "" and int(p.rpg.uang) == 40000, "tidak bisa beli dua kali")
	Ekonomi.ubah_nilai(p, {"energi": 99, "tabungan": -99})
	_cek(int(p.nilai.energi) == 20 and int(p.nilai.tabungan) == 0, "nilai hidup dibatasi 0–20")
	var h1 := Ekonomi.hadiah_proyek(p, {"id": "suhu", "lulus": true, "bintang": 2}, 1)
	var u := int(p.rpg.uang)
	Ekonomi.hadiah_proyek(p, {"id": "suhu", "lulus": true, "bintang": 2}, 1)
	_cek(int(h1.uang) == 4000 and int(p.rpg.uang) == u, "hadiah proyek hanya penuh sekali")
	Ekonomi.hadiah_proyek(p, {"id": "gaya", "lulus": false}, 1)
	_cek(int(p.proyek.gaya.bintang) == 0 and int(p.rpg.uang) == u, "gagal: tidak ada yang hilang")
	_cek(e.periksa_prestasi(p, {}).size() == 0 and e.daftar_prestasi.size() == 20, "prestasi belum diberikan sembarangan")


func _uji_laporan() -> void:
	print("== Laporan belajar")
	var d := SmpData.new()
	d.load_data()
	var l := Learning.new()
	l.setup(d)
	var p := Simpan.bawaan()
	p.profile.name = "Uji"
	p.learning.topics["7/ekologi"] = {"correct": 4, "wrong": 0, "recent": [1, 1, 1, 1], "recent_own": [1, 1, 1, 1], "seen": []}
	p.learning.totals = {"answered": 4, "correct": 4, "wrong": 0, "streak": 4, "best_streak": 4}
	var r: Dictionary = l.report(p)
	var ipa: Dictionary = r.rooms.filter(func(x): return x.id == "ipa")[0]
	_cek(not ipa.enough and not str(r.summary).contains("Paling kuat"), "4 jawaban: belum menyimpulkan apa pun")
	p.learning.topics["7/ekologi"] = {"correct": 9, "wrong": 1, "recent": [1, 1, 1, 1, 1, 1, 1, 1, 1, 1], "recent_own": [1, 1, 1, 1, 1, 1, 1, 1, 1, 1], "seen": []}
	p.learning.topics["7/rasio"] = {"correct": 2, "wrong": 6, "recent": [0, 0, 0, 0, 0, 0, 1, 1], "recent_own": [0, 0, 0, 0, 0, 0, 1, 1], "seen": []}
	p.learning.totals = {"answered": 18, "correct": 11, "wrong": 7, "streak": 0, "best_streak": 9}
	r = l.report(p)
	_cek(str(r.summary).contains("Paling kuat di IPA"), "kekuatan disebut: " + str(r.summary))
	_cek(str(r.next[0].topic) == "rasio" and r.next.size() == 3, "saran pertama: materi yang perlu dilatih")
	var buruk := ["bodoh", "gagal", "payah", "buruk", "lemah", "malas"]
	_cek(not buruk.any(func(k): return str(r).to_lower().contains(k)), "bahasa laporan positif")


func _uji_tanpa_jaringan() -> void:
	print("== Tanpa jaringan")
	var temuan: Array = []
	_pindai("res://games/education_smp", temuan)
	_cek(temuan.is_empty(), "tidak ada HTTPRequest/soket atau rujukan ke game lain %s" % str(temuan))


func _pindai(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			var t := FileAccess.get_file_as_string(dir + "/" + f)
			for k in ["HTTPRequest", "HTTPClient", "WebSocket", "StreamPeerTCP", "PacketPeerUDP", "OS.shell_open", "res://games/education_sd", "res://games/juragan_cargo"]:
				if t.contains(k):
					out.append("%s: %s" % [f, k])
	for s in DirAccess.get_directories_at(dir):
		_pindai(dir + "/" + s, out)


# --- Aplikasi ---------------------------------------------------------------------------------------------------------------------

func _buka_app(nyata: bool) -> void:
	change_scene_to_file(SCENE)
	await _tunggu(4)
	app = current_scene
	if not nyata:
		app.pabrik_dunia = func(): return DuniaTiruan.new()
		app.pabrik_proyek = func(id: String):
			var x := ProyekTiruan.new()
			x.id = id
			return x


func _uji_layar() -> void:
	print("== Layar & tombol kembali")
	await _buka_app(false)
	_cek(app.screen == "judul" and app.game_id == ID, "judul tampil")
	app.ke_profil()
	await _tunggu()
	_cek(app.screen == "profil", "profil tampil")
	app.go_back()
	_cek(app.screen == "judul", "kembali dari profil")
	app.atur_profil("Sari", 7, "putri_kerudung")
	await _tunggu(6)
	_cek(app.screen == "dunia" and app.dunia != null, "profil baru langsung masuk desa")
	for apl in ["beranda", "misi", "lab", "album", "tas", "setelan"]:
		app.buka_ponsel(apl)
		await _tunggu()
		_cek(app.lapis.size() == 1 and app.lapis[0].phase == apl, "ponsel: " + apl)
		app.tutup_semua()
	for apl in ["belajar", "laporan", "peta"]:
		app.buka_ponsel()
		app.buka_aplikasi(apl)
		await _tunggu()
		_cek(app.lapis.size() == 2, "aplikasi " + apl)
		app.go_back()
		app.go_back()
		_cek(app.lapis.is_empty(), "tombol kembali menutup " + apl)
	app.buka_aplikasi("belajar")
	var v: Node = app.lapis[0]
	v.show_class("matematika")
	v.show_lesson("bilangan_bulat")
	v.start_practice()
	for i in 5:
		jawab(v.qview, i != 1)
		if not v.qview._done:
			jawab(v.qview, true)
		v.qview._emit_finish()
		await _tunggu(1)
	_cek(v.phase == "hasil" and int(v.result.first_try) == 4 and int(app.p.learning.totals.answered) == 5, "latihan 5 soal tercatat")
	v.start_exam()
	for i in 10:
		jawab(v.qview, true)
		await _tunggu(2)
	_cek(v.phase == "ujian_hasil" and bool(v.result.passed), "ujian 10 soal lulus (%s)" % str(v.result.get("score")))
	app.tutup_semua()
	app.go_back()
	_cek(app.lapis.size() == 1, "tombol kembali di dunia membuka ponsel")
	app.go_back()
	app.atur("gfx", "hemat")
	_cek(app.mutu() == 0, "setelan grafis tersimpan")
	# mode aman setelah tertutup paksa
	var f := FileAccess.open("user://education_smp_trail.txt", FileAccess.WRITE)
	f.store_line("10:00:00 dunia desa")
	f.close()
	app._periksa_jejak()
	_cek(int(app.p.safe_level) == 1 and app.p.has("crash") and app.mutu() == 0, "tertutup paksa: mode aman menyala")
	_hapus_simpanan()


## Selesaikan apa pun yang sedang tampil. true bila ada yang dikerjakan.
func _tangani_layar() -> bool:
	if app.modal_terbuka():
		app.tekan_modal(app._modal.find_children("*", "Button", true, false).size() - 1)
		return true
	if app.dialog != null and app.dialog.aktif():
		if not app.dialog._pilih.is_empty():
			var i: int = 0 if str(app.dialog._pilih[0][0]).begins_with("Oke") else catatan.pilih % app.dialog._pilih.size()
			catatan.pilih += 1
			app.dialog.pilih(i)
		else:
			app.dialog.lanjut()
			app.dialog.lanjut()
		return true
	if app._jam_tunggu:
		return true
	if app.lapis.is_empty():
		return false
	var c: Control = app.lapis[-1]
	if c is ChallengeView:
		match c.phase:
			"pembuka", "ringkas":
				c.start()
			"soal":
				# sesekali salah dulu, untuk menguji jalur coba lagi
				catatan.soal += 1
				if catatan.soal % 5 == 0:
					jawab(c.qview, false)
				if not c.qview._done:
					jawab(c.qview, true)
				c.qview._emit_finish()
			"hasil":
				if c.is_passed():
					c._close_result()
				else:
					c.start()
	elif c is Duel:
		if c.phase == "pembuka" and not c.soal.is_empty():
			c._tampil()
		elif c.phase == "soal":
			jawab(c.qview, true)
			if c.qview._done:
				c.qview._emit_finish()
		else:
			c.selesai.emit({"menang": true, "skor": 0, "lawan": 0}) if c.soal.is_empty() else c._tutup()
	elif c is Keputusan:
		if c.phase == "cerita":
			c.pilih(catatan.pilih % (c.item.pilihan as Array).size())
		else:
			c._tutup()
	elif c.has_method("uji_selesaikan"):
		if not c.has_meta("diuji"):
			c.set_meta("diuji", true)
			c.set_meta("mulai", Time.get_ticks_msec())
			c.uji_selesaikan()
		elif Time.get_ticks_msec() - int(c.get_meta("mulai")) > 60000:
			_cek(false, "proyek tidak selesai dalam 60 detik: " + str(c.get_script().resource_path))
			c.selesai.emit({"id": "x", "lulus": true, "bintang": 1, "coba": 1})
	else:
		app.tutup_atas()
	return true


## Dekati sasaran di dunia lalu tekan AKSI seperti pemain (dunia asli) atau pancarkan sinyal (tiruan).
func _sentuh(jenis: String, id: String, tempat: String, nyata: bool) -> void:
	var w = app.dunia
	if not nyata:
		w.interaksi.emit(jenis, id)
		return
	var pos: Vector3
	if jenis == "npc":
		if not w._tokoh.has(id):
			catatan.gagal_aksi.append("tokoh %s tidak ada di dunia" % id)
			w.interaksi.emit(jenis, id)
			return
		pos = w._tokoh[id].node.global_position
	else:
		if not w._barang.has(id):
			catatan.gagal_aksi.append("barang %s tidak ada di dunia" % id)
			w.interaksi.emit(jenis, id)
			return
		pos = w._barang[id].pos
	if w.posisi_pemain().distance_to(pos) > 25.0:
		w.pindah(tempat)
	for k in 8:
		var a := k * PI / 4.0
		var t: Vector3 = w._titik_bebas(pos + Vector3(cos(a), 0, sin(a)) * 1.5)
		if t.distance_to(pos) > 2.4 or absf(t.y - pos.y) > 1.5:
			continue
		var h := pos - t
		w.pemain.taruh(t, atan2(-h.x, -h.z))
		for i in 14:
			await physics_frame
			await process_frame
		if app.sibuk():
			return     # tempat_masuk memicu sesuatu lebih dulu
		if w._fokus[1] == id:
			w.aksi()
			catatan.aksi += 1
			return
	catatan.gagal_aksi.append("%s %s tidak bisa disentuh" % [jenis, id])
	w.interaksi.emit(jenis, id)


func _kerjakan(id: String, nyata: bool) -> void:
	var c: Cerita = app.cerita
	var p: Dictionary = app.p
	var l: Dictionary = c.langkah(p, id)
	match str(l.get("j", "")):
		"bicara":
			await _sentuh("npc", str(l.ke), str(l.di), nyata)
		"pergi":
			app.dunia.pindah(str(l.di))
			if nyata:
				for i in 20:
					await process_frame
		"ambil":
			for b in c.barang(p, str(p.cerita.peta)):
				if str(b.uid).begins_with("m|%s|" % id):
					await _sentuh("barang", str(b.uid), str(b.tempat), nyata)
					return
		"foto":
			await _sentuh("foto", "f|" + str(l.kartu), str(l.di), nyata)
		_:
			app.lanjutkan_misi(id)


func _main_semua(nyata: bool) -> void:
	print("== Main tiga bab dari awal sampai tamat (%s)" % ("dunia & proyek asli" if nyata else "dunia tiruan"))
	_hapus_simpanan()
	catatan = {"pilih": 0, "soal": 0, "aksi": 0, "gagal_aksi": []}
	var t0 := Time.get_ticks_msec()
	await _buka_app(nyata)
	app.atur_profil("Uji", 7, "putra")
	var c: Cerita
	for peta in Cerita.PETA:
		if peta != "desa":
			app.ke_dunia(peta)
		for i in 2000:
			await process_frame
			if app.screen == "dunia":
				break
		_cek(app.screen == "dunia" and str(app.p.cerita.peta) == peta, "masuk " + peta)
		if app.screen != "dunia":
			return
		if nyata:
			for i in 20:
				await physics_frame
		var macet := 0
		var tanda := ""
		var muat_ulang := false
		while app.screen == "dunia" and macet < 4000:
			c = app.cerita
			if _tangani_layar():
				await process_frame
				macet += 1
				continue
			var p: Dictionary = app.p
			var kini := JSON.stringify(p.cerita.misi)
			if kini != tanda:
				tanda = kini
				macet = 0
			# simpan–muat di tengah bab
			if not muat_ulang and c.daftar(p, peta, "utama", "selesai").size() == 4:
				muat_ulang = true
				var pos: Vector3 = app.dunia.posisi_pemain()
				app.save()
				var uang := int(p.rpg.uang)
				await _buka_app(nyata)
				_cek(JSON.stringify(app.p.cerita.misi) == JSON.stringify(JSON.parse_string(kini)) and int(app.p.rpg.uang) == uang and str(app.p.profile.name) == "Uji", "%s: simpan & muat di tengah bab" % peta)
				app.ke_dunia(peta)
				for i in 2000:
					await process_frame
					if app.screen == "dunia":
						break
				if nyata:
					for i in 20:
						await physics_frame
					_cek(app.dunia.posisi_pemain().distance_to(pos) < 4.0, "%s: posisi dipulihkan (selisih %.1f m)" % [peta, app.dunia.posisi_pemain().distance_to(pos)])
				continue
			var samping: Array = c.daftar(p, peta, "sampingan", "tersedia")
			var aktif: Array = c.daftar(p, peta, "sampingan", "aktif")
			if not aktif.is_empty():
				await _kerjakan(str(aktif[0].id), nyata)
			elif not samping.is_empty():
				await _sentuh("npc", str(samping[0].beri), str(samping[0].beri_di), nyata)
			else:
				var u: Array = c.daftar(p, peta, "utama", "aktif")
				if u.is_empty():
					break
				await _kerjakan(str(u[0].id), nyata)
			macet += 1
			await process_frame
		_cek(app.screen == "tamat" and app.cerita.bab_tamat(app.p, peta), "%s tamat (%d misi)" % [peta, app.cerita.daftar(app.p, peta, "", "selesai").size()])
		if app.screen != "tamat":
			print("    macet: ", app.p.cerita.misi, " lapis ", app.lapis, " dialog ", app.dialog != null and app.dialog.aktif())
			return
	var p: Dictionary = app.p
	_cek(app.cerita.semua_tamat(p) and str(p.cerita.tamat) != "", "tamat keseluruhan")
	_cek(p.proyek.size() == 20 and int(p.jejak) == 10 and p.keputusan.size() >= 6, "20 proyek, 10 jejak, %d keputusan" % p.keputusan.size())
	app.ke_dunia("desa")
	for i in 2000:
		await process_frame
		if app.screen == "dunia":
			break
	_cek(app.screen == "dunia" and app.cerita.lacak(p, "desa") == "", "mode bebas setelah tamat")
	if nyata:
		_cek((catatan.gagal_aksi as Array).is_empty(), "%d sasaran disentuh lewat tombol AKSI %s" % [catatan.aksi, str(catatan.gagal_aksi.slice(0, 8))])
	else:
		_cek(app.dunia.salah.is_empty(), "dunia tidak pernah diminta tempat/tokoh yang tidak ada %s" % str(app.dunia.salah.slice(0, 5)))
	print("    level %d, %s, %d prestasi, %d soal dijawab, %.0f detik" % [Ekonomi.level(int(p.rpg.xp)), UI.rupiah(int(p.rpg.uang)), p.prestasi.size(), int(p.learning.totals.answered), (Time.get_ticks_msec() - t0) / 1000.0])
	app.ke_judul()
	await _tunggu(4)
