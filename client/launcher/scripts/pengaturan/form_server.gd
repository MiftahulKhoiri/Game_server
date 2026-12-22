extends VBoxContainer
## Isian alamat server + Tes server + Simpan. Dipakai layar Pengaturan > Alamat server dan layar
## "Sambungkan ke server" saat pertama kali (connect_screen.gd), jadi aturannya sama.
## Alamat lama tetap dipakai sampai alamat baru terbukti menjawab dan disimpan.

signal saved(url: String)

const ServerAddress := preload("res://scripts/server_address.gd")
const Layar := preload("res://launcher/scripts/pengaturan/layar.gd")

var url_edit: LineEdit
var status_label: Label
var btn_test: Button
var btn_save: Button
var busy := false
var _tested_url := ""


func _init() -> void:
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_edit = Layar.edit(ServerAddress.EXAMPLE_LAN, "Url")
	url_edit.max_length = 254
	url_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
	url_edit.text_submitted.connect(func(_t: String) -> void: test())
	url_edit.text_changed.connect(func(_t: String) -> void: _tested_url = "")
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
	url_edit.text = GameManager.api.base_url()


static func help_text() -> String:
	return ("Cukup ketik nama atau IP server. Contoh:\n"
		+ "•  %s  (dari mana saja)\n" % ServerAddress.EXAMPLE_TAILSCALE
		+ "•  %s  (wifi yang sama)\n" % ServerAddress.EXAMPLE_LAN
		+ "Alamatnya tampil di PC server dengan perintah  make info")


## Tes alamat di kolom (tanpa menyimpan). true bila server game menjawab /healthz.
func test() -> bool:
	if busy:
		return false
	var norm := ServerAddress.normalize(url_edit.text)
	var url := str(norm.url)
	if url == "":
		say(str(norm.error), Layar.ERR_COL)
		return false
	url_edit.text = url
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
	say("Server tersambung (server v%s). Tekan Simpan." % str(res.version), Layar.OK_COL)
	return true


## Simpan alamat (dites dulu bila belum). Dipakai semua bagian aplikasi lewat Api.base_url + settings.cfg.
func save() -> void:
	if busy:
		return
	var url := str(ServerAddress.normalize(url_edit.text).url)
	if url == "" or url != _tested_url:
		if not await test():
			return
		url = _tested_url
	Api.base_url = url
	if GameManager.api.base_url_override != "":
		GameManager.api.base_url_override = url
	Session.save_config()
	say("Tersimpan. Server tersambung: %s" % url, Layar.OK_COL)
	saved.emit(url)


func say(text: String, col: Color) -> void:
	status_label.text = text
	status_label.visible = text != ""
	status_label.add_theme_color_override("font_color", col)


func _set_busy(b: bool) -> void:
	busy = b
	btn_test.disabled = b
	btn_save.disabled = b
