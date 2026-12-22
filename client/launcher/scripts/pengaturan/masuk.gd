extends "res://launcher/scripts/pengaturan/layar.gd"
## Masuk ke akun (nama atau email + kata sandi). Satu akun untuk semua game; kata sandi tidak disimpan di HP.

var name_edit: LineEdit
var pass_edit: LineEdit
var register_btn: Button


func title() -> String:
	return "Masuk"


func build() -> void:
	name_edit = edit("Nama atau email", "Nama")
	name_edit.max_length = 254
	name_edit.text = str(Session.saved_name)
	pass_edit = edit("Kata sandi", "Sandi")
	add_child(row([field("Nama atau email", name_edit), field("Kata sandi", secret(pass_edit))]))
	add_msg()
	primary = action("Masuk", submit, GREEN, "Masuk")
	add_child(primary)
	register_btn = action("Belum punya akun? Daftar", func() -> void: shell.open("register"), CARD, "KeDaftar")
	add_child(register_btn)
	chain([name_edit, pass_edit], submit)
	if shell.login_note != "":
		say(shell.login_note, YELLOW)
		shell.login_note = ""


func submit() -> void:
	if busy:
		return
	var n := name_edit.text.strip_edges()
	if n == "" or pass_edit.text == "":
		say("Isi nama (atau email) dan kata sandi.", ERR_COL)
		return
	set_busy(true, "Masuk...")
	var res: Dictionary = await Api.login(n, pass_edit.text)
	set_busy(false)
	if not res.ok:
		# 401 = nama/email atau kata sandi salah; 429 = terlalu banyak percobaan; 0 = server tidak terjangkau.
		say(str(res.error), ERR_COL)
		return
	shell.signed_in(res.data, "Berhasil masuk")
