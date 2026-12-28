extends Control
## Layar awal The Last Dragon (2.0.0, offline):
##   Beranda    : Semua Game, Lanjutkan/Mulai, Main sebagai tamu / Masuk lewat launcher (tanpa akun), Pengaturan.
##                Permainan berjalan di HP; server hanya dipakai untuk mengambil progres lama dan mencadangkan.
##   Pengaturan : simpanan (status, cadangkan sekarang, arsip), status server, layar, dan suara. Masuk, daftar,
##                alamat server, dan pembaruan aplikasi (APK) ada di Pengaturan launcher.
## Seluruh antarmuka dibuat lewat kode agar mudah ditinjau di Pull Request.

const Muat = preload("res://games/the_last_dragon_2/scripts/visual/muat.gd")
const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const Version = preload("res://scripts/version.gd")
const JudulLatar = preload("res://games/the_last_dragon_2/scripts/judul_latar.gd")
const Sambung := preload("res://games/the_last_dragon_2/scripts/lokal/sambung.gd")
const Simpanan := preload("res://games/the_last_dragon_2/scripts/lokal/simpanan.gd")
const Pilihan := preload("res://games/the_last_dragon_2/scripts/lokal/pilihan.gd")
const PengaturanUmum = preload("res://games/the_last_dragon_2/scripts/pengaturan_umum.gd")
const JUDUL_GAMBAR := "res://games/the_last_dragon_2/assets/ui/judul.jpg"  # gambar judul The Last Dragon 16:9 (1672x941); bila tidak ada, dipakai diorama 3D
const JUDUL_BAYANG := 170.0  # tinggi bayangan gelap di bawah gambar judul layar penuh (tempat tombol)
## Layar mendatar (v0.68.0): isi halaman di kolom tengah selebar ini (Beranda lebih lebar: tombol berjajar).
const KOLOM_ISI := 820.0
const KOLOM_HOME := 1180.0
const TEPI := Color("382e2c")  # warna tepi bawah gambar judul
const WORLD_SCENE := "res://games/the_last_dragon_2/scenes/world3d.tscn"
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
var _btn_tamu: Button   # tanpa sesi: main tanpa akun
var _btn_settings: Button
var _home_status: Label

var home_footer: Label

# Pengaturan
var _simpan_status: Label
var _btn_cadang: Button
var _btn_arsip: Button
var _server_msg: Label
var _server_row: HBoxContainer  # ringkasan setelah server terjangkau
var _server_label: Label
var _update_status: Label
var _version_label: Label

var _server_ok := false
var _testing := false
var _update_required := false
var _busy := false
var _sb: Node        # Sambung (/root/TldLokal)
var _hasil_pilih := ""  # "", "kosong", "rusak", "versi": keadaan simpanan slot beranda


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
	theme = Tema.tema()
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
	_mulai()


## Sambungan dibuat satu bingkai kemudian: /root masih sibuk memasang adegan ini saat _ready.
func _mulai() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_sb = Sambung.pastikan()
	_sb.tutup()  # kembali dari dunia ke Beranda
	_sb.status_berubah.connect(_tampilkan_status)
	_muat_beranda()
	_test_server()


## Pilih slot untuk tombol Lanjutkan dan tampilkan keadaan simpanannya.
func _muat_beranda(baru := false) -> void:
	_hasil_pilih = _sb.pilih(_sb.slot_beranda())
	_refresh_session(baru)
	_tampilkan_status()


func _ada_simpanan() -> bool:
	return _sb != null and not _sb.data.is_empty()


func _tampilkan_status() -> void:
	if _sb == null or _sb.aktif or not is_inside_tree():
		return
	var t: String = _sb.teks_status()
	_simpan_status.text = t if t != "" else "Belum ada petualangan di HP ini."
	_btn_cadang.visible = Api.token != "" and _ada_simpanan()
	_btn_arsip.visible = _ada_simpanan()
	if t == "" or _busy:
		return
	var masalah: bool = _sb.galat_simpan != "" or not _sb.konflik.is_empty()
	_home_msg(t, YELLOW if masalah else GREEN)


func _exit_tree() -> void:
	if is_inside_tree():
		get_tree().quit_on_go_back = true


## Tombol kembali Android: dari Pengaturan kembali ke Beranda. Di Beranda: kembali ke launcher platform
## multi-game (v0.84.0) bila ada, selain itu keluar dari aplikasi seperti dulu.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	var tanya := get_node_or_null("Pilihan")
	if tanya != null:
		tanya.batal()
	elif _page != "home":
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
		p.add_child(_filler())
	else:
		var top := Control.new()
		top.custom_minimum_size = Vector2(0, 24)
		p.add_child(top)
		p.add_child(_title_label("PETUALANGAN", 78, 14))
		p.add_child(_ribbon("MEMBERANTAS MONSTER"))
		p.add_child(_filler())  # diorama 3D tampil di ruang ini

	# 3.0.0: gambar judul utuh di kiri, tombol tersusun di lajur kanan supaya tidak menutupi gambar.
	var baris: BoxContainer = VBoxContainer.new() if _judul_gambar else HBoxContainer.new()
	baris.add_theme_constant_override("separation", 12 if _judul_gambar else 16)
	p.add_child(baris)
	_btn_continue = _make_button("Lanjutkan petualangan")
	_btn_continue.pressed.connect(_on_continue)
	_btn_masuk = _make_button("Masuk lewat launcher")
	_btn_masuk.pressed.connect(_to_launcher_login)
	_btn_tamu = _make_button("Main sebagai tamu")
	_btn_tamu.pressed.connect(_on_tamu)
	_btn_settings = _make_button("Pengaturan")
	_btn_settings.pressed.connect(func() -> void: _show_page("settings"))
	var home_buttons: Array[Button] = [_btn_continue, _btn_tamu, _btn_masuk, _btn_settings]
	if _platform() != null:
		# Platform multi-game (v0.84.0): kembali ke daftar semua game.
		var b_games := _make_button("Semua Game")
		b_games.pressed.connect(func() -> void: _platform().exit_to_launcher())
		home_buttons.insert(0, b_games)
	for b: Button in home_buttons:
		_style_home_button(b)
		b.custom_minimum_size = Vector2(0, 66 if _judul_gambar else 78)
		if _judul_gambar:
			b.add_theme_font_size_override("font_size", 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		baris.add_child(b)
	for b: Button in [_btn_continue, _btn_tamu, _btn_masuk]:
		b.size_flags_stretch_ratio = 1.6  # teksnya panjang
	_refresh_session()

	_home_status = _make_status()
	_home_status.add_theme_color_override("font_outline_color", Color("1a0d05"))
	_home_status.add_theme_constant_override("outline_size", 6)
	# Gambar layar penuh: status server dan versi satu baris kecil di dasar layar, supaya tombol
	# serendah mungkin dan kartu wilayah di gambar tetap terlihat.
	var kaki := VBoxContainer.new()
	kaki.add_theme_constant_override("separation", 4)
	kaki.alignment = BoxContainer.ALIGNMENT_CENTER
	if _judul_gambar:
		_home_status.add_theme_font_size_override("font_size", 18)
		_home_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p.add_child(_filler())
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


const LAJUR := 296.0  # lebar lajur tombol di kanan gambar judul


## Gambar judul 16:9 tampil utuh di kiri; sisa layar di kanan menjadi lajur tombol berlatar dinding batu.
func _pasang_gambar_judul(bg: ColorRect) -> void:
	_judul_gambar = true
	bg.color = TEPI
	Tema.latar(self)
	var img := TextureRect.new()
	img.texture = load(JUDUL_GAMBAR) as Texture2D
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(img)
	var tepi := TextureRect.new()  # peralihan lembut dari gambar ke lajur
	var g := Gradient.new()
	g.set_color(0, Color(0.05, 0.035, 0.025, 0.0))
	g.set_color(1, Color(0.05, 0.035, 0.025, 1.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	tepi.texture = gt
	tepi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tepi.stretch_mode = TextureRect.STRETCH_SCALE
	tepi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tepi)
	var atur := func() -> void:
		if not is_instance_valid(img) or not is_inside_tree():
			return
		var vs := get_viewport_rect().size
		var w := minf(vs.y * 16.0 / 9.0, vs.x - LAJUR + 20.0)
		img.size = Vector2(w, w * 9.0 / 16.0)
		img.position = Vector2(0, (vs.y - img.size.y) * 0.5)
		tepi.position = Vector2(w - 60.0, img.position.y)
		tepi.size = Vector2(62.0, img.size.y)
	resized.connect(atur)
	atur.call_deferred()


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


## Tombol Beranda: pelat logam bertema; tombol utama (Lanjutkan) merah tua.
func _style_home_button(b: Button) -> void:
	if b == _btn_continue:
		Tema.utama(b)
	b.add_theme_color_override("font_color", Tema.EMAS_TERANG)


func _build_settings() -> void:
	var p := _new_page("settings", "Pengaturan")

	var kepala := _make_label("Simpanan", 32)
	kepala.add_theme_color_override("font_color", Color("f0d28c"))
	p.add_child(kepala)
	_simpan_status = _make_label("", 24)
	_simpan_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(_simpan_status)
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 12)
	p.add_child(baris)
	_btn_cadang = _make_button("Cadangkan sekarang")
	_btn_cadang.pressed.connect(_on_cadangkan)
	_btn_arsip = _make_button("Arsip progres")
	_btn_arsip.pressed.connect(_on_arsip)
	for b: Button in [_btn_cadang, _btn_arsip]:
		b.custom_minimum_size = Vector2(0, 72)
		b.add_theme_font_size_override("font_size", 26)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.visible = false
		baris.add_child(b)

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
	var note := _make_label("Permainan berjalan tanpa internet. Akun, alamat server, dan pembaruan aplikasi diatur di Pengaturan launcher (halaman utama aplikasi).", 20)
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
	if _page == "home" and _judul_gambar:
		_margin.add_theme_constant_override("margin_left", int(w - LAJUR + 14.0))
		_margin.add_theme_constant_override("margin_right", 22)
		return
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


## Dengan akun: Lanjutkan (atau Mulai untuk yang belum pernah main). Tanpa akun: lanjutkan petualangan terakhir di HP
## ini, main sebagai tamu, atau masuk lewat launcher.
func _refresh_session(baru := false) -> void:
	var masuk := Api.token != ""
	var ada := _ada_simpanan()
	var tamu: bool = ada and str(_sb.indeks.slot.get(_sb.slot, {}).get("jenis", "")) == "tamu"
	_btn_continue.visible = masuk or ada
	_btn_masuk.visible = not masuk
	_btn_tamu.visible = not masuk and not tamu
	var kata := "Mulai" if baru else "Lanjutkan"
	var nama: String = _sb.nama_slot(_sb.slot) if ada else Session.saved_name
	_btn_continue.text = "%s sebagai %s" % [kata, nama] if nama != "" else kata + " petualangan"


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

## Tes server (otomatis saat dibuka) memakai alamat dari Pengaturan launcher. Tidak pernah menahan permainan: hanya
## untuk mengambil progres lama, mencadangkan, dan memberi tahu pembaruan.
func _test_server() -> void:
	if _testing:
		return
	_testing = true
	_server_msg.visible = true
	_server_msg.text = "Mengecek server..."
	_server_msg.modulate = Color.WHITE
	if not _ada_simpanan():
		_home_msg("Mengecek server...", Color.WHITE)
	var res: Dictionary = await Api.version_info()
	_testing = false
	if not is_inside_tree() or _sb.aktif:
		return
	if not res.ok:
		_set_server_ok(false)
		_server_msg.text = "Server tidak terjangkau. Kamu tetap bisa main; progres dicadangkan setelah server terjangkau."
		_server_msg.modulate = YELLOW
		if _ada_simpanan() or _busy:
			_tampilkan_status()
		elif Api.token != "":
			_home_msg("Server tidak terjangkau. Kamu tetap bisa main.", YELLOW)
		else:
			_home_msg("Bisa dimainkan tanpa internet. Masuk akun kalau mau progres dicadangkan.", Color.WHITE)
		return
	var info: Dictionary = res.data
	Session.save_config()  # alamat yang terbukti benar dipakai lagi lain kali
	_server_label.text = "Server tersambung\n%s  |  v%s" % [Api.base_url, str(info.get("server", "?"))]
	_set_server_ok(true)
	_apply_version_info(info)
	await _check_session()


## Kenali akun di server, cadangkan progres HP, dan tanyakan bila server punya progres lain. Sesi kedaluwarsa (401)
## tidak menghalangi permainan.
func _check_session() -> void:
	if Api.token == "":
		if Session.login_notice != "":
			_home_msg(Session.login_notice, YELLOW)
		elif not _ada_simpanan():
			_home_msg("Bisa dimainkan tanpa internet. Masuk akun kalau mau progres dicadangkan.", Color.WHITE)
		return
	Session.login_notice = ""
	var res: Dictionary = await Api.get_me()
	if _busy or Api.token == "" or not is_inside_tree() or _sb.aktif:
		return  # pemain sudah menekan Lanjutkan
	if res.ok:
		Session.set_player(res.data)
		Session.save_config()
		var s: String = _sb.cari_slot_akun(str(res.data.id))
		if s != "":
			_sb.kenali(s, str(res.data.id), str(res.data.name))
		_hasil_pilih = _sb.pilih(s)
		_refresh_session(not _ada_simpanan() and Sambung.masih_baru(Session.player))
		if not _ada_simpanan():
			_home_msg("Server tersambung", GREEN)
			return
		await _sb.cadangkan()
		if is_inside_tree() and not _busy and not _sb.aktif and not _sb.konflik.is_empty():
			await _tanya_konflik()
	elif int(res.status) == 401:
		_session_ended()
	elif not _ada_simpanan():
		_home_msg(str(res.error), YELLOW)


func _set_server_ok(ok: bool) -> void:
	_server_ok = ok
	_server_msg.visible = not ok
	_server_row.visible = ok


# --- Pembaruan ---------------------------------------------------------------------------

## Bandingkan versi aplikasi dengan jawaban server: ajak update bila ada versi baru, dan beri tahu
## bila versi aplikasi di bawah batas minimum (cadangan berhenti, permainan tetap jalan). Tanpa pembaruan, hanya versi yang tampil.
func _apply_version_info(info: Dictionary) -> void:
	var mine := Version.app_version()
	var min_client := str(info.get("min_client", "0.0.0"))
	var latest := str(info.get("latest_client", "0.0.0"))
	_update_required = false
	_btn_settings.text = "Pengaturan"
	if Version.compare(mine, min_client) < 0:
		_require_update("Aplikasimu v%s terlalu lama. Server butuh v%s atau lebih baru." % [mine, latest])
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
	_show_update_msg(message + " Perbarui lewat Pengaturan launcher. Tanpa itu kamu tetap bisa main, tetapi progres tidak dicadangkan.", RED)


# --- Mulai / Lanjutkan ---------------------------------------------------------------------

func _on_continue() -> void:
	if _busy or _sb == null:
		return
	if _hasil_pilih == "versi":
		_home_msg("Progres ini dibuat versi game yang lebih baru. Perbarui The Last Dragon 2 dulu.", RED)
		return
	if not _ada_simpanan():
		if Api.token != "":
			await _ambil_awal()
		return
	_set_busy(true, "")
	if not _sb.konflik.is_empty() and not await _tanya_konflik():
		_set_busy(false, "")
		_tampilkan_status()
		return
	if Api.token != "" and _sb.slot_tamu() != "" and not _sb.tamu_ditawarkan(_sb.slot):
		if not await _tawarkan_tamu(_sb.slot, _sb.data):
			_set_busy(false, "")
			_tampilkan_status()
			return
	_main(_sb.slot)


## Mulai main dari slot (simpanan sudah ada).
func _main(s: String) -> void:
	var why: String = _sb.buka(s)
	if why != "":
		_set_busy(false, "")
		_home_msg(why, RED)
		return
	Session.save_config()
	Muat.ke_dunia(get_tree())


## Akun ini belum punya simpanan di HP: ambil dari server (cadangan, atau progres versi 1.x). Server tidak terjangkau:
## pemain memilih, dan progres server yang ditemukan nanti ditanyakan dulu, tidak pernah ditimpa.
func _ambil_awal() -> void:
	_set_busy(true, "Mengambil petualanganmu dari server...")
	var r: Dictionary = await _sb.cari_awal()
	if not is_inside_tree():
		return
	if not r.ok:
		_set_busy(false, "")
		match int(r.status):
			401:
				_session_ended()
			426:
				_home_msg(str(r.error), RED)
			_:
				await _tanpa_server()
		return
	var s: String = r.slot
	var why: String = _sb.isi_slot(s, r.isi, r.sumber, int(r.rev_server))
	if why == "":
		_hasil_pilih = _sb.pilih(s)
		if _sb.slot_tamu() != "" and not _sb.tamu_ditawarkan(s) and not await _tawarkan_tamu(s, r.isi):
			_set_busy(false, "")
			_muat_beranda()
			return
		_main(s)
		return
	_set_busy(false, "")
	_home_msg(why, RED)


func _tanpa_server() -> void:
	var tamu: String = _sb.slot_tamu()
	var tombol := ["Coba lagi", "Main dulu, mulai petualangan baru"]
	if tamu != "":
		tombol.append("Main dulu dengan progres tamu %s" % _sb.nama_slot(tamu))
	tombol.append("Batal")
	_set_busy(true, "")
	var i: int = await Pilihan.tanya(self, "Server tidak terjangkau",
		"Progres %s di server belum bisa diambil. Kamu bisa main dulu di HP ini. Nanti, kalau di server ada progres, kamu ditanya mau memakai yang mana." % (Session.saved_name if Session.saved_name != "" else "akunmu"), tombol)
	_set_busy(false, "")
	if i == 0:
		await _ambil_awal()
		return
	if i < 1 or i == tombol.size() - 1:
		_home_msg("Server tidak terjangkau. Kamu tetap bisa main.", YELLOW)
		return
	var nama: String = Session.saved_name if Session.saved_name != "" else "Petualang"
	var s: String = _sb.cari_slot_akun()
	if s == "":
		s = _sb.buat_slot("akun", nama)
	var why: String = _sb.bawa_tamu(s) if i == 2 else _sb.isi_slot(s, {"player": Sambung.pemain_baru(nama)}, "baru", 0, false)
	if why != "":
		_home_msg(why, RED)
		return
	_set_busy(true, "")
	_main(s)


## Dua progres: di HP dan di server. true = boleh lanjut main ("Nanti" = main dengan progres HP, cadangan menunggu).
func _tanya_konflik() -> bool:
	var k: Dictionary = _sb.konflik
	var asal := "cadangan dari HP lain" if str(k.sumber) == "cadangan" else "progres lama akunmu"
	var i: int = await Pilihan.tanya(self, "Ada dua progres",
		"Di HP ini: %s.\nDi server (%s): %s.\nPilih yang mau dilanjutkan. Yang tidak dipilih disimpan di arsip HP ini." % [
			Sambung.ringkas(_sb.data), asal, Sambung.ringkas(k.isi)],
		["Pakai yang di HP ini", "Pakai yang di server", "Nanti saja"])
	if not is_inside_tree():
		return false
	if i < 0:
		return false
	if i < 2:
		var why: String = _sb.selesaikan_konflik(i == 1)
		if why != "":
			_home_msg(why, RED)
			return false
		_muat_beranda()
		_sb.cadangkan()
	return true


## Progres tamu di HP ini boleh dibawa ke akun. false = pemain membatalkan.
func _tawarkan_tamu(s: String, akun: Dictionary) -> bool:
	var tamu: String = _sb.slot_tamu()
	var isi: Dictionary = Simpanan.muat(tamu).get("data", {})
	var i: int = await Pilihan.tanya(self, "Bawa progres tamu?",
		"Kamu pernah main sebagai tamu %s: %s.\nProgres akun %s: %s.\nYang tidak dipilih tetap disimpan di HP ini." % [
			_sb.nama_slot(tamu), Sambung.ringkas(isi), _sb.nama_slot(s), Sambung.ringkas(akun)],
		["Bawa progres tamu ke akun", "Tetap pakai progres akun"])
	if i < 0 or not is_inside_tree():
		return false
	_sb.catat_tawaran(s)
	if i == 0:
		var why: String = _sb.bawa_tamu(s)
		if why != "":
			_home_msg(why, RED)
			return false
	return true


# --- Tanpa akun ----------------------------------------------------------------------------

static func cek_nama(t: String) -> String:
	return "" if RegEx.create_from_string("^[A-Za-z0-9_]{3,20}$").search(t) != null else "Nama 3-20 karakter: huruf, angka, atau _"


func _on_tamu() -> void:
	if _busy or _sb == null:
		return
	var s: String = _sb.slot_tamu()
	if s == "":
		_set_busy(true, "")
		var nama: String = await Pilihan.tanya_nama(self, "Siapa namamu?",
			"Progres tamu tersimpan di HP ini saja. Nanti bisa dibawa ke akun.", "Petualang", cek_nama)
		_set_busy(false, "")
		if nama == "" or not is_inside_tree():
			return
		s = _sb.buat_slot("tamu", nama)
		var why: String = _sb.isi_slot(s, {"player": Sambung.pemain_baru(nama)}, "baru")
		if why != "":
			_home_msg(why, RED)
			return
	_set_busy(true, "")
	_main(s)


# --- Simpanan (Pengaturan) -----------------------------------------------------------------

func _on_cadangkan() -> void:
	if _busy:
		return
	_simpan_status.text = "Mencadangkan..."
	_btn_cadang.disabled = true
	var r: String = await _sb.cadangkan()
	if not is_inside_tree():
		return
	_btn_cadang.disabled = false
	_tampilkan_status()
	if r == "jaringan":
		_simpan_status.text = "Server tidak terjangkau. Progres tetap aman di HP dan dicadangkan nanti."
	elif r == "konflik":
		await _tanya_konflik()


func _on_arsip() -> void:
	if _busy:
		return
	var isi: Array = Simpanan.daftar_arsip(_sb.slot).slice(0, 4)
	if isi.is_empty():
		await Pilihan.tanya(self, "Arsip progres", "Belum ada arsip. Progres yang tidak kamu pilih nanti disimpan di sini.", ["Tutup"])
		return
	var tombol: Array = isi.map(func(a: Dictionary) -> String: return Sambung.ringkas(a.data))
	tombol.append("Tutup")
	var i: int = await Pilihan.tanya(self, "Arsip progres", "Progres sekarang: %s.\nPilih arsip untuk dipakai lagi. Progres sekarang ikut diarsipkan." % Sambung.ringkas(_sb.data), tombol)
	if i < 0 or i >= isi.size() or not is_inside_tree():
		return
	var cad: Dictionary = _sb.data.get("cadangan", {})
	var why: String = _sb.isi_slot(_sb.slot, isi[i].data, "arsip", int(cad.get("rev_server", 0)), bool(_sb.data.get("cek_lama", true)))
	_muat_beranda()
	if why != "":
		_simpan_status.text = why


## Token ditolak server. Nama tetap diingat (Session.saved_name) supaya sudah terisi di layar Masuk launcher. Simpanan
## akun ini di HP tetap bisa dimainkan.
func _session_ended() -> void:
	Api.token = ""
	Session.player = {}
	Session.save_config()
	var ada := _ada_simpanan()
	if ada:
		_sb.indeks.terakhir = _sb.slot
	Session.login_notice = "Sesi sudah berakhir. Silakan masuk lagi lewat launcher" + (" supaya progres dicadangkan. Kamu tetap bisa main." if ada else ".")
	_muat_beranda()
	_home_msg(Session.login_notice, YELLOW)


func _set_busy(busy: bool, message: String) -> void:
	_busy = busy
	_btn_continue.disabled = busy
	_btn_tamu.disabled = busy
	if message != "":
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
