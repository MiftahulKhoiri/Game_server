extends CanvasLayer
## Kotak tanya The Last Dragon: judul, penjelasan, dan pilihan bertombol besar (kadang dengan isian nama).
## Pakai: var i: int = await Pilihan.tanya(self, "Judul", "Isi", ["A", "B"])  -> nomor tombol, -1 = dibatalkan (tombol kembali).

signal dipilih(i: int)

var isian: LineEdit
var galat: Label
var periksa := Callable()  # (teks) -> String alasan; dipakai untuk tombol pertama


static func tanya(induk: Node, judul: String, isi: String, tombol: Array) -> int:
	return await buat(induk, judul, isi, tombol).hasil()


## Tanya nama. "" = dibatalkan.
static func tanya_nama(induk: Node, judul: String, isi: String, awal: String, cek: Callable) -> String:
	var k: CanvasLayer = buat(induk, judul, isi, ["Mulai", "Batal"], true)
	k.isian.text = awal
	k.periksa = cek
	k.isian.text_submitted.connect(func(_t: String) -> void: k._tekan(0))
	var i: int = await k.dipilih
	var t: String = k.isian.text.strip_edges()
	k.queue_free()
	return t if i == 0 else ""


static func buat(induk: Node, judul: String, isi: String, tombol: Array, pakai_isian := false) -> CanvasLayer:
	var k: CanvasLayer = load("res://games/the_last_dragon_2/scripts/lokal/pilihan.gd").new()
	k._susun(judul, isi, tombol, pakai_isian)
	induk.add_child(k)
	return k


func hasil() -> int:
	var i: int = await dipilih
	queue_free()
	return i


func batal() -> void:
	dipilih.emit(-1)


func _tekan(i: int) -> void:
	if i == 0 and isian != null and periksa.is_valid():
		var why: String = periksa.call(isian.text.strip_edges())
		if why != "":
			galat.text = why
			galat.visible = true
			return
	dipilih.emit(i)


func _susun(judul: String, isi: String, tombol: Array, pakai_isian: bool) -> void:
	layer = 60
	name = "Pilihan"
	var gelap := ColorRect.new()
	gelap.color = Color(0, 0, 0, 0.72)
	add_child(gelap)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tengah := MarginContainer.new()
	add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for sisi: String in ["left", "right", "top", "bottom"]:
		tengah.add_theme_constant_override("margin_" + sisi, 24)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if pakai_isian else Control.SIZE_SHRINK_CENTER  # di atas papan ketik
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("24170f")
	sb.border_color = Color("e8b53a")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", sb)
	tengah.add_child(panel)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 14)
	panel.add_child(kolom)
	var j := _label(judul, 34)
	j.add_theme_color_override("font_color", Color("ffc933"))
	kolom.add_child(j)
	if isi != "":
		kolom.add_child(_label(isi, 25))
	if pakai_isian:
		isian = LineEdit.new()
		isian.max_length = 20
		isian.custom_minimum_size = Vector2(0, 72)
		isian.add_theme_font_size_override("font_size", 28)
		isian.select_all_on_focus = true
		kolom.add_child(isian)
		galat = _label("", 22)
		galat.add_theme_color_override("font_color", Color("ff8a7a"))
		galat.visible = false
		kolom.add_child(galat)
	for i in tombol.size():
		var b := Button.new()
		b.text = str(tombol[i])
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 74)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 26)
		b.pressed.connect(_tekan.bind(i))
		kolom.add_child(b)


func _label(t: String, ukuran: int) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", ukuran)
	return l
