extends VBoxContainer
## Tampilan SATU soal untuk 8 tipe soal SMP. Jawaban benar tidak pernah ditampilkan sebelum
## pemain menjawab. Mode:
##   latihan     : boleh mencoba lagi, petunjuk tersedia, penjelasan muncul setelah menjawab
##   petualangan : satu kesempatan, penjelasan langsung, jawaban benar membuka jalan
##   kuis        : tanpa umpan balik; pembahasan di akhir sesi
## Sinyal finished(result) dipancarkan saat pemain lanjut ke soal berikutnya:
##   {correct: bool, first_try: bool, given: String, answer: String, retried: bool, first_wrong: String}

signal finished(result: Dictionary)
signal feedback(correct: bool)

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Gen := preload("res://games/education_smp/scripts/belajar/smp_gen.gd")
const Voice := preload("res://games/education_smp/scripts/belajar/voice.gd")

const MAX_TRIES := 3

var q: Dictionary
var mode := "latihan"
var rng: RandomNumberGenerator
var type_names: Dictionary = {}
var audio: Node
var besar := false      # huruf lebih besar (Duel Ilmu)

var _tries := 0
var _mistakes := 0
var _done := false
var _given := ""
var _first_wrong := ""  # jawaban salah pertama (untuk mengenali jenis kesalahan)
var _options: Array = []      # pilihan teks (sudah diacak) untuk tipe pilihan
var _answer := -1
var _opt_buttons: Array = []
var _fb: Label
var _next: Button
var _hint_btn: Button
var _body: VBoxContainer
var _q_text := ""
# susun (huruf/kata/angka)
var _pool: Array = []
var _placed: Array = []
var _target: Array = []
var _pool_box: Container
var _ans_box: Container
var _panjang := false  # potongan berupa kalimat: ditumpuk ke bawah
# pasangkan
var _sel_left := -1
var _left_btns: Array = []
var _right_btns: Array = []
var _right_vals: Array = []
var _matched := 0
# kelompokkan
var _items: Array = []
var _item_i := 0
var _item_lbl: Label
var _bin_btns: Array = []
# angka
var _isian := ""
var _isian_lbl: Label
var _periksa: Button


func setup(question: Dictionary, play_mode: String, random: RandomNumberGenerator, names: Dictionary, sound: Node) -> void:
	q = question
	mode = play_mode
	rng = random
	type_names = names
	audio = sound
	add_theme_constant_override("separation", 14)
	var head := UI.hbox()
	var tag := UI.label(str(type_names.get(q.type, NAMA_TIPE.get(q.type, q.type))), 20, UI.KUNYIT, false)
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tag)
	if Voice.listen_ok():
		head.add_child(UI.listen_button(func() -> void: Voice.say(read_text())))
	if mode != "kuis":
		_hint_btn = UI.button("Petunjuk", _hint, UI.KARTU2, 20, 56)
		head.add_child(_hint_btn)
	add_child(head)
	var question_text := str(q.q)
	if q.type == "tf":
		pass  # label tipe sudah menyebut "benar atau salah"
	_q_text = question_text
	var isi := UI.vbox(14)
	UI.expand(isi)
	var stim := str(q.get("stimulus", "")).strip_edges()
	if stim != "":
		var dua := UI.hbox(20)
		var kiri := _kartu_stimulus(stim)
		kiri.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kiri.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		kiri.size_flags_stretch_ratio = 0.8
		dua.add_child(kiri)
		dua.add_child(isi)
		add_child(dua)
	else:
		add_child(isi)
	isi.add_child(UI.label(question_text, (33 if question_text.length() < 110 else 28) if besar else (27 if question_text.length() < 150 else 24), UI.INK))
	_body = UI.vbox(12)
	isi.add_child(_body)
	match str(q.type):
		"mc", "fill":
			_build_choice()
		"tf":
			_options = ["Benar", "Salah"]
			_answer = 0 if bool(q.answer) else 1
			_build_option_buttons()
		"angka":
			_build_angka()
		"order_words":
			_target = (q.items as Array).map(func(x): return str(x))
			_build_order()
		"sort_numbers":
			var nums: Array = (q.numbers as Array).duplicate()
			nums.sort()
			if bool(q.get("desc", false)):
				nums.reverse()
			_target = nums.map(func(x): return Gen.angka(float(x)))
			_build_order()
		"match":
			_build_match()
		"classify":
			_build_classify()
	_fb = UI.label("", 22, UI.INK)
	_fb.visible = false
	isi.add_child(_fb)
	_next = UI.button("Lanjut", _emit_finish, UI.KUNYIT, 26, 68)
	_next.name = "Next"
	_next.visible = false
	isi.add_child(_next)
	Voice.say_auto(read_text())


const NAMA_TIPE := {"mc": "Pilih satu jawaban", "tf": "Benar atau salah", "fill": "Lengkapi", "match": "Pasangkan", "order_words": "Susun urutannya",
	"sort_numbers": "Urutkan", "classify": "Kelompokkan", "angka": "Isi angkanya"}


## Stimulus literasi–numerasi: paragraf, atau tabel (baris dipisah ganti baris, kolom dipisah "|").
func _kartu_stimulus(t: String) -> Control:
	var pn := UI.panel(Color("ece5d3"), 14)
	pn.name = "Stimulus"
	var v := UI.vbox(10)
	pn.add_child(v)
	var ink := Color("22312f")
	var tabel: Array = []
	for baris in t.split("\n"):
		if baris.contains("|"):
			tabel.append(Array(baris.strip_edges().trim_prefix("|").trim_suffix("|").split("|")).map(func(x): return str(x).strip_edges()))
			continue
		if not tabel.is_empty():
			v.add_child(_tabel(tabel, ink))
			tabel = []
		if baris.strip_edges() != "":
			v.add_child(UI.label(baris.strip_edges(), 21, ink))
	if not tabel.is_empty():
		v.add_child(_tabel(tabel, ink))
	return pn


func _tabel(baris: Array, ink: Color) -> Control:
	var kolom := 1
	for b in baris:
		kolom = maxi(kolom, (b as Array).size())
	var g := UI.grid(kolom, 2)
	UI.expand(g)
	for i in baris.size():
		var isi: Array = baris[i]
		if "".join(PackedStringArray(isi)).replace("-", "").replace(":", "").strip_edges() == "":
			continue  # baris pemisah markdown
		for k in kolom:
			var sel := PanelContainer.new()
			var st := UI.box(Color("d3c8ab") if i == 0 else Color("f8f4e8"), 4)
			st.content_margin_left = 10
			st.content_margin_right = 10
			st.content_margin_top = 6
			st.content_margin_bottom = 6
			sel.add_theme_stylebox_override("panel", st)
			sel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UI.expand(sel)
			var l := UI.label(str(isi[k]) if k < isi.size() else "", 20, ink, true)
			l.custom_minimum_size.x = 60
			sel.add_child(l)
			g.add_child(sel)
	return g


## Teks yang dibacakan suara pembaca: soal + pilihan jawaban (urutan seperti di layar).
func read_text() -> String:
	var t := _q_text
	if str(q.get("stimulus", "")) != "":
		t = str(q.stimulus).replace("|", ", ") + "\n" + t
	if str(q.type) in ["mc", "fill"] and not _options.is_empty():
		var opts: Array = _options
		t += "\nPilihannya: " + ", ".join(opts) + "."
	elif str(q.type) == "classify" and not _items.is_empty() and _item_i < _items.size():
		t += "\n" + str(_items[_item_i][0])
	return t


# --- Pilihan (pilihan ganda, isian, benar/salah) -------------------------------------------------------

func _build_choice() -> void:
	var opts: Array = (q.options as Array).map(func(o): return str(o))
	var correct: String = opts[int(q.answer)]
	UI.shuffle(opts, rng)
	_options = opts
	_answer = opts.find(correct)
	_build_option_buttons()


func _build_option_buttons() -> void:
	var panjang := 0
	for o in _options:
		panjang = maxi(panjang, str(o).length())
	var sempit := str(q.get("stimulus", "")) != ""
	var g := UI.grid(1 if panjang > (24 if sempit else 60) else 2, 12)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(g)
	_opt_buttons.clear()
	for i in _options.size():
		var b := UI.button(str(_options[i]), _choose.bind(i), UI.KARTU2, 27 if besar else 24, 66 if sempit else 84)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT if str(q.type) != "tf" else HORIZONTAL_ALIGNMENT_CENTER
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_FILL
		b.name = "Opsi%d" % i
		g.add_child(b)
		_opt_buttons.append(b)


# --- Isian angka (papan angka sendiri, tanpa keyboard HP) -------------------------------------------------

func _build_angka() -> void:
	var h := UI.hbox(24)
	_body.add_child(h)
	var kiri := UI.vbox(14)
	UI.expand(kiri)
	h.add_child(kiri)
	var layar := UI.panel(UI.GELAP, 14)
	layar.custom_minimum_size.y = 92
	var lh := UI.hbox(12)
	lh.alignment = BoxContainer.ALIGNMENT_CENTER
	_isian_lbl = UI.label("…", 44, UI.KUNYIT, false)
	_isian_lbl.name = "Isian"
	lh.add_child(_isian_lbl)
	if str(q.get("unit", "")) != "":
		lh.add_child(UI.label(str(q.unit), 28, UI.SOFT, false))
	layar.add_child(lh)
	kiri.add_child(layar)
	_periksa = UI.button("Periksa jawaban", func() -> void: kirim_angka(_isian), UI.KUNYIT, 24, 68)
	_periksa.name = "Periksa"
	kiri.add_child(_periksa)
	if float(q.get("tolerance", 0)) > 0.0:
		kiri.add_child(UI.label("Pembulatan kecil tetap diterima.", 20, UI.SOFT))
	var papan := UI.grid(4, 8)
	h.add_child(papan)
	for t in ["7", "8", "9", "Hapus", "4", "5", "6", "−", "1", "2", "3", ",", "0"]:
		var b := UI.button(t, _ketik.bind(t), UI.KARTU2, 26 if t.length() == 1 else 20, 62)
		b.custom_minimum_size.x = 92
		papan.add_child(b)


func _ketik(t: String) -> void:
	if _done:
		return
	match t:
		"Hapus":
			_isian = _isian.left(_isian.length() - 1)
		"−":
			_isian = _isian.trim_prefix("-") if _isian.begins_with("-") else "-" + _isian
		",":
			if not _isian.contains(","):
				_isian += "0," if _isian in ["", "-"] else ","
		_:
			if _isian.length() < 10:
				_isian += t
	_isian_lbl.text = "…" if _isian == "" else _isian.replace("-", "−")


static func baca_angka(t: String) -> float:
	var s := t.strip_edges().replace("−", "-").replace(",", ".")
	return float(s) if s.is_valid_float() else NAN


func _angka_tepat(t: String) -> bool:
	var v := baca_angka(t)
	return not is_nan(v) and absf(v - float(q.answer)) <= float(q.get("tolerance", 0)) + 0.000001


func kirim_angka(t: String) -> void:
	if _done or is_nan(baca_angka(t)):
		if not _done:
			_say("Isi angkanya dulu, ya.")
		return
	_given = t
	if _angka_tepat(t):
		_resolve(true, _isian_lbl)
		return
	_mistake(_isian_lbl)
	if mode == "latihan" and _tries < MAX_TRIES:
		_isian = ""
		_isian_lbl.text = "…"
	else:
		_resolve(false, _isian_lbl)


func _choose(i: int) -> void:
	if _done:
		return
	_given = str(_options[i])
	var ok := i == _answer
	if ok:
		_resolve(true, _opt_buttons[i])
	else:
		_mistake(_opt_buttons[i])
		if mode == "latihan" and _tries < MAX_TRIES:
			_opt_buttons[i].disabled = true
		else:
			_resolve(false, _opt_buttons[i])


# --- Susun (huruf, kata/urutan, angka) -----------------------------------------------------------------

func _build_order() -> void:
	for v in _target:
		_panjang = _panjang or str(v).length() > 26
	_pool = _target.duplicate()
	var guard := 0
	while _pool == _target and guard < 10:
		guard += 1
		for i in range(_pool.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t = _pool[i]
			_pool[i] = _pool[j]
			_pool[j] = t
	var ans_panel := UI.panel(UI.GELAP, 14)
	_ans_box = _wadah_susun()
	_ans_box.custom_minimum_size = Vector2(0, 64)
	ans_panel.add_child(_ans_box)
	_body.add_child(UI.label("Ketuk sesuai urutan:", 20, UI.SOFT, false))
	_body.add_child(ans_panel)
	_pool_box = _wadah_susun()
	_body.add_child(_pool_box)
	var row := UI.hbox()
	row.add_child(UI.button("Ulangi susunan", _reset_order, UI.KARTU2, 20, 56))
	_body.add_child(row)
	_redraw_order()


func _wadah_susun() -> Container:
	if _panjang:
		return UI.vbox(8)
	var f := HFlowContainer.new()
	f.mouse_filter = Control.MOUSE_FILTER_PASS
	f.add_theme_constant_override("h_separation", 10)
	f.add_theme_constant_override("v_separation", 10)
	return f


func _redraw_order() -> void:
	for c in _pool_box.get_children():
		c.queue_free()
	for c in _ans_box.get_children():
		c.queue_free()
	for i in _pool.size():
		var b := UI.button(str(_pool[i]), _place.bind(i), UI.KARTU2, 22, 58)
		_rapikan(b)
		_pool_box.add_child(b)
	for v in _placed:
		var l := UI.button(str(v), Callable(), UI.DAUN.darkened(0.35), 22, 58)
		_rapikan(l)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ans_box.add_child(l)


func _rapikan(b: Button) -> void:
	b.custom_minimum_size.x = 64
	if _panjang:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT


func _place(i: int) -> void:
	if _done or i >= _pool.size():
		return
	if audio != null:
		audio.play("klik")
	_placed.append(_pool[i])
	_pool.remove_at(i)
	_redraw_order()
	if _pool.is_empty():
		_given = " ".join(PackedStringArray(_placed.map(func(x): return str(x))))
		if _placed == _target:
			_resolve(true, _ans_box)
		else:
			_mistake(_ans_box)
			if mode == "latihan" and _tries < MAX_TRIES:
				_reset_order()
			else:
				_resolve(false, _ans_box)


func _reset_order() -> void:
	if _done:
		return
	_pool.append_array(_placed)
	_placed.clear()
	_redraw_order()


# --- Pasangkan --------------------------------------------------------------------------------------

func _build_match() -> void:
	var pairs: Array = q.pairs
	var lefts: Array = []
	_right_vals = []
	for p in pairs:
		lefts.append(str(p[0]))
		_right_vals.append(str(p[1]))
	for i in range(_right_vals.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = _right_vals[i]
		_right_vals[i] = _right_vals[j]
		_right_vals[j] = t
	_body.add_child(UI.label("Ketuk satu di kiri, lalu pasangannya di kanan.", 20, UI.SOFT))
	var cols := UI.hbox(28)
	var lc := UI.vbox(10)
	var rc := UI.vbox(10)
	UI.expand(lc)
	UI.expand(rc)
	cols.add_child(lc)
	cols.add_child(rc)
	_body.add_child(cols)
	for i in lefts.size():
		var b := UI.button(lefts[i], _pick_left.bind(i), UI.KARTU2, 21, 62)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lc.add_child(b)
		_left_btns.append(b)
	for i in _right_vals.size():
		var b := UI.button(_right_vals[i], _pick_right.bind(i), UI.KARTU2, 21, 62)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rc.add_child(b)
		_right_btns.append(b)


func _pick_left(i: int) -> void:
	if _done:
		return
	_sel_left = i
	for k in _left_btns.size():
		if not _left_btns[k].disabled:
			UI.gaya_tombol(_left_btns[k], UI.LANGIT if k == i else UI.KARTU2)
	if audio != null:
		audio.play("klik")


func _pick_right(i: int) -> void:
	if _done or _sel_left < 0:
		return
	var pairs: Array = q.pairs
	var want := str(pairs[_sel_left][1])
	if _right_vals[i] == want:
		for b in [_left_btns[_sel_left], _right_btns[i]]:
			b.disabled = true
			b.add_theme_stylebox_override("disabled", UI.box(UI.DAUN.darkened(0.35), 14))
			b.add_theme_color_override("font_disabled_color", UI.INK)
		_matched += 1
		if audio != null:
			audio.play("benar")
		UI.pop(_right_btns[i])
		_sel_left = -1
		if _matched == pairs.size():
			_given = "semua pasangan tepat"
			_resolve(_mistakes == 0, _body, true)
	else:
		_mistake(_right_btns[i])
		if mode == "kuis" and _mistakes >= 2:
			_given = "%d pasangan salah" % _mistakes
			_resolve(false, _body)


# --- Kelompokkan -------------------------------------------------------------------------------------

func _build_classify() -> void:
	_items = (q.items as Array).duplicate()
	for i in range(_items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = _items[i]
		_items[i] = _items[j]
		_items[j] = t
	var card := UI.panel(UI.GELAP, 14)
	_item_lbl = UI.label("", 28, UI.KUNYIT)
	_item_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(_item_lbl)
	_body.add_child(card)
	var row := UI.grid(2 if (q.bins as Array).size() == 4 else (q.bins as Array).size(), 12)
	for i in (q.bins as Array).size():
		var b := UI.button(str(q.bins[i]), _put.bind(i), UI.KARTU2, 23, 72)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UI.expand(b)
		row.add_child(b)
		_bin_btns.append(b)
	_body.add_child(row)
	_show_item()


func _show_item() -> void:
	_item_lbl.text = "%s   (%d/%d)" % [str(_items[_item_i][0]), _item_i + 1, _items.size()]
	UI.fade_in(_item_lbl)


func _put(b: int) -> void:
	if _done:
		return
	var want := int(_items[_item_i][1])
	if b == want:
		if audio != null:
			audio.play("benar")
		UI.pop(_bin_btns[b])
	else:
		_mistake(_bin_btns[b])
		_fb.visible = mode != "kuis"
		_fb.text = "%s termasuk kelompok %s." % [str(_items[_item_i][0]), str(q.bins[want])]
	_item_i += 1
	if _item_i >= _items.size():
		_given = "%d dari %d tepat" % [_items.size() - _mistakes, _items.size()]
		_resolve(_mistakes == 0 or (mode == "latihan" and _mistakes <= 1), _body, true)
	else:
		_show_item()


# --- Hasil -----------------------------------------------------------------------------------------

func _mistake(node: Control) -> void:
	if _mistakes == 0:
		_first_wrong = _given
	_tries += 1
	_mistakes += 1
	feedback.emit(false)
	if mode == "kuis":
		return
	if audio != null:
		audio.play("salah")
	UI.shake(node)
	if mode == "latihan" and not _done:
		_fb.visible = true
		_fb.text = "Belum tepat. Cek lagi, masih ada kesempatan."
		_fb.add_theme_color_override("font_color", UI.SOFT_BAD)
		Voice.say_auto(_fb.text)


## Soal selesai. ok = jawaban akhirnya benar. partial = tipe bertahap (pasangkan/kelompokkan) yang
## diselesaikan sampai habis.
func _resolve(ok: bool, node: Control, partial := false) -> void:
	if _done:
		return
	_done = true
	for b in _opt_buttons:
		b.disabled = true
	if _hint_btn != null:
		_hint_btn.disabled = true
	if ok:
		feedback.emit(true)
	var answer_text := _answer_text()
	if mode == "kuis":
		_emit_finish.call_deferred()
		return
	if ok:
		if audio != null:
			audio.play("benar")
		UI.pop(node)
	if _answer >= 0 and _answer < _opt_buttons.size():
		_opt_buttons[_answer].add_theme_stylebox_override("disabled", UI.box(UI.DAUN.darkened(0.35), 14))
		_opt_buttons[_answer].add_theme_color_override("font_disabled_color", UI.INK)
	_fb.visible = true
	var head := "Tepat!" if ok and _mistakes == 0 else ("Akhirnya tepat!" if ok else "Jawaban yang tepat: %s." % answer_text)
	if partial and not ok:
		head = "Sudah selesai! Perhatikan pembahasannya."
	_fb.text = head + "\n" + str(q.explain)
	_fb.add_theme_color_override("font_color", UI.GOOD if ok else UI.SOFT_BAD)
	if _periksa != null:
		_periksa.visible = false
	_next.visible = true
	_gulir_ke_bawah.call_deferred()
	UI.fade_in(_fb)
	Voice.say_auto(_fb.text)


func _gulir_ke_bawah() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	var n: Node = self
	while n != null and not n is ScrollContainer:
		n = n.get_parent()
	if n != null and is_instance_valid(_next):
		(n as ScrollContainer).ensure_control_visible(_next)


func _answer_text() -> String:
	match str(q.type):
		"mc", "fill", "tf":
			return str(_options[_answer]) if _answer >= 0 else ""
		"angka":
			return (Gen.angka(float(q.answer)) + " " + str(q.get("unit", ""))).strip_edges()
		"order_words", "sort_numbers":
			return (" → " if _panjang or q.type == "sort_numbers" else " ").join(PackedStringArray(_target.map(func(x): return str(x))))
		"match":
			return ", ".join(PackedStringArray((q.pairs as Array).map(func(p): return "%s–%s" % [p[0], p[1]])))
		"classify":
			return "lihat pembahasan"
	return ""


func _emit_finish() -> void:
	Voice.hush()
	var correct := _is_correct()
	finished.emit({"correct": correct, "first_try": correct and _mistakes == 0, "given": _given,
		"answer": _answer_text(), "retried": _mistakes > 0 and correct, "question": q, "explain": str(q.explain), "first_wrong": _first_wrong})


func _is_correct() -> bool:
	match str(q.type):
		"mc", "fill", "tf":
			return _given == _answer_text()
		"angka":
			return _angka_tepat(_given)
		"order_words", "sort_numbers":
			return _placed == _target
		"match":
			return _matched == (q.pairs as Array).size()
		"classify":
			return _item_i >= _items.size() and (_mistakes == 0 or (mode == "latihan" and _mistakes <= 1))
	return false


# --- Petunjuk ----------------------------------------------------------------------------------------

func _hint() -> void:
	if _done:
		return
	if audio != null:
		audio.play("klik")
	match str(q.type):
		"mc", "fill":
			var wrong: Array = []
			for i in _opt_buttons.size():
				if i != _answer and not _opt_buttons[i].disabled:
					wrong.append(i)
			if wrong.size() > 1:
				_opt_buttons[wrong[rng.randi_range(0, wrong.size() - 1)]].disabled = true
				_say(_hint_text("Satu pilihan yang kurang tepat sudah dicoret."))
			else:
				_say(_hint_text("Baca soalnya pelan-pelan sekali lagi."))
		"tf":
			_say(_hint_text("Baca kalimatnya pelan-pelan. Apakah semuanya sesuai kenyataan?"))
		"angka":
			_say(_hint_text("Tulis dulu yang diketahui, lalu pilih operasinya."))
		"order_words", "sort_numbers":
			var nxt = _target[_placed.size()] if _placed.size() < _target.size() else null
			if _placed != _target.slice(0, _placed.size()):
				_reset_order()
				nxt = _target[0]
			if nxt != null:
				_place(_pool.find(nxt))
				_say("Satu bagian sudah dipasang di tempat yang benar.")
		"match":
			for i in _left_btns.size():
				if not _left_btns[i].disabled:
					_pick_left(i)
					_pick_right(_right_vals.find(str(q.pairs[i][1])))
					_say("Satu pasangan sudah dibantu.")
					break
		"classify":
			var want := int(_items[_item_i][1])
			UI.pop(_bin_btns[want])
			_say("%s termasuk kelompok %s." % [str(_items[_item_i][0]), str(q.bins[want])])


## Petunjuk teks soal; bila tidak ada ATAU kosong (data lama menulis hint ""), pakai kalimat bawaan.
func _hint_text(fallback: String) -> String:
	var h := str(q.get("hint", "")).strip_edges()
	return h if h != "" else fallback


func _say(text: String) -> void:
	_fb.visible = true
	_fb.text = text
	_fb.add_theme_color_override("font_color", UI.SOFT)
