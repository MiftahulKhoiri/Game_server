extends Control
## Layar "Sambungkan ke server" (APK 0.87.0). Tampil di launcher sebelum masuk/daftar bila:
##   - belum ada alamat server tersimpan (aplikasi tidak membawa alamat bawaan), atau
##   - alamat tersimpan adalah alamat server Pi lama dan server itu tidak menjawab.
## Pemain mengisi alamat, menekan "Tes server" (GET /healthz, tampil versi server atau galat yang jelas),
## lalu "Simpan". Alamat juga tetap bisa diubah di Pengaturan > Server. Aturan alamat: server_address.gd.

signal finished(saved: bool)

const ServerAddress := preload("res://scripts/server_address.gd")

const BG := Color(0.08, 0.10, 0.14, 0.97)
const PANEL := Color("1f2836")
const ACCENT := Color("f0b429")
const OK_COL := Color("5ccf7a")
const ERR_COL := Color("ff7b6b")
const YELLOW := Color("f0d040")

## Pesan alasan layar ini tampil (dari ServerAddress.connect_reason).
var reason := ""
var url_edit: LineEdit
var status_label: Label
var reason_label: Label
var btn_test: Button
var btn_save: Button
var btn_later: Button
var _tested_url := ""
var _busy := false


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
	var mg := MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		mg.add_theme_constant_override("margin_" + side, 90)
	mg.add_theme_constant_override("margin_top", 24)
	mg.add_theme_constant_override("margin_bottom", 40)
	sc.add_child(mg)
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = PANEL
	box.set_corner_radius_all(18)
	for side in ["left", "right", "top", "bottom"]:
		box.set("content_margin_" + side, 26)
	panel.add_theme_stylebox_override("panel", box)
	mg.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	var title := _label("Sambungkan ke server", 36)
	title.add_theme_color_override("font_color", ACCENT)
	v.add_child(title)
	reason_label = _label(reason, 21)
	reason_label.name = "Reason"
	reason_label.add_theme_color_override("font_color", YELLOW)
	reason_label.visible = reason != ""
	v.add_child(reason_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	url_edit = LineEdit.new()
	url_edit.name = "Url"
	url_edit.placeholder_text = ServerAddress.EXAMPLE_LAN
	url_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
	url_edit.add_theme_font_size_override("font_size", 26)
	url_edit.custom_minimum_size = Vector2(0, 66)
	url_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_edit.text_submitted.connect(func(_t: String) -> void: test())
	url_edit.text_changed.connect(func(_t: String) -> void: _tested_url = "")
	var api := get_node_or_null("/root/Api")
	if api != null:
		url_edit.text = str(api.base_url)
	row.add_child(url_edit)
	btn_test = _button("Tes server", 24)
	btn_test.name = "Test"
	btn_test.custom_minimum_size = Vector2(190, 66)
	btn_test.pressed.connect(test)
	row.add_child(btn_test)
	v.add_child(row)

	status_label = _label("", 21)
	status_label.name = "Status"
	v.add_child(status_label)

	var help := _label("Contoh alamat:\n"
		+ "•  %s  — lewat Tailscale (HP & server di tailnet yang sama)\n" % ServerAddress.EXAMPLE_TAILSCALE
		+ "•  %s  — HP di wifi yang sama dengan server\n" % ServerAddress.EXAMPLE_LAN
		+ "Boleh hanya nama/IP: port 8090 (http) atau 8443 (*.ts.net, https) ditambahkan otomatis.\n"
		+ "Alamat server tampil di PC server dengan perintah  make info", 19)
	help.modulate = Color(1, 1, 1, 0.75)
	v.add_child(help)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	btn_later = _button("Nanti saja", 22)
	btn_later.name = "Later"
	btn_later.tooltip_text = "Tetap bisa memainkan game yang sudah terpasang; alamat bisa diisi di Pengaturan"
	btn_later.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_later.custom_minimum_size = Vector2(0, 66)
	btn_later.pressed.connect(func() -> void: _close(false))
	actions.add_child(btn_later)
	btn_save = _button("Simpan", 26)
	btn_save.name = "Save"
	btn_save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_save.custom_minimum_size = Vector2(0, 66)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("2f7d46")
	sb.set_corner_radius_all(12)
	btn_save.add_theme_stylebox_override("normal", sb)
	btn_save.pressed.connect(save)
	actions.add_child(btn_save)
	v.add_child(actions)


## Tes alamat di kolom (tanpa menyimpan). true bila server game menjawab /healthz.
func test() -> bool:
	if _busy:
		return false
	var norm := ServerAddress.normalize(url_edit.text)
	var url := str(norm.url)
	if url == "":
		_status(str(norm.error), ERR_COL)
		return false
	url_edit.text = url
	_set_busy(true)
	_status("Mengecek %s ..." % url, Color.WHITE)
	var res: Dictionary = await ServerAddress.probe(self, url)
	if not is_inside_tree():
		return false
	_set_busy(false)
	if not res.ok:
		_tested_url = ""
		_status(str(res.error), ERR_COL)
		return false
	_tested_url = url
	_status("Server tersambung: %s  (server v%s). Tekan Simpan." % [url, str(res.version)], OK_COL)
	return true


## Simpan alamat (dites dulu bila belum). Dipakai semua bagian aplikasi lewat Api.base_url + settings.cfg.
func save() -> void:
	if _busy:
		return
	var url := str(ServerAddress.normalize(url_edit.text).url)
	if url == "" or url != _tested_url:
		if not await test():
			return
		url = _tested_url
	var api := get_node_or_null("/root/Api")
	if api != null:
		api.base_url = url
	if GameManager.api.base_url_override != "":
		GameManager.api.base_url_override = url
	var session := get_node_or_null("/root/Session")
	if session != null and session.has_method("save_config"):
		session.save_config()
	_close(true)


func _close(saved: bool) -> void:
	if _busy:
		return
	finished.emit(saved)
	queue_free()


func _set_busy(b: bool) -> void:
	_busy = b
	for btn: Button in [btn_test, btn_save, btn_later]:
		btn.disabled = b


func _status(text: String, col: Color) -> void:
	status_label.text = text
	status_label.add_theme_color_override("font_color", col)


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(text: String, size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_NONE
	return b
