extends Control
## Percakapan di atas dunia: potret, nama, teks bertahap, pilihan jawaban. Ketuk di mana saja untuk lanjut.

signal selesai
signal bicara(id: String)      # siapa yang sedang berbicara (kamera dunia mengikuti)

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Voice := preload("res://games/education_smp/scripts/belajar/voice.gd")
const POTRET := "res://games/education_smp/assets/inti/potret/%s.png"

var nama_dari: Callable        # (id) -> nama
var model_dari: Callable       # (id) -> model
var terlihat: Callable         # (id) -> true bila tokohnya sudah tampak di dunia (potret tidak perlu)
var pemain := "Kamu"
var pilihan_terakhir: Array = []   # indeks pilihan yang diambil selama percakapan ini
var _antre: Array = []
var _pilih: Array = []
var _panel: PanelContainer
var _nama: Label
var _teks: Label
var _tombol: VBoxContainer
var _tanda: Label
var _potret: TextureRect
var _huruf := 0.0
var _lewat: Button


func _ready() -> void:
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var gelap := TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(UI.GELAP, 0.0), Color(UI.GELAP, 0.85)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gelap.texture = gt
	gelap.stretch_mode = TextureRect.STRETCH_SCALE
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gelap)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	gelap.offset_top = -430
	_potret = TextureRect.new()
	_potret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_potret.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_potret)
	_panel = UI.panel(Color(UI.LATAR, 0.96), 18)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var v := UI.vbox(6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(v)
	var h := UI.hbox(12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	_nama = UI.label("", 26, UI.KUNYIT, false)
	_nama.add_theme_font_override("font", UI.tebal())
	UI.expand(_nama)
	h.add_child(_nama)
	_tanda = UI.label("ketuk untuk lanjut", 20, UI.SOFT, false)
	h.add_child(_tanda)
	_teks = UI.label("", 27, UI.INK)
	_teks.custom_minimum_size = Vector2(0, 84)
	v.add_child(_teks)
	_tombol = UI.vbox(10)
	add_child(_tombol)
	_lewat = UI.button("Lewati", lewati, Color(UI.KARTU2, 0.95), 20, 56)
	_lewat.name = "Lewati"
	_lewat.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_lewat)
	resized.connect(_tata)


func _tata() -> void:
	var a := UI.aman(self)
	var w := minf(size.x - a[0] - a[2] - 40.0, 1160.0)
	var ada: bool = _potret.texture != null and _potret.visible
	var kiri := (size.x - w) * 0.5
	var isi_w := w - (190.0 if ada else 0.0)
	_panel.custom_minimum_size = Vector2(isi_w, 0)
	_panel.size = Vector2(isi_w, 0)
	_panel.position = Vector2(kiri + w - isi_w, size.y - _panel.size.y - a[3] - 10.0)
	_potret.size = Vector2(230, 290)
	_potret.position = Vector2(kiri - 36.0, size.y - 290.0)
	_tombol.size = Vector2(minf(660.0, isi_w), 0)
	_tombol.position = Vector2(size.x - a[2] - 20.0 - _tombol.size.x, _panel.position.y - _tombol.get_combined_minimum_size().y - 14.0)
	_lewat.size = Vector2(130, 56)
	_lewat.position = Vector2(size.x - a[2] - 150.0, a[1] + 8.0)


func buka(baris: Array) -> void:
	_antre = baris.duplicate(true)
	pilihan_terakhir = []
	visible = true
	UI.guard(200)
	_maju()


func aktif() -> bool:
	return visible


func _maju() -> void:
	_pilih = []
	UI.bersihkan(_tombol)
	if _antre.is_empty():
		_tutup()
		return
	var b = _antre.pop_front()
	if typeof(b) == TYPE_DICTIONARY:
		_tampil_pilihan(b.p)
		return
	var id := str(b[0])
	var n := str(nama_dari.call(id)) if id != "-" else ""
	_nama.text = pemain if id == "aku" else n
	_nama.add_theme_color_override("font_color", UI.LANGIT if id == "aku" else UI.KUNYIT)
	_teks.text = str(b[1]).replace("{nama}", pemain)
	_teks.visible_ratio = 0.0
	_huruf = 0.0
	_tanda.text = "ketuk untuk lanjut"
	var tx: Texture2D = null
	if id != "-" and not (terlihat.is_valid() and terlihat.call(id)):
		var jalur := POTRET % str(model_dari.call(id))
		if ResourceLoader.exists(jalur):
			tx = load(jalur)
	_potret.texture = tx
	_potret.visible = tx != null
	bicara.emit(id)
	Voice.say_auto(_teks.text)
	_tata()
	_tata.call_deferred()


func _tampil_pilihan(p: Array) -> void:
	_pilih = p
	_tanda.text = "pilih jawabanmu"
	for i in p.size():
		var b := UI.button(str(p[i][0]).replace("{nama}", pemain), pilih.bind(i), UI.KARTU2.lightened(0.05), 23, 62)
		b.name = "Pilih%d" % i
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.custom_minimum_size.x = minf(660.0, size.x * 0.5)
		_tombol.add_child(b)
	_tata()
	_tata.call_deferred()


func pilih(i: int) -> void:
	if _pilih.is_empty() or i >= _pilih.size():
		return
	pilihan_terakhir.append(i)
	var teks := str(_pilih[i][0])
	var balas: Array = (_pilih[i][1] as Array).duplicate(true)
	if not teks.begins_with("("):
		balas.push_front(["aku", teks])
	_antre = balas + _antre
	_maju()


func lanjut() -> void:
	if not visible or not _pilih.is_empty():
		return
	if _teks.visible_ratio < 0.98:
		_teks.visible_ratio = 1.0
		_huruf = 9999.0
	else:
		_maju()


## Lompati sampai pilihan berikutnya atau akhir.
func lewati() -> void:
	if not visible or not _pilih.is_empty():
		return
	while not _antre.is_empty() and typeof(_antre[0]) != TYPE_DICTIONARY:
		_antre.pop_front()
	_maju()


func _tutup() -> void:
	Voice.hush()
	batal()
	selesai.emit()


func batal() -> void:
	visible = false
	_antre = []
	_pilih = []


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and Time.get_ticks_msec() >= UI.guard_until_ms:
		accept_event()
		lanjut()


func _process(dt: float) -> void:
	if visible and _teks.visible_ratio < 1.0:
		_huruf += dt * 60.0
		_teks.visible_ratio = clampf(_huruf / maxf(1.0, _teks.text.length()), 0.0, 1.0)
