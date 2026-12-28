extends Node
## Sambungan The Last Dragon ke mesin lokal (2.0.0): membuka/menutup permainan, menyimpan di HP, dan mencadangkan ke
## server di latar belakang. Rancangan: docs/TLD_OFFLINE.md. Hidup di /root/TldLokal2.
##
## Skrip game memakai Sambung.api() menggantikan autoload Api. Api asli TIDAK diganti atau diubah, jadi launcher dan
## game lain tidak terpengaruh, apa pun cara keluar dari game ini.

const Simpanan := preload("res://games/the_last_dragon_2/scripts/lokal/simpanan.gd")
const Cadangan := preload("res://games/the_last_dragon_2/scripts/lokal/cadangan.gd")
const ApiLokal := preload("res://games/the_last_dragon_2/scripts/lokal/api_lokal.gd")
const ServerAddress := preload("res://scripts/server_address.gd")
const MESIN := "res://games/the_last_dragon_2/scripts/lokal/mesin.gd"
const NAMA := "TldLokal2"  # beda dari game pertama: dua game boleh terpasang dan dimainkan bergantian
const ADEGAN := "res://games/the_last_dragon_2/scenes/"
const GAME_ID := "the_last_dragon_2"
## Meta di /root yang membuat game memakai server langsung seperti 1.x. Hanya untuk uji kontrak klien-server (e2e.gd).
const META_SERVER := "tld_server"
## Meta khusus uji: perlakukan progres game pertama di server sebagai progres lama. Pemain tidak pernah memakainya:
## The Last Dragon 2 selalu mulai dari awal dan tidak menyentuh progres The Last Dragon.
const META_LAMA := "tld_bawa_lama"
const JEDA_TULIS := 1000     # ms: simpanan ditulis paling sering sekali per detik
const JEDA_ULANG := 5000     # ms: coba lagi bila HP gagal menulis
const JEDA_CADANG := 60000   # ms
const JEDA_GAGAL := 120000   # ms: server tidak terjangkau

signal status_berubah

var aktif := false
var slot := ""
var indeks := {}
## Isi save.json slot yang dibuka.
var data := {}
var api_lokal: Node
var mesin: RefCounted
## "" = penyimpanan HP baik; selain itu alasannya.
var galat_simpan := ""
## Keadaan cadangan terakhir: "", "jaringan", "sesi", "konflik", "besar", "bukan_pemilik", "versi", "ditolak", "belum_masuk".
var hasil_cadangan := ""
## Progres lain di server yang menunggu pilihan pemain: {"sumber": "lama"/"cadangan", "isi", "rev_server"}.
var konflik := {}
## Untuk uji: pembuat mesin pengganti.
var pabrik_mesin := Callable()

var _kotor := false
var _perubahan := 0          # mesin.perubahan terakhir yang dilihat
var _tulis_ms := -1000000
var _cadang_ms := 0
var _mencadangkan := false
var _pemain_layar := {}      # Session.player terakhir yang sah
var _pemain_launcher := {}
var _nama_akun := ""
var _server_ganti := false
var _perlu_pulih := false


static func node() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(NAMA)


static func mode_server() -> bool:
	return (Engine.get_main_loop() as SceneTree).root.has_meta(META_SERVER)


## Permainan berjalan di HP.
static func lokal() -> bool:
	return node() != null and not mode_server()


## Pengganti autoload Api di semua skrip game. Setelah permainan ditutup tetap api lokal (menolak), supaya adegan yang
## sedang dilepas tidak sempat mengirim apa pun ke data server lama.
static func api() -> Node:
	var n := node()
	if n != null and not mode_server():
		return n.api_lokal
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Api")


static func pastikan() -> Node:
	var n := node()
	if n == null:
		n = load("res://games/the_last_dragon_2/scripts/lokal/sambung.gd").new()
		n.name = NAMA
		(Engine.get_main_loop() as SceneTree).root.add_child(n)
	return n


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	indeks = Simpanan.muat_indeks()
	api_lokal = ApiLokal.new()
	api_lokal.name = "ApiLokal"
	api_lokal.sambung = self
	add_child(api_lokal)


func _ready() -> void:
	var gm := _gm()
	if gm != null:
		gm.game_exiting.connect(func(id: String) -> void:
			if id == GAME_ID:
				tutup())
	_asli().server_switched.connect(_on_server_switched)


func _gm() -> Node:
	return get_node_or_null("/root/GameManager")


func _asli() -> Node:
	return get_node("/root/Api")


func _ses() -> Node:
	return get_node("/root/Session")


func _exit_tree() -> void:  # aplikasi ditutup lewat get_tree().quit()
	if aktif:
		simpan(true)


func _notification(what: int) -> void:
	if not aktif:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		ambil_posisi()
		simpan(true)
		if what == NOTIFICATION_APPLICATION_PAUSED:
			cadangkan()


func _process(_delta: float) -> void:
	if not aktif:
		return
	var ses := _ses()
	if not (ses.player as Dictionary).is_empty():
		_pemain_layar = ses.player
	var cur := get_tree().current_scene
	if cur != null and cur.scene_file_path.begins_with("res://launcher/"):
		tutup()  # kembali ke launcher tanpa sinyal game_exiting
		return
	var now := Time.get_ticks_msec()
	if _kotor and now - _tulis_ms >= (JEDA_TULIS if galat_simpan == "" else JEDA_ULANG):
		simpan()
	if now >= _cadang_ms and not _mencadangkan and perlu_cadangan():
		cadangkan()


## Server di alamat yang sama ternyata server lain: Api mengosongkan Session.player di tengah permainan. Permainan di HP
## jalan terus; cadangan berhenti sendiri karena tokennya bukan lagi milik akun ini.
func _on_server_switched() -> void:
	if not aktif and not _perlu_pulih:
		return
	_server_ganti = true
	_nama_akun = str(_ses().saved_name)
	_ses().player = _pemain_layar


# --- mesin ---

## Dipanggil api lokal. Bentuk jawaban sama dengan Api._call.
func jalankan(metode: String, path: String, isi: Variant) -> Dictionary:
	if not aktif or mesin == null:
		return {"ok": false, "status": 503, "data": {}, "error": "Permainan sudah ditutup"}
	# Lewat JSON seperti ke server: mesin dan layar tidak pernah berbagi Dictionary yang sama.
	var badan: Variant = null if isi == null else Simpanan._json(Simpanan.teks(isi))
	var r: Variant = mesin.panggil(metode, path, badan)
	if not (r is Dictionary) or not r.has("status"):
		return {"ok": false, "status": 500, "data": {}, "error": "Terjadi kesalahan di permainan. Coba lagi."}
	var n: Variant = mesin.get("perubahan")
	if (n != null and int(n) != _perubahan) or (n == null and metode != "GET"):
		_perubahan = int(n) if n != null else 0
		_kotor = true
	var d: Dictionary = (r.data as Dictionary).duplicate(true) if r.get("data") is Dictionary else {}
	var st := int(r.status)
	if path.begins_with("/v1/battle") and str(d.get("status", "ongoing")) not in ["", "ongoing"]:
		simpan(true)  # menang/kalah tidak boleh hilang
	if st >= 200 and st < 300:
		return {"ok": true, "status": st, "data": d}
	return {"ok": false, "status": st, "data": d, "error": str(d.get("error", "Kesalahan %d" % st))}


# --- slot ---

func _token_sha() -> String:
	var t := str(_asli().token)
	return t.sha256_text() if t != "" else ""


func _kunci_server() -> String:
	return str(_asli().book.active_key)


## Slot akun yang sedang masuk ("" bila belum ada). `id` = id pemain dari server bila sudah diketahui.
func cari_slot_akun(id := "") -> String:
	if str(_asli().token) == "":
		return ""
	if id != "":
		for s: String in indeks.slot:
			if str(indeks.slot[s].get("id", "")) == id:
				return s
	var sha := _token_sha()
	for s: String in indeks.slot:
		var e: Dictionary = indeks.slot[s]
		if str(e.get("token_sha", "")) == sha and (id == "" or str(e.get("id", "")) == ""):
			return s
	var nm := str(_ses().saved_name).to_lower()
	for s: String in indeks.slot:
		var e: Dictionary = indeks.slot[s]
		if str(e.get("jenis", "")) == "akun" and nm != "" and str(e.get("nama", "")).to_lower() == nm \
				and str(e.get("server", "")) in [_kunci_server(), "url:" + str(_asli().base_url)] and (id == "" or str(e.get("id", "")) == ""):
			return s
	return ""


func slot_tamu() -> String:
	for s: String in indeks.slot:
		if str(indeks.slot[s].get("jenis", "")) == "tamu" and Simpanan.ada(s):
			return s
	return ""


## Slot untuk tombol Lanjutkan: akun yang sedang masuk, atau (tanpa akun) yang terakhir dimainkan di HP ini.
func slot_beranda() -> String:
	if str(_asli().token) != "":
		return cari_slot_akun()
	var t := str(indeks.get("terakhir", ""))
	return t if indeks.slot.has(t) and Simpanan.ada(t) else slot_tamu()


func nama_slot(s: String) -> String:
	return str(indeks.slot.get(s, {}).get("nama", ""))


func buat_slot(jenis: String, nama: String, id := "") -> String:
	var s := "%s_%08x" % [jenis, randi()]
	indeks.slot[s] = {"jenis": jenis, "nama": nama, "id": id, "server": _kunci_server() if jenis == "akun" else "",
		"token_sha": _token_sha() if jenis == "akun" else ""}
	Simpanan.tulis_indeks(indeks)
	return s


## Catat pemilik slot setelah server mengenali tokennya.
func kenali(s: String, id: String, nama: String) -> void:
	var e: Dictionary = indeks.slot.get(s, {})
	if e.is_empty():
		return
	e.id = id
	e.nama = nama
	e.server = _kunci_server()
	e.token_sha = _token_sha()
	Simpanan.tulis_indeks(indeks)


## Progres baru (sama dengan NewState di internal/game/player.go).
static func pemain_baru(nama: String) -> Dictionary:
	return {"id": "hp-%08x%08x" % [randi(), randi()], "name": nama, "version": 1, "state": {
		"level": 1, "xp": 0, "hp": 30, "max_hp": 30, "gold": 0, "map": "desa_awal", "x": 5, "y": 5, "fx": 5.5, "fz": 5.5, "yaw": 0.0,
		"inventory": [{"id": "ramuan", "qty": 2}], "hero": "ksatria", "hutan": {}, "equipment": {}, "look": {}}}


## Isi slot dari sumber mana pun: {"player", "battle", "waktu" (jam mesin), "main_pada"}. `asal`: "baru", "lama" (server 1.x), "cadangan", "tamu",
## "arsip". Isi sebelumnya (bila ada) diarsipkan dulu.
func isi_slot(s: String, isi: Dictionary, asal: String, rev_server := 0, cek_lama := true) -> String:
	var lama := Simpanan.muat(s)
	var rev := 1
	if lama.has("data"):
		var why := Simpanan.arsipkan(s, lama.data, "diganti (%s)" % asal)
		if why != "":
			return why
		rev = int(lama.rev) + 1
	elif lama.has("rusak"):
		Simpanan.singkirkan_rusak(s)
	var p: Dictionary = (isi.player as Dictionary).duplicate(true)
	p.erase("email")
	var e: Dictionary = indeks.slot[s]
	if str(e.get("id", "")) != "":
		p.id = e.id
	if str(e.get("nama", "")) != "":
		p.name = e.nama
	var d := {"rev": rev, "nama": str(p.get("name", "")), "asal": asal, "player": p, "battle": isi.get("battle"),
		"waktu": isi.get("waktu"), "main_pada": int(isi.get("main_pada", 0)), "identitas": e, "cek_lama": cek_lama,
		"cadangan": {"rev_server": rev_server, "rev": rev if asal == "cadangan" else 0, "pada": int(Time.get_unix_time_from_system()) if asal == "cadangan" else 0}}
	var why2 := Simpanan.tulis(s, d)
	if why2 == "":
		if s == slot:
			data = d
		indeks.terakhir = s
		Simpanan.tulis_indeks(indeks)
	return why2


## Baca slot ke `data` tanpa memulai permainan (beranda memakainya untuk status & cadangan). "" = berhasil.
func pilih(s: String) -> String:
	if aktif and s != slot:
		tutup()
	if s != slot:
		konflik = {}
		hasil_cadangan = ""
	slot = s
	data = {}
	if s == "":
		return ""
	var r := Simpanan.muat(s)
	if r.has("rusak"):
		return "rusak"
	if r.is_empty():
		return "kosong"
	if bool(r.lebih_baru):
		return "versi"
	data = r.data
	return ""


## Mulai permainan dari slot. "" = berhasil, selain itu pesan untuk pemain.
func buka(s: String) -> String:
	if aktif:
		tutup()
	_pulihkan()
	match pilih(s):
		"rusak":
			return "Simpanan di HP rusak dan tidak bisa dibaca."
		"kosong":
			return "Belum ada petualangan di HP ini."
		"versi":
			return "Progres ini dibuat versi game yang lebih baru. Perbarui The Last Dragon 2 dulu."
	mesin = pabrik_mesin.call() if pabrik_mesin.is_valid() else load(MESIN).new()
	if mesin.siapkan(data.player, data.get("battle"), {"waktu": data.get("waktu")}) == false:
		mesin = null
		return "Simpanan di HP tidak bisa dibaca versi game ini."
	var ses := _ses()
	_pemain_launcher = ses.player
	_nama_akun = str(ses.saved_name)
	_server_ganti = false
	aktif = true
	var me := jalankan("GET", "/v1/players/me", null)
	if not me.ok:
		aktif = false
		mesin = null
		return str(me.error)
	ses.offline = false
	ses.set_player(me.data)
	ses.battle = {}
	_pemain_layar = ses.player
	var wd := jalankan("GET", "/v1/wardrobe", null)
	if wd.ok:
		ses.set_wardrobe_catalog(wd.data)  # Session.ensure_wardrobe tidak perlu bertanya ke server
	var n: Variant = mesin.get("perubahan")
	_perubahan = int(n) if n != null else 0
	_kotor = false
	_cadang_ms = Time.get_ticks_msec() + 5000
	indeks.terakhir = s
	Simpanan.tulis_indeks(indeks)
	status_berubah.emit()
	return ""


## Tutup permainan: simpan, kembalikan data akun launcher, cadangkan di latar.
func tutup() -> void:
	if not aktif:
		return
	ambil_posisi()
	simpan(true)
	aktif = false
	mesin = null
	# Dunia yang sedang dilepas masih membaca Session.player sampai bingkai terakhirnya.
	var cur := get_tree().current_scene
	_perlu_pulih = true
	if cur != null and cur.is_inside_tree() and cur.scene_file_path.begins_with(ADEGAN) and not cur.scene_file_path.ends_with("/login.tscn"):
		cur.tree_exited.connect(_pulihkan, CONNECT_ONE_SHOT)
	else:
		_pulihkan()
	cadangkan()


## Data akun milik launcher kembali seperti sebelum permainan dibuka.
func _pulihkan() -> void:
	if not _perlu_pulih:
		return
	_perlu_pulih = false
	var ses := get_node_or_null("/root/Session")
	if ses == null:
		return  # aplikasi sedang ditutup
	ses.player = {} if _server_ganti else _pemain_launcher
	ses.battle = {}
	ses.saved_name = _nama_akun
	ses.save_config()
	_pemain_launcher = {}
	_pemain_layar = {}


## Posisi di dunia 3D dikirim game dengan jeda; saat dijeda/keluar posisi terakhir diambil langsung.
func ambil_posisi() -> void:
	var cur := get_tree().current_scene if is_inside_tree() else null
	var ses := _ses()
	if cur == null or cur.get("_unsaved") != true or (ses.player as Dictionary).is_empty():
		return
	var r := jalankan("PUT", "/v1/players/me/save", {"version": ses.player.version, "state": ses.player.state})
	if r.ok:
		ses.player.version = int(r.data.get("version", ses.player.version))


# --- simpan di HP ---

func simpan(_paksa := false) -> void:
	if mesin == null or not _kotor:
		return
	_tulis_ms = Time.get_ticks_msec()
	var e: Dictionary = mesin.ekspor()
	var baru := data.duplicate()
	baru.player = (e.player as Dictionary).duplicate(true)
	baru.battle = e.get("battle").duplicate(true) if e.get("battle") is Dictionary else null
	baru.waktu = e.get("waktu")
	baru.main_pada = int(Time.get_unix_time_from_system())
	baru.rev = int(data.get("rev", 0)) + 1
	baru.identitas = indeks.slot.get(slot, {})
	var why := Simpanan.tulis(slot, baru)
	if why == "":
		data = baru
		_kotor = false
	if why != galat_simpan:
		galat_simpan = why
		if why != "":
			_ses().notify("Progres belum bisa disimpan di HP: %s. Kosongkan ruang penyimpanan." % why, "peringatan")
		status_berubah.emit()


# --- cadangan server ---

func perlu_cadangan() -> bool:
	return str(_asli().token) != "" and not data.is_empty() and str(indeks.slot.get(slot, {}).get("jenis", "")) == "akun" \
		and int(data.get("rev", 0)) > int(data.get("cadangan", {}).get("rev", 0)) and konflik.is_empty() \
		and hasil_cadangan not in ["versi", "besar", "bukan_pemilik", "sesi"]


## Kirim progres slot ini ke server bila memang milik akun yang sedang masuk dan server belum berubah sejak cadangan
## terakhir dari HP ini. Mengembalikan "" bila tercadang, selain itu lihat `hasil_cadangan`.
func cadangkan() -> String:
	while _mencadangkan:
		await get_tree().process_frame
	if slot == "" or data.is_empty() or str(indeks.slot.get(slot, {}).get("jenis", "")) != "akun":
		return ""
	_mencadangkan = true
	var s := slot
	var r: String = await _cadangkan(s)
	_mencadangkan = false
	if s == slot:
		hasil_cadangan = r
	_cadang_ms = Time.get_ticks_msec() + (JEDA_GAGAL if r == "jaringan" else JEDA_CADANG)
	status_berubah.emit()
	return r


func _cadangkan(s: String) -> String:
	if str(_asli().token) == "":
		return "belum_masuk"
	var why: String = await _siap_kirim(s)
	if why != "" or s != slot:
		return why
	var g: Dictionary = await _gm().api.progress_get(Cadangan.ID)
	if s != slot:
		return ""
	if not g.ok:
		return _alasan(g)
	var cad: Dictionary = data.get("cadangan", {})
	var rs := int(g.data.get("revision", 0))
	var di_server: Dictionary = g.data.data if g.data.get("data") is Dictionary else {}
	if rs != int(cad.get("rev_server", 0)):
		if str(di_server.get("perangkat", "")) == str(indeks.perangkat) and int(di_server.get("rev", 0)) == int(cad.get("dikirim", -1)):
			cad.rev_server = rs  # kirimanku sendiri yang jawabannya tidak sampai
			cad.rev = int(di_server.rev)
		elif rs > 0:
			var isi := Cadangan.buka(di_server)
			if isi.is_empty():
				return "versi"
			konflik = {"sumber": "cadangan", "isi": isi, "rev_server": rs}
			return "konflik"
		else:
			cad.rev_server = 0  # server dipulihkan dari cadangan lama: kosong lagi
	if not bool(data.get("cek_lama", true)):
		var l: Dictionary = await ambil_lama()
		if s != slot:
			return ""
		if not l.ok:
			return _alasan(l)
		if not masih_baru(l.isi.player):
			konflik = {"sumber": "lama", "isi": l.isi, "rev_server": rs}
			return "konflik"
		data["cek_lama"] = true
	if int(data.rev) <= int(cad.get("rev", 0)):
		return ""
	var kirim := Cadangan.bungkus(data, str(indeks.perangkat))
	if kirim.is_empty():
		return "besar"
	var rev := int(data.rev)
	cad["dikirim"] = rev
	data["cadangan"] = cad
	Simpanan.tulis(s, data)  # diingat sebelum dikirim: jawaban yang hilang tidak dianggap HP lain
	why = await _siap_kirim(s)
	if why != "" or s != slot:
		return why
	var p: Dictionary = await _gm().api.progress_put(Cadangan.ID, kirim, Simpanan.SKEMA, Time.get_datetime_string_from_system(true))
	if s != slot:
		return ""
	if not p.ok:
		return "besar" if int(p.status) == 413 else _alasan(p)
	data["cadangan"] = {"rev_server": int(p.data.get("revision", rs + 1)), "rev": rev, "dikirim": rev, "pada": int(Time.get_unix_time_from_system())}
	Simpanan.tulis(s, data)
	return ""


static func _alasan(r: Dictionary) -> String:
	match int(r.status):
		0, 429, 500, 502, 503, 504:
			return "jaringan"
		401:
			return "sesi"
		426:
			return "versi"
	return "ditolak"


## Token hanya boleh dipakai untuk slot milik akunnya. Setelah ini "" , permintaan berikutnya langsung dikirim tanpa jeda
## pencocokan server lagi, jadi pemiliknya tidak bisa berubah di antaranya.
func _siap_kirim(s: String) -> String:
	var a := _asli()
	var url := str(a.base_url)
	if url == "":
		return "jaringan"
	if str(a._verified_url) != url:
		# Kenali server lebih dulu: bila ternyata server lain, jangan sentuh token di tengah permainan.
		var p: Dictionary = await ServerAddress.probe(self, url, 6.0)
		if not p.ok:
			return "jaringan"
		var kenal := str(a.book.entry(url).get("id", ""))
		if kenal != "" and str(p.id) != kenal:
			return "bukan_pemilik"
		if not await a.ensure_server(url):
			return "jaringan"
	var e: Dictionary = indeks.slot.get(s, {})
	if str(e.get("id", "")) != "" and str(e.get("token_sha", "")) == _token_sha():
		return ""
	var me: Dictionary = await a.get_me()
	if not me.ok:
		return _alasan(me)
	var id := str(me.data.get("id", ""))
	if str(e.get("id", "")) != "" and str(e.id) != id:
		return "bukan_pemilik"
	kenali(s, id, str(me.data.get("name", "")))
	return ""


## Progres server 1.x milik akun yang sedang masuk (hanya dibaca): {"ok", "status", "isi": {"player", "battle", "main_pada"}}.
## Pertarungan yang sedang berjalan tidak dibawa: GET /v1/battle memajukan pertarungan itu di server (pemain bisa kalah),
## padahal data lama tidak boleh berubah. Pemain mulai lagi di peta dengan HP terakhirnya.
func ambil_lama() -> Dictionary:
	var a := _asli()
	var me: Dictionary = await a.get_me()
	if not me.ok:
		return {"ok": false, "status": int(me.status), "error": str(me.get("error", ""))}
	var now := int(Time.get_unix_time_from_system())
	if not get_tree().root.has_meta(META_LAMA):
		var baru := pemain_baru(str(me.data.name))
		baru["id"] = me.data.id
		return {"ok": true, "status": 200, "isi": {"player": baru, "battle": null, "main_pada": now}}
	var up := Time.get_unix_time_from_datetime_string(str(me.data.get("updated_at", "")).left(19))
	return {"ok": true, "status": 200, "isi": {"player": me.data, "battle": null, "main_pada": up if up > 0 else now}}


static func masih_baru(p: Dictionary) -> bool:
	var st: Dictionary = p.get("state", {})
	return int(st.get("level", 1)) <= 1 and int(st.get("xp", 0)) == 0 and int(st.get("gold", 0)) == 0 and int(st.get("story", 0)) == 0 \
		and int(st.get("wins", 0)) == 0 and not bool((st.get("look", {}) as Dictionary).get("made", false)) and (st.get("quests", []) as Array).is_empty()


## Cari progres akun ini di server untuk HP yang belum punya simpanan:
## {"ok", "status", "sumber": "cadangan"/"lama"/"baru", "isi", "rev_server", "slot"}.
func cari_awal() -> Dictionary:
	var me: Dictionary = await ambil_lama()
	if not me.ok:
		return me
	var p: Dictionary = me.isi.player
	var s := cari_slot_akun(str(p.id))
	if s == "":
		s = buat_slot("akun", str(p.name), str(p.id))
	kenali(s, str(p.id), str(p.name))
	var g: Dictionary = await _gm().api.progress_get(Cadangan.ID)
	if not g.ok:
		return {"ok": false, "status": int(g.status), "error": str(g.error)}
	var rs := int(g.data.get("revision", 0))
	if rs > 0:
		var isi := Cadangan.buka(g.data.get("data"))
		if isi.is_empty():
			return {"ok": false, "status": 426, "error": "Cadangan di server dibuat versi game yang lebih baru. Perbarui The Last Dragon 2 dulu."}
		return {"ok": true, "status": 200, "sumber": "cadangan", "isi": isi, "rev_server": rs, "slot": s}
	if masih_baru(p):
		return {"ok": true, "status": 200, "sumber": "baru", "isi": me.isi, "rev_server": 0, "slot": s}
	return {"ok": true, "status": 200, "sumber": "lama", "isi": me.isi, "rev_server": 0, "slot": s}


## Pilihan pemain saat ada dua progres. Yang tidak dipilih masuk arsip. "" = berhasil.
func selesaikan_konflik(pakai_server: bool) -> String:
	if konflik.is_empty():
		return ""
	var k := konflik
	var why := ""
	if pakai_server:
		why = isi_slot(slot, k.isi, str(k.sumber), int(k.rev_server))
	else:
		var isi: Dictionary = (k.isi as Dictionary).duplicate(true)
		(isi.player as Dictionary).erase("email")
		why = Simpanan.arsipkan(slot, isi, "progres %s di server" % k.sumber)
		if why == "":
			data["cek_lama"] = true
			data["cadangan"] = {"rev_server": int(k.rev_server), "rev": 0, "pada": 0}
			data["rev"] = int(data.rev) + 1
			why = Simpanan.tulis(slot, data)
	if why == "":
		konflik = {}
		hasil_cadangan = ""
	status_berubah.emit()
	return why


## Bawa progres tamu ke slot akun. Slot tamu lalu diarsipkan supaya tidak dipakai dua kali.
func bawa_tamu(tujuan: String, rev_server := 0, cek_lama := false) -> String:
	var t := slot_tamu()
	var r := Simpanan.muat(t)
	if not r.has("data"):
		return "Progres tamu tidak ditemukan."
	var lama := Simpanan.muat(tujuan)
	if lama.has("data"):
		rev_server = int(lama.data.get("cadangan", {}).get("rev_server", 0))
		cek_lama = bool(lama.data.get("cek_lama", true))
	var why := isi_slot(tujuan, r.data, "tamu", rev_server, cek_lama)
	if why != "":
		return why
	why = Simpanan.arsipkan(t, r.data, "dibawa ke akun")
	if why == "":
		for akhiran: String in [".lama", ".bak", ".tmp", ""]:
			DirAccess.remove_absolute(Simpanan.jalur(t) + akhiran)
		indeks.slot.erase(t)
		Simpanan.tulis_indeks(indeks)
	return why


func tamu_ditawarkan(tujuan: String) -> bool:
	return (indeks.slot.get(tujuan, {}).get("tawaran", []) as Array).has(slot_tamu())


func catat_tawaran(tujuan: String) -> void:
	var e: Dictionary = indeks.slot.get(tujuan, {})
	var l: Array = e.get("tawaran", [])
	l.append(slot_tamu())
	e["tawaran"] = l
	Simpanan.tulis_indeks(indeks)


# --- teks untuk pemain ---

static func ringkas(isi: Dictionary) -> String:
	var st: Dictionary = isi.get("player", {}).get("state", {})
	var t := "Level %d, %d emas" % [int(st.get("level", 1)), int(st.get("gold", 0)) + int(st.get("bank", 0))]
	if int(isi.get("main_pada", 0)) > 0:
		t += ", terakhir main " + tanggal(int(isi.main_pada))
	return t


static func tanggal(unix: int) -> String:
	const BULAN := ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
	var d := Time.get_datetime_dict_from_unix_time(unix + int(Time.get_time_zone_from_system().bias) * 60)
	return "%d %s %02d.%02d" % [d.day, BULAN[int(d.month) - 1], d.hour, d.minute]


## Satu baris untuk beranda.
func teks_status() -> String:
	if galat_simpan != "":
		return "Belum bisa menyimpan di HP: " + galat_simpan
	if data.is_empty():
		return ""
	var dasar := "Tersimpan di HP"
	if str(indeks.slot.get(slot, {}).get("jenis", "")) == "tamu":
		return dasar + " (tamu)"
	var cad: Dictionary = data.get("cadangan", {})
	var pada := int(cad.get("pada", 0))
	match hasil_cadangan:
		"konflik":
			return dasar + ". Ada progres lain di server, pilih salah satu"
		"besar":
			return dasar + ". Terlalu besar untuk dicadangkan ke server"
		"versi":
			return dasar + ". Cadangan server butuh versi lebih baru"
		"bukan_pemilik":
			return dasar + ". Server sekarang bukan server akun ini"
		"sesi", "belum_masuk":
			return dasar + ". Masuk lagi lewat launcher supaya dicadangkan"
	if pada <= 0:
		return dasar + ". Belum dicadangkan ke server"
	return "%s. Dicadangkan ke server %s" % [dasar, tanggal(pada)]
