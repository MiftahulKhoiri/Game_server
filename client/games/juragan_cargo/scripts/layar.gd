extends Control
## Semua layar di luar permainan; satu urusan per layar: menu, garasi, toko, modifikasi, servis, hadiah, pilih peta,
## lihat peta, pilih pesanan, pengaturan, radio, jeda. Kendaraan 3D di belakang diatur pamer.gd.

signal minta(apa: String, isi)       # "main" [peta, misi], "lanjut", "keluar_misi", "keluar_game", "terapkan", "radio" [id lagu]

const UI := preload("res://games/juragan_cargo/scripts/ui.gd")
const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const Ikon := preload("res://games/juragan_cargo/scripts/ikon.gd")
const PetaMini := preload("res://games/juragan_cargo/scripts/peta_mini.gd")
const Hud := preload("res://games/juragan_cargo/scripts/hud.gd")
const A := "res://games/juragan_cargo/assets/"

var sp
var pamer: Node3D
var kini := ""
var peta_pilih := "desa"
var lihat := ""                      # kendaraan yang sedang dilihat
var kelas := "pickup"
var dari_jeda := false
var asal_radio := "atur"              # layar yang membuka Radio
var tab_atur := "tampilan"
var _gulung := {}                    # letak geseran daftar pada layar yang sedang terbuka
var _layar_lalu := ""
var _isi: Control
var _tanya: Control


func siapkan(simpanan, p: Node3D) -> void:
	sp = simpanan
	pamer = p
	theme = UI.tema()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	lihat = sp.dipakai


func buka(nama: String) -> void:
	if nama != _layar_lalu:
		_gulung.clear()
		_layar_lalu = nama
	tutup()
	kini = nama
	visible = true
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_isi)
	UI.penuh(_isi)
	call("_" + nama)
	_siapkan_gulir()


## Semua daftar bisa digeser dari mana saja, juga saat jari mulai di atas tombol. Tombol baru ditekan bila jari tidak menggeser.
## Letak geseran diingat saat layar yang sama dibangun ulang (misalnya setelah memilih warna).
func _siapkan_gulir() -> void:
	for sc: ScrollContainer in find_children("*", "ScrollContainer", true, false):
		sc.scroll_deadzone = 20
		for c: Control in sc.find_children("*", "Control", true, false):
			if c.mouse_filter == Control.MOUSE_FILTER_STOP:
				c.mouse_filter = Control.MOUSE_FILTER_PASS
		var bar: ScrollBar = sc.get_h_scroll_bar() if sc.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED else sc.get_v_scroll_bar()
		var kunci := "%s/%s/%s" % [kini, tab_modif if kini == "modifikasi" else tab_atur, lihat]
		var ingat: float = _gulung.get(kunci, 0.0)
		if ingat > 0.0:
			bar.changed.connect(func() -> void:
				if _gulung.get(kunci, 0.0) == ingat and bar.value < ingat and bar.max_value - bar.page > 0.0:
					bar.value = ingat)
		bar.value_changed.connect(func(n: float) -> void: _gulung[kunci] = n)


func tutup() -> void:
	_tanya = null
	UI.bersihkan(self)
	kini = ""
	visible = false


## Tombol kembali Android: true bila ditangani.
func kembali() -> bool:
	if _tanya != null:
		_tanya.queue_free()
		_tanya = null
		return true
	var asal := {"toko": "menu", "garasi": "menu", "modifikasi": "garasi", "servis": "garasi", "hadiah": "menu", "peta": "menu", "tombol": "atur", "lihat_peta": "peta", "pesanan": "peta"}
	if kini == "atur":
		buka("jeda" if dari_jeda else "menu")
	elif kini == "radio":
		buka(asal_radio)
	elif kini == "jeda":
		minta.emit("lanjut", null)
	elif asal.has(kini):
		coba = {}
		buka(asal[kini])
	else:
		return false
	return true


# --- Potongan bersama ------------------------------------------------------------------------------------

func _latar(w := Color(0.05, 0.07, 0.10, 0.90)) -> void:
	var c := ColorRect.new()
	c.color = w
	_isi.add_child(c)
	UI.penuh(c)


## Kepala layar: tombol kembali, judul, uang. Mengembalikan wadah isi di bawahnya.
func _kepala(judul: String, uang := true) -> MarginContainer:
	var a := UI.aman(self)
	var v := VBoxContainer.new()
	_isi.add_child(v)
	UI.penuh(v)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.offset_left = a[0]
	v.offset_top = a[1]
	v.offset_right = -a[2]
	v.offset_bottom = -a[3]
	v.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var b := UI.tombol("Kembali", func() -> void: kembali(), UI.ABU, 76, 28)
	b.custom_minimum_size.x = 170
	h.add_child(b)
	var l := UI.label(judul, 40)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_stylebox_override("normal", UI.kotak(Color(0.03, 0.045, 0.065, 0.8), 16, 12))      # terbaca di atas papan garasi
	h.add_child(l)
	var sela := Control.new()
	sela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sela.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sela)
	if uang:
		var u := UI.label(Data.rupiah(sp.uang), 36, Color("ffd45a"))
		u.add_theme_stylebox_override("normal", UI.kotak(Color(0.03, 0.045, 0.065, 0.8), 16, 12))
		h.add_child(u)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(m)
	return m


func _konfirmasi(judul: String, teks: String, ya: String, cb: Callable, batal := true) -> void:
	_tanya = Control.new()
	add_child(_tanya)
	UI.penuh(_tanya)
	var g := ColorRect.new()
	g.color = Color(0, 0, 0, 0.6)
	_tanya.add_child(g)
	UI.penuh(g)
	var c := CenterContainer.new()
	_tanya.add_child(c)
	UI.penuh(c)
	var p := PanelContainer.new()
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	p.add_child(v)
	v.add_child(UI.label(judul, 38, Color("ffc04a"), true))
	var t := UI.label(teks, 30, Color.WHITE, true)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = 640
	v.add_child(t)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 24)
	v.add_child(h)
	var tidak := UI.tombol("Batal", func() -> void: kembali())
	tidak.custom_minimum_size.x = 240
	h.add_child(tidak)
	tidak.visible = batal
	if ya != "":
		var y := UI.tombol(ya, func() -> void:
			if _tanya == null:
				return
			_tanya.queue_free()
			_tanya = null
			cb.call(), UI.HIJAU)
		y.custom_minimum_size.x = 300
		h.add_child(y)


# --- Menu ---------------------------------------------------------------------------------------------------

func _menu() -> void:
	dari_jeda = false
	_pamerkan(sp.dipakai, 0.0)
	var a := UI.aman(self)
	var v := VBoxContainer.new()
	_isi.add_child(v)
	v.position = Vector2(a[0] + 34, a[1] + 14)
	v.add_theme_constant_override("separation", 12)
	for q in [["JURAGAN", Color("ffb52e")], ["CARGO", Color.WHITE]]:
		var j := UI.label(q[0], 70, q[1])
		j.add_theme_constant_override("outline_size", 14)
		j.add_theme_constant_override("line_spacing", -10)
		j.add_theme_color_override("font_outline_color", Color(0.10, 0.05, 0.02, 0.9))
		v.add_child(j)
	var u := UI.label("%s     %d antaran" % [Data.rupiah(sp.uang), sp.antaran], 27, Color("ffd45a"))
	u.add_theme_stylebox_override("normal", UI.kotak(Color(0.03, 0.045, 0.065, 0.78), 14, 10))
	v.add_child(u)
	v.add_child(_berikon(UI.tombol("Main", func() -> void: buka("peta"), UI.ORANYE, 104, 44), "main", 104))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	var ada: bool = sp.hadiah_ada(Data.hari_ini())
	for b in [["Garasi", "garasi", UI.ABU, "garasi"], ["Toko", "toko", UI.ABU, "toko"], ["Modifikasi", "modifikasi", UI.ABU, "warna"], ["Hadiah" + (" (1)" if ada else ""), "hadiah", UI.HIJAU if ada else UI.ABU, "hadiah"], ["Pengaturan", "atur", UI.ABU, "atur"]]:
		var t := UI.tombol(b[0], func() -> void:
			lihat = sp.dipakai
			buka(b[1]), b[2], 82, 27)
		t.custom_minimum_size.x = 262
		g.add_child(_berikon(t, b[3], 70))
	g.add_child(_berikon(UI.tombol("Keluar", func() -> void: minta.emit("keluar_game", null), UI.ABU, 82, 27), "keluar", 70))


## Tombol bertulisan dengan gambar di kirinya, untuk anak yang belum lancar membaca.
func _berikon(b: Button, ikon: String, lebar: int) -> Button:
	b.icon = load(A + "ikon/var/%s.png" % ikon)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", lebar)
	b.add_theme_constant_override("h_separation", 10)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.set_meta("ikon", ikon)
	return b


func _pamerkan(id: String, geser: float) -> void:
	pamer.tampil(id, sp.warna_di(id), geser, sp.gaya_di(id))


# --- Toko & garasi --------------------------------------------------------------------------------------------

func _toko() -> void:
	var m := _kepala("Toko kendaraan")
	_daftar_kendaraan(m, Data.json("kendaraan").kendaraan, "toko")


func _garasi() -> void:
	var m := _kepala("Garasi")
	_daftar_kendaraan(m, Data.json("kendaraan").kendaraan.filter(func(q: Dictionary) -> bool: return q.id in sp.milik), "garasi")


func _daftar_kendaraan(m: Control, daftar: Array, layar: String) -> void:
	var luar := VBoxContainer.new()
	luar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(luar)
	var semua := daftar
	if layar == "toko":
		var tab := HBoxContainer.new()
		tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab.add_theme_constant_override("separation", 14)
		luar.add_child(tab)
		if Data.kendaraan(lihat).kelas != kelas and lihat == sp.dipakai:
			kelas = Data.kendaraan(lihat).kelas
		for q: Dictionary in Data.json("kendaraan").kelas:
			tab.add_child(UI.tombol(q.nama, func() -> void:
				kelas = q.id
				lihat = ""
				buka(layar), UI.ORANYE if q.id == kelas else UI.ABU, 66, 26))
		semua = daftar.filter(func(q: Dictionary) -> bool: return q.kelas == kelas)
	if not semua.any(func(q: Dictionary) -> bool: return q.id == lihat):
		lihat = semua[0].id
	var d := Data.terpasang(Data.kendaraan(lihat), sp.tingkat_di(lihat), 100.0)
	_pamerkan(d.id, 1.0)
	var i := -1
	for q in semua.size():
		if semua[q].id == lihat:
			i = q
	var a := UI.aman(self)
	if semua.size() > 1:
		var kk := UI.tombol("<", _geser.bind(semua, i - 1, layar), UI.ABU, 130, 54)
		var kn := UI.tombol(">", _geser.bind(semua, i + 1, layar), UI.ABU, 130, 54)
		for b in [kk, kn]:
			b.custom_minimum_size.x = 92
			_isi.add_child(b)
		kk.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE)
		kk.position.x += a[0]
		kn.anchor_left = 0.64
		kn.anchor_right = 0.64
		kn.anchor_top = 0.5
		kn.anchor_bottom = 0.5
		kn.offset_left = -92
		kn.offset_top = -65
		kn.offset_bottom = 65
	var v := _panel_kanan()
	v.add_child(UI.label(d.nama, 40, Color("ffc04a")))
	var sl := UI.label(d.slogan, 22, UI.PUDAR)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sl)
	for q in [["Tenaga", "tenaga", ""], ["Muatan", "muatan", "%d kg" % d.muatan_maks], ["Kecepatan", "kecepatan", "%d km/j" % d.maks_kmj], ["Irit bensin", "bensin", "%d L" % d.tangki], ["Lincah", "lincah", ""]]:
		_batang(v, q[0], d.nilai[q[1]], q[2])
	_sela(v)
	if d.id in sp.milik:
		if layar == "garasi":
			_batang(v, "Kondisi", sp.kondisi_di(d.id) / 100.0, "%d%%" % int(sp.kondisi_di(d.id)), Color("6cc04a") if sp.kondisi_di(d.id) > 60.0 else Color("e8703a"))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 10)
			v.add_child(h)
			for b in [["Modifikasi", "modifikasi", "warna"], ["Servis", "servis", "servis"]]:
				h.add_child(_kartu(b[2], b[0], "", func() -> void: buka(b[1]), UI.ABU, 104.0, "", 24))
		else:
			v.add_child(UI.label("Milikmu" if d.id != "badak" else "Milikmu (gratis)", 24, Color("8fe09a")))
		var pk := UI.tombol("Sedang dipakai" if sp.dipakai == d.id else "Pakai", func() -> void:
			sp.dipakai = d.id
			sp.simpan()
			buka(layar), UI.HIJAU, 84, 32)
		pk.disabled = sp.dipakai == d.id
		v.add_child(pk)
	else:
		_tombol_beli(v, int(d.harga), "Beli " + d.nama, func() -> String: return sp.beli(d.id), layar)


func _panel_kanan() -> VBoxContainer:
	var a := UI.aman(self)
	var p := PanelContainer.new()
	_isi.add_child(p)
	p.anchor_left = 0.66
	p.anchor_right = 1.0
	p.offset_top = a[1] + 92
	p.offset_right = -a[2]
	p.anchor_bottom = 1.0
	p.offset_bottom = -a[3]
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	p.add_child(v)
	return v


func _sela(v: Control) -> void:
	var s := Control.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(s)


func _batang(v: Control, nama: String, nilai: float, ket: String, w := Color("ffa526")) -> void:
	var h := HBoxContainer.new()
	v.add_child(h)
	var l := UI.label(nama, 23)
	l.custom_minimum_size.x = 138
	h.add_child(l)
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.max_value = 1.0
	pb.step = 0.001
	pb.value = nilai
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.custom_minimum_size.y = 18
	pb.add_theme_stylebox_override("background", UI.kotak(Color(1, 1, 1, 0.14), 8, 0))
	pb.add_theme_stylebox_override("fill", UI.kotak(w, 8, 0))
	h.add_child(pb)
	var n := UI.label(ket, 20, UI.PUDAR)
	n.custom_minimum_size.x = 92
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(n)


## Harga, kekurangan uang, dan tombol beli dengan konfirmasi. beli() mengembalikan "" bila berhasil.
func _tombol_beli(v: Control, harga: int, judul: String, beli: Callable, kembali_ke: String, kata := "Beli") -> void:
	var kurang: int = harga - int(sp.uang)
	v.add_child(UI.label("Harga " + Data.rupiah(harga), 30, Color("ffd45a")))
	v.add_child(UI.label("Uang kurang " + Data.rupiah(kurang) if kurang > 0 else "Uangmu cukup", 23, Color("ff9a80") if kurang > 0 else Color("8fe09a")))
	var b := UI.tombol("Uang belum cukup" if kurang > 0 else kata, func() -> void:
		_konfirmasi(judul + "?", "Harganya %s. Uangmu %s, sisanya nanti %s." % [Data.rupiah(harga), Data.rupiah(sp.uang), Data.rupiah(sp.uang - harga)], "Ya, " + kata.to_lower(), func() -> void:
			if beli.call() == "":
				_bunyi("berhasil")
			buka(kembali_ke)), UI.HIJAU, 84, 32)
	b.disabled = kurang > 0
	v.add_child(b)


func _bunyi(n: String) -> void:
	var s = get_tree().get_first_node_in_group("jc_suara")
	if s != null:
		s.sekali(n)


func _geser(semua: Array, i: int, layar: String) -> void:
	lihat = semua[posmod(i, semua.size())].id
	buka(layar)


# --- Modifikasi, servis, hadiah ----------------------------------------------------------------------------------

var tab_modif := "warna"
var coba: Dictionary = {}            # barang modifikasi yang sedang dicoba (belum dibeli)


const TAB := [["warna", "Warna", "warna"], ["corak", "Corak", "corak"], ["aksesori", "Hiasan", "hiasan"], ["ban", "Ban", "ban_tanah"], ["pelek", "Pelek", "pelek_bintang"],
	["bumper", "Bumper", "bumper_krom"], ["lampu", "Lampu", "lampu"], ["klakson", "Klakson", "klakson"], ["terpal", "Terpal", "terpal_segitiga"], ["tingkat", "Mesin", "mesin"]]
const SUDUT := {"ban": 1.35, "pelek": 1.35, "bumper": 0.25, "klakson": 0.35, "lampu": 0.95, "terpal": 2.35, "aksesori": 2.5}      # arah pandang tiap tab


## Gambar kecil (assets/ikon/var/<nama>.png).
static func gambar(nama: String, tinggi := 74.0) -> TextureRect:
	var t := TextureRect.new()
	var f := A + "ikon/var/%s.png" % nama
	if ResourceLoader.exists(f):
		t.texture = load(f)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tinggi * 1.36, tinggi)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Tombol kartu: gambar besar, nama, lalu keterangan (harga, Milikmu, Terpasang). tanda: ikon kecil di sudut.
func _kartu(ikon: String, nama: String, ket: String, cb: Callable, w := UI.ABU, tinggi := 150.0, tanda := "", uk := 18) -> Button:
	var b := UI.tombol("", cb, w, int(tinggi), 20)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x = 90
	b.set_meta("ikon", ikon)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	var g := gambar(ikon, 40.0)
	g.custom_minimum_size.x = 10
	g.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(g)
	for t in [[nama, uk, Color.WHITE], [ket, 18, Color("ffd45a") if ket.begins_with("Rp") else Color("c9f2cf")]]:
		if t[0] == "":
			continue
		var l := UI.label(t[0], t[1], t[2], true)
		l.clip_text = true
		v.add_child(l)
	if tanda != "":
		var q := gambar(tanda, 30.0)
		b.add_child(q)
		q.anchor_left = 1.0
		q.anchor_right = 1.0
		q.offset_left = -50.0
		q.offset_right = -6.0
		q.offset_top = 6.0
		q.offset_bottom = 40.0
	return b


func _modifikasi() -> void:
	if not lihat in sp.milik:
		lihat = sp.dipakai
	var d := Data.kendaraan(lihat)
	var m := _kepala("Modifikasi " + d.nama)
	var tab := GridContainer.new()
	tab.columns = 5
	tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tab.add_theme_constant_override("h_separation", 8)
	tab.add_theme_constant_override("v_separation", 8)
	m.add_child(tab)
	if tab_modif == "terpal" and d.kelas != "truk":
		tab_modif = "warna"
	for q in TAB:
		if q[0] == "terpal" and d.kelas != "truk":
			continue
		var b := _kartu(q[2], q[1], "", func() -> void:
			tab_modif = q[0]
			coba = {}
			buka("modifikasi"), UI.ORANYE if tab_modif == q[0] else UI.ABU, 92.0)
		b.custom_minimum_size.x = 124
		tab.add_child(b)
	var gy: Dictionary = sp.gaya_di(lihat)
	for k in coba:
		if k != "barang":
			gy[k] = coba[k]
	pamer.tampil(d.id, sp.warna_di(d.id), 1.0, gy)
	if _tab_lalu != lihat + tab_modif:
		_tab_lalu = lihat + tab_modif
		if SUDUT.has(tab_modif):
			pamer.hadap(SUDUT[tab_modif])
	pamer.redup = tab_modif == "lampu"
	pamer.turun = 1.0
	var v := _panel_kanan()
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 1 if tab_modif in ["tingkat", "terpal", "corak", "lampu"] else 2
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	sc.add_child(g)
	call("_modif_" + tab_modif, g, v, d, gy)


var _tab_lalu := ""


func _grid(induk: Control, kolom: int, sela := 8) -> GridContainer:
	var w := GridContainer.new()
	w.columns = kolom
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w.add_theme_constant_override("h_separation", sela)
	w.add_theme_constant_override("v_separation", sela)
	induk.add_child(w)
	return w


func _tombol_warna(g: Control, w: Dictionary, dipilih: bool, cb: Callable) -> void:
	var c := Color(w.hex)
	var b := UI.tombol(w.nama, cb, c, 78, 21)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x = 90
	b.icon = load(A + "ikon/var/tetes.png")
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 40)
	b.add_theme_constant_override("h_separation", 0)
	b.set_meta("ikon", "tetes")
	for n in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
		b.add_theme_color_override(n, Color(0, 0, 0, 0.55) if c.get_luminance() > 0.5 else Color(1, 1, 1, 0.8))
	for n in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(n, Color.BLACK if c.get_luminance() > 0.5 else Color.WHITE)
	if dipilih:
		b.add_theme_stylebox_override("normal", UI.kotak(c, 20, 14, 7, Color("ffb020")))
	g.add_child(b)


func _modif_warna(g: Control, _v: Control, d: Dictionary, _gy: Dictionary) -> void:
	for w: Dictionary in Data.json("kendaraan").warna:
		_tombol_warna(g, w, sp.warna_di(d.id) == w.id, func() -> void:
			sp.warna[d.id] = w.id
			sp.simpan()
			buka("modifikasi"))


## Daftar barang: yang dimiliki langsung dipasang, yang lain dicoba dulu (terlihat di pratinjau) lalu dibeli.
func _barang(g: Control, v: Control, d: Dictionary, q: Dictionary, terpasang: bool, isi: Dictionary) -> void:
	var punya: bool = q.harga == 0 or sp.punya(d.id, q.id)
	var dicoba: bool = coba.get("barang", {}).get("id", "") == q.id
	var ket := "Terpasang" if terpasang and punya else ("Milikmu" if punya else Data.rupiah(q.harga))
	g.add_child(_kartu(q.id, q.nama, ket, func() -> void:
		if q.id.begins_with("klakson_"):
			_bunyi("klakson" if q.jenis == "" else ("klakson_truk" if q.jenis == "truk" else q.jenis))
		if punya:
			coba = {}
			sp.pasang(d.id, isi if not terpasang or q.get("tetap", false) else q.lepas)
		else:
			coba = isi.duplicate()
			coba["barang"] = q
		buka("modifikasi"), UI.HIJAU if terpasang and punya else (UI.ORANYE if dicoba else UI.ABU), 148.0, "centang" if terpasang and punya else ("" if punya else "kunci")))
	if dicoba:
		_tombol_beli(v, int(q.harga), "Beli " + str(q.get("penuh", q.nama)), func() -> String:
			var e: String = sp.beli_barang(d.id, q.id, int(q.harga))
			if e == "":
				sp.pasang(d.id, isi)
			coba = {}
			return e, "modifikasi")


## Pilihan satu dari beberapa model (ban, pelek, bumper, klakson).
func _model(g: Control, v: Control, d: Dictionary, bagian: String) -> void:
	var kini: String = sp.gaya_di(d.id).get(bagian, "")
	for q: Dictionary in Data.json("modif")[bagian]:
		var e := q.duplicate()
		e["tetap"] = true
		if q.nama.to_lower().begins_with(bagian + " "):      # nama bagian sudah tertulis di tab
			e["penuh"] = q.nama
			e["nama"] = q.nama.substr(bagian.length() + 1, 1).to_upper() + q.nama.substr(bagian.length() + 2)
		_barang(g, v, d, e, kini == q.jenis, {bagian: q.jenis})


func _modif_ban(g: Control, v: Control, d: Dictionary, _gy: Dictionary) -> void:
	_model(g, v, d, "ban")


func _modif_pelek(g: Control, v: Control, d: Dictionary, _gy: Dictionary) -> void:
	_model(g, v, d, "pelek")


func _modif_bumper(g: Control, v: Control, d: Dictionary, _gy: Dictionary) -> void:
	_model(g, v, d, "bumper")


func _modif_klakson(g: Control, v: Control, d: Dictionary, _gy: Dictionary) -> void:
	_model(g, v, d, "klakson")
	for b: Button in g.get_children():
		b.custom_minimum_size.y = 178.0


func _modif_lampu(g: Control, v: Control, d: Dictionary, gy: Dictionary) -> void:
	var kini: Dictionary = sp.gaya_di(d.id)
	var w := _grid(g, 2, 10)
	for q: Dictionary in Data.json("modif").lampu:
		var e := q.duplicate()
		e["lepas"] = {q.id: false}
		_barang(w, v, d, e, bool(kini.get(q.id, false)), {q.id: true})
	if not gy.get("lampu_samping", false) and not gy.get("lampu_bawah", false):
		return
	g.add_child(UI.label("Warna lampu hias", 23, UI.PUDAR))
	w = _grid(g, 3)
	for c: Array in Data.json("modif").lampu_warna:
		_tombol_warna(w, {"nama": c[1], "hex": c[2]}, str(kini.get("lampu_warna", "kuning")) == c[0], func() -> void:
			sp.pasang(d.id, {"lampu_warna": c[0]})
			buka("modifikasi"))
		(w.get_child(-1) as Button).custom_minimum_size.y = 62
		(w.get_child(-1) as Button).add_theme_font_size_override("font_size", 18)
	g.add_child(UI.label("Gaya nyala", 23, UI.PUDAR))
	w = _grid(g, 3)
	for i in Data.json("modif").lampu_gaya.size():
		w.add_child(_kartu("gaya_%d" % i, Data.json("modif").lampu_gaya[i], "", func() -> void:
			sp.pasang(d.id, {"lampu_gaya": i})
			buka("modifikasi"), UI.ORANYE if int(kini.get("lampu_gaya", 0)) == i else UI.ABU, 100.0, "", 18))


func _modif_corak(g: Control, v: Control, d: Dictionary, gy: Dictionary) -> void:
	var w := _grid(g, 2, 10)
	for q: Dictionary in Data.json("modif").corak:
		var e := q.duplicate()
		e["tetap"] = true
		_barang(w, v, d, e, int(sp.gaya_di(d.id).get("corak", 0)) == int(q.nomor), {"corak": int(q.nomor)})
	if int(gy.get("corak", 0)) > 0:
		g.add_child(UI.label("Warna corak", 23, UI.PUDAR))
		w = _grid(g, 4)
		for c: Dictionary in Data.json("kendaraan").warna:
			_tombol_warna(w, {"nama": "", "hex": c.hex}, sp.gaya_di(d.id).get("warna2", "e6e6e2") == c.hex, func() -> void:
				sp.pasang(d.id, {"warna2": c.hex})
				buka("modifikasi"))
			(w.get_child(-1) as Button).custom_minimum_size = Vector2(60, 58)


func _modif_aksesori(g: Control, v: Control, d: Dictionary, _gy: Dictionary) -> void:
	var kini: Dictionary = sp.gaya_di(d.id)
	for q: Dictionary in Data.json("modif").aksesori:
		var e := q.duplicate()
		var isi: Dictionary = {"stiker": q.teks} if q.has("teks") else {q.id: true}
		e["lepas"] = {"stiker": ""} if q.has("teks") else {q.id: false}
		e["penuh"] = q.nama
		e["nama"] = q.nama.trim_prefix("Stiker ")
		_barang(g, v, d, e, kini.get("stiker", "") == q.teks if q.has("teks") else bool(kini.get(q.id, false)), isi)


## Terpal bak terbuka (jenis, warna, motif) dan goyang oleng; khusus truk.
func _modif_terpal(g: Control, v: Control, d: Dictionary, gy: Dictionary) -> void:
	if d.bak.get("tertutup", false):
		var l := UI.label("%s sudah tertutup boks, jadi tidak memerlukan terpal." % d.nama, 23, UI.PUDAR)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		g.add_child(l)
	else:
		var m := Data.json("modif")
		_model(_grid(g, 2), v, d, "terpal")
		for b: Button in g.get_child(-1).get_children():
			b.custom_minimum_size.y = 128
		if gy.get("terpal", "") != "":
			g.add_child(UI.label("Warna dan motif terpal", 23, UI.PUDAR))
			var w := _grid(g, 4)
			for c: Dictionary in m.terpal_warna:
				_tombol_warna(w, {"nama": "", "hex": c.hex}, sp.gaya_di(d.id).get("terpal_warna", "1c5796") == c.hex, func() -> void:
					sp.pasang(d.id, {"terpal_warna": c.hex})
					buka("modifikasi"))
				(w.get_child(-1) as Button).custom_minimum_size = Vector2(70, 60)
			for i in m.terpal_motif.size():
				w.add_child(_kartu("motif_%d" % i, m.terpal_motif[i], "", func() -> void:
					sp.pasang(d.id, {"terpal_motif": i})
					buka("modifikasi"), UI.ORANYE if int(sp.gaya_di(d.id).get("terpal_motif", 0)) == i else UI.ABU, 88.0, "", 17))
	g.add_child(UI.label("Goyang oleng", 23, UI.PUDAR))
	var h := _grid(g, 3)
	for i in OLENG.size():
		var q: Array = OLENG[i]
		h.add_child(_kartu("goyang_%d" % i, q[0], "", func() -> void:
			_pilih_oleng(q[1])
			buka("modifikasi")
			_info_oleng(), UI.ORANYE if is_equal_approx(float(sp.atur.oleng), q[1]) else UI.ABU, 104.0, "", 19))


const OLENG := [["Mati", 0.0], ["Sedang", 0.5], ["Kuat", 1.0]]
var _oleng_baru := false


func _pilih_oleng(n: float) -> void:
	sp.atur.oleng = n
	_oleng_baru = n > 0.0 and not sp.atur.oleng_info
	sp.simpan()
	minta.emit("terapkan", null)


## Pesan ramah sekali saja saat goyang oleng pertama kali dipilih.
func _info_oleng() -> void:
	if not _oleng_baru:
		return
	_oleng_baru = false
	sp.atur.oleng_info = true
	sp.simpan()
	_konfirmasi("Goyang oleng", "Goyang ini hanya untuk di game. Di jalan sungguhan, sopir hebat menyetir dengan tenang, memakai sabuk, dan mendahulukan penyeberang.", "Mengerti", func() -> void: pass, false)


func _modif_tingkat(g: Control, _v: Control, d: Dictionary, _gy: Dictionary) -> void:
	for q: Dictionary in Data.json("modif").tingkat:
		var n: int = sp.tingkat_di(d.id).get(q.id, 0)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		g.add_child(h)
		var ik := gambar({"ban": "cengkeram"}.get(q.id, q.id), 92.0)
		ik.set_meta("ikon", {"ban": "cengkeram"}.get(q.id, q.id))
		h.add_child(ik)
		var k := VBoxContainer.new()
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(k)
		k.add_child(UI.label(q.nama, 28, Color("ffc04a")))
		var bt := HBoxContainer.new()      # tiga kotak tingkat
		bt.add_theme_constant_override("separation", 6)
		k.add_child(bt)
		for i in 3:
			var c := ColorRect.new()
			c.color = Color("6cc04a") if i < n else Color(1, 1, 1, 0.16)
			c.custom_minimum_size = Vector2(44, 16)
			bt.add_child(c)
		var l := UI.label(q.ket, 20, UI.PUDAR)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		k.add_child(l)
		if n >= 3:
			g.add_child(UI.label("Sudah paling tinggi", 23, Color("8fe09a")))
		else:
			_tombol_beli(g, Data.harga_tingkat(d, n), "%s tingkat %d" % [q.nama, n + 1], func() -> String: return sp.naik_tingkat(d.id, q.id), "modifikasi")


func _servis() -> void:
	if not lihat in sp.milik:
		lihat = sp.dipakai
	var d := Data.kendaraan(lihat)
	_kepala("Servis " + d.nama)
	_pamerkan(d.id, 1.0)
	var v := _panel_kanan()
	var ko: float = sp.kondisi_di(d.id)
	_batang(v, "Kondisi", ko / 100.0, "%d%%" % int(ko), Color("6cc04a") if ko > 60.0 else Color("e8703a"))
	var l := UI.label("Kondisi turun karena jauh berjalan dan benturan. Di bawah 60% tenaga mesin berkurang, tetapi kendaraan tetap bisa jalan.", 24, UI.PUDAR)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	var gs := _grid(v, 4)      # yang diperiksa montir
	for q in [["mesin", "Mesin"], ["rem", "Rem"], ["per", "Per"], ["roda", "Ban"]]:
		var kk := VBoxContainer.new()
		kk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gs.add_child(kk)
		var ik := gambar(q[0], 66.0)
		ik.custom_minimum_size.x = 60
		kk.add_child(ik)
		kk.add_child(UI.label(q[1], 20, UI.PUDAR, true))
	_sela(v)
	var biaya: int = sp.biaya_servis(d.id)
	if biaya <= 0:
		v.add_child(UI.label("Kendaraan masih prima", 28, Color("8fe09a")))
	else:
		_tombol_beli(v, biaya, "Servis " + d.nama, func() -> String: return sp.servis(d.id), "servis", "Bayar")


func _hadiah() -> void:
	_pamerkan(sp.dipakai, 1.0)
	_kepala("Hadiah harian")
	var v := _panel_kanan()
	var hr := Data.hari_ini()
	var ada: bool = sp.hadiah_ada(hr)
	var ke: int = sp.hadiah_ke(hr)
	var isi: Array = Data.json("modif").hadiah
	v.add_child(UI.label("Bonus kecil sekali sehari. Tidak apa-apa bila terlewat.", 22, UI.PUDAR))
	(v.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for i in isi.size():
		var l := UI.label("Hari %d\n%s" % [i + 1, Data.rupiah(isi[i])], 22, Color.WHITE, true)
		var kini := i == ke
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_theme_stylebox_override("normal", UI.kotak(Color("2f6a3a") if i < ke else (Color("8a5a14") if kini else Color("26303c")), 14, 8, 3 if kini else 0, Color("ffb020")))
		g.add_child(l)
	_sela(v)
	if ada:
		v.add_child(UI.tombol("Ambil " + Data.rupiah(isi[ke]), func() -> void:
			if sp.ambil_hadiah(Data.hari_ini()) > 0:
				_bunyi("uang")
			buka("hadiah"), UI.HIJAU, 88, 32))
	else:
		v.add_child(UI.label("Sudah diambil. Kembali lagi besok, ya.", 26, Color("8fe09a"), true))


# --- Peta -------------------------------------------------------------------------------------------------------

func _peta() -> void:
	pamer.sembunyi()
	_latar(Color("141a21"))
	var m := _kepala("Pilih peta")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	m.add_child(h)
	var luas: bool = get_viewport_rect().size.aspect() > 1.95
	for q: Dictionary in Data.json("peta").peta:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.custom_minimum_size.x = 10
		p.add_theme_stylebox_override("panel", UI.kotak(Color("222a34"), 24, 14, 3, Color("ffb020") if q.tersedia else Color(1, 1, 1, 0.12)))
		h.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		p.add_child(v)
		var g := TextureRect.new()
		g.texture = load(A + "peta/%s.jpg" % q.gambar)
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		g.clip_contents = true
		g.custom_minimum_size.y = 158 if luas else 95
		v.add_child(g)
		if q.konsep:
			var t := UI.label("Gambar konsep, bukan dari game", 20)
			t.add_theme_stylebox_override("normal", UI.kotak(Color(0, 0, 0, 0.72), 8, 6))
			t.position = Vector2(8, 8)
			g.add_child(t)
		var jd := UI.label(q.nama, (32 if luas else 28) if q.nama.length() < 20 else (25 if luas else 21), Color("ffc04a") if q.tersedia else UI.PUDAR)
		jd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # nama panjang tidak melebarkan kartunya sendiri
		jd.custom_minimum_size.y = 46
		jd.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(jd)
		for t in [q.ket, "Jalan: " + q.jalan, "Kesulitan: " + q.sulit_teks]:
			var l := UI.label(t, 20, Color.WHITE if q.tersedia else UI.PUDAR)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(l)
		var sela := Control.new()
		sela.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(sela)
		if q.tersedia:
			v.add_child(UI.tombol("Lihat peta", func() -> void:
				peta_pilih = q.id
				buka("lihat_peta"), UI.ABU, 72, 28))
			v.add_child(UI.tombol("Main di sini", func() -> void:
				peta_pilih = q.id
				buka("pesanan"), UI.HIJAU, 74, 31))
		else:
			var b := UI.tombol("Segera hadir", func() -> void: pass, UI.ABU, 84, 30)
			b.disabled = true
			v.add_child(b)


func info_peta(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://games/juragan_cargo/peta/%s/jalur.json" % id))


func _lihat_peta() -> void:
	var p := PetaMini.new()
	p.penuh = true
	p.tampil_pemain = false
	_isi.add_child(p)
	UI.penuh(p)
	p.pasang(info_peta(peta_pilih))
	p.size = get_viewport_rect().size
	p.paskan()
	_isi.add_child(UI.kolom_peta(p, func() -> void: kembali(), "Main di sini", func() -> void: buka("pesanan")))


# --- Pesanan ----------------------------------------------------------------------------------------------------

func _pesanan() -> void:
	pamer.sembunyi()
	_latar(Color("141a21"))
	var m := _kepala("Pilih pesanan")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	var jb := UI.tombol("Jalan bebas tanpa pesanan", func() -> void: minta.emit("main", [peta_pilih, ""]), UI.ABU, 74, 28)
	v.add_child(jb)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var d := HBoxContainer.new()
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.add_theme_constant_override("separation", 16)
	sc.add_child(d)
	var inf := info_peta(peta_pilih)
	var kd := Data.terpasang(Data.kendaraan(sp.dipakai), sp.tingkat_di(sp.dipakai), 100.0)
	var urut: Array = Data.misi_peta(peta_pilih)
	urut.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x := Data.alasan_tidak_bisa(a, kd) != ""
		var y := Data.alasan_tidak_bisa(b, kd) != ""
		return a.bayar < b.bayar if x == y else not x)
	for q: Dictionary in urut:
		_kartu_misi(d, q, inf, Data.alasan_tidak_bisa(q, kd))


## Kartu pesanan: gambar muatan, nama, rute, bayaran, tombol Ambil.
func _kartu_misi(d: Control, q: Dictionary, inf: Dictionary, salah: String) -> void:
	var mu := Data.muatan(q.muatan)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = 372
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_theme_stylebox_override("panel", UI.kotak(Color("222a34"), 22, 12, 2, Color(1, 1, 1, 0.12)))
	d.add_child(p)
	var k := VBoxContainer.new()
	k.mouse_filter = Control.MOUSE_FILTER_PASS
	k.add_theme_constant_override("separation", 5)
	p.add_child(k)
	var g := TextureRect.new()
	var f := A + "kartu/%s.jpg" % q.muatan
	if ResourceLoader.exists(f):
		g.texture = load(f)
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	g.size_flags_vertical = Control.SIZE_EXPAND_FILL
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	g.modulate = Color.WHITE if salah == "" else Color(0.5, 0.5, 0.55)
	k.add_child(g)
	k.add_child(UI.label("%d %s %s" % [q.jumlah, mu.satuan, mu.isi], 28, Color.WHITE if salah == "" else UI.PUDAR))
	for e in [["Dari", q.dari], ["Ke", q.ke]]:
		var l := UI.label("%s: %s" % [e[0], inf.tempat[e[1]].nama], 21, Color("ffcf80") if salah == "" else UI.PUDAR)
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		k.add_child(l)
	var ket := "%d kg. Bonus: barang utuh, tidak ada yang jatuh, tepat waktu (batas %s)" % [int(Data.berat(q)), Data.menit(q.waktu)]
	var kl := UI.label(ket if salah == "" else salah, 18, UI.PUDAR if salah == "" else Color("ff9a80"))
	kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_child(kl)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	k.add_child(h)
	var r := UI.label(Data.rupiah(q.bayar), 30, Color("ffd45a"))
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	var b := UI.tombol("Ambil", func() -> void: minta.emit("main", [peta_pilih, q.id]), UI.HIJAU, 76, 30)
	b.custom_minimum_size.x = 150
	b.disabled = salah != ""
	h.add_child(b)


# --- Pengaturan -------------------------------------------------------------------------------------------------

const KELOMPOK := [["tampilan", "Tampilan", "set_tampilan"], ["kemudi", "Kemudi", "set_setir"], ["jalan", "Perjalanan", "set_jalan"], ["suara", "Suara", "set_suara_3"]]
const NYALA := [["Nyala", true, "centang"], ["Mati", false, "set_tidak"]]


## Pengaturan: empat kelompok di kiri, isinya di kanan. Setiap baris dan pilihan bergambar supaya mudah dipahami anak.
func _atur() -> void:
	if not dari_jeda:
		pamer.sembunyi()
	_latar(Color("141a21"))
	var m := _kepala("Pengaturan", false)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	m.add_child(h)
	var kiri := VBoxContainer.new()
	kiri.add_theme_constant_override("separation", 10)
	h.add_child(kiri)
	for q in KELOMPOK:
		var b := _kartu(q[2], q[1], "", func() -> void:
			tab_atur = q[0]
			buka("atur"), UI.ORANYE if tab_atur == q[0] else UI.ABU, 116.0, "", 24)
		b.custom_minimum_size.x = 196
		b.size_flags_horizontal = Control.SIZE_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		kiri.add_child(b)
	var v := _daftar_gulir(h)
	match tab_atur:
		"tampilan":
			_pilihan(v, "Mutu gambar", "grafis", "set_gambar", [["Otomatis", -1, "set_otomatis"], ["Hemat", 0, "set_bintang_1"], ["Seimbang", 1, "set_bintang_2"], ["Tinggi", 2, "set_bintang_3"]])
			_pilihan(v, "Terang malam", "terang_malam", "set_malam_2", [["Gelap", 0.65, "set_malam_1"], ["Sedang", 1.0, "set_malam_2"], ["Terang", 1.5, "set_malam_3"]])
			_pilihan(v, "Goyang oleng truk", "oleng", "goyang_2", [OLENG[0] + ["goyang_0"], OLENG[1] + ["goyang_1"], OLENG[2] + ["goyang_2"]])
			_pilihan(v, "Angka FPS", "fps", "set_fps", [["Tampil", true, "centang"], ["Sembunyi", false, "set_tidak"]])
		"kemudi":
			_pilihan(v, "Cara menyetir", "kontrol", "set_setir", [["Setir putar", "setir", "set_setir"], ["Panah", "tombol", "set_panah"], ["Miringkan HP", "miring", "set_miring"]])
			_pilihan(v, "Kepekaan setir", "peka", "set_peka_2", [["Halus", 0.65, "set_peka_1"], ["Sedang", 1.0, "set_peka_2"], ["Cepat", 1.45, "set_peka_3"]])
			_pilihan(v, "Cara mundur", "tuas", "set_mundur", [["Tahan rem", false, "rem"], ["Tuas D/R", true, "set_tuas"]])
			_pilihan(v, "Pindah gigi", "transmisi", "set_gigi", [["Otomatis", "otomatis", "set_otomatis"], ["Manual", "manual", "set_gigi"]])
			v.add_child(_berikon(UI.tombol("Atur letak dan ukuran tombol", func() -> void: buka("tombol"), UI.ABU, 84, 26), "set_letak", 76))
		"jalan":
			_pilihan(v, "Cuaca", "cuaca", "set_berubah", [["Berubah", "acak", "set_berubah"], ["Cerah", "cerah", "set_cerah"], ["Hujan", "hujan", "set_hujan"]])
			_pilihan(v, "Kendaraan lain", "lalu_lintas", "set_ramai", [["Ada", true, "set_ramai"], ["Sepi", false, "set_sepi"]])
			_pilihan(v, "Penunjuk arah", "penunjuk", "set_jalan", NYALA)
		"suara":
			_pilihan(v, "Semua suara", "suara", "set_suara_3", [["Mati", 0.0, "set_suara_0"], ["Pelan", 0.4, "set_suara_1"], ["Sedang", 0.8, "set_suara_2"], ["Keras", 1.0, "set_suara_3"]])
			_pilihan(v, "Suara mesin", "mesin", "mesin", [["Pelan", 0.4, "set_suara_1"], ["Sedang", 0.8, "set_suara_2"], ["Keras", 1.0, "set_suara_3"]])
			_pilihan(v, "Radio mobil", "radio", "set_radio", NYALA)
			v.add_child(_berikon(UI.tombol("Pilih lagu dan volume musik", _buka_radio, UI.ABU, 84, 26), "set_musik", 76))


## Wadah daftar yang bisa digeser naik-turun.
func _daftar_gulir(induk: Control) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	induk.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)
	return v


func _buka_radio() -> void:
	asal_radio = kini
	buka("radio")


func _radio() -> void:
	if not dari_jeda:
		pamer.sembunyi()
	_latar(Color("141a21"))
	var m := _kepala("Radio Mobil", false)
	var v := _daftar_gulir(m)
	_pilihan(v, "Radio", "radio", "set_radio", NYALA)
	_pilihan(v, "Volume musik", "musik", "set_musik", [["Pelan", 0.4, "set_suara_1"], ["Sedang", 0.7, "set_suara_2"], ["Keras", 1.0, "set_suara_3"]])
	_pilihan(v, "Urutan lagu", "radio_mode", "set_urut", [["Berurutan", "urut", "set_urut"], ["Acak", "acak", "set_acak"], ["Ulang satu", "ulang", "set_ulang"]])
	v.add_child(UI.label("Lagu pembuka", 28, Color("ffc04a")))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for q in [{"id": "", "judul": "Sesuai peta dan cuaca"}] + Data.json("radio").lagu:
		var t := UI.tombol(q.judul, func() -> void:
			minta.emit("radio", q.id)
			buka("radio"), UI.ORANYE if sp.atur.radio_lagu == q.id else Color("303946"), 72, 24)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(t)


## Satu baris pengaturan: gambar, nama, lalu pilihannya [nama, nilai, gambar].
func _pilihan(v: Control, nama: String, kunci: String, ikon: String, isi: Array) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.kotak(Color("1d2530"), 20, 9))
	v.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	h.add_child(gambar(ikon, 58.0))
	var l := UI.label(nama, 26)
	l.custom_minimum_size.x = 178
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var semua := []
	for q in isi:
		var on: bool = is_equal_approx(sp.atur[kunci], q[1]) if q[1] is float else sp.atur[kunci] == q[1]
		var b := _kartu(q[2], q[0], "", func() -> void:
			sp.atur[kunci] = q[1]
			sp.simpan()
			minta.emit("terapkan", null)
			for c: Array in semua:
				_warnai(c[0], c[1] == q[0])
			if kunci == "oleng":
				_pilih_oleng(q[1])
				_info_oleng(), UI.ABU, 98.0, "", 22)
		_warnai(b, on)
		semua.append([b, q[0]])
		h.add_child(b)


func _warnai(b: Button, dipilih: bool) -> void:
	var w: Color = UI.ORANYE if dipilih else Color("303946")
	for n in ["normal", "hover"]:
		b.add_theme_stylebox_override(n, UI.kotak(w, 18, 10, 2, Color(1, 1, 1, 0.25)))
	b.set_meta("dipilih", dipilih)


## Atur tombol: geser tombol dengan jari, ubah ukurannya, lalu simpan (berlaku di HP ini saja).
func _tombol() -> void:
	_latar(Color("1b2836"))
	var h := Hud.new()
	_isi.add_child(h)
	h.siapkan(info_peta("desa"))
	h.ubah = true
	h.uang = sp.uang
	h.atur_kontrol(sp.atur.kontrol, sp.atur.transmisi == "manual", true, sp.atur.tuas)
	h._t.muat.visible = true
	var p := PanelContainer.new()
	_isi.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.label("Geser tombol dengan jari", 28, Color("ffc04a"), true))
	for baris in [[["Perkecil", func() -> void: h.ubah_ukuran(0.9), UI.ABU], ["Perbesar", func() -> void: h.ubah_ukuran(1.11), UI.ABU]],
			[["Semula", func() -> void: h.letak_awal(), UI.ABU], ["Batal", func() -> void: kembali(), UI.ABU], ["Simpan", func() -> void:
				h.simpan_letak()
				minta.emit("terapkan", null)
				kembali(), UI.HIJAU]]]:
		var b := HBoxContainer.new()
		b.add_theme_constant_override("separation", 12)
		v.add_child(b)
		for q in baris:
			var t := UI.tombol(q[0], q[1], q[2], 70, 26)
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_child(t)
	p.reset_size()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	p.position.y -= 70


# --- Jeda --------------------------------------------------------------------------------------------------------

func _jeda() -> void:
	dari_jeda = true
	_latar(Color(0.03, 0.05, 0.07, 0.72))
	var c := CenterContainer.new()
	_isi.add_child(c)
	UI.penuh(c)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	c.add_child(v)
	v.add_child(UI.label("Jeda", 48, Color("ffc04a"), true))
	for b in [["Lanjut", func() -> void: minta.emit("lanjut", null), UI.HIJAU], ["Kembalikan ke jalan", func() -> void: minta.emit("ke_jalan", null), UI.ABU], ["Radio", _buka_radio, UI.ABU], ["Pengaturan", func() -> void: buka("atur"), UI.ABU],
			["Selesai bermain", func() -> void:
				_konfirmasi("Kembali ke menu?", "Uang dan kendaraan tersimpan. Pesanan yang sedang berjalan dibatalkan.", "Ya, ke menu", func() -> void: minta.emit("keluar_misi", null)), UI.ABU]]:
		var t := UI.tombol(b[0], b[1], b[2], 88, 34)
		t.custom_minimum_size.x = 460
		v.add_child(t)
