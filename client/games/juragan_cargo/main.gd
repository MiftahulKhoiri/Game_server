extends Node
## Juragan Cargo: pintu masuk game. Menyambungkan simpanan, layar menu, ruang pamer, dan sesi bermain,
## serta memenuhi kontrak launcher (docs/GAME_MODULE_GUIDE.md).

const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const Simpanan := preload("res://games/juragan_cargo/scripts/simpanan.gd")
const Layar := preload("res://games/juragan_cargo/scripts/layar.gd")
const Pamer := preload("res://games/juragan_cargo/scripts/pamer.gd")
const Suara := preload("res://games/juragan_cargo/scripts/suara.gd")
const Radio := preload("res://games/juragan_cargo/scripts/radio.gd")
const Permainan := preload("res://games/juragan_cargo/scripts/permainan.gd")
const UI := preload("res://games/juragan_cargo/scripts/ui.gd")

var sp
var layar: Control
var pamer: Node3D
var suara: Node
var radio: Node
var main_kini: Node3D
var _lapis: CanvasLayer
var _skala_lama := 1.0
var _msaa_lama := 0
var _fps_lama := 0
var _keluar := false
var _skala_maks := 1.0
var _lod_lama := 1.0
var _n_frame := 0
var _t_ukur := 0.0
var _t_main := 0.0
var _uji := 0
var _puncak := 2                 # mutu tertinggi yang masih boleh dicoba sesi ini


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var vp := get_viewport()
	_skala_lama = vp.scaling_3d_scale
	_msaa_lama = vp.msaa_3d
	_lod_lama = vp.mesh_lod_threshold
	_fps_lama = Engine.max_fps
	if DisplayServer.get_name() != "headless":      # batas 30 FPS bersama (kualitas Hemat) membuat mutu otomatis tidak pernah naik
		Engine.max_fps = 60
	sp = Simpanan.new(get_node_or_null("/root/GameManager"))
	var ada: bool = sp.muat()
	suara = Suara.new()
	add_child(suara)
	radio = Radio.new()
	add_child(radio)
	radio.ganti.connect(func(j: String) -> void:
		if main_kini != null and not layar.visible:
			main_kini.hud.lagu(j))
	pamer = Pamer.new()
	add_child(pamer)
	_lapis = CanvasLayer.new()
	_lapis.layer = 5
	add_child(_lapis)
	layar = Layar.new()
	_lapis.add_child(layar)
	layar.siapkan(sp, pamer)
	layar.minta.connect(_minta)
	terapkan()
	_lagu_menu()
	layar.buka("menu")
	if not ada and await sp.pulihkan():
		terapkan()
		_lagu_menu()
		layar.buka("menu")


## Pengaturan grafis: skala render 3D dihitung dari tinggi piksel layar sungguhan supaya HP kecil tetap lancar.
## Otomatis (-1): mulai Hemat, diuji beberapa detik saat pertama bermain, lalu naik bila HP kuat (_ukur_kinerja).
func terapkan() -> void:
	suara.vol = float(sp.atur.suara)
	suara.vol_mesin = float(sp.atur.mesin)
	radio.atur(bool(sp.atur.radio), float(sp.atur.musik), sp.atur.radio_mode)
	var vp := get_viewport()
	var m := mutu()
	var target: float = [600.0, 720.0, 1080.0][m]
	_skala_maks = clampf(target / maxf(float(DisplayServer.window_get_size().y), 1.0), 0.35, 1.0)
	vp.scaling_3d_scale = maxf(_skala_maks * clampf(float(sp.atur.skala_auto), 0.6, 1.0), 0.3) if int(sp.atur.grafis) != 2 else _skala_maks
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][m]
	RenderingServer.directional_shadow_atlas_set_size(4096 if m == 2 else 2048, true)
	vp.mesh_lod_threshold = [6.0, 2.0, 1.0][m]
	if main_kini != null:
		main_kini.terapkan_atur()


func mutu() -> int:
	return clampi(int(sp.atur.grafis) if int(sp.atur.grafis) >= 0 else int(sp.atur.mutu_auto), 0, 2)


## Uji FPS otomatis + resolusi dinamis. fps < 28: resolusi 3D turun sampai 60%; lega: naik lagi.
## Otomatis mulai dari Hemat: 6 detik di atas 44 FPS -> Seimbang, 6 detik di atas 54 FPS -> Tinggi; di bawah 33 FPS turun lagi.
func _ukur_kinerja(dt: float) -> void:
	if main_kini == null or get_tree().paused or main_kini.terkunci or int(sp.atur.grafis) == 2:
		_n_frame = 0
		_t_ukur = 0.0
		return
	_t_main += dt
	if _t_main < 3.0:           # abaikan pemuatan awal
		return
	_n_frame += 1
	_t_ukur += dt
	if _t_ukur < 2.0:
		return
	var fps := _n_frame / _t_ukur
	_n_frame = 0
	_t_ukur = 0.0
	putuskan_mutu(fps)


func putuskan_mutu(fps: float) -> void:
	var a: Dictionary = sp.atur
	var s0: float = a.skala_auto
	if int(a.grafis) == -1:
		var kini := maxi(int(a.mutu_auto), 0)
		if a.mutu_auto == -1:
			a.mutu_auto = 0
		# naik bila tiga ukuran berturut-turut jauh di atas 30 FPS, turun begitu 30 FPS tidak lagi stabil
		if kini < _puncak and s0 >= 0.99 and fps > [44.0, 54.0][kini]:
			_uji += 1
			if _uji >= 3:
				_uji = 0
				a.mutu_auto = kini + 1
				terapkan()
				return
		else:
			_uji = 0
			if kini > 0 and fps < 33.0:
				a.mutu_auto = kini - 1
				_puncak = kini - 1          # jangan mencoba lagi di sesi ini
				terapkan()
				return
	if fps < 28.0:
		a.skala_auto = maxf(0.6, s0 * 0.88)
	elif fps > 45.0 and s0 < 1.0:
		a.skala_auto = minf(1.0, s0 * 1.06)
	if a.skala_auto != s0:
		get_viewport().scaling_3d_scale = maxf(_skala_maks * float(a.skala_auto), 0.3)


func _process(dt: float) -> void:
	_ukur_kinerja(dt)


func _minta(apa: String, isi) -> void:
	match apa:
		"main":
			mulai(isi[0], isi[1])
		"lanjut":
			lanjut()
		"ke_jalan":
			lanjut()
			if main_kini != null:
				main_kini.ke_jalan()
		"keluar_misi":
			ke_menu()
		"terapkan":
			terapkan()
		"radio":
			pilih_lagu(isi)
		"keluar_game":
			keluar()


## Menu memakai lagu pilihan pemain, atau lagu santai.
func _lagu_menu() -> void:
	radio.pelan = true
	radio.bicara = false
	radio.klakson = false
	radio.putar(radio.pembuka("", false, sp.atur.radio_lagu if sp.atur.radio_lagu != "" else Data.json("radio").menu))


func _lagu_jalan() -> void:
	radio.pelan = false
	radio.putar(radio.pembuka(main_kini.dunia.id, main_kini.dunia.suasana.hujan_tuju > 0.3, sp.atur.radio_lagu))


## Dipilih di layar Radio; "" = otomatis sesuai peta dan cuaca.
func pilih_lagu(id: String) -> void:
	sp.atur.radio_lagu = id
	sp.atur.radio = true
	sp.simpan()
	terapkan()
	if main_kini == null:
		_lagu_menu()
	else:
		_lagu_jalan()
		radio.pelan = true           # masih di layar jeda


func mulai(peta: String, misi: String) -> void:
	if main_kini != null:
		return
	layar.tutup()
	pamer.lepas()
	var tunggu := UI.label("Menyiapkan jalan...", 44, Color.WHITE, true)
	tunggu.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var g := ColorRect.new()
	g.color = Color("141a21")
	_lapis.add_child(g)
	UI.penuh(g)
	g.add_child(tunggu)
	UI.penuh(tunggu)
	await get_tree().process_frame
	await get_tree().process_frame
	main_kini = Permainan.new()
	main_kini.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main_kini)
	main_kini.radio = radio
	main_kini.mulai(sp, peta, misi, suara)
	_lagu_jalan()
	main_kini.jeda.connect(jeda)
	_t_main = 0.0
	_uji = 0
	await get_tree().process_frame
	g.queue_free()


func jeda() -> void:
	if main_kini == null or main_kini.terkunci or layar.visible:
		return
	main_kini.tutup_peta()
	main_kini.hud.lepas_semua()
	main_kini.hud.aktif = false
	main_kini.simpan()
	get_tree().paused = true
	suara.kendaraan = null
	radio.pelan = true
	radio.klakson = false
	layar.buka("jeda")


func lanjut() -> void:
	layar.tutup()
	get_tree().paused = false
	if main_kini != null:
		main_kini.hud.aktif = true
		suara.kendaraan = main_kini.k
		radio.pelan = false


func ke_menu() -> void:
	get_tree().paused = false
	suara.diam()
	if main_kini != null:
		main_kini.simpan()
		main_kini.queue_free()
		main_kini = null
	_lagu_menu()
	layar.buka("menu")


func keluar() -> void:
	if _keluar:
		return
	_keluar = true
	var gm := get_node_or_null("/root/GameManager")
	if gm != null:
		gm.exit_to_launcher()
	else:
		platform_before_exit()
		get_tree().quit()


## Dipanggil launcher sebelum adegan dilepas: simpan dan pulihkan keadaan bersama.
func platform_before_exit() -> void:
	get_tree().paused = false
	if main_kini != null:
		main_kini.simpan()
	else:
		sp.simpan()
	suara.diam()
	radio.berhenti()
	var vp := get_viewport()
	vp.scaling_3d_scale = _skala_lama
	vp.msaa_3d = _msaa_lama as Viewport.MSAA
	vp.mesh_lod_threshold = _lod_lama
	Engine.max_fps = _fps_lama
	RenderingServer.directional_shadow_atlas_set_size(int(ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/size")), bool(ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/16_bits")))


func _notification(w: int) -> void:
	if sp == null or _keluar:
		return
	match w:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_kembali()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if main_kini != null:
				main_kini.simpan()
				if w == NOTIFICATION_APPLICATION_PAUSED:
					jeda()
			else:
				sp.simpan()
			if w == NOTIFICATION_APPLICATION_PAUSED:
				AudioServer.set_bus_mute(0, true)
				radio.tahan(true)
		NOTIFICATION_APPLICATION_RESUMED:
			AudioServer.set_bus_mute(0, false)
			radio.tahan(false)


func _kembali() -> void:
	if layar.visible:
		if not layar.kembali():
			keluar()
	elif main_kini != null:
		if main_kini.peta_besar != null:
			main_kini.tutup_peta()
		else:
			jeda()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		_kembali()
