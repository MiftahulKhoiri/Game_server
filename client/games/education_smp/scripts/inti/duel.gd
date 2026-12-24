extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Duel Ilmu: lima soal melawan teman. Tidak ada hukuman; jawaban tetap tercatat sebagai latihan.
## Kamu di kiri, lawan di kanan, soal di tengah. Tidak ada batas waktu: lawan menunggu sampai kamu menjawab.

const SmpQuestion := preload("res://games/education_smp/scripts/belajar/smp_question.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")
const Petarung := preload("res://games/education_smp/scripts/inti/petarung.gd")
const N := 5
const TIPE := ["mc", "tf", "fill", "angka"]
const PEMBUKA := {"bima": "Santai saja. Aku tidak buru-buru.", "raka": "Aku sudah pemanasan jempol!", "naya": "Baca soalnya baik-baik, ya."}
const SIAP := {"bima": ["Aku sudah punya jawabannya.", "Ambil waktumu.", "Hm. Menarik."], "raka": ["Aku yakin! Sekitar enam puluh persen.", "Selesai! Eh, sebentar. Selesai!"],
	"naya": ["Sudah. Kamu?", "Aku menunggu, tidak apa-apa."]}
const KAGUM := {"bima": ["Oke, itu keren.", "Beruntun? Serius?", "Kamu latihan diam-diam, ya?"], "raka": ["WOI JANGAN CEPAT-CEPAT!", "Kamu robot, ya?"], "naya": ["Hebat. Kucatat.", "Aku mulai khawatir."]}
const CELETUK := {"bima": {"benar": ["Gampang.", "Sudah kuduga.", "Itu pemanasan."], "salah": ["Itu... jebakan.", "Aku cuma mengetesmu.", "Baiklah, kecolongan."]},
	"raka": {"benar": ["HAH! Benar! Aku kaget!", "Tebakan ilmiah!"], "salah": ["Hampir! Beda dikit!", "Soalnya melihat ke arahku."]},
	"naya": {"benar": ["Sesuai catatanku.", "Pas."], "salah": ["Oh. Kubaca lagi nanti.", "Menarik, aku keliru."]}}

signal selesai(hasil: Dictionary)   # {menang, skor, lawan}
signal closed
signal changed

var learning
var p: Dictionary
var rng: RandomNumberGenerator
var mapel := "campur"
var lawan := "bima"
var nama_lawan := "Bima"
var grade := 7
var soal: Array = []
var i := 0
var skor := 0
var skor_lawan := 0
var qview: Node
var aku: Petarung
var dia: Petarung
var _t := 0.0
var _batas := 5.0
var _lawan_benar := false
var _lawan_jawab := false   # hasil lawan untuk soal ini sudah dibuka


func setup(engine, progress: Dictionary, random: RandomNumberGenerator, sound: Node, id_mapel: String, id_lawan: String, nama: String, kelas: int) -> void:
	learning = engine
	p = progress
	rng = random
	audio = sound
	mapel = id_mapel
	lawan = id_lawan
	nama_lawan = nama
	grade = kelas
	bangun_dasar()
	_siapkan_soal()
	var arena := UI.hbox(26)
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_kolom.add_child(arena)
	aku = Petarung.new()
	arena.add_child(aku)
	aku.siapkan(str(p.profile.name), str(p.profile.hero), UI.LANGIT, maxi(1, soal.size()), false)
	_gulir.reparent(arena)
	dia = Petarung.new()
	arena.add_child(dia)
	dia.siapkan(nama_lawan, {"bima": "bima", "raka": "raka", "naya": "naya"}.get(lawan, "pemuda"), UI.BATA, maxi(1, soal.size()), true)
	_pembuka()


func _siapkan_soal() -> void:
	var pool: Array = []
	var ruang: Array = Learning.ROOMS.map(func(r): return str(r.id)) if mapel == "campur" else [mapel]
	for r in ruang:
		for q in learning.data.pick_mixed(r, grade, 20, p.learning.topics, rng):
			if str(q.type) in TIPE and str(q.get("stimulus", "")) == "" and str(q.q).length() < 190:
				pool.append(q)
	UI.shuffle(pool, rng)
	soal = pool.slice(0, N)


func _pembuka() -> void:
	_clear("pembuka")
	_tengah()
	_head("Duel Ilmu", func() -> void: closed.emit())
	if soal.is_empty():
		_box.add_child(UI.label("Soalnya belum tersedia. Anggap saja seri.", 24, UI.SOFT))
		_baris_tombol([["Lanjut", func() -> void: selesai.emit({"menang": true, "skor": 0, "lawan": 0}), UI.KUNYIT, "Start"]])
		return
	dia.bilang(str(PEMBUKA.get(lawan, "Ayo!")))
	var vs := UI.label("VS", 92, UI.KUNYIT, false)
	vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(vs)
	var nm := "Campuran semua mapel" if mapel == "campur" else str(Learning.room(mapel).get("subject", mapel))
	_box.add_child(UI.label("%s, %d soal. Tidak ada batas waktu. Kalah pun ceritanya tetap jalan." % [nm, soal.size()], 26, UI.INK))
	_baris_tombol([["Mulai duel", _tampil, UI.KUNYIT, "Start"]])


func _tampil() -> void:
	_clear("soal")
	_head("Duel Ilmu", func() -> void: closed.emit(), "Soal %d dari %d" % [i + 1, soal.size()])
	_t = 0.0
	_batas = rng.randf_range(3.0, 7.0)
	_lawan_jawab = false
	_lawan_benar = rng.randf() < {"bima": 0.62, "naya": 0.6, "raka": 0.42}.get(lawan, 0.5)
	aku.tenang()
	dia.tenang()
	aku.bilang("")
	dia.bilang("...")
	qview = SmpQuestion.new()
	qview.besar = true
	qview.name = "Question"
	UI.expand(qview)
	_box.add_child(qview)
	qview.setup(soal[i], "petualangan", rng, {}, audio)
	qview.feedback.connect(_aku_jawab)
	qview.finished.connect(_jawab)


var _sudah := -1


## Jawaban pemain dibuka dulu, sesaat kemudian jawaban lawan, supaya tiap poin terasa.
func _aku_jawab(ok: bool) -> void:
	if _sudah == i:
		return
	_sudah = i
	aku.hasil(i, ok)
	if ok and aku.kombo >= 2:
		aku.bilang(["Dua beruntun!", "Tiga beruntun!", "Empat beruntun!", "Sapu bersih!"][mini(aku.kombo, 5) - 2])
	if is_inside_tree():
		await get_tree().create_timer(0.55).timeout
	if is_instance_valid(self) and phase == "soal":
		_lawan_selesai()


func _lawan_selesai() -> void:
	if _lawan_jawab:
		return
	_lawan_jawab = true
	dia.hasil(i, _lawan_benar)
	if _lawan_benar:
		skor_lawan += 1
	var c: Array = CELETUK.get(lawan, CELETUK.bima)["benar" if _lawan_benar else "salah"]
	if not _lawan_benar and aku.kombo >= 2:
		c = KAGUM.get(lawan, KAGUM.bima)
	dia.bilang(str(c[rng.randi_range(0, c.size() - 1)]))


func _process(dt: float) -> void:
	if phase == "soal" and not _lawan_jawab and _t < _batas:
		_t += dt
		if _t >= _batas and _sudah != i:
			var c: Array = SIAP.get(lawan, SIAP.bima)
			dia.bilang(str(c[rng.randi_range(0, c.size() - 1)]))


func _jawab(res: Dictionary) -> void:
	_lawan_selesai()
	var sesi := {"topic": str(res.question.topic), "grade": int(res.question.grade), "i": 0, "correct": 0, "first_try": 0, "xp": 0, "coins": 0, "answers": []}
	Learning.answer(p, sesi, res.question, bool(res.correct), bool(res.correct), str(res.get("first_wrong", "")))
	if bool(res.correct):
		skor += 1
	i += 1
	changed.emit()
	if i >= soal.size():
		_hasil()
	else:
		_tampil()


func _hasil() -> void:
	_clear("hasil")
	_tengah()
	var menang := skor >= skor_lawan
	_head("Duel selesai", _tutup)
	_sfx("bintang" if menang else "klik")
	(aku if menang else dia).rayakan()
	aku.bilang("")
	dia.bilang({"bima": "Lain kali aku yang menang." if menang else "Kamu makin dekat. Aku serius."}.get(lawan, "Seru! Lagi, yuk!" if menang else "Tanding ulang kapan-kapan!"))
	var sk := UI.label("%d : %d" % [skor, skor_lawan], 96, UI.KUNYIT, false)
	sk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(sk)
	UI.pop(sk)
	var t := "%s unggul kali ini. Pembahasan tadi sudah jadi bekalmu untuk ronde berikutnya." % nama_lawan
	if skor == skor_lawan:
		t = "Seri! %s menuntut tanding ulang." % nama_lawan
	elif menang:
		t = "Kamu menang. %s pura-pura membetulkan tali sepatu." % nama_lawan
	_box.add_child(UI.label(t, 28, UI.INK))
	_baris_tombol([["Lanjut", _tutup, UI.KUNYIT, "Continue"]])


func _tutup() -> void:
	selesai.emit({"menang": skor >= skor_lawan, "skor": skor, "lawan": skor_lawan})


func back() -> bool:
	if phase == "hasil":
		_tutup()
		return true
	return false
