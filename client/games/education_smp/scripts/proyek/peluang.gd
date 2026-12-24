extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Kendali mutu: mengambil sampel dari ban berjalan, frekuensi relatif mendekati peluang.

const GUNAWAN := {"baju": "e9f0f0", "topi": "4fa0a8", "celana": "3a4a58"}
const PRODUK := [["botol minum", "4f9fc0"], ["kotak susu", "d98a3c"], ["kaleng teh", "8a6fb0"], ["gelas jus", "7a9a4a"]]
const NAMA_M := ["A", "B", "C"]
const TOL := 0.03

var produk: Array
var mesin: Array = []    # {p, dingin, acak: PackedByteArray, awal: PackedByteArray, n, cacat, na, titik: PackedVector2Array}
var jatah := 300
var terpakai := 0
var pesanan := 2000
var p_mesin: Pilihan
var p_banyak: Pilihan
var p_cara: Pilihan
var g_taksir: Geser
var b_sampel: Button
var lapor := false
# gerak
var antre: Array = []    # barang pada ban: {cacat, u}
var sisa_n := 0
var w := 0.0
var uji_n := 0
var uji_cacat := 0
var uji_deret := PackedByteArray()
var m_kini := 0
var kosong_mata := 0.0


static func info() -> Dictionary:
	return {"id": "peluang", "judul": "Kendali Mutu Pabrik", "mapel": "matematika", "topik": "peluang", "kelas": 9,
		"tujuan": "Menaksir peluang barang cacat dari sampel.",
		"cara": ["Ambil sampel dari ban berjalan dan hitung barang cacatnya.", "Lihat grafik: frekuensi relatif naik turun, lalu makin tenang.", "Kirim laporan taksiranmu, lalu bandingkan dengan produksi berikutnya."],
		"konsep": "Makin banyak percobaan, frekuensi relatif makin mendekati peluang."}


func _siapkan() -> void:
	penutur = {"nama": "Pak Gunawan", "gaya": GUNAWAN}
	produk = PRODUK[rng.randi_range(0, 3)]
	pesanan = rng.randi_range(2, 5) * 1000
	jatah = {1: 200, 2: 400, 3: 600}[tingkat]
	var per: int = jatah / tingkat
	# Skenario dipilih agar sampel penuh memberi taksiran yang cukup dekat, jadi selalu bisa diselesaikan.
	for n in 4000:
		mesin = []
		var ps: Array = [4, 6, 8, 10, 12, 15, 18, 20, 24]
		var pakai: Array = []
		for i in tingkat:
			var j := rng.randi_range(0, ps.size() - 1)
			pakai.append(ps.pop_at(j) / 100.0)
		var urut := pakai.duplicate()
		urut.sort()
		if tingkat > 1 and urut[-1] - urut[-2] < 0.055:
			continue
		var ok := true
		for i in tingkat:
			var p: float = pakai[i]
			var dingin: float = minf(p + 0.2, 0.45) if tingkat == 3 and p < urut[-1] else p
			var a := H.peluang_deret(rng, p, 700)
			ok = ok and absf(H.jumlah(a.slice(0, per)) / float(per) - p) <= 0.015
			mesin.append({"p": p, "dingin": dingin, "acak": a, "awal": H.peluang_deret(rng, dingin, 700), "ia": 0, "iw": 0, "n": 0, "cacat": 0, "titik": PackedVector2Array(), "bias": 0})
		if ok:
			break
	terpakai = 0
	lapor = false
	antre = []
	sisa_n = 0
	m_kini = 0
	uji_n = 0
	uji_cacat = 0
	masalah = {1: "Pabrik %s di Kota Tunas mendapat pesanan %s buah. Sebagian barang keluar cacat, tetapi memeriksa semuanya makan waktu berhari-hari. Kita periksa sampelnya saja." % [produk[0], G.angka(pesanan)],
		2: "Dua mesin membuat %s, dan salah satunya lebih sering menghasilkan barang cacat. Teknisi cuma sempat memperbaiki satu mesin hari ini. Mesin yang mana?" % produk[0],
		3: "Tiga mesin membuat %s. Pagi hari sebagian mesin masih dingin, jadi barang pertama belum mewakili produksi seharian. Hati-hati memilih cara mengambil sampel!" % produk[0]}[tingkat]
	tugas = {1: "Taksir peluang barang cacat (selisih paling jauh 3 poin persen).", 2: "Temukan mesin yang paling sering cacat dan taksir peluang cacatnya (selisih ≤ 3 poin).", 3: "Temukan mesin terburuk dan taksir peluang cacatnya (selisih ≤ 3%)."}[tingkat]
	petunjuk = ["Frekuensi relatif = banyak cacat : banyak yang diperiksa. Dari 10 barang saja, hasilnya masih mudah meleset.",
		"Ambil minimal 100 barang per mesin." + (" Pakai cara acak seharian, supaya barang pagi, siang, dan sore punya kesempatan yang sama." if tingkat == 3 else " Lihat grafiknya sampai garisnya tenang."),
		"Habiskan jatah sampel secara merata, lalu laporkan angka persen yang tertulis di layar."]


func _buat_panel(p: VBoxContainer) -> void:
	p_mesin = pilihan(p, "Mesin", ["Mesin A", "Mesin B", "Mesin C"].slice(0, tingkat), 0, func(i): m_kini = i, tingkat) if tingkat > 1 else null
	p_banyak = pilihan(p, "Banyak sampel", ["10", "25", "100"], 0, Callable(), 3)
	p_cara = pilihan(p, "Cara mengambil", ["Pagi saja", "Acak seharian"], 0, Callable(), 2) if tingkat == 3 else null
	b_sampel = tombol("", ambil, "daun")
	p.add_child(b_sampel)
	g_taksir = geser(p, "Taksiran peluang cacat", 0, 50, 1, 25, "%")
	atur_jalankan("Kirim laporan")
	_tulis_jatah()


func _tulis_jatah() -> void:
	b_sampel.text = "Ambil sampel (sisa %d)" % (jatah - terpakai)


## Tombol "Ambil sampel": menjalankan ban berjalan, tidak dihitung sebagai percobaan laporan.
func ambil() -> void:
	if fase != "atur":
		return
	if jatah - terpakai < _banyak():
		sfx("salah")
		pesan("Sisa jatah %d barang. Pilih sampel yang lebih kecil atau kirim laporanmu." % (jatah - terpakai), BATA)
		return
	lapor = false
	coba += 1
	fase = "jalan"
	_tutup_pesan()
	tombol_jalan.visible = false
	tombol_petunjuk.visible = false
	_cepat_b.visible = true
	_kunci_panel(true)
	sfx("mesin")
	_sisa = 0.0
	sisa_n = _banyak()
	w = 0.0
	antre = []
	if uji_cepat:
		_habiskan()


func _banyak() -> int:
	return [10, 25, 100][p_banyak.idx]


func _boleh_jalan() -> String:
	for m in mesin:
		if m.n == 0:
			return "Periksa dulu barang dari semua mesin. Laporan harus punya data." if tingkat > 1 else "Belum ada data. Ambil sampel dulu."
	return ""


func _mulai_jalan() -> void:
	lapor = true
	w = 0.0
	uji_n = 0
	uji_cacat = 0
	antre = []
	var r2 := RandomNumberGenerator.new()
	r2.seed = _benih * 77 + tingkat
	var p: float = mesin[m_kini].p
	# produksi berikutnya: banyak cacat dibuat sama dengan peluangnya, letaknya acak
	uji_deret = PackedByteArray()
	uji_deret.resize(1000)
	var k := int(roundf(p * 1000))
	while k > 0:
		var i := r2.randi_range(0, 999)
		if uji_deret[i] == 0:
			uji_deret[i] = 1
			k -= 1


func _langkah(dt: float) -> void:
	w += dt
	for o in antre:
		o.u += dt * (1.1 if not lapor else 2.6)
	while not antre.is_empty() and antre[0].u > 1.7:
		antre.pop_front()
	if lapor:
		for i in 4:
			if uji_n < 1000:
				if uji_n % 18 == 0:
					antre.append({"cacat": uji_deret[uji_n] == 1, "u": 0.0})
				uji_cacat += uji_deret[uji_n]
				uji_n += 1
		if uji_n >= 1000 and w > 5.0:
			_nilai_laporan()
		return
	var jeda := 0.16 if _banyak() <= 25 else 0.05
	if sisa_n > 0 and w >= jeda:
		w = 0.0
		var m: Dictionary = mesin[m_kini]
		var acak: bool = p_cara == null or p_cara.idx == 1
		var c: int
		if acak:
			c = m.acak[m.ia % 700]
			m.ia += 1
		else:
			c = m.awal[m.iw % 700]
			m.iw += 1
			m.bias += 1
		m.n += 1
		m.cacat += c
		terpakai += 1
		sisa_n -= 1
		m.titik.append(Vector2(m.n, 100.0 * m.cacat / m.n))
		antre.append({"cacat": c == 1, "u": 0.0})
		if c == 1:
			sfx("klik")
	if sisa_n <= 0 and w > 1.6:
		antre = []
		kembali_atur()
		_tulis_jatah()


func _nilai_laporan() -> void:
	var m: Dictionary = mesin[m_kini]
	var ts := g_taksir.nilai / 100.0
	var d := [["Taksiranmu", "%d%%" % int(g_taksir.nilai)], ["Produksi 1.000", "%s%%" % G.angka(m.p * 100)], ["Sampel", "%d barang" % m.n], ["Cacat di sampel", "%s%%" % G.angka(100.0 * m.cacat / maxf(m.n, 1), 1)]]
	var buruk := 0
	for i in mesin.size():
		if mesin[i].p > mesin[buruk].p:
			buruk = i
	if m_kini != buruk:
		jatah += 100
		gagal("Mesin %s bukan yang terburuk. Masih ada mesin yang lebih sering menghasilkan barang cacat.%s Jatahmu ditambah 100." % [NAMA_M[m_kini], " Data barang pagi bisa menyesatkan!" if tingkat == 3 else ""], d)
	elif absf(ts - m.p) > TOL + 1e-6:
		jatah += 100
		gagal("Taksiranmu meleset %s poin persen. %s Jatah pemeriksaan ditambah 100." % [G.angka(absf(ts - m.p) * 100), "Sampelnya masih sedikit." if m.n < 100 else "Bandingkan lagi dengan frekuensi relatif di grafik."], d)
	else:
		var q := 3 if m.n >= 100 and m.bias == 0 else 2
		berhasil(q, "Taksiranmu tepat!%s Dari pesanan %s buah, kira-kira %s buah perlu diganti." % ["" if q == 3 else " Tetapi sampelmu kecil atau tidak acak, jadi kali ini kamu juga dibantu keberuntungan.", G.angka(pesanan), G.angka(roundf(m.p * pesanan))], d)


func _siap_lagi() -> void:
	lapor = false
	antre = []
	uji_n = 0
	uji_cacat = 0
	_tulis_jatah()


# --- gambar ----------------------------------------------------------------------------------------------------------

func _gambar_latar(c: CanvasItem) -> void:
	G.gradasi(c, Rect2(-10, -300, L + 20, 830), Color("546f7a"), Color("88a2a8"))
	for i in 8:
		var x := L * i / 8.0
		c.draw_rect(Rect2(x, 0, 10, 440), Color("4a626c"))
	for i in 3:
		G.garis(c, Vector2(0, 14 + i * 14), Vector2(L, 14 + i * 14), Color("3d535c") if i % 2 == 0 else Color("c98a3a"), 6)
	G.tanah(c, L, 500, Color("6d777a"))
	for i in 12:
		G.poli(c, PackedVector2Array([Vector2(i * L / 12.0, 516), Vector2((i + 0.5) * L / 12.0, 516), Vector2((i + 0.4) * L / 12.0, 526), Vector2((i - 0.1) * L / 12.0, 526)]), KUNYIT)


func _gambar(c: CanvasItem) -> void:
	var yb := 440.0
	# mesin
	var m: Dictionary = mesin[m_kini]
	var gt := Vector2(sin(t * 50) * 1.2, 0) if fase == "jalan" else Vector2.ZERO
	G.kotak(c, Rect2(Vector2(10, 262) + gt, Vector2(170, 196)), 14, [Color("4f8f9a"), Color("a8704a"), Color("7a6fa8")][m_kini], Color("2d3f47"), 4)
	G.kotak(c, Rect2(Vector2(28, 282) + gt, Vector2(134, 54)), 8, LATAR)
	G.teks(c, Vector2(95, 309) + gt, "Mesin %s" % NAMA_M[m_kini], 24, KUNYIT, 1)
	for i in 3:
		G.bulat(c, Vector2(52 + i * 42, 362) + gt, 11, [BATA, KUNYIT, DAUN][i] if fase == "jalan" and int(t * 4) % 3 == i else Color("2d3f47"))
	G.kotak(c, Rect2(120, 384, 66, 60), 6, Color("22323a"))
	# ban berjalan
	G.kotak(c, Rect2(150, yb, L - 166, 30), 15, Color("2b363b"))
	var gr := t * 200.0 if fase == "jalan" else 0.0
	for i in int((L - 190) / 36.0):
		var x := 170 + fposmod(i * 36.0 + gr, L - 200)
		c.draw_line(Vector2(x, yb + 3), Vector2(x - 8, yb + 27), Color("4a5a62"), 3)
	for i in 6:
		var q := Vector2(180 + i * (L - 220) / 5.0, yb + 15)
		G.bulat(c, q, 10, Color("7d8b91"))
		G.garis(c, q + Vector2(0, 16), q + Vector2(0, 62), Color("4a5a62"), 7)
	# alat periksa
	var xk := L * 0.56
	G.poli(c, PackedVector2Array([Vector2(xk - 12, 300), Vector2(xk + 12, 300), Vector2(xk + 44, yb), Vector2(xk - 44, yb)]), Color(0.6, 0.95, 1, 0.22))
	G.kotak(c, Rect2(xk - 34, 262, 68, 42), 8, Color("22323a"), KUNYIT, 2)
	G.bulat(c, Vector2(xk, 283), 11, LANGIT)
	G.orang(c, Vector2(L - 62, 548), 1.15, GUNAWAN, t, {"angkat": fase == "akibat" and lulus})
	# barang
	for o in antre:
		var u: float = o.u
		var p := Vector2(lerpf(160, L - 130, minf(u, 1.0)), yb)
		var tahu: bool = p.x > xk
		if u > 1.0:
			p += Vector2((u - 1.0) * 90, (u - 1.0) * (u - 1.0) * 260)
			if p.y > 560:
				continue
		_barang(c, p, o.cacat and tahu)
		if tahu and u < 1.0:
			if o.cacat:
				G.garis(c, p + Vector2(-8, -78), p + Vector2(8, -62), BATA, 5, true)
				G.garis(c, p + Vector2(8, -78), p + Vector2(-8, -62), BATA, 5, true)
			else:
				G.bulat(c, p + Vector2(0, -70), 7, DAUN)
	_grafik(c)
	# tabel hasil
	var lb := (L - 32.0) / mesin.size()
	for i in mesin.size():
		var mm: Dictionary = mesin[i]
		var r := Rect2(16 + i * lb, 556, lb - 8, 88)
		if mesin.size() == 1:
			r = Rect2(16, 556, L * 0.6, 88)
		G.kotak(c, r, 12, Color(LATAR, 0.94), KUNYIT if i == m_kini and tingkat > 1 else TEPI, 2)
		var fr: String = "%s%%" % G.angka(100.0 * mm.cacat / mm.n, 1) if mm.n > 0 else "-"
		G.teks(c, r.position + Vector2(16, 24), "Mesin %s" % NAMA_M[i], 20, KUNYIT)
		G.teks(c, Vector2(r.end.x - 16, r.position.y + 24), fr, 26, TEKS, 2)
		G.teks(c, r.position + Vector2(16, 62), "%d cacat dari %d" % [mm.cacat, mm.n], 20, REDUP)


func _barang(c: CanvasItem, p: Vector2, cacat: bool) -> void:
	var w0 := Color(str(produk[1]))
	match str(produk[0]):
		"botol minum":
			G.kotak(c, Rect2(p + Vector2(-13, -44), Vector2(26, 44)), 7, w0)
			G.kotak(c, Rect2(p + Vector2(-8, -54), Vector2(16, 11)), 3, w0.darkened(0.3))
		"kotak susu":
			G.kotak(c, Rect2(p + Vector2(-15, -42), Vector2(30, 42)), 3, w0)
			c.draw_rect(Rect2(p + Vector2(-15, -26), Vector2(30, 12)), Color("fbf6ea"))
			G.poli(c, PackedVector2Array([p + Vector2(-15, -42), p + Vector2(15, -42), p + Vector2(9, -54), p + Vector2(-9, -54)]), w0.lightened(0.25))
		"kaleng teh":
			G.kotak(c, Rect2(p + Vector2(-13, -44), Vector2(26, 44)), 5, w0)
			G.elips(c, p + Vector2(0, -43), 12, 4, Color("dfe6e8"))
			c.draw_rect(Rect2(p + Vector2(-13, -28), Vector2(26, 11)), w0.lightened(0.45))
		_:
			G.poli(c, PackedVector2Array([p + Vector2(-18, -36), p + Vector2(18, -36), p + Vector2(12, 0), p + Vector2(-12, 0)]), w0)
			c.draw_rect(Rect2(p + Vector2(-19, -40), Vector2(38, 6)), w0.lightened(0.3))
	if cacat:
		G.jalur(c, PackedVector2Array([p + Vector2(-3, -36), p + Vector2(4, -25), p + Vector2(-5, -17), p + Vector2(3, -3)]), Color("2a1512"), 3.5)


func _grafik(c: CanvasItem) -> void:
	var seri: Array = []
	var maks := 50.0
	for i in mesin.size():
		seri.append({"warna": [LANGIT, KUNYIT, DAUN][i], "titik": mesin[i].titik})
		maks = maxf(maks, mesin[i].n)
	var o := {"judul": "Frekuensi relatif cacat (%)", "x_label": "banyak sampel", "x_maks": ceilf(maks / 50.0) * 50.0, "y_maks": 50.0, "bagi_x": 5, "seri": seri}
	if lapor:
		o["target"] = [g_taksir.nilai, "taksiranmu %d%%" % int(g_taksir.nilai)]
	G.grafik(c, Rect2(200, 14, minf(L - 216, 620), 230), o)
	if tingkat > 1:
		for i in mesin.size():
			G.teks(c, Vector2(534 + i * 30, 34), NAMA_M[i], 20, [LANGIT, KUNYIT, DAUN][i], 1)
	if lapor:
		G.label(c, Vector2(L * 0.42, 500), "Produksi berikutnya: %d cacat dari %s = %s%%" % [uji_cacat, G.angka(uji_n), G.angka(100.0 * uji_cacat / maxf(uji_n, 1), 1)], 22, KUNYIT)


func _konsep() -> String:
	var m: Dictionary = mesin[m_kini]
	return "[b]Frekuensi relatif[/b] berasal dari percobaan, sedangkan [b]peluang[/b] adalah nilai yang didekatinya bila percobaan diulang sangat banyak.\n[color=#f2b33d]Frekuensi relatif = %d : %d = %s%%[/color]\nDi awal grafik, satu barang cacat saja sudah mengubah garis jauh. Setelah ratusan barang, garisnya tenang di sekitar %s%%. Itu sebabnya sampel yang besar lebih bisa dipercaya.\n[color=#f2b33d]Frekuensi harapan = peluang × banyak barang = %s%% × %s = %s buah[/color]\nSampel juga harus [b]acak[/b]. Kalau hanya mengambil barang pertama, kelompok lain tidak terwakili.\n[color=#a9c0c6]Penyederhanaan: peluang cacat tiap mesin dianggap tetap dan antarbarang tidak saling memengaruhi. \"Produksi berikutnya\" dibuat tepat sama dengan peluangnya; produksi nyata bisa sedikit berbeda.[/color]" % [m.cacat, m.n, G.angka(100.0 * m.cacat / m.n, 1), G.angka(m.p * 100), G.angka(m.p * 100), G.angka(pesanan), G.angka(roundf(m.p * pesanan))]


func _cek() -> Array:
	var p: int = [2, 4, 5, 8][rng.randi_range(0, 3)]
	var n := rng.randi_range(3, 9) * 100
	return [
		{"q": "Peluang sebuah benih gagal tumbuh %d%%. Dari %d benih, kira-kira berapa yang gagal?" % [p, n], "pilihan": [str(p * n / 100), str(p * n / 10), str(n / p)], "benar": 0, "jelas": "Frekuensi harapan = %d%% × %d = %d benih." % [p, n, p * n / 100]},
		{"q": "Sampel mana yang paling bisa dipercaya untuk menaksir peluang cacat?", "pilihan": ["200 barang diambil acak sepanjang hari", "200 barang pertama di pagi hari", "10 barang diambil acak"], "benar": 0, "jelas": "Sampel perlu cukup besar dan acak supaya mewakili seluruh produksi."}]


func _isi_benar() -> void:
	if p_cara != null:
		p_cara.isi(1)
	p_banyak.isi(2)
	var per: int = {1: 200, 2: 200, 3: 200}[tingkat]
	for i in tingkat:
		if p_mesin != null:
			p_mesin.isi(i)
		while mesin[i].ia < per and jatah - terpakai >= 100:
			ambil()
	var b := 0
	for i in tingkat:
		if float(mesin[i].cacat) / mesin[i].n > float(mesin[b].cacat) / mesin[b].n:
			b = i
	if p_mesin != null:
		p_mesin.isi(b)
	g_taksir.isi(roundf(100.0 * mesin[b].cacat / mesin[b].n))


func _isi_salah() -> void:
	p_banyak.isi(0)
	for i in tingkat:
		if p_mesin != null:
			p_mesin.isi(i)
		if mesin[i].n == 0:
			ambil()
	g_taksir.isi(50)
