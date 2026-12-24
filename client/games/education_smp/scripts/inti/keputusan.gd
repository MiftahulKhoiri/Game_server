extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Keputusan Hidup: dilema remaja. Tidak ada jawaban "salah"; tiap pilihan punya akibat pada empat nilai.

signal selesai(id: String, i: int)
signal closed

const Ekonomi := preload("res://games/education_smp/scripts/inti/ekonomi.gd")

var item: Dictionary
var p: Dictionary
var pilihan := -1


func setup(k: Dictionary, progress: Dictionary, sound: Node) -> void:
	item = k
	p = progress
	audio = sound
	bangun_dasar()
	_cerita()


## Ilustrasi: latar tempat bab itu, potret pemain, dan tokoh yang disebut di cerita.
const SEBUT := {"Raka": "raka", "Naya": "naya", "Bima": "bima", "Mbah Lastri": "nenek", "Bu Tini": "bu_pasar", "Pak Darsa": "petani_b", "Pak Guru": "guru_putra", "Bu Guru": "guru_putri",
	"Bang Jali": "bapak_b", "Pak Darma": "bapak_b", "Pak Karto": "petani", "Bang Togar": "pemuda", "adik": "anak_c", "Adik": "anak_c", "Ibu": "ibu", "ibu": "ibu", "Ayah": "bapak", "paman": "bapak_c", "Paman": "bapak_c",
	"Dina": "naya", "Tio": "anak_b", "turis": "pemuda", "tetangga": "ibu_b", "teman": "raka", "Teman": "raka"}
const ASET := "res://games/education_smp/assets/inti/"


func _dua_kolom(bab: int) -> VBoxContainer:
	var h := UI.hbox(30)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(h)
	var g := Control.new()
	g.custom_minimum_size = Vector2(430, 540)
	g.clip_contents = true
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(g)
	var tr := TextureRect.new()
	tr.texture = load(ASET + "latar_%s.jpg" % ["desa", "pantai", "kota"][clampi(bab, 1, 3) - 1])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = Vector2(-40, 0)
	tr.size = Vector2(960, 540)
	tr.modulate = Color(0.62, 0.7, 0.75)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(tr)
	var lawan := ""
	var awal := 99999
	for k in SEBUT:
		var x: int = str(item.cerita).find(k)
		if x >= 0 and x < awal:
			awal = x
			lawan = SEBUT[k]
	var orang := [[str(p.profile.hero), Vector2(-24, 178), false]]
	if lawan != "":
		orang.push_front([lawan, Vector2(182, 176), true])
	for o in orang:
		var t := TextureRect.new()
		if ResourceLoader.exists(ASET + "potret/%s.png" % o[0]):
			t.texture = load(ASET + "potret/%s.png" % o[0])
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		t.flip_h = o[2]
		t.position = o[1]
		t.size = Vector2(286, 364)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(t)
	var v := UI.vbox(14)
	UI.expand(v)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	return v


func _cerita() -> void:
	_clear("cerita")
	_head(str(item.judul), func() -> void: closed.emit(), "Keputusan hidup")
	var v := _dua_kolom(int(item.get("bab", 1)))
	v.add_child(UI.label(str(item.cerita), 28 if str(item.cerita).length() < 260 else 25, UI.INK))
	Voice.say_auto(str(item.cerita))
	for i in (item.pilihan as Array).size():
		var b := UI.button(str(item.pilihan[i].teks), pilih.bind(i), UI.KARTU2, 25, 78)
		b.name = "Pilih%d" % i
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(b)


func pilih(i: int) -> void:
	if pilihan >= 0:
		return
	pilihan = i
	var o: Dictionary = item.pilihan[i]
	var lama: Dictionary = (p.nilai as Dictionary).duplicate()
	Ekonomi.ubah_nilai(p, o.get("akibat", {}))
	_clear("hasil")
	_head(str(item.judul), _tutup, "Akibatnya")
	_sfx("buka")
	var v := _dua_kolom(int(item.get("bab", 1)))
	v.add_child(UI.label(str(o.hasil), 27, UI.INK))
	var g := UI.grid(2, 12)
	UI.expand(g)
	v.add_child(g)
	var urut := 0
	for k in ["tabungan", "energi", "kepercayaan", "wawasan"]:
		g.add_child(_nilai(k, int(lama[k]), int(p.nilai[k]), int(o.get("akibat", {}).get(k, 0)), urut))
		urut += 1
	v.add_child(UI.label(str(item.pelajaran), 24, UI.LANGIT))
	var b := UI.button("Lanjut", _tutup, UI.KUNYIT, 26, 72)
	b.name = "Continue"
	v.add_child(b)


## Satu nilai: bilah bergerak dari angka lama ke angka baru, lalu tanda +/− muncul.
func _nilai(k: String, dari: int, ke: int, d: int, urut: int) -> Control:
	var w := UI.DAUN if d > 0 else (UI.SOFT_BAD if d < 0 else UI.SOFT)
	var pn := UI.panel(UI.KARTU, 14)
	UI.expand(pn)
	var v := UI.vbox(8)
	pn.add_child(v)
	var h := UI.hbox(12)
	v.add_child(h)
	var ik := Ikon.new(k, w, 34)
	h.add_child(ik)
	var l := UI.label(str(Ekonomi.NAMA_NILAI[k]), 24, UI.INK, false)
	UI.expand(l)
	h.add_child(l)
	var a := UI.label("tetap" if d == 0 else ("%+d" % d).replace("-", "−"), 32 if d != 0 else 22, w, false)
	h.add_child(a)
	var pb := UI.progress(dari, 20, UI.KUNYIT if d == 0 else w, 16)
	pb.step = 0.01
	v.add_child(pb)
	if d != 0:
		a.modulate.a = 0.0
		var tw := pb.create_tween()
		tw.tween_interval(0.35 + urut * 0.28)
		tw.tween_property(pb, "value", float(ke), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(a, "modulate:a", 1.0, 0.2)
		tw.parallel().tween_callback(func() -> void:
			_sfx("benar" if d > 0 else "geser")
			UI.pop(pn))
	return pn


func _tutup() -> void:
	selesai.emit(str(item.id), pilihan)


func back() -> bool:
	if phase == "hasil":
		_tutup()
		return true
	return false
