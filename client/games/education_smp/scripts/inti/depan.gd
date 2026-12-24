extends Control
## Layar depan: judul, profil, pilih bab, memuat, setelan, tamat. Latar memakai foto dunia game sendiri.

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Ikon := preload("res://games/education_smp/scripts/inti/ikon.gd")
const Ekonomi := preload("res://games/education_smp/scripts/inti/ekonomi.gd")
const Simpan := preload("res://games/education_smp/scripts/inti/simpan.gd")
const Cerita := preload("res://games/education_smp/scripts/inti/cerita.gd")
const Kawung := preload("res://games/education_smp/scripts/inti/kawung.gd")
const GAMBAR := "res://games/education_smp/assets/inti/%s.jpg"
const TUBUH := "res://games/education_smp/assets/inti/potret/%s_penuh.png"
const KIAT := ["Penanda kuning di peta menunjukkan orang yang butuh kamu.", "Sepeda bisa dipanggil dari mana saja, asal jalannya cukup lebar.", "Duel kalah? Pembahasannya tetap jadi milikmu.",
	"Tiap bab menyimpan lima benda rahasia. Petunjuknya ada di Album.", "Proyek yang sudah lulus bisa dimainkan lagi di Laboratorium, dengan tingkat lebih sulit.",
	"Tidak ada pilihan yang salah di Keputusan Hidup, tapi semuanya ada akibatnya."]
const HERO := [["putra", "Siswa"], ["putri", "Siswi"], ["putri_kerudung", "Siswi berkerudung"]]

var app
var _kelas := 7
var _hero := "putra"
var _nama: LineEdit


func _init() -> void:
	theme = UI.tema()
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	UI.penuh(self)


func _latar(nama: String, gelap := 0.45) -> void:
	var dasar := ColorRect.new()
	dasar.color = UI.LATAR
	dasar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dasar)
	UI.penuh(dasar)
	if nama != "" and ResourceLoader.exists(GAMBAR % nama):
		var t := TextureRect.new()
		t.texture = load(GAMBAR % nama)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(t)
		UI.penuh(t)
		var g := ColorRect.new()
		g.color = Color(UI.GELAP, gelap)
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(g)
		UI.penuh(g)
	else:
		var k := Kawung.new()
		add_child(k)
		UI.penuh(k)


func _kolom(kiri: float, atas: float, kanan: float, bawah: float) -> VBoxContainer:
	var v := UI.vbox(14)
	add_child(v)
	UI.penuh(v)
	var a := UI.aman(self) if is_inside_tree() else [20.0, 14.0, 20.0, 14.0]
	v.offset_left = kiri + a[0]
	v.offset_top = atas
	v.offset_right = -kanan - a[2]
	v.offset_bottom = -bawah
	return v


func _kepala(v: VBoxContainer, judul: String, kembali: Callable) -> void:
	var h := UI.hbox(16)
	var b := UI.button("", kembali, UI.KARTU2, 22, 60)
	b.name = "Back"
	b.custom_minimum_size.x = 72
	var ik := Ikon.new("kembali", UI.INK, 26)
	b.add_child(ik)
	UI.penuh(ik)
	ik.offset_bottom = -4
	h.add_child(b)
	h.add_child(UI.label(judul, 34, UI.INK, false))
	v.add_child(h)


# --- Judul -----------------------------------------------------------------------------------------------------------------

func judul(utama) -> void:
	app = utama
	var p: Dictionary = app.p
	var peta := str(p.cerita.peta) if str(p.cerita.peta) != "" else "desa"
	_latar("latar_" + peta, 0.12)
	# bidang gelap di kiri, memudar ke kanan
	var t := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray([Color(UI.GELAP, 0.96), Color(UI.GELAP, 0.80), Color(UI.GELAP, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	t.texture = gt
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	t.offset_right = 760
	var k := Kawung.new()
	add_child(k)
	k.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	k.offset_right = 230
	var v := _kolom(64, 56, 0, 40)
	v.anchor_right = 0.0
	v.offset_right = 64 + 560
	v.add_child(UI.label("Petualangan", 44, UI.INK, false))
	var j := UI.label("Hidup SMP", 78, UI.KUNYIT, false)
	j.add_theme_constant_override("line_spacing", -12)
	v.add_child(j)
	var ada := Simpan.punya_profil(p)
	var ket := "Tiga tempat, satu buku catatan tua, dan masalah sungguhan yang menunggu kamu bereskan."
	if ada:
		ket = "%s, level %d. %s" % [str(p.profile.name), Ekonomi.level(int(p.rpg.xp)), Ekonomi.gelar(Ekonomi.level(int(p.rpg.xp)))]
	v.add_child(UI.label(ket, 24, UI.INK))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	if int(p.migrated_from) == 1 and not ada:
		v.add_child(UI.label("Nilai kuismu dari versi lama tersimpan aman, dan sudah jadi bekal awal.", 21, UI.DAUN))
	if ada:
		var m := UI.button("Lanjut di %s" % str(app.cerita.bab[peta].nama), app.ke_dunia.bind(peta), UI.KUNYIT, 28, 82)
		m.name = "Main"
		v.add_child(m)
		var h := UI.hbox(12)
		for x in [["Pilih bab", app.ke_pilih_bab, "PilihBab"], ["Setelan", app.ke_setelan, "Setelan"], ["Keluar", app.tanya_keluar, "Keluar"]]:
			var b := UI.button(str(x[0]), x[1], UI.KARTU2, 22, 64)
			b.name = str(x[2])
			UI.expand(b)
			h.add_child(b)
		v.add_child(h)
	else:
		var m := UI.button("Mulai petualangan", app.ke_profil, UI.KUNYIT, 28, 82)
		m.name = "Main"
		v.add_child(m)
		var h := UI.hbox(12)
		for x in [["Setelan", app.ke_setelan, "Setelan"], ["Keluar", app.tanya_keluar, "Keluar"]]:
			var b := UI.button(str(x[0]), x[1], UI.KARTU2, 22, 64)
			b.name = str(x[2])
			UI.expand(b)
			h.add_child(b)
		v.add_child(h)


# --- Profil -------------------------------------------------------------------------------------------------------------------

func profil(utama) -> void:
	app = utama
	var p: Dictionary = app.p
	_kelas = int(p.profile.grade)
	_hero = str(p.profile.hero)
	_latar("")
	var v := _kolom(44, 24, 44, 24)
	_kepala(v, "Siapa kamu?", app.ke_judul)
	var dua := UI.hbox(36)
	dua.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(dua)
	var kiri := UI.vbox(14)
	UI.expand(kiri)
	kiri.size_flags_stretch_ratio = 0.85
	dua.add_child(kiri)
	kiri.add_child(UI.label("Nama panggilan", 22, UI.SOFT, false))
	_nama = UI.line_edit(str(p.profile.name), "maksimal 16 huruf")
	_nama.name = "Nama"
	kiri.add_child(_nama)
	kiri.add_child(UI.label("Kelas", 22, UI.SOFT, false))
	var kh := UI.hbox(12)
	kiri.add_child(kh)
	kiri.add_child(UI.label("Kelas menentukan tingkat soal. Semua bab dengan kelas sampai kelasmu langsung terbuka.", 20, UI.SOFT))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kiri.add_child(sp)
	var mulai := UI.button("Mulai", _simpan_profil, UI.KUNYIT, 28, 78)
	mulai.name = "Mulai"
	kiri.add_child(mulai)
	var kanan := UI.hbox(14)
	UI.expand(kanan)
	kanan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dua.add_child(kanan)
	for g in [7, 8, 9]:
		var b := UI.button(str(g), func() -> void:
			_kelas = g
			_tandai(kh, kanan), UI.KARTU2, 30, 72)
		b.name = "Kelas%d" % g
		UI.expand(b)
		kh.add_child(b)
	for x in HERO:
		var b := UI.button("", func() -> void:
			_hero = str(x[0])
			_tandai(kh, kanan), UI.KARTU, 20, 300)
		b.name = "Hero_" + str(x[0])
		UI.expand(b)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.clip_contents = true
		kanan.add_child(b)
		if ResourceLoader.exists(TUBUH % str(x[0])):
			var t := TextureRect.new()
			t.texture = load(TUBUH % str(x[0]))
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(t)
			UI.penuh(t)
			t.offset_top = 12
			t.offset_bottom = -58
		var l := UI.label(str(x[1]), 20, UI.INK)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = -52
		l.offset_bottom = -10
	_tandai(kh, kanan)


func _tandai(kh: Control, kanan: Control) -> void:
	for b in kh.get_children():
		UI.gaya_tombol(b, UI.KUNYIT if b.name == "Kelas%d" % _kelas else UI.KARTU2)
	for b in kanan.get_children():
		var pilih: bool = b.name == "Hero_" + _hero
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, UI.box(UI.KARTU2 if pilih else UI.KARTU, 16, UI.KUNYIT if pilih else UI.KARTU, 3))


func _simpan_profil() -> void:
	if _nama.text.strip_edges() == "":
		app.toast("Isi namamu dulu, ya.")
		_nama.grab_focus()
		return
	app.atur_profil(_nama.text, _kelas, _hero)


# --- Pilih bab -------------------------------------------------------------------------------------------------------------------

func pilih_bab(utama) -> void:
	app = utama
	var p: Dictionary = app.p
	var c = app.cerita
	_latar("")
	var v := _kolom(32, 20, 32, 24)
	_kepala(v, "Pilih bab", app.ke_judul)
	var h := UI.hbox(18)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	for peta in Cerita.PETA:
		var buka: bool = c.bab_terbuka(p, peta)
		var b := UI.button("", app.ke_dunia.bind(peta), UI.KARTU, 20, 400)
		b.name = "Bab_" + peta
		b.disabled = not buka
		b.clip_contents = true
		UI.expand(b)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		h.add_child(b)
		if ResourceLoader.exists(GAMBAR % ("latar_" + peta)):
			var t := TextureRect.new()
			t.texture = load(GAMBAR % ("latar_" + peta))
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			t.modulate = Color.WHITE if buka else Color(0.4, 0.45, 0.5)
			b.add_child(t)
			UI.penuh(t)
			t.anchor_bottom = 0.5
			t.offset_left = 8
			t.offset_top = 8
			t.offset_right = -8
		var i := UI.vbox(6)
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(i)
		UI.penuh(i)
		i.anchor_top = 0.5
		i.offset_left = 22
		i.offset_right = -20
		i.offset_top = 14
		i.offset_bottom = -20
		i.add_child(UI.label(str(c.bab[peta].nama), 28, UI.INK))
		var r := UI.label(str(c.bab[peta].ringkas), 20, UI.SOFT)
		r.size_flags_vertical = Control.SIZE_EXPAND_FILL
		r.clip_text = true
		i.add_child(r)
		var tot: int = c.urut[peta].size()
		var sel: int = c.daftar(p, peta, "utama", "selesai").size()
		var kt := "Setara kelas %d" % int(c.KELAS[peta])
		if not buka:
			kt = "Tamatkan %s dulu" % str(c.bab[Cerita.PETA[Cerita.PETA.find(peta) - 1]].nama)
		elif c.bab_tamat(p, peta):
			kt = "Tamat, bebas dijelajahi"
		elif sel > 0:
			kt = "Misi utama %d dari %d" % [sel, tot]
		i.add_child(UI.label(kt, 20, UI.KUNYIT if buka else UI.SOFT, false))
		i.add_child(UI.progress(sel, tot, UI.KUNYIT, 10))
		if not buka:
			var kn := Ikon.new("kunci", UI.INK, 64)
			b.add_child(kn)
			kn.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			kn.position.y -= 130


# --- Memuat, setelan, tamat ----------------------------------------------------------------------------------------------------------

func memuat(utama, peta: String) -> void:
	app = utama
	_latar("latar_" + peta, 0.5)
	var v := _kolom(64, 0, 64, 64)
	v.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(UI.label("Menuju %s" % str(app.cerita.bab[peta].nama), 48, UI.KUNYIT))
	v.add_child(UI.label(KIAT[app.rng.randi_range(0, KIAT.size() - 1)], 24, UI.INK))


func setelan(utama) -> void:
	app = utama
	_latar("")
	var v := _kolom(44, 20, 44, 20)
	_kepala(v, "Setelan", app.ke_judul)
	var s := UI.gulir()
	v.add_child(s)
	var isi := UI.vbox(12)
	UI.expand(isi)
	s.add_child(isi)
	load("res://games/education_smp/scripts/inti/ponsel.gd").isi_setelan(isi, app, app.ke_setelan)
	if int(app.p.get("safe_level", 0)) > 0:
		isi.add_child(UI.label("Mode aman menyala karena game sempat tertutup tiba-tiba. Grafis dibuat hemat dulu.", 21, UI.SOFT_BAD))
		isi.add_child(UI.button("Matikan mode aman", func() -> void:
			app.matikan_mode_aman()
			app.ke_setelan(), UI.KARTU2, 21, 60))


func tamat(utama, peta: String, akhir: bool) -> void:
	app = utama
	var p: Dictionary = app.p
	_latar("latar_" + peta, 0.68)
	var v := _kolom(72, 40, 72, 36)
	v.add_child(UI.label("Tamat" if akhir else "%s selesai" % str(app.cerita.bab[peta].nama), 64, UI.KUNYIT))
	var t: String = {"desa": "Sawah kembali punya satpam, air kembali punya jalan, dan pasar kembali punya alasan untuk ribut.",
		"pantai": "Jaring hantu sudah diangkat, bakau mulai tumbuh, dan cahaya di tanjung menyala setiap malam.",
		"kota": "Listrik terbagi rata, kabar diperiksa dulu sebelum disebar, dan satu dinding kota punya cerita baru."}[peta]
	v.add_child(UI.label(t, 26, UI.INK))
	if akhir:
		v.add_child(UI.label(_sifat(p), 24, UI.LANGIT))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var h := UI.hbox(14)
	v.add_child(h)
	for x in [["%d dari 10" % int(p.jejak), "jejak di buku hijau"], [str(p.album.size()), "foto di album"], [str(int(p.learning.totals.correct)), "jawaban tepat"], ["%d" % Ekonomi.level(int(p.rpg.xp)), "level"]]:
		var pn := UI.panel(Color(UI.KARTU, 0.92), 14)
		UI.expand(pn)
		var k := UI.vbox(0)
		k.add_child(UI.label(str(x[0]), 38, UI.INK, false))
		k.add_child(UI.label(str(x[1]), 20, UI.SOFT, false))
		pn.add_child(k)
		h.add_child(pn)
	var i := Cerita.PETA.find(peta)
	var b := UI.hbox(14)
	v.add_child(b)
	var bebas := UI.button("Jelajah bebas di sini", app.ke_dunia.bind(peta), UI.KARTU2, 23, 72)
	bebas.name = "Bebas"
	UI.expand(bebas)
	b.add_child(bebas)
	var lanjut: Button
	if i + 1 < Cerita.PETA.size():
		lanjut = UI.button("Lanjut ke %s" % str(app.cerita.bab[Cerita.PETA[i + 1]].nama), app.ke_dunia.bind(Cerita.PETA[i + 1]), UI.KUNYIT, 25, 72)
	else:
		lanjut = UI.button("Pilih bab", app.ke_pilih_bab, UI.KUNYIT, 25, 72)
	lanjut.name = "Lanjut"
	UI.expand(lanjut)
	b.add_child(lanjut)


## Penutup cerita mengikuti nilai hidup yang paling menonjol.
func _sifat(p: Dictionary) -> String:
	var atas := "wawasan"
	for k in Simpan.NILAI:
		if int(p.nilai[k]) > int(p.nilai[atas]):
			atas = k
	return {"tabungan": "Orang akan mengingatmu sebagai yang tahu kapan harus menyimpan, dan untuk apa.",
		"energi": "Orang akan mengingatmu sebagai yang tahu kapan bekerja keras dan kapan beristirahat.",
		"kepercayaan": "Orang akan mengingatmu sebagai yang menepati janji, bahkan saat tidak ada yang melihat.",
		"wawasan": "Orang akan mengingatmu sebagai yang selalu bertanya satu kali lagi."}[atas]
