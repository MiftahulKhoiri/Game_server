extends SceneTree
## Uji platform multi-game (v0.84.0): launcher, registry, GameManager, PCK, unduhan, keamanan, update,
## save, dan offline. Dijalankan oleh scripts/platform-test.sh terhadap SALINAN proyek klien tanpa folder
## games/ (meniru APK: game SD/SMP tidak ikut, harus diunduh) dan server Go sungguhan berisi katalog uji.
##
## Env: GAME_URL (server), TEST_PUB (kunci publik uji), TEST_PHASE (1 = pasang, 2 = update/rollback,
## 3 = offline), TEST_CATALOG (folder katalog server, untuk uji paket rusak).

const GameRegistry := preload("res://core/game_registry.gd")
const SecurityManager := preload("res://core/security_manager.gd")
const VersionManager := preload("res://core/version_manager.gd")
const PckReader := preload("res://core/pck_reader.gd")
const SaveManager := preload("res://core/save_manager.gd")
const PackageManager := preload("res://core/package_manager.gd")
const QuestionGen := preload("res://shared/edu/question_gen.gd")
const ServerAddress := preload("res://scripts/server_address.gd")
const DownloadManager := preload("res://core/download_manager.gd")
const State := GameRegistry.State

var _failed := false
var GM: Node
## Versi paket SD sebelum dan sesudah "update" (diisi scripts/platform-test.sh).
var V1 := OS.get_environment("TEST_SD_V1") if OS.get_environment("TEST_SD_V1") != "" else "1.0.0"
var V2 := OS.get_environment("TEST_SD_V2") if OS.get_environment("TEST_SD_V2") != "" else "1.0.1"


func _initialize() -> void:
	await process_frame
	GM = root.get_node("GameManager")
	var pub := CryptoKey.new()
	if pub.load(OS.get_environment("TEST_PUB"), true) != OK:
		print("  GAGAL kunci publik uji tidak terbaca")
		quit(1)
		return
	SecurityManager.override_public_key(pub)
	GM.registry.load_all()  # muat ulang katalog tersimpan dengan kunci uji
	GM.api.base_url_override = OS.get_environment("GAME_URL")
	match OS.get_environment("TEST_PHASE"):
		"1":
			_unit_tests()
			await _phase_install()
		"2":
			await _phase_update()
		"3":
			await _phase_offline()
		_:
			print("  GAGAL TEST_PHASE tidak dikenal")
			_failed = true
	SecurityManager.override_public_key(null)
	print("HASIL: " + ("GAGAL" if _failed else "LULUS"))
	quit(1 if _failed else 0)


func _check(cond: bool, label: String) -> void:
	print(("  ok   " if cond else "  GAGAL ") + label)
	if not cond:
		_failed = true


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


## Tunggu sampai status game id bukan lagi DOWNLOADING/VERIFYING/INSTALLING (maks `limit` detik).
func _wait_idle(id: String, limit := 60.0) -> Dictionary:
	var t := 0.0
	while t < limit:
		var e: Dictionary = GM.game(id)
		if not (e.state in [State.DOWNLOADING, State.VERIFYING, State.INSTALLING]):
			return e
		await _wait(0.1)
		t += 0.1
	return GM.game(id)


func _wait_scene(path: String, limit := 10.0) -> bool:
	var t := 0.0
	while t < limit:
		if current_scene != null and current_scene.scene_file_path == path:
			return true
		await _wait(0.1)
		t += 0.1
	return false


# --- Uji unit (tanpa jaringan) ------------------------------------------------------------------

func _unit_tests() -> void:
	_normalize_tests()
	_book_tests()
	print("== Versi")
	_check(VersionManager.compare("1.2.0", "1.10.0") < 0, "1.2.0 < 1.10.0")
	_check(VersionManager.compare("0.84.0", "0.84.0") == 0, "versi sama")
	_check(not VersionManager.is_valid("1.0") and not VersionManager.is_valid("01.0.0") and not VersionManager.is_valid("1.0.0-x"), "versi tidak sah ditolak")
	var m := {"type": "download", "min_launcher_version": "99.0.0", "min_engine_version": "4.7.0"}
	_check(VersionManager.incompatibility(m) != "", "launcher terlalu lama ditolak")
	m.min_launcher_version = "0.1.0"
	m.min_engine_version = "4.6.0"
	_check(VersionManager.incompatibility(m) != "", "paket mesin 4.6 ditolak di mesin 4.7")
	m.min_engine_version = VersionManager.engine_version()
	_check(VersionManager.incompatibility(m) == "", "paket mesin sama diterima")

	print("== Validasi manifest & path")
	var good := {"id": "education_sd", "name": "SD", "version": "1.0.0", "type": "download",
		"entry_scene": "res://games/education_sd/main.tscn", "min_launcher_version": "0.84.0",
		"min_engine_version": "4.7.2", "package": "education_sd-1.0.0.pck", "size": 10, "sha256": "a".repeat(64)}
	_check(SecurityManager.validate_manifest(good) == "", "manifest sah diterima")
	var bad_cases := {
		"id kapital": {"id": "Education"},
		"id traversal": {"id": "../x"},
		"entry di luar namespace": {"entry_scene": "res://scripts/login.tscn"},
		"entry traversal": {"entry_scene": "res://games/education_sd/../../scripts/x.tscn"},
		"entry user://": {"entry_scene": "user://games/education_sd/main.tscn"},
		"paket traversal": {"package": "../evil.pck"},
		"sha rusak": {"sha256": "xyz"},
		"ukuran nol": {"size": 0},
		"versi rusak": {"version": "1.0"},
		"tipe asing": {"type": "apk"},
	}
	for label in bad_cases:
		var mm := good.duplicate()
		mm.merge(bad_cases[label], true)
		_check(SecurityManager.validate_manifest(mm) != "", "ditolak: " + label)
	_check(SecurityManager.validate_manifest(good, "education_smp") != "", "ditolak: id manifest beda dengan yang diminta")

	print("== Tanda tangan")
	var raw := FileAccess.get_file_as_bytes(GameRegistry.CATALOG_PATH)
	var sig := FileAccess.get_file_as_string(GameRegistry.CATALOG_SIG_PATH)
	if raw.is_empty():
		var cat_dir := OS.get_environment("TEST_CATALOG")
		raw = FileAccess.get_file_as_bytes(cat_dir + "/catalog.json")
		sig = FileAccess.get_file_as_string(cat_dir + "/catalog.sig")
	_check(SecurityManager.verify_signature(raw, sig), "tanda tangan katalog asli sah")
	var tampered := raw.duplicate()
	tampered[tampered.size() / 2] = tampered[tampered.size() / 2] ^ 1
	_check(not SecurityManager.verify_signature(tampered, sig), "katalog diubah 1 bit ditolak")
	_check(not SecurityManager.verify_signature(raw, "AAAA"), "tanda tangan salah ditolak")
	_check(not SecurityManager.verify_signature(raw, ""), "tanda tangan kosong ditolak")
	var other := Crypto.new().generate_rsa(2048)
	_check(not SecurityManager.verify_signature(raw, sig, other), "kunci publik lain menolak")

	print("== Save per game")
	SaveManager.save("uji_a", {"n": 1}, 1)
	SaveManager.save("uji_b", {"n": 2}, 1)
	_check(int(SaveManager.load_progress("uji_a", 1).data.n) == 1 and int(SaveManager.load_progress("uji_b", 1).data.n) == 2, "progres antargame terpisah")
	SaveManager.save("uji_a", {"n": 3}, 1)
	var f := FileAccess.open(SaveManager.path_for("uji_a"), FileAccess.WRITE)
	f.store_string("{rusak")
	f.close()
	var rest := SaveManager.load_progress("uji_a", 1)
	_check(not rest.is_empty() and bool(rest.restored_from_backup) and int(rest.data.n) == 1, "save rusak dipulihkan dari cadangan .bak")
	SaveManager.save("uji_m", {"skor": 5}, 1)
	var mig := SaveManager.load_progress("uji_m", 2, {1: func(d: Dictionary) -> Dictionary:
		d["nilai"] = d.skor * 20
		return d})
	_check(int(mig.get("schema_version", 0)) == 2 and int(mig.data.nilai) == 100, "migrasi skema v1 -> v2")
	_check(SaveManager.load_progress("uji_m", 2).data.has("nilai"), "hasil migrasi tersimpan")
	_check(not SaveManager.save("../x", {}, 1), "id save tidak sah ditolak")

	print("== Pembuat soal")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var all_ok := true
	for cfg in [{"type": "arith", "ops": ["+", "-", "x", ":"], "min": 1, "max": 20, "count": 20},
			{"type": "arith", "ops": ["+", "-", "x"], "min": -20, "max": 20, "negative": true, "count": 20},
			{"type": "linear", "count": 20}, {"type": "power", "count": 20}, {"type": "fraction_compare", "count": 10}]:
		var qs := QuestionGen.generate(cfg, rng)
		if qs.size() < int(cfg.count) / 2:
			all_ok = false
		for q: Dictionary in qs:
			var opts: Array = q.options
			if int(q.answer) < 0 or int(q.answer) >= opts.size() or opts.size() < 3:
				all_ok = false
			var uniq := {}
			for o in opts:
				uniq[o] = true
			if uniq.size() != opts.size():
				all_ok = false
	_check(all_ok, "soal acak: jawaban ada di pilihan, pilihan unik")
	# Jawaban aritmetika benar-benar dihitung benar.
	rng.seed = 11
	var arith_ok := true
	for q: Dictionary in QuestionGen.generate({"type": "arith", "ops": ["+", "-", "x"], "min": -9, "max": 9, "negative": true, "count": 25}, rng):
		var expr := Expression.new()
		var text := str(q.q).replace(" = ?", "").replace("×", "*")
		if expr.parse(text) == OK and int(expr.execute()) != int(q.options[int(q.answer)]):
			arith_ok = false
	_check(arith_ok, "kunci jawaban aritmetika = hasil hitungan")


# --- Fase 1: katalog, unduh (putus + lanjut), verifikasi, pasang, main, kembali --------------------

## 0.87.0: tanpa alamat bawaan; normalisasi isian alamat & migrasi alamat server Pi lama.
func _normalize_tests() -> void:
	print("== Alamat server (normalisasi & migrasi)")
	var cases := {
		"192.168.11.86": "http://192.168.11.86:8090",
		" 192.168.11.86:8090/ ": "http://192.168.11.86:8090",
		"stb.tail3e263f.ts.net": "https://stb.tail3e263f.ts.net:8443",
		"STB.Tail3e263f.TS.net:8443": "https://stb.tail3e263f.ts.net:8443",
		"https://stb.tail3e263f.ts.net:8443/healthz": "https://stb.tail3e263f.ts.net:8443",
		"http://192.168.11.86": "http://192.168.11.86:8090",
		"HTTP://192.168.11.86:9000": "http://192.168.11.86:9000",
		"https://game.contoh.id": "https://game.contoh.id",
		"localhost:8099": "http://localhost:8099",
		"100.73.67.114": "http://100.73.67.114:8090",
		"[::1]:8090": "http://[::1]:8090",
	}
	for input: String in cases:
		var r := ServerAddress.normalize(input)
		_check(r.url == cases[input] and r.error == "", "alamat \"%s\" -> %s (dapat %s)" % [input, cases[input], r.url])
	for bad: String in ["", "   ", "ftp://x.y", "192.168.1.5:abc", "192.168.1.5:70000", "a b.c", "user@host:8090", "http://", "..x", "host!:8090"]:
		var r := ServerAddress.normalize(bad)
		_check(r.url == "" and r.error != "", "alamat tidak sah ditolak: \"%s\" (%s)" % [bad, r.error])
	var api_src := FileAccess.get_file_as_string("res://scripts/api.gd") + FileAccess.get_file_as_string("res://scripts/patcher.gd") \
		+ FileAccess.get_file_as_string("res://scripts/session.gd") + FileAccess.get_file_as_string("res://core/api_client.gd")
	_check(not api_src.contains("raspberrypi") and not api_src.contains("192.168.") and not api_src.contains("DEFAULT_URL"),
		"tidak ada alamat server bawaan di Api/Patcher/Session/api_client")
	_check(ServerAddress.is_legacy("https://raspberrypi.tail3e263f.ts.net:8443") and ServerAddress.is_legacy("http://192.168.225.3:8090/")
		and not ServerAddress.is_legacy("http://192.168.11.86:8090"), "alamat server Pi lama dikenali")
	_check(ServerAddress.connect_reason("", true).begins_with("Belum ada alamat"), "tanpa alamat -> layar sambung")
	_check(ServerAddress.connect_reason("https://raspberrypi.tail3e263f.ts.net:8443", false).contains("tidak bisa dihubungi"),
		"alamat Pi lama & mati -> layar sambung dengan pesan server lama")
	_check(ServerAddress.connect_reason("https://raspberrypi.tail3e263f.ts.net:8443", true) == "",
		"alamat Pi lama yang masih hidup tetap dipakai")
	_check(ServerAddress.connect_reason("http://10.0.0.9:8090", false) == "", "alamat lain yang sedang mati tidak memunculkan layar sambung")
	var cfg_path := "user://uji_alamat.cfg"
	var cfg := ConfigFile.new()
	cfg.set_value("server", "url", "https://raspberrypi.tail3e263f.ts.net:8443")
	cfg.save(cfg_path)
	_check(ServerAddress.saved(cfg_path) == "https://raspberrypi.tail3e263f.ts.net:8443", "alamat tersimpan dibaca apa adanya (tidak diganti diam-diam)")
	DirAccess.remove_absolute(cfg_path)
	_check(ServerAddress.saved("user://tidak_ada.cfg") == "", "belum ada pengaturan -> alamat kosong")
	_check(DownloadManager.is_allowed_url("http://100.73.67.114:8090", "/v1/games/x/download") == ""
		and DownloadManager.is_allowed_url("http://100.20.1.1:8090", "/v1/games/x/download") != ""
		and DownloadManager.is_allowed_url("http://192.168.11.86:8090", "/v1/games/x/download") == "",
		"unduh paket lewat http: LAN & IP Tailscale boleh, IP publik ditolak")


## Layar "Sambungkan ke server" di launcher (alamat kosong, alamat Pi lama mati, tes, simpan).
func _connect_screen_tests(launcher: Node) -> void:
	print("== Layar Sambungkan ke server")
	var api_node := root.get_node("Api")
	var good: String = GM.api.base_url()
	var saved_override: String = GM.api.base_url_override
	GM.api.base_url_override = ""
	api_node.base_url = ""
	await launcher._start_server()
	var cs = launcher.connect_screen
	_check(cs != null and cs.visible and str(cs.reason).begins_with("Belum ada alamat") and launcher._net_label.text.contains("belum diatur"),
		"tanpa alamat: layar sambung tampil sebelum masuk")
	var ck: Node = cs.find_child("KeyboardScroll", true, false)
	if ck == null:  # simpul internal tidak ditemukan find_child
		ck = cs.form.get_parent().get_parent().get_parent().get_children(true).filter(func(c: Node) -> bool: return "sim" in c)[0]
	ck.sim = root.get_visible_rect().size.y * 0.4
	cs.form.url_edit.grab_focus()
	await _wait(0.1)
	_check(_kb_visible(cs.form.url_edit, 0.65) and _kb_visible(cs.form.btn_save, 0.65), "layar sambung pertama: isian & Simpan terlihat di atas papan ketik")
	cs.form.url_edit.release_focus()
	await _wait(0.3)
	cs.form.url_edit.text = "127.0.0.1:1"
	var ok: bool = await cs.form.test()
	_check(not ok and cs.form.status_label.text.contains("127.0.0.1:1") and api_node.base_url == "", "tes alamat salah: pesan galat jelas, tidak disimpan (%s)" % cs.form.status_label.text)
	cs.form.url_edit.text = "bukan alamat!"
	await cs.form.save()
	_check(is_instance_valid(cs) and launcher.connect_screen == cs and cs.form.status_label.text != "", "simpan alamat tidak sah ditolak")
	cs.form.url_edit.text = good.trim_prefix("http://")
	ok = await cs.form.test()
	_check(ok and cs.form.status_label.text.contains("Server tersambung") and cs.form.status_label.text.contains("server v"),
		"tes server: versi server tampil (%s)" % cs.form.status_label.text)
	_check(cs.list != null and cs.list.rows.has(good) and not cs.list.rows[good].has("remove"), "layar sambung menampilkan alamat tersimpan")
	await cs.form.save()
	_check(api_node.base_url == good and launcher.connect_screen == null and ServerAddress.saved() == good,
		"simpan: alamat dipakai Api & tersimpan di settings.cfg")
	api_node.base_url = "http://192.168.225.3:8090"
	await launcher._start_server()
	cs = launcher.connect_screen
	_check(cs != null and str(cs.reason).contains("Server lama") and api_node.base_url == "http://192.168.225.3:8090",
		"alamat Pi lama mati: layar sambung + pesan, alamat tidak diganti diam-diam")
	cs._close(false)
	launcher.open_connect("uji")
	await launcher.connect_screen._pick("http://127.0.0.1:1")
	_check(launcher.connect_screen != null and launcher.connect_screen.list_msg.visible, "layar sambung: alamat mati -> pesan, tetap di layar")
	await launcher.connect_screen._pick(good)
	_check(launcher.connect_screen == null and api_node.base_url == good, "layar sambung: satu ketukan memakai alamat tersimpan")
	launcher.open_connect("uji")
	launcher.connect_screen._close(false)
	_check(launcher.connect_screen == null, "Nanti saja menutup layar sambung")
	api_node.base_url = good
	GM.api.base_url_override = saved_override
	root.get_node("Session").save_config()


## Pengaturan launcher (0.88.0): menu pendek, tiap tujuan satu layar penuh.
func _settings_tests(launcher: Node) -> void:
	var api_node := root.get_node("Api")
	var ses := root.get_node("Session")
	var good: String = GM.api.base_url()
	var app_ver := str(ProjectSettings.get_setting("application/config/version"))

	print("== Pengaturan launcher: menu & navigasi")
	var settings_parent: Node = launcher.settings_btn.get_parent()
	_check(settings_parent != null and settings_parent.get_child(0) == launcher._grid and launcher.settings_btn.get_index() == 1
		and launcher.settings_btn.icon != null, "tombol Pengaturan ber-ikon roda gigi di bawah daftar game")
	launcher.settings_btn.pressed.emit()
	await _wait(0.2)
	var ls = launcher.settings
	_check(ls != null and ls.stack == ["menu"] and not quit_on_go_back, "Pengaturan dibuka di menu")
	_check(_visible_edits(ls) == 0 and _menu_sub(ls.screen.server_btn) == good and _menu_sub(ls.screen.account_btn).begins_with("Belum masuk"),
		"menu: tanpa isian; alamat server & keadaan akun tampil")
	await _wait_check(ls)
	_check(_menu_sub(ls.screen.update_btn).contains(app_ver) and _menu_sub(ls.screen.update_btn).contains("terbaru"), "menu: versi aplikasi (%s)" % _menu_sub(ls.screen.update_btn))
	ls.screen.account_btn.pressed.emit()
	_check(ls.stack == ["menu", "login"] and ls.screen.title() == "Masuk", "belum masuk: Akun membuka layar Masuk")
	ls.screen.register_btn.pressed.emit()
	_check(ls.stack == ["menu", "login", "register"] and _screens(ls) == 1, "Masuk -> Daftar: tetap satu layar yang tampil")
	ls.screen.pass_edit.text = "rahasia-123"
	ls.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_check(ls.stack == ["menu", "login"], "kembali Android mundur satu layar")
	ls.open("register")
	_check(ls.screen.pass_edit.text == "" and ls.screen.pass_edit.secret and ls.screen.pass2_edit.secret, "kata sandi tidak terbawa antar layar & disamarkan")
	ls.screen.find_child("Back", true, false).pressed.emit()
	ls.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_check(ls.stack == ["menu"], "tombol Kembali & kembali Android sampai ke menu")
	ls.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(0.1)
	_check(launcher.settings == null and quit_on_go_back, "kembali dari menu menutup Pengaturan")

	print("== Pengaturan launcher: ukuran layar 16:9 dan 20:9")
	launcher.open_settings()
	ls = launcher.settings
	ls.account = {"name": "Nama_Petualang_20_hu", "email": "alamat.email.yang.sangat.panjang.sekali@contoh-domain-panjang.co.id", "created_at": "2026-12-20T03:00:00.123Z"}
	var old_size := root.size
	for sz: Vector2i in [Vector2i(1280, 720), Vector2i(1600, 720)]:
		root.size = sz
		for id: String in ls.SCREENS:
			var st: Array[String] = ["menu"]
			if id != "menu":
				st.append(id)
			ls.stack = st
			ls._show()
			await _wait(0.1)
			var view: Vector2 = root.get_visible_rect().size
			var bad := _layout_problem(ls, view)
			_check(bad == "", "layar %s muat di %dx%d, isian & tombol besar (%s)" % [id, view.x, view.y, bad if bad != "" else "ok"])
		await _keyboard_tests(ls)
	root.size = old_size
	ls.account = {}
	ls.close()
	await _wait(0.1)

	print("== Pengaturan launcher: pembaruan aplikasi")
	launcher.open_settings()
	ls = launcher.settings
	ls.open("update")
	await _wait_check(ls)
	_check(ls.screen.version_label.text.contains(app_ver) and ls.screen.msg.text.contains("terbaru") and not ls.screen.btn_update.visible,
		"pembaruan diperiksa ke server: aplikasi sudah terbaru (%s)" % ls.screen.msg.text)
	ls.apply_version({"latest_client": "99.0.0", "min_client": "0.1.0", "update_url": "https://github.com/x/y/releases/latest"})
	_check(ls.update_available and ls.screen.btn_update.visible and launcher.update_available and launcher.settings_btn.text.contains("update"),
		"versi baru: tombol Unduh dan pasang + tanda di tombol Pengaturan launcher")
	GM.updater.running = true
	ls.screen.refresh()
	_check(ls.screen.btn_update.text.contains("Batalkan") and GM.updater.screen_open, "selama mengunduh: tombol menjadi Batalkan unduhan")
	ls.back()
	_check(ls.stack == ["menu"] and GM.updater.running, "layar pembaruan boleh ditinggal, unduhan tidak ikut berhenti")
	GM.updater.running = false
	_check(_menu_sub(ls.screen.update_btn).contains("99.0.0"), "menu menandai versi baru")

	ls.close()
	await _wait(0.1)
	await _address_tests(launcher)
	await _connect_screen_tests(launcher)

	print("== Pengaturan launcher: daftar -> profil -> edit -> keluar -> masuk nama baru")
	launcher.open_settings()
	ls = launcher.settings
	ls.open_account()
	ls.open("register")
	var reg = ls.screen
	reg.name_edit.text = "Peluncur_Uji"
	reg.email_edit.text = "bukan-email"
	reg.pass_edit.text = "sandi-peluncur-1"
	reg.pass2_edit.text = "beda-sandi-999"
	await reg.submit()
	_check(reg.msg.visible and reg.msg.text.contains("email"), "email rusak ditolak di HP")
	reg.email_edit.text = "peluncur@uji.id"
	await reg.submit()
	_check(not ls.logged_in() and reg.msg.text.contains("tidak sama"), "kata sandi ulangan berbeda ditolak di HP")
	reg.pass2_edit.text = "sandi-peluncur-1"
	await reg.submit()
	_check(ls.logged_in() and ls.stack == ["menu", "profile"], "daftar: langsung masuk dan membuka Profil")
	var v: Dictionary = ls.screen.values
	_check(v.Nama.text == "Peluncur_Uji" and v.Email.text == "peluncur@uji.id" and v.Bergabung.text.contains(str(Time.get_date_dict_from_system().year)) and v.Server.text == "Tersambung",
		"Profil: nama, email, tanggal bergabung, server (%s)" % v.Bergabung.text)
	_check(str(ses.saved_name) == "Peluncur_Uji", "nama akun disimpan Session (dipakai juga The Last Dragon)")
	await ls.load_account()
	_check(ls.logged_in() and ls.screen.values.Email.text == "peluncur@uji.id", "Profil dimuat ulang dari server")
	ls.screen.edit_btn.pressed.emit()
	var ed = ls.screen
	_check(ls.stack == ["menu", "profile", "edit"] and ed.name_edit.text == "Peluncur_Uji" and ed.email_edit.text == "peluncur@uji.id" and ed.pass_edit.text == "", "Edit profil terisi data sekarang")
	await ed.submit()
	_check(ed.msg.text.contains("Belum ada yang diubah"), "tanpa perubahan tidak dikirim")
	ed.name_edit.text = "Peluncur_Baru"
	ed.email_edit.text = "Baru@Uji.ID"
	await ed.submit()
	_check(ed.msg.text.contains("kata sandi"), "tanpa kata sandi tidak dikirim")
	ed.pass_edit.text = "salah-sandi-123"
	await ed.submit()
	_check(ls.logged_in() and ls.stack[-1] == "edit" and ed.msg.text == "kata sandi salah", "kata sandi salah: ditolak, tetap masuk (%s)" % ed.msg.text)
	ed.pass_edit.text = "sandi-peluncur-1"
	await ed.submit()
	_check(ls.stack == ["menu", "profile"] and ls.screen.values.Nama.text == "Peluncur_Baru" and ls.screen.values.Email.text == "baru@uji.id", "Edit profil tersimpan dan kembali ke Profil (%s)" % ls.screen.msg.text)
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	_check(str(cfg.get_value("auth", "name")) == "Peluncur_Baru", "nama baru tersimpan di HP")
	ls.open("edit")
	ls.screen.avatar_btn.pressed.emit()
	_check(ls.stack == ["menu", "profile", "edit", "avatar"] and ls.screen.tiles.size() == 12, "Pilih avatar: layar sendiri, 12 pilihan")
	await ls.screen.choose("tidak_ada")
	_check(ls.stack[-1] == "avatar" and ls.screen.msg.text.contains("tidak dikenal"), "ID avatar tak dikenal ditolak server")
	ls.screen.tiles["naga"].pressed.emit()
	for i in 40:
		if ls.stack[-1] == "profile":
			break
		await _wait(0.1)
	var Av = load("res://launcher/scripts/pengaturan/avatar.gd")
	_check(ls.stack == ["menu", "profile"] and ls.avatar() == "naga" and ls.screen.avatar_pic.texture == Av.texture("naga"), "avatar tersimpan tanpa kata sandi & tampil di Profil")
	ls.back()
	_check(ls.screen.avatar_pic.visible and ls.screen.avatar_pic.texture == Av.texture("naga"), "avatar tampil di tombol Akun")
	_check(Av.texture("tidak_ada") == Av.texture("bawaan") and Av.texture("") == Av.texture("bawaan") and Av.texture("naga") != Av.texture("bawaan"), "ID tak dikenal -> gambar bawaan")
	ls.open("profile")
	ls.open("edit")
	ls.screen.password_btn.pressed.emit()
	var pw = ls.screen
	_check(ls.stack == ["menu", "profile", "edit", "password"], "Ganti kata sandi: layar sendiri dari Edit profil")
	pw.old_edit.text = "sandi-peluncur-1"
	pw.new_edit.text = "sandi-peluncur-2"
	pw.new2_edit.text = "sandi-peluncur-2"
	await pw.submit()
	_check(ls.stack == ["menu", "profile"] and ls.screen.msg.text.contains("Kata sandi diganti"), "kata sandi diganti, kembali ke Profil")
	ls.screen.logout_btn.pressed.emit()
	_check(ls.logged_in() and ls.screen.logout_btn.text.contains("Yakin"), "Keluar minta ketukan kedua")
	await ls.screen.logout()
	_check(not ls.logged_in() and str(api_node.token) == "" and ls.stack == ["menu", "login"] and ls.screen.name_edit.text == "", "keluar: token dihapus, layar Masuk tampil")
	ls.screen.name_edit.text = "Peluncur_Uji"
	ls.screen.pass_edit.text = "sandi-peluncur-2"
	await ls.screen.submit()
	_check(not ls.logged_in() and ls.screen.msg.text.contains("salah"), "nama lama tidak bisa dipakai masuk (%s)" % ls.screen.msg.text)
	ls.screen.name_edit.text = "Peluncur_Baru"
	await ls.screen.submit()
	_check(ls.logged_in() and ls.stack == ["menu", "profile"] and ls.screen.values.Nama.text == "Peluncur_Baru", "masuk dengan nama baru berhasil")
	ls.close()
	await _wait(0.1)
	_check(launcher.settings == null and quit_on_go_back, "Pengaturan ditutup, kembali ke daftar game")

	print("== Sesi berakhir")
	api_node.token = "0".repeat(64)
	launcher.open_settings()
	ls = launcher.settings
	ls.open_account()
	for i in 40:
		if ls.stack[-1] == "login":
			break
		await _wait(0.1)
	_check(ls.stack == ["menu", "login"] and str(api_node.token) == "" and ls.screen.name_edit.text == "Peluncur_Baru" and ls.screen.msg.text.contains("Sesi sudah berakhir"),
		"token ditolak: layar Masuk dengan pesan, nama sudah terisi")
	ls.close()
	await _wait(0.1)


func _wait_check(ls: Node) -> void:
	for i in 40:
		if not ls.checking_update:
			return
		await _wait(0.1)


## Pengganti android.app.DownloadManager untuk menguji keputusan download_manager.gd (panggilan Java-nya
## sendiri hanya bisa diuji di HP).
class FakeSystem extends RefCounted:
	var status := 2
	var received := 0
	var src := PackedByteArray()
	var enqueued := 0
	var removed: Array = []
	var broken := false
	func enqueue(_url: String, _title: String, file_name: String) -> Variant:
		if broken:
			return null
		enqueued += 1
		return {"id": 7, "path": ProjectSettings.globalize_path("user://" + file_name)}
	func query(_id: int) -> Variant:
		return {"status": status, "received": received, "total": src.size(), "reason": 1008}
	func remove(id: int) -> void:
		removed.append(id)


## Unduhan & katalog tetap beres saat ditinggal (0.88.0).
func _background_tests() -> void:
	print("== Unduhan berjalan saat memainkan game lain")
	var dl: Node = GM.downloads
	Engine.max_fps = 8  # server lokal terlalu cepat: satu potongan 64 KiB per frame
	dl.throttle_bytes_per_poll = 4096
	GM.install("adventure")
	for i in 100:
		if not GM.progress_of("adventure").is_empty():
			break
		await _wait(0.05)
	GM.play("education_smp")
	await _wait_scene("res://games/education_smp/main.tscn")
	var p1: int = GM.progress_of("adventure")[0]
	await _wait(0.5)
	var p2: int = GM.progress_of("adventure")[0]
	_check(p2 > p1, "progres bertambah selama SMP dimainkan (%d -> %d)" % [p1, p2])
	await GM.exit_to_launcher()
	await _wait_scene("res://launcher/scenes/main_menu.tscn")
	await _wait(0.2)
	current_scene._select("adventure")
	_check(current_scene._d_bar.visible and current_scene._d_bar.value > 0 and current_scene._b_cancel.visible, "kembali ke launcher: progres masih tampil (%s)" % current_scene._d_bar_label.text)

	print("== Aplikasi dibekukan Android (koneksi mati selama ditinggal)")
	var job: Dictionary = dl._jobs["adventure"]
	(job.http as HTTPClient).close()
	dl._last_process = Time.get_ticks_msec() - 600000
	job.last = Time.get_ticks_msec() - 600000
	await _wait(0.6)
	_check(GM.game("adventure").state == State.DOWNLOADING and int(GM.progress_of("adventure")[0]) >= p2, "kembali setelah 10 menit: unduhan menyambung sendiri, tidak gagal")

	print("== Koneksi mati terlalu lama -> gagal dengan jelas, lanjut saat aplikasi kembali")
	var good: String = GM.api.base_url_override
	job = dl._jobs["adventure"]
	job.url = str(job.url).replace(good, "http://127.0.0.1:1")
	(job.http as HTTPClient).close()
	var e: Dictionary = await _wait_idle("adventure", 15.0)
	_check(e.state == State.ERROR and str(e.reason).contains("dilanjutkan") and str(e.reason).contains("3 kali"), "setelah batas percobaan: %s" % e.reason)
	dl.throttle_bytes_per_poll = 0
	GM.on_app_resumed()
	e = await _wait_idle("adventure")
	_check(e.state == State.INSTALLED, "aplikasi kembali tampil: dilanjutkan otomatis sampai terpasang (%s)" % e.reason)
	_check(GM._wanted.is_empty(), "tidak ada unduhan tertunda tersisa")

	print("== Batal saat mengunduh")
	GM.uninstall("adventure")
	dl.throttle_bytes_per_poll = 4096
	GM.install("adventure")
	await _wait(0.5)
	GM.cancel("adventure")
	await _wait(0.1)
	_check(GM.game("adventure").state == State.ERROR and not GM._wanted.has("adventure") and not dl.is_active("adventure"), "dibatalkan pemain: tidak dilanjutkan sendiri")
	dl.throttle_bytes_per_poll = 0

	Engine.max_fps = 0
	print("== Katalog terputus saat ditinggal")
	GM.api.base_url_override = "http://127.0.0.1:1"
	var ok: bool = await GM.refresh_catalog()
	_check(not ok and GM.registry.catalog.has("education_sd") and GM.catalog_retrying(), "gagal: katalog lama tetap dipakai dan dijadwalkan dicoba lagi")
	_check(current_scene._net_label.text.contains("Menyambung ulang"), "launcher: %s" % current_scene._net_label.text)
	GM.api.base_url_override = good
	GM.on_app_resumed()
	for i in 50:
		if GM.online:
			break
		await _wait(0.1)
	_check(GM.online and not GM.catalog_retrying() and GM.last_catalog_error == "", "aplikasi kembali: katalog otomatis dimuat lagi")

	print("== Pengunduh sistem Android (tiruan)")
	var fake := FakeSystem.new()
	fake.src.resize(5000)
	var res: Array = []
	var fin := func(id: String, okk: bool, err: String, _p: String) -> void: res.append([id, okk, err])
	dl.finished.connect(fin)
	dl.system = fake
	var dest := "user://uji_sistem.bin"
	DirAccess.remove_absolute(dest)
	_check(dl.start_url("uji", "https://127.0.0.1:1/a.bin", dest, 5000) == "" and fake.enqueued == 1, "https: diserahkan ke pengunduh Android")
	fake.received = 1234
	await _wait(0.7)
	_check(dl.progress_of("uji") == [1234, 5000], "progres dibaca dari Android")
	# Aplikasi ditutup & dibuka lagi: pengunduh baru menemukan unduhan yang sama lewat catatan di disk.
	dl._jobs.erase("uji")
	var dl2: Node = load("res://core/download_manager.gd").new()
	root.add_child(dl2)
	dl2.system = fake
	dl2.finished.connect(fin)
	dl2.start_url("uji", "https://127.0.0.1:1/a.bin", dest, 5000)
	_check(fake.enqueued == 1 and dl2.progress_of("uji") == [1234, 5000], "aplikasi dibuka ulang: unduhan Android ditemukan lagi, bukan diulang")
	var sf := FileAccess.open(str(dl2._system.uji.path), FileAccess.WRITE)
	sf.store_buffer(fake.src)
	sf.close()
	fake.status = 8
	await _wait(0.8)
	_check(res == [["uji", true, ""]] and SecurityManager.file_size(dest) == 5000 and fake.removed == [7] and dl2._system.is_empty(), "selesai: berkas diambil dan catatan Android dibersihkan")
	dl2.queue_free()
	dl._system.clear()
	DirAccess.remove_absolute(dest)
	res.clear()
	fake.status = 16
	dl.start_url("uji", "https://127.0.0.1:1/a.bin", dest, 5000)
	for i in 60:
		if not res.is_empty():
			break
		await _wait(0.1)
	_check(res.size() == 1 and not res[0][1] and str(res[0][2]).contains("tidak terjangkau"), "pengunduh Android gagal: beralih ke pengunduh aplikasi (%s)" % [res])
	res.clear()
	fake.broken = true
	dl.start_url("uji", "https://127.0.0.1:1/a.bin", dest, 5000)
	_check(dl._jobs.uji.phase != dl.Phase.SYSTEM, "panggilan Java gagal (null): langsung memakai pengunduh aplikasi")
	dl.cancel("uji")
	fake.broken = false
	fake.enqueued = 0
	dl.start("uji", good, "/v1/games/education_smp/download", dest, 5000)
	_check(fake.enqueued == 0, "http:// LAN tidak diserahkan ke Android (ditolak sistem)")
	dl.cancel("uji")
	dl.system = null
	dl.finished.disconnect(fin)

	print("== Pengalihan alamat (rilis GitHub) & sisa APK")
	var man: Dictionary = GM.registry.catalog["education_smp"]
	var srv := TCPServer.new()
	srv.listen(0, "127.0.0.1")
	dl.start_url("alih", "http://127.0.0.1:%d/rilis.apk" % srv.get_local_port(), dest, int(man.size))
	var peer: StreamPeerTCP
	for i in 100:
		if srv.is_connection_available():
			peer = srv.take_connection()
			await _wait(0.2)
			peer.poll()
			peer.put_data(("HTTP/1.1 302 Found\r\nLocation: %s/v1/games/education_smp/download\r\nContent-Length: 0\r\n\r\n" % good).to_utf8_buffer())
			break
		await _wait(0.05)
	for i in 50:
		if not dl.is_active("alih"):
			break
		await _wait(0.1)
	_check(SecurityManager.file_sha256(dest) == str(man.sha256), "unduhan mengikuti pengalihan dan isinya utuh")
	DirAccess.remove_absolute(dest)
	_check(dl.start_url("alih", "http://contoh.com/a.apk", dest, 10) != "", "http ke alamat umum ditolak")
	var Up = load("res://scripts/updater.gd")
	for t: Array in [["v99.0.0", true], ["v0.1.0", false]]:
		for f: String in [Up.SAVE_PATH, Up.INFO_PATH]:
			var w := FileAccess.open(f, FileAccess.WRITE)
			w.store_string(JSON.stringify({"tag": t[0]}))
			w.close()
		Up.cleanup()
		_check(FileAccess.file_exists(Up.SAVE_PATH) == t[1], "APK %s %s" % [t[0], "dipertahankan (belum dipasang)" if t[1] else "dihapus (sudah terpasang)"])


## Papan ketik HP (0.88.1). `nyata` = bagian layar yang benar-benar tertutup; yang dilaporkan Godot boleh lebih kecil.
func _kb_visible(c: Control, nyata: float) -> bool:
	var r := c.get_global_rect()
	return r.position.y >= -0.5 and r.end.y <= root.get_visible_rect().size.y * (1.0 - nyata) + 0.5


func _kb_open(ls: Node, id: String, field: String) -> LineEdit:
	var st: Array[String] = ["menu", id]
	ls.stack = st
	ls._show()
	await _wait(0.05)
	var e: LineEdit = ls.screen.find_child(field, true, false)
	e.grab_focus()
	return e


func _kb_close(ls: Node) -> void:
	var f := root.gui_get_focus_owner()
	if f != null:
		f.release_focus()
	ls.keyboard.sim = 0.0
	await _wait(0.3)


func _keyboard_tests(ls: Node) -> void:
	var kb: Node = ls.keyboard
	var H: float = root.get_visible_rect().size.y
	var ukuran := "%dx%d" % [root.get_visible_rect().size.x, H]
	kb.sim = 0.0
	# Semua layar x semua isian x tinggi 45-65%, dan tinggi yang dilaporkan 15% lebih kecil daripada kenyataan.
	for id: String in ["login", "register", "edit", "password", "address"]:
		var names: Array = []
		var st: Array[String] = ["menu", id]
		ls.stack = st
		ls._show()
		for e: LineEdit in ls.screen.find_children("*", "LineEdit", true, false):
			names.append(str(e.name))
		var bad: Array = []
		for n: String in names:
			for nyata: float in [0.45, 0.55, 0.65]:
				for lapor: float in [nyata, nyata - 0.15]:
					var e: LineEdit = await _kb_open(ls, id, n)
					kb.sim = H * lapor
					await _wait(0.08)
					if not _kb_visible(e, nyata):
						bad.append("%s %.2f/%.2f y=%d" % [n, lapor, nyata, e.get_global_rect().end.y])
					await _kb_close(ls)
		_check(bad.is_empty() and not names.is_empty(), "papan ketik %s %s: %d isian terlihat pada 45-65%%, juga bila tinggi dilaporkan kurang %s" % [ukuran, id, names.size(), bad])
	for t: Array in [["login", "Sandi"], ["register", "Sandi2"], ["edit", "Nama"], ["edit", "Sandi"], ["password", "Baru2"], ["address", "Url"]]:
		await _kb_open(ls, t[0], t[1])
		kb.sim = H * 0.4
		await _wait(0.08)
		_check(_kb_visible(ls.screen.primary, 0.6), "papan ketik %s: tombol utama %s terlihat dari isian %s (60%%, dilaporkan 40%%)" % [ukuran, t[0], t[1]])
		await _kb_close(ls)

	var e: LineEdit = await _kb_open(ls, "edit", "Sandi")
	await _wait(0.3)
	kb.sim = H * 0.55
	await _wait(0.08)
	_check(_kb_visible(e, 0.55), "%s: tinggi datang terlambat 0,3 detik" % ukuran)
	await _kb_close(ls)
	e = await _kb_open(ls, "edit", "Sandi")
	for i in 12:
		kb.sim = H * 0.55 * (i + 1) / 12.0
		await process_frame
	await _wait(0.08)
	_check(_kb_visible(e, 0.55), "%s: tinggi naik bertahap" % ukuran)
	var before: int = ls._scroll.scroll_vertical
	kb.sim = H * 0.65
	await _wait(0.08)
	_check(_kb_visible(e, 0.65) and ls._scroll.scroll_vertical == before, "%s: papan ketik meninggi belakangan, isian tetap terlihat tanpa loncat" % ukuran)
	# Pindah isian selagi terbuka: tinggi tidak berubah.
	var nama: LineEdit = ls.screen.find_child("Nama", true, false)
	nama.grab_focus()
	await _wait(0.08)
	_check(_kb_visible(nama, 0.65) and ls._scroll.scroll_vertical < before, "%s: pindah ke isian di atasnya" % ukuran)
	e.grab_focus()
	await _wait(0.08)
	_check(_kb_visible(e, 0.65), "%s: pindah kembali ke bawah" % ukuran)
	# Geseran pemain tidak dilawan, sampai isian diketuk lagi.
	ls._scroll.scroll_started.emit()
	ls._scroll.scroll_vertical = 40
	kb.sim = H * 0.6
	await _wait(0.2)
	_check(ls._scroll.scroll_vertical == 40, "%s: geseran pemain dihormati" % ukuran)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	e.gui_input.emit(tap)
	await _wait(0.08)
	_check(_kb_visible(e, 0.6), "%s: isian diketuk lagi, posisi diatur ulang" % ukuran)
	# Ditutup dengan tombol kembali (fokus tetap ada): posisi semula, tidak menganggap masih terbuka.
	kb.sim = 0.0
	await _wait(0.9)
	_check(ls._scroll.scroll_vertical == 0 and not kb.is_open, "%s: papan ketik ditutup, posisi kembali" % ukuran)
	await _kb_close(ls)
	# Perangkat yang selalu melaporkan 0.
	e = await _kb_open(ls, "edit", "Sandi")
	await _wait(0.75)
	_check(kb.is_open and _kb_visible(e, 0.65) and _kb_visible(ls.screen.primary, 0.65), "%s: tinggi selalu 0 -> perkiraan dipakai" % ukuran)
	await _kb_close(ls)
	_check(not kb.is_open and ls._scroll.scroll_vertical == 0, "%s: selesai mengetik, posisi kembali" % ukuran)
	kb.sim = -1.0


## Server HTTP kecil untuk uji: menjawab /v1/version dengan pengenal tertentu dan mencatat semua permintaan.
class FakeServer extends Node:
	var tcp := TCPServer.new()
	var id := ""
	var seen: Array = []  # permintaan mentah
	var _peers: Array = []
	func start() -> String:
		tcp.listen(0, "127.0.0.1")
		return "http://127.0.0.1:%d" % tcp.get_local_port()
	func leaked(token: String) -> bool:
		return seen.any(func(r: String) -> bool: return r.contains(token) or r.to_lower().contains("authorization:"))
	func _process(_d: float) -> void:
		while tcp.is_connection_available():
			_peers.append([tcp.take_connection(), ""])
		for p: Array in _peers.duplicate():
			var c: StreamPeerTCP = p[0]
			c.poll()
			if c.get_available_bytes() > 0:
				p[1] += c.get_utf8_string(c.get_available_bytes())
			if str(p[1]).contains("\r\n\r\n"):
				seen.append(p[1])
				var body := JSON.stringify({"server": "9.9.9", "api": 1, "server_id": id} if id != "" else {"server": "0.80.0", "api": 1})
				c.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" % [body.length(), body]).to_utf8_buffer())
				_peers.erase(p)
				_done.append(c)
	var _done: Array = []


## Buku alamat: migrasi, duplikat, batas, hapus, token per server (tanpa jaringan).
func _book_tests() -> void:
	print("== Buku alamat server")
	var Book = load("res://scripts/server_book.gd")
	var A := "a".repeat(32)
	var B := "b".repeat(32)
	var lan := "http://192.168.1.5:8090"
	var net := "https://stb.contoh.ts.net:8443"
	var b = Book.new()
	b.path = "user://uji_buku.json"
	DirAccess.remove_absolute(b.path)
	b.load_book("")
	_check(b.servers.is_empty() and b.active_key == "url:", "tanpa alamat: buku kosong")
	b.load_book(lan)
	_check(b.servers.size() == 1 and b.servers[0].url == lan and b.servers[0].name == "Rumah (WiFi)" and b.active_key == "url:" + lan, "migrasi: alamat tunggal versi lama masuk daftar")
	_check(b.add(lan) == "" and b.servers.size() == 1, "alamat sama tidak ditambahkan dua kali")
	b.add(net)
	b.add("http://100.73.1.1:8090")
	b.add("http://192.168.1.6:8090")
	_check(b.servers.map(func(s: Dictionary) -> String: return s.name) == ["Rumah (WiFi)", "Internet", "Tailscale", "Rumah (WiFi) 2"], "nama bawaan dari jenis alamat")
	_check(b.change(net, lan, "x").contains("sudah ada") and b.entry(net).name == "Internet", "ubah menjadi alamat yang sudah ada ditolak")
	_check(b.change(net, net, "  Luar rumah ") == "" and b.label(net) == "Luar rumah", "ubah nama saja")
	# Token terikat server, bukan alamat.
	_check(b.bind(lan, A, "tokA", "Budi").is_empty() and b.active_key == "id:" + A, "server lama memberi pengenal: token tetap, kini terikat server")
	_check(b.bind(net, A, "tokA", "Budi").is_empty(), "alamat lain, server sama: token tetap")
	var t: Dictionary = b.bind("http://192.168.1.6:8090", B, "tokA", "Budi")
	_check(t == {"token": "", "name": ""} and not JSON.stringify(b.tokens).contains("tokB"), "server berbeda: belum masuk")
	t = b.bind(lan, A, "tokB", "Sari")
	_check(t == {"token": "tokA", "name": "Budi"}, "kembali ke server pertama: tokennya sendiri")
	t = b.bind(lan, B, "tokA", "Budi")
	_check(t.token == "tokB" and b.tokens["id:" + A].token == "tokA", "alamat sama tetapi servernya berganti: token ikut server")
	t = b.bind(lan, "", "tokB", "Sari")
	_check(t.token == "" and b.active_key == "url:" + lan, "server tanpa pengenal: token hanya terikat alamatnya")
	var b2 = Book.new()
	b2.path = b.path
	b2.load_book(lan)
	_check(b2.servers == b.servers and b2.active_key == b.active_key and b2.tokens == b.tokens, "tersimpan dan dimuat ulang utuh")
	b2.load_book("http://10.0.0.9:8090")
	_check(b2.active_key == "url:http://10.0.0.9:8090" and b2.servers.size() == 5, "alamat diganti aplikasi versi lama: ikut terbaca, daftar tidak hilang")
	_check(b2.remove("http://10.0.0.9:8090") != "" and b2.servers.size() == 5, "alamat yang sedang dipakai tidak bisa dihapus")
	b2.servers[b2.find(net)].id = A
	b2.servers[b2.find(lan)].id = A
	b2.remove(net)
	_check(b2.tokens.has("id:" + A), "hapus satu alamat: token tetap selama server punya alamat lain")
	b2.remove(lan)
	_check(not b2.tokens.has("id:" + A), "alamat terakhir server dihapus: tokennya ikut dibuang")
	while b2.servers.size() < 10:
		b2.add("http://10.1.0.%d:8090" % b2.servers.size())
	_check(b2.add("http://10.2.0.1:8090").contains("penuh") and b2.servers.size() == 10, "paling banyak 10 alamat")
	var w := FileAccess.open(b.path, FileAccess.WRITE)
	w.store_string("{rusak")
	w.close()
	b2.load_book(lan)
	_check(b2.servers.size() == 1 and b2.servers[0].url == lan, "berkas rusak: alamat aktif tetap ada")
	DirAccess.remove_absolute(b.path)
	for k: Array in [["http://192.168.0.2:8090", "lan"], ["http://100.64.0.1:8090", "tailscale"], ["http://100.20.0.1:8090", "internet"], ["http://stb:8090", "lan"], ["https://x.ts.net:8443", "internet"], ["http://[::1]:8090", "lan"]]:
		_check(ServerAddress.kind(k[0]) == k[1], "jenis alamat %s = %s" % k)


## Layar daftar alamat + pindah server dengan akun sungguhan (server uji, `localhost` = alamat kedua server yang sama).
func _address_tests(launcher: Node) -> void:
	print("== Alamat server: pilih, tambah, ubah, hapus")
	var api := root.get_node("Api")
	var ses := root.get_node("Session")
	var good: String = GM.api.base_url()
	var twin := good.replace("127.0.0.1", "localhost")
	var other := FakeServer.new()
	other.id = "c".repeat(32)
	root.add_child(other)
	var other_url := other.start()
	await api.use_server(good)
	launcher.open_settings()
	var ls = launcher.settings
	ls.open("server")
	_check(ls.screen.list.rows.has(good) and ls.screen.list.rows[good].remove.disabled and ls.screen.list.rows[good].name.text.contains("dipakai"), "alamat lama ada di daftar, bertanda dipakai, tidak bisa dihapus")
	ls.screen.add_btn.pressed.emit()
	_check(ls.stack == ["menu", "server", "address"] and ls.screen.title() == "Tambah alamat", "Tambah: layar sendiri")
	ls.screen.form.url_edit.text = good
	await ls.screen.form.save()
	_check(ls.stack[-1] == "address" and ls.screen.form.status_label.text.contains("sudah ada"), "duplikat ditolak (%s)" % ls.screen.form.status_label.text)
	ls.screen.form.name_edit.text = "Kembaran"
	ls.screen.form.url_edit.text = twin.trim_prefix("http://").to_upper() + "/"
	await ls.screen.form.save()
	_check(ls.stack == ["menu", "server"] and api.book.label(twin) == "Kembaran" and api.base_url == good, "tersimpan setelah dirapikan, belum dipakai (%s)" % ls.screen.msg.text)
	api.book.add(other_url, "Server lain")
	api.book.add("http://127.0.0.1:1", "Mati")
	ls.screen.list.rebuild()
	for i in 60:
		if not ls.screen.list.rows.values().any(func(r: Dictionary) -> bool: return r.status.text == "Mengecek..."):
			break
		await _wait(0.1)
	var st := func(u: String) -> String: return ls.screen.list.rows[u].status.text
	_check(st.call(good).begins_with("Tersambung") and st.call(good).contains("ms") and st.call(twin).begins_with("Tersambung") and st.call("http://127.0.0.1:1") == "Tidak terjangkau", "keadaan tiap alamat (%s / %s)" % [st.call(twin), st.call("http://127.0.0.1:1")])
	_check(api.book.entry(good).id != "" and api.book.entry(good).id == api.book.entry(twin).id and api.book.entry(other_url).id == other.id, "dua alamat server yang sama dikenali")

	print("== Alamat server: token akun")
	var reg: Dictionary = await api.register("Pindah_Uji", "pindah@uji.id", "sandi-pindah-1")
	ls.signed_in(reg.data, "Masuk")
	var tok: String = api.token
	ls.stack.assign(["menu", "server"])
	ls._show()
	await ls.screen.pick(twin)
	_check(api.base_url == twin and api.token == tok and (await api.get_me()).ok, "server sama lewat alamat lain: tidak perlu masuk ulang (%s)" % ls.screen.msg.text)
	await ls.screen.pick("http://127.0.0.1:1")
	_check(api.base_url == twin and api.token == tok and ls.screen.msg.text.contains("Tetap memakai Kembaran"), "alamat mati: tetap di alamat lama (%s)" % ls.screen.msg.text)
	other.seen.clear()
	await ls.screen.pick(other_url)
	await api.get_me()
	await GM.api.progress_get("education_sd")
	_check(api.base_url == other_url and api.token == "" and not ls.logged_in() and ls.screen.msg.text.contains("berbeda"), "server lain: tampil belum masuk (%s)" % ls.screen.msg.text)
	_check(not other.seen.is_empty() and not other.leaked(tok), "token tidak pernah dikirim ke server lain (%d permintaan diperiksa)" % other.seen.size())
	_check(ServerAddress.saved() == other_url, "alamat aktif tetap tersimpan di settings.cfg (dibaca versi lama)")
	await ls.screen.pick(good)
	_check(api.token == tok and ses.saved_name == "Pindah_Uji" and (await api.get_me()).ok, "kembali: langsung masuk lagi sebagai Pindah_Uji")

	# Server di alamat yang SAMA berganti (IP rumah dipakai mesin lain), diketahui saat koneksi putus / aplikasi kembali.
	await ls.screen.pick(other_url)
	api.token = "token-server-lain"
	other.id = "d".repeat(32)
	other.seen.clear()
	GM.on_app_resumed()
	var me: Dictionary = await api.get_me()
	_check(int(me.status) == 401 and api.token == "" and not other.leaked("token-server-lain"), "server di alamat itu berganti: token ditahan, diminta masuk")
	other.id = ""
	other.seen.clear()
	api.token = "token-tanpa-id"
	api.recheck_server()
	await api.get_me()
	_check(not other.leaked("token-tanpa-id"), "server yang tidak lagi memberi pengenal: token ditahan")
	await ls.screen.pick(good)
	_check(api.token == tok, "token server asal tetap utuh")

	print("== Alamat server: ubah & hapus")
	ls.screen.list.rows[good].edit.pressed.emit()
	_check(ls.screen.title() == "Ubah alamat" and ls.screen.form.url_edit.text == good, "Ubah terisi data sekarang")
	ls.screen.form.name_edit.text = "Rumah"
	ls.screen.form.url_edit.text = "http://127.0.0.1:1"
	api.book.remove("http://127.0.0.1:1")
	await ls.screen.form.save()
	_check(ls.stack[-1] == "address" and api.base_url == good and api.book.find(good) >= 0, "alamat aktif diubah ke alamat mati: ditolak, tetap di alamat lama")
	ls.screen.form.url_edit.text = good
	await ls.screen.form.save()
	_check(ls.stack[-1] == "server" and api.book.label(good) == "Rumah" and api.token == tok, "ganti nama alamat aktif")
	ls.screen.list.rows[other_url].remove.pressed.emit()
	_check(ls.screen.list.rows.has(other_url) and ls.screen.list.rows[other_url].remove.text == "Yakin?", "Hapus minta ketukan kedua")
	ls.screen.list.rows[other_url].remove.pressed.emit()
	_check(not ls.screen.list.rows.has(other_url) and api.book.find(other_url) < 0, "alamat dihapus")
	for i in range(api.book.servers.size(), 10):
		api.book.add("http://10.9.0.%d:8090" % i, "Alamat uji nomor %d panjang" % i)
	ls.screen.list.rebuild()
	await _wait(0.1)
	_check(ls.screen.list.rows.size() == 10 and ls._scroll.get_v_scroll_bar().max_value > ls._scroll.size.y, "10 alamat: daftar bisa digulir")
	ls.screen.add_btn.pressed.emit()
	_check(ls.stack[-1] == "server" and ls.screen.msg.text.contains("penuh"), "daftar penuh: Tambah memberi tahu")
	for s: Dictionary in api.book.servers.duplicate():
		if str(s.url).begins_with("http://10.9."):
			api.book.remove(str(s.url))
	ls.close()
	await _wait(0.1)
	await _offer_tests(launcher, good, twin)
	await api.logout()
	api.token = ""
	ses.saved_name = ""
	ses.player = {}
	ses.save_config()
	api.book.remove(twin)
	other.queue_free()


## Tawaran mengunduh lewat wifi rumah.
func _offer_tests(launcher: Node, good: String, twin: String) -> void:
	print("== Tawaran unduh lewat WiFi rumah")
	var api := root.get_node("Api")
	_check(api.book.lan_twins().map(func(s: Dictionary) -> String: return s.url) == [twin] and await launcher._reachable_lan() == twin, "alamat wifi server yang sama ditemukan & terjangkau")
	await launcher.start_install("education_smp")
	_check(launcher.offer == null, "alamat aktif sudah wifi / paket kecil: tidak ada tawaran")
	await _wait_idle("education_smp")
	GM.uninstall("education_smp")
	launcher.offer_always = true
	await launcher.start_install("education_smp")
	_check(launcher.offer != null and not GM.registry.installed.has("education_smp"), "hanya tawaran: belum mengunduh apa pun")
	launcher.offer.find_child("Batal", true, false).pressed.emit()
	_check(GM.game("education_smp").state == State.NOT_INSTALLED, "Batal: tidak mengunduh")
	await _wait(0.05)
	await launcher.start_install("education_smp")
	launcher.offer.find_child("LewatWifi", true, false).pressed.emit()
	for i in 100:
		if GM.downloads._jobs.has("education_smp"):
			break
		await process_frame
	var url := str(GM.downloads._jobs.get("education_smp", {}).get("url", ""))
	var e: Dictionary = await _wait_idle("education_smp")
	_check(url.begins_with(twin + "/") and e.state == State.INSTALLED and api.base_url == good, "paket diunduh lewat wifi (%s), terpasang setelah diperiksa, alamat aktif tetap" % url)
	GM.uninstall("education_smp")
	launcher.offer_always = false
	api.book.servers[api.book.find(twin)].id = "e".repeat(32)
	_check(await launcher._reachable_lan() == "", "alamat wifi milik server lain tidak ditawarkan")
	api.book.servers[api.book.find(twin)].id = api.book.entry(good).id


func _visible_edits(n: Node) -> int:
	return n.find_children("*", "LineEdit", true, false).size()


func _screens(ls: Node) -> int:
	return ls._holder.get_children().filter(func(c: Node) -> bool: return c.has_method("say")).size()


func _menu_sub(b: Button) -> String:
	return (b.find_child("Ket", true, false) as Label).text


## "" bila semua isian/tombol/teks di dalam layar tanpa menggulir, cukup besar, dan tidak bertumpuk.
func _layout_problem(ls: Node, view: Vector2) -> String:
	var ctrls: Array = []
	for c: Control in ls.screen.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or not (c is LineEdit or c is Button or c is Label):
			continue
		var r := c.get_global_rect()
		if r.position.x < 0 or r.position.y < 0 or r.end.x > view.x + 0.5 or r.end.y > view.y + 0.5:
			return "%s keluar layar %s" % [c.name, r]
		if c is Label:
			continue
		var fs := c.get_theme_font_size("font_size")
		if r.size.y < 80 or fs < 28:
			return "%s terlalu kecil (tinggi %d, huruf %d)" % [c.name, r.size.y, fs]
		if c is Button and c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 16:
			return "teks tombol %s terpotong" % c.name
		for o: Rect2 in ctrls:
			if o.grow(-1).intersects(r):
				return "%s bertumpuk" % c.name
		ctrls.append(r)
	return ""


## Kartu game: menggeser di atasnya tidak memilih, ketukan memilih (0.89.1).
func _card_drag_tests(launcher: Node) -> void:
	var ids: Array = launcher._cards.keys()
	launcher._select(ids[0])
	var card: Control = launcher._cards[ids[1]]
	_check(card.mouse_filter == Control.MOUSE_FILTER_PASS, "geseran di atas kartu diteruskan ke daftar")
	for geser in [60.0, 0.0]:
		for tekan in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = tekan
			e.global_position = Vector2(200, 300 - (0.0 if tekan else geser))
			card.gui_input.emit(e)
		_check(launcher._selected == (ids[0] if geser > 0.0 else ids[1]), "kartu %s" % ("digeser: pilihan tetap" if geser > 0.0 else "diketuk: terpilih"))


func _phase_install() -> void:
	print("== Launcher tanpa katalog / sebelum online")
	var ids: Array = []
	for e: Dictionary in GM.games():
		ids.append(e.id)
	_check(not ids.has("adventure") or GM.game("adventure").state == State.NOT_INSTALLED, "The Last Dragon belum terpasang sebelum katalog (bukan bawaan APK lagi)")
	_check(not ResourceLoader.exists("res://games/adventure/scenes/login.tscn"), "The Last Dragon tidak ada di APK (harus diunduh)")
	_check(not ResourceLoader.exists("res://games/education_sd/main.tscn"), "game SD tidak ada di APK (harus diunduh)")

	print("== Katalog server")
	var ok: bool = await GM.refresh_catalog()
	_check(ok and GM.online, "katalog bertanda tangan diterima, status online")
	_check(GM.game("education_sd").state == State.NOT_INSTALLED, "SD: NOT_INSTALLED")
	_check(GM.game("education_smp").state == State.NOT_INSTALLED, "SMP: NOT_INSTALLED")
	_check(GM.game("adventure").state == State.NOT_INSTALLED and GM.game("adventure").type == "download", "The Last Dragon: game unduhan, NOT_INSTALLED")
	_check(FileAccess.file_exists(GameRegistry.CATALOG_PATH), "katalog disimpan untuk offline")
	_check(GM.registry.accept_catalog("{\"games\":[]}".to_utf8_buffer(), "AAAA") != "" and GM.registry.catalog.has("education_sd"),
		"katalog palsu ditolak dan katalog lama tetap dipakai")

	print("== Launcher (scene)")
	change_scene_to_file("res://launcher/scenes/main_menu.tscn")
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "launcher terbuka")
	await _wait(0.5)
	var launcher = current_scene
	_check(launcher._cards.has("adventure") and launcher._cards.has("education_sd") and launcher._cards.has("education_smp"),
		"launcher menampilkan The Last Dragon + game unduhan lain")
	_card_drag_tests(launcher)
	var sd_m: Dictionary = GM.game("education_sd").manifest
	_check(str(sd_m.get("icon_sha256", "")).length() == 64, "manifest SD bertanda tangan memuat icon_sha256")
	var icon_rect: TextureRect = null
	for i in 30:
		icon_rect = launcher._cards["education_sd"].find_child("Icon", true, false)
		if icon_rect.texture != null:
			break
		await _wait(0.1)
	_check(icon_rect.texture != null and icon_rect.texture.get_width() > 0, "ikon game SD diunduh dari server & tampil di kartu sebelum dipasang")
	var cached := Array(DirAccess.get_files_at(launcher.ICON_DIR)).filter(func(f: String) -> bool: return f.begins_with("education_sd-"))
	_check(cached.size() == 1, "ikon disimpan di user://icons untuk offline")
	_check(Array(DirAccess.get_files_at(launcher.ICON_DIR)).any(func(f: String) -> bool: return f.begins_with("adventure-")),
		"ikon The Last Dragon juga diunduh & disimpan")
	var raw := FileAccess.get_file_as_bytes(launcher.ICON_DIR + cached[0])
	_check(launcher._png_texture(raw, "0".repeat(64)) == null, "ikon dengan sha256 berbeda dari manifest ditolak")
	launcher._select("education_sd")
	_check(launcher._b_download.visible and not launcher._b_play.visible, "SD: tombol DOWNLOAD tampil, MAINKAN tidak")
	launcher._select("adventure")
	_check(launcher._b_download.visible and not launcher._b_play.visible, "The Last Dragon: tombol DOWNLOAD tampil, MAINKAN tidak")

	await _settings_tests(launcher)

	print("== Unduhan putus lalu menyambung sendiri (HTTP Range)")
	GM.downloads.retry_delays = [0.3, 0.3, 0.3]
	var first_progress := [-1]
	var notes: Array = []
	var note_cb := func(id: String) -> void: notes.append(GM.download_note(id))
	var cb := func(id: String, r: int, _t: int) -> void:
		if id == "education_sd" and not notes.is_empty() and first_progress[0] < 0:
			first_progress[0] = r
	GM.downloads.note_changed.connect(note_cb)
	GM.download_progress.connect(cb)
	GM.downloads.fail_after_bytes = 60000
	GM.downloads.throttle_bytes_per_poll = 16384
	GM.install("education_sd")
	var part := "user://user_data/cache/downloads/education_sd-%s.part" % V1
	for i in 100:
		if not notes.is_empty():
			break
		await _wait(0.02)
	var have := SecurityManager.file_size(part)
	_check(have >= 60000 and GM.game("education_sd").state == State.DOWNLOADING, "putus: berkas sementara disimpan (%d byte), status tetap mengunduh" % have)
	_check(not notes.is_empty() and str(notes[0]).contains("menyambung lagi (1/3)") and not GM.registry.installed.has("education_sd"), "keterangan jelas: %s" % [notes])
	var e: Dictionary = await _wait_idle("education_sd")
	GM.download_progress.disconnect(cb)
	GM.downloads.note_changed.disconnect(note_cb)
	GM.downloads.throttle_bytes_per_poll = 0
	_check(first_progress[0] >= have, "unduhan dilanjutkan dari byte %d, bukan dari 0" % first_progress[0])
	_check(e.state == State.INSTALLED, "SD: INSTALLED setelah verifikasi (" + str(e.state_name) + " " + str(e.reason) + ")")
	_check(not FileAccess.file_exists(part), "berkas sementara dibersihkan")
	var rec: Dictionary = GM.registry.installed.get("education_sd", {})
	_check(str(rec.get("package_path", "")).begins_with("user://user_data/packages/education_sd/"), "paket di folder namespace game")

	print("== Paket rusak di server ditolak (SHA-256)")
	var cat_dir := OS.get_environment("TEST_CATALOG")
	var srv_pck := cat_dir + "/education_smp/education_smp-%s.pck" % str(GM.registry.catalog["education_smp"].version)
	var orig := FileAccess.get_file_as_bytes(srv_pck)
	var broken := orig.duplicate()
	broken[broken.size() - 100] = broken[broken.size() - 100] ^ 0xFF
	var wf := FileAccess.open(srv_pck, FileAccess.WRITE)
	wf.store_buffer(broken)
	wf.close()
	GM.install("education_smp")
	e = await _wait_idle("education_smp")
	_check(e.state == State.ERROR and str(e.reason).contains("SHA-256"), "SMP rusak ditolak: " + str(e.reason))
	_check(not GM.registry.installed.has("education_smp"), "paket rusak tidak tercatat terpasang")
	wf = FileAccess.open(srv_pck, FileAccess.WRITE)
	wf.store_buffer(orig)
	wf.close()

	print("== Manifest bertanda tangan salah ditolak")
	var sig_path := cat_dir + "/education_smp/manifest.sig"
	var real_sig := FileAccess.get_file_as_string(sig_path)
	var sf := FileAccess.open(sig_path, FileAccess.WRITE)
	sf.store_string(FileAccess.get_file_as_string(cat_dir + "/education_sd/manifest.sig"))
	sf.close()
	GM.install("education_smp")
	e = await _wait_idle("education_smp")
	_check(e.state == State.ERROR and str(e.reason).contains("Tanda tangan"), "manifest dengan tanda tangan salah ditolak")
	sf = FileAccess.open(sig_path, FileAccess.WRITE)
	sf.store_string(real_sig)
	sf.close()

	print("== Paket untuk namespace lain ditolak")
	var sd_pck := str(GM.registry.installed.education_sd.package_path)
	var info := PckReader.read(sd_pck)
	_check(info.ok and PckReader.check_paths(info.files, "education_sd") == "", "PCK SD sah untuk namespace education_sd")
	_check(PckReader.check_paths(info.files, "education_smp") != "", "PCK SD ditolak bila diaku sebagai education_smp")
	_check(PckReader.check_paths([{"path": "scripts/login.gd", "flags": 0}, {"path": "games/x/a", "flags": 0}], "x") != "", "PCK yang menyentuh skrip aplikasi ditolak")
	_check(PckReader.check_paths([{"path": "games/x/a", "flags": 2}], "x") != "", "PCK berflag hapus ditolak")
	var trunc := "user://uji_potong.pck"
	var tf := FileAccess.open(trunc, FileAccess.WRITE)
	tf.store_buffer(FileAccess.get_file_as_bytes(sd_pck).slice(0, 2000))
	tf.close()
	_check(not PckReader.read(trunc).ok, "PCK terpotong ditolak")

	print("== Pasang SMP (benar)")
	GM.install("education_smp")
	e = await _wait_idle("education_smp")
	_check(e.state == State.INSTALLED, "SMP: INSTALLED")

	print("== Main game SD lalu kembali ke launcher")
	GM.play("education_sd")
	_check(await _wait_scene("res://games/education_sd/main.tscn"), "entry scene SD berjalan dari paket PCK")
	await _wait(0.3)
	var game = current_scene
	_check(GM.active_game_id == "education_sd", "game aktif tercatat")
	_check(game != null and str(game.get("game_id")) == "education_sd" and game.worlds.islands.size() == 6 and game.data.questions.size() >= 200,
		"skrip game + data enam pulau + bank soal dari paket termuat (%d soal)" % (game.data.questions.size() if game != null else 0))
	# Dunia Enam Pulau: buat profil petualang, masuk peta, lalu masuk Pulau 1.
	game.set_profile({"name": "Uji", "grade": 1, "hero": "laki", "outfit": "warna_merah"})
	game.close_modal()
	game.arrive("pulau1")
	await _wait(0.3)
	_check(game.screen == "island" and game.world != null, "dunia 3D Pulau 1 berjalan dari paket PCK")
	var saved := SaveManager.load_progress("education_sd", 3)
	_check(str(saved.data.profile.name) == "Uji" and str(saved.data.world.island) == "pulau1", "progres tersimpan di user_data/progress/education_sd")
	_check(SaveManager.load_progress("education_smp", 1).is_empty(), "progres SMP tidak tercampur")
	await GM.exit_to_launcher()
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "kembali ke launcher")
	_check(GM.active_game_id == "", "tidak ada game aktif di launcher")

	await _background_tests()

	print("== Main SMP setelah SD (game sebelumnya sudah dilepas)")
	GM.play("education_smp")
	_check(await _wait_scene("res://games/education_smp/main.tscn"), "SMP berjalan")
	await _wait(0.2)
	_check(str(current_scene.get("game_id")) == "education_smp", "skrip SMP, bukan SD")
	# Petualangan Hidup SMP 2.0: buat profil, masuk dunia 3D Desa Sukajati dari paket PCK, lalu simpanan skema 2.
	var smp = current_scene
	_check(smp.screen == "judul" and smp.data.questions.size() >= 400 and smp.cerita.misi.size() == 51,
		"bank soal & cerita SMP dari paket termuat (%d soal, %d misi)" % [smp.data.questions.size(), smp.cerita.misi.size()])
	smp.atur_profil("Uji", 7, "putri")
	for i in 600:
		await process_frame
		if smp.screen == "dunia":
			break
	_check(smp.screen == "dunia" and smp.dunia != null and smp.dunia.ada_tokoh("raka"), "dunia 3D Desa Sukajati berjalan dari paket PCK")
	var smp_saved := SaveManager.load_progress("education_smp", 2)
	_check(int(smp_saved.get("schema_version", 0)) == 2 and str(smp_saved.data.profile.name) == "Uji" and smp_saved.data.cerita.misi.has("d01"), "progres SMP skema 2 tersimpan")
	_check(root.get_node_or_null("SDMain") == null, "scene SD sudah dilepas")
	await GM.exit_to_launcher()
	await _wait_scene("res://launcher/scenes/main_menu.tscn")

	print("== The Last Dragon: unduh, pasang, main dari paket")
	if GM.registry.installed.has("adventure"):
		GM.uninstall("adventure")
	GM.install("adventure")
	e = await _wait_idle("adventure")
	_check(e.state == State.INSTALLED, "The Last Dragon: INSTALLED dari paket unduhan (%s)" % e.reason)
	GM.play("adventure")
	_check(await _wait_scene("res://games/adventure/scenes/login.tscn"), "The Last Dragon (layar masuk) terbuka dari paket PCK")
	await _wait(0.5)
	for res_path in ["res://games/adventure/scripts/world3d.gd", "res://games/adventure/scenes/world3d.tscn",
			"res://games/adventure/assets/fonts/LilitaOne-Regular.ttf", "res://games/adventure/assets/items/belati.png",
			"res://games/adventure/assets/ui/judul.jpg", "res://games/adventure/assets/models/alam/barrel.gltf"]:
		_check(ResourceLoader.exists(res_path) and load(res_path) != null, "dari paket termuat: " + res_path.get_file())
	var models_s = load("res://games/adventure/scripts/models.gd")
	_check(str(models_s.glb_path("ksatria")) == "res://assets/models/ksatria.glb" and models_s.has_glb("ksatria"),
		"model karakter bersama dibaca dari APK (paket tidak membawa salinan)")
	var w3d = (load("res://games/adventure/scenes/world3d.tscn") as PackedScene)
	_check(w3d != null and w3d.can_instantiate(), "adegan dunia 3D The Last Dragon dari paket bisa dibuat")
	var has_btn := false
	for b in current_scene.find_children("*", "Button", true, false):
		if (b as Button).text == "Semua Game":
			has_btn = true
	_check(has_btn, "tombol 'Semua Game' ada di beranda Petualangan")

	print("== The Last Dragon tanpa sesi -> layar Masuk launcher -> kembali main")
	var home = current_scene
	_check(home._btn_masuk.visible and home._btn_tamu.visible and not home._btn_continue.visible, "tanpa sesi: main sebagai tamu atau Masuk lewat launcher")
	home._btn_masuk.pressed.emit()
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "Masuk lewat launcher kembali ke launcher")
	await _wait(0.3)
	var l2 = current_scene
	_check(l2.settings != null and l2.settings.stack == ["menu", "login"], "launcher langsung membuka layar Masuk")
	l2.settings.screen.name_edit.text = "Peluncur_Baru"
	l2.settings.screen.pass_edit.text = "sandi-peluncur-2"
	await l2.settings.screen.submit()
	await _wait(0.2)
	_check(l2.settings == null and root.get_node("Api").token != "" and l2._selected == "adventure" and l2._b_play.visible and l2._msg.text.contains("MAINKAN"),
		"setelah masuk: kembali ke daftar game, tinggal MAINKAN (%s)" % l2._msg.text)
	GM.play("adventure")
	await _wait_scene("res://games/adventure/scenes/login.tscn")
	await _wait(0.6)
	home = current_scene
	_check(home._btn_continue.visible and home._btn_continue.text == "Mulai sebagai Peluncur_Baru" and not home._btn_masuk.visible, "game langsung bisa dimulai tanpa login lagi (%s)" % home._btn_continue.text)
	await home._on_continue()
	_check(await _wait_scene("res://games/adventure/scenes/world3d.tscn"), "masuk ke dunia The Last Dragon")
	await _wait(1.0)
	var sb: Node = root.get_node("TldLokal")
	_check(sb.aktif and sb.mesin != null and str(sb.mesin.get_script().resource_path).ends_with("lokal/mesin.gd"), "permainan berjalan di mesin lokal dari paket")
	_check((await sb.api_lokal.shop_sell("ramuan", 1)).ok, "jual ramuan di HP")
	var emas := int(sb.mesin.ekspor().player.state.gold)
	await GM.exit_to_launcher()
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "kembali dari Petualangan ke launcher")
	_check(not sb.aktif and root.get_node("Session").player.get("name", "") == "Peluncur_Baru", "launcher memakai data akunnya lagi")
	for i in 100:
		if not sb._mencadangkan and int(sb.data.cadangan.pada) > 0:
			break
		await _wait(0.1)
	var cad: Dictionary = await GM.api.progress_get("the_last_dragon")
	_check(cad.ok and int(cad.data.data.isi.player.state.gold) == emas, "progres The Last Dragon dicadangkan di latar (emas %d)" % emas)
	_check(current_scene.settings == null, "kembali biasa tidak membuka Pengaturan")
	await root.get_node("Api").logout()
	root.get_node("Api").token = ""
	root.get_node("Session").save_config()

	print("== Paket terpasang diubah di HP -> ditolak saat dimuat ulang")
	var copy_path := "user://uji_salin.pck"
	DirAccess.copy_absolute(sd_pck, copy_path)
	var bytes := FileAccess.get_file_as_bytes(copy_path)
	bytes[100] = bytes[100] ^ 1
	var cf := FileAccess.open(copy_path, FileAccess.WRITE)
	cf.store_buffer(bytes)
	cf.close()
	_check(PackageManager.verify_file(copy_path, GM.registry.installed.education_sd.manifest).contains("SHA-256"), "salinan paket yang diubah ditolak")

	Engine.max_fps = 8
	print("== Aplikasi ditutup saat The Last Dragon baru terunduh sebagian")
	GM.uninstall("adventure")
	GM.downloads.throttle_bytes_per_poll = 4096
	GM.install("adventure")
	for i in 200:
		var p: Array = GM.progress_of("adventure")
		if not p.is_empty() and p[0] > 100000:
			break
		await _wait(0.05)
	_check(GM.game("adventure").state == State.DOWNLOADING and GM.progress_of("adventure")[0] < GM.progress_of("adventure")[1], "ditutup pada %s byte" % [GM.progress_of("adventure")])


# --- Fase 2 (proses baru): update per game + rollback ----------------------------------------------

func _phase_update() -> void:
	print("== Aplikasi dibuka lagi: unduhan yang tertunda dilanjutkan")
	var adv: Dictionary = GM.registry.catalog.adventure
	var part := "user://user_data/cache/downloads/adventure-%s.part" % adv.version
	var have := SecurityManager.file_size(part)
	_check(have > 100000 and have < int(adv.size) and GM._wanted.has("adventure"), "bagian yang terunduh masih ada (%d dari %d)" % [have, adv.size])
	var first := [-1]
	var cb := func(id: String, r: int, _t: int) -> void:
		if id == "adventure" and first[0] < 0:
			first[0] = r
	GM.download_progress.connect(cb)
	GM._resume_wanted()  # dipanggil otomatis saat aplikasi dibuka (di uji: setelah kunci uji dipasang)
	var ea: Dictionary = await _wait_idle("adventure")
	GM.download_progress.disconnect(cb)
	_check(ea.state == State.INSTALLED and first[0] >= have, "dilanjutkan dari byte %d dan terpasang (%s)" % [first[0], ea.reason])

	print("== Update per game")
	var before_smp: Dictionary = GM.registry.installed.education_smp.duplicate(true)
	await GM.refresh_catalog()
	var e: Dictionary = GM.game("education_sd")
	_check(e.state == State.UPDATE_AVAILABLE and e.installed_version == V1 and e.latest_version == V2,
		"SD: UPDATE_AVAILABLE %s -> %s" % [V1, V2])
	_check(GM.game("education_smp").state == State.INSTALLED, "SMP tidak ikut berubah (tetap INSTALLED)")
	_check(GM.game("adventure").state == State.INSTALLED, "Petualangan tidak ikut berubah")
	var progress_before := SaveManager.load_progress("education_sd", 2)
	GM.install("education_sd")
	e = await _wait_idle("education_sd")
	_check(e.state == State.INSTALLED and e.installed_version == V2, "SD diperbarui ke " + V2)
	_check(GM.registry.installed.education_sd.previous.version == V1, "versi %s disimpan untuk rollback" % V1)
	_check(FileAccess.file_exists(str(GM.registry.installed.education_sd.previous.package_path)), "berkas %s masih ada" % V1)
	_check(GM.registry.installed.education_smp.sha256 == before_smp.sha256, "paket SMP tidak diunduh ulang")
	var progress_after := SaveManager.load_progress("education_sd", 2)
	_check(JSON.stringify(progress_after.data) == JSON.stringify(progress_before.data) and not progress_before.is_empty(), "progres SD utuh setelah update")
	GM.play("education_sd")
	_check(await _wait_scene("res://games/education_sd/main.tscn"), "SD %s berjalan" % V2)
	var gj = JSON.parse_string(FileAccess.get_file_as_string("res://games/education_sd/game.json"))
	_check(typeof(gj) == TYPE_DICTIONARY and str(gj.version) == V2, "isi paket yang dimuat adalah versi " + V2)
	await GM.exit_to_launcher()
	await _wait_scene("res://launcher/scenes/main_menu.tscn")

	print("== Rollback")
	var rb: Dictionary = GM.packages.rollback("education_sd")
	_check(rb.ok and GM.registry.installed.education_sd.version == V1, "rollback ke " + V1)
	_check(GM.game("education_sd").state == State.UPDATE_AVAILABLE, "setelah rollback, update %s ditawarkan lagi" % V2)
	var lr: Dictionary = GM.packages.load_game("education_sd")
	_check(not lr.ok and lr.restart_required, "versi lain sudah dimuat di sesi ini -> minta buka ulang aplikasi")

	print("== Hapus game (progres tetap)")
	GM.uninstall("education_smp")
	_check(GM.game("education_smp").state == State.NOT_INSTALLED, "SMP dihapus -> NOT_INSTALLED")
	_check(not DirAccess.dir_exists_absolute("user://user_data/packages/education_smp"), "folder paket SMP dihapus")
	GM.uninstall("adventure")
	_check(GM.game("adventure").state == State.NOT_INSTALLED, "The Last Dragon bisa dihapus seperti game unduhan lain")
	GM.install("adventure")
	e = await _wait_idle("adventure")
	_check(e.state == State.INSTALLED, "The Last Dragon dipasang ulang")
	GM.install("education_smp")
	e = await _wait_idle("education_smp")
	_check(e.state == State.INSTALLED, "SMP dipasang ulang")

	print("== Sinkron progres ke server (akun) dan pulihkan di HP baru")
	var api := root.get_node("Api")
	var req := HTTPRequest.new()
	root.add_child(req)
	var body := JSON.stringify({"name": "MuridUji", "email": "murid@uji.id", "password": "sandi-rahasia-1"})
	req.request(OS.get_environment("GAME_URL") + "/v1/players", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)
	var res: Array = await req.request_completed
	var reg = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	_check(int(res[1]) == 201 and typeof(reg) == TYPE_DICTIONARY and str(reg.get("token", "")) != "", "akun uji dibuat")
	api.token = str(reg.get("token", ""))
	var sd := SaveManager.load_progress("education_sd", 3)
	GM.save_progress("education_sd", sd.data, 3)
	await _wait(1.5)
	_check(not FileAccess.get_file_as_string("user://user_data/registry/sync_pending.json").contains("education_sd"), "progres SD terkirim ke server")
	var srv: Dictionary = await GM.api.progress_get("education_sd")
	_check(srv.ok and str(srv.data.data.profile.name) == "Uji", "server menyimpan progres SD akun ini")
	# HP baru: progres lokal kosong -> dipulihkan dari server.
	for f in ["save.json", "save.json.bak"]:
		DirAccess.remove_absolute(SaveManager.dir_for("education_sd") + "/" + f)
	var restored: Dictionary = await GM.restore_progress_from_server("education_sd", 3)
	_check(str(restored.get("profile", {}).get("name", "")) == "Uji", "progres dipulihkan dari server ke HP")
	var smp_srv: Dictionary = await GM.api.progress_get("education_smp")
	_check(smp_srv.ok and not (smp_srv.data.get("data", {}) as Dictionary).has("world"), "progres SMP di server terpisah dari SD")
	api.token = ""
	req.queue_free()


# --- Fase 3 (proses baru): offline -----------------------------------------------------------------

func _phase_offline() -> void:
	print("== Offline (server mati)")
	GM.api.base_url_override = "http://127.0.0.1:9"
	var ok: bool = await GM.refresh_catalog()
	_check(not ok and not GM.online, "katalog gagal diambil -> offline")
	_check(GM.registry.catalog.has("education_sd"), "katalog terakhir yang sah tetap dipakai")
	change_scene_to_file("res://launcher/scenes/main_menu.tscn")
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "launcher terbuka tanpa server")
	await _wait(0.3)
	var l = current_scene
	l._select("education_sd")
	_check(l._b_play.visible, "MAINKAN tetap tampil saat offline")
	l._select("education_smp")
	_check(GM.game("adventure").state == State.INSTALLED, "The Last Dragon terpasang tetap tersedia saat offline")
	GM.play("education_sd")
	_check(await _wait_scene("res://games/education_sd/main.tscn"), "game unduhan dimainkan offline")
	await _wait(0.3)
	var g = current_scene
	_check(str(g.p.profile.name) == "Uji", "progres lokal terbaca offline")
	g.arrive("pulau1")
	await _wait(0.2)
	_check(g.screen == "island", "Pulau 1 bisa dijelajahi offline")
	g.save()
	_check(FileAccess.file_exists("user://user_data/registry/sync_pending.json"), "progres ditandai untuk sinkron saat online")
	await GM.exit_to_launcher()
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "kembali ke launcher saat offline")

	print("== The Last Dragon dari paket tanpa server dan tanpa akun")
	root.get_node("Api").base_url = "http://127.0.0.1:9"
	root.get_node("Api").token = ""
	GM.play("adventure")
	_check(await _wait_scene("res://games/adventure/scenes/login.tscn"), "The Last Dragon terbuka saat offline")
	await _wait(2.5)
	var tld = current_scene
	_check(tld._btn_continue.text == "Lanjutkan sebagai Peluncur_Baru" and tld._btn_tamu.visible, "petualangan di HP ini bisa dilanjutkan, atau main sebagai tamu (%s)" % tld._home_status.text)
	var s_tamu: String = tld._sb.buat_slot("tamu", "Tamu_Uji")
	tld._sb.isi_slot(s_tamu, {"player": tld.Sambung.pemain_baru("Tamu_Uji")}, "baru")
	tld._on_tamu()
	_check(await _wait_scene("res://games/adventure/scenes/world3d.tscn"), "main sebagai tamu dari paket, server mati")
	await _wait(1.0)
	_check(root.get_node("Session").player.name == "Tamu_Uji" and not current_scene._net_label.visible, "dunia berjalan tanpa peringatan koneksi")
	await GM.exit_to_launcher()
	_check(await _wait_scene("res://launcher/scenes/main_menu.tscn"), "kembali ke launcher")

