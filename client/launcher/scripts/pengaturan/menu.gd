extends "res://launcher/scripts/pengaturan/layar.gd"
## Menu Pengaturan: tiga tujuan dengan tombol besar.

const Avatar := preload("res://launcher/scripts/pengaturan/avatar.gd")

var account_btn: Button
var avatar_pic: TextureRect
var server_btn: Button
var update_btn: Button


func title() -> String:
	return "Pengaturan"


func build() -> void:
	account_btn = _item("Akun", func() -> void: shell.open_account())
	account_btn.name = "Akun"
	avatar_pic = Avatar.picture("", 110)
	var isi := account_btn.get_child(0)
	isi.add_child(avatar_pic)
	isi.move_child(avatar_pic, 0)
	server_btn = _item("Alamat server", func() -> void: shell.open("server"))
	server_btn.name = "Server"
	update_btn = _item("Pembaruan aplikasi", func() -> void: shell.open("update"))
	update_btn.name = "Update"


func refresh() -> void:
	avatar_pic.visible = shell.logged_in()
	avatar_pic.texture = Avatar.texture(shell.avatar())
	if shell.logged_in():
		var nm: String = shell.account_name()
		_fill(account_btn, "Akun", "Masuk sebagai %s" % nm if nm != "" else "Sudah masuk", OK_COL)
	else:
		_fill(account_btn, "Akun", "Belum masuk. Masuk atau daftar di sini", YELLOW)
	var url: String = shell.server_url()
	_fill(server_btn, "Alamat server", url if url != "" else "Belum diatur", DIM if url != "" else ERR_COL)
	_fill(update_btn, "Pembaruan aplikasi", shell.update_summary(), YELLOW if shell.update_available else DIM)


func _item(text: String, cb: Callable) -> Button:
	var b := button("", 34)
	b.custom_minimum_size = Vector2(0, 142)
	b.pressed.connect(cb)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 20)
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	for n in ["Judul", "Ket"]:
		var l := label(text if n == "Judul" else "", 34 if n == "Judul" else 28)
		l.name = n
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(l)
	var go := label(">", 40)
	go.autowrap_mode = TextServer.AUTOWRAP_OFF
	go.modulate = DIM
	h.add_child(go)
	add_child(b)
	return b


func _fill(b: Button, head: String, sub: String, col: Color) -> void:
	(b.find_child("Judul", true, false) as Label).text = head
	var k := b.find_child("Ket", true, false) as Label
	k.text = sub
	k.add_theme_color_override("font_color", col)
