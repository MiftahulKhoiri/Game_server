extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Laporan belajar untuk pemain dan orang tua: ringkasan, waktu main, saran berikutnya, tiap mapel & topik, proyek.
## Kesimpulan per mapel/topik hanya dibuat bila jawabannya ≥ 5. Bahasa menghargai proses; kecepatan tidak dinilai.

signal closed
signal belajar(mapel: String, topik: String)

var rep: Dictionary
var _buka := ""      # mapel yang rinciannya terbuka


## rep = LearningEngine.report(p) + {waktu_total, waktu_hari: [[tanggal, detik]], proyek: [[judul, bintang]], proyek_total}
func setup(report: Dictionary) -> void:
	rep = report
	bangun_dasar()
	_tampil()


static func lama(detik: int) -> String:
	if detik < 60:
		return "kurang dari 1 menit"
	var m := detik / 60
	return "%d menit" % m if m < 60 else "%d jam %d menit" % [m / 60, m % 60]


func _pct(x: float) -> int:
	return int(round(x * 100.0))


func _judul(t: String) -> void:
	_box.add_child(UI.label(t, 27, UI.KUNYIT, false))


func _ubin(angka: String, ket: String) -> Control:
	var pn := UI.panel(UI.KARTU, 14)
	UI.expand(pn)
	var v := UI.vbox(0)
	v.add_child(UI.label(angka, 32, UI.INK, false))
	v.add_child(UI.label(ket, 20, UI.SOFT))
	pn.add_child(v)
	return pn


func _tampil() -> void:
	_clear("laporan")
	_head("Laporan belajar", func() -> void: closed.emit(), "%s, kelas %d" % [str(rep.name), int(rep.grade)])
	var sp := UI.panel(UI.KARTU, 14)
	var sl := UI.label(str(rep.summary), 24, UI.INK)
	sl.name = "Summary"
	sp.add_child(sl)
	_box.add_child(sp)
	var u := UI.hbox(14)
	u.add_child(_ubin(lama(int(rep.get("waktu_total", 0))), "total waktu main"))
	u.add_child(_ubin(str(int(rep.answered)), "soal dijawab"))
	u.add_child(_ubin(str(int(rep.correct)), "tepat sejak percobaan pertama"))
	u.add_child(_ubin("%d dari %d" % [(rep.get("proyek", []) as Array).size(), int(rep.get("proyek_total", 20))], "proyek selesai"))
	_box.add_child(u)
	if not (rep.get("next", []) as Array).is_empty():
		_judul("Saran berikutnya")
		for n in rep.next:
			var pn := UI.panel(UI.KARTU, 14)
			pn.name = "Next"
			var h := UI.hbox(14)
			var l := UI.label("%s (%s): %s." % [str(n.name), str(n.subject), str(n.why)], 22, UI.INK)
			UI.expand(l)
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(l)
			h.add_child(UI.button("Belajar", func() -> void: belajar.emit(str(n.get("room", "")), str(n.topic)), UI.KUNYIT, 21, 56))
			pn.add_child(h)
			_box.add_child(pn)
	_judul("Per mata pelajaran (materi kelas %d)" % int(rep.get("focus_grade", rep.grade)))
	for r in rep.rooms:
		_box.add_child(_mapel(r))
	if not (rep.get("proyek", []) as Array).is_empty():
		_judul("Proyek yang sudah dikerjakan")
		var g := UI.grid(2, 10)
		UI.expand(g)
		for x in rep.proyek:
			var h := UI.hbox(12)
			UI.expand(h)
			h.add_child(_bintang(int(x[1]), 22))
			h.add_child(UI.label(str(x[0]), 21, UI.INK, false))
			g.add_child(h)
		_box.add_child(g)
	_judul("Kegiatan mingguan")
	var ada := false
	for w in rep.get("weeks", []):
		if int(w.total) == 0:
			continue
		ada = true
		var t := "%s: %d soal dalam %d hari" % [str(w.label), int(w.total), int(w.days)]
		if int(w.total) >= 5:
			t += ", %d%% tepat" % _pct(float(w.correct) / float(w.total))
		_box.add_child(UI.label(t, 22, UI.INK))
	for x in rep.get("waktu_hari", []):
		ada = true
		_box.add_child(UI.label("%s: bermain %s" % [str(x[0]), lama(int(x[1]))], 21, UI.SOFT))
	if not ada:
		_box.add_child(UI.label("Belum ada catatan minggu ini.", 22, UI.SOFT))
	var ct := UI.panel(UI.KARTU, 14)
	ct.add_child(UI.label("Untuk orang tua: kecepatan menjawab tidak dinilai, dan persentase baru muncul setelah sedikitnya 5 jawaban. Bertanya \"bagian mana yang paling seru?\" biasanya lebih membantu daripada bertanya nilainya.", 21, UI.SOFT))
	_box.add_child(ct)


func _mapel(r: Dictionary) -> Control:
	var w := Color.from_string(str(load("res://games/education_smp/scripts/belajar/learning_engine.gd").room(str(r.id)).get("color", "")), UI.LANGIT)
	var card := UI.panel(UI.KARTU, 14)
	card.name = "Room_" + str(r.id)
	var cv := UI.vbox(8)
	card.add_child(cv)
	var h := UI.hbox(14)
	h.add_child(Ikon.new(str(r.id), UI.GELAP, 46, w))
	var v := UI.vbox(4)
	UI.expand(v)
	var enough := bool(r.enough)
	var ket := "%d soal" % int(r.answered)
	if int(r.answered) == 0:
		ket = "belum mulai"
	elif enough:
		var sr: Array = r.practice
		if float(r.rate) >= 0.6:
			ket = "%d%% tepat dari %d soal%s" % [_pct(float(r.rate)), int(r.answered), ", sudah mantap" if float(r.rate) >= 0.8 else ", tinggal dipoles"]
		else:
			ket = "Berani mencoba %d soal, itu modal bagus. " % int(r.answered)
			ket += "Mulai lagi dari \"%s\": baca ringkasannya, lalu 5 soal." % str(sr[0]) if not sr.is_empty() else "Baca ringkasan materinya dulu, lalu coba 5 soal lagi."
	else:
		ket += ", belum cukup untuk disimpulkan"
	var ex: Dictionary = r.exam
	if not ex.is_empty():
		ket += ". Ujian: %d%s" % [int(ex.best), " (lulus)" if bool(ex.passed) else ""]
	v.add_child(UI.label(str(r.name), 23, UI.INK, false))
	v.add_child(UI.label(ket, 20, UI.SOFT))
	if enough:
		v.add_child(UI.progress(float(r.rate) * 100.0, 100.0, w, 10))
	h.add_child(v)
	var buka := _buka == str(r.id)
	h.add_child(UI.button("Tutup" if buka else "Rincian", func() -> void:
		var g := _gulir.scroll_vertical
		_buka = "" if buka else str(r.id)
		_tampil()
		_gulir.set_deferred("scroll_vertical", g), UI.KARTU2, 20, 56))
	cv.add_child(h)
	if buka:
		if not (r.mastered as Array).is_empty():
			cv.add_child(UI.label("Kekuatan: " + ", ".join(PackedStringArray(r.mastered)), 21, UI.GOOD))
		for t in r.get("topics", []):
			var info := str(t.status_text)
			if int(t.answered) > 0:
				info += ", %d dari %d soal tepat" % [int(round(float(t.rate) * int(t.answered))), int(t.answered)] if bool(t.enough) else ", baru %d soal" % int(t.answered)
			var col := UI.GOOD if str(t.status) == "kuasai" else (UI.SOFT_BAD if str(t.status) == "perlu_latihan" else UI.SOFT)
			cv.add_child(UI.label("%s: %s" % [str(t.name), info], 20, col))
	return card
