extends SceneTree
## Uji The Last Dragon 2 offline. Dijalankan per fase oleh scripts/tld-offline-test.sh (TEST_PHASE).

const Sambung := preload("res://games/the_last_dragon_2/scripts/lokal/sambung.gd")
const Simpanan := preload("res://games/the_last_dragon_2/scripts/lokal/simpanan.gd")
const Cadangan := preload("res://games/the_last_dragon_2/scripts/lokal/cadangan.gd")
const LOGIN := "res://games/the_last_dragon_2/scenes/login.tscn"
const WORLD := "res://games/the_last_dragon_2/scenes/world3d.tscn"
const LAUNCHER := "res://launcher/scenes/main_menu.tscn"
const NAMA := "Naga_Lama"
const SANDI := "sandi-naga-12345"

var _gagal := false
var Api: Node
var Session: Node
var GM: Node
var _putus := 0   # sinyal koneksi/sesi dari Api asli yang sampai ke dunia


## Mesin pengganti sederhana (MESIN=tiruan): cukup untuk menguji simpanan tanpa aturan permainan.
class MesinTiruan extends RefCounted:
	var p := {}
	var b: Variant = null

	func siapkan(player: Dictionary, battle: Variant, _opsi := {}) -> bool:
		p = player.duplicate(true)
		b = battle
		return true

	func ekspor() -> Dictionary:
		return {"player": p, "battle": b, "waktu": {}}

	func panggil(m: String, j: String, isi: Variant) -> Dictionary:
		if m != "GET":
			p.version = int(p.get("version", 1)) + 1
		match j.get_slice("?", 0):
			"/v1/players/me/save":
				for k: String in ["map", "x", "y", "fx", "fz", "yaw"]:
					p.state[k] = isi.state[k]
			"/v1/players/me/outfit":
				p.state.outfit = isi.outfit
			"/v1/shop/buy":
				p.state.gold = int(p.state.gold) - 15
			"/v1/shop/sell":
				p.state.gold = int(p.state.gold) + 6
			"/v1/battle/start":
				b = {"enemy_id": "slime", "enemy_hp": 1}
				return {"status": 201, "data": {"battle": b, "player": p, "status": "ongoing"}}
			"/v1/battle/action":
				b = null
				p.state.xp = int(p.state.get("xp", 0)) + 5
				p.state.gold = int(p.state.gold) + 6
				return {"status": 200, "data": {"battle": null, "player": p, "status": "won"}}
			"/v1/battle":
				return {"status": 404, "data": {"error": "tidak ada"}} if b == null else {"status": 200, "data": {"battle": b, "player": p, "status": "ongoing"}}
			"/v1/wardrobe":
				return {"status": 200, "data": {"cosmetics": []}}
		return {"status": 200, "data": p}


func _initialize() -> void:
	if OS.get_environment("TEST_PHASE") != "terpisah":
		root.set_meta("tld_bawa_lama", true)  # uji alur progres lama; pemain tidak pernah lewat sini
	await process_frame
	Api = root.get_node("Api")
	Session = root.get_node("Session")
	GM = root.get_node("GameManager")
	Session.story_popups = false
	Session.creator_prompt = false
	Api.retry_delay = 0.0
	var fase := OS.get_environment("TEST_PHASE")
	print("== ", fase)
	Api.connection_changed.connect(func(_o: bool) -> void: _putus += 1)
	await call("_" + fase)
	print("HASIL: ", "GAGAL" if _gagal else "LULUS")
	quit(1 if _gagal else 0)


func _cek(ok: bool, label: String) -> void:
	print(("  ok   " if ok else "  GAGAL ") + label)
	if not ok:
		_gagal = true


func _tunggu(syarat: Callable, detik := 15.0) -> bool:
	var t := Time.get_ticks_msec()
	while not syarat.call():
		if Time.get_ticks_msec() - t > detik * 1000.0:
			return false
		await process_frame
	return true


func _sb() -> Node:
	var n := Sambung.pastikan()
	if OS.get_environment("MESIN") == "tiruan":
		n.pabrik_mesin = func() -> RefCounted: return MesinTiruan.new()
	return n


## Buka beranda dan tunggu pemeriksaan server selesai.
func _beranda(url: String) -> Control:
	Api.base_url = url
	Api._verified_url = ""
	_sb()
	change_scene_to_file(LOGIN)
	await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path == LOGIN and current_scene._sb != null)
	var h := current_scene as Control
	await _tunggu(func() -> bool: return not h._testing)
	await create_timer(0.5).timeout
	await _tunggu(func() -> bool: return not _sb()._mencadangkan)
	await create_timer(0.1).timeout
	return h


func _di_dunia() -> bool:
	var ok: bool = await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path == WORLD)
	await create_timer(1.0).timeout
	return ok


func _dialog() -> CanvasLayer:
	await _tunggu(func() -> bool: return current_scene.get_node_or_null("Pilihan") != null, 12.0)
	return current_scene.get_node_or_null("Pilihan")


func _tombol(n: Node) -> Array:
	return n.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree()).map(func(b: Button) -> String: return b.text)


func _pilih(awalan: String) -> void:
	var d := await _dialog()
	if d == null:
		_cek(false, "dialog pilihan muncul untuk: " + awalan)
		return
	for b: Button in d.find_children("*", "Button", true, false):
		if b.text.begins_with(awalan):
			b.pressed.emit()
			return
	_cek(false, "tombol '%s' ada (%s)" % [awalan, _tombol(d)])


## Buang beda bentuk angka (5 dan 5.0) dan kolom bernilai kosong, untuk membandingkan keadaan permainan.
static func _rapi(v: Variant) -> Variant:
	if v is Dictionary:
		var out := {}
		var ks: Array = v.keys()
		ks.sort()
		for k: Variant in ks:
			var x: Variant = _rapi(v[k])
			if x == null or (x is Array and x.is_empty()) or (x is Dictionary and x.is_empty()) or (x is String and x == "") or (x is float and x == 0.0) or (x is bool and not x):
				continue
			out[str(k)] = x
		return out
	if v is Array:
		return (v as Array).map(func(x: Variant) -> Variant: return _rapi(x))
	if v is int:
		return float(v)
	return v


static func _sama(a: Variant, b: Variant) -> bool:
	return JSON.stringify(_rapi(a), "", true, true) == JSON.stringify(_rapi(b), "", true, true)


func _tulis_json(nama: String, v: Variant) -> void:
	var f := FileAccess.open(OS.get_environment("TEST_TMP") + "/" + nama, FileAccess.WRITE)
	f.store_string(JSON.stringify(v, "", true, true))


func _baca_json(nama: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("TEST_TMP") + "/" + nama))


# --- 1. berkas & tanpa jaringan -------------------------------------------------------------------

func _berkas() -> void:
	var s := "uji_berkas"
	for i in range(1, 4):
		_cek(Simpanan.tulis(s, {"rev": i, "player": {"state": {"gold": i}}}) == "", "tulis rev %d" % i)
	var p := Simpanan.jalur(s)
	var utuh := FileAccess.get_file_as_bytes(p)
	var salah := 0
	for n in range(0, utuh.size(), 7):  # berkas utama terpotong di mana pun -> salinan sebelumnya
		var f := FileAccess.open(p, FileAccess.WRITE)
		f.store_buffer(utuh.slice(0, n))
		f.close()
		var r := Simpanan.muat(s)
		if not r.has("data") or int(r.data.rev) != 2 or not r.pulih:
			salah += 1
	_cek(salah == 0, "berkas utama terpotong di %d titik: selalu pulih ke tulisan sebelumnya" % (utuh.size() / 7 + 1))
	var ubah := utuh.duplicate()
	ubah[utuh.size() - 6] = ubah[utuh.size() - 6] ^ 1
	var g := FileAccess.open(p, FileAccess.WRITE)
	g.store_buffer(ubah)
	g.close()
	_cek(int(Simpanan.muat(s).data.rev) == 2, "satu bit berubah: ketahuan dari sha256")
	# Mati di antara dua ganti nama: save.json tidak ada, .tmp (baru) dan .bak (lama) ada.
	DirAccess.remove_absolute(p)
	var t := FileAccess.open(p + ".tmp", FileAccess.WRITE)
	t.store_buffer(utuh)
	t.close()
	_cek(int(Simpanan.muat(s).data.rev) == 3, "mati di antara dua ganti nama: tulisan terbaru tetap terbaca")
	_cek(Simpanan.tulis(s, {"rev": 4, "player": {}}) == "" and int(Simpanan.muat(s).data.rev) == 4, "sesudah itu menulis lagi normal")
	# Folder tidak bisa ditulis.
	_cek(Simpanan._tulis_sah("user://tidak/ada/x.json", {"rev": 1}) != "", "gagal tulis dilaporkan, bukan diam")
	# Indeks rusak disusun ulang dari slot.
	var idx := Simpanan.muat_indeks()
	Simpanan.tulis("tamu_aa", {"rev": 1, "player": {}, "identitas": {"jenis": "tamu", "nama": "Aa"}})
	Simpanan.tulis_indeks(idx)
	for x: String in [Simpanan.INDEKS, Simpanan.INDEKS + ".bak"]:
		var h := FileAccess.open(x, FileAccess.WRITE)
		h.store_string("{rusak")
		h.close()
	var baru := Simpanan.muat_indeks()
	_cek(baru.slot.has("tamu_aa") and baru.slot.tamu_aa.nama == "Aa" and baru.terakhir == "tamu_aa", "indeks rusak: disusun ulang dari simpanan")
	# Batas ukuran server (64 KiB).
	var kecil := Cadangan.bungkus({"rev": 1, "player": {"state": {"gold": 1}}}, "x")
	_cek(kecil.has("isi") and Cadangan.buka(kecil).player.state.gold == 1, "progres biasa dikirim apa adanya")
	var broken := {}
	for i in 4000:
		broken["desa_awal|tong|%d|%d" % [i, i * 7]] = 1750000000 + i
	var besar := Cadangan.bungkus({"rev": 1, "player": {"state": {"broken": broken}}}, "x")
	_cek(besar.has("gz") and JSON.stringify(besar).length() <= Cadangan.BATAS and (Cadangan.buka(besar).player.state.broken as Dictionary).size() == 4000,
		"progres %d KB dimampatkan jadi %d KB dan utuh kembali" % [JSON.stringify(broken).length() / 1024, JSON.stringify(besar).length() / 1024])
	var acak := Crypto.new().generate_random_bytes(200000).hex_encode()
	_cek(Cadangan.bungkus({"rev": 1, "player": {"state": {"x": acak}}}, "x").is_empty(), "di atas batas walau dimampatkan: ditolak dengan jelas, tidak dikirim rusak")
	for d: String in ["uji_berkas", "tamu_aa"]:
		for f2 in DirAccess.get_files_at(Simpanan.DIR + "/" + d):
			DirAccess.remove_absolute(Simpanan.DIR + "/" + d + "/" + f2)
		DirAccess.remove_absolute(Simpanan.DIR + "/" + d)
	for x: String in [Simpanan.INDEKS, Simpanan.INDEKS + ".bak"]:
		DirAccess.remove_absolute(x)


func _tamu_main() -> void:
	var h := await _beranda(OS.get_environment("MATI_URL"))
	_cek(_tombol(h) == ["Semua Game", "Main sebagai tamu", "Masuk lewat launcher", "Pengaturan"], "tanpa akun, tanpa jaringan: %s" % [_tombol(h)])
	_cek(not h._home_status.text.contains("tidak tersambung") and h._home_status.text.contains("tanpa internet"), "pesan beranda: " + h._home_status.text)
	h._on_tamu()
	var d := await _dialog()
	d.isian.text = "a!"
	d._tekan(0)
	_cek(d.galat.visible, "nama tidak sah ditolak: " + d.galat.text)
	d.isian.text = "Rimba_7"
	d._tekan(0)
	_cek(await _di_dunia(), "langsung masuk dunia tanpa akun dan tanpa jaringan")
	_cek(Session.player.name == "Rimba_7" and Api.token == "", "nama pilihan dipakai, tidak ada token")
	var w := current_scene
	_cek(not w._net_label.visible, "tidak ada tulisan koneksi terputus")
	var A: Node = Sambung.api()
	_cek(A != Api and A.online, "skrip game memakai api lokal")
	var hs: Dictionary = await A.set_hero("pemanah")
	_cek(hs.ok, "pilih pahlawan pemanah")
	Session.merge_server_player(hs.data)
	var lk: Dictionary = await A.set_look({"made": true, "hair": "rambut_panjang", "hair_color": "#3a5ac8", "skin_color": "#7a4a2c", "face": "bulat"})
	_cek(lk.ok, "buat penampilan pahlawan (%s)" % str(lk.get("error", "")))
	var bc: Dictionary = await A.warga_talk("penjaga_toko")
	_cek(bc.ok, "bicara dengan warga (%s)" % str(bc.get("error", "")))
	var menang := 0
	for ronde in 12:
		var st: Dictionary = await A.battle_start()
		if not st.ok:
			_cek(false, "mulai pertarungan: " + str(st.error))
			break
		Session.merge_server_player(st.data.player)
		Session.battle = st.data.battle
		change_scene_to_file("res://games/the_last_dragon_2/scenes/battle.tscn")
		await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path.ends_with("battle.tscn"))
		var b := current_scene
		var t0 := Time.get_ticks_msec()
		while not b._finished and Time.get_ticks_msec() - t0 < 60000:
			b._on_action("attack")
			await process_frame
		_cek(b._finished, "pertarungan %d selesai: %s" % [ronde + 1, b._result])
		var disk: Dictionary = Simpanan.muat(_sb().slot)
		_cek(int(disk.data.player.state.get("xp", 0)) == int(_sb().mesin.ekspor().player.state.get("xp", 0)) and disk.data.get("battle") == null, "hasilnya sudah di berkas saat itu juga")
		if b._result == "won":
			menang += 1
		else:
			await A.rest()
		if menang >= 2 and int(Session.player.state.gold) >= 9:
			break
	_cek(menang >= 1, "menang %d kali" % menang)
	change_scene_to_file(WORLD)
	await _di_dunia()
	var me: Dictionary = await A.get_me()
	Session.merge_server_player(me.data)
	var emas := int(me.data.state.gold)
	var jual: Dictionary = await A.shop_sell("ramuan", 1)
	_cek(jual.ok and int(jual.data.state.gold) == emas + 6, "jual ramuan: emas %d -> %d (%s)" % [emas, int(jual.data.get("state", {}).get("gold", -1)), str(jual.get("error", ""))])
	if emas + 6 < 15:
		_cek(false, "emas cukup untuk membeli")
	var beli: Dictionary = await A.shop_buy("ramuan", 1)
	_cek(beli.ok and int(beli.data.state.gold) == emas + 6 - 15, "beli ramuan (%s)" % str(beli.get("error", "")))
	var tidur: Dictionary = await A.rest()
	_cek(tidur.ok or str(tidur.error).to_lower().contains("penuh"), "tidur/istirahat (%s)" % str(tidur.get("error", "HP pulih")))
	var dagang: Dictionary = await A.trades_get()
	_cek(not dagang.ok and str(dagang.error).contains("belum tersedia"), "tukar barang: penjelasan ramah, bukan galat jaringan")
	var akun: Dictionary = await A.sessions_get()
	_cek(not akun.ok and str(akun.error).contains("tamu"), "akun saat tamu: " + str(akun.error))
	w = current_scene
	w.open_ekonomi("dagang")
	await create_timer(0.5).timeout
	_cek(w._ekonomi.find_children("*", "LineEdit", true, false).is_empty() and w._ekonomi._status.text == "", "layar Dagang berisi penjelasan tanpa isian")
	w._ekonomi.close()
	w._locked = false
	# Jalan lalu keluar tanpa menunggu simpan otomatis.
	w._pos += Vector2(0.4, 0.0)
	w._sync_state()
	w._unsaved = true
	var posisi: Vector2 = w._pos
	await w._leave_to_home()
	await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path == LOGIN and current_scene._sb != null)
	await create_timer(0.5).timeout
	h = current_scene
	_cek(_tombol(h)[1] == "Lanjutkan sebagai Rimba_7", "beranda: " + str(_tombol(h)))
	_cek(h._home_status.text.begins_with("Tersimpan di HP"), "status: " + h._home_status.text)
	var isi: Dictionary = _sb().data
	_cek(absf(float(isi.player.state.fx) - posisi.x) < 0.01, "posisi terakhir tersimpan")
	_cek(Session.player.is_empty(), "Session launcher kembali seperti sebelum main")
	_tulis_json("tamu.json", isi.player)


func _tamu_lagi() -> void:
	var h := await _beranda("")
	_cek(h._home_status.text.begins_with("Tersimpan di HP"), "aplikasi dibuka lagi tanpa alamat server: " + h._home_status.text)
	h._on_continue()
	_cek(await _di_dunia(), "lanjut main")
	var me: Dictionary = await Sambung.api().get_me()
	_cek(_sama(me.data.state, _baca_json("tamu.json").state), "seluruh keadaan identik setelah tutup dan buka lagi")
	# Tutup mendadak lewat quit(): perubahan terakhir belum lewat 1 detik.
	await Sambung.api().set_outfit(2)
	var rev := int(_sb().data.rev)
	root.remove_child(_sb())
	_cek(int(Simpanan.muat(_sb_slot_terakhir()).data.player.state.get("outfit", 0)) == 2, "ditutup sebelum 1 detik: tetap tertulis (rev %d)" % rev)


func _sb_slot_terakhir() -> String:
	return str(Simpanan.muat_indeks().terakhir)


# --- 2. kill -9 -----------------------------------------------------------------------------------

func _tulis_terus() -> void:
	var isi := {"player": {"state": {"pad": "x".repeat(20000)}}}
	var r := Simpanan.muat("uji_kill")
	var rev := int(r.get("rev", 0))
	print("MENULIS")
	while true:
		rev += 1
		isi["rev"] = rev
		if Simpanan.tulis("uji_kill", isi) != "":
			break
		printraw("\n%d" % rev)
		if rev % 20 == 0:
			await process_frame


func _tulis_cek() -> void:
	var r := Simpanan.muat("uji_kill")
	var tercatat := int(FileAccess.get_file_as_string(OS.get_environment("TEST_TMP") + "/rev_terakhir"))
	_cek(r.has("data") and int(r.data.rev) >= tercatat and tercatat > 0, "dibunuh saat menulis: rev terbaca %d, terakhir dilaporkan selesai %d" % [int(r.get("rev", -1)), tercatat])


# --- 3. pindahan dari server ----------------------------------------------------------------------

func _masuk() -> void:
	Api.base_url = OS.get_environment("GAME_URL")
	var l: Dictionary = await Api.login(NAMA, SANDI)
	_cek(l.ok, "masuk sebagai " + NAMA)
	Api.token = str(l.data.get("token", ""))
	Session.set_player(l.data.player)
	Session.save_config()
	Api.book.load_book(Api.base_url)


func _daftar() -> void:
	Api.base_url = OS.get_environment("GAME_URL")
	var r: Dictionary = await Api.register(NAMA, "naga@contoh.id", SANDI)
	_cek(r.ok, "daftar akun uji di server")
	Api.token = str(r.data.token)
	Session.set_player(r.data.player)
	Session.save_config()


## Pemain yang progres The Last Dragon pertamanya kaya di server: game kedua mulai dari awal dan tidak mengubahnya.
func _terpisah() -> void:
	await _masuk()
	var h := await _beranda(OS.get_environment("GAME_URL"))
	h._on_continue()
	_cek(await _di_dunia(), "The Last Dragon 2: masuk dunia")
	var st: Dictionary = _sb().mesin.ekspor().player.state
	_cek(int(st.level) == 1 and int(st.gold) < 1000 and _sb().data.asal == "baru", "mulai dari awal (level %d, emas %d)" % [int(st.level), int(st.gold)])


func _pindah() -> void:
	_cek(Api.token != "", "sesi tersimpan")
	var lama: Array = _baca_json("lama.json")
	var state_lama: Dictionary = JSON.parse_string(lama[3])
	var h := await _beranda(OS.get_environment("GAME_URL"))
	_cek(_tombol(h)[1] == "Lanjutkan sebagai " + NAMA, "beranda: " + str(_tombol(h)))
	h._on_continue()
	_cek(await _di_dunia(), "progres server 1.x diambil, masuk dunia")
	var st: Dictionary = _sb().mesin.ekspor().player.state.duplicate(true)
	_tulis_json("beda.json", [_rapi(st), _rapi(state_lama)])
	for k: String in state_lama:
		if not _sama(st.get(k), state_lama[k]):
			_cek(false, "kolom %s berubah: %s -> %s" % [k, str(state_lama[k]), str(st.get(k))])
	_cek(_sama(st, state_lama), "progres identik dengan server: %d kolom, level %d, emas %d" % [state_lama.size(), int(st.level), int(st.gold)])
	_cek(_sb().data.asal == "lama" and not JSON.stringify(_sb().data).contains("naga@contoh.id"), "asal tercatat, email tidak ikut disimpan")
	await GM.exit_to_launcher.call(false)
	GM.active_game_id = "the_last_dragon_2"
	_sb().tutup()
	var r: String = await _sb().cadangkan()
	_cek(r == "" and int(_sb().data.cadangan.pada) > 0, "dicadangkan ke server (%s)" % r)


# --- 4. dua HP ------------------------------------------------------------------------------------

func _hp_kedua() -> void:
	await _masuk()
	var h := await _beranda(OS.get_environment("GAME_URL"))
	h._on_continue()
	_cek(await _di_dunia(), "HP kedua: masuk dunia")
	_cek(_sb().data.asal == "cadangan" and int(_sb().data.player.state.gold) == 4321, "HP kedua memakai cadangan server")
	var j: Dictionary = await Sambung.api().shop_sell("ramuan", 2)
	_cek(j.ok, "main di HP kedua: jual 2 ramuan (%s)" % str(j.get("error", "")))
	_sb().tutup()
	_cek(await _sb().cadangkan() == "", "HP kedua mencadangkan")
	_tulis_json("emas2.json", {"gold": _sb().data.player.state.gold})


func _konflik() -> void:
	var emas2 := int(_baca_json("emas2.json").gold)
	var h := await _beranda(OS.get_environment("MATI_URL"))
	h._on_continue()
	_cek(await _di_dunia(), "HP pertama main lagi tanpa jaringan")
	_cek((await Sambung.api().shop_buy("ramuan", 1)).ok, "beli ramuan di HP pertama")
	_sb().tutup()
	await _tunggu(func() -> bool: return not _sb()._mencadangkan)
	var emas1 := int(_sb().data.player.state.gold)
	_cek(_sb().hasil_cadangan == "jaringan", "cadangan menunggu jaringan")
	h = await _beranda(OS.get_environment("GAME_URL"))
	var d := await _dialog()
	_cek(d != null and _tombol(d).size() == 3, "server punya progres dari HP lain: pemain ditanya")
	var teks := "" if d == null else " ".join(d.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	_cek(teks.contains("%d emas" % (emas1 + 1500)) and teks.contains("%d emas" % (emas2 + 1500)) and teks.contains("Level 9"), "keduanya ditampilkan: " + teks)
	var g: Dictionary = await GM.api.progress_get(Cadangan.ID)
	_cek(int(Cadangan.buka(g.data.data).player.state.gold) == emas2, "server belum ditimpa selama menunggu pilihan")
	_cek(int(_sb().data.player.state.gold) == emas1, "HP belum ditimpa selama menunggu pilihan")
	await _pilih("Pakai yang di HP ini")
	await _tunggu(func() -> bool: return int(_sb().data.cadangan.pada) > 0 and not _sb()._mencadangkan)
	g = await GM.api.progress_get(Cadangan.ID)
	_cek(int(Cadangan.buka(g.data.data).player.state.gold) == emas1, "pilihan HP dikirim ke server")
	var ar := Simpanan.daftar_arsip(_sb().slot)
	_cek(ar.size() == 1 and int(ar[0].data.player.state.gold) == emas2, "progres yang tidak dipilih ada di arsip")
	_tulis_json("emas1.json", {"gold": emas1})


func _hp_kedua_kalah() -> void:
	var emas1 := int(_baca_json("emas1.json").gold)
	var emas2 := int(_baca_json("emas2.json").gold)
	var h := await _beranda(OS.get_environment("GAME_URL"))
	await _pilih("Nanti saja")
	await create_timer(0.2).timeout
	_cek(int(_sb().data.player.state.gold) == emas2 and h._home_status.text.contains("pilih salah satu"), "Nanti saja: tidak ada yang berubah (%s)" % h._home_status.text)
	h._on_continue()
	await _pilih("Pakai yang di server")
	_cek(await _di_dunia(), "HP kedua memakai progres server lalu main")
	_cek(int(Session.player.state.gold) == emas1, "emas ikut progres server: %d" % int(Session.player.state.gold))
	var ar := Simpanan.daftar_arsip(_sb().slot)
	_cek(ar.size() == 1 and int(ar[0].data.player.state.gold) == emas2, "progres HP kedua ada di arsip")
	_sb().tutup()
	h = await _beranda(OS.get_environment("GAME_URL"))
	_cek(_sb().konflik.is_empty() and h._home_status.text.contains("Dicadangkan ke server"), "sesudah memilih tidak ditanya lagi: " + h._home_status.text)
	h._on_arsip()
	await _pilih("Level 9")
	await create_timer(0.2).timeout
	_cek(int(_sb().data.player.state.gold) == emas2 and Simpanan.daftar_arsip(_sb().slot).size() == 2, "arsip bisa dipakai lagi, yang sekarang ikut diarsipkan")


# --- 5. mulai tanpa server ------------------------------------------------------------------------

func _masuk_saja() -> void:
	await _masuk()


func _tanpa_server() -> void:
	var h := await _beranda(OS.get_environment("GAME_URL"))
	_cek(h._home_status.text.contains("Kamu tetap bisa main"), "beranda: " + h._home_status.text)
	h._on_continue()
	var d := await _dialog()
	_cek(d != null and _tombol(d)[0] == "Coba lagi", "server tidak terjangkau: diberi tahu dan ditawari (%s)" % [_tombol(d) if d != null else []])
	await _pilih("Main dulu")
	_cek(await _di_dunia(), "main dulu tanpa server")
	_cek(Session.player.name == NAMA and int(Session.player.state.level) == 1, "petualangan baru atas nama akun")
	_cek((await Sambung.api().shop_sell("ramuan", 1)).ok, "main sebentar")


func _ketemu_lama() -> void:
	var h := await _beranda(OS.get_environment("GAME_URL"))
	var d := await _dialog()
	_cek(d != null, "server terjangkau lagi: progres server ditemukan, pemain ditanya")
	_cek(int(_sb().data.player.state.level) == 1, "progres HP tidak ditimpa diam-diam")
	_cek(str(_sb().konflik.sumber) == "lama", "yang ditemukan: progres 1.x")
	await _pilih("Pakai yang di server")
	await create_timer(0.3).timeout
	h._on_continue()
	_cek(await _di_dunia(), "memakai progres 1.x")
	_cek(int(Session.player.state.level) == 9 and int(Session.player.state.gold) == 4321, "level 9, emas 4321 dari server lama")


# --- 6. tamu -> akun ------------------------------------------------------------------------------

func _tamu_ke_akun() -> void:
	Api.base_url = OS.get_environment("GAME_URL")
	var r: Dictionary = await Api.register("Rimba_Akun", "rimba@contoh.id", SANDI)
	_cek(r.ok, "daftar akun baru")
	Api.token = str(r.data.token)
	Session.set_player(r.data.player)
	Session.save_config()
	var tamu: Dictionary = Simpanan.muat(_sb().slot_tamu()).data
	var h := await _beranda(OS.get_environment("GAME_URL"))
	_cek(_tombol(h)[1] == "Mulai sebagai Rimba_Akun", "beranda akun baru: " + str(_tombol(h)))
	h._on_continue()
	await _pilih("Bawa progres tamu")
	_cek(await _di_dunia(), "progres tamu dibawa ke akun")
	_cek(Session.player.name == "Rimba_Akun" and Session.player.id == str(r.data.player.id), "nama dan id akun dipakai")
	_cek(_sama(_sb().mesin.ekspor().player.state, tamu.player.state), "isi progres tamu utuh")
	_cek(_sb().slot_tamu() == "", "slot tamu tidak bisa dipakai dua kali")
	_sb().tutup()
	_cek(await _sb().cadangkan() == "", "progres dicadangkan ke akun baru")


# --- 7. launcher, putus jaringan, sesi habis -------------------------------------------------------

func _foto_api() -> Dictionary:
	return {"url": Api.base_url, "token": Api.token, "online": Api.online, "buku": Api.book.servers.duplicate(true), "kunci": Api.book.active_key,
		"nama": Session.saved_name, "pemain": JSON.stringify(Session.player), "skrip": Api.get_script().resource_path, "sinyal": Api.session_expired.get_connections().size()}


func _launcher() -> void:
	await _beranda(OS.get_environment("GAME_URL"))
	await _pilih("Pakai yang di HP ini")  # HP lain sudah mencadangkan sejak fase konflik
	await create_timer(0.3).timeout
	for cara: String in ["semua_game", "tombol_kembali", "ganti_adegan"]:
		GM.active_game_id = "the_last_dragon_2"
		var h := await _beranda(OS.get_environment("GAME_URL"))
		var sebelum := _foto_api()
		h._on_continue()
		_cek(await _di_dunia(), "%s: main dari beranda" % cara)
		var slot: String = _sb().slot
		await Sambung.api().set_outfit(1 + randi() % 3)
		match cara:
			"semua_game":
				await GM.exit_to_launcher()
			"tombol_kembali":  # tombol kembali Android di beranda game
				await current_scene._leave_to_home()
				await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path == LOGIN and current_scene._sb != null)
				current_scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			"ganti_adegan":  # tanpa sinyal game_exiting sama sekali
				GM.active_game_id = ""
				change_scene_to_file(LAUNCHER)
		_cek(await _tunggu(func() -> bool: return current_scene != null and current_scene.scene_file_path == LAUNCHER), "%s: kembali ke launcher" % cara)
		await create_timer(0.3).timeout
		var sesudah := _foto_api()
		sebelum.pemain = JSON.stringify(Session.player) if cara == "tombol_kembali" else sebelum.pemain
		_cek(sebelum == sesudah, "%s: Api, token, sinyal, buku server, dan akun launcher utuh" % cara)
		if sebelum != sesudah:
			print(sebelum, "\n", sesudah)
		_cek(not _sb().aktif and _sb().mesin == null, "%s: permainan ditutup" % cara)
		var tolak: Dictionary = await Sambung.api().save(1, {})
		_cek(not tolak.ok and int(tolak.status) == 503, "%s: sisa panggilan game tidak sampai ke server" % cara)
		var me: Dictionary = await Api.get_me()
		_cek(me.ok and int(me.data.state.get("outfit", 0)) == 0, "%s: Api launcher bicara ke server lagi, data lama tidak berubah" % cara)
		_cek(int(Simpanan.muat(slot).data.player.state.outfit) > 0, "%s: progres tersimpan" % cara)


func _sesi_habis() -> void:
	var h := await _beranda(OS.get_environment("MATI_URL"))
	_cek(Api.token != "", "token lama masih ada di HP (kedaluwarsa di server)")
	h._on_continue()
	_cek(await _di_dunia(), "main tanpa jaringan dengan token kedaluwarsa")
	var w := current_scene
	_putus = 0
	Api.base_url = OS.get_environment("GAME_URL")  # jaringan kembali di tengah permainan
	await Sambung.api().set_outfit(3)
	var r: String = await _sb().cadangkan()
	_cek(r == "sesi" or r == "bukan_pemilik", "server menolak token di latar: " + r)
	Api.base_url = OS.get_environment("MATI_URL")  # putus lagi
	Api._verified_url = ""
	_sb().hasil_cadangan = ""
	await _sb().cadangkan()
	for u: String in ["MATI_URL", "GAME_URL", "MATI_URL"]:
		Api.base_url = OS.get_environment(u)
		await Api.health()
	await create_timer(0.5).timeout
	_cek(_putus >= 2, "Api asli memang mencatat putus-sambung (%d kali)" % _putus)
	_cek(current_scene == w and not w._locked and not w._net_label.visible, "permainan tidak berhenti dan tidak ada tulisan koneksi")
	_cek((await Sambung.api().get_me()).ok and not Session.player.is_empty(), "main terus")
	_sb().tutup()
	h = await _beranda(OS.get_environment("GAME_URL"))
	_cek(h._home_status.text.contains("Sesi sudah berakhir") and h._home_status.text.contains("tetap bisa main"), "beranda: " + h._home_status.text)
	_cek(_tombol(h).has("Lanjutkan sebagai " + NAMA) and _tombol(h).has("Masuk lewat launcher"), "tetap bisa lanjut dan bisa masuk lagi: %s" % [_tombol(h)])
	h._on_continue()
	_cek(await _di_dunia() and int(Session.player.state.outfit) == 3, "lanjut main tanpa sesi, progres utuh")
	_sb().tutup()
	await _masuk()
	h = await _beranda(OS.get_environment("GAME_URL"))
	_cek(_ada_akun(h) and h._home_status.text.contains("Dicadangkan ke server"), "masuk lagi: slot yang sama, dicadangkan (%s)" % h._home_status.text)


func _ada_akun(h: Control) -> bool:
	return int(_sb().data.player.state.get("outfit", 0)) == 3 and _tombol(h).has("Lanjutkan sebagai " + NAMA)


func _server_padam() -> void:
	var h := await _beranda(OS.get_environment("GAME_URL"))
	_cek(h._home_status.text.begins_with("Tersimpan di HP"), "server padam: " + h._home_status.text)
	h._show_page("settings")
	_cek(h._server_msg.text.contains("tetap bisa main") and h._simpan_status.text.contains("Dicadangkan ke server"), "Pengaturan: " + h._server_msg.text)
	h._show_page("home")
	h._on_continue()
	_cek(await _di_dunia(), "server padam: tetap main")
	# Ukuran dan lama satu kali simpan.
	var t := Time.get_ticks_usec()
	for i in 20:
		_sb()._kotor = true
		_sb().simpan()
	print("UKUR: simpan rata-rata %.2f ms, berkas %d byte" % [(Time.get_ticks_usec() - t) / 20000.0, FileAccess.get_file_as_bytes(Simpanan.jalur(_sb().slot)).size()])
	# Alamat yang sama ternyata server lain di tengah permainan: Api mengganti token dan mengosongkan Session.player.
	var emas := int(Session.player.state.gold)
	Api._adopt(Api.base_url, "f".repeat(32))
	_cek(Api.token == "" and int(Session.player.get("state", {}).get("gold", -1)) == emas, "server berganti di tengah main: token lama dilepas, permainan tidak terganggu")
	await create_timer(0.5).timeout
	_cek((await Sambung.api().set_outfit(1)).ok, "tetap bisa main")
	Api.token = "a".repeat(64)
	_cek(await _sb().cadangkan() != "" and _sb().hasil_cadangan in ["jaringan", "bukan_pemilik"], "progres tidak dikirim dengan token akun lain (%s)" % _sb().hasil_cadangan)
	_sb().tutup()
	change_scene_to_file(LAUNCHER)
	await create_timer(0.5).timeout
	_cek(Session.player.is_empty(), "launcher tidak memakai data akun server lama")
