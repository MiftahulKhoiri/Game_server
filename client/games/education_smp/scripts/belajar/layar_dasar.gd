extends Control
## Dasar layar penuh (Pos Belajar, tantangan, duel, aplikasi ponsel): kepala dengan tombol kembali, isi yang bisa digulir.

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Ikon := preload("res://games/education_smp/scripts/inti/ikon.gd")
const Voice := preload("res://games/education_smp/scripts/belajar/voice.gd")

var audio: Node
var phase := ""
var _kolom: VBoxContainer
var _kepala: HBoxContainer
var _box: VBoxContainer
var _gulir: ScrollContainer


func bangun_dasar(latar := UI.LATAR) -> void:
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.name = "Latar"
	bg.color = latar
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	UI.penuh(bg)
	var kw = load("res://games/education_smp/scripts/inti/kawung.gd").new()
	kw.warna = Color(1, 1, 1, 0.022)
	add_child(kw)
	UI.penuh(kw)
	_kolom = UI.vbox(14)
	add_child(_kolom)
	UI.penuh(_kolom)
	_kepala = UI.hbox(16)
	_kolom.add_child(_kepala)
	_gulir = UI.gulir()
	_kolom.add_child(_gulir)
	_box = UI.vbox(14)
	_box.name = "Box"
	UI.expand(_box)
	_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gulir.add_child(_box)
	resized.connect(_tata)
	_tata()


func _tata() -> void:
	if not is_inside_tree():
		_tata.call_deferred()
		return
	var a := UI.aman(self)
	var tepi := maxf(0.0, (size.x - a[0] - a[2] - lebar_maks()) * 0.5)
	_kolom.offset_left = a[0] + 12 + tepi
	_kolom.offset_right = -a[2] - 12 - tepi
	_kolom.offset_top = a[1] + 4
	_kolom.offset_bottom = -a[3]


func lebar_maks() -> float:
	return 1420.0


func _clear(id: String) -> void:
	Voice.hush()
	phase = id
	UI.guard(250)
	UI.bersihkan(_kepala)
	UI.bersihkan(_box)
	_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	_box.add_theme_constant_override("separation", 14)
	_gulir.scroll_vertical = 0


## Isi pendek (pembuka, hasil, keputusan) diletakkan di tengah layar.
func _tengah() -> void:
	_box.alignment = BoxContainer.ALIGNMENT_CENTER


func _head(judul: String, kembali: Callable, kanan := "", warna := UI.INK) -> void:
	var b := UI.button("", kembali, UI.KARTU2, 22, 60)
	b.name = "Back"
	b.custom_minimum_size.x = 72
	var ik := Ikon.new("kembali", UI.INK, 26)
	b.add_child(ik)
	UI.penuh(ik)
	ik.offset_bottom = -4
	_kepala.add_child(b)
	var t := UI.label(judul, 32, warna, false)
	UI.expand(t)
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_kepala.add_child(t)
	if kanan != "":
		_kepala.add_child(UI.label(kanan, 22, UI.SOFT, false))


func _sfx(n: String) -> void:
	if audio != null:
		audio.play(n)


func _baris_tombol(daftar: Array) -> HBoxContainer:
	var row := UI.hbox(12)
	for b in daftar:
		var btn := UI.button(str(b[0]), b[1], b[2], 23, 66)
		btn.name = str(b[3])
		UI.expand(btn)
		row.add_child(btn)
	_box.add_child(row)
	return row


func _bintang(n: int, uk := 34.0) -> HBoxContainer:
	var h := UI.hbox(6)
	for i in 3:
		h.add_child(Ikon.new("bintang", UI.KUNYIT if i < n else UI.GARIS, uk))
	return h


## Tombol kembali Android: true bila ditangani di dalam layar ini.
func back() -> bool:
	return false
