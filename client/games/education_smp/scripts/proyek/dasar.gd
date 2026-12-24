extends Control
## Kerangka bersama proyek SMP (Kontrak 3). Alur: buka -> atur -> jalan -> akibat -> (coba lagi | konsep -> cek 2 soal -> hasil).
##
## CARA MEMBUAT PROYEK:  extends "res://games/education_smp/scripts/proyek/dasar.gd"
##   static func info() -> Dictionary        {id, judul, mapel, topik, kelas, tujuan, cara[3], konsep}
##   func _siapkan()                         buat soal dari `rng` & `tingkat`; isi `masalah`, `tugas`, `petunjuk`[3], `penutur`
##   func _buat_panel(p: VBoxContainer)      isi panel kendali kanan: geser(), pilihan(), tombol(), tabel(), Grafik.new(), Control apa saja
##   func _gambar_latar(c)                   latar diam (digambar sekali; panggil segarkan_latar() bila berubah)
##   func _gambar(c)                         digambar tiap bingkai: pakai G.xxx(c, ...), waktu `t`, lebar `L`, tinggi T=656
##   func _gambar_atas(c)                    (opsional) di atas kartu seret
##   func _sentuh(jenis, pos)                (opsional) "tekan" | "geser" | "lepas" pada pentas
##   func _kartu_dilepas(k, pos) -> bool     (opsional) kartu() dijatuhkan; false = kartu pulang
##   func _tata_ulang()                      (opsional) dipanggil saat L berubah (susun ulang kartu)
##   func _boleh_jalan() -> String           (opsional) "" = boleh; selain itu pesan kenapa belum bisa
##   func _mulai_jalan()                     tombol Jalankan ditekan: siapkan keadaan awal gerak
##   func _langkah(dt)                       dipanggil 60x/detik tetap (dt = 1/60) selama jalan; akhiri dgn berhasil()/gagal()/akhiri()
##   func _siap_lagi()                       kembali ke keadaan sebelum dijalankan (pengaturan pemain tetap)
##   func _konsep() -> String                teks BBCode; warna kunyit untuk rumus: [color=#f2b33d]..[/color]
##   func _cek() -> Array                    2 soal {q, pilihan: [..], benar: idx, jelas}
##   func _isi_benar() / _isi_salah()        isi kendali persis seperti pemain (lewat Geser.isi(), Pilihan.isi(), dst.)
## Bintang: kualitas (dari proyek) dibatasi percobaan gagal: <=1 gagal: 3, <=3: 2, lebih: 1; petunjuk ketiga membatasi ke 2.
## `selesai` dipancarkan tepat sekali; `batal` bila keluar sebelum lulus.

signal selesai(hasil: Dictionary)
signal batal

const G := preload("res://games/education_smp/scripts/proyek/gambar.gd")
const T := 656.0
const DT := 1.0 / 60.0
const LATAR := Color("13262f")
const KARTU_W := Color("1d3844")
const TEPI := Color("35596a")
const TEKS := Color("f3f6f4")
const REDUP := Color("a9c0c6")
const KUNYIT := Color("f2b33d")
const DAUN := Color("4fb286")
const BATA := Color("e0694a")
const LANGIT := Color("5aa9e6")
const NAMA_MAPEL := {"matematika": "Matematika", "ipa": "IPA", "ips": "IPS", "bahasa": "Bahasa Indonesia", "inggris": "Bahasa Inggris", "informatika": "Informatika", "pancasila": "Pancasila"}

# --- isi oleh proyek ---
var masalah := ""
var tugas := ""
var petunjuk: Array = []
var penutur := {"nama": "Raka", "gaya": {"baju": "2f7f9f"}}

# --- keadaan ---
var tingkat := 1
var ctx: Dictionary = {}
var rng := RandomNumberGenerator.new()
var fase := ""  # buka, atur, jalan, akibat, konsep, cek, hasil
var t := 0.0
var L := 900.0
var coba := 0
var gagal_n := 0
var petunjuk_ke := 0
var bintang := 0
var lulus := false
var kali_cepat := 1.0
var uji_cepat := false  ## true: Jalankan langsung dihitung sampai akibat (untuk uji)

var pentas: Control
var panel: VBoxContainer
var tombol_jalan: Button
var tombol_petunjuk: Button
var _panggung: Control
var _latar: Control
var _depan: Control
var _atas: Control
var _gulung: ScrollContainer
var _tugas_l: Label
var _bilah: Control
var _hasil_box: VBoxContainer
var _lapis: Control
var _dialog: Control
var _cepat_b: Button
var _status: Label
var _sisa := 0.0
var _partikel: Array = []
var _sudah := false
var _benih := 0
var _soal: Array = []
var _soal_i := 0
var _teks_jalan := "Jalankan"
var _pesan_akhir := ""
var _t_hasil := 0.0
var _simpan := {}  # hasil lulus sebelum menekan "Soal baru"


static func info() -> Dictionary:
	return {}


func _siapkan() -> void: pass
func _buat_panel(_p: VBoxContainer) -> void: pass
func _gambar_latar(_c: CanvasItem) -> void: pass
func _gambar(_c: CanvasItem) -> void: pass
func _gambar_atas(_c: CanvasItem) -> void: pass
func _sentuh(_jenis: String, _pos: Vector2) -> void: pass
func _kartu_dilepas(_k: Control, _pos: Vector2) -> bool: return false
func _tata_ulang() -> void: pass
func _boleh_jalan() -> String: return ""
func _mulai_jalan() -> void: pass
func _langkah(_dt: float) -> void: pass
func _siap_lagi() -> void: pass
func _konsep() -> String: return ""
func _cek() -> Array: return []
func _isi_benar() -> void: pass
func _isi_salah() -> void: pass


func info_ku() -> Dictionary:
	return get_script().info()


# --- mulai -----------------------------------------------------------------------------------------------------------

func mulai(tk: int, c: Dictionary) -> void:
	tingkat = clampi(tk, 1, 3)
	ctx = c
	_benih = int(c.get("seed", 1))
	_sudah = false
	_simpan = {}
	_mulai_baru()


func _mulai_baru() -> void:
	rng.seed = hash("%s/%d/%d" % [str(info_ku().get("id", "")), tingkat, _benih])
	coba = 0
	gagal_n = 0
	petunjuk_ke = 0
	bintang = 0
	lulus = false
	_partikel.clear()
	for k in get_children():
		remove_child(k)
		k.queue_free()
	_dialog = null
	_siapkan()
	_bangun()
	fase = "buka"
	_layar_buka()


func _bangun() -> void:
	theme = buat_tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = LATAR
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# bilah atas
	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 64
	bar.offset_left = 8
	bar.offset_right = -16
	bar.add_theme_constant_override("separation", 14)
	add_child(bar)
	var keluar := tombol("", kembali, "hantu")
	keluar.name = "Keluar"
	keluar.custom_minimum_size = Vector2(60, 56)
	keluar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	keluar.draw.connect(func() -> void:
		var m := keluar.size * 0.5
		G.jalur(keluar, PackedVector2Array([m + Vector2(5, -12), m + Vector2(-8, 0), m + Vector2(5, 12)]), TEKS, 4.0))
	bar.add_child(keluar)
	var jd := teks_l(str(info_ku().get("judul", "")), 26)
	jd.autowrap_mode = TextServer.AUTOWRAP_OFF
	jd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	jd.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bar.add_child(jd)
	var tk := Control.new()
	tk.custom_minimum_size = Vector2(192, 40)
	tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tk.draw.connect(func() -> void:
		var r := G.label(tk, Vector2(20, 20), "Tingkat %d" % tingkat, 20, KUNYIT, KARTU_W, 0)
		for i in 3:
			G.bulat(tk, Vector2(r.end.x + 14 + i * 16, 20), 5, KUNYIT if i < tingkat else TEPI))
	bar.add_child(tk)
	var isi := Control.new()
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(isi)
	_status = teks_l("", 20, REDUP)
	_status.autowrap_mode = TextServer.AUTOWRAP_OFF
	_status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status.size_flags_horizontal = Control.SIZE_SHRINK_END
	bar.add_child(_status)
	_bilah = bar
	# panggung
	_panggung = Control.new()
	_panggung.clip_contents = true
	_panggung.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panggung)
	pentas = Control.new()
	pentas.mouse_filter = Control.MOUSE_FILTER_STOP
	pentas.gui_input.connect(_masukan_pentas)
	_panggung.add_child(pentas)
	_latar = _lembar(func(c: Control) -> void: _gambar_latar(c))
	_depan = _lembar(func(c: Control) -> void: _gambar(c))
	pentas.add_child(_latar)
	pentas.add_child(_depan)
	_atas = _lembar(func(c: Control) -> void:
		_gambar_atas(c)
		_gambar_partikel(c))
	_atas.z_index = 20
	pentas.add_child(_atas)
	# panel kanan
	var pn := PanelContainer.new()
	pn.name = "PanelKanan"
	pn.add_theme_stylebox_override("panel", gaya_kotak(LATAR, 0, 14))
	add_child(pn)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pn.add_child(v)
	var tg := PanelContainer.new()
	tg.add_theme_stylebox_override("panel", gaya_kotak(KARTU_W, 12, 12, TEPI))
	_tugas_l = teks_l(tugas, 20)
	tg.add_child(_tugas_l)
	v.add_child(tg)
	_gulung = ScrollContainer.new()
	_gulung.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gulung.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_gulung)
	panel = VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation", 10)
	_gulung.add_child(panel)
	_hasil_box = VBoxContainer.new()
	_hasil_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hasil_box.add_theme_constant_override("separation", 12)
	_hasil_box.visible = false
	v.add_child(_hasil_box)
	var bw := HBoxContainer.new()
	bw.name = "Bawah"
	bw.add_theme_constant_override("separation", 10)
	v.add_child(bw)
	tombol_petunjuk = tombol("Petunjuk", tekan_petunjuk, "garis")
	bw.add_child(tombol_petunjuk)
	tombol_jalan = tombol(_teks_jalan, tekan_jalankan, "utama")
	tombol_jalan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bw.add_child(tombol_jalan)
	_cepat_b = tombol("Percepat", _ganti_cepat, "garis")
	_cepat_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cepat_b.visible = false
	bw.add_child(_cepat_b)
	_lapis = Control.new()
	_lapis.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lapis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lapis.z_index = 50
	add_child(_lapis)
	_ukur()
	_buat_panel(panel)
	_status_baru()
	if not resized.is_connected(_ukur):
		resized.connect(_ukur)


func _lembar(f: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(f.bind(c))
	return c


func _ukur() -> void:
	if _panggung == null or not is_instance_valid(_panggung):
		return
	var s := size
	if s.x < 100 or s.y < 100:
		s = Vector2(1280, 720)
	var lp := clampf(s.x * 0.297, 372.0, 430.0)
	var w := s.x - lp
	var h := s.y - 64.0
	_panggung.position = Vector2(0, 64)
	_panggung.size = Vector2(w, h)
	var k := minf(h / T, w / 880.0)
	var baru := w / k
	pentas.scale = Vector2(k, k)
	pentas.size = Vector2(baru, T)
	pentas.position = Vector2(0, h - T * k)
	var pn: Control = get_node("PanelKanan")
	pn.position = Vector2(w, 64)
	pn.size = Vector2(lp, h)
	L = baru
	_latar.queue_redraw()
	_tata_ulang()


func segarkan_latar() -> void:
	_latar.queue_redraw()


func _status_baru() -> void:
	_status.text = "Percobaan %d" % (coba + 1) if fase != "jalan" else "Percobaan %d" % coba


# --- waktu -----------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if fase == "":
		return
	t += dt
	_t_hasil += dt
	if fase == "jalan":
		_sisa = minf(_sisa + dt * kali_cepat, 0.25)
		while _sisa >= DT and fase == "jalan":
			_sisa -= DT
			_langkah(DT)
	_gerak_partikel(minf(dt, 0.05))
	_depan.queue_redraw()
	_atas.queue_redraw()


func _habiskan() -> void:
	var n := 0
	while fase == "jalan" and n < 60 * 240:
		_langkah(DT)
		n += 1
	if fase == "jalan":
		push_error("SIMULASI TIDAK SELESAI: %s" % str(info_ku().get("id", "")))
		gagal("Simulasi terlalu lama.")


func _ganti_cepat() -> void:
	kali_cepat = 3.0 if kali_cepat < 2.0 else 1.0
	_cepat_b.text = "Normal" if kali_cepat > 2.0 else "Percepat"


# --- alur ------------------------------------------------------------------------------------------------------------

func tekan_mulai() -> void:
	if fase != "buka":
		return
	sfx("klik")
	_tutup_lapis()
	fase = "atur"


func atur_jalankan(teks: String, aktif := true) -> void:
	_teks_jalan = teks
	tombol_jalan.text = teks
	tombol_jalan.disabled = not aktif


func tekan_jalankan() -> void:
	if fase != "atur":
		return
	var kenapa := _boleh_jalan()
	if kenapa != "":
		sfx("salah")
		pesan(kenapa, BATA)
		return
	_tutup_pesan()
	coba += 1
	fase = "jalan"
	_sisa = 0.0
	tombol_jalan.visible = false
	tombol_petunjuk.visible = false
	_cepat_b.visible = true
	_kunci_panel(true)
	_status_baru()
	sfx("mesin")
	_mulai_jalan()
	if uji_cepat:
		_habiskan()


## Lulus dengan kualitas bintang 1..3.
func berhasil(kualitas := 3, teks := "", data := []) -> void:
	akhiri(true, kualitas, teks, data)


func gagal(teks: String, data := []) -> void:
	akhiri(false, 0, teks, data)


## data: [[label, nilai], ...] ditampilkan sebagai tabel kecil.
func akhiri(ok: bool, kualitas: int, teks: String, data := []) -> void:
	if fase != "jalan":
		return
	fase = "akibat"
	lulus = ok
	_pesan_akhir = teks
	_cepat_b.visible = false
	if ok:
		var batas := 3 if gagal_n <= 1 else (2 if gagal_n <= 3 else 1)
		if petunjuk_ke >= 3:
			batas = mini(batas, 2)
		bintang = maxi(bintang, clampi(mini(kualitas, batas), 1, 3))
		sfx("benar")
		percik(Vector2(L * 0.3, 120), "konfeti", 30)
		percik(Vector2(L * 0.7, 120), "konfeti", 30)
	else:
		gagal_n += 1
		sfx("salah")
	_kunci_panel(false)
	_gulung.visible = false
	_hasil_box.visible = true
	_kosong(_hasil_box)
	_hasil_box.add_child(teks_l("Berhasil!" if ok else "Belum pas", 30, DAUN if ok else BATA))
	if ok:
		_hasil_box.add_child(baris_bintang(clampi(kualitas, 1, bintang), 22))
	var gl := ScrollContainer.new()
	gl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gl.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_hasil_box.add_child(gl)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	gl.add_child(vb)
	vb.add_child(teks_l(teks, 21))
	if not data.is_empty():
		vb.add_child(tabel([], data))
	if ok:
		var bl := tombol("Lihat ilmunya", tekan_lanjut, "utama")
		bl.name = "Lanjut"
		_hasil_box.add_child(bl)
		if bintang < 3:
			_hasil_box.add_child(tombol("Coba lebih rapi", tekan_ulang, "garis"))
	else:
		_hasil_box.add_child(tombol("Coba lagi", tekan_ulang, "utama"))


func tekan_ulang() -> void:
	if fase != "akibat":
		return
	sfx("klik")
	fase = "atur"
	_hasil_box.visible = false
	_gulung.visible = true
	tombol_jalan.visible = true
	tombol_petunjuk.visible = true
	_siap_lagi()
	_status_baru()
	if gagal_n == 2 and petunjuk_ke == 0 and not lulus:
		pesan("Mentok? Tekan Petunjuk, tidak mengurangi bintang.", KUNYIT)


## Tiga tahap: arah, cara, hampir-jawaban. Ditampilkan sebagai pita di atas pentas.
func tekan_petunjuk() -> void:
	if fase != "atur" or petunjuk.is_empty():
		return
	sfx("buka")
	petunjuk_ke = mini(petunjuk_ke + 1, petunjuk.size())
	pesan("Petunjuk %d/%d. %s" % [petunjuk_ke, petunjuk.size(), str(petunjuk[petunjuk_ke - 1])], KUNYIT)


func tekan_lanjut() -> void:
	if fase != "akibat" or not lulus:
		return
	sfx("buka")
	fase = "konsep"
	_layar_konsep()


func tekan_cek() -> void:
	if fase != "konsep":
		return
	sfx("klik")
	fase = "cek"
	_soal = _cek()
	_soal_i = 0
	if _soal.is_empty():
		_ke_hasil()
	else:
		_layar_soal()


## Jawab soal cek; idx mengacu ke urutan asli `pilihan`.
func jawab_cek(idx: int) -> void:
	if fase != "cek" or _soal_i >= _soal.size():
		return
	var s: Dictionary = _soal[_soal_i]
	var ok := idx == int(s.benar)
	sfx("benar" if ok else "salah")
	for b in _lapis.find_children("Pil_*", "Button", true, false):
		if int(str(b.name).get_slice("_", 1)) == idx:
			b.add_theme_stylebox_override("normal", gaya_kotak(DAUN if ok else BATA, 12, 12))
			b.add_theme_stylebox_override("disabled", gaya_kotak(DAUN if ok else BATA, 12, 12))
			b.add_theme_color_override("font_disabled_color", TEKS)
			b.disabled = true
		elif ok:
			b.disabled = true
	var j: Label = _lapis.find_child("Jelas", true, false)
	j.text = str(s.jelas) if ok else "Belum tepat. Pikirkan lagi apa yang terjadi di percobaanmu, lalu pilih yang lain."
	j.add_theme_color_override("font_color", DAUN.lightened(0.3) if ok else BATA.lightened(0.35))
	if ok:
		(_lapis.find_child("Terus", true, false) as Button).disabled = false


func tekan_terus() -> void:
	if fase != "cek":
		return
	sfx("klik")
	_soal_i += 1
	if _soal_i < _soal.size():
		_layar_soal()
	else:
		_ke_hasil()


func _ke_hasil() -> void:
	fase = "hasil"
	sfx("bintang")
	_layar_hasil()


func tekan_selesai() -> void:
	if fase != "hasil" or _sudah:
		return
	_sudah = true
	sfx("klik")
	selesai.emit(_hasil_kini())


func _hasil_kini() -> Dictionary:
	return {"id": str(info_ku().get("id", "")), "lulus": true, "bintang": maxi(bintang, int(_simpan.get("bintang", 0))), "coba": coba + int(_simpan.get("coba", 0))}


## Tombol kembali (bilah atas / Android). true = sudah ditangani.
func kembali() -> bool:
	if _sudah:
		return true
	if is_instance_valid(_dialog):
		_dialog.queue_free()
		_dialog = null
		return true
	if fase == "hasil":
		tekan_selesai()
		return true
	if fase == "buka" or fase == "":
		_keluar()
		return true
	_dialog = _tirai()
	_dialog.z_index = 60
	add_child(_dialog)
	var v := _kartu_tengah(_dialog, 560)
	v.add_child(teks_l("Keluar dari proyek ini?", 28))
	v.add_child(teks_l("Kemajuan percobaan ini tidak disimpan. Kamu bisa mengulangnya kapan saja.", 21, REDUP))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	for b in [tombol("Keluar", _keluar, "garis"), tombol("Lanjut main", kembali, "utama")]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return true


func _keluar() -> void:
	if _sudah:
		return
	_sudah = true
	if not _simpan.is_empty():
		selesai.emit(_simpan)
	else:
		batal.emit()


func sfx(nama: String) -> void:
	var f = ctx.get("sfx")
	if f is Callable and f.is_valid():
		f.call(nama)


# --- layar -----------------------------------------------------------------------------------------------------------

func _tirai() -> Control:
	var r := ColorRect.new()
	r.color = Color(0.03, 0.09, 0.12, 0.72)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return r


func _kartu_tengah(induk: Control, lebar: float) -> VBoxContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(cc)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = lebar
	p.add_theme_stylebox_override("panel", gaya_kotak(KARTU_W, 20, 26, TEPI))
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	p.modulate.a = 0.0
	if is_inside_tree():
		p.create_tween().tween_property(p, "modulate:a", 1.0, 0.25)
	else:
		p.modulate.a = 1.0
	return v


func _tutup_lapis() -> void:
	_kosong(_lapis)
	_lapis.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _kosong(n: Node) -> void:
	for k in n.get_children():
		n.remove_child(k)
		k.queue_free()


func kosongkan_panel() -> void:
	_kosong(panel)


func _layar_buka() -> void:
	_tutup_lapis()
	var tr := _tirai()
	_lapis.add_child(tr)
	var i := info_ku()
	var v := _kartu_tengah(tr, 900)
	v.add_child(teks_l("%s kelas %s" % [NAMA_MAPEL.get(str(i.get("mapel", "")), ""), str(i.get("kelas", 7))], 20, KUNYIT))
	v.add_child(teks_l(str(i.get("judul", "")), 34))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var ft := Control.new()
	ft.custom_minimum_size = Vector2(150, 176)
	ft.clip_contents = true
	ft.draw.connect(func() -> void:
		G.kotak(ft, Rect2(Vector2.ZERO, ft.size), 14, Color("2f6b74"))
		G.bulat(ft, Vector2(75, 80), 62, Color("3f8791"))
		G.wajah(ft, Vector2(75, 82), 38, penutur.gaya, 1.0)
		G.kotak(ft, Rect2(0, ft.size.y - 34, ft.size.x, 34), 0, Color(LATAR, 0.9))
		G.teks(ft, Vector2(75, ft.size.y - 17), str(penutur.nama), 20, TEKS, 1))
	ft.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(ft)
	var kn := VBoxContainer.new()
	kn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kn.add_theme_constant_override("separation", 12)
	h.add_child(kn)
	kn.add_child(teks_l(masalah, 22))
	kn.add_child(teks_l("Tujuan: " + tugas, 21, KUNYIT))
	var cara: Array = i.get("cara", [])
	for n in cara.size():
		v.add_child(teks_l("%d.  %s" % [n + 1, str(cara[n])], 20, REDUP))
	var b := tombol("Mulai", tekan_mulai, "utama")
	b.name = "Mulai"
	v.add_child(b)


func _layar_konsep() -> void:
	_tutup_lapis()
	var tr := _tirai()
	_lapis.add_child(tr)
	var v := _kartu_tengah(tr, 940)
	v.add_child(teks_l("Kenapa bisa begitu?", 32))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("normal_font_size", 22)
	r.add_theme_font_size_override("bold_font_size", 22)
	r.add_theme_color_override("default_color", TEKS)
	r.add_theme_constant_override("line_separation", 5)
	r.text = _konsep()
	v.add_child(r)
	var b := tombol("Cek pemahaman", tekan_cek, "utama")
	b.name = "KeCek"
	v.add_child(b)


func _layar_soal() -> void:
	_tutup_lapis()
	var s: Dictionary = _soal[_soal_i]
	var tr := _tirai()
	_lapis.add_child(tr)
	var v := _kartu_tengah(tr, 860)
	v.add_child(teks_l("Cek pemahaman %d dari %d" % [_soal_i + 1, _soal.size()], 20, KUNYIT))
	v.add_child(teks_l(str(s.q), 25))
	var urut := range((s.pilihan as Array).size())
	for a in range(urut.size() - 1, 0, -1):
		var j := rng.randi_range(0, a)
		var x = urut[a]
		urut[a] = urut[j]
		urut[j] = x
	for a in urut:
		var b := tombol(str(s.pilihan[a]), jawab_cek.bind(a), "garis")
		b.name = "Pil_%d" % a
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(b)
	var jl := teks_l(" ", 21)
	jl.name = "Jelas"
	jl.custom_minimum_size.y = 62
	v.add_child(jl)
	var n := tombol("Lanjut", tekan_terus, "utama")
	n.name = "Terus"
	n.disabled = true
	v.add_child(n)


func _layar_hasil() -> void:
	_tutup_lapis()
	var tr := _tirai()
	_lapis.add_child(tr)
	var v := _kartu_tengah(tr, 640)
	_t_hasil = 0.0
	var jd := teks_l("Masalah terpecahkan", 34)
	jd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(jd)
	var bt := Control.new()
	bt.custom_minimum_size = Vector2(0, 130)
	bt.draw.connect(func() -> void:
		for i in 3:
			var p := Vector2(bt.size.x * 0.5 + (i - 1) * 124, 66 + (0 if i == 1 else 10))
			G.bintang(bt, p, 52, false)
			var a := clampf((_t_hasil - 0.25 - i * 0.35) / 0.35, 0.0, 1.0)
			if i < bintang and a > 0.0:
				G.bintang(bt, p, 52 * (a + sin(a * PI) * 0.35), true))
	v.add_child(bt)
	get_tree_atau_null(bt)
	var ps := teks_l({1: "Selesai! Ulangi dengan lebih sedikit salah untuk bintang berikutnya.", 2: "Bagus! Satu bintang lagi kalau atur lebih teliti.", 3: "Sempurna. Pengaturanmu tepat dan teliti."}[bintang], 22)
	ps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ps)
	var pd := teks_l("Dijalankan %d kali. %s" % [coba, str(info_ku().get("konsep", ""))], 20, REDUP)
	pd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pd)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var ul := tombol("Soal baru", _soal_baru, "garis")
	var sl := tombol("Selesai", tekan_selesai, "utama")
	sl.name = "Selesai"
	for b in [ul, sl]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)


func get_tree_atau_null(bt: Control) -> void:
	if is_inside_tree():
		var tw := bt.create_tween()
		tw.tween_method(func(_x: float) -> void: bt.queue_redraw(), 0.0, 1.0, 1.8)


func _soal_baru() -> void:
	if _sudah:
		return
	_simpan = _hasil_kini()
	_benih = int(rng.randi() % 1000000) + 1
	_mulai_baru()


## Pita pesan di atas pentas (petunjuk/umpan balik); ketuk untuk menutup.
func pesan(s: String, w := KUNYIT) -> void:
	_tutup_pesan()
	var b := PanelContainer.new()
	b.name = "Pesan"
	b.z_index = 30
	b.add_theme_stylebox_override("panel", gaya_kotak(Color(LATAR, 0.95), 14, 14, w))
	var l := teks_l(s, 21)
	l.custom_minimum_size.x = _panggung.size.x - 64
	b.add_child(l)
	_panggung.add_child(b)
	b.position = Vector2(16, 12)
	b.size = Vector2(_panggung.size.x - 32, 0)
	b.set_deferred("size", Vector2(_panggung.size.x - 32, 0))
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			_tutup_pesan())
	if is_inside_tree():
		var tw := b.create_tween()
		tw.tween_interval(6.0 + s.length() * 0.07)
		tw.tween_property(b, "modulate:a", 0.0, 0.4)
		tw.tween_callback(b.queue_free)


func _tutup_pesan() -> void:
	for k in _panggung.get_children():
		if str(k.name).begins_with("Pesan"):
			_panggung.remove_child(k)
			k.queue_free()


# --- sentuhan pentas -------------------------------------------------------------------------------------------------

func _masukan_pentas(e: InputEvent) -> void:
	if fase != "atur":
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_sentuh("tekan" if e.pressed else "lepas", e.position)
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_sentuh("geser", e.position)


# --- partikel --------------------------------------------------------------------------------------------------------

## jenis: konfeti | air | debu | asap | kilau | api
func percik(p: Vector2, jenis: String, n := 12, w := Color.TRANSPARENT) -> void:
	if uji_cepat:
		return
	for i in n:
		if _partikel.size() > 220:
			return
		var a := randf() * TAU
		var o := {"p": p, "j": jenis, "u": 0.0, "r": randf_range(3, 7), "s": randf() * TAU, "g": 0.0, "m": 1.0}
		match jenis:
			"konfeti":
				o.v = Vector2(randf_range(-240, 240), randf_range(-360, -80)); o.g = 420.0; o.m = randf_range(1.6, 2.6)
				o.w = [KUNYIT, DAUN, BATA, LANGIT, TEKS][i % 5]
			"air":
				o.v = Vector2(randf_range(-90, 90), randf_range(-230, -60)); o.g = 620.0; o.m = 0.8; o.w = Color("a9e2f2")
			"debu":
				o.v = Vector2(randf_range(-50, 50), randf_range(-45, -5)); o.m = 0.9; o.r = randf_range(5, 12); o.w = Color("cdb28a", 0.35)
			"asap":
				o.v = Vector2(randf_range(-12, 12), randf_range(-60, -30)); o.m = 1.8; o.r = randf_range(7, 13); o.w = Color(1, 1, 1, 0.32)
			"api":
				o.v = Vector2(randf_range(-20, 20), randf_range(-90, -40)); o.m = 0.6; o.w = Color("ff9d3c")
			_:
				o.v = Vector2(cos(a), sin(a)) * randf_range(30, 130); o.m = 0.8; o.w = Color("ffe9a0")
		if w.a > 0.0:
			o.w = w
		_partikel.append(o)


func _gerak_partikel(dt: float) -> void:
	for i in range(_partikel.size() - 1, -1, -1):
		var o: Dictionary = _partikel[i]
		o.u += dt
		if o.u >= o.m:
			_partikel.remove_at(i)
			continue
		o.v.y += o.g * dt
		if o.j == "konfeti":
			o.v *= 1.0 - 1.2 * dt
		o.p += o.v * dt


func _gambar_partikel(c: CanvasItem) -> void:
	for o in _partikel:
		var a: float = 1.0 - o.u / o.m
		var w := Color(o.w, o.w.a * minf(1.0, a * 2.0))
		if o.j == "konfeti":
			var d := Vector2(o.r, 0).rotated(o.s + o.u * 5.0)
			var n := d.orthogonal() * 0.5 * sin(o.u * 9.0 + o.s)
			c.draw_line(o.p - d, o.p + d, w, maxf(2.0, n.length() * 2.0))
		elif o.j == "asap" or o.j == "debu":
			c.draw_circle(o.p, o.r * (1.6 - a * 0.6), w)
		else:
			c.draw_circle(o.p, o.r * (0.4 + 0.5 * a), w)


# --- komponen --------------------------------------------------------------------------------------------------------

static func gaya_kotak(w: Color, sudut := 12, jarak := 10, tepi := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = w
	s.set_corner_radius_all(sudut)
	s.set_content_margin_all(jarak)
	if tepi.a > 0.0:
		s.border_color = tepi
		s.set_border_width_all(2)
	return s


static func buat_tema() -> Theme:
	var th := Theme.new()
	th.default_font_size = 20
	th.set_color("font_color", "Label", TEKS)
	for m in ["normal", "hover", "pressed", "disabled", "focus"]:
		th.set_stylebox(m, "Button", StyleBoxEmpty.new() if m == "focus" else gaya_kotak(KARTU_W, 12, 12, TEPI))
	var g := gaya_kotak(TEPI, 5, 0)
	th.set_stylebox("scroll", "VScrollBar", gaya_kotak(LATAR, 4, 3))
	th.set_stylebox("grabber", "VScrollBar", g)
	th.set_stylebox("grabber_highlight", "VScrollBar", g)
	th.set_stylebox("grabber_pressed", "VScrollBar", g)
	return th


func teks_l(s: String, uk := 20, w := TEKS) -> Label:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", uk)
	l.add_theme_color_override("font_color", w)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## gaya: "utama" (kunyit) | "garis" | "hantu" | "daun" | "bata"
func tombol(s: String, cb: Callable, gaya := "garis") -> Button:
	var b := Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(60, 58)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22 if gaya == "utama" else 20)
	var w: Color = {"utama": KUNYIT, "daun": DAUN, "bata": BATA, "garis": KARTU_W, "hantu": Color(KARTU_W, 0.0)}[gaya]
	var hr := LATAR if gaya in ["utama", "daun"] else TEKS
	var tepi := TEPI if gaya == "garis" else Color.TRANSPARENT
	b.add_theme_stylebox_override("normal", gaya_kotak(w, 12, 12, tepi))
	b.add_theme_stylebox_override("hover", gaya_kotak(w.lightened(0.06) if w.a > 0 else Color(KARTU_W, 0.7), 12, 12, tepi))
	b.add_theme_stylebox_override("pressed", gaya_kotak(w.darkened(0.15) if w.a > 0 else KARTU_W, 12, 12, tepi))
	b.add_theme_stylebox_override("disabled", gaya_kotak(Color(TEPI, 0.6), 12, 12))
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(n, hr)
	b.add_theme_color_override("font_disabled_color", REDUP)
	b.pressed.connect(cb)
	return b


func baris_bintang(n: int, r := 18) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(r * 7.5, r * 2.2)
	c.draw.connect(func() -> void:
		for i in 3:
			G.bintang(c, Vector2(r + i * r * 2.4, r * 1.1), r, i < n))
	return c


## Tabel: judul kolom (boleh kosong) + baris-baris teks. Kolom terakhir rata kanan.
func tabel(judul: Array, baris: Array) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", gaya_kotak(KARTU_W, 10, 12))
	var g := GridContainer.new()
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 6)
	p.add_child(g)
	var semua := baris.duplicate()
	if not judul.is_empty():
		semua.push_front(judul)
	g.columns = maxi(1, (semua[0] as Array).size()) if not semua.is_empty() else 1
	for b in semua.size():
		for k in g.columns:
			var l := teks_l(str(semua[b][k]), 20, KUNYIT if b == 0 and not judul.is_empty() else (REDUP if k == 0 else TEKS))
			if k > 0:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			g.add_child(l)
	return p


func _kunci_panel(kunci: bool) -> void:
	panel.modulate.a = 0.88 if kunci else 1.0
	panel.propagate_call("set_kunci", [kunci])
	for b in panel.find_children("*", "Button", true, false):
		if kunci:
			b.set_meta("mati", b.disabled)
			b.disabled = true
		elif b.has_meta("mati"):
			b.disabled = b.get_meta("mati")


## Penggeser bernilai + tombol −/+. Pakai: var g := geser(p, "Massa", 1, 10, 0.5, 2, "kg", func(v): ...); g.nilai; g.isi(3.0)
func geser(induk: Control, nama: String, dari: float, ke: float, langkah: float, awal: float, satuan := "", cb := Callable(), desimal := -1) -> Geser:
	var g := Geser.new()
	g.siap(self, nama, dari, ke, langkah, awal, satuan, cb, desimal)
	induk.add_child(g)
	return g


class Geser extends VBoxContainer:
	var nilai := 0.0
	var dari := 0.0
	var ke := 1.0
	var langkah := 0.1
	var satuan := ""
	var des := 0
	var cb: Callable
	var app
	var kunci := false
	var _l: Label
	var _rel: Control

	func siap(a, nama: String, d: float, k: float, lg: float, awal: float, sat: String, f: Callable, desimal: int) -> void:
		app = a
		dari = d
		ke = k
		langkah = lg
		satuan = sat
		cb = f
		des = desimal if desimal >= 0 else (0 if lg >= 0.999 and is_equal_approx(lg, roundf(lg)) else (1 if is_equal_approx(lg * 10, roundf(lg * 10)) else 2))
		add_theme_constant_override("separation", 0)
		var h := HBoxContainer.new()
		add_child(h)
		h.add_child(app.teks_l(nama, 20, REDUP))
		_l = app.teks_l("", 23)
		_l.autowrap_mode = TextServer.AUTOWRAP_OFF
		_l.size_flags_horizontal = Control.SIZE_SHRINK_END
		h.add_child(_l)
		var b := HBoxContainer.new()
		b.add_theme_constant_override("separation", 6)
		add_child(b)
		var mn: Button = app.tombol("−", _tambah.bind(-1), "garis")
		var pl: Button = app.tombol("+", _tambah.bind(1), "garis")
		mn.custom_minimum_size = Vector2(56, 56)
		pl.custom_minimum_size = Vector2(56, 56)
		_rel = Control.new()
		_rel.custom_minimum_size = Vector2(120, 56)
		_rel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rel.draw.connect(_gbr)
		_rel.gui_input.connect(_masuk)
		b.add_child(mn)
		b.add_child(_rel)
		b.add_child(pl)
		nilai = _bulat(awal)
		_tampil()

	func set_kunci(k: bool) -> void:
		kunci = k

	func _bulat(v: float) -> float:
		return clampf(dari + roundf((v - dari) / langkah) * langkah, dari, ke)

	func isi(v: float) -> void:
		var b := _bulat(v)
		if is_equal_approx(b, nilai) or (absf(b) < 1e-9 and absf(nilai) < 1e-9):
			return
		nilai = b
		_tampil()
		if cb.is_valid():
			cb.call(nilai)

	func _tambah(a: int) -> void:
		app.sfx("klik")
		isi(nilai + a * langkah)

	func _tampil() -> void:
		_l.text = G.angka(nilai, des) + (" " + satuan if satuan != "" else "")
		_rel.queue_redraw()

	func _masuk(e: InputEvent) -> void:
		if kunci:
			return
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT)):
			isi(dari + (ke - dari) * clampf((e.position.x - 14) / (_rel.size.x - 28), 0, 1))
			_rel.accept_event()

	func _gbr() -> void:
		var y := _rel.size.y * 0.5
		var x := 14 + (_rel.size.x - 28) * (nilai - dari) / maxf(ke - dari, 0.0001)
		G.kotak(_rel, Rect2(10, y - 5, _rel.size.x - 20, 10), 5, TEPI)
		G.kotak(_rel, Rect2(10, y - 5, x - 10, 10), 5, KUNYIT)
		G.bulat(_rel, Vector2(x, y), 14, KUNYIT)
		G.bulat(_rel, Vector2(x, y), 6, LATAR)


## Pilihan satu dari beberapa (tombol berderet; `kolom` tombol per baris). p.idx; p.isi(2)
func pilihan(induk: Control, nama: String, opsi: Array, awal := 0, cb := Callable(), kolom := 2) -> Pilihan:
	var p := Pilihan.new()
	p.siap(self, nama, opsi, awal, cb, kolom)
	induk.add_child(p)
	return p


class Pilihan extends VBoxContainer:
	var idx := 0
	var cb: Callable
	var app
	var _b: Array = []

	func siap(a, nama: String, opsi: Array, awal: int, f: Callable, kolom: int) -> void:
		app = a
		cb = f
		idx = awal
		if nama != "":
			add_child(app.teks_l(nama, 20, REDUP))
		var g := GridContainer.new()
		g.columns = kolom
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 8)
		add_child(g)
		for i in opsi.size():
			var b: Button = app.tombol(str(opsi[i]), _tekan.bind(i), "garis")
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if kolom >= 5:
				b.custom_minimum_size.x = 46
				b.clip_text = true
			g.add_child(b)
			_b.append(b)
		_warna()

	func _tekan(i: int) -> void:
		app.sfx("klik")
		isi(i)

	func isi(i: int) -> void:
		if i == idx:
			return
		idx = i
		_warna()
		if cb.is_valid():
			cb.call(i)

	func _warna() -> void:
		for i in _b.size():
			var a := i == idx
			for m in ["normal", "hover", "pressed", "disabled"]:
				_b[i].add_theme_stylebox_override(m, app.gaya_kotak(Color("2c5262") if a else KARTU_W, 12, 10, KUNYIT if a else TEPI))
			for m in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
				_b[i].add_theme_color_override(m, KUNYIT if a else TEKS)


## Grafik garis langsung untuk panel. grafik.data = {...lihat G.grafik...}; panggil segar() setelah menambah titik.
class Grafik extends Control:
	var data := {}

	func _init(tinggi := 220.0) -> void:
		custom_minimum_size = Vector2(200, tinggi)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func segar() -> void:
		queue_redraw()

	func _draw() -> void:
		G.grafik(self, Rect2(Vector2.ZERO, size), data)


## Kartu benda yang bisa diseret di pentas. gambar: Callable(c: CanvasItem, r: Rect2) menggambar isinya.
func kartu(pusat: Vector2, ukuran_k: Vector2, judul: String, gambar: Callable, data = null) -> Kartu:
	var k := Kartu.new()
	k.app = self
	k.judul = judul
	k.gambar = gambar
	k.data = data
	k.size = ukuran_k
	k.rumah = pusat
	k.position = pusat - ukuran_k * 0.5
	pentas.add_child(k)
	pentas.move_child(_atas, -1)
	return k


## Pindahkan kartu lewat jalur yang sama dengan jari pemain (untuk uji).
func jatuhkan(k: Kartu, pos: Vector2) -> bool:
	k.position = pos - k.size * 0.5
	return k.lepas(pos)


class Kartu extends Control:
	var app
	var judul := ""
	var gambar: Callable
	var data
	var rumah := Vector2.ZERO
	var terkunci := false
	var pilih := false
	var _seret := false
	var _tw: Tween

	func _gui_input(e: InputEvent) -> void:
		if terkunci or app.fase != "atur":
			return
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_seret = true
				z_index = 10
				if _tw:
					_tw.kill()
				app.sfx("geser")
			elif _seret:
				_seret = false
				z_index = 0
				lepas(position + size * 0.5)
			accept_event()
			queue_redraw()
		elif e is InputEventMouseMotion and _seret:
			position += e.relative
			position = position.clamp(-size * 0.5, Vector2(app.L, T) - size * 0.5)
			accept_event()

	func lepas(p: Vector2) -> bool:
		if app._kartu_dilepas(self, p):
			app.sfx("jatuh")
			return true
		pulang()
		return false

	func ke(p: Vector2, lama := 0.22) -> void:
		if _tw:
			_tw.kill()
		if is_inside_tree() and not app.uji_cepat:
			_tw = create_tween()
			_tw.tween_property(self, "position", p - size * 0.5, lama).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			position = p - size * 0.5

	func pulang() -> void:
		ke(rumah)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		G.kotak(self, r, 12, Color("fbf6ea"), KUNYIT if _seret or pilih else Color("c9b98f"), 3 if _seret or pilih else 2, 12 if _seret else 5)
		var hj := 28.0 if judul != "" else 0.0
		if gambar.is_valid():
			gambar.call(self, Rect2(6, 6, size.x - 12, size.y - 12 - hj))
		if judul != "":
			_judul()

	## Judul mengecil sampai 16 px; masih terlalu lebar = dilipat dua baris.
	func _judul() -> void:
		var muat := size.x - 14.0
		var uk := 20
		while uk > 16 and G.lebar_teks(judul, uk) > muat:
			uk -= 1
		var y := size.y - 18.0 if gambar.is_valid() else size.y * 0.5
		if G.lebar_teks(judul, uk) <= muat or not " " in judul:
			while uk > 12 and G.lebar_teks(judul, uk) > muat:
				uk -= 1
			G.teks(self, Vector2(size.x * 0.5, y), judul, uk, LATAR, 1)
			return
		var kata := judul.split(" ")
		var b1 := ""
		var b2 := ""
		for i in kata.size():
			if b2 == "" and (i == 0 or G.lebar_teks(b1 + " " + kata[i], uk) <= muat):
				b1 = (b1 + " " + kata[i]).strip_edges()
			else:
				b2 = (b2 + " " + kata[i]).strip_edges()
		if gambar.is_valid():
			y -= 5.0
		for k in 2:
			G.teks(self, Vector2(size.x * 0.5, y + (k - 0.5) * (uk + 1)), [b1, b2][k], uk, LATAR, 1)


# --- uji otomatis ----------------------------------------------------------------------------------------------------

## Menyelesaikan proyek dengan benar melalui fungsi yang sama dengan tombol pemain; memancarkan `selesai`.
func uji_selesaikan() -> void:
	uji_sampai_akibat(true)
	if not lulus:
		return
	tekan_lanjut()
	tekan_cek()
	var n := 0
	while fase == "cek" and n < 10:
		jawab_cek(int(_soal[_soal_i].benar))
		tekan_terus()
		n += 1
	tekan_selesai()


## Menjalankan dengan pengaturan salah; berhenti di layar akibat (lulus = false).
func uji_salah() -> void:
	uji_sampai_akibat(false)


func uji_sampai_akibat(benar: bool) -> void:
	uji_cepat = true
	tekan_mulai()
	if fase == "akibat":
		tekan_ulang()
	if benar:
		_isi_benar()
	else:
		_isi_salah()
	tekan_jalankan()
	uji_cepat = false
