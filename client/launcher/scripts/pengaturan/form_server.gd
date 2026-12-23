extends VBoxContainer
## Isian alamat server + Tes server + Simpan. Dipakai layar Tambah/Ubah alamat (dengan nama) dan layar "Sambungkan ke
## server" saat pertama kali (connect_screen.gd; Simpan = langsung dipakai), jadi aturannya sama.
## Alamat yang sedang dipakai tidak pernah diganti sebelum alamat baru terbukti menjawab.

signal saved(url: String)

const ServerAddress := preload("res://scripts/server_address.gd")
const Layar := preload("res://launcher/scripts/pengaturan/layar.gd")

var name_edit: LineEdit  # null di layar sambung pertama
var url_edit: LineEdit
var status_label: Label
var btn_test: Button
var btn_save: Button
var busy := false
var _old_url := ""
var _tested_url := ""


func _init(with_name := false, old_url := "") -> void:
	_old_url = old_url
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_edit = Layar.edit(ServerAddress.EXAMPLE_LAN, "Url")
	url_edit.max_length = 254
	url_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
	url_edit.text_submitted.connect(func(_t: String) -> void: test())
	url_edit.text_changed.connect(func(_t: String) -> void: _tested_url = "")
	if with_name:
		name_edit = Layar.edit("Boleh kosong, mis. Rumah", "NamaAlamat")
		name_edit.max_length = Api.book.NAME_MAX
		name_edit.text_submitted.connect(func(_t: String) -> void: url_edit.grab_focus())
		var kiri := Layar.field("Nama", name_edit)
		var kanan := Layar.field("Alamat server", url_edit)
		kanan.size_flags_stretch_ratio = 1.7
		add_child(Layar.row([kiri, kanan]))
	else:
		add_child(url_edit)
	status_label = Layar.label("", 28)
	status_label.name = "Status"
	status_label.visible = false
	add_child(status_label)
	btn_test = Layar.button("Tes server")
	btn_test.name = "Test"
	btn_test.pressed.connect(test)
	btn_save = Layar.button("Simpan", 30, Layar.GREEN)
	btn_save.name = "Save"
	btn_save.pressed.connect(save)
	for b: Button in [btn_test, btn_save]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(Layar.row([btn_test, btn_save]))


func _ready() -> void:
	if name_edit == null:
		url_edit.text = GameManager.api.base_url()
	elif _old_url != "":
		url_edit.text = _old_url
		name_edit.text = Api.book.label(_old_url)


static func help_text() -> String:
	return ("Cukup ketik nama atau IP server. Contoh:\n"
		+ "•  %s  (dari mana saja)\n" % ServerAddress.EXAMPLE_TAILSCALE
		+ "•  %s  (wifi yang sama, paling cepat)\n" % ServerAddress.EXAMPLE_LAN
		+ "Alamatnya tampil di PC server dengan perintah  make info")


## Tes alamat di kolom (tanpa menyimpan). true bila server game menjawab.
func test() -> bool:
	if busy:
		return false
	var url := _read_url()
	if url == "":
		return false
	url_edit.release_focus()
	_set_busy(true)
	say("Mengecek %s ..." % url, Color.WHITE)
	var res: Dictionary = await ServerAddress.probe(self, url)
	_set_busy(false)
	if not res.ok:
		_tested_url = ""
		say(str(res.error), Layar.ERR_COL)
		return false
	_tested_url = url
	say("Server tersambung (server v%s, %d ms). Tekan Simpan." % [str(res.version), int(res.ms)], Layar.OK_COL)
	return true


## Layar sambung: tes lalu langsung pakai. Tambah/Ubah: cukup bentuk alamatnya sah (server boleh sedang mati), kecuali
## bila yang diubah adalah alamat yang sedang dipakai: alamat barunya harus menjawab dulu.
func save() -> void:
	if busy:
		return
	var url := _read_url()
	if url == "":
		return
	if name_edit == null:
		if url != _tested_url and not await test():
			return
		await _use(url)
		return
	var nama := name_edit.text
	if _old_url == "":
		if Api.book.find(url) >= 0:
			say("Alamat itu sudah ada di daftar (%s)." % Api.book.label(url), Layar.ERR_COL)
			return
		_finish(url, Api.book.add(url, nama))
		return
	var active: bool = _old_url == Api.base_url and url != _old_url
	if active and url != _tested_url and not await test():
		say(status_label.text + " Alamat lama tetap dipakai.", Layar.ERR_COL)
		return
	var old_name: String = Api.book.label(_old_url)
	var why: String = Api.book.change(_old_url, url, nama)
	if why == "" and active:
		if not await _use(url):
			Api.book.change(url, _old_url, old_name)
		return
	_finish(url, why)


func _use(url: String) -> bool:
	_set_busy(true)
	var p: Dictionary = await Api.use_server(url)
	_set_busy(false)
	_finish(url, "" if p.ok else str(p.error))
	return bool(p.ok)


func _finish(url: String, why: String) -> void:
	if why != "":
		say(why, Layar.ERR_COL)
		return
	say("Tersimpan: %s" % url, Layar.OK_COL)
	saved.emit(url)


func _read_url() -> String:
	var norm := ServerAddress.normalize(url_edit.text)
	if str(norm.url) == "":
		say(str(norm.error), Layar.ERR_COL)
	else:
		url_edit.text = str(norm.url)
	return str(norm.url)


func say(text: String, col: Color) -> void:
	status_label.text = text
	status_label.visible = text != ""
	status_label.add_theme_color_override("font_color", col)


func _set_busy(b: bool) -> void:
	busy = b
	btn_test.disabled = b
	btn_save.disabled = b
