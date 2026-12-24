extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Tekanan: dongkrak hidrolik (Pascal) lalu muatan kapal (Archimedes).

const ZUL := {"baju": "3f6f8f", "kulit": "b07a4e", "topi": "e0694a", "kumis": true}
const LK := [2, 4, 5, 10]          # luas piston kecil, cm²
const LB := [100, 200, 400, 500]   # luas piston besar, cm²
const LANGKAH := 25.0              # cm per pompaan
const AIR := {"laut": 1025.0, "sungai": 1000.0}
const PETI := 5.0  # ton

# dongkrak
var massa := 1000.0
var naik := 10.0
var f_maks := 300.0
var pompa_maks := 20
var kunci_a := [0, 0]
var p_a1: Pilihan
var p_a2: Pilihan
var g_f: Geser
var r_d := {}
var pompa := 0.0
var angkat := 0.0
var w := 0.0
# kapal
var panjang := 20.0
var lebar_opsi: Array = [6.0]
var kosong_t: Array = [60.0]
var garis_maks := 1.8     # sarat maksimum (garis muat)
var alur := 0.0           # kedalaman alur sungai; 0 = tidak lewat sungai
var lebar_alur := 0.0
var butuh := 0            # peti minimum (tingkat 3)
var p_kapal: Pilihan
var g_peti: Geser
var termuat := 0.0
var x_kapal := 0.0
var tahap := 0
var terbaik := 0
var kunci_kapal := 0


static func info() -> Dictionary:
	return {"id": "tekanan", "judul": "Dongkrak dan Kapal", "mapel": "ipa", "topik": "tekanan", "kelas": 9,
		"tujuan": "Mengangkat mobil dengan dongkrak hidrolik dan memuat kapal tanpa kelebihan muatan.",
		"cara": ["Pilih ukuran piston dan gaya, lalu pompa dongkraknya.", "Di dermaga, atur muatan sampai kapal terbenam pas di garis muat.", "Kalau gagal, baca angkanya: tekanan, gaya, dan sarat air."],
		"konsep": "Tekanan = gaya : luas. Gaya apung = berat air yang dipindahkan."}


func _siapkan() -> void:
	penutur = {"nama": "Uda Zul", "gaya": ZUL}
	babak = 0
	babak_total = 2
	mutu = []
	for n in 500:
		massa = rng.randi_range(8, 20) * 100.0
		naik = rng.randi_range(2, 4) * 5.0
		kunci_a = [rng.randi_range(0, 3), rng.randi_range(0, 3)]
		var a1: float = LK[kunci_a[0]]
		var a2: float = LB[kunci_a[1]]
		var f := massa * H.G * a1 / a2
		var pm := ceili(naik * a2 / (LANGKAH * a1) - 1e-9)
		if f > 60 and f < 330 and pm >= 6 and pm <= 50:
			f_maks = ceilf(f * (1.3 if tingkat == 1 else 1.12) / 10.0) * 10.0
			pompa_maks = int(ceilf(pm * (1.3 if tingkat == 1 else 1.1)))
			break
	_buat_kapal()
	_ulang_d()
	masalah = "Ban mobil perpustakaan keliling bocor di depan rumah makanku, tepat sebelum kapal berangkat. Kita angkat mobilnya dengan dongkrak hidrolik, lalu menata muatan kapal. Kelebihan muatan bisa membuat kapal kandas!"
	_teks_babak()


func _buat_kapal() -> void:
	for n in 500:
		panjang = rng.randi_range(8, 12) * 2.0
		alur = 0.0
		lebar_alur = 0.0
		butuh = 0
		garis_maks = rng.randi_range(14, 20) * 0.1
		if tingkat < 3:
			lebar_opsi = [rng.randi_range(5, 7) * 1.0]
		else:
			lebar_opsi = [5.0, 6.0, 8.0]
		kosong_t = []
		for l in lebar_opsi:
			kosong_t.append(roundf(panjang * l * 0.45 / 5.0) * 5.0)
		if tingkat == 2:
			alur = snappedf(garis_maks + 0.5 - rng.randi_range(0, 2) * 0.1, 0.1)
		if tingkat == 3:
			alur = snappedf(garis_maks + 0.2, 0.1)
			lebar_alur = 7.0
		kunci_kapal = 1 if tingkat == 3 else 0
		terbaik = _maks_peti(kunci_kapal)
		if tingkat == 3:
			butuh = _maks_peti(0) + 2
		if terbaik >= 8 and terbaik <= 38 and (tingkat < 3 or butuh <= terbaik - 1):
			break


## Sarat terbesar yang boleh, dalam air yang paling berisiko.
func _batas(jenis: String) -> float:
	if jenis == "laut" or alur <= 0.0:
		return garis_maks
	return minf(garis_maks, alur - 0.3)


func _sarat(kapal: int, peti: float, jenis: String) -> float:
	return H.sarat((float(kosong_t[kapal]) + peti * PETI) * 1000.0, panjang, lebar_opsi[kapal], AIR[jenis])


func _maks_peti(kapal: int) -> int:
	var n := 0
	while n < 60 and _sarat(kapal, n + 1, "laut") <= _batas("laut") + 1e-9 and (alur <= 0.0 or _sarat(kapal, n + 1, "sungai") <= _batas("sungai") + 1e-9):
		n += 1
	return n


func _teks_babak() -> void:
	if babak == 0:
		var a1: int = LK[kunci_a[0]]
		var a2: int = LB[kunci_a[1]]
		tugas = "1/2 Angkat mobil %s kg setinggi %s cm. Doronganmu paling kuat %s N, pompaan paling banyak %d kali." % [G.angka(massa), G.angka(naik), G.angka(f_maks), pompa_maks]
		petunjuk = ["Zat cair meneruskan tekanan ke segala arah sama besar. Piston besar menerima gaya sebanyak kali lipat luasnya.",
			"Berat mobil = %s × 10 = %s N. Gaya yang kamu perlukan = berat × luas kecil : luas besar." % [G.angka(massa), G.angka(massa * 10)],
			"Coba piston kecil %d cm² dan piston besar %d cm²." % [a1, a2]]
	else:
		tugas = "2/2 Muat peti (5 ton per peti) sebanyak mungkin, garis muat jangan terbenam."
		if tingkat == 2:
			tugas = "2/2 Muat sebanyak mungkin. Kapal berangkat di laut, lalu masuk sungai sedalam %s m." % G.angka(alur)
		if tingkat == 3:
			tugas = "2/2 Pilih kapal yang bisa membawa minimal %d peti lewat alur sungai selebar %s m, sedalam %s m." % [butuh, G.angka(lebar_alur), G.angka(alur)]
		petunjuk = ["Kapal terbenam sampai berat air yang dipindahkan sama dengan berat kapal dan muatannya.",
			"Sarat (m) = massa total (kg) : (massa jenis air × panjang × lebar)." + (" Air sungai lebih encer daripada air laut, jadi kapal terbenam lebih dalam. Sisakan 0,3 m dari dasar." if tingkat > 1 else ""),
			("Pilih kapal lebar %s m dengan " % G.angka(lebar_opsi[kunci_kapal]) if tingkat == 3 else "Coba ") + "sekitar %d peti." % (terbaik - 1)]


func _ganti_babak() -> void:
	_teks_babak()
	termuat = 0.0
	x_kapal = 0.0
	tahap = 0
	isi_ulang_panel()


func _ulang_d() -> void:
	pompa = 0.0
	angkat = 0.0
	r_d = {}


func _buat_panel(p: VBoxContainer) -> void:
	if babak == 0:
		p_a1 = pilihan(p, "Luas piston kecil (cm²)", LK, 3, Callable(), 4)
		p_a2 = pilihan(p, "Luas piston besar (cm²)", LB, 0, Callable(), 4)
		g_f = geser(p, "Gaya dorong", 20, f_maks, 10, 60, "N")
		p.add_child(tabel([], [["Massa mobil", G.angka(massa) + " kg"], ["Sekali pompa", "turun 25 cm"], ["Gravitasi", "10 N/kg"]]))
	else:
		if tingkat == 3:
			var nm: Array = []
			for l in lebar_opsi:
				nm.append(G.angka(l) + " m")
			p_kapal = pilihan(p, "Lebar kapal", nm, 0, Callable(), 3)
		else:
			p_kapal = null
		g_peti = geser(p, "Muatan", 0, 50, 1, 3, "peti")
		var b := [["Panjang kapal", G.angka(panjang) + " m"]]
		if tingkat < 3:
			b.append(["Lebar kapal", G.angka(lebar_opsi[0]) + " m"])
			b.append(["Kapal kosong", G.angka(kosong_t[0]) + " ton"])
		else:
			b.append(["Kapal kosong", "%s / %s / %s ton" % [G.angka(kosong_t[0]), G.angka(kosong_t[1]), G.angka(kosong_t[2])]])
		b.append(["Garis muat", G.angka(garis_maks) + " m"])
		b.append(["Air laut", "1.025 kg/m³"])
		if tingkat > 1:
			b.append(["Air sungai", "1.000 kg/m³"])
			b.append(["Jarak aman", "0,3 m"])
		p.add_child(tabel([], b))


func _k() -> int:
	return p_kapal.idx if p_kapal != null and is_instance_valid(p_kapal) else 0


func _mulai_jalan() -> void:
	w = 0.0
	tahap = 0
	if babak == 0:
		_ulang_d()
		r_d = H.dongkrak(g_f.nilai, LK[p_a1.idx], LB[p_a2.idx], massa, LANGKAH, naik)
	else:
		termuat = 0.0
		x_kapal = 0.0


func _langkah(dt: float) -> void:
	w += dt
	if babak == 0:
		_langkah_dongkrak(dt)
	else:
		_langkah_kapal(dt)


func _data_d() -> Array:
	return [["Tekanan", "%s N/cm²" % G.angka(r_d.tekanan, 1)], ["Gaya angkat", G.angka(r_d.f2) + " N"], ["Berat mobil", G.angka(r_d.berat) + " N"], ["Naik per pompa", G.angka(r_d.naik_per, 2) + " cm"]]


func _langkah_dongkrak(dt: float) -> void:
	if not r_d.angkat:
		pompa = minf(w * 0.12, 0.08) + sin(w * 20) * 0.01
		if w > 2.0:
			gagal("Mobil tidak bergerak. Gaya angkat %s N masih kalah dari berat %s N." % [G.angka(r_d.f2), G.angka(r_d.berat)], _data_d())
		return
	var laju := maxf(2.2, r_d.pompa / 7.0)
	var lama := int(pompa)
	pompa += dt * laju
	if int(pompa) != lama:
		sfx("klik")
	angkat = minf(pompa * r_d.naik_per, naik)
	if angkat >= naik - 1e-6 or pompa >= pompa_maks + 1:
		if r_d.pompa > pompa_maks:
			gagal("Mobilnya naik, tetapi terlalu pelan: perlu %d pompaan, batasnya %d. Kapalnya keburu berangkat!" % [r_d.pompa, pompa_maks], _data_d())
		else:
			var perlu: float = r_d.berat * LK[p_a1.idx] / LB[p_a2.idx]
			babak_selesai(3 if g_f.nilai <= perlu * 1.3 else 2, "Mobil naik %s cm dengan %d pompaan. Gaya %s N menjadi %s N!" % [G.angka(naik), r_d.pompa, G.angka(g_f.nilai), G.angka(r_d.f2)], _data_d())


func _langkah_kapal(dt: float) -> void:
	var n := int(g_peti.nilai)
	if tahap == 0:
		var lama := int(termuat)
		termuat = minf(termuat + dt * maxf(6.0, n / 4.0), n)
		if int(termuat) != lama:
			sfx("klik")
		if termuat >= n:
			w = 0.0
			tahap = 1
		return
	if tahap == 1:
		if w < 0.9:
			return
		if _sarat(_k(), n, "laut") > garis_maks + 1e-9:
			percik(Vector2(L * 0.4, 330), "air", 30)
			gagal("Garis muat terbenam! Kapal kelebihan muatan dan ombak bisa masuk ke geladak.", _data_k("laut"))
			return
		tahap = 2
		w = 0.0
	x_kapal = clampf(w / 4.0, 0, 1)
	if alur > 0.0:
		if lebar_alur > 0.0 and lebar_opsi[_k()] > lebar_alur - 0.5 and x_kapal > 0.42:
			gagal("Kapal selebar %s m tidak muat lewat alur %s m. Perlu ruang bebas." % [G.angka(lebar_opsi[_k()]), G.angka(lebar_alur)], _data_k("sungai"))
			return
		if x_kapal > 0.62 and _sarat(_k(), n, "sungai") > _batas("sungai") + 1e-9:
			percik(Vector2(_xk() + 60, 470), "debu", 20)
			var s := _sarat(_k(), n, "sungai")
			gagal(("Kandas! Sarat kapal di sungai %s m, terlalu dekat dengan dasar." % G.angka(s, 2)) if s > alur - 0.3 + 1e-9 else "Di sungai kapal terbenam lebih dalam karena airnya lebih encer. Garis muatnya terlewati.", _data_k("sungai"))
			return
	if x_kapal >= 1.0:
		_nilai_kapal(n)


func _nilai_kapal(n: int) -> void:
	var d := _data_k("sungai" if alur > 0 else "laut")
	if tingkat == 3 and n < butuh:
		gagal("Kapal selamat, tetapi baru membawa %d peti. Pameran perlu %d peti." % [n, butuh], d)
		return
	var sisa := terbaik - n
	if tingkat < 3 and n < int(ceilf(terbaik * 0.75)):
		gagal("Kapal selamat, tetapi masih banyak ruang. Peti yang tertinggal harus diangkut dua kali jalan.", d)
		return
	babak_selesai(3 if sisa <= 1 else (2 if sisa <= 3 else 1), "%d peti sampai dengan selamat.%s" % [n, "" if sisa <= 1 else " Masih muat %d peti lagi." % sisa], d)


func _data_k(jenis: String) -> Array:
	var m: float = kosong_t[_k()] + g_peti.nilai * PETI
	return [["Massa total", G.angka(m) + " ton"], ["Sarat di " + jenis, G.angka(_sarat(_k(), g_peti.nilai, jenis), 2) + " m"], ["Batas", G.angka(_batas(jenis), 2) + " m"], ["Peti", str(int(g_peti.nilai))]]


func _siap_lagi() -> void:
	_ulang_d()
	termuat = 0.0
	x_kapal = 0.0
	tahap = 0
	w = 0.0


# --- gambar ----------------------------------------------------------------------------------------------------------

func _gambar_latar(c: CanvasItem) -> void:
	if babak == 0:
		G.gradasi(c, Rect2(-10, -300, L + 20, 740), Color("5a7a86"), Color("8fa9ad"))
		for i in 6:
			G.kotak(c, Rect2(L * i / 6.0 + 10, 40, L / 6.0 - 20, 130), 6, Color("a9cfdb"), Color("4a6470"), 5)
			c.draw_line(Vector2(L * (i + 0.5) / 6.0, 42), Vector2(L * (i + 0.5) / 6.0, 168), Color("4a6470"), 4)
		# papan perkakas
		G.kotak(c, Rect2(24, 200, 170, 120), 6, Color("8a623c"))
		for i in 4:
			var q := Vector2(52 + i * 38, 220)
			G.garis(c, q, q + Vector2(0, 62), Color("d5dde0"), 7, true)
			G.cincin(c, q + Vector2(0, 68), 9, Color("d5dde0"), 5)
		G.tanah(c, L, 430, Color("7c8588"))
		c.draw_rect(Rect2(-10, 430, L + 20, 6), Color("5a6468"))
	else:
		G.langit(c, L, 345, "pagi")
		G.matahari(c, Vector2(L * 0.16, 110), 28)
		for i in 9:
			G.gedung(c, Rect2(L * (0.45 + i * 0.065), 180 + G.acak(i) * 80, L * 0.055, 200), i, Color("7f9fac"), 0.15)
		G.gunung(c, L, 345, 80, Color("86a9b5"), 2.0)


func _gambar(c: CanvasItem) -> void:
	if babak == 0:
		_gambar_dongkrak(c)
	else:
		_gambar_kapal(c)


func _gambar_dongkrak(c: CanvasItem) -> void:
	var a1: float = LK[p_a1.idx]
	var a2: float = LB[p_a2.idx]
	var xs := L * 0.24
	var xb := L * 0.66
	var ls := 16.0 + sqrt(a1) * 9.0
	var lb := 40.0 + sqrt(a2) * 6.0
	var ya := 430.0
	var naik_px := angkat * 3.2
	var fp := fposmod(pompa, 1.0)
	var tur := (1.0 - absf(fp * 2 - 1)) * 60.0 if r_d.get("angkat", false) and fase == "jalan" else pompa * 60.0 if fase == "jalan" else 0.0
	var minyak := Color("d9962f")
	# bejana
	G.kotak(c, Rect2(xs - ls * 0.5 - 8, ya - 10, ls + 16, 170), 8, Color("56656c"))
	G.kotak(c, Rect2(xb - lb * 0.5 - 10, ya - 10, lb + 20, 170), 8, Color("56656c"))
	G.kotak(c, Rect2(xs - ls * 0.5 - 8, ya + 118, xb - xs + (ls + lb) * 0.5 + 18, 50), 10, Color("56656c"))
	c.draw_rect(Rect2(xs - ls * 0.5, ya + 22 + tur, ls, 134 - tur), minyak)
	c.draw_rect(Rect2(xb - lb * 0.5, ya + 26 - minf(naik_px, 30), lb, 130 + minf(naik_px, 30)), minyak)
	c.draw_rect(Rect2(xs - ls * 0.5, ya + 126, xb - xs + (ls + lb) * 0.5, 32), minyak)
	if fase == "jalan":
		for i in 14:
			var s := fposmod(t * 0.4 + i / 14.0, 1.0)
			G.bulat(c, Vector2(lerpf(xs, xb, s), ya + 142 + sin(i * 2.0) * 9), 4, Color(1, 0.95, 0.8, 0.7))
	# piston kecil
	var y1 := ya + 22 + tur
	G.kotak(c, Rect2(xs - ls * 0.5, y1 - 14, ls, 16), 3, Color("dfe6e8"), Color("8f9ba0"), 2)
	G.garis(c, Vector2(xs, y1 - 14), Vector2(xs, y1 - 96), Color("c5ced2"), 9)
	G.garis(c, Vector2(xs - 34, y1 - 96), Vector2(xs + 34, y1 - 96), Color("37474f"), 11, true)
	G.orang(c, Vector2(xs - 66, ya + 2), 1.25, ZUL, t, {"dorong": true})
	# piston besar + mobil
	var y2 := ya + 12 - naik_px
	G.kotak(c, Rect2(xb - lb * 0.5, y2, lb, 18), 3, Color("dfe6e8"), Color("8f9ba0"), 2)
	c.draw_rect(Rect2(xb - 14, y2 - 24, 28, 24), Color("c5ced2"))
	G.kotak(c, Rect2(xb - 130, y2 - 36, 260, 12), 4, Color("37474f"))
	_mobil(c, Vector2(xb, y2 - 36))
	# angka
	G.panah(c, Vector2(xs + 84, y1 - 168), Vector2(xs + 84, y1 - 168 + 40 + g_f.nilai * 0.16), KUNYIT, 9)
	G.label(c, Vector2(xs + 84, y1 - 190), "%s N" % G.angka(g_f.nilai), 22, KUNYIT)
	var ff := H.dongkrak(g_f.nilai, a1, a2, massa, LANGKAH, naik)
	if fase in ["jalan", "akibat"]:
		G.label(c, Vector2(xb, y2 - 216), "gaya angkat %s N" % G.angka(ff.f2), 22, DAUN.lightened(0.3) if ff.angkat else BATA.lightened(0.3))
		G.label(c, Vector2((xs + xb) * 0.5, ya + 142), "tekanan %s N/cm²" % G.angka(ff.tekanan, 1), 20, TEKS)
		G.label(c, Vector2(L * 0.5, 30), "Pompa %d dari %d, naik %s cm" % [mini(int(ceilf(pompa)), pompa_maks + 1), pompa_maks, G.angka(angkat, 1)], 22, KUNYIT)
	G.label(c, Vector2(xs, ya + 192), "%d cm²" % int(a1), 20)
	G.label(c, Vector2(xb, ya + 192), "%d cm²" % int(a2), 20)
	# tanda tinggi
	var yt := ya + 12 - 36 - naik * 3.2
	G.putus(c, Vector2(xb + 134, yt), Vector2(xb + 206, yt), KUNYIT, 3)
	G.label(c, Vector2(xb + 206, yt - 24), "target %s cm" % G.angka(naik), 20, KUNYIT)


func _mobil(c: CanvasItem, p: Vector2) -> void:
	# mobil boks polos, p = titik tengah bawah sasis
	G.kotak(c, Rect2(p + Vector2(-124, -128), Vector2(168, 104)), 8, Color("f3efe4"), Color("b9b2a0"), 3)
	G.poli(c, PackedVector2Array([p + Vector2(46, -24), p + Vector2(46, -108), p + Vector2(88, -108), p + Vector2(118, -68), p + Vector2(130, -60), p + Vector2(130, -24)]), Color("d9583f"))
	G.poli(c, PackedVector2Array([p + Vector2(56, -98), p + Vector2(84, -98), p + Vector2(106, -68), p + Vector2(56, -68)]), Color("a9d6e6"))
	c.draw_rect(Rect2(p + Vector2(-124, -28), Vector2(254, 10)), Color("37474f"))
	for x in [-76, 82]:
		G.bulat(c, p + Vector2(x, -14), 25, Color("22292d"))
		G.bulat(c, p + Vector2(x, -14), 12, Color("b9c4c9"))
	G.teks(c, p + Vector2(-40, -100), "PUSTAKA", 26, Color("8d7a60"), 1)
	G.label(c, p + Vector2(-40, -66), "%s kg" % G.angka(massa), 20)


func _xk() -> float:
	return L * 0.36 + x_kapal * L * 0.34


func _gambar_kapal(c: CanvasItem) -> void:
	var skl := 76.0  # px per meter ke bawah
	var ya := 330.0
	var k := _k()
	var xs := L * 0.56
	var sungai := alur > 0.0
	G.awan_jalan(c, L, t, 3, 20)
	# air
	G.laut(c, Rect2(-10, ya, L + 20, 330), t, Color("4fb0c2"), Color("14587a"), 3.0)
	if sungai:
		c.draw_polygon(PackedVector2Array([Vector2(xs, ya + 4), Vector2(L + 10, ya + 4), Vector2(L + 10, 660), Vector2(xs, 660)]), PackedColorArray([Color("8fc48a", 0.0), Color("8fc48a", 0.6), Color("4a7a4a", 0.7), Color("4a7a4a", 0.0)]))
		var yd := ya + alur * skl
		G.poli(c, PackedVector2Array([Vector2(xs - 90, 662), Vector2(xs + 40, yd + 6), Vector2(xs + 120, yd), Vector2(L + 10, yd), Vector2(L + 10, 662)]), Color("8f7350"))
		G.label(c, Vector2(L * 0.84, ya + 4 + alur * skl + 30), "dasar sungai %s m" % G.angka(alur), 20)
		G.label(c, Vector2(L * 0.84, 262), "sungai, air tawar", 20, DAUN.lightened(0.4))
		G.label(c, Vector2(L * 0.13, 262), "laut, air asin", 20, LANGIT.lightened(0.3))
	G.tanah(c, L, 628, Color("8f7350"))
	# kapal
	var n := termuat if fase in ["jalan", "akibat"] else 0.0
	var f := smoothstep(0.45, 0.62, x_kapal) if sungai else 0.0
	var s := lerpf(_sarat(k, n, "laut"), _sarat(k, n, "sungai"), f)
	var x := _xk()
	var pj := panjang * 17.0
	var hl := 2.5 * skl
	var yk := ya + s * skl + sin(t * 1.3) * 1.5   # dasar lambung
	var yt := yk - hl
	# peti di geladak
	for i in int(n):
		var kol := 13
		var q := Vector2(x - pj * 0.42 + (i % kol) * pj * 0.056, yt - 22 - (i / kol) * 22)
		G.kotak(c, Rect2(q, Vector2(pj * 0.052, 21)), 2, [Color("d98a3c"), Color("5a8fb0"), Color("b8593f")][(i * 7) % 3], Color(0, 0, 0, 0.25), 1)
	if fase == "jalan" and tahap == 0:
		G.garis(c, Vector2(x, 0), Vector2(x, yt - 120), Color("37474f"), 3)
		G.kotak(c, Rect2(x - 14, yt - 124, 28, 24), 2, Color("d98a3c"))
	G.kotak(c, Rect2(x + pj * 0.34, yt - 62, pj * 0.13, 64), 4, Color("f3efe4"), Color("b9b2a0"), 2)
	c.draw_rect(Rect2(x + pj * 0.355, yt - 52, pj * 0.1, 14), Color("5aa9c6"))
	var bawah := PackedVector2Array([Vector2(x - pj * 0.5, yk), Vector2(x + pj * 0.36, yk), Vector2(x + pj * 0.42, yk - hl * 0.5), Vector2(x + pj * 0.5, yt), Vector2(x - pj * 0.5, yt)])
	G.poli(c, bawah, Color("2f4f66"))
	var ym := yk - garis_maks * skl
	var xm := x + pj * 0.36 + pj * 0.12 * garis_maks * skl / hl
	G.poli(c, PackedVector2Array([Vector2(x - pj * 0.5, yk), Vector2(x + pj * 0.36, yk), Vector2(xm, ym), Vector2(x - pj * 0.5, ym)]), Color("a8412f"))
	G.garis(c, Vector2(x - pj * 0.5, ym), Vector2(xm, ym), TEKS, 4)
	# air di depan lambung (tembus pandang)
	c.draw_rect(Rect2(x - pj * 0.52, ya, pj * 1.04, maxf(yk - ya, 0)), Color("2f8aa6", 0.42))
	G.jalur(c, PackedVector2Array([Vector2(x - pj * 0.56, ya), Vector2(x + pj * 0.56, ya)]), Color(1, 1, 1, 0.75), 3)
	G.label(c, Vector2(x - pj * 0.18, ym - 2), "garis muat", 20, TEKS, Color(LATAR, 0.8))
	var xu := x - pj * 0.5 - 26
	G.ukuran(c, Vector2(xu, ya), Vector2(xu, yk), "", KUNYIT)
	G.label(c, Vector2(xu - 6, (ya + yk) * 0.5), "%s m" % G.angka(s, 2), 22, KUNYIT, Color(LATAR, 0.9), 2)
	# gaya
	var tot: float = kosong_t[k] + n * PETI
	var pg := 26.0 + tot * 0.22
	G.panah(c, Vector2(x + pj * 0.1, yk - 70), Vector2(x + pj * 0.1, yk - 70 + pg), BATA, 8)
	G.panah(c, Vector2(x + pj * 0.24, yk - 6), Vector2(x + pj * 0.24, yk - 6 - pg), DAUN, 8)
	var r := Rect2(L * 0.5 - 250, 14, 500, 74)
	G.kotak(c, r, 12, Color(LATAR, 0.92), TEPI, 1)
	G.teks(c, r.position + Vector2(18, 22), "Berat %s kN" % G.angka(tot * 10), 20, BATA.lightened(0.35))
	G.teks(c, r.position + Vector2(482, 22), "Gaya apung %s kN" % G.angka(tot * 10), 20, DAUN.lightened(0.35), 2)
	G.teks(c, r.position + Vector2(250, 52), "Air yang dipindahkan %s m³, muatan %d peti" % [G.angka(s * panjang * lebar_opsi[k], 1), int(n)], 20, TEKS, 1)
	if lebar_alur > 0.0:
		_tampak_atas(c, k)


func _tampak_atas(c: CanvasItem, k: int) -> void:
	var r := Rect2(L - 214, 98, 198, 128)
	G.kotak(c, r, 10, Color(LATAR, 0.92), TEPI, 1)
	G.teks(c, r.position + Vector2(99, 18), "Tampak atas alur", 20, REDUP, 1)
	var s := 9.5
	var m := r.position + Vector2(99, 80)
	c.draw_rect(Rect2(m.x - 88, m.y - 42, 176, 84), Color("8f7350"))
	c.draw_rect(Rect2(m.x - 88, m.y - lebar_alur * s * 0.5, 176, lebar_alur * s), Color("4fa7a0"))
	var b: float = lebar_opsi[k] * s
	G.poli(c, PackedVector2Array([m + Vector2(-60, -b * 0.5), m + Vector2(36, -b * 0.5), m + Vector2(64, 0), m + Vector2(36, b * 0.5), m + Vector2(-60, b * 0.5)]), BATA if b > (lebar_alur - 0.5) * s else Color("f3efe4"))


func _konsep() -> String:
	var a1: float = LK[p_a1.idx] if is_instance_valid(p_a1) else LK[kunci_a[0]]
	var a2: float = LB[p_a2.idx] if is_instance_valid(p_a2) else LB[kunci_a[1]]
	var m: float = kosong_t[_k()] + g_peti.nilai * PETI
	var j := "sungai" if alur > 0 else "laut"
	return "[b]Hukum Pascal:[/b] tekanan pada zat cair tertutup diteruskan sama besar ke segala arah.\n[color=#f2b33d]F₁ : A₁ = F₂ : A₂,  jadi F₂ = F₁ × %s : %s = %s kali F₁[/color]\nGaya bertambah, tetapi jaraknya berkurang. Piston kecil harus dipompa berkali-kali supaya mobil naik sedikit. Usahanya tetap sama.\n[b]Hukum Archimedes:[/b] gaya apung sama dengan berat zat cair yang dipindahkan. Kapal mengapung saat gaya apung = berat total.\n[color=#f2b33d]Sarat = %s kg : (%s × %s × %s) = %s m[/color]\n[color=#a9c0c6]Penyederhanaan: dongkrak tanpa gesekan, kapal berbentuk balok, g = 10 N/kg. Tinggi kapal di gambar diperbesar. Kapal sungguhan juga harus dihitung keseimbangannya.[/color]" % [G.angka(a2), G.angka(a1), G.angka(a2 / a1), G.angka(m * 1000), G.angka(AIR[j]), G.angka(panjang), G.angka(lebar_opsi[_k()]), G.angka(_sarat(_k(), g_peti.nilai, j), 2)]


func _cek() -> Array:
	var a := rng.randi_range(2, 5)
	var b: int = a * [10, 20, 40][rng.randi_range(0, 2)]
	var f := rng.randi_range(4, 12) * 10
	return [
		{"q": "Luas piston kecil %d cm², piston besar %d cm². Piston kecil ditekan %d N. Berapa gaya di piston besar?" % [a, b, f], "pilihan": [G.angka(f * b / a) + " N", G.angka(f) + " N", G.angka(f * a) + " N"], "benar": 0, "jelas": "Luasnya %d kali lipat, jadi gayanya juga %d kali lipat: %s N." % [b / a, b / a, G.angka(f * b / a)]},
		{"q": "Kapal yang sama berpindah dari laut ke sungai tanpa menambah muatan. Apa yang terjadi?", "pilihan": ["Terbenam sedikit lebih dalam karena air tawar lebih kecil massa jenisnya", "Lebih terangkat karena sungai lebih dangkal", "Tidak berubah karena beratnya sama"], "benar": 0, "jelas": "Beratnya tetap, jadi berat air yang dipindahkan juga tetap. Karena air tawar lebih encer, volumenya harus lebih besar."}]


func _isi_benar() -> void:
	if babak == 0:
		p_a1.isi(kunci_a[0])
		p_a2.isi(kunci_a[1])
		g_f.isi(ceilf(massa * H.G * LK[kunci_a[0]] / LB[kunci_a[1]] / 10.0) * 10.0)
	else:
		if p_kapal != null:
			p_kapal.isi(kunci_kapal)
		g_peti.isi(terbaik)


func _isi_salah() -> void:
	if babak == 0:
		p_a1.isi(3)
		p_a2.isi(0)
		g_f.isi(20)
	else:
		g_peti.isi(50)
