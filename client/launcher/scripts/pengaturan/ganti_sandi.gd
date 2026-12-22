extends "res://launcher/scripts/pengaturan/layar.gd"
## Ganti kata sandi (POST /v1/players/me/password). Perangkat lain harus masuk lagi.

var old_edit: LineEdit
var new_edit: LineEdit
var new2_edit: LineEdit


func title() -> String:
	return "Ganti kata sandi"


func build() -> void:
	old_edit = edit("Kata sandi yang sekarang", "Lama")
	new_edit = edit("Minimal %d karakter" % MIN_PASSWORD, "Baru")
	new2_edit = edit("Ketik sekali lagi", "Baru2")
	new2_edit.secret = true
	var note := label("Perangkat lain yang memakai akun ini harus masuk lagi.", 28)
	note.modulate = DIM
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.size_flags_vertical = Control.SIZE_SHRINK_END
	add_child(row([field("Kata sandi saat ini", secret(old_edit)), note]))
	add_child(row([field("Kata sandi baru", secret(new_edit, [new2_edit])), field("Ulangi kata sandi baru", new2_edit)]))
	add_msg()
	primary = action("Simpan kata sandi", submit, GREEN, "Simpan")
	add_child(primary)
	chain([old_edit, new_edit, new2_edit], submit)


func submit() -> void:
	if busy:
		return
	if old_edit.text == "":
		say("Isi kata sandi saat ini.", ERR_COL)
		return
	var why := check_new_password(new_edit.text, new2_edit.text)
	if why != "":
		say(why, ERR_COL)
		return
	set_busy(true, "Menyimpan...")
	var res: Dictionary = await Api.change_password(old_edit.text, new_edit.text)
	set_busy(false)
	if not res.ok:
		say(str(res.error), ERR_COL)
		return
	shell.profile_note = "Kata sandi diganti."
	shell.back_to("profile")
