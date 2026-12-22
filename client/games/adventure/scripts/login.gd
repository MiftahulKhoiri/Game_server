extends Control
## Layar awal The Last Dragon (1.5.0):
##   Beranda    : Semua Game, Lanjutkan/Mulai (bila sudah masuk), Pengaturan. Masuk, daftar, dan keluar akun
##                hanya ada di Pengaturan launcher; tanpa sesi tampil satu tombol "Masuk lewat launcher".
##   Pengaturan : status server (centang hijau bila terjangkau), layar (kualitas grafis, kamera,
##                layar menyala) dan suara (NPC, musik, volume). Alamat server dan pembaruan aplikasi (APK)
##                juga diatur di Pengaturan launcher, berlaku untuk semua game.
## Seluruh antarmuka dibuat lewat kode agar mudah ditinjau di Pull Request.

const Version = preload("res://scripts/version.gd")
const JudulLatar = preload("res://games/adventure/scripts/judul_latar.gd")
const PengaturanUmum = preload("res://games/adventure/scripts/pengaturan_umum.gd")
const JUDUL_GAMBAR := "res://games/adventure/assets/ui/judul.jpg"  # gambar judul The Last Dragon 16:9 (1672x941); bila tidak ada, dipakai diorama 3D
const JUDUL_BAYANG := 170.0  # tinggi bayangan gelap di bawah gambar judul layar penuh (tempat tombol)
## Layar mendatar (v0.68.0): isi halaman di kolom tengah selebar ini (Beranda lebih lebar: tombol berjajar).
const KOLOM_ISI := 820.0
const KOLOM_HOME := 1180.0
const TEPI := Color("382e2c")  # warna tepi bawah gambar judul
const WORLD_SCENE := "res://games/adventure/scenes/world3d.tscn"
const GREEN := Color("8fe388")
const RED := Color("ff6b6b")
const YELLOW := Color("f0d040")

var _latar: SubViewportContainer  # diorama 3D di belakang Beranda (hanya bila gambar judul tidak ada)
var _judul_gambar := false
var _dim: ColorRect                # menggelapkan diorama di halaman Pengaturan
var _scroll: ScrollContainer
var _margin: MarginContainer
var _box: VBoxContainer
var _pages := {}
var _page := "home"

# Beranda
var _btn_continue: Button
var _btn_masuk: Button  # hanya tampil bila tidak ada sesi: kembali ke launcher (layar Masuk)
var _btn_settings: Button
var _home_status: Label

var home_footer: Label

# Pengaturan
var _server_msg: Label
var _server_row: HBoxContainer  # ringkasan setelah server terjangkau
var _server_label: Label
var _update_status: Label
var _version_label: Label

var _server_ok := false
var _testing := false
var _update_required := false
var _busy := false


## Lingkaran hijau bertanda centang (digambar sendiri, tidak bergantung pada huruf/font).
class CheckMark extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(56, 56)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _draw() -> void:
		var c := size / 2.0
		draw_circle(c, 26.0, Color("2e9e4f"))
		draw_polyline(PackedVector2Array([c + Vector2(-12, 1), c + Vector2(-3, 11), c + Vector2(13, -10)]),
				Color.WHITE, 5.0, true)


func _ready() -> void:
	Patcher.confirm.call_deferred()  # tanda: patch (bila ada) berhasil sampai layar masuk
	var bg := ColorRect.new()
	bg.color = Color("1b2a1f")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists(JUDUL_GAMBAR):
		_pasang_gambar_judul(bg)
	else:
		_latar = JudulLatar.new()
		add_child(_latar)
		_latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim = ColorRect.new()
	_dim.color = Color(0.03, 0.04, 0.08, 0.82)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_scroll = ScrollContainer.new()  # layar kecil: isi bisa digulir
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 20)
	_scroll.add_child(margin)
	_margin = margin
	get_viewport().size_changed.connect(_atur_kolom)

	_box = VBoxContainer.new()
	_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(_box)

	_build_home()
	_build_settings()

	_show_page("home")
	_test_server()


func _exit_tree() -> void:
	if is_inside_tree():
		get_tree().quit_on_go_back = true


## Tombol kembali Android: dari Pengaturan kembali ke Beranda. Di Beranda: kembali ke launcher platform
## multi-game (v0.84.0) bila ada, selain itu keluar dari aplikasi seperti dulu.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if _page != "home":
		_show_page("home")
	elif _platform() != null:
		_platform().exit_to_launcher()


## Launcher platform multi-game (autoload GameManager); null di APK lama tanpa platform.
func _platform() -> Node:
	return get_node_or_null("/root/GameManager")


# --- Membangun halaman -------------------------------------------------------------------

func _new_page(id: String, title: String) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.add_theme_constant_override("separation", 18)
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.visible = false
	if title != "":
		var t := _make_label(title, 46)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(t)
	_box.add_child(p)
	_pages[id] = p
	return p


func _add_back(p: VBoxContainer) -> void:
	var back := _make_button("Kembali")
	back.pressed.connect(func() -> void: _show_page("home"))
	p.add_child(back)


func _make_status() -> Label:
	var l := _make_label("", 24)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _filler() -> Control:
	var f := Control.new()
	f.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return f


func _build_home() -> void:
	var p := _new_page("home", "")
	p.add_theme_constant_override("separation", 6 if _judul_gambar else 12)
	if _judul_gambar:
		p.add_child(_filler())  # gambar judul memenuhi layar; tombol di bagian bawah, di atas bayangan gelap
	else:
		var top := Control.new()
		top.custom_minimum_size = Vector2(0, 24)
		p.add_child(top)
		p.add_child(_title_label("PETUALANGAN", 78, 14))
		p.add_child(_ribbon("MEMBERANTAS MONSTER"))
		p.add_child(_filler())  # diorama 3D tampil di ruang ini

	# Layar mendatar: tombol Beranda berjajar dalam satu baris di bawah gambar judul.
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 16)
	p.add_child(baris)
	_btn_continue = _make_button("Lanjutkan petualangan")
	_btn_continue.pressed.connect(_on_continue)
	_btn_masuk = _make_button("Masuk lewat launcher")
	_btn_masuk.pressed.connect(_to_launcher_login)
	_btn_settings = _make_button("Pengaturan")
	_btn_settings.pressed.connect(func() -> void: _show_page("settings"))
	var home_buttons: Array[Button] = [_btn_continue, _btn_masuk, _btn_settings]
	if _platform() != null:
		# Platform multi-game (v0.84.0): kembali ke daftar semua game.
		var b_games := _make_button("Semua Game")
		b_games.pressed.connect(func() -> void: _platform().exit_to_launcher())
		home_buttons.insert(0, b_games)
	for b: Button in home_buttons:
		_style_home_button(b)
		b.custom_minimum_size = Vector2(0, 64 if _judul_gambar else 78)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		baris.add_child(b)
	for b: Button in [_btn_continue, _btn_masuk]:
		b.size_flags_stretch_ratio = 1.8  # teksnya panjang
	_refresh_session()

	_home_status = _make_status()
	_home_status.add_theme_color_override("font_outline_color", Color("1a0d05"))
	_home_status.add_theme_constant_override("outline_size", 6)
	# Gambar layar penuh: status server dan versi satu baris kecil di dasar layar, supaya tombol
	# serendah mungkin dan kartu wilayah di gambar tetap terlihat.
	var kaki := HBoxContainer.new()
	kaki.add_theme_constant_override("separation", 24)
	kaki.alignment = BoxContainer.ALIGNMENT_CENTER
	if _judul_gambar:
		_home_status.add_theme_font_size_override("font_size", 18)
		_home_status.autowrap_mode = TextServer.AUTOWRAP_OFF
		kaki.add_child(_home_status)
		p.add_child(kaki)
	else:
		p.add_child(_home_status)
	# Kaki beranda (roadmap no. 201): versi aplikasi dan petunjuk singkat.
	if not _judul_gambar:
		p.add_child(_filler())
	var foot := _make_label("Versi %s" % str(ProjectSettings.get_setting("application/config/version", "")), 20)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.modulate = Color(1, 1, 1, 0.7)
	foot.add_theme_color_override("font_outline_color", Color("1a0d05"))
	foot.add_theme_constant_override("outline_size", 6)
	home_footer = foot
	if _judul_gambar:
		foot.add_theme_font_size_override("font_size", 20)
		foot.modulate = Color.WHITE
		kaki.add_child(foot)
	else:
		p.add_child(foot)


## Gambar judul memenuhi seluruh layar (v0.68.1): diperbesar sampai menutup layar (tepi yang lebih dari 16:9
## terpotong sedikit di atas-bawah), lalu bagian bawahnya digelapkan supaya tombol tetap terbaca.
func _pasang_gambar_judul(bg: ColorRect) -> void:
	_judul_gambar = true
	bg.color = TEPI
	var img := TextureRect.new()
	img.texture = load(JUDUL_GAMBAR) as Texture2D
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(img)
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pudar := Gradient.new()  # bawah layar: dari bening ke gelap di belakang tombol
	pudar.set_color(0, Color(0.06, 0.04, 0.03, 0.0))
	pudar.set_color(1, Color(0.06, 0.04, 0.03, 0.88))
	var gp := GradientTexture2D.new()
	gp.gradient = pudar
	gp.fill_from = Vector2(0, 0)
	gp.fill_to = Vector2(0, 1)
	var bawah := TextureRect.new()
	bawah.texture = gp
	bawah.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bawah.stretch_mode = TextureRect.STRETCH_SCALE
	bawah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bawah)
	bawah.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bawah.offset_top = -JUDUL_BAYANG


## Judul emas bertepi cokelat tua dengan bayangan, ala logo RPG.
func _title_label(text: String, size: int, outline: int) -> Label:
	var l := _make_label(text, size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color("ffc933"))
	l.add_theme_color_override("font_outline_color", Color("4a2308"))
	l.add_theme_constant_override("outline_size", outline)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 8)
	return l


## Pita merah bertepi emas berisi teks krem.
func _ribbon(text: String) -> Control:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("b3202a")
	sb.border_color = Color("e8b53a")
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 8
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l := _make_label(text, 36)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color("fff1d0"))
	l.add_theme_color_override("font_outline_color", Color("4a0d12"))
	l.add_theme_constant_override("outline_size", 6)
	pc.add_child(l)
	return pc


## Tombol Beranda: kayu gelap berbingkai emas, supaya serasi dengan judul.
func _style_home_button(b: Button) -> void:
	for state: String in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.17, 0.09, 0.05, 0.88)
		if state == "pressed":
			sb.bg_color = Color(0.32, 0.15, 0.08, 0.95)
		elif state == "hover":
			sb.bg_color = Color(0.24, 0.12, 0.07, 0.92)
		sb.border_color = Color("e8b53a")
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(14)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", Color("ffe9b0"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color("ffc933"))


func _build_settings() -> void:
	var p := _new_page("settings", "Pengaturan")

	_server_msg = _make_status()
	p.add_child(_server_msg)

	_server_row = HBoxContainer.new()
	_server_row.add_theme_constant_override("separation", 16)
	_server_row.visible = false
	_server_row.add_child(CheckMark.new())
	_server_label = _make_label("", 24)
	_server_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_server_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_server_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_server_row.add_child(_server_label)
	p.add_child(_server_row)
	var note := _make_label("Akun, alamat server, dan pembaruan aplikasi diatur di Pengaturan launcher (halaman utama aplikasi).", 20)
	note.name = "LauncherNote"
	note.modulate = Color(1, 1, 1, 0.7)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(note)

	p.add_child(PengaturanUmum.new())   # layar (grafis, kamera) dan suara
	p.add_child(_filler())

	# Pembaruan APK (paling bawah)
	var update_box := VBoxContainer.new()
	update_box.add_theme_constant_override("separation", 12)
	p.add_child(update_box)
	_update_status = _make_status()
	_update_status.visible = false
	update_box.add_child(_update_status)
	_version_label = _make_label("Aplikasi " + Version.app_label() + Patcher.suffix(), 22)
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_version_label.modulate = Color(1, 1, 1, 0.65)
	update_box.add_child(_version_label)

	_add_back(p)


# --- Halaman -----------------------------------------------------------------------------

## Lebar kolom isi di tengah layar mendatar: tepi kiri-kanan diberi ruang supaya isian tidak memanjang selebar layar.
func _atur_kolom() -> void:
	if _margin == null:
		return
	var w := get_viewport().get_visible_rect().size.x
	var kol := KOLOM_HOME if _page == "home" else KOLOM_ISI
	var side := int(maxf(36.0, (w - kol) / 2.0))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)


func _show_page(id: String) -> void:
	_page = id
	_atur_kolom()
	if _dim != null:
		_dim.visible = id != "home"
		if _latar != null:
			_latar.set_aktif(id == "home")
	for k: String in _pages:
		(_pages[k] as Control).visible = (k == id)
	_scroll.scroll_vertical = 0
	if is_inside_tree():
		get_tree().quit_on_go_back = id == "home" and _platform() == null


## Tanpa sesi: satu tombol ke launcher. Dengan sesi: Lanjutkan (atau Mulai untuk pemain yang belum pernah main).
func _refresh_session(baru := false) -> void:
	var ada := Api.token != ""
	_btn_continue.visible = ada
	_btn_masuk.visible = not ada
	var kata := "Mulai" if baru else "Lanjutkan"
	_btn_continue.text = "%s sebagai %s" % [kata, Session.saved_name] if Session.saved_name != "" else kata + " petualangan"


## Kembali ke launcher untuk masuk/daftar. Launcher 0.88.0+ langsung membuka layar Masuk; launcher lama
## (0.85-0.87) hanya kembali ke daftar game, jadi pesannya menyebut Pengaturan.
func _to_launcher_login() -> void:
	var p := _platform()
	if p == null:
		_home_msg("Buka aplikasi Game server untuk masuk.", RED)
	elif p.has_method("exit_to_login"):
		p.exit_to_login()
	else:
		p.exit_to_launcher()


func _need_login_msg() -> String:
	var p := _platform()
	if p != null and p.has_method("exit_to_login"):
		return "Kamu belum masuk. Tekan \"Masuk lewat launcher\"."
	return "Kamu belum masuk. Masuk dulu di Pengaturan launcher, lalu buka game ini lagi."


## Mulai/Lanjutkan hanya bila server terjangkau dan aplikasi tidak kedaluwarsa.
func _gate() -> bool:
	if _testing:
		_home_msg("Mengecek server... coba lagi sebentar.", Color.WHITE)
		return false
	if not _server_ok:
		_home_msg("Server belum terhubung. Cek alamat server di Pengaturan launcher.", RED)
		return false
	if _update_required:
		_home_msg("Aplikasi terlalu lama. Update lewat Pengaturan launcher.", RED)
		return false
	return true


func _home_msg(text: String, color: Color) -> void:
	_home_status.text = text
	if _judul_gambar:  # pesan yang butuh tindakan ditulis besar; versi & alamat server mengalah
		var penting := color == RED or color == YELLOW
		_home_status.add_theme_font_size_override("font_size", 26 if penting else 20)
		var alas := StyleBoxFlat.new()  # alas gelap: pesan tetap terbaca di atas gambar judul
		alas.bg_color = Color(0.05, 0.03, 0.02, 0.85)
		alas.set_corner_radius_all(10)
		alas.content_margin_left = 18
		alas.content_margin_right = 18
		_home_status.add_theme_stylebox_override("normal", alas)
		if home_footer != null:
			home_footer.add_theme_stylebox_override("normal", alas)
			home_footer.visible = not penting
	_home_status.modulate = color


# --- Server ------------------------------------------------------------------------------

## Tes server (otomatis saat dibuka) memakai alamat dari Pengaturan launcher. Bila terjangkau, tanda
## centang hijau tampil dan info pembaruan diperbarui.
func _test_server() -> void:
	if _testing:
		return
	_testing = true
	_server_msg.visible = true
	_server_msg.text = "Mengecek server..."
	_server_msg.modulate = Color.WHITE
	_home_msg("Mengecek server...", Color.WHITE)
	var res: Dictionary = await Api.version_info()
	_testing = false
	if not res.ok:
		_set_server_ok(false)
		_server_msg.text = "Server tidak terjangkau: %s\nCek alamat server di Pengaturan launcher." % str(res.error)
		_server_msg.modulate = RED
		_home_msg("Server belum terhubung. Cek alamat server di Pengaturan launcher.", RED)
		return
	var info: Dictionary = res.data
	Session.save_config()  # alamat yang terbukti benar dipakai lagi lain kali
	_server_label.text = "Server tersambung\n%s  |  v%s" % [Api.base_url, str(info.get("server", "?"))]
	_set_server_ok(true)
	_apply_version_info(info)
	if not _update_required:
		await _check_session()


## Pastikan sesi tersimpan masih berlaku sebelum pemain menekan Lanjutkan; kedaluwarsa (401) -> minta masuk.
func _check_session() -> void:
	if Api.token == "":
		if Session.login_notice != "":  # dikeluarkan dari dunia: sesi kedaluwarsa (roadmap no. 223)
			_home_msg(Session.login_notice, RED)
		else:
			_home_msg(_need_login_msg(), YELLOW)
		return
	Session.login_notice = ""
	var res: Dictionary = await Api.get_me()
	if _busy or Api.token == "":
		return  # pemain sudah menekan Lanjutkan, hasilnya ditangani di sana
	if res.ok:
		Session.set_player(res.data)
		Session.save_config()
		var st: Dictionary = Session.player.state
		_refresh_session(int(st.level) == 1 and int(st.xp) == 0 and int(st.story) == 0)
		_home_msg("Server tersambung", GREEN)
	elif int(res.status) == 401:
		_session_ended()
	else:
		_home_msg(str(res.error), RED)


func _set_server_ok(ok: bool) -> void:
	_server_ok = ok
	_server_msg.visible = not ok
	_server_row.visible = ok


# --- Pembaruan ---------------------------------------------------------------------------

## Bandingkan versi aplikasi dengan jawaban server: ajak update bila ada versi baru dan kunci
## Lanjutkan bila versi aplikasi di bawah batas minimum. Tanpa pembaruan, hanya versi yang tampil.
func _apply_version_info(info: Dictionary) -> void:
	var mine := Version.app_version()
	var min_client := str(info.get("min_client", "0.0.0"))
	var latest := str(info.get("latest_client", "0.0.0"))
	_update_required = false
	_btn_settings.text = "Pengaturan"
	if Version.compare(mine, min_client) < 0:
		_require_update("Aplikasimu v%s terlalu lama. Wajib update ke v%s atau lebih baru." % [mine, latest])
	elif Version.compare(mine, latest) < 0:
		_show_update_msg("Versi baru tersedia: v%s (kamu v%s). Perbarui lewat Pengaturan launcher." % [latest, mine], YELLOW)
	else:
		_update_status.visible = false


func _show_update_msg(text: String, color: Color) -> void:
	_update_status.text = text
	_update_status.modulate = color
	_update_status.visible = text != ""


func _require_update(message: String) -> void:
	_update_required = true
	_show_update_msg(message + " Perbarui lewat Pengaturan launcher.", RED)
	_home_msg("Aplikasi terlalu lama. Update lewat Pengaturan launcher.", RED)


# --- Mulai / Lanjutkan ---------------------------------------------------------------------

func _on_continue() -> void:
	if not _gate():
		return
	_set_busy(true, "Menghubungkan...")
	var res: Dictionary = await Api.get_me()
	if not res.ok:
		_set_busy(false, "")
		if res.status == 426:
			_require_update(str(res.error))
		elif res.status == 401:
			_session_ended()
		else:
			_home_msg(str(res.error), RED)
		return
	Session.offline = false
	Session.set_player(res.data)
	Session.save_config()
	get_tree().change_scene_to_file(WORLD_SCENE)


## Token ditolak server. Nama tetap diingat (Session.saved_name) supaya sudah terisi di layar Masuk launcher.
func _session_ended() -> void:
	Api.token = ""
	Session.player = {}
	Session.save_config()
	Session.login_notice = "Sesi sudah berakhir. Silakan masuk lagi lewat launcher."
	_refresh_session()
	_home_msg(Session.login_notice, RED)


func _set_busy(busy: bool, message: String) -> void:
	_busy = busy
	_btn_continue.disabled = busy
	_home_msg(message, Color.WHITE)


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 30)
	button.custom_minimum_size = Vector2(0, 90)
	return button
