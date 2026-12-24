extends Control
## Petualangan Hidup SMP — pengendali utama: judul, profil, pilih bab, dunia 3D + HUD, dialog, layar tumpuk
## (ponsel, proyek, soal, keputusan, duel, belajar, laporan, peta), simpan otomatis, jejak diagnosis, mode aman.
## Aturan cerita ada di scripts/inti/cerita.gd; dunia di scripts/dunia/dunia_main.gd; rancangan: docs/SMP_PETUALANGAN_HIDUP.md

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Ikon := preload("res://games/education_smp/scripts/inti/ikon.gd")
const SmpAudio := preload("res://games/education_smp/scripts/belajar/smp_audio.gd")
const Voice := preload("res://games/education_smp/scripts/belajar/voice.gd")
const SmpData := preload("res://games/education_smp/scripts/belajar/smp_data.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")
const LessonView := preload("res://games/education_smp/scripts/belajar/lesson_view.gd")
const ChallengeView := preload("res://games/education_smp/scripts/belajar/challenge_view.gd")
const ReportView := preload("res://games/education_smp/scripts/belajar/report_view.gd")
const Simpan := preload("res://games/education_smp/scripts/inti/simpan.gd")
const Cerita := preload("res://games/education_smp/scripts/inti/cerita.gd")
const Ekonomi := preload("res://games/education_smp/scripts/inti/ekonomi.gd")
const Dialog := preload("res://games/education_smp/scripts/inti/dialog.gd")
const Hud := preload("res://games/education_smp/scripts/inti/hud.gd")
const Ponsel := preload("res://games/education_smp/scripts/inti/ponsel.gd")
const Duel := preload("res://games/education_smp/scripts/inti/duel.gd")
const Keputusan := preload("res://games/education_smp/scripts/inti/keputusan.gd")
const Depan := preload("res://games/education_smp/scripts/inti/depan.gd")

const GAME_ID := "education_smp"
const VERSION := "2.0.0"
const DUNIA := "res://games/education_smp/scripts/dunia/dunia_main.gd"
const DIR_PROYEK := "res://games/education_smp/scripts/proyek/"
const PROYEK := {
	"desa": ["suhu", "klasifikasi", "ekosistem", "gaya", "pasar", "rasio"],
	"pantai": ["campuran", "tuas", "gelombang", "robot", "pemandu", "pythagoras", "garis"],
	"kota": ["listrik", "hoaks", "peluang", "kemasan", "tekanan", "genetika", "mural"],
}
## Jejak langkah di HP: bila aplikasi tertutup paksa, jejak tidak berakhir dengan END; saat dibuka lagi 30 langkah
## terakhir ikut tersimpan di progres (p.crash) dan mode aman (grafis hemat, tanpa musik) dinyalakan.
const TRAIL_PATH := "user://education_smp_trail.txt"
const SIMPAN_TIAP := 45.0

var game_id := GAME_ID      # dibaca uji platform
var data := SmpData.new()
var learning := Learning.new()
var cerita := Cerita.new()
var ekonomi := Ekonomi.new()
var rng := RandomNumberGenerator.new()
var p: Dictionary = {}
var audio: Node
var voice: Node
var screen := ""
var dunia: Node3D           # null di luar dunia
var hud: Control
var dialog: Control
var lapis: Array[Control] = []   # layar tumpuk di atas dunia/judul (yang terakhir paling atas)
var pabrik_dunia := Callable()   # uji: pembuat dunia tiruan
var pabrik_proyek := Callable()  # uji: pembuat proyek tiruan
var kosong_data := false         # data belajar belum ada (pengembangan)
var _dasar: ColorRect        # menutup dunia 3D saat ada layar penuh
var _root: Control
var _dunia_lapis: Node
var _hud_lapis: Control
var _lapis_atas: Control
var _toast: PanelContainer
var _toast_l: Label
var _antre_toast: Array = []
var _modal: Control
var _trail: FileAccess
var _t_simpan := 0.0
var _t_jarak := 0.0
var _detik := 0.0
var _jalan_misi := ""       # misi yang langkah langsungnya sedang dibuka
var _setelah_dialog := Callable()
var _exit_noted := false
var _gerak_awal := Vector3.INF
var _jam_tunggu := false


# --- Siklus hidup ------------------------------------------------------------------------------------------------------

func _ready() -> void:
	get_tree().quit_on_go_back = false
	theme = UI.tema()
	_dasar = ColorRect.new()
	_dasar.name = "Dasar"
	_dasar.color = UI.LATAR
	_dasar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dasar)
	UI.penuh(_dasar)
	_dunia_lapis = Node.new()
	_dunia_lapis.name = "Dunia"
	add_child(_dunia_lapis)
	_hud_lapis = _wadah("Hud")
	_root = _wadah("Root")
	_lapis_atas = _wadah("Lapis")
	audio = SmpAudio.new()
	audio.name = "Audio"
	add_child(audio)
	voice = Voice.new()
	voice.name = "Voice"
	add_child(voice)
	_bangun_toast()
	rng.randomize()
	if not cerita.muat() or not ekonomi.muat():
		_galat("Data cerita tidak bisa dimuat:\n" + "\n".join(cerita.errors.slice(0, 5)))
		return
	data.load_data()
	learning.setup(data)
	if data.questions.is_empty():
		_galat("Data belajar tidak bisa dimuat:\n" + "\n".join(data.errors.slice(0, 5)))
		return
	_muat_simpanan()
	_reset_mode_aman()
	_periksa_jejak()
	_buka_jejak()
	_catat("dibuka")
	terapkan_setelan()
	ke_judul()
	if not Simpan.punya_profil(p) and int(p.learning.totals.answered) == 0:
		_pulihkan_server()


func _wadah(n: String) -> Control:
	var c := Control.new()
	c.name = n
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	UI.penuh(c)
	return c


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			trail("back Android")
			go_back()
		NOTIFICATION_APPLICATION_PAUSED:
			save()
			trail("PAUSE")
		NOTIFICATION_APPLICATION_RESUMED:
			trail("lanjut")
		NOTIFICATION_OS_MEMORY_WARNING:
			trail("peringatan memori")
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_PREDELETE:
			trail("END")
			if what == NOTIFICATION_PREDELETE:
				UI.on_press = Callable()


## Deteksi geser untuk pengaman sentuhan (lihat smp_ui.gd).
var _tekan_awal := Vector2.ZERO


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_tekan_awal = e.position
			UI.touch_dragged = false
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if e.position.distance_to(_tekan_awal) > UI.DRAG_CANCEL_PX:
			UI.touch_dragged = true


## Dipanggil GameManager sebelum kembali ke launcher.
func platform_before_exit() -> void:
	trail("keluar ke launcher END")
	if not _exit_noted:
		_catat("ditutup platform")
	save()
	if audio != null:
		audio.stop_all()


func _sfx(n: String) -> void:
	if audio != null:
		audio.play(n)


# --- Simpanan --------------------------------------------------------------------------------------------------------------

func _gm() -> Node:
	return get_node_or_null("/root/GameManager")


func _muat_simpanan() -> void:
	var gm := _gm()
	var res: Dictionary = gm.load_progress(GAME_ID, Simpan.SCHEMA, Simpan.migrations()) if gm != null else {}
	p = Simpan.naikkan(res.get("data", {}))


func _pulihkan_server() -> void:
	var gm := _gm()
	if gm == null:
		return
	var d: Dictionary = await gm.restore_progress_from_server(GAME_ID, Simpan.SCHEMA)
	if d.is_empty() or not is_inside_tree() or Simpan.punya_profil(p):
		return
	p = Simpan.naikkan(d)
	save()
	terapkan_setelan()
	if screen == "judul":
		ke_judul()
	toast("Progresmu dipulihkan dari server.")


func save() -> void:
	if p.is_empty():
		return
	_catat_posisi()
	var gm := _gm()
	if gm != null:
		gm.save_progress(GAME_ID, p, Simpan.SCHEMA)


func _catat_posisi() -> void:
	if dunia == null or not is_instance_valid(dunia):
		return
	var v: Vector3 = dunia.posisi_pemain()
	if v.is_finite() and v != Vector3.ZERO:
		p.cerita.pos[str(p.cerita.peta)] = [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]


func terapkan_setelan() -> void:
	var s: Dictionary = p.settings
	UI.skala = {"besar": 1.12, "sangat": 1.24}.get(str(s.teks), 1.0)
	audio.set_song(str(s.song))
	audio.apply(bool(s.music), bool(s.sfx))
	voice.grade = int(p.profile.grade)
	voice.mode = str(s.voice)
	voice.configure(str(s.voice_id), str(s.voice_rate), str(s.voice_pitch))


func atur(k: String, v) -> void:
	p.settings[k] = v
	terapkan_setelan()
	if k == "gfx" and dunia != null:
		dunia.atur_mutu(mutu())
	if k == "sfx" and dunia != null and dunia.has_method("atur_suara"):
		dunia.atur_suara(0.8 if v else 0.0)
	save()


func mutu() -> int:
	if int(p.get("safe_level", 0)) > 0:
		return 0
	return {"hemat": 0, "seimbang": 1, "tinggi": 2}.get(str(p.settings.gfx), 1)


# --- Layar depan: judul, profil, pilih bab --------------------------------------------------------------------------------------

func _bersihkan_depan() -> void:
	tutup_modal()
	UI.bersihkan(_root)
	UI.guard(250)


func _depan(nama: String) -> Control:
	_lepas_dunia()
	_tutup_semua_lapis()
	_bersihkan_depan()
	screen = nama
	trail("layar " + nama)
	Voice.hush()
	audio.atur_suasana("judul")
	audio.ambient(false)
	var d := Depan.new()
	_root.add_child(d)
	return d


func ke_judul() -> void:
	_depan("judul").judul(self)


func ke_profil() -> void:
	save()
	_depan("profil").profil(self)


func ke_pilih_bab() -> void:
	save()
	_depan("bab").pilih_bab(self)


func ke_setelan() -> void:
	_depan("setelan").setelan(self)


func atur_profil(nama: String, kelas: int, hero: String) -> void:
	var baru := not Simpan.punya_profil(p)
	p.profile.name = nama.strip_edges().substr(0, Simpan.MAX_NAME)
	p.profile.grade = clampi(kelas, 7, 9)
	p.profile.hero = hero if Simpan.HEROES.has(hero) else "putra"
	if baru:
		p.profile.created = Time.get_date_string_from_system()
	save()
	terapkan_setelan()
	if baru:
		ke_dunia("desa")   # cerita dimulai di Sukajati, langsung bisa bergerak
	else:
		ke_pilih_bab()


# --- Dunia -----------------------------------------------------------------------------------------------------------------------

func ke_dunia(peta: String) -> void:
	if not cerita.bab_terbuka(p, peta):
		return
	_depan("muat").memuat(self, peta)
	audio.atur_suasana(peta)
	for i in 3:
		await get_tree().process_frame
	if screen != "muat" or not is_inside_tree():
		return
	cerita.masuk(p, peta)
	var d: Node3D = pabrik_dunia.call() if pabrik_dunia.is_valid() else load(DUNIA).new()
	dunia = d
	_dunia_lapis.add_child(d)
	d.bangun(peta, {"hero": str(p.profile.hero), "mutu": mutu(), "jam": float(p.cerita.jam.get(peta, 8.0)), "sepeda": true,
		"posisi": p.cerita.pos.get(peta), "gaya": ekonomi.gaya(p)})
	d.interaksi.connect(_interaksi)
	d.tempat_masuk.connect(_tempat_masuk)
	if d.kendali != null:
		_hud_lapis.add_child(d.kendali)
		UI.penuh(d.kendali)
	hud = Hud.new()
	_hud_lapis.add_child(hud)
	if d.peta_mini != null:
		hud.pasang_peta(d.peta_mini)
	hud.ponsel.connect(func() -> void: buka_ponsel())
	hud.kartu_ditekan.connect(_kartu_misi)
	hud.peta_ditekan.connect(func() -> void: buka_aplikasi("peta"))
	dialog = Dialog.new()
	dialog.pemain = str(p.profile.name)
	dialog.nama_dari = func(id: String) -> String: return cerita.nama_tokoh(id, str(p.cerita.peta), str(p.profile.name))
	dialog.model_dari = _model
	dialog.terlihat = func(id: String) -> bool:
		var t = dunia.get("_tokoh")
		return id != "aku" and typeof(t) == TYPE_DICTIONARY and t.has(id) and t[id].node.global_position.distance_to(dunia.posisi_pemain()) < 9.0
	_hud_lapis.add_child(dialog)
	dialog.bicara.connect(_dialog_bicara)
	dialog.selesai.connect(_dialog_selesai)
	if d.has_method("atur_suara"):
		d.atur_suara(0.8 if bool(p.settings.sfx) else 0.0)
	audio.ambient(peta != "kota")
	_bersihkan_depan()
	_dasar.visible = false
	screen = "dunia"
	trail("dunia " + peta)
	segarkan_dunia()
	save()
	if not bool(p.seen.get("gerak", false)):
		_gerak_awal = d.posisi_pemain()
		hud.petunjuk("Geser lingkaran kiri untuk berjalan.\nIkuti penanda menuju Raka.")
	var aktif: String = cerita.lacak(p, peta)
	if not bool(p.cerita.bab[peta].get("dibuka", false)):
		p.cerita.bab[peta]["dibuka"] = true
		toast(str(cerita.bab[peta].nama))
	elif aktif != "" and Cerita.langsung(cerita.langkah(p, aktif)):
		toast("Ketuk kartu misi untuk melanjutkan.")


func _lepas_dunia() -> void:
	if dunia == null:
		return
	_catat_posisi()
	if dialog != null:
		dialog.batal()
	_setelah_dialog = Callable()
	_jalan_misi = ""
	UI.bersihkan(_hud_lapis)
	hud = null
	dialog = null
	_dunia_lapis.remove_child(dunia)
	dunia.queue_free()
	dunia = null
	_dasar.visible = true
	_hud_lapis.visible = true


func _model(id: String) -> String:
	if id == "aku":
		return str(p.profile.hero)
	if cerita.tokoh.has(id):
		return str(cerita.tokoh[id].model)
	return str(cerita.tempat.get(str(p.cerita.peta), {}).get(id, {}).get("model", ""))


## Samakan isi dunia (tokoh, barang, tanda, tujuan, kartu misi) dengan keadaan cerita.
var _tokoh_ada: Dictionary = {}
var _barang_ada: Dictionary = {}
var _tanda_ada: Dictionary = {}
var _dunia_isi: Node3D


func segarkan_dunia() -> void:
	if dunia == null:
		return
	if _dunia_isi != dunia:
		_dunia_isi = dunia
		_tokoh_ada = {}
		_barang_ada = {}
		_tanda_ada = {}
	var peta := str(p.cerita.peta)
	var hadir: Dictionary = cerita.tokoh_hadir(p, peta)
	for t in _tokoh_ada.keys():
		if not hadir.has(t):
			dunia.buang_tokoh(t)
			_tokoh_ada.erase(t)
			_tanda_ada.erase(t)
	for t in hadir:
		if _tokoh_ada.get(t, "") != hadir[t]:
			dunia.tambah_tokoh(t, {"nama": cerita.nama_tokoh(t, peta), "model": _model(t), "tempat": hadir[t]})
			_tokoh_ada[t] = hadir[t]
			_tanda_ada.erase(t)
	var perlu := {}
	for b in cerita.barang(p, peta):
		perlu[str(b.uid)] = b
	for u in _barang_ada.keys():
		if not perlu.has(u):
			dunia.buang_barang(u)
			_barang_ada.erase(u)
	for u in perlu:
		if not _barang_ada.has(u):
			dunia.tambah_barang(u, perlu[u])
			_barang_ada[u] = true
	var td: Dictionary = cerita.tanda(p, peta)
	for t in _tanda_ada.keys():
		if not td.has(t):
			dunia.atur_tanda(t, "")
			_tanda_ada.erase(t)
	for t in td:
		if _tanda_ada.get(t, "") != td[t]:
			dunia.atur_tanda(t, td[t])
			_tanda_ada[t] = td[t]
	_segarkan_tujuan()


func _segarkan_tujuan() -> void:
	if dunia == null or hud == null:
		return
	var peta := str(p.cerita.peta)
	var id: String = cerita.lacak(p, peta)
	if id == "":
		dunia.atur_tujuan(null)
		var sisa: int = cerita.daftar(p, peta, "sampingan", "tersedia").size()
		hud.isi("Jelajah bebas", "%d warga masih butuh bantuan" % sisa if sisa > 0 else "Semua misi di sini sudah selesai", false, int(p.rpg.uang), _ada_kabar())
		hud.jarak(-1.0)
		return
	var l: Dictionary = cerita.langkah(p, id)
	hud.isi(str(cerita.misi[id].judul), cerita.teks_langkah(p, id), Cerita.langsung(l), int(p.rpg.uang), _ada_kabar())
	# Tujuan: tokoh yang dicari, barang terdekat yang belum diambil, atau tempat.
	var tj = null
	match str(l.get("j", "")):
		"bicara":
			tj = str(l.ke) if _ada_di_dunia("tokoh", str(l.ke)) else str(l.di)
		"ambil":
			var dekat := INF
			for u in _barang_ada:
				if str(u).begins_with("m|%s|" % id):
					var q = _pos_barang(u)
					if q != null and (q as Vector3).distance_to(dunia.posisi_pemain()) < dekat:
						dekat = (q as Vector3).distance_to(dunia.posisi_pemain())
						tj = q
			if tj == null:
				tj = cerita.tujuan(p, id)
		"foto":
			tj = _pos_barang("f|" + str(l.kartu))
			if tj == null:
				tj = str(l.di)
		_:
			tj = cerita.tujuan(p, id)
	dunia.atur_tujuan(null if tj is String and tj == "" else tj)


func _ada_di_dunia(jenis: String, id: String) -> bool:
	var f := "ada_" + jenis
	return not dunia.has_method(f) or bool(dunia.call(f, id))


func _pos_barang(uid: String):
	var b = dunia.get("_barang")
	if typeof(b) == TYPE_DICTIONARY and b.has(uid):
		return b[uid].pos
	return null


func ganti_gaya() -> void:
	if dunia != null and dunia.has_method("atur_gaya"):
		dunia.atur_gaya(ekonomi.gaya(p))
	_segarkan_tujuan()


func pergi_cepat(tempat: String, id_misi: String) -> void:
	if dunia == null:
		return
	if id_misi != "":
		cerita.atur_lacak(p, id_misi)
	tutup_semua()
	dunia.pindah(tempat)
	_sfx("geser")
	segarkan_dunia()
	_tempat_masuk(tempat)


# --- Kejadian dunia ----------------------------------------------------------------------------------------------------------------

func sibuk() -> bool:
	return not lapis.is_empty() or _modal != null or (dialog != null and dialog.aktif()) or _jam_tunggu


func _interaksi(jenis: String, id: String) -> void:
	if screen != "dunia" or sibuk():
		return
	trail("interaksi %s %s" % [jenis, id])
	match jenis:
		"npc":
			_bicara(id)
		"tempat":
			_tempat_masuk(id)
			if not sibuk():
				toast(cerita.nama_tempat(id, str(p.cerita.peta)))
		"barang":
			_ambil(id)
		"foto":
			_foto(id)
		"rahasia":
			_rahasia(id)
		"keluar":
			buka_aplikasi("peta")


func _bicara(id: String) -> void:
	var peta := str(p.cerita.peta)
	var r: Dictionary = cerita.bicara(p, peta, id)
	if r.has("misi"):
		_dialog(r.langkah.get("d", []), func() -> void: _maju(str(r.misi)))
	elif r.has("tawar"):
		var m: Dictionary = cerita.misi[str(r.tawar)]
		var baris: Array = (m.tawar as Array).duplicate(true)
		baris.append({"p": [["Oke, aku bantu.", []], ["Nanti dulu, ya.", []]]})
		_dialog(baris, func() -> void:
			if dialog.pilihan_terakhir.is_empty() or int(dialog.pilihan_terakhir[-1]) == 0:
				cerita.terima(p, str(r.tawar))
				_sfx("misi")
				toast("Misi baru: %s" % str(m.judul))
				save()
				segarkan_dunia()
				_teruskan(str(r.tawar)))
	else:
		var baris: Array = cerita.obrolan(id, rng)
		if id in Cerita.TIM:
			baris.append({"p": [["Ayo Duel Ilmu!", []], ["Sampai nanti.", []]]})
			_dialog(baris, func() -> void:
				if not dialog.pilihan_terakhir.is_empty() and int(dialog.pilihan_terakhir[-1]) == 0:
					buka_duel("campur", id, ""))
		elif id.begins_with("kelontong") or id in ["swalayan", "toko_alat"]:
			baris.append({"p": [["Lihat barang dagangannya", []], ["Terima kasih, cuma lewat.", []]]})
			_dialog(baris, func() -> void:
				if not dialog.pilihan_terakhir.is_empty() and int(dialog.pilihan_terakhir[-1]) == 0:
					buka_ponsel("tas"))
		else:
			_dialog(baris, Callable())


func _tempat_masuk(id: String) -> void:
	if screen != "dunia" or sibuk():
		return
	for m in cerita.tiba(p, str(p.cerita.peta), id):
		var d: Array = cerita.langkah(p, str(m)).get("d", [])
		if d.is_empty():
			_maju(str(m))
		else:
			_dialog(d, _maju.bind(str(m)))
		return


func _ambil(uid: String) -> void:
	var r: Dictionary = cerita.ambil(p, uid)
	if r.is_empty():
		return
	_sfx("benar")
	if bool(r.habis):
		_maju(str(r.misi))
	else:
		toast("Tinggal %d lagi" % int(r.sisa))
		save()
		segarkan_dunia()


func _foto(uid: String) -> void:
	if uid == "" or not uid.begins_with("f|"):
		toast("Dekati benda yang bertanda kamera untuk memotretnya.")
		return
	var k: Dictionary = cerita.kartu.get(uid.substr(2), {})
	if k.is_empty():
		return
	_sfx("kamera")
	_kilat()
	var baru: bool = not p.album.has(str(k.id))
	var tunggu: Array = cerita.foto(p, str(k.id))
	if baru:
		ekonomi.tambah(p, 0, 10 + (15 if Ekonomi.punya(p, "lensa") else 0))
	save()
	segarkan_dunia()
	modal(str(k.nama), ("%s\n%s" % [str(k.ilmiah), str(k.fakta)]).strip_edges(), [["Simpan ke album", func() -> void:
		_cek_prestasi()
		for m in tunggu:
			_maju(str(m)), UI.KUNYIT]], str(k.jenis))


func _rahasia(uid: String) -> void:
	var r: Dictionary = cerita.rahasia.get(uid.trim_prefix("r|"), {})
	if r.is_empty() or p.rahasia.has(str(r.id)):
		return
	p.rahasia[str(r.id)] = Time.get_date_string_from_system()
	ekonomi.tambah(p, 3000, 20)
	_sfx("bintang")
	save()
	segarkan_dunia()
	modal(str(r.nama), "%s\n\nBenda rahasia %d dari %d. Kamu dapat Rp3.000 dan 20 XP." % [str(r.isi), p.rahasia.size(), cerita.rahasia.size()],
		[["Simpan", _cek_prestasi, UI.KUNYIT]], "bintang")


func _kartu_misi() -> void:
	if sibuk():
		return
	var id: String = cerita.lacak(p, str(p.cerita.peta))
	if id != "" and Cerita.langsung(cerita.langkah(p, id)):
		lanjutkan_misi(id)
	else:
		buka_ponsel("misi")


# --- Alur misi -----------------------------------------------------------------------------------------------------------------------

func _maju(id: String) -> void:
	var r: Dictionary = cerita.maju(p, id)
	if bool(r.selesai):
		var h: Dictionary = ekonomi.hadiah_misi(p, cerita.misi[id])
		_sfx("misi")
		save()
		segarkan_dunia()
		_layar_selesai(id, h, r)
		return
	save()
	segarkan_dunia()
	_teruskan(id)


## Buka langkah berikutnya bila tidak perlu berjalan.
func _teruskan(id: String) -> void:
	if screen == "dunia" and not sibuk() and Cerita.langsung(cerita.langkah(p, id)):
		lanjutkan_misi(id)


func lanjutkan_misi(id: String) -> void:
	if dunia == null:
		return
	tutup_semua()
	var l: Dictionary = cerita.langkah(p, id)
	if l.is_empty():
		return
	cerita.atur_lacak(p, id)
	_jalan_misi = id
	match str(l.j):
		"dialog":
			_dialog(l.get("d", []), _maju.bind(id))
		"proyek":
			buka_proyek(str(l.id), int(l.tingkat), id)
		"soal":
			_buka_soal(l, id)
		"keputusan":
			var k: Dictionary = cerita.keputusan_urut(str(p.cerita.peta), int(l.urut))
			if k.is_empty():
				_maju(id)       # data keputusan belum ada: jangan membuat buntu
			else:
				buka_keputusan(k, id)
		"tunggu":
			_tunggu(l, id)
		"duel":
			buka_duel(str(l.mapel), str(l.lawan), id)


func _layar_selesai(id: String, h: Dictionary, r: Dictionary) -> void:
	var m: Dictionary = cerita.misi[id]
	var t := "Kamu dapat %s dan %d XP." % [UI.rupiah(int(h.uang)), int(h.xp)]
	if int(h.jejak) > 0:
		t += "\nJejak ke-%d masuk ke buku hijau." % int(p.jejak)
	var lv := Ekonomi.level(int(p.rpg.xp))
	if lv > Ekonomi.level(int(p.rpg.xp) - int(h.xp)):
		t += "\nNaik ke level %d: %s." % [lv, Ekonomi.gelar(lv)]
	modal("Misi selesai: %s" % str(m.judul), t, [["Lanjut", func() -> void:
		_cek_prestasi()
		if bool(r.tamat_bab):
			_tamat_bab(str(m.peta)), UI.KUNYIT]], "trofi" if int(h.jejak) == 0 else "jejak")


func _tamat_bab(peta: String) -> void:
	save()
	_sfx("bintang")
	var akhir: bool = cerita.semua_tamat(p)
	if akhir and str(p.cerita.tamat) == "":
		p.cerita.tamat = Time.get_date_string_from_system()
		save()
	_depan("tamat").tamat(self, peta, akhir)


func tanya_ulang_bab() -> void:
	modal("Ulangi cerita bab ini?", "Misi di bab ini mulai lagi dari awal. Uang, level, album, dan catatan belajarmu tetap ada.",
		[["Batal", Callable(), UI.KARTU2], ["Ulangi", func() -> void:
			cerita.ulang_bab(p, str(p.cerita.peta))
			tutup_semua()
			save()
			segarkan_dunia(), UI.KUNYIT]])


func _dialog(baris: Array, sesudah: Callable) -> void:
	if baris.is_empty():
		if sesudah.is_valid():
			sesudah.call()
		return
	_setelah_dialog = sesudah
	hud.visible = false
	hud.petunjuk("")
	if dunia.kendali != null:
		dunia.kendali.aktif = false
	dialog.buka(baris)


func _dialog_bicara(id: String) -> void:
	if dunia != null and dialog.terlihat.call(id):
		dunia.bicara(id, true)


func _dialog_selesai() -> void:
	if dunia != null:
		dunia.bicara("", false)
		if dunia.kendali != null:
			dunia.kendali.aktif = true
	if hud != null:
		hud.visible = true
	UI.guard(200)
	var c := _setelah_dialog
	_setelah_dialog = Callable()
	if c.is_valid():
		c.call()


func _tunggu(l: Dictionary, id: String) -> void:
	_jam_tunggu = true
	var c := ColorRect.new()
	c.color = Color(UI.GELAP, 0.0)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	_lapis_atas.add_child(c)
	UI.penuh(c)
	var jam := int(l.jam)
	var t := UI.label("Pukul %02d.00" % jam, 44, UI.KUNYIT, false)
	c.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	t.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(c, "color:a", 1.0, 0.5)
	tw.tween_property(t, "modulate:a", 1.0, 0.3)
	tw.tween_callback(func() -> void:
		p.cerita.jam[str(p.cerita.peta)] = float(jam)
		if dunia != null and dunia.has_method("atur_jam"):
			dunia.atur_jam(float(jam)))
	tw.tween_interval(0.7)
	tw.tween_property(t, "modulate:a", 0.0, 0.2)
	tw.tween_property(c, "color:a", 0.0, 0.5)
	tw.tween_callback(func() -> void:
		c.queue_free()
		_jam_tunggu = false
		if screen == "dunia":
			_maju(id))


# --- Layar tumpuk ---------------------------------------------------------------------------------------------------------------------

func _tumpuk(c: Control) -> void:
	_lapis_atas.add_child(c)
	lapis.append(c)
	UI.guard(250)
	trail("buka " + str(c.get_script().resource_path.get_file()))
	_atur_jeda()


## Dunia berhenti dan tidak digambar selama ada layar penuh di atasnya (hemat baterai & GPU).
func _atur_jeda() -> void:
	if dunia == null:
		return
	var tertutup := not lapis.is_empty()
	_dasar.visible = tertutup
	dunia.jeda(tertutup)
	dunia.visible = not tertutup
	_hud_lapis.visible = not tertutup


func tutup_atas() -> void:
	if lapis.is_empty():
		return
	Voice.hush()
	var c: Control = lapis.pop_back()
	_lapis_atas.remove_child(c)
	c.queue_free()
	UI.guard(200)
	_atur_jeda()
	if lapis.is_empty():
		_segarkan_tujuan()
	elif lapis[-1].has_method("buka") and lapis[-1].get("phase") != null:
		lapis[-1].buka(str(lapis[-1].phase))   # ponsel: segarkan isi


func _tutup_semua_lapis() -> void:
	while not lapis.is_empty():
		var c: Control = lapis.pop_back()
		_lapis_atas.remove_child(c)
		c.queue_free()
	_atur_jeda()


func tutup_semua() -> void:
	tutup_modal()
	_tutup_semua_lapis()
	_segarkan_tujuan()


func buka_ponsel(apl := "beranda") -> void:
	if sibuk() or dunia == null:
		return
	_sfx("buka")
	var c := Ponsel.new()
	_tumpuk(c)
	c.setup(self, apl)
	c.tutup.connect(tutup_atas)


## Keterangan kecil di bawah ikon aplikasi ponsel. "baru" = daftar yang diberi warna perhatian.
func kabar_ponsel() -> Dictionary:
	var peta := str(p.cerita.peta)
	var samping: int = cerita.daftar(p, peta, "sampingan", "tersedia").size()
	var selesai := 0
	for x in p.proyek.values():
		selesai += int(int(x.bintang) > 0)
	var o := {"misi": "%d permintaan" % samping if samping > 0 else "", "album": "%d/%d" % [p.album.size(), cerita.kartu.size()],
		"lab": "%d/20" % selesai, "tas": UI.rupiah(int(p.rpg.uang)), "belajar": "kelas %d" % int(p.profile.grade), "peta": cerita.bab[peta].nama, "baru": []}
	if not cerita.keputusan_bebas(p, peta).is_empty():
		o.misi = "pesan masuk"
		o.baru.append("misi")
	return o


func _ada_kabar() -> bool:
	return not cerita.keputusan_bebas(p, str(p.cerita.peta)).is_empty()


func buka_aplikasi(apl: String, topik := "") -> void:
	match apl:
		"belajar":
			var v := LessonView.new()
			_tumpuk(v)
			v.setup(learning, p, rng, audio, data.doc.get("type_names", {}), learning.focus_grade(p) if topik != "" else 0)
			v.closed.connect(tutup_atas)
			v.changed.connect(save)
			v.session_done.connect(func(_r: Dictionary) -> void: _cek_prestasi())
			v.exam_done.connect(func(_r: Dictionary) -> void: _cek_prestasi())
			v.minta_duel.connect(func(m: String) -> void: buka_duel(m, "bima", ""))
			if topik != "":
				v.show_lesson(topik)
		"laporan":
			var v := ReportView.new()
			_tumpuk(v)
			v.setup(laporan())
			v.closed.connect(tutup_atas)
			v.belajar.connect(func(_m: String, t: String) -> void: buka_aplikasi("belajar", t))
		"peta":
			_buka_peta()


func laporan() -> Dictionary:
	var r: Dictionary = learning.report(p)
	r["waktu_total"] = int(p.waktu.total)
	var h: Array = (p.waktu.harian as Dictionary).keys()
	h.sort()
	r["waktu_hari"] = h.slice(-7).map(func(k): return [k, int(p.waktu.harian[k])])
	r["proyek"] = []
	for peta in PROYEK:
		for id in PROYEK[peta]:
			if int(p.proyek.get(id, {}).get("bintang", 0)) > 0:
				r.proyek.append([str(info_proyek(id).judul), int(p.proyek[id].bintang)])
	r["proyek_total"] = 20
	return r


func info_proyek(id: String) -> Dictionary:
	var o := {"id": id, "judul": id.capitalize(), "mapel": "ipa", "tujuan": ""}
	if ResourceLoader.exists(DIR_PROYEK + id + ".gd"):
		var s: Script = load(DIR_PROYEK + id + ".gd")
		if s != null and s.can_instantiate():
			o.merge(s.info(), true)
	return o


func buka_proyek(id: String, tingkat: int, id_misi: String) -> void:
	var c: Control = null
	if pabrik_proyek.is_valid():
		c = pabrik_proyek.call(id)
	elif ResourceLoader.exists(DIR_PROYEK + id + ".gd"):
		var s: Script = load(DIR_PROYEK + id + ".gd")
		if s != null and s.can_instantiate():
			c = s.new()
	if c == null:
		push_error("proyek tidak ada: " + id)
		toast("Proyek ini belum tersedia.")
		if id_misi != "":
			_maju(id_misi)
		return
	_tumpuk(c)
	UI.penuh(c)
	c.selesai.connect(_proyek_selesai.bind(tingkat, id_misi, c), CONNECT_ONE_SHOT)
	c.batal.connect(func() -> void:
		if lapis.has(c):
			tutup_atas(), CONNECT_ONE_SHOT)
	c.mulai(tingkat, {"nama": str(p.profile.name), "seed": rng.randi(), "sfx": _sfx, "hero": str(p.profile.hero)})


func _proyek_selesai(hasil: Dictionary, tingkat: int, id_misi: String, c: Control) -> void:
	if not lapis.has(c):
		return
	var h := Ekonomi.hadiah_proyek(p, hasil, tingkat)
	tutup_atas()
	save()
	if int(h.uang) > 0:
		toast("Proyek beres: %s dan %d XP" % [UI.rupiah(int(h.uang)), int(h.xp)])
	_cek_prestasi()
	if id_misi != "" and bool(hasil.get("lulus", false)):
		_maju(id_misi)


func _buka_soal(l: Dictionary, id_misi: String) -> void:
	var c := ChallengeView.new()
	_tumpuk(c)
	var t := str(l.topik)
	c.setup(learning, p, rng, audio, data.doc.get("type_names", {}), id_misi, l, t, _kelas_topik(t))
	c.closed.connect(tutup_atas)
	c.changed.connect(save)
	c.passed.connect(func(_i: String) -> void:
		tutup_atas()
		_maju(id_misi))


## Kelas soal untuk misi: kelas profil bila topik itu ada di sana, kalau tidak kelas milik topiknya.
func _kelas_topik(t: String) -> int:
	var g := int(p.profile.grade)
	var ada: Array = (data.topics.get(t, {}).get("grades", []) as Array).map(func(x): return int(x))
	return g if ada.is_empty() or ada.has(g) else int(ada[0])


func buka_keputusan(k: Dictionary, id_misi: String) -> void:
	var c := Keputusan.new()
	_tumpuk(c)
	c.setup(k, p, audio)
	c.closed.connect(tutup_atas)
	c.selesai.connect(func(id: String, i: int) -> void:
		p.keputusan[id] = i
		ekonomi.tambah(p, 0, 15)
		tutup_atas()
		save()
		_cek_prestasi()
		if id_misi != "":
			_maju(id_misi))


func buka_duel(mapel: String, lawan: String, id_misi: String) -> void:
	var c := Duel.new()
	_tumpuk(c)
	c.setup(learning, p, rng, audio, mapel, lawan, cerita.nama_tokoh(lawan, str(p.cerita.peta)), int(p.profile.grade))
	c.closed.connect(tutup_atas)
	c.changed.connect(save)
	c.selesai.connect(func(h: Dictionary) -> void:
		p.duel.main = int(p.duel.main) + 1
		if bool(h.menang):
			p.duel.menang = int(p.duel.menang) + 1
			ekonomi.tambah(p, 2000, 20)
		tutup_atas()
		save()
		_cek_prestasi()
		if id_misi != "":
			_maju(id_misi))


func _buka_peta() -> void:
	if dunia == null:
		return
	var c = load("res://games/education_smp/scripts/inti/layar_peta.gd").new()
	_tumpuk(c)
	c.setup(self)


# --- Tombol kembali, keluar, galat -----------------------------------------------------------------------------------------------------------

func go_back() -> void:
	if _modal != null:
		tutup_modal()
		return
	if not lapis.is_empty():
		var c: Control = lapis[-1]
		if c.has_method("kembali"):
			c.kembali()
		elif not (c.has_method("back") and c.back()):
			tutup_atas()
		return
	match screen:
		"judul", "galat":
			tanya_keluar()
		"profil", "bab", "setelan", "tamat":
			ke_judul()
		"dunia":
			if dialog != null and dialog.aktif():
				dialog.lanjut()
			elif not _jam_tunggu:
				buka_ponsel()


func tanya_keluar() -> void:
	modal("Kembali ke daftar game?", "Petualanganmu sudah tersimpan.", [["Tetap di sini", Callable(), UI.KARTU2], ["Ya, keluar", keluar, UI.KUNYIT]])


func keluar() -> void:
	_catat("tombol keluar")
	_exit_noted = true
	save()
	var gm := _gm()
	if gm != null:
		gm.exit_to_launcher()
	else:
		get_tree().quit()


func _galat(t: String) -> void:
	screen = "galat"
	var v := UI.vbox(20)
	_root.add_child(v)
	UI.penuh(v)
	v.offset_left = 60
	v.offset_top = 60
	v.offset_right = -60
	v.add_child(UI.label("Game belum bisa dibuka", 36, UI.KUNYIT))
	v.add_child(UI.label(t + "\nCoba pasang ulang game ini dari daftar game.", 24, UI.INK))
	v.add_child(UI.button("Kembali ke daftar game", keluar, UI.KUNYIT))


# --- Modal, toast, prestasi ----------------------------------------------------------------------------------------------------------------

## tombol: [[teks, Callable, warna], ...]
func modal(judul: String, teks: String, tombol: Array, ikon := "") -> void:
	tutup_modal()
	var g := ColorRect.new()
	g.name = "Modal"
	g.color = Color(UI.GELAP, 0.72)
	g.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(g)
	move_child(_toast, -1)
	UI.penuh(g)
	var ct := CenterContainer.new()
	ct.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(ct)
	UI.penuh(ct)
	var pn := UI.panel(UI.KARTU, 20)
	ct.add_child(pn)
	var v := UI.vbox(16)
	v.custom_minimum_size.x = 720
	pn.add_child(v)
	var h := UI.hbox(16)
	if ikon != "":
		h.add_child(Ikon.new(ikon, UI.GELAP, 64, UI.KUNYIT))
	var j := UI.label(judul, 32, UI.INK)
	UI.expand(j)
	j.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(j)
	v.add_child(h)
	v.add_child(UI.label(teks, 24, UI.INK if ikon != "" else UI.SOFT))
	var b := UI.hbox(12)
	for t in tombol:
		var cb: Callable = t[1]
		var k := UI.button(str(t[0]), func() -> void:
			tutup_modal()
			if cb.is_valid():
				cb.call(), t[2], 24, 68)
		UI.expand(k)
		b.add_child(k)
	v.add_child(b)
	_modal = g
	UI.guard(250)
	UI.fade_in(g)
	Voice.say_auto(judul + ". " + teks)
	if dunia != null and dunia.kendali != null:
		dunia.kendali.lepas()


func tutup_modal() -> void:
	if _modal != null and is_instance_valid(_modal):
		remove_child(_modal)
		_modal.queue_free()
	_modal = null


func modal_terbuka() -> bool:
	return _modal != null


## Tekan tombol modal ke-i (uji).
func tekan_modal(i: int) -> void:
	var b: Array = _modal.find_children("*", "Button", true, false)
	(b[i] as Button).pressed.emit()


func _bangun_toast() -> void:
	_toast = UI.panel(Color(UI.GELAP, 0.94), 16)
	_toast.name = "Toast"
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_l = UI.label("", 23, UI.INK, false)
	_toast.add_child(_toast_l)
	_toast.visible = false
	add_child(_toast)


func toast(t: String) -> void:
	_antre_toast.append(t)
	if not _toast.visible:
		_tampil_toast()


func _tampil_toast() -> void:
	if _antre_toast.is_empty():
		_toast.visible = false
		return
	_toast_l.text = str(_antre_toast.pop_front())
	_toast.visible = true
	_toast.modulate.a = 0.0
	_toast.reset_size()
	var a := UI.aman(self)
	_toast.position = Vector2((size.x - _toast.size.x) * 0.5, a[1] + 108.0)
	var tw := _toast.create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.18)
	tw.tween_interval(1.9)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.25)
	tw.tween_callback(_tampil_toast)


func _cek_prestasi() -> void:
	for x in ekonomi.periksa_prestasi(p, cerita.misi):
		toast("Prestasi: %s" % str(x.nama))


func _kilat() -> void:
	var c := ColorRect.new()
	c.color = Color.WHITE
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_lapis.add_child(c)
	UI.penuh(c)
	var tw := c.create_tween()
	tw.tween_property(c, "color:a", 0.0, 0.35)
	tw.tween_callback(c.queue_free)


# --- Tiap bingkai ------------------------------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if screen != "dunia" or dunia == null:
		return
	_detik += minf(dt, 1.0)
	if _detik >= 5.0:
		_detik -= 5.0
		p.waktu.total = int(p.waktu.total) + 5
		var h := Time.get_date_string_from_system()
		p.waktu.harian[h] = int(p.waktu.harian.get(h, 0)) + 5
		if p.waktu.harian.size() > 30:
			var k: Array = p.waktu.harian.keys()
			k.sort()
			p.waktu.harian.erase(k[0])
	_t_simpan += dt
	if _t_simpan > SIMPAN_TIAP:
		_t_simpan = 0.0
		save()
	_t_jarak += dt
	if _t_jarak > 0.3 and hud != null and lapis.is_empty():
		_t_jarak = 0.0
		if dunia.has_method("jarak_tujuan"):
			hud.jarak(dunia.jarak_tujuan())
		if _gerak_awal.is_finite() and dunia.posisi_pemain().distance_to(_gerak_awal) > 3.0:
			_gerak_awal = Vector3.INF
			p.seen["gerak"] = true
			hud.petunjuk("")


# --- Diagnosis (jejak langkah & mode aman) ----------------------------------------------------------------------------------------------------------

func _catat(alasan: String) -> void:
	if p.is_empty():
		return
	var d: Array = p.get("diag", [])
	d.append({"at": Time.get_datetime_string_from_system(false, true), "reason": alasan, "screen": screen, "ver": VERSION})
	p["diag"] = d.slice(-10)


func _reset_mode_aman() -> void:
	if int(p.get("safe_level", 0)) > 0 and str(p.get("safe_reset", "")) != VERSION:
		p["safe_level"] = 0
		p["safe_reset"] = VERSION


func _periksa_jejak() -> void:
	if not FileAccess.file_exists(TRAIL_PATH):
		return
	var b := FileAccess.get_file_as_string(TRAIL_PATH).strip_edges().split("\n")
	if b.is_empty() or b[-1] == "" or b[-1].ends_with(" END") or b[-1].ends_with(" PAUSE"):
		return
	var ekor := Array(b.slice(-30))
	p["safe_level"] = mini(int(p.get("safe_level", 0)) + 1, 2)
	p["safe_reset"] = VERSION
	p.settings.music = false
	p["crash"] = {"found_at": Time.get_datetime_string_from_system(false, true), "kind": "crash", "trail": ekor, "safe_level": int(p.safe_level)}
	_catat("tertutup tidak normal, langkah terakhir: %s" % str(ekor[-1]))
	save()


## Matikan mode aman dari Setelan.
func matikan_mode_aman() -> void:
	p["safe_level"] = 0
	p.settings.music = true
	terapkan_setelan()
	save()


func _buka_jejak() -> void:
	_trail = FileAccess.open(TRAIL_PATH, FileAccess.WRITE)
	UI.on_press = func(t: String) -> void:
		trail("tombol " + t)
		_sfx("klik")
	trail("BUKA v%s | %s | %s %s | %s | layar %s | mode aman %d" % [VERSION, OS.get_model_name(), OS.get_name(), OS.get_version(),
		RenderingServer.get_video_adapter_name(), str(get_viewport().get_visible_rect().size), int(p.get("safe_level", 0))])


func trail(t: String) -> void:
	if _trail == null:
		return
	_trail.store_line("%s %s" % [Time.get_time_string_from_system(), t])
	_trail.flush()
