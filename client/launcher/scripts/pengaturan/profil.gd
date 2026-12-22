extends "res://launcher/scripts/pengaturan/layar.gd"
## Profil akun: nama, email, tanggal bergabung, keadaan server & sinkron progres. Dari sini: Edit profil, Keluar.

const BULAN := ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September",
	"Oktober", "November", "Desember"]

const Avatar := preload("res://launcher/scripts/pengaturan/avatar.gd")

var avatar_pic: TextureRect
var values := {}  # judul -> Label
var edit_btn: Button
var logout_btn: Button
var _confirm := false


func title() -> String:
	return "Profil"


func build() -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", box(Color("1f2836"), 28))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 36)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	avatar_pic = Avatar.picture(shell.avatar(), 230)
	card.add_child(row([avatar_pic, grid], 32))
	for k: String in ["Nama", "Email", "Bergabung", "Server", "Progres"]:
		var h := label(k, 30)
		h.autowrap_mode = TextServer.AUTOWRAP_OFF
		h.modulate = DIM
		grid.add_child(h)
		var l := label("", 30)
		l.name = k
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(l)
		values[k] = l
	add_child(card)
	add_msg()
	edit_btn = action("Edit profil", func() -> void: shell.open("edit"), GREEN, "Edit")
	logout_btn = action("Keluar", _ask_logout, RED, "Keluar")
	add_child(row([edit_btn, logout_btn]))
	if shell.profile_note != "":
		say(shell.profile_note, OK_COL)
		shell.profile_note = ""


func refresh() -> void:
	var a: Dictionary = shell.account
	values.Nama.text = shell.account_name()
	avatar_pic.texture = Avatar.texture(shell.avatar())
	var loading: bool = a.is_empty() and shell.account_error == ""
	values.Email.text = str(a.get("email", "")) if str(a.get("email", "")) != "" else ("Memuat..." if loading else "-")
	values.Bergabung.text = tanggal(str(a.get("created_at", ""))) if a.has("created_at") else ("Memuat..." if loading else "-")
	var srv: Label = values.Server
	if shell.account_error != "":
		srv.text = "Tidak terjangkau"
		srv.add_theme_color_override("font_color", ERR_COL)
	else:
		srv.text = "Menghubungi..." if loading else "Tersambung"
		srv.add_theme_color_override("font_color", Color.WHITE if loading else OK_COL)
	var n: int = GameManager.sync_pending_count()
	values.Progres.text = "Tersimpan di server" if n == 0 else "%d game menunggu dikirim ke server" % n


## Waktu server (UTC, RFC 3339) -> "22 Desember 2026" menurut zona waktu HP. "-" bila tidak terbaca.
static func tanggal(iso: String) -> String:
	if iso.length() < 19:
		return "-"
	var unix := Time.get_unix_time_from_datetime_string(iso.substr(0, 19))
	if unix <= 0:
		return "-"
	var d := Time.get_datetime_dict_from_unix_time(unix + int(Time.get_time_zone_from_system().bias) * 60)
	return "%d %s %d" % [d.day, BULAN[d.month - 1], d.year]


## Ketukan pertama bertanya, ketukan kedua dalam 3 detik benar-benar keluar.
func _ask_logout() -> void:
	if _confirm:
		logout()
		return
	_confirm = true
	logout_btn.text = "Yakin? Ketuk lagi"
	await get_tree().create_timer(3.0).timeout
	_confirm = false
	logout_btn.text = "Keluar"


func logout() -> void:
	if busy:
		return
	set_busy(true, "Keluar...")
	await Api.logout()  # gagal terhubung pun tidak apa: token di HP tetap dihapus
	set_busy(false)
	shell.signed_out("Kamu sudah keluar. Progres tetap tersimpan di server.")
