extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Tantangan belajar di dalam misi: masalah warga -> beberapa soal adaptif sesuai kelas -> lulus bila cukup banyak
## yang akhirnya benar. Gagal tidak dihukum: coba lagi dengan soal lain atau baca ringkasan materinya dulu.

const SmpQuestion := preload("res://games/education_smp/scripts/belajar/smp_question.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")

signal passed(id: String)
signal closed
signal changed

var learning
var p: Dictionary
var rng: RandomNumberGenerator
var type_names: Dictionary
var id := ""
var def: Dictionary   # {judul, cerita, n, lulus}
var topic := ""
var grade := 7
var session: Dictionary = {}
var qview: Node


func setup(engine, progress: Dictionary, random: RandomNumberGenerator, sound: Node, names: Dictionary, challenge_id: String,
		challenge: Dictionary, topic_id: String, learn_grade := 0) -> void:
	grade = learn_grade if learn_grade > 0 else int(progress.profile.grade)
	learning = engine
	p = progress
	rng = random
	audio = sound
	type_names = names
	id = challenge_id
	def = challenge
	topic = topic_id
	bangun_dasar()
	show_intro()


func lebar_maks() -> float:
	return 1240.0


func _clear(ph: String) -> void:
	qview = null
	super(ph)


func _keluar() -> void:
	closed.emit()


func show_intro() -> void:
	_clear("pembuka")
	_tengah()
	_head(str(def.get("judul", "Tantangan")), _keluar)
	var cerita := str(def.get("cerita", ""))
	_box.add_child(UI.label(cerita, 26, UI.INK))
	var ket := UI.hbox(12)
	ket.add_child(Ikon.new(str(learning.data.topics.get(topic, {}).get("region", "belajar")), UI.GELAP, 48, UI.KUNYIT))
	var kl := UI.label("%s. %d soal, cukup %d yang tepat. Petunjuk boleh dipakai." % [str(learning.data.topics.get(topic, {}).get("name", topic)),
		int(def.get("n", 3)), int(def.get("lulus", 2))], 22, UI.SOFT)
	UI.expand(kl)
	kl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ket.add_child(kl)
	_box.add_child(ket)
	Voice.say_auto(cerita)
	_baris_tombol([["Kerjakan", start, UI.KUNYIT, "Start"], ["Baca ringkasan dulu", show_ringkas, UI.KARTU2, "Ringkas"]])


func show_ringkas() -> void:
	_clear("ringkas")
	var les: Dictionary = learning.lesson(topic, grade)
	_head(str(les.get("title", "Ringkasan")), show_intro)
	if str(les.get("intro", "")) != "":
		_box.add_child(UI.label(str(les.intro), 24, UI.INK))
	for t in les.get("points", []):
		var h := UI.hbox(12)
		var tk := Ikon.new("centang", UI.DAUN, 22)
		tk.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(tk)
		var l := UI.label(str(t), 23, UI.INK)
		UI.expand(l)
		h.add_child(l)
		_box.add_child(h)
	if str(les.get("example", "")) != "":
		var pn := UI.panel()
		pn.add_child(UI.label("Contoh: " + str(les.example), 22, UI.LANGIT))
		_box.add_child(pn)
	_baris_tombol([["Kerjakan", start, UI.KUNYIT, "Start"]])


func start() -> void:
	session = learning.start(p, topic, grade, rng, int(def.get("n", 3)))
	if (session.questions as Array).is_empty():
		passed.emit(id)  # tidak ada soal: jangan pernah membuat misi buntu
		return
	_show_q()


func _show_q() -> void:
	_clear("soal")
	var qs: Array = session.questions
	_head(str(def.get("judul", "")), _keluar, "Soal %d dari %d" % [int(session.i) + 1, qs.size()])
	_box.add_child(UI.progress(int(session.i), qs.size(), UI.KUNYIT, 8))
	qview = SmpQuestion.new()
	qview.name = "Question"
	UI.expand(qview)
	_box.add_child(qview)
	qview.setup(qs[int(session.i)], "latihan", rng, type_names, audio)
	qview.finished.connect(_on_answer)


func current_question_view() -> Node:
	return qview


func _on_answer(res: Dictionary) -> void:
	Learning.answer(p, session, res.question, bool(res.correct), bool(res.first_try), str(res.get("first_wrong", "")))
	changed.emit()
	if int(session.i) >= (session.questions as Array).size():
		_result()
	else:
		_show_q()


func is_passed() -> bool:
	return int(session.get("correct", 0)) >= mini(int(def.get("lulus", 2)), (session.get("questions", []) as Array).size())


func _result() -> void:
	var ok := is_passed()
	_clear("hasil")
	_tengah()
	_head("Beres!" if ok else "Hampir", _close_result)
	_sfx("bintang" if ok else "klik")
	_box.add_child(UI.label("%d dari %d tepat." % [int(session.correct), (session.questions as Array).size()], 28, UI.GOOD if ok else UI.KUNYIT))
	if ok:
		_box.add_child(UI.label(str(def.get("beres", "Hitunganmu dipakai, dan masalahnya selesai.")), 24, UI.INK))
		_baris_tombol([["Lanjut cerita", _close_result, UI.KUNYIT, "Continue"]])
	else:
		_box.add_child(UI.label("Belum cukup, tapi tidak ada yang hilang. Baca ringkasannya sebentar, atau langsung coba soal lain.", 24, UI.INK))
		_baris_tombol([["Coba lagi", start, UI.KUNYIT, "Retry"], ["Baca ringkasan", show_ringkas, UI.KARTU2, "Ringkas"]])


func _close_result() -> void:
	if phase == "hasil" and is_passed():
		passed.emit(id)
	else:
		closed.emit()


func back() -> bool:
	match phase:
		"hasil":
			_close_result()
			return true
		"ringkas":
			show_intro()
			return true
	return false
