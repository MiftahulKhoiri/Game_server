extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Lapak pasar: harga, permintaan, stok, modal, laba/rugi, persentase untung.

const TINI := {"baju": "c2553f", "jilbab": "f2c572", "celana": "4a3b52", "kulit": "c08a5c"}
const BARANG := [["bayam", "ikat", "4f9a42"], ["tomat", "kantong", "d9442f"], ["jagung", "bungkus", "e8bb3a"], ["terung", "kantong", "6d4a8f"]]
const CUACA := {
	"biasa": {"nama": "Hari biasa", "turun": 500, "ket": "Pembeli sebanyak kemarin."},
	"ramai": {"nama": "Hari pasaran", "turun": 250, "ket": "Pembeli sekitar dua kali lipat hari biasa."},
	"hujan": {"nama": "Hujan", "turun": 1000, "ket": "Pembeli tinggal sekitar separuh hari biasa."},
}
const BAJU := ["3f8f86", "b8593f", "5a78b0", "d09a3a", "7a5a94", "5f8f4a", "a84a68", "4a6572"]

var barang: Array
var hari: Array = []     # {jenis, maks, turun, banyak, modal, sewa, langkah, stok_maks}
var kas_awal := 0        # 0 = tidak dibatasi
var target := 0
var terbaik := 0
var buku: Array = []     # hasil hari yang sudah dijalankan pada putaran ini
var catatan: Array = []  # [harga, jenis, laku/minta, habis] dari semua percobaan
var g_harga: Geser
var g_stok: Geser
var l_modal: Label
# gerak
var w := 0.0
var antre: Array = []
var jual := 0
var tolak := 0
var habis := 0


static func info() -> Dictionary:
	return {"id": "pasar", "judul": "Lapak Bu Tini", "mapel": "ips", "topik": "kegiatan_ekonomi", "kelas": 7,
		"tujuan": "Menentukan harga dan stok supaya lapak untung.",
		"cara": ["Baca catatan kemarin: berapa yang laku pada tiap harga?", "Atur harga dan stok, lalu buka lapak. Perhatikan pembeli yang pergi.", "Perbaiki di hari berikutnya sampai laba total mencapai target."],
		"konsep": "Laba = pendapatan − modal."}


func _siapkan() -> void:
	penutur = {"nama": "Bu Tini", "gaya": TINI}
	barang = BARANG[rng.randi_range(0, BARANG.size() - 1)]
	var maks := rng.randi_range(12, 18) * 500
	var modal := rng.randi_range(3, 5) * 500
	var sewa := rng.randi_range(2, 5) * 1000
	var urut: Array = {1: ["biasa", "biasa"], 2: ["biasa", "ramai", "hujan"], 3: ["biasa", "hujan", "ramai"]}[tingkat]
	if tingkat == 2 and rng.randf() < 0.5:
		urut = ["biasa", "hujan", "ramai"]
	hari = []
	for j in urut:
		hari.append({"jenis": j, "maks": maks, "turun": CUACA[j].turun, "banyak": mini(24, maks / int(CUACA[j].turun)), "modal": modal, "sewa": sewa, "langkah": 500, "stok_maks": 30})
	babak = 0
	babak_total = hari.size()
	mutu = []
	buku = []
	catatan = []
	kas_awal = 0
	if tingkat == 3:
		kas_awal = sewa + modal * rng.randi_range(5, 6)
	terbaik = 0
	var kas := kas_awal
	for h in hari:
		var b := H.pasar_terbaik(_batas(h, kas))
		terbaik += int(b.laba)
		kas += int(b.laba)
	target = int(floorf(terbaik * 0.7 / 1000.0)) * 1000
	masalah = "Dagangan Bu Tini kadang tersisa sampai layu, kadang ludes padahal pembeli masih antre. Laba bulan ini tipis sekali. Bantu Bu Tini menentukan harga jual dan banyaknya %s yang dibawa." % barang[0]
	if tingkat == 3:
		masalah += " Uang di kaleng Bu Tini tinggal %s, jadi belanja hari pertama harus cermat." % H.rupiah(kas_awal)
	tugas = "Kumpulkan laba %s dalam %d hari." % [H.rupiah(target), hari.size()]
	var h0: Dictionary = hari[0]
	var b0 := H.pasar_terbaik(_batas(h0, kas_awal))
	petunjuk = ["Bandingkan dua harga di catatan. Tiap harga naik Rp500 di hari biasa, pembeli berkurang satu orang.",
		"Laba = (harga × laku) − (modal × stok) − sewa. Harga terlalu murah: ramai tapi tipis. Terlalu mahal: sepi.",
		"Untuk hari biasa, coba harga sekitar %s dengan stok %d." % [H.rupiah(b0.harga), b0.stok]]


func _batas(h: Dictionary, kas: int) -> Dictionary:
	var k := h.duplicate()
	if kas_awal > 0:
		k.stok_maks = clampi((kas - int(h.sewa)) / int(h.modal), 0, 30)
	return k


func _kas() -> int:
	return kas_awal + _laba_total()


func _laba_total() -> int:
	var n := 0
	for r in buku:
		n += int(r.laba)
	return n


func _buat_panel(p: VBoxContainer) -> void:
	var ha := g_harga.nilai if g_harga != null and is_instance_valid(g_harga) else 3000.0
	var st := g_stok.nilai if g_stok != null and is_instance_valid(g_stok) else 5.0
	var h: Dictionary = hari[babak]
	p.add_child(teks_l("Hari %d: %s" % [babak + 1, CUACA[h.jenis].nama], 22, KUNYIT))
	p.add_child(teks_l(CUACA[h.jenis].ket, 20, REDUP))
	g_harga = geser(p, "Harga jual", 1000, 10000, 500, ha, "", func(_v): _hitung_modal())
	g_stok = geser(p, "Stok dibawa", 0, 30, 1, st, barang[1], func(_v): _hitung_modal())
	l_modal = teks_l("", 20)
	p.add_child(l_modal)
	p.add_child(teks_l("Catatan penjualan", 20, KUNYIT))
	var b: Array = []
	var m1: int = hari[0].maks - 6 * 500
	b.append([H.rupiah(m1), "biasa", str(H.pasar_permintaan(m1, h.maks, 500, 24))])
	b.append([H.rupiah(m1 + 1500), "biasa", str(H.pasar_permintaan(m1 + 1500, h.maks, 500, 24))])
	for c in catatan.slice(-4):
		b.append(c)
	p.add_child(tabel(["Harga", "Hari", "Peminat"], b))
	_hitung_modal()


func _hitung_modal() -> void:
	if l_modal == null or not is_instance_valid(l_modal) or g_stok == null:
		return
	var h: Dictionary = hari[babak]
	var m := int(g_stok.nilai) * int(h.modal) + int(h.sewa)
	var s := "Modal: %d × %s + sewa %s = %s" % [int(g_stok.nilai), H.rupiah(h.modal), H.rupiah(h.sewa), H.rupiah(m)]
	if kas_awal > 0:
		s += "\nUang di kaleng: %s" % H.rupiah(_kas())
	l_modal.text = s
	g_harga._l.text = H.rupiah(int(g_harga.nilai))


func _boleh_jalan() -> String:
	var h: Dictionary = hari[babak]
	var m := int(g_stok.nilai) * int(h.modal) + int(h.sewa)
	if int(g_stok.nilai) == 0:
		return "Lapaknya kosong. Bawa stok dulu."
	if kas_awal > 0 and m > _kas():
		return "Uang di kaleng hanya %s, belanja ini butuh %s. Kurangi stoknya." % [H.rupiah(_kas()), H.rupiah(m)]
	return ""


func _mulai_jalan() -> void:
	var h: Dictionary = hari[babak]
	w = 0.0
	jual = 0
	tolak = 0
	habis = 0
	antre = []
	var r2 := RandomNumberGenerator.new()
	r2.seed = hash([_benih, tingkat, babak, coba])
	var a := H.pasar_pembeli(h.maks, h.turun, h.banyak)
	for i in range(a.size() - 1, 0, -1):
		var j := r2.randi_range(0, i)
		var x := a[i]
		a[i] = a[j]
		a[j] = x
	for i in a.size():
		antre.append({"rela": a[i], "masuk": i * 0.5, "lapis": i % 3, "hasil": "", "baju": BAJU[r2.randi_range(0, 7)], "jilbab": r2.randf() < 0.35, "caping": r2.randf() < 0.25, "u": 0.0, "s": 0.92 + r2.randf() * 0.14})


func _langkah(dt: float) -> void:
	w += dt
	var selesai_semua := true
	for o in antre:
		o.u = w - o.masuk
		if o.u >= 2.0 and o.hasil == "":
			if int(o.rela) < int(g_harga.nilai):
				o.hasil = "mahal"
				tolak += 1
			elif jual < int(g_stok.nilai):
				o.hasil = "beli"
				jual += 1
				sfx("klik")
				percik(Vector2(_x_lapak() - 40, 420), "kilau", 5)
			else:
				o.hasil = "habis"
				habis += 1
		if o.u < 5.0:
			selesai_semua = false
	if selesai_semua:
		_tutup_hari()


func _tutup_hari() -> void:
	var h: Dictionary = hari[babak]
	var r := H.pasar_hari(int(g_harga.nilai), int(g_stok.nilai), h)
	r["harga"] = int(g_harga.nilai)
	r["jenis"] = h.jenis
	buku.append(r)
	catatan.append([H.rupiah(r.harga), {"biasa": "biasa", "ramai": "pasaran", "hujan": "hujan"}[h.jenis], str(jual + habis)])
	var kata := "Laku %d, sisa %d. " % [r.terjual, r.sisa]
	kata += ("Laba %s." % H.rupiah(r.laba)) if r.laba >= 0 else ("Rugi %s." % H.rupiah(-int(r.laba)))
	if habis > 0:
		kata += " %d pembeli kehabisan barang." % habis
	elif r.sisa > 0:
		kata += " Sisanya layu dan tidak bisa dijual lagi."
	if babak < babak_total - 1:
		if kas_awal > 0 and _kas() < int(hari[babak + 1].sewa) + int(hari[babak + 1].modal):
			_akhir_salah("Uang modal habis sebelum hari terakhir. " + kata)
			return
		babak_selesai(3, "Hari %d selesai. %s" % [babak + 1, kata])
		return
	var tot := _laba_total()
	var d := _ringkas()
	if tot >= target:
		var q := float(tot) / terbaik
		berhasil(3 if q >= 0.95 else (2 if q >= 0.84 else 1), "Laba %d hari: %s. %s" % [hari.size(), H.rupiah(tot), "Hampir tidak ada peluang yang terbuang!" if q >= 0.95 else "Masih ada hari yang bisa lebih untung."], d)
	else:
		_akhir_salah("Laba total %s, target %s. %s" % [H.rupiah(tot), H.rupiah(target), kata])


func _ringkas() -> Array:
	var d: Array = []
	for i in buku.size():
		d.append(["Hari %d" % (i + 1), H.rupiah(buku[i].laba)])
	var m := 0
	var p := 0
	for r in buku:
		m += int(r.modal)
		p += int(r.pendapatan)
	d.append(["Modal", H.rupiah(m)])
	d.append(["Pendapatan", H.rupiah(p)])
	d.append(["Untung", "%s%%" % H.angka(100.0 * (p - m) / m, 1)])
	return d


func _akhir_salah(s: String) -> void:
	gagal(s + " Catatanmu tetap tersimpan, ulangi dari hari pertama.", _ringkas())


func _ganti_babak() -> void:
	antre = []
	isi_ulang_panel()


func _siap_lagi() -> void:
	babak = 0
	mutu = []
	buku = []
	antre = []
	jual = 0
	isi_ulang_panel()
	segarkan_latar()


func _x_lapak() -> float:
	return L * 0.66


func _gambar_latar(c: CanvasItem) -> void:
	var hj: bool = hari[babak].jenis == "hujan"
	G.langit(c, L, 400, "siang" if hj else "pagi")
	if hj:
		c.draw_rect(Rect2(-10, -900, L + 20, 1320), Color("5f7480", 0.6))
	else:
		G.matahari(c, Vector2(L * 0.2, 120), 30)
	G.gunung(c, L, 400, 170, Color("7fa3b5"), 3.0, true)
	G.gunung(c, L, 410, 80, Color("6f9f82"), 1.0)
	G.tanah(c, L, 398, Color("c29a68"))
	G.rumah(c, Vector2(L * 0.12, 420), 0.9)
	G.rumah(c, Vector2(L * 0.36, 416), 0.8, Color("d9e2d0"), Color("7a5a48"))
	G.pohon(c, Vector2(L * 0.24, 424), 0.8)
	G.pohon(c, Vector2(L * 0.95, 430), 1.1)
	for i in 60:
		G.elips(c, Vector2(G.acak(i) * L, 440 + G.acak(i + 90) * 200), 3 + G.acak(i + 4) * 6, 2, Color("a57f52"))
	# lapak belakang
	for x in [0.5, 0.86]:
		var p := Vector2(L * x, 430)
		c.draw_rect(Rect2(p + Vector2(-44, -46), Vector2(88, 40)), Color("8a623c"))
		G.poli(c, PackedVector2Array([p + Vector2(-56, -92), p + Vector2(56, -92), p + Vector2(48, -116), p + Vector2(-48, -116)]), Color("4f8f9a") if x < 0.6 else Color("c98a3a"))
		for k in [-48, 46]:
			G.garis(c, p + Vector2(k, -92), p + Vector2(k, 0), Color("6b452c"), 4)


func _gambar(c: CanvasItem) -> void:
	var h: Dictionary = hari[babak]
	if h.jenis != "hujan":
		G.awan_jalan(c, L, t, 3, 40)
	var lx := _x_lapak()
	G.orang(c, Vector2(lx + 74, 520), 1.05, TINI, t, {"angkat": fase == "akibat" and lulus})
	_meja(c, Vector2(lx, 520))
	# pembeli, yang belakang dulu
	for lp in 3:
		for o in antre:
			if o.lapis != lp or o.u <= 0.0 or o.u > 5.0:
				continue
			var y := 566.0 + lp * 30.0
			var henti := lx - 96.0 - lp * 34.0
			var x: float
			var jalan := {}
			if o.u < 1.7:
				x = lerpf(-60.0, henti, o.u / 1.7)
				jalan = {"jalan": o.u * 9.0}
			elif o.u < 2.7:
				x = henti
			elif o.hasil == "beli":
				x = lerpf(henti, L + 80, (o.u - 2.7) / 2.3)
				jalan = {"jalan": o.u * 9.0}
			else:
				x = lerpf(henti, -80.0, (o.u - 2.7) / 2.3)
				jalan = {"jalan": o.u * 9.0, "arah": -1}
			var gy := {"baju": o.baju, "celana": "3a4a58"}
			if o.jilbab:
				gy["jilbab"] = "e6d3c0"
			elif o.caping:
				gy["caping"] = true
			G.orang(c, Vector2(x, y), o.s, gy, t + o.masuk, jalan)
			if o.hasil == "beli" and o.u > 2.2:
				_ikat(c, Vector2(x + 20, y - 44), 0.9)
			if o.hasil != "" and o.u < 3.5:
				var s: String = {"beli": "Beli!", "mahal": "Kemahalan", "habis": "Yah, habis"}[o.hasil]
				G.label(c, Vector2(x, y - (146 + (o.lapis % 2) * 34) * o.s), s, 20, {"beli": DAUN.lightened(0.4), "mahal": BATA.lightened(0.4), "habis": KUNYIT}[o.hasil])
	if h.jenis == "hujan":
		for i in 70:
			var q := Vector2(G.acak(i) * L, fposmod(G.acak(i + 40) * 700 + t * 620.0, 700.0))
			c.draw_line(q, q + Vector2(-5, 20), Color(0.85, 0.93, 1, 0.45), 1.8, true)
	_papan_info(c)


func _ikat(c: CanvasItem, p: Vector2, s := 1.0) -> void:
	var w0 := Color(str(barang[2]))
	match str(barang[0]):
		"bayam":
			for i in 5:
				G.elips(c, p + Vector2((i - 2) * 4, -9 - (2 - absi(i - 2)) * 3) * s, 5 * s, 8 * s, w0.lightened(0.08 * (i % 3)), (i - 2) * 0.25)
			G.garis(c, p + Vector2(-5, 2) * s, p + Vector2(5, 2) * s, Color("e9d9a8"), 4 * s)
		"jagung":
			for i in 3:
				G.elips(c, p + Vector2((i - 1) * 8, -6) * s, 5 * s, 12 * s, w0.lightened(0.06 * i))
				G.elips(c, p + Vector2((i - 1) * 8, 2) * s, 6 * s, 6 * s, Color("7fae57"))
		"terung":
			for i in 3:
				G.elips(c, p + Vector2((i - 1) * 8, -4) * s, 5 * s, 12 * s, w0.lightened(0.1 * i))
				G.bulat(c, p + Vector2((i - 1) * 8, -15) * s, 4 * s, Color("5d9a4a"))
		_:
			for i in 4:
				G.bulat(c, p + Vector2((i % 2) * 11 - 5, -(i / 2) * 10) * s, 7 * s, w0.lightened(0.07 * i))


func _meja(c: CanvasItem, p: Vector2) -> void:
	G.bayang(c, p + Vector2(0, 26), 150, 14)
	for k in [-132, 126]:
		G.garis(c, p + Vector2(k, -210), p + Vector2(k, 24), Color("6b452c"), 7)
	G.gradasi(c, Rect2(p + Vector2(-140, -56), Vector2(280, 76)), Color("b98350"), Color("8f6038"))
	c.draw_rect(Rect2(p + Vector2(-146, -62), Vector2(292, 10)), Color("d0a06a"))
	# atap terpal bergaris
	for i in 10:
		var a := -160.0 + i * 32
		G.poli(c, PackedVector2Array([p + Vector2(a * 0.86, -262), p + Vector2((a + 32) * 0.86, -262), p + Vector2(a + 32, -204), p + Vector2(a + 16, -194), p + Vector2(a, -204)]), Color("d9583f") if i % 2 == 0 else Color("fbf0dc"))
	var stok := int(g_stok.nilai) - jual if g_stok != null else 0
	if fase == "akibat" and not buku.is_empty():
		stok = buku[-1].sisa
	for i in mini(stok, 30):
		_ikat(c, p + Vector2(-118 + (i % 10) * 26, -66 - (i / 10) * 19), 0.95)
	# papan harga digantung di bawah atap supaya tidak tertutup pembeli
	var r := Rect2(p + Vector2(-108, -188), Vector2(216, 44))
	for k in [-80, 80]:
		G.garis(c, p + Vector2(k, -204), p + Vector2(k, -186), Color("e9d9a8"), 2)
	G.kotak(c, r, 8, Color("20313a"), Color("e9d9a8"), 3)
	G.teks(c, r.get_center(), "%s/%s" % [H.rupiah(int(g_harga.nilai)), barang[1]], 22, KUNYIT, 1)


func _papan_info(c: CanvasItem) -> void:
	var r := Rect2(16, 16, 330, 128)
	G.kotak(c, r, 12, Color(LATAR, 0.9), TEPI, 1)
	G.teks(c, Vector2(32, 38), "%s, hari %d dari %d" % [CUACA[hari[babak].jenis].nama, babak + 1, hari.size()], 20, KUNYIT)
	if fase == "jalan" or fase == "akibat":
		G.teks(c, Vector2(32, 68), "Beli %d" % jual, 20, DAUN.lightened(0.3))
		G.teks(c, Vector2(106, 68), "Kemahalan %d" % tolak, 20, BATA.lightened(0.3))
		G.teks(c, Vector2(332, 68), "Habis %d" % habis, 20, KUNYIT, 2)
		G.teks(c, Vector2(32, 96), "Uang masuk %s" % H.rupiah(jual * int(g_harga.nilai)), 20)
	else:
		G.teks(c, Vector2(32, 68), "Laba terkumpul", 20, REDUP)
		G.teks(c, Vector2(330, 68), H.rupiah(_laba_total()), 20, TEKS, 2)
	var f := clampf(float(_laba_total()) / maxf(target, 1), 0, 1)
	G.kotak(c, Rect2(32, 118, 298, 12), 6, TEPI)
	if f > 0.03:
		G.kotak(c, Rect2(32, 118, 298 * f, 12), 6, DAUN if f >= 1 else KUNYIT)


func _konsep() -> String:
	var m := 0
	var p := 0
	for r in buku:
		m += int(r.modal)
		p += int(r.pendapatan)
	return "Setiap pembeli punya harga tertinggi yang rela ia bayar. Makin mahal harga, makin sedikit yang mau membeli. Itulah [b]hukum permintaan[/b]. Laba terbesar biasanya ada di tengah: tidak termurah, tidak termahal.\n[color=#f2b33d]Pendapatan = harga × barang laku = %s[/color]\n[color=#f2b33d]Laba = pendapatan − modal = %s − %s = %s[/color]\n[color=#f2b33d]Persentase untung = laba : modal × 100%% = %s%%[/color]\nBarang sisa tetap memakan modal, sedangkan barang yang kurang membuat pembeli pulang.\n[color=#a9c0c6]Penyederhanaan: minat pembeli turun lurus terhadap harga dan tidak ada lapak saingan. Di pasar nyata, minat juga dipengaruhi pesaing, kualitas, dan kebiasaan.[/color]" % [H.rupiah(p), H.rupiah(p), H.rupiah(m), H.rupiah(p - m), H.angka(100.0 * (p - m) / m, 1)]


func _cek() -> Array:
	var m := rng.randi_range(2, 6) * 20000
	var u: int = [10, 20, 25, 40][rng.randi_range(0, 3)]
	var p := m + m * u / 100
	return [
		{"q": "Modal %s, pendapatan %s. Berapa persentase untungnya?" % [H.rupiah(m), H.rupiah(p)], "pilihan": ["%d%%" % u, "%d%%" % (100 + u), "%s%%" % H.angka(100.0 * (p - m) / p, 1)], "benar": 0, "jelas": "Untung %s dibagi modal %s = %d%%. Pembaginya modal, bukan pendapatan." % [H.rupiah(p - m), H.rupiah(m), u]},
		{"q": "Harga dinaikkan dan jumlah pembeli turun. Apakah laba pasti turun?", "pilihan": ["Belum tentu, bergantung pada untung per barang dan jumlah yang laku", "Pasti turun karena pembeli berkurang", "Pasti naik karena harganya lebih mahal"], "benar": 0, "jelas": "Untung per barang naik, jumlah laku turun. Laba bergantung pada hasil kali keduanya."}]


func _isi_benar() -> void:
	var b := H.pasar_terbaik(_batas(hari[babak], _kas()))
	g_harga.isi(b.harga)
	g_stok.isi(b.stok)


func _isi_salah() -> void:
	g_harga.isi(10000)
	g_stok.isi(1)


func uji_salah() -> void:
	super()
	var n := 0
	while fase == "atur" and n < 5:
		uji_cepat = true
		_isi_salah()
		tekan_jalankan()
		uji_cepat = false
		n += 1
