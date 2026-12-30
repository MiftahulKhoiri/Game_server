extends Control
## Layar "Sambungkan ke server" (APK 0.87.0). Tampil di launcher sebelum masuk/daftar bila:
##   - belum ada alamat server tersimpan (aplikasi tidak membawa alamat bawaan), atau
##   - alamat tersimpan adalah alamat server Pi lama dan server itu tidak menjawab.
## Isian dan aturannya sama dengan Pengaturan > Alamat server (pengaturan/form_server.gd, daftar_alamat.gd).

signal finished(saved: bool)

const Layar := preload("res://launcher/scripts/pengaturan/layar.gd")
const Daftar := preload("res://launcher/scripts/pengaturan/daftar_alamat.gd")
const FormServer := preload("res://launcher/scripts/pengaturan/form_server.gd")

const BG := Color("141a24")
const KOLOM := 1160.0

## Pesan alasan layar ini tampil (dari ServerAddress.connect_reason).
var reason := ""
var form: FormServer
var list: Daftar  # alamat tersimpan; null bila belum ada
var list_msg: Label
var btn_later: Button
var _margin: MarginContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = BG
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_margin.add_theme_constant_override("margin_top", 20)
	_margin.add_theme_constant_override("margin_bottom", 20)
	sc.add_child(_margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_margin.add_child(v)

	var head := HBoxContainer.new()
	var title := Layar.label("Sambungkan ke server", 40)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Layar.ACCENT)
	head.add_child(title)
	btn_later = Layar.button("Nanti saja", 28)
	btn_later.name = "Later"
	btn_later.custom_minimum_size.x = 210
	btn_later.pressed.connect(func() -> void: _close(false))
	head.add_child(btn_later)
	v.add_child(head)
	form = FormServer.new()
	form.saved.connect(func(_url: String) -> void: _close(true))
	v.add_child(form)
	var why := Layar.label(reason, 28)
	why.name = "Reason"
	why.add_theme_color_override("font_color", Layar.YELLOW)
	why.visible = reason != ""
	v.add_child(why)  # di bawah isian: papan ketik HP menutup separuh layar
	if not Api.book.servers.is_empty():
		v.add_child(Layar.label("Atau pilih alamat tersimpan:", 28))
		list_msg = Layar.label("", 28)
		list_msg.visible = false
		v.add_child(list_msg)
		list = Daftar.new(false)
		list.picked.connect(_pick)
		v.add_child(list)
	var help := Layar.label(FormServer.help_text(), 26)
	help.modulate = Layar.DIM
	v.add_child(help)
	preload("res://scripts/keyboard_scroll.gd").attach(sc, v)
	preload("res://scripts/gulir.gd").pasang(sc)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	var side := int(maxf(48.0, (size.x - KOLOM) / 2.0))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)


func _pick(url: String) -> void:
	if form.busy:
		return
	form._set_busy(true)
	list.lock(true)
	var p: Dictionary = await Api.use_server(url)
	form._set_busy(false)
	list.lock(false)
	if p.ok:
		_close(true)
		return
	list_msg.visible = true
	list_msg.text = "%s tidak menjawab. Pilih atau isi alamat lain." % Api.book.label(url)
	list_msg.add_theme_color_override("font_color", Layar.ERR_COL)


func _close(saved: bool) -> void:
	if form.busy:
		return
	finished.emit(saved)
	queue_free()
