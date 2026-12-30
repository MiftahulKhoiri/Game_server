extends Control
## Kotak dialog besar di bawah layar: nama, tempat, balon teks bertahap, tombol Lanjut / Lewati, lalu pilihan.

const UI := preload("res://games/juragan_cargo/scripts/ui.gd")

var _balon: Array = []
var _i := 0
var _pilihan: Array = []
var _teks: Label
var _nama: Label
var _tempat: Label
var _baris: HBoxContainer
var _syarat: HBoxContainer
var syarat: Array = []:            # [[teks, tercapai], ...] ditampilkan bersama balon terakhir
	set(v):
		syarat = v
		if visible:
			_isi_syarat()
			_tata.call_deferred()
var _panel: PanelContainer
var _huruf := 0.0


func siapkan() -> void:
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_panel = PanelContainer.new()
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	_nama = UI.label("", 32, Color("ffc04a"))
	h.add_child(_nama)
	_tempat = UI.label("", 22, UI.PUDAR)
	_tempat.size_flags_vertical = Control.SIZE_SHRINK_END
	h.add_child(_tempat)
	_teks = UI.label("", 34)
	_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_teks.custom_minimum_size = Vector2(0, 92)
	v.add_child(_teks)
	_syarat = HBoxContainer.new()
	_syarat.add_theme_constant_override("separation", 34)
	v.add_child(_syarat)
	_baris = HBoxContainer.new()
	_baris.alignment = BoxContainer.ALIGNMENT_END
	_baris.add_theme_constant_override("separation", 16)
	v.add_child(_baris)
	resized.connect(_tata)


func _tata() -> void:
	var a := UI.aman(self)
	var w := minf(size.x - a[0] - a[2] - 40, 1120)
	_panel.custom_minimum_size.x = w
	_panel.reset_size()
	_panel.position = Vector2((size.x - w) * 0.5, size.y - _panel.size.y - a[3] - 4)


func buka(nama: String, tempat: String, balon: Array, pilihan: Array) -> void:
	_nama.text = nama
	_tempat.text = tempat if tempat != nama else ""
	_balon = balon
	_pilihan = pilihan
	_i = 0
	syarat = []
	visible = true
	_isi()


func _isi() -> void:
	_teks.text = _balon[_i]
	_huruf = 0.0
	_teks.visible_ratio = 0.0
	UI.bersihkan(_baris)
	if _i < _balon.size() - 1:
		_baris.add_child(_lebar(UI.tombol("Lewati", lewati), 190))
		_baris.add_child(_lebar(UI.tombol("Lanjut", lanjut, UI.HIJAU), 260))
	else:
		for i in range(_pilihan.size() - 1, -1, -1):
			var p: Array = _pilihan[i]
			_baris.add_child(_lebar(UI.tombol(p[0], _pilih.bind(p[1]), UI.HIJAU if i == 0 else UI.ABU), 230))
	_isi_syarat()
	_tata()
	_tata.call_deferred()


## Tiga syarat bonus dengan tanda: centang hijau bila tercapai, garis abu-abu bila belum.
func _isi_syarat() -> void:
	UI.bersihkan(_syarat)
	_syarat.visible = not syarat.is_empty() and _i == _balon.size() - 1
	if not _syarat.visible:
		return
	_syarat.add_child(UI.label("Bonus:", 24, UI.PUDAR))
	for q: Array in syarat:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var t := Control.new()
		t.custom_minimum_size = Vector2(34, 34)
		t.draw.connect(func() -> void:
			t.draw_circle(Vector2(17, 17), 16, UI.HIJAU if q[1] else Color("5a6470"), true, -1.0, true)
			t.draw_polyline(PackedVector2Array([Vector2(9, 18), Vector2(15, 24), Vector2(25, 11)]) if q[1] else PackedVector2Array([Vector2(10, 17), Vector2(24, 17)]), Color.WHITE, 4.0, true))
		h.add_child(t)
		h.add_child(UI.label(q[0], 24, Color.WHITE if q[1] else UI.PUDAR))
		_syarat.add_child(h)


func _lebar(b: Button, w: float) -> Button:
	b.custom_minimum_size.x = w
	return b


func lanjut() -> void:
	if not visible:
		return
	if _teks.visible_ratio < 0.98:
		_huruf = 9999.0
	elif _i < _balon.size() - 1:
		_i += 1
		_isi()


func lewati() -> void:
	if visible:
		_i = _balon.size() - 1
		_isi()
		_huruf = 9999.0


## Pilihan hanya berlaku sekali (kotak ditutup dulu), jadi ketukan ganda tidak menggandakan apa pun.
func _pilih(cb: Callable) -> void:
	if not visible:
		return
	visible = false
	cb.call()


func pilih(i: int) -> void:
	if visible and i < _pilihan.size():
		_pilih(_pilihan[i][1])


func _process(dt: float) -> void:
	if visible and _teks.visible_ratio < 1.0:
		_huruf += dt * 55.0
		_teks.visible_ratio = clampf(_huruf / maxf(1.0, _teks.text.length()), 0.0, 1.0)
