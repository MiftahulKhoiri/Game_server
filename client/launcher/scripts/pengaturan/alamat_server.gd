extends "res://launcher/scripts/pengaturan/layar.gd"
## Alamat server (0.89.0): pilih dari daftar tersimpan dengan satu ketukan, tambah, ubah, atau hapus. Berlaku untuk
## semua game. Daftarnya: res://scripts/server_book.gd; pindah alamat & token: Api.use_server.

const Daftar := preload("res://launcher/scripts/pengaturan/daftar_alamat.gd")

var list: Daftar
var add_btn: Button


func title() -> String:
	return "Alamat server"


func build() -> void:
	var hint := label("Ketuk alamat yang mau dipakai.", 28)
	hint.modulate = DIM
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_btn = action("Tambah alamat", func() -> void: _open_form(""), GREEN, "Tambah")
	add_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	add_btn.custom_minimum_size.x = 330
	add_child(row([hint, add_btn]))
	add_msg()
	list = Daftar.new()
	list.picked.connect(pick)
	list.edit_requested.connect(_open_form)
	list.removed.connect(func(why: String) -> void: say(why if why != "" else "Alamat dihapus.", ERR_COL if why != "" else OK_COL))
	add_child(list)
	if shell.server_note != "":
		say(shell.server_note, OK_COL)
		shell.server_note = ""


func _open_form(url: String) -> void:
	if url == "" and Api.book.servers.size() >= Api.book.MAX:
		say("Daftar sudah penuh (%d alamat). Hapus yang tidak dipakai dulu." % Api.book.MAX, ERR_COL)
		return
	shell.edit_url = url
	shell.open("address")


## Pakai alamat ini: dites dulu; bila gagal, alamat lama tetap dipakai.
func pick(url: String) -> void:
	if busy:
		return
	var nama: String = Api.book.label(url)
	var was_in: bool = shell.logged_in()
	set_busy(true, "Menyambung ke %s..." % nama)
	list.lock(true)
	shell.scroll_top()
	var p: Dictionary = await Api.use_server(url)
	set_busy(false)
	if not p.ok:
		list.lock(false)
		say("%s tidak menjawab. Tetap memakai %s." % [nama, Api.book.label(Api.base_url)], ERR_COL)
		return
	list.rebuild()
	say(shell.used_text(url, bool(p.same), was_in), OK_COL if bool(p.same) or shell.logged_in() else YELLOW)
	shell.server_changed()
