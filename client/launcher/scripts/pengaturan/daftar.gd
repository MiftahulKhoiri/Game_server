extends "res://launcher/scripts/pengaturan/layar.gd"
## Daftar akun baru. Empat isian dalam dua kolom supaya muat tanpa digulir di layar mendatar.

var name_edit: LineEdit
var email_edit: LineEdit
var pass_edit: LineEdit
var pass2_edit: LineEdit


func title() -> String:
	return "Daftar akun baru"


func build() -> void:
	name_edit = edit("3-20 huruf, angka, atau _", "Nama")
	name_edit.max_length = 20
	email_edit = edit("nama@contoh.com", "Email")
	email_edit.max_length = 254
	email_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	pass_edit = edit("Minimal %d karakter" % MIN_PASSWORD, "Sandi")
	pass2_edit = edit("Ketik sekali lagi", "Sandi2")
	pass2_edit.secret = true
	add_child(row([field("Nama petualang", name_edit), field("Email", email_edit)]))
	add_child(row([field("Kata sandi", secret(pass_edit, [pass2_edit])), field("Ulangi kata sandi", pass2_edit)]))
	add_msg()
	primary = action("Daftar", submit, GREEN, "Daftar")
	add_child(primary)
	chain([name_edit, email_edit, pass_edit, pass2_edit], submit)


func submit() -> void:
	if busy:
		return
	var nm := name_edit.text.strip_edges()
	var em := email_edit.text.strip_edges()
	for why: String in [check_name(nm), check_email(em), check_new_password(pass_edit.text, pass2_edit.text)]:
		if why != "":
			say(why, ERR_COL)
			return
	set_busy(true, "Mendaftar...")
	var res: Dictionary = await Api.register(nm, em, pass_edit.text)
	set_busy(false)
	if not res.ok:
		say(str(res.error), ERR_COL)
		return
	shell.signed_in(res.data, "Akun dibuat")
