extends "res://launcher/scripts/pengaturan/layar.gd"
## Ubah nama dan email akun (POST /v1/players/me/account, server 0.88.0+). Wajib kata sandi saat ini.

var name_edit: LineEdit
var email_edit: LineEdit
var pass_edit: LineEdit
var password_btn: Button
var avatar_btn: Button


func title() -> String:
	return "Edit profil"


func build() -> void:
	name_edit = edit("3-20 huruf, angka, atau _", "Nama")
	name_edit.max_length = 20
	name_edit.text = shell.account_name()
	email_edit = edit("nama@contoh.com", "Email")
	email_edit.max_length = 254
	email_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	email_edit.text = str(shell.account.get("email", ""))
	pass_edit = edit("Wajib diisi", "Sandi")
	add_child(row([field("Nama petualang", name_edit), field("Email", email_edit)]))
	primary = action("Simpan", submit, GREEN, "Simpan")
	primary.size_flags_vertical = Control.SIZE_SHRINK_END
	add_child(row([field("Kata sandi saat ini", secret(pass_edit)), primary]))
	add_msg()
	password_btn = action("Ganti kata sandi", func() -> void: shell.open("password"), CARD, "GantiSandi")
	avatar_btn = action("Pilih avatar", func() -> void: shell.open("avatar"), CARD, "PilihAvatar")
	add_child(row([avatar_btn, password_btn]))
	chain([name_edit, email_edit, pass_edit], submit)


## Data akun baru datang dari server setelah layar dibuka: isi email bila pemain belum mengetik.
func refresh() -> void:
	if email_edit.text == "" and not email_edit.has_focus():
		email_edit.text = str(shell.account.get("email", ""))


func submit() -> void:
	if busy:
		return
	var nm := name_edit.text.strip_edges()
	var em := email_edit.text.strip_edges()
	for why: String in [check_name(nm), check_email(em)]:
		if why != "":
			say(why, ERR_COL)
			return
	if nm == shell.account_name() and em.to_lower() == str(shell.account.get("email", "")):
		say("Belum ada yang diubah.", YELLOW)
		return
	if pass_edit.text == "":
		say("Isi kata sandi saat ini untuk menyimpan.", ERR_COL)
		return
	set_busy(true, "Menyimpan...")
	var res: Dictionary = await Api.update_account(nm, em, pass_edit.text)
	set_busy(false)
	if not res.ok:
		if int(res.status) == 401:
			shell.expire_session()
		elif int(res.status) == 404:
			say("Server ini belum mendukung edit profil. Server perlu diperbarui dulu.", ERR_COL)
		else:
			say(str(res.error), ERR_COL)
		return
	shell.set_account(res.data)
	shell.profile_note = "Profil disimpan."
	shell.back()
