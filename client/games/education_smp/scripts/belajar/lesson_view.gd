extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Pos Belajar:
##   mapel   — tujuh mata pelajaran + kemajuan
##   kelas   — daftar materi satu mapel (bintang + status), ujian
##   materi  — ringkasan (intro, poin, contoh, manfaat nyata, salah paham umum) lalu latihan
##   latihan — 5 soal adaptif (petunjuk, coba lagi, pembahasan)
##   ujian   — 10 soal campuran tanpa petunjuk
## Semua aturan & catatan lewat Learning Engine; layar ini hanya tampilan.

const SmpQuestion := preload("res://games/education_smp/scripts/belajar/smp_question.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")

signal closed
signal changed  # progres berubah: simpan
signal session_done(result: Dictionary)
signal exam_done(result: Dictionary)
signal minta_duel(mapel: String)

var learning  # LearningEngine
var p: Dictionary
var rng: RandomNumberGenerator
var type_names: Dictionary = {}
var room: Dictionary = {}
var grade := 7
var topic_id := ""
var session: Dictionary = {}
var result: Dictionary = {}
var qview: Node


func setup(engine, progress: Dictionary, random: RandomNumberGenerator, sound: Node, names: Dictionary, learn_grade := 0) -> void:
	learning = engine
	p = progress
	rng = random
	audio = sound
	type_names = names
	grade = learn_grade if learn_grade > 0 else int(p.profile.grade)
	bangun_dasar()
	show_mapel()


func _warna() -> Color:
	return Color.from_string(str(room.get("color", "")), UI.PRIMARY)


func _clear(id: String) -> void:
	qview = null
	super(id)


func show_mapel() -> void:
	_clear("mapel")
	_head("Pos Belajar", func() -> void: closed.emit())
	for g in [7, 8, 9]:
		var b := UI.button("Kelas %d" % g, func() -> void:
			grade = g
			show_mapel(), UI.KUNYIT if g == grade else UI.KARTU2, 20, 56)
		b.name = "Kelas%d" % g
		_kepala.add_child(b)
	var ring: Dictionary = learning.room_summary(p, grade)
	var g := UI.grid(3 if get_viewport_rect().size.x < 1450 else 4, 14)
	UI.expand(g)
	_box.add_child(g)
	for r in Learning.ROOMS:
		var s: Dictionary = ring.get(str(r.id), {"stars": 0, "max": 0, "mastered": 0, "topics": 0})
		var w := Color.from_string(str(r.color), UI.PRIMARY)
		var b := UI.button("", show_class.bind(str(r.id)), UI.KARTU, 20, 178)
		b.name = "Mapel_" + str(r.id)
		UI.expand(b)
		var m := MarginContainer.new()
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for sisi in ["left", "right", "top", "bottom"]:
			m.add_theme_constant_override("margin_" + sisi, 18)
		b.add_child(m)
		UI.penuh(m)
		var v := UI.vbox(8)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(v)
		var h := UI.hbox(14)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(Ikon.new(str(r.id), UI.GELAP, 62, w))
		var nm := UI.label(str(r.subject), 25, UI.INK)
		UI.expand(nm)
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(nm)
		v.add_child(h)
		var ket := "%d materi, %d dikuasai" % [int(s.topics), int(s.mastered)] if int(s.topics) > 0 else "Materi menyusul"
		v.add_child(UI.label(ket, 20, UI.SOFT, false))
		v.add_child(UI.progress(int(s.stars), int(s.max), w))
		g.add_child(b)


func show_class(id := "") -> void:
	if id != "":
		room = Learning.room(id)
	_clear("kelas")
	_head(str(room.subject), show_mapel, "Kelas %d" % grade, _warna())
	var ts: Array = learning.topics(str(room.id), grade, p)
	if ts.is_empty():
		_box.add_child(UI.label("Materi kelas %d untuk mapel ini belum tersedia." % grade, 24, UI.SOFT))
		return
	var g := UI.grid(2, 12)
	UI.expand(g)
	_box.add_child(g)
	for t in ts:
		var row := UI.panel(UI.KARTU, 14)
		UI.expand(row)
		var h := UI.hbox(12)
		var v := UI.vbox(4)
		UI.expand(v)
		v.add_child(UI.label(str(t.name), 23, UI.INK))
		var bw := UI.hbox(10)
		bw.add_child(_bintang(int(t.stars), 22))
		var st_col := UI.GOOD if str(t.status) == "kuasai" else (UI.SOFT_BAD if str(t.status) == "perlu_latihan" else UI.SOFT)
		bw.add_child(UI.label(str(Learning.STATUS_TEXT.get(str(t.status), "")), 20, st_col, false))
		v.add_child(bw)
		h.add_child(v)
		var b := UI.button("Buka", show_lesson.bind(str(t.id)), _warna(), 22, 60)
		b.name = "Topic_" + str(t.id)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		row.add_child(h)
		g.add_child(row)
	var ex: Dictionary = Learning.exam_rec(p, grade, str(room.id))
	var etxt := "%d soal campuran tanpa petunjuk. Lulus mulai nilai %d." % [Learning.EXAM_N, Learning.EXAM_PASS]
	if not ex.is_empty():
		etxt = ("Sudah lulus, " if bool(ex.passed) else "Belum lulus, ") + "nilai terbaik %d dari %d kali mencoba." % [int(ex.best), int(ex.attempts)]
	var er := UI.panel(UI.KARTU, 14)
	var eh := UI.hbox(12)
	var ev := UI.vbox(2)
	UI.expand(ev)
	ev.add_child(UI.label("Uji diri: %s" % str(room.subject), 24, UI.KUNYIT, false))
	ev.add_child(UI.label(etxt, 20, UI.SOFT))
	eh.add_child(ev)
	var db := UI.button("Duel Ilmu", func() -> void: minta_duel.emit(str(room.id)), UI.KARTU2, 22, 60)
	db.name = "Duel"
	eh.add_child(db)
	var eb := UI.button("Mulai ujian", start_exam, UI.KUNYIT, 22, 60)
	eb.name = "Exam"
	eh.add_child(eb)
	er.add_child(eh)
	_box.add_child(er)


func show_lesson(id: String) -> void:
	topic_id = id
	if room.is_empty():
		room = Learning.room(str(learning.data.topics.get(id, {}).get("region", "")))
	_clear("materi")
	var les: Dictionary = learning.lesson(id, grade)
	_head(str(les.get("title", learning.data.topics.get(id, {}).get("name", id))), show_class.bind(""), str(room.subject), _warna())
	var read: Array = [str(les.get("intro", ""))]
	for t in les.get("points", []):
		read.append(str(t))
	if str(les.get("example", "")) != "":
		read.append("Contoh. " + str(les.example))
	var dua := UI.hbox(24)
	_box.add_child(dua)
	var kiri := UI.vbox(12)
	UI.expand(kiri)
	kiri.size_flags_stretch_ratio = 1.35
	dua.add_child(kiri)
	var kanan := UI.vbox(12)
	UI.expand(kanan)
	dua.add_child(kanan)
	if str(les.get("intro", "")) != "":
		kiri.add_child(UI.label(str(les.intro), 24, UI.INK))
	for t in les.get("points", []):
		var h := UI.hbox(12)
		var tk := Ikon.new("centang", _warna(), 22)
		tk.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(tk)
		var l := UI.label(str(t), 23, UI.INK)
		UI.expand(l)
		h.add_child(l)
		kiri.add_child(h)
	for k in [["example", "Contoh", UI.LANGIT], ["real_life", "Dipakai di mana?", UI.DAUN], ["misconception", "Sering keliru", UI.SOFT_BAD]]:
		if str(les.get(k[0], "")) == "":
			continue
		var pn := UI.panel(UI.KARTU, 14)
		var v := UI.vbox(4)
		v.add_child(UI.label(k[1], 21, k[2], false))
		v.add_child(UI.label(str(les[k[0]]), 21, UI.INK))
		pn.add_child(v)
		kanan.add_child(pn)
	if Voice.listen_ok():
		kanan.add_child(UI.listen_button(func() -> void: Voice.say("\n".join(read))))
	var go := UI.button("Latihan %d soal" % Learning.SESSION, start_practice, UI.KUNYIT, 26, 72)
	go.name = "StartPractice"
	_box.add_child(go)
	Voice.say_auto("\n".join(read))


# --- Latihan ----------------------------------------------------------------------------------------------------

func start_practice() -> void:
	session = learning.start(p, topic_id, grade, rng)
	if (session.questions as Array).is_empty():
		show_class()
		return
	_show_question()


func _show_question() -> void:
	_clear("latihan")
	var qs: Array = session.questions
	var i := int(session.i)
	_head("Latihan", _confirm_stop, "Soal %d dari %d" % [i + 1, qs.size()], _warna())
	_box.add_child(UI.progress(i, qs.size(), _warna(), 8))
	var note := Learning.adapt_note(session)
	if note != "" and i == 0:
		_box.add_child(UI.label(note, 20, UI.SOFT))
	qview = SmpQuestion.new()
	qview.name = "Question"
	UI.expand(qview)
	_box.add_child(qview)
	qview.setup(qs[i], "latihan", rng, type_names, audio)
	qview.finished.connect(_on_answer)


func current_question_view() -> Node:
	return qview


func _on_answer(res: Dictionary) -> void:
	Learning.answer(p, session, res.question, bool(res.correct), bool(res.first_try), str(res.get("first_wrong", "")))
	changed.emit()
	if int(session.i) >= (session.questions as Array).size():
		_finish()
	else:
		_show_question()


func _confirm_stop() -> void:
	_clear("berhenti")
	_tengah()
	_head("Berhenti dulu?", _show_question)
	_box.add_child(UI.label("Jawaban yang sudah kamu kerjakan tetap tercatat.", 24, UI.SOFT))
	_baris_tombol([["Lanjutkan latihan", _show_question, UI.KUNYIT, "StopNo"], ["Kembali ke daftar materi", show_class.bind(""), UI.KARTU2, "StopYes"]])


func _finish() -> void:
	result = Learning.finish(p, session, str(room.subject))
	changed.emit()
	session_done.emit(result)
	_sfx("bintang")
	_clear("hasil")
	_tengah()
	_head("Latihan selesai", show_class.bind(""), "", _warna())
	var bt := _bintang(int(result.stars), 64)
	bt.name = "Stars"
	_box.add_child(bt)
	_box.add_child(UI.label(str(result.message), 27, UI.INK))
	_box.add_child(UI.label("%d dari %d benar sejak percobaan pertama. Kamu dapat %d XP dan %s." % [int(result.first_try), int(result.total),
		int(result.xp), UI.rupiah(int(result.coins) * Learning.UANG_PER_KOIN)], 22, UI.SOFT))
	_box.add_child(UI.label(str(Learning.STATUS_TEXT.get(str(result.status), "")), 22, UI.GOOD if str(result.status) == "kuasai" else UI.SOFT))
	_baris_tombol([["Latihan lagi", start_practice, UI.KUNYIT, "Again"], ["Baca materinya", show_lesson.bind(topic_id), UI.KARTU2, "Reread"],
		["Daftar materi", show_class.bind(""), UI.KARTU2, "ToClass"]])


# --- Ujian ---------------------------------------------------------------------------------------------------------

func start_exam() -> void:
	session = learning.exam_start(p, str(room.id), grade, rng)
	if (session.questions as Array).is_empty():
		show_class()
		return
	_show_exam_q()


func _show_exam_q() -> void:
	_clear("ujian")
	var qs: Array = session.questions
	var i := int(session.i)
	_head("Ujian %s" % str(room.subject), _confirm_stop_exam, "Soal %d dari %d" % [i + 1, qs.size()], _warna())
	_box.add_child(UI.progress(i, qs.size(), UI.KUNYIT, 8))
	qview = SmpQuestion.new()
	qview.name = "Question"
	UI.expand(qview)
	_box.add_child(qview)
	qview.setup(qs[i], "kuis", rng, type_names, audio)
	qview.finished.connect(_on_exam_answer)


func _on_exam_answer(res: Dictionary) -> void:
	Learning.exam_answer(p, session, res.question, bool(res.correct))
	changed.emit()
	if int(session.i) >= (session.questions as Array).size():
		_finish_exam.call_deferred()
	else:
		_show_exam_q.call_deferred()


func _confirm_stop_exam() -> void:
	_clear("berhenti_ujian")
	_tengah()
	_head("Hentikan ujian?", _show_exam_q)
	_box.add_child(UI.label("Ujian yang dihentikan tidak dinilai. Jawabanmu tetap tercatat sebagai latihan.", 24, UI.SOFT))
	_baris_tombol([["Lanjutkan ujian", _show_exam_q, UI.KUNYIT, "StopNo"], ["Hentikan", show_class.bind(""), UI.KARTU2, "StopYes"]])


func _finish_exam() -> void:
	result = learning.exam_finish(p, session)
	changed.emit()
	exam_done.emit(result)
	_sfx("bintang" if bool(result.passed) else "klik")
	_clear("ujian_hasil")
	_tengah()
	_head("Hasil ujian", show_class.bind(""), str(room.subject))
	var h := UI.hbox(28)
	var sc := UI.label(str(int(result.score)), 96, UI.GOOD if bool(result.passed) else UI.KUNYIT, false)
	sc.name = "Score"
	h.add_child(sc)
	var v := UI.vbox(8)
	UI.expand(v)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(UI.label(str(result.message), 26, UI.INK))
	v.add_child(UI.label("Benar %d dari %d. Kamu dapat %d XP dan %s." % [int(result.correct), int(result.total), int(result.xp),
		UI.rupiah(int(result.coins) * Learning.UANG_PER_KOIN)], 22, UI.SOFT))
	h.add_child(v)
	_box.add_child(h)
	if not (result.practice as Array).is_empty():
		_box.add_child(UI.label("Layak dilatih lagi: " + ", ".join(PackedStringArray(result.practice)), 22, UI.LANGIT))
	_baris_tombol([["Ulangi ujian", start_exam, UI.KUNYIT, "ExamAgain"], ["Daftar materi", show_class.bind(""), UI.KARTU2, "ToClass"]])


func back() -> bool:
	match phase:
		"latihan":
			_confirm_stop()
		"berhenti":
			_show_question()
		"ujian":
			_confirm_stop_exam()
		"berhenti_ujian":
			_show_exam_q()
		"materi", "hasil", "ujian_hasil":
			show_class()
		"kelas":
			show_mapel()
		_:
			return false
	return true
