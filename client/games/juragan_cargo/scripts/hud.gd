extends Control
## HUD bermain: tombol sentuh multi-jari, spidometer, bensin, uang, peta mini, petunjuk arah, pesan singkat.
## Tidak memakai Button untuk kemudi supaya beberapa jari bisa menekan bersamaan.

signal ketuk(nama: String)
signal usap(geser: Vector2)

const Ikon := preload("res://games/juragan_cargo/scripts/ikon.gd")
const PetaMini := preload("res://games/juragan_cargo/scripts/peta_mini.gd")
const UI := preload("res://games/juragan_cargo/scripts/ui.gd")
const Cap := preload("res://games/juragan_cargo/scripts/cap_hud.gd")
const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const KEMUDI := ["kiri", "kanan", "gas", "rem"]
const BERKAS := "user://user_data/progress/juragan_cargo/tombol.json"   # letak tombol per HP (tidak disinkronkan)

var tekan: Dictionary = {}            # nama -> true selama ditekan
var kontrol := "tombol"               # tombol | setir | miring
var manual := false
var aktif := true
var setir_sudut := 0.0                # -1..1 untuk kontrol setir
var peta: Control
var penunjuk := true
var kmj := 0.0
var maks_kmj := 140.0
var gigi := "D"
var bensin := 1.0
var uang := 0
var tujuan_teks := ""
var tujuan_jarak := 0.0
var belok_teks := ""
var belok_sudut := 0.0                # radian, 0 = lurus
var info2 := ""
var warna_info2 := Color.WHITE
var sein := 0
var sein_nyala := false
var _t: Dictionary = {}               # nama -> Ikon
var _jari: Dictionary = {}            # indeks -> nama tombol / "kamera" / "setir"
var _pesan: Label
var _t_pesan := 0.0
var _setir_c := Vector2.ZERO
var _setir_r := 138.0
var _setir_awal := 0.0
var _setir_put := 0.0
var _aman := [18.0, 14.0, 18.0, 14.0]
var _aksi: Button
var letak: Dictionary = {}            # nama -> [jangkar, x, y, w, h] (bawaan dari data/tata_letak.json)
var ubahan: Dictionary = {}           # nama -> [dx, dy, skala] hasil "Atur tombol"
var ubah := false                     # mode atur tombol
var pilih := ""
var mundur := false
var tuas := false                      # tampilkan pemilih D/R
var bersih := false                    # tombol disembunyikan (tetap bisa ditekan)
var jam := 8.0
var tampil_fps := false
var _lagu := ""                        # judul lagu radio, tampil sebentar
var _t_lagu := 0.0
var _sv: SubViewport                   # lembar gambar tombol: dirender ulang hanya bila ada tombol berubah
var _cap: Control
var _lukis: Control                    # panel + tombol + setir (satu tekstur)
var _tulis: Control                    # angka, tulisan, garis
var _px := 1.0


func siapkan(info_peta: Dictionary) -> void:
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sv = SubViewport.new()
	_sv.transparent_bg = true
	_sv.disable_3d = true
	_sv.size_2d_override_stretch = true
	_sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_sv)
	_cap = Cap.new()
	_cap.theme = theme
	_sv.add_child(_cap)
	_cap.draw.connect(_segarkan)
	_lukis = Control.new()
	_tulis = Control.new()
	for q in [_lukis, _tulis]:
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(q)
		UI.penuh(q)
	var pm := CanvasItemMaterial.new()
	pm.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	_lukis.material = pm
	_lukis.draw.connect(_gambar_tombol)
	_tulis.draw.connect(_gambar_teks)
	for n in ["kiri", "kanan", "gas", "rem", "rem_tangan", "maju_mundur", "jeda", "radio", "kamera", "lampu", "klakson", "sein_kiri", "hazard", "sein_kanan", "sembunyi", "kembali", "muat", "naik", "turun"]:
		var ik := Ikon.new()
		ik.atur({"sein_kiri": "kiri", "sein_kanan": "kanan"}.get(n, n), Vector2(80, 80))
		_sv.add_child(ik)
		ik.draw.connect(_segarkan)
		_t[n] = ik
	_t.gas.kotak = true
	_t.maju_mundur.kotak = true
	letak = Data.json("tata_letak").bawaan
	muat_letak()
	_t.rem.kotak = true
	_t.gas.teks = "GAS"
	_t.rem.teks = "REM"
	_t.gas.dasar = Color(0.05, 0.28, 0.12, 0.55)
	_t.rem.dasar = Color(0.36, 0.06, 0.05, 0.55)
	for n in ["sein_kiri", "sein_kanan", "hazard"]:      # pudar saat mati, supaya jelas kapan menyala
		_t[n].warna = Color(1, 1, 1, 0.62)
	_t.muat.visible = false
	peta = PetaMini.new()
	peta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(peta)
	peta.pasang(info_peta)
	peta.lembar = _sv.get_texture()
	peta.letak_cap = Cap.letak_jenis()
	_pesan = UI.label("", 30, Color.WHITE, true)
	_pesan.add_theme_stylebox_override("normal", UI.kotak(Color(0.05, 0.07, 0.1, 0.82), 18, 14))
	_pesan.visible = false
	add_child(_pesan)
	_aksi = UI.tombol("", func() -> void: ketuk.emit("aksi"), UI.HIJAU, 88, 32)
	_aksi.visible = false
	add_child(_aksi)
	resized.connect(_tata)
	_tata()


func _tata() -> void:
	if _t.is_empty():
		return
	var v := size
	_aman = UI.aman(self)
	var ki: float = _aman[0]
	var ka: float = v.x - _aman[2]
	var at: float = _aman[1]
	var bw: float = v.y - _aman[3]
	_px = clampf(float(DisplayServer.window_get_size().y) / maxf(v.y, 1.0), 0.75, 2.0) if DisplayServer.get_name() != "headless" else 1.0
	var uk := Vector2(v.x, v.y + 330)
	_sv.size = Vector2i(uk * _px)
	_sv.size_2d_override = Vector2i(uk)
	_cap.position = Vector2(0, v.y)
	_cap.size = Vector2(v.x, 330)
	peta.geser_cap = Vector2(0, v.y)
	peta.px = _px
	_segarkan()
	for n in letak:
		var r := kotak_tombol(n)
		if n == "setir":
			_setir_c = r.get_center()
			_setir_r = r.size.x * 0.5
		else:
			_t[n].position = r.position
			_t[n].size = r.size
			_t[n].queue_redraw()
	_t.naik.visible = manual
	_t.turun.visible = manual
	_t.maju_mundur.visible = tuas and not manual
	_t.kiri.visible = kontrol == "tombol"
	_t.kanan.visible = kontrol == "tombol"
	peta.visible = penunjuk
	peta.position = Vector2(ki, at)
	peta.size = Vector2(202, 202)
	_pesan.size = Vector2(minf(560, v.x - 640), 0)
	_pesan.position = Vector2(v.x * 0.5 - _pesan.size.x * 0.5, at + 134)
	_pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aksi.size = Vector2(380, 88)
	_aksi.position = Vector2(v.x * 0.5 - 190, bw - 344)
	queue_redraw()


## Kotak tombol di layar sekarang: jangkar + bawaan + ubahan pemain, dijepit supaya tidak keluar layar.
func kotak_tombol(n: String) -> Rect2:
	var d: Array = letak[n]
	if n == "klakson" and kontrol == "setir":      # di tengah setir
		var st := kotak_tombol("setir")
		return Rect2(st.get_center() - st.size * 0.17, st.size * 0.34)
	var u: Array = ubahan.get(n, [0.0, 0.0, 1.0])
	var uk := Vector2(d[3], d[4]) * float(u[2])
	var x: float = float(d[1]) + float(u[0])
	var y: float = float(d[2]) + float(u[1])
	var j: String = d[0]
	var c := Vector2.ZERO
	c.x = size.x * 0.5 + x if j == "tb" else (_aman[0] + x if j[0] == "k" else size.x - _aman[2] - x)
	c.y = _aman[1] + y if j[1] == "a" else size.y - _aman[3] - y
	c = c.clamp(uk * 0.5, size - uk * 0.5)
	return Rect2(c - uk * 0.5, uk)


func muat_letak() -> void:
	ubahan = {}
	var v = JSON.parse_string(FileAccess.get_file_as_string(BERKAS)) if FileAccess.file_exists(BERKAS) else null
	if typeof(v) == TYPE_DICTIONARY:
		for n in v:
			if letak.has(n) and typeof(v[n]) == TYPE_ARRAY and v[n].size() == 3:
				ubahan[n] = [float(v[n][0]), float(v[n][1]), clampf(float(v[n][2]), 0.6, 1.8)]


func simpan_letak() -> void:
	DirAccess.make_dir_recursive_absolute(BERKAS.get_base_dir())
	var f := FileAccess.open(BERKAS, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(ubahan))


func letak_awal() -> void:
	ubahan = {}
	_tata()


func ubah_ukuran(f: float) -> void:
	if pilih != "":
		var u: Array = ubahan.get(pilih, [0.0, 0.0, 1.0])
		ubahan[pilih] = [u[0], u[1], clampf(float(u[2]) * f, 0.6, 1.8)]
		_tata()


func _geser_tombol(r: Vector2) -> void:
	var u: Array = ubahan.get(pilih, [0.0, 0.0, 1.0])
	var j: String = letak[pilih][0]
	ubahan[pilih] = [float(u[0]) + (r.x if j[0] != "n" else -r.x), float(u[1]) + (r.y if j[1] == "a" else -r.y), u[2]]
	_tata()


func atur_kontrol(k: String, m: bool, tunjuk := true, pakai_tuas := false) -> void:
	tuas = pakai_tuas
	kontrol = k
	manual = m
	penunjuk = tunjuk
	muat_letak()
	_tata()


func pesan(t: String, detik := 3.0) -> void:
	_pesan.text = t
	_pesan.visible = true
	_t_pesan = detik


## Judul lagu radio di bawah tombol jeda, tampil sebentar.
func lagu(t: String, detik := 2.8) -> void:
	_lagu = t
	_t_lagu = detik


func radio_nyala(v: bool) -> void:
	_t.radio.warna = Color(1, 1, 1, 0.95 if v else 0.35)
	_t.radio.queue_redraw()


func _kotak_lagu() -> Rect2:
	var w := get_theme_default_font().get_string_size(_lagu, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 32
	var r := kotak_tombol("radio")
	var y := r.end.y + 12 if r.end.y + 60 < size.y else r.position.y - 54
	return Rect2(clampf(r.get_center().x - w * 0.5, _aman[0], size.x - _aman[2] - w), y, w, 42)


func aksi(t: String) -> void:
	_aksi.visible = t != ""
	if _aksi.text != t:
		_aksi.text = t


func tombol_muat(ada: bool) -> void:
	_t.muat.visible = ada and not _aksi.visible


func nyala(n: String, v: bool) -> void:
	_t[n].aktif = v


func setir() -> float:
	if kontrol == "setir":
		return setir_sudut
	return (1.0 if tekan.has("kanan") else 0.0) - (1.0 if tekan.has("kiri") else 0.0)


func _notification(w: int) -> void:      # aplikasi ditinggal: jangan ada tombol yang tetap tertekan
	if w in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_VISIBILITY_CHANGED] and not _t.is_empty():
		lepas_semua()


func lepas_semua() -> void:
	tekan.clear()
	_jari.clear()
	for n in _t:
		_t[n].ditekan = false


## Render ulang lembar tombol satu kali.
func _segarkan() -> void:
	_sv.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(dt: float) -> void:
	if _t_pesan > 0.0:
		_t_pesan -= dt
		if _t_pesan <= 0.0:
			_pesan.visible = false
	_t_lagu = maxf(0.0, _t_lagu - dt)
	if kontrol == "setir" and not "setir" in _jari.values():
		_setir_put = move_toward(_setir_put, 0.0, dt * 6.5)
		setir_sudut = clampf(_setir_put / 2.0, -1.0, 1.0)
	if _t.maju_mundur.aktif != mundur:
		_t.maju_mundur.aktif = mundur
	_t.hazard.aktif = sein_nyala and sein == 2
	_t.sein_kiri.aktif = sein_nyala and (sein == -1 or sein == 2)
	_t.sein_kanan.aktif = sein_nyala and (sein == 1 or sein == 2)
	_lukis.queue_redraw()
	_tulis.queue_redraw()
	if ubah:
		queue_redraw()


func sembunyikan(v: bool) -> void:
	bersih = v
	for n in _t:
		_t[n].modulate.a = 0.0 if v and n != "sembunyi" else 1.0
	_t.sembunyi.aktif = v
	_segarkan()


func _cari(p: Vector2) -> String:
	for n in _t:
		var ik: Control = _t[n]
		if ik.visible and Rect2(ik.position, ik.size).grow(8).has_point(p):
			return n
	if kontrol == "setir" and p.distance_to(_setir_c) < _setir_r + 24:
		return "setir"
	return ""


func _input(e: InputEvent) -> void:
	if not aktif or not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		_sentuh(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag:
		_geser(e.index, e.position, e.relative)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		_sentuh(99, e.position, e.pressed)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and _jari.has(99):
		_geser(99, e.position, e.relative)


func _sentuh(i: int, p: Vector2, turun: bool) -> void:
	if ubah:
		_jari.clear()
		if turun:
			var q := _cari(p)
			if q != "":
				pilih = q
				_jari[i] = q
		return
	if turun:
		if _aksi.visible and Rect2(_aksi.position, _aksi.size).has_point(p):
			return
		if peta.visible and p.distance_to(peta.position + peta.size * 0.5) < peta.size.x * 0.5:
			ketuk.emit("peta")
			return
		var n := _cari(p)
		_jari[i] = n if n != "" else "kamera"
		if n == "setir":
			_setir_awal = (p - _setir_c).angle()
		elif n != "":
			tekan[n] = true
			_t[n].ditekan = true
			if n == "sembunyi":
				sembunyikan(not bersih)
			ketuk.emit(n)
	elif _jari.has(i):
		var n: String = _jari[i]
		_jari.erase(i)
		if _t.has(n) and not n in _jari.values():
			tekan.erase(n)
			_t[n].ditekan = false


func _geser(i: int, p: Vector2, r: Vector2) -> void:
	if not _jari.has(i):
		return
	var n: String = _jari[i]
	if ubah:
		_geser_tombol(r)
		return
	if n == "kamera":
		usap.emit(r)
	elif n == "setir":
		var a := (p - _setir_c).angle()
		_setir_put = clampf(_setir_put + wrapf(a - _setir_awal, -PI, PI), -2.4, 2.4)
		_setir_awal = a
		setir_sudut = clampf(_setir_put / 2.0, -1.0, 1.0)
	elif n in KEMUDI:      # geser jari antar tombol tanpa mengangkat
		var m := _cari(p)
		if m != n and m in KEMUDI:
			_jari[i] = m
			if not n in _jari.values():
				tekan.erase(n)
				_t[n].ditekan = false
			tekan[m] = true
			_t[m].ditekan = true


func _teks(p: Vector2, t: String, s: int, w := Color.WHITE) -> void:
	var f := get_theme_default_font()
	p.x -= f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x * 0.5
	_tulis.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, w)


## Panah belok: lurus, kiri/kanan (batang menekuk), atau putar balik.
func _panah(c: Vector2, a: float, w: Color) -> void:
	if absf(a) > 2.5:
		_tulis.draw_arc(c + Vector2(0, -6), 15, PI, TAU, 16, w, 9, true)
		_tulis.draw_line(c + Vector2(15, -7), c + Vector2(15, 24), w, 9, true)
		_tulis.draw_colored_polygon(PackedVector2Array([c + Vector2(-29, 2), c + Vector2(-1, 2), c + Vector2(-15, 24)]), w)
		return
	var u := Vector2(0, -1).rotated(a)
	var o := c + Vector2(0, 4)
	_tulis.draw_line(c + Vector2(0, 28), o, w, 10, true)
	_tulis.draw_circle(o, 5, w, true, -1.0, true)
	_tulis.draw_line(o, o + u * 14, w, 10, true)
	var s := u.orthogonal()
	_tulis.draw_colored_polygon(PackedVector2Array([o + u * 34, o + u * 12 + s * 17, o + u * 12 - s * 17]), w)


func _draw() -> void:
	if ubah and pilih != "":
		draw_rect(kotak_tombol(pilih).grow(6), Color("ffb020"), false, 5.0)


func _panel(r: Rect2) -> void:
	var s := Rect2((Cap.PANEL.position + Vector2(0, size.y)) * _px, Cap.PANEL.size * _px)
	var m := Vector2.ONE * 20.0 * _px
	# sudut digambar seukuran aslinya: nine patch dalam satuan piksel tekstur, lalu diperkecil
	_lukis.draw_set_transform(r.position, 0.0, Vector2.ONE / _px)
	RenderingServer.canvas_item_add_nine_patch(_lukis.get_canvas_item(), Rect2(Vector2.ZERO, r.size * _px), s, _sv.get_texture().get_rid(), m, m)
	_lukis.draw_set_transform(Vector2.ZERO)


## Panel, tombol, dan setir: semuanya dari satu tekstur sehingga tergabung menjadi satu-dua draw call.
func _gambar_tombol() -> void:
	var v := size
	var bw: float = v.y - _aman[3]
	var tx := _sv.get_texture()
	var ft := get_theme_default_font()
	_panel(Rect2(v.x * 0.5 - 112, bw - 78, 224, 78))
	var uw := ft.get_string_size(Data.rupiah(uang), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 32
	_panel(Rect2(v.x - _aman[2] - uw, _aman[1], uw, 48))
	var jx: float = _aman[0] + (212 if penunjuk else 0)
	_panel(Rect2(jx, _aman[1], 96, 42))
	if tujuan_teks != "":
		_panel(_kotak_tujuan())
	if _t_lagu > 0.0:
		_panel(_kotak_lagu())
	if kontrol == "setir" and not bersih:
		var ls: float = (_cap.r_setir + 4.0) * 2.0
		_lukis.draw_set_transform(_setir_c, setir_sudut * 2.0, Vector2.ONE * _setir_r / _cap.r_setir)
		_lukis.draw_texture_rect_region(tx, Rect2(-ls * 0.5, -ls * 0.5, ls, ls), Rect2(Vector2(0, v.y) * _px, Vector2(ls, ls) * _px))
		_lukis.draw_set_transform(Vector2.ZERO)
	for n in _t:
		var ik: Control = _t[n]
		if ik.visible and ik.modulate.a > 0.0:
			var r := Rect2(ik.position, ik.size).grow(2)
			_lukis.draw_texture_rect_region(tx, r, Rect2(r.position * _px, r.size * _px))


func _isi_tujuan() -> Array:
	var jr := "%d m" % (int(tujuan_jarak / 10.0) * 10) if tujuan_jarak < 1000.0 else "%.1f km" % (tujuan_jarak / 1000.0)
	var ada: bool = penunjuk and belok_teks != ""
	return [ada, belok_teks if ada else tujuan_teks, "%s  -  %s" % [tujuan_teks, jr] if ada else jr]


func _kotak_tujuan() -> Rect2:
	var ft := get_theme_default_font()
	var q := _isi_tujuan()
	var lebar := 0.0
	for e in [[q[1], 30], [q[2], 22], [info2, 22]]:
		lebar = maxf(lebar, ft.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, e[1]).x)
	var uw := ft.get_string_size(Data.rupiah(uang), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 32
	var x0: float = _aman[0] + (212 if penunjuk else 0) + 106
	var x1: float = size.x - _aman[2] - maxf(uw, 172.0) - 10      # tidak menutupi jeda dan radio
	var lw := minf(lebar + (92.0 if q[0] else 20.0) + 22, x1 - x0)
	return Rect2(clampf(size.x * 0.5 - lw * 0.5, x0, x1 - lw), _aman[1], lw, 118)


func _gambar_teks() -> void:
	var v := size
	var bw: float = v.y - _aman[3]
	var ft := get_theme_default_font()
	var k := _tulis
	# spidometer ringkas di tengah bawah: angka, gigi, garis laju, bensin (tidak menutupi kendaraan)
	var c := Vector2(v.x * 0.5, bw)
	var wb := Color("ff5040") if bensin < 0.15 else (Color("f0b030") if bensin < 0.35 else Color("58c46a"))
	k.draw_rect(Rect2(c.x - 100, bw - 71, 200, 7), Color(1, 1, 1, 0.16))
	k.draw_rect(Rect2(c.x - 100, bw - 71, 200 * clampf(kmj / maks_kmj, 0, 1), 7), Color("ff5a2a") if kmj > 90 else Color("ffb020"))
	k.draw_rect(Rect2(c.x - 84, bw - 15, 184, 8), Color(1, 1, 1, 0.16))
	k.draw_rect(Rect2(c.x - 84, bw - 15, 184 * bensin, 8), wb)
	k.draw_rect(Rect2(c.x - 102, bw - 17, 9, 12), wb)
	_teks(Vector2(c.x - 48, bw - 26), str(int(round(kmj))), 50)
	_teks(Vector2(c.x + 20, bw - 28), "km/j", 20, UI.PUDAR)
	_teks(Vector2(c.x + 76, bw - 28), gigi, 34, Color("ffb020") if gigi != "R" else Color("ff7060"))
	# uang (kanan atas) dan jam (kanan peta kecil)
	var ut := Data.rupiah(uang)
	var uw := ft.get_string_size(ut, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 32
	k.draw_string(ft, Vector2(v.x - _aman[2] - uw + 16, _aman[1] + 35), ut, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("ffd45a"))
	var jx: float = _aman[0] + (212 if penunjuk else 0)
	k.draw_string(ft, Vector2(jx + 12, _aman[1] + 31), "%02d:%02d" % [int(jam), int(fmod(jam, 1.0) * 60.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
	if tampil_fps:
		k.draw_string(ft, Vector2(jx + 8, _aman[1] + 66), "%d FPS" % Engine.get_frames_per_second(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("9fe8a8"))
	if _t_lagu > 0.0:
		var rl := _kotak_lagu()
		k.draw_string(ft, rl.position + Vector2(16, 30), _lagu, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("ffe2a8"))
	# petunjuk arah + tujuan di tengah atas
	if tujuan_teks != "":
		var r := _kotak_tujuan()
		var q := _isi_tujuan()
		var kiri := 92.0 if q[0] else 20.0
		var lw := r.size.x - kiri - 8
		var x := r.position.x + kiri
		var y := r.position.y
		k.draw_string(ft, Vector2(x, y + 38), q[1], HORIZONTAL_ALIGNMENT_LEFT, lw, 30, Color.WHITE)
		k.draw_string(ft, Vector2(x, y + 70), q[2], HORIZONTAL_ALIGNMENT_LEFT, lw, 22, Color("ffcf80"))
		k.draw_string(ft, Vector2(x, y + 102), info2, HORIZONTAL_ALIGNMENT_LEFT, lw, 22, warna_info2)
		if q[0]:
			_panah(Vector2(r.position.x + 46, y + 56), belok_sudut, Color("ffa020"))
