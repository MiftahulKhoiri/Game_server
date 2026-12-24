extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Ponsel Tim Jejak: pusat semua menu. Beranda berisi delapan aplikasi; sisanya layar di file ini, kecuali
## Belajar (lesson_view), Laporan (report_view), dan Peta (peta dunia) yang dibuka lewat main.gd.

signal tutup

const Ekonomi := preload("res://games/education_smp/scripts/inti/ekonomi.gd")
const Simpan := preload("res://games/education_smp/scripts/inti/simpan.gd")
const POTRET := "res://games/education_smp/assets/inti/potret/%s.png"
const APL := [["misi", "Misi", UI.BATA], ["peta", "Peta", UI.DAUN], ["belajar", "Belajar", UI.LANGIT], ["lab", "Laboratorium", Color("49b8b8")],
	["album", "Album", Color("b48ee0")], ["tas", "Tas & Toko", UI.KUNYIT], ["laporan", "Laporan", Color("e07a8b")], ["setelan", "Setelan", Color("8fa7b0")]]

var app                       # main.gd
var p: Dictionary
var _tab := ""


func setup(utama, awal := "beranda") -> void:
	app = utama
	p = app.p
	audio = app.audio
	bangun_dasar()
	buka(awal)


func buka(apl: String) -> void:
	match apl:
		"beranda":
			_beranda()
		"misi":
			_misi()
		"lab":
			_lab()
		"album":
			_album()
		"tas":
			_tas()
		"setelan":
			_setelan()
		_:
			app.buka_aplikasi(apl)


func back() -> bool:
	if phase == "beranda":
		return false
	_beranda()
	return true


func _tutup() -> void:
	tutup.emit()


# --- Beranda ------------------------------------------------------------------------------------------------------------

func _beranda() -> void:
	_clear("beranda")
	var waktu := Time.get_time_dict_from_system()
	_head("Ponsel %s" % str(p.profile.name), _tutup, "%02d.%02d" % [int(waktu.hour), int(waktu.minute)])
	var dua := UI.hbox(22)
	dua.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(dua)
	dua.add_child(_kartu_diri())
	var g := UI.grid(4, 16)
	UI.expand(g)
	dua.add_child(g)
	var kabar: Dictionary = app.kabar_ponsel()
	for a in APL:
		var b := UI.button("", buka.bind(str(a[0])), UI.KARTU, 20, 232)
		b.name = "Apl_" + str(a[0])
		UI.expand(b)
		var v := UI.vbox(12)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		UI.penuh(v)
		v.add_child(Ikon.new(str(a[0]), UI.GELAP, 88, a[2]))
		var l := UI.label(str(a[1]), 22, UI.INK, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		var k := UI.label(str(kabar.get(str(a[0]), "")), 20, UI.KUNYIT if str(a[0]) in kabar.get("baru", []) else UI.SOFT, false)
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(k)
		g.add_child(b)
	_baris_tombol([["Pilih bab", app.ke_pilih_bab, UI.KARTU2, "PilihBab"], ["Kembali bermain", _tutup, UI.KUNYIT, "Main"]])


func _kartu_diri() -> Control:
	var pn := UI.panel(UI.KARTU, 16)
	pn.custom_minimum_size.x = 330
	var v := UI.vbox(10)
	pn.add_child(v)
	var h := UI.hbox(14)
	v.add_child(h)
	var jalur := POTRET % str(p.profile.hero)
	if ResourceLoader.exists(jalur):
		var t := TextureRect.new()
		t.texture = load(jalur)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.custom_minimum_size = Vector2(96, 112)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		h.add_child(t)
	var lv := Ekonomi.level(int(p.rpg.xp))
	var kv := UI.vbox(2)
	UI.expand(kv)
	kv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kv.add_child(UI.label("Level %d" % lv, 28, UI.INK, false))
	kv.add_child(UI.label(Ekonomi.gelar(lv), 20, UI.KUNYIT))
	h.add_child(kv)
	var kj := Ekonomi.kemajuan_level(int(p.rpg.xp))
	v.add_child(UI.progress(kj[0], kj[1], UI.LANGIT, 12))
	v.add_child(UI.label("%d dari %d XP" % [kj[0], kj[1]], 20, UI.SOFT, false))
	var u := UI.hbox(10)
	u.add_child(Ikon.new("uang", UI.KUNYIT, 28))
	u.add_child(UI.label(UI.rupiah(int(p.rpg.uang)), 24, UI.INK, false))
	v.add_child(u)
	for k in Simpan.NILAI:
		var b := UI.hbox(10)
		b.add_child(Ikon.new(k, UI.SOFT, 24))
		var l := UI.label(str(Ekonomi.NAMA_NILAI[k]), 20, UI.INK, false)
		l.custom_minimum_size.x = 128 * UI.skala
		b.add_child(l)
		var pb := UI.progress(int(p.nilai[k]), Simpan.NILAI_MAKS, UI.KUNYIT, 12)
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		UI.expand(pb)
		b.add_child(pb)
		v.add_child(b)
	return pn


# --- Misi ---------------------------------------------------------------------------------------------------------------

func _misi() -> void:
	_clear("misi")
	var peta := str(p.cerita.peta)
	var c = app.cerita
	_head("Misi", _beranda, str(c.bab[peta].nama))
	var lk: String = c.lacak(p, peta)
	var aktif: Array = c.daftar(p, peta, "utama", "aktif") + c.daftar(p, peta, "sampingan", "aktif")
	for m in aktif:
		var id := str(m.id)
		var pn := UI.panel(UI.KARTU, 14)
		if id == lk:
			pn.add_theme_stylebox_override("panel", UI.box(UI.KARTU, 14, UI.KUNYIT, 2))
		var h := UI.hbox(14)
		pn.add_child(h)
		var v := UI.vbox(4)
		UI.expand(v)
		h.add_child(v)
		v.add_child(UI.label("%s%s" % ["" if str(m.jenis) == "utama" else "Sampingan: ", str(m.judul)], 25, UI.KUNYIT if str(m.jenis) == "utama" else UI.LANGIT))
		v.add_child(UI.label(str(m.ringkas), 21, UI.SOFT))
		v.add_child(UI.label("Sekarang: " + c.teks_langkah(p, id), 22, UI.INK))
		var t := UI.vbox(8)
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(t)
		var tj: String = c.tujuan(p, id)
		if tj != "":
			var b := UI.button("Pergi cepat", app.pergi_cepat.bind(tj, id), UI.KUNYIT, 20, 56)
			b.name = "Cepat_" + id
			t.add_child(b)
		elif c.langsung(c.langkah(p, id)):
			t.add_child(UI.button("Lanjutkan", app.lanjutkan_misi.bind(id), UI.KUNYIT, 20, 56))
		if id != lk:
			t.add_child(UI.button("Tunjukkan arah", func() -> void:
				c.atur_lacak(p, id)
				app.segarkan_dunia()
				_misi(), UI.KARTU2, 20, 56))
		_box.add_child(pn)
	var ada: Array = c.daftar(p, peta, "sampingan", "tersedia")
	if not ada.is_empty():
		_box.add_child(UI.label("Ada warga yang butuh bantuan", 26, UI.INK, false))
		var g := UI.grid(2, 12)
		UI.expand(g)
		_box.add_child(g)
		for m in ada:
			var di := str(m.get("beri_di", m.beri))
			var pn := UI.panel(UI.KARTU, 14)
			UI.expand(pn)
			var h := UI.hbox(12)
			pn.add_child(h)
			var nt: String = c.nama_tokoh(str(m.beri), peta)
			var np: String = c.nama_tempat(di, peta)
			var l := UI.label(np if np.contains(nt) else "%s, %s" % [nt, np], 21, UI.INK)
			UI.expand(l)
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(l)
			h.add_child(UI.button("Ke sana", app.pergi_cepat.bind(di, ""), UI.KARTU2, 20, 56))
			g.add_child(pn)
	var dl: Dictionary = c.keputusan_bebas(p, peta)
	if not dl.is_empty():
		var pn := UI.panel(UI.KARTU, 14)
		var h := UI.hbox(14)
		pn.add_child(h)
		var l := UI.label("Pesan masuk: \"%s\"" % str(dl.judul), 22, UI.INK)
		UI.expand(l)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		var b := UI.button("Baca", app.buka_keputusan.bind(dl, ""), UI.LANGIT, 21, 56)
		b.name = "Dilema"
		h.add_child(b)
		_box.add_child(pn)
	var selesai: Array = c.daftar(p, peta, "", "selesai")
	_box.add_child(UI.label("Buku hijau Kakek Arsa: %d dari 10 jejak" % int(p.jejak), 26, UI.INK, false))
	for i in mini(int(p.jejak), c.jejak.size()):
		_box.add_child(UI.label("%d. %s" % [i + 1, c.jejak[i]], 21, UI.SOFT))
	if not selesai.is_empty():
		_box.add_child(UI.label("Sudah selesai di sini: " + ", ".join(PackedStringArray(selesai.map(func(m): return str(m.judul)))), 20, UI.SOFT))
	if c.bab_tamat(p, peta):
		_baris_tombol([["Ulangi cerita bab ini", app.tanya_ulang_bab, UI.KARTU2, "UlangBab"]])


# --- Laboratorium ---------------------------------------------------------------------------------------------------------

func _lab() -> void:
	_clear("lab")
	_head("Laboratorium", _beranda, "Main bebas, tanpa batas coba")
	if _tab == "" or not app.PROYEK.has(_tab):
		_tab = str(p.cerita.peta)
	var tb := UI.hbox(10)
	for peta in app.PROYEK:
		var k := UI.button(str(app.cerita.bab[peta].nama), func() -> void:
			_tab = peta
			_lab(), UI.KUNYIT if peta == _tab else UI.KARTU2, 21, 56)
		UI.expand(k)
		tb.add_child(k)
	_box.add_child(tb)
	if not app.cerita.bab_terbuka(p, _tab):
		_box.add_child(UI.label("Proyek di sini terbuka setelah kamu menamatkan bab sebelumnya.", 24, UI.SOFT))
		return
	var g := UI.grid(2, 12)
	UI.expand(g)
	_box.add_child(g)
	for id in app.PROYEK[_tab]:
		var info: Dictionary = app.info_proyek(id)
		var r: Dictionary = p.proyek.get(id, {})
		var pn := UI.panel(UI.KARTU, 14)
		UI.expand(pn)
		var v := UI.vbox(8)
		pn.add_child(v)
		var h := UI.hbox(12)
		h.add_child(Ikon.new(str(info.mapel), UI.GELAP, 46, Color.from_string(str(app.Learning.room(str(info.mapel)).get("color", "")), UI.LANGIT)))
		var l := UI.label(str(info.judul), 23, UI.INK)
		UI.expand(l)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		h.add_child(_bintang(int(r.get("bintang", 0)), 22))
		v.add_child(h)
		v.add_child(UI.label(str(info.tujuan), 20, UI.SOFT))
		var b := UI.hbox(10)
		for t in 3:
			var tk := UI.button(["Mudah", "Sedang", "Sulit"][t], app.buka_proyek.bind(id, t + 1, ""), UI.KARTU2, 20, 56)
			tk.name = "Lab_%s_%d" % [id, t + 1]
			UI.expand(tk)
			b.add_child(tk)
		v.add_child(b)
		g.add_child(pn)


# --- Album ----------------------------------------------------------------------------------------------------------------

func _album() -> void:
	_clear("album")
	_head("Album", _beranda, "%d dari %d foto" % [p.album.size(), app.cerita.kartu.size()])
	if not _tab in ["foto", "harta", "prestasi"]:
		_tab = "foto"
	var tb := UI.hbox(10)
	for x in [["foto", "Foto"], ["harta", "Benda rahasia"], ["prestasi", "Prestasi"]]:
		var k := UI.button(str(x[1]), func() -> void:
			_tab = str(x[0])
			_album(), UI.KUNYIT if str(x[0]) == _tab else UI.KARTU2, 21, 56)
		UI.expand(k)
		tb.add_child(k)
	_box.add_child(tb)
	var g := UI.grid(3 if _tab == "foto" else 2, 12)
	UI.expand(g)
	_box.add_child(g)
	match _tab:
		"foto":
			for k in app.cerita.kartu.values():
				g.add_child(_kartu_foto(k, p.album.has(str(k.id))))
		"harta":
			for r in app.cerita.rahasia.values():
				var ada: bool = p.rahasia.has(str(r.id))
				g.add_child(_kotak("kunci" if not ada else "bintang", str(r.nama) if ada else "Belum ditemukan",
					str(r.isi) if ada else "%s: %s" % [str(app.cerita.bab[str(r.peta)].nama), str(r.petunjuk)], ada))
		"prestasi":
			var h: Dictionary = app.ekonomi.hitungan(p, app.cerita.misi)
			for x in app.ekonomi.daftar_prestasi:
				var ada: bool = p.prestasi.has(str(x.id))
				var kt := str(x.ket) + ("" if ada else " (%d/%d)" % [mini(int(h.get(str(x.kunci), 0)), int(x.n)), int(x.n)])
				g.add_child(_kotak("trofi", str(x.nama), kt, ada))


func _kotak(ikon: String, judul: String, ket: String, ada: bool) -> Control:
	var pn := UI.panel(UI.KARTU, 14)
	UI.expand(pn)
	var h := UI.hbox(14)
	pn.add_child(h)
	var ik := Ikon.new(ikon, UI.GELAP if ada else UI.SOFT, 52, UI.KUNYIT if ada else UI.KARTU2)
	h.add_child(ik)
	var v := UI.vbox(2)
	UI.expand(v)
	v.add_child(UI.label(judul, 22, UI.INK if ada else UI.SOFT))
	v.add_child(UI.label(ket, 20, UI.SOFT))
	h.add_child(v)
	return pn


func _kartu_foto(k: Dictionary, ada: bool) -> Control:
	var pn := UI.panel(Color("ece5d3") if ada else UI.KARTU, 12)
	UI.expand(pn)
	var v := UI.vbox(4)
	pn.add_child(v)
	var h := UI.hbox(12)
	v.add_child(h)
	var w: Color = {"flora": UI.DAUN, "fauna": UI.BATA, "budaya": Color("8a6bc0")}[str(k.jenis)]
	h.add_child(Ikon.new(str(k.jenis), Color("ece5d3") if ada else UI.SOFT, 50, w if ada else UI.KARTU2))
	var n := UI.vbox(0)
	UI.expand(n)
	h.add_child(n)
	n.add_child(UI.label(str(k.nama) if ada else "Belum difoto", 22, UI.GELAP if ada else UI.SOFT))
	if ada and str(k.ilmiah) != "":
		n.add_child(UI.label(str(k.ilmiah), 20, Color("5a6a68")))
	if ada:
		v.add_child(UI.label(str(k.fakta), 20, Color("2c3b3a")))
	else:
		v.add_child(UI.label("%s, %s" % [app.cerita.nama_tempat(str(k.tempat), str(k.peta)), str(app.cerita.bab[str(k.peta)].nama)], 20, UI.SOFT))
	return pn


# --- Tas & Toko -------------------------------------------------------------------------------------------------------------

func _tas() -> void:
	_clear("tas")
	_head("Tas & Toko", _beranda, UI.rupiah(int(p.rpg.uang)))
	for jenis in [["kostum", "Pakaian", "kaos"], ["sepeda", "Sepeda", "sepeda"], ["alat", "Perlengkapan", "tas"]]:
		_box.add_child(UI.label(str(jenis[1]), 26, UI.KUNYIT, false))
		var g := UI.grid(2, 12)
		UI.expand(g)
		_box.add_child(g)
		for b in app.ekonomi.barang:
			if str(b.jenis) != str(jenis[0]):
				continue
			var id := str(b.id)
			var ada := Ekonomi.punya(p, id)
			var dipakai: bool = str(p.rpg.pakai.get(str(b.jenis), "")) == id
			var pn := UI.panel(UI.KARTU, 14)
			UI.expand(pn)
			var h := UI.hbox(14)
			pn.add_child(h)
			var w := Color.from_string("#" + str(b.nilai), UI.SOFT) if str(b.nilai) != "" else UI.INK
			h.add_child(Ikon.new(str(jenis[2]), w.lightened(0.12), 50))
			var v := UI.vbox(2)
			UI.expand(v)
			v.add_child(UI.label(str(b.nama), 22, UI.INK))
			v.add_child(UI.label(str(b.ket), 20, UI.SOFT))
			h.add_child(v)
			var t: Button
			if not ada:
				t = UI.button(UI.rupiah(int(b.harga)), _beli.bind(id), UI.KUNYIT, 20, 56)
				t.disabled = int(p.rpg.uang) < int(b.harga)
			elif str(b.jenis) == "alat":
				t = UI.button("Dimiliki", Callable(), UI.KARTU2, 20, 56)
				t.disabled = true
			else:
				t = UI.button("Dipakai" if dipakai else "Pakai", _pakai.bind(id), UI.KARTU2, 20, 56)
				t.disabled = dipakai
			t.name = "Barang_" + id
			t.custom_minimum_size.x = 130
			t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(t)
			g.add_child(pn)


func _beli(id: String) -> void:
	var g := _gulir.scroll_vertical
	if app.ekonomi.beli(p, id) == "":
		_sfx("uang")
		app.ganti_gaya()
		app.save()
	_tas()
	_gulir.set_deferred("scroll_vertical", g)


func _pakai(id: String) -> void:
	var g := _gulir.scroll_vertical
	app.ekonomi.pakai(p, id)
	app.ganti_gaya()
	app.save()
	_tas()
	_gulir.set_deferred("scroll_vertical", g)


# --- Setelan -----------------------------------------------------------------------------------------------------------------

func _setelan() -> void:
	_clear("setelan")
	_head("Setelan", _beranda)
	isi_setelan(_box, app, _setelan)
	_baris_tombol([["Ubah profil", app.ke_profil, UI.KARTU2, "Profil"], ["Keluar ke daftar game", app.tanya_keluar, UI.BATA, "Keluar"]])


static func isi_setelan(box: Container, utama, ulang: Callable) -> void:
	var s: Dictionary = utama.p.settings
	var baris := [
		["Grafis", "gfx", [["hemat", "Hemat"], ["seimbang", "Seimbang"], ["tinggi", "Tinggi"]]],
		["Musik", "music", [[true, "Nyala"], [false, "Mati"]]],
		["Efek suara", "sfx", [[true, "Nyala"], [false, "Mati"]]],
		["Lagu", "song", [["acak", "Otomatis"], ["judul", "Judul"], ["desa", "Desa"], ["pantai", "Pantai"], ["kota", "Kota"]]],
		["Ukuran teks", "teks", [["normal", "Normal"], ["besar", "Besar"], ["sangat", "Sangat besar"]]],
		["Suara pembaca", "voice", [["auto", "Tombol Dengar"], ["on", "Otomatis"], ["off", "Mati"]]],
		["Kecepatan baca", "voice_rate", [["pelan", "Pelan"], ["normal", "Normal"], ["cepat", "Cepat"]]],
	]
	for b in baris:
		var h := UI.hbox(12)
		var l := UI.label(str(b[0]), 23, UI.INK, false)
		l.custom_minimum_size.x = 230 * UI.skala
		h.add_child(l)
		for o in b[2]:
			var k: String = b[1]
			var nilai = o[0]
			var t := UI.button(str(o[1]), func() -> void:
				utama.atur(k, nilai)
				ulang.call(), UI.KUNYIT if s.get(k) == nilai else UI.KARTU2, 20, 56)
			t.name = "Set_%s_%s" % [k, str(nilai)]
			UI.expand(t)
			h.add_child(t)
		box.add_child(h)
	var st: String = utama.voice.status()
	if st != "":
		box.add_child(UI.label(st, 20, UI.SOFT))
