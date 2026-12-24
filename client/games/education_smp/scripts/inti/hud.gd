extends Control
## Tampilan di atas dunia: peta kecil, kartu misi, uang, tombol ponsel, dan petunjuk gerak pertama.

signal ponsel
signal kartu_ditekan
signal peta_ditekan

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Ikon := preload("res://games/education_smp/scripts/inti/ikon.gd")

var kartu: Button
var tombol_ponsel: Button
var _judul: Label
var _tujuan: Label
var _jarak: Label
var _uang: Label
var _chip: PanelContainer
var _peta: Control
var _titik: Panel
var _lanjut: Label
var _petunjuk: PanelContainer
var _petunjuk_teks: Label


func _ready() -> void:
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	kartu = UI.button("", func() -> void: kartu_ditekan.emit(), Color(UI.LATAR, 0.88), 20, 100)
	kartu.name = "KartuMisi"
	add_child(kartu)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for s in [["left", 18], ["right", 14], ["top", 8], ["bottom", 12]]:
		m.add_theme_constant_override("margin_" + s[0], s[1])
	kartu.add_child(m)
	UI.penuh(m)
	var v := UI.vbox(0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	m.add_child(v)
	var h := UI.hbox(8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_judul = UI.label("", 20, UI.KUNYIT, false)
	_judul.clip_text = true
	_judul.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UI.expand(_judul)
	h.add_child(_judul)
	_jarak = UI.label("", 20, UI.LANGIT, false)
	h.add_child(_jarak)
	v.add_child(h)
	_tujuan = UI.label("", 22, UI.INK)
	_tujuan.max_lines_visible = 2
	v.add_child(_tujuan)
	_lanjut = UI.label("Ketuk untuk lanjut", 20, UI.KUNYIT, false)
	v.add_child(_lanjut)
	_chip = UI.panel(Color(UI.LATAR, 0.88), 14)
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ch := UI.hbox(8)
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.add_child(Ikon.new("uang", UI.KUNYIT, 26))
	_uang = UI.label("", 22, UI.INK, false)
	ch.add_child(_uang)
	_chip.add_child(ch)
	add_child(_chip)
	tombol_ponsel = UI.button("", func() -> void: ponsel.emit(), UI.KUNYIT, 20, 76)
	tombol_ponsel.name = "Ponsel"
	add_child(tombol_ponsel)
	var ik := Ikon.new("ponsel", UI.GELAP, 46)
	ik.dalam = UI.KUNYIT
	tombol_ponsel.add_child(ik)
	UI.penuh(ik)
	ik.offset_bottom = -4
	_titik = Panel.new()
	_titik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_titik.add_theme_stylebox_override("panel", UI.box(UI.BATA, 11, UI.INK, 2))
	_titik.visible = false
	tombol_ponsel.add_child(_titik)
	_petunjuk = UI.panel(Color(UI.GELAP, 0.92), 16)
	_petunjuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_petunjuk_teks = UI.label("", 24, UI.INK)
	_petunjuk_teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_petunjuk_teks.custom_minimum_size.x = 460
	_petunjuk.add_child(_petunjuk_teks)
	_petunjuk.visible = false
	add_child(_petunjuk)
	resized.connect(_tata)
	_tata()


func pasang_peta(p: Control) -> void:
	_peta = p
	add_child(p)
	if not p.ditekan.is_connected(_ketuk_peta):
		p.ditekan.connect(_ketuk_peta)
	_tata()


func _ketuk_peta() -> void:
	peta_ditekan.emit()


func _tata() -> void:
	if not is_inside_tree():
		return
	var a := UI.aman(self)
	var x: float = a[0]
	if _peta != null and is_instance_valid(_peta) and _peta.get_parent() == self:
		_peta.position = Vector2(a[0], a[1])
		_peta.size = Vector2(176, 176)
		x += 192.0
	kartu.position = Vector2(x, a[1])
	kartu.size = Vector2(minf(470.0, size.x - x - 330.0), 0)
	tombol_ponsel.size = Vector2(80, 80)
	tombol_ponsel.position = Vector2(size.x - a[2] - 80.0, a[1])
	_titik.size = Vector2(22, 22)
	_titik.position = Vector2(64, -6)
	_chip.reset_size()
	_chip.position = Vector2(tombol_ponsel.position.x - _chip.size.x - 12.0, a[1] + 12.0)
	_petunjuk.reset_size()
	_petunjuk.position = Vector2((size.x - _petunjuk.size.x) * 0.5, size.y - _petunjuk.size.y - 40.0)


func isi(judul: String, tujuan: String, lanjut: bool, uang: int, ada_kabar: bool) -> void:
	kartu.visible = judul != ""
	_judul.text = judul
	_tujuan.text = tujuan
	_lanjut.visible = lanjut
	_uang.text = UI.rupiah(uang)
	_titik.visible = ada_kabar
	var baris := 1 if tujuan.length() < 36 else 2
	kartu.custom_minimum_size.y = 52 + baris * 32 * UI.skala + (30 if lanjut else 0)
	_tata()
	_tata.call_deferred()


func jarak(m: float) -> void:
	_jarak.text = "" if m < 0.0 else ("%d m" % int(m) if m < 1000.0 else "%.1f km" % (m / 1000.0)).replace(".", ",")


func petunjuk(t: String) -> void:
	_petunjuk.visible = t != ""
	_petunjuk_teks.text = t
	_tata.call_deferred()
