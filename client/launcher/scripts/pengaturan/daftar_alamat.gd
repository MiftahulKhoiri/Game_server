extends VBoxContainer
## Daftar alamat server tersimpan (0.89.0): satu baris besar per alamat dengan nama, alamat, dan keadaannya sekarang.
## Dipakai layar Pengaturan > Alamat server (dengan Ubah/Hapus) dan layar sambung pertama (hanya pilih).

signal picked(url: String)
signal edit_requested(url: String)
signal removed(why: String)

const Layar := preload("res://launcher/scripts/pengaturan/layar.gd")
const ServerAddress := preload("res://scripts/server_address.gd")

var can_edit := true
var rows := {}  # url -> {"pick", "edit", "remove", "status", "name"}
var _ask := ""  # alamat yang menunggu ketukan kedua untuk dihapus


func _init(p_can_edit := true) -> void:
	can_edit = p_can_edit
	add_theme_constant_override("separation", 12)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	rebuild()


func rebuild() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	rows.clear()
	_ask = ""
	for s: Dictionary in Api.book.servers:
		_add_row(str(s.name), str(s.url))
	check_all()


## Tes semua alamat bersamaan; layar tetap bisa dipakai selama menunggu.
func check_all() -> void:
	for url: String in rows:
		_check(url)


func lock(on: bool) -> void:
	for url: String in rows:
		var r: Dictionary = rows[url]
		r.pick.disabled = on
		if can_edit:
			r.edit.disabled = on
			r.remove.disabled = on or url == Api.base_url


func _add_row(nm: String, url: String) -> void:
	var active := url == Api.base_url
	var b := Layar.button("", 30, Layar.CARD_ON if active else Layar.CARD)
	b.custom_minimum_size = Vector2(0, 112)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void: picked.emit(url))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 16)
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 20
	h.offset_right = -20
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var l_name := _line(nm + ("  (dipakai)" if active else ""), 32)
	if active:
		l_name.add_theme_color_override("font_color", Layar.ACCENT)
	v.add_child(l_name)
	var l_url := _line(url, 26)
	l_url.modulate = Layar.DIM
	v.add_child(l_url)
	var status := _line("Mengecek...", 26)
	status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.size_flags_vertical = Control.SIZE_FILL
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(status)
	var rec := {"pick": b, "status": status, "name": l_name}
	var items: Array = [b]
	if can_edit:
		rec["edit"] = Layar.button("Ubah", 28)
		rec.edit.custom_minimum_size = Vector2(130, 112)
		rec.edit.pressed.connect(func() -> void: edit_requested.emit(url))
		rec["remove"] = Layar.button("Hapus", 28, Layar.RED)
		rec.remove.custom_minimum_size = Vector2(150, 112)
		rec.remove.disabled = active
		rec.remove.pressed.connect(_on_remove.bind(url))
		items.append_array([rec.edit, rec.remove])
	add_child(Layar.row(items, 10))
	rows[url] = rec


static func _line(text: String, size: int) -> Label:
	var l := Layar.label(text, size)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _check(url: String) -> void:
	var rec: Dictionary = rows[url]
	var p: Dictionary = await ServerAddress.probe(self, url)
	if not is_instance_valid(rec.status) or rows.get(url) != rec:
		return
	var known := str(Api.book.entry(url).get("id", ""))
	if not p.ok:
		_status(rec, "Tidak terjangkau", Layar.ERR_COL)
	elif known != "" and str(p.id) != known:
		_status(rec, "Server berbeda", Layar.YELLOW)
	else:
		Api.book.learn(url, str(p.id))
		_status(rec, "Tersambung  %d ms" % int(p.ms), Layar.OK_COL)


func _status(rec: Dictionary, text: String, col: Color) -> void:
	rec.status.text = text
	rec.status.add_theme_color_override("font_color", col)


## Ketukan pertama bertanya, ketukan kedua dalam 3 detik menghapus.
func _on_remove(url: String) -> void:
	if _ask == url:
		var why: String = Api.book.remove(url)
		rebuild()
		removed.emit(why)
		return
	_reset_ask()
	_ask = url
	rows[url].remove.text = "Yakin?"
	await get_tree().create_timer(3.0).timeout
	if _ask == url:
		_reset_ask()


func _reset_ask() -> void:
	if rows.has(_ask):
		rows[_ask].remove.text = "Hapus"
	_ask = ""
