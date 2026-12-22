extends Control
## Kerangka Pengaturan launcher (0.88.0): menu pendek, lalu setiap tujuan satu layar penuh sendiri supaya terbaca
## di HP kecil. Isi tiap layar ada di res://launcher/scripts/pengaturan/:
##   menu.gd           : Akun, Alamat server, Pembaruan aplikasi
##   masuk.gd, daftar.gd, profil.gd, edit_profil.gd, avatar.gd, ganti_sandi.gd : akun (satu akun untuk semua game;
##                       token disimpan Session, kata sandi tidak pernah disimpan)
##   alamat_server.gd  : alamat server (isiannya, form_server.gd, dipakai juga connect_screen.gd)
##   pembaruan.gd      : versi aplikasi, unduh & pasang APK baru
## Kerangka ini menyimpan susunan layar (tombol Kembali / kembali Android mundur satu layar), data akun, info
## pembaruan, dan ruang papan ketik.

signal closed
signal update_state(available: bool)

const Version := preload("res://scripts/version.gd")
const Layar := preload("res://launcher/scripts/pengaturan/layar.gd")
const SCREENS := {
	"menu": preload("res://launcher/scripts/pengaturan/menu.gd"),
	"login": preload("res://launcher/scripts/pengaturan/masuk.gd"),
	"register": preload("res://launcher/scripts/pengaturan/daftar.gd"),
	"profile": preload("res://launcher/scripts/pengaturan/profil.gd"),
	"edit": preload("res://launcher/scripts/pengaturan/edit_profil.gd"),
	"avatar": preload("res://launcher/scripts/pengaturan/avatar.gd"),
	"password": preload("res://launcher/scripts/pengaturan/ganti_sandi.gd"),
	"server": preload("res://launcher/scripts/pengaturan/alamat_server.gd"),
	"update": preload("res://launcher/scripts/pengaturan/pembaruan.gd"),
}
const BG := Color("141a24")
const KOLOM := 1160.0  # lebar isi paling besar; layar 20:9 mendapat ruang kosong di kiri-kanan
const TEPI := 48.0
const KB_MARGIN := 20.0
const SESI_BERAKHIR := "Sesi sudah berakhir. Masuk lagi dengan nama dan kata sandimu."

## Dibuka dari game yang butuh akun (GameManager.exit_to_login): langsung layar Masuk, dan setelah berhasil
## Pengaturan menutup sendiri supaya pemain tinggal menekan MAINKAN.
var for_game := false
var stack: Array[String] = []
var screen: Layar

# Akun: jawaban server terakhir ({id, name, email, created_at, ...}); {} bila belum dimuat.
var account := {}
var account_error := ""
var login_note := ""
var profile_note := ""

# Pembaruan aplikasi
var update_url := ""
var latest := ""
var update_available := false
var update_required := false
var update_failed := false
var checking_update := false

var _scroll: ScrollContainer
var _margin: MarginContainer
var _holder: VBoxContainer
var _kb_spacer: Control
var _kb_px := -1
var _scroll_seq := 0


func _ready() -> void:
	get_tree().quit_on_go_back = false  # tombol kembali Android mundur satu layar, bukan menutup aplikasi
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = BG
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_margin.add_theme_constant_override("margin_top", 20)
	_margin.add_theme_constant_override("margin_bottom", 20)
	_scroll.add_child(_margin)
	_holder = VBoxContainer.new()
	_margin.add_child(_holder)
	_kb_spacer = Control.new()  # ruang papan ketik layar HP supaya isian tidak tertutup
	_holder.add_child(_kb_spacer)
	resized.connect(_fit)
	_fit()
	stack = ["menu"]
	if for_game and not logged_in():
		if Session.login_notice != "":
			login_note = SESI_BERAKHIR
			Session.login_notice = ""
		stack.append("login")
	_show()
	check_update()
	load_account()


func _fit() -> void:
	var side := int(maxf(TEPI, (size.x - KOLOM) / 2.0))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)


# --- Navigasi ------------------------------------------------------------------------------

func open(id: String) -> void:
	if _held():
		return
	stack.append(id)
	_show()


func open_account() -> void:
	open("profile" if logged_in() else "login")


## Mundur satu layar; dari menu menutup Pengaturan. Ditahan selama layar menunggu server / mengunduh.
func back() -> void:
	if _held():
		return
	if stack.size() <= 1:
		close()
		return
	stack.pop_back()
	_show()


func back_to(id: String) -> void:
	while stack.size() > 1 and stack[-1] != id:
		stack.pop_back()
	_show()


func close() -> void:
	if _held():
		return
	get_tree().quit_on_go_back = true
	closed.emit()
	queue_free()


func _held() -> bool:
	return screen != null and screen.busy


func _show() -> void:
	if screen != null:
		_holder.remove_child(screen)
		screen.queue_free()
	screen = SCREENS[stack[-1]].new()
	screen.name = "Layar_" + stack[-1]
	screen.shell = self
	_holder.add_child(screen)
	_holder.move_child(screen, 0)
	_scroll.scroll_vertical = 0
	for e: Node in screen.find_children("*", "LineEdit", true, false):
		(e as LineEdit).focus_entered.connect(_scroll_to_focus)


func _refresh_screen() -> void:
	if screen != null:
		screen.refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()


# --- Akun ----------------------------------------------------------------------------------

func logged_in() -> bool:
	return str(Api.token) != ""


func account_name() -> String:
	return str(account.get("name", Session.saved_name))


## ID avatar akun; "" / tidak dikenal = gambar bawaan.
func avatar() -> String:
	var st: Variant = account.get("state", {})
	return str((st as Dictionary).get("avatar", "")) if st is Dictionary else ""


func server_url() -> String:
	return str(GameManager.api.base_url())


## Muat data akun; sekaligus memastikan token masih berlaku (dicabut dari HP lain / kedaluwarsa -> Masuk lagi).
func load_account() -> void:
	if not logged_in():
		return
	var tok := str(Api.token)
	var res: Dictionary = await Api.get_me()
	if str(Api.token) != tok:
		return  # sudah keluar / ganti akun selama menunggu
	if res.ok:
		set_account(res.data)
	elif int(res.status) == 401:
		expire_session()
	else:
		account_error = str(res.error)
		_refresh_screen()


## Pakai data akun dari server (juga setelah ganti nama): nama tersimpan di HP ikut diperbarui.
func set_account(p: Dictionary) -> void:
	account = p
	account_error = ""
	Session.set_player(p)
	Session.saved_name = str(p.get("name", ""))
	Session.save_config()
	_refresh_screen()


## Simpan sesi dari jawaban daftar/masuk ({"player", "token"}).
func signed_in(data: Dictionary, what: String) -> void:
	Api.token = str(data.get("token", ""))
	Session.offline = false
	Session.login_notice = ""
	account = {}
	set_account(data.get("player", {}) if data.get("player") is Dictionary else {})
	# Progres yang tersimpan saat belum masuk langsung dikirim ke server.
	GameManager._flush_sync.call_deferred()
	profile_note = "%s sebagai %s." % [what, account_name()]
	if for_game:
		GameManager.notice.emit(profile_note + " Tekan MAINKAN untuk mulai.", false)
		close()
		return
	stack = ["menu", "profile"]
	_show()


func signed_out(note: String) -> void:
	_forget("")
	login_note = note
	stack = ["menu", "login"]
	_show()


## Token ditolak server: minta masuk lagi. Nama tetap terisi di layar Masuk.
func expire_session() -> void:
	_forget(account_name())
	if stack.size() > 1 and stack[1] in ["profile", "edit", "avatar", "password"]:
		login_note = SESI_BERAKHIR
		stack = ["menu", "login"]
		_show()
	else:
		_refresh_screen()


func _forget(keep_name: String) -> void:
	Api.token = ""
	Session.saved_name = keep_name
	Session.player = {}
	account = {}
	account_error = ""
	Session.save_config()


# --- Server & pembaruan aplikasi -----------------------------------------------------------

func server_changed() -> void:
	GameManager.refresh_catalog()
	check_update()


func check_update() -> void:
	if checking_update:
		return
	checking_update = true
	update_failed = false
	_refresh_screen()
	var r: Dictionary = await GameManager.api.get_bytes("/v1/version", 6.0)
	checking_update = false
	var d: Variant = JSON.parse_string((r.body as PackedByteArray).get_string_from_utf8()) if r.ok else null
	if d is Dictionary:
		apply_version(d)
	else:
		update_failed = true
		_refresh_screen()


## Bandingkan versi aplikasi dengan jawaban server.
func apply_version(info: Dictionary) -> void:
	update_url = str(info.get("update_url", ""))
	latest = str(info.get("latest_client", "0.0.0"))
	var mine := Version.app_version()
	update_required = Version.compare(mine, str(info.get("min_client", "0.0.0"))) < 0
	update_available = update_required or Version.compare(mine, latest) < 0
	update_state.emit(update_available)
	_refresh_screen()


func update_text() -> String:
	var mine := Version.app_version()
	if checking_update:
		return "Memeriksa pembaruan..."
	if update_failed:
		return "Tidak bisa memeriksa pembaruan (server tidak terjangkau)."
	if update_required:
		return "Aplikasi v%s terlalu lama. WAJIB update ke v%s." % [mine, latest]
	if update_available:
		return "Versi baru tersedia: v%s (terpasang v%s)." % [latest, mine]
	return "Aplikasi sudah versi terbaru (v%s)." % mine


## Satu baris untuk menu.
func update_summary() -> String:
	var p: Array = GameManager.updater.progress_now()
	if not p.is_empty():
		return "Mengunduh v%s... %d%%" % [latest, 100.0 * p[0] / maxf(1.0, p[1])]
	if GameManager.updater.ready_tag != "":
		return "%s siap dipasang" % GameManager.updater.ready_tag
	if update_available:
		return "Ada versi baru: v%s" % latest
	return "Terpasang v%s%s" % [Version.app_version(), "" if checking_update or update_failed else " (terbaru)"]


# --- Papan ketik layar HP ------------------------------------------------------------------

func _process(_delta: float) -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return
	var kb := DisplayServer.virtual_keyboard_get_height()
	if kb == _kb_px:
		return
	_kb_px = kb
	var view := get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	set_keyboard(maxf(0.0, kb / minf(win.x / view.x, win.y / view.y)))


## Tinggi papan ketik dalam satuan viewport (0 = tertutup).
func set_keyboard(h: float) -> void:
	_kb_spacer.custom_minimum_size.y = h
	await _scroll_to_focus()


## Gulirkan isi supaya isian yang diketik berada di atas papan ketik; bila cukup ruang, tombol utamanya juga.
func _scroll_to_focus() -> void:
	_scroll_seq += 1
	var seq := _scroll_seq
	await get_tree().process_frame
	await get_tree().process_frame  # tunggu tata letak (ruang papan ketik) selesai dihitung
	if seq != _scroll_seq:
		return  # fokus dan papan ketik berubah bersamaan: cukup gulir sekali
	var f := get_viewport().gui_get_focus_owner()
	if not (f is LineEdit) or screen == null or not screen.is_ancestor_of(f):
		return
	var limit := size.y - _kb_spacer.custom_minimum_size.y - KB_MARGIN
	var r := f.get_global_rect()
	var bottom := r.end.y
	if screen.primary != null and screen.primary.is_visible_in_tree():
		var pb := screen.primary.get_global_rect().end.y
		if pb > bottom and pb - r.position.y <= limit - KB_MARGIN:
			bottom = pb
	if bottom > limit:
		_scroll.scroll_vertical += int(ceil(bottom - limit))
	elif r.position.y < KB_MARGIN:
		_scroll.scroll_vertical -= int(ceil(KB_MARGIN - r.position.y))
