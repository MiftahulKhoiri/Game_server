extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Derek pelabuhan: tuas (tingkat 1), katrol takal (2), bidang miring bergesekan (3).

const YT := 548.0
const RAKA := {"baju": "2f7f9f", "celana": "3a4a58"}
const H_TUMPU := 0.5    # tinggi tumpuan tuas (m)
const GESEK := 0.12

var berat := 1200.0     # N
var tinggi := 0.7       # m, tinggi yang harus dicapai
var f_maks := 500.0     # tenaga terbesar pekerja (N)
var batang := 5.0       # panjang tuas (m)
var b_katrol := 40.0    # berat katrol bergerak (N)
var tali := 12.0        # tali yang tersedia (m)
var ruang := 8.0        # tempat mendatar untuk papan (m)
var kunci := {}
var g_x: Geser          # lengan beban / panjang papan
var g_n: Pilihan
var g_f: Geser
var w := 0.0
var maju := 0.0         # 0..1 kemajuan angkat
var kuat := false


static func info() -> Dictionary:
	return {"id": "tuas", "judul": "Derek Pelabuhan", "mapel": "ipa", "topik": "usaha_energi", "kelas": 8,
		"tujuan": "Mengangkat beban berat dengan gaya kecil memakai pesawat sederhana.",
		"cara": ["Lihat berat beban dan tenaga terbesar pekerja.", "Atur alatnya (tumpuan, katrol, atau papan) dan gaya yang dipakai.", "Angkat! Gaya kecil harus dibayar dengan gerak yang lebih jauh."],
		"konsep": "Pesawat sederhana memperkecil gaya, bukan usaha."}


# --- rumus (dicocokkan uji) ---

static func gaya_tuas(b: float, l_beban: float, l_kuasa: float) -> float:
	return b * l_beban / l_kuasa


## Ujung beban mulai di tanah, ujung kuasa berakhir di tanah.
static func naik_tuas(p: float, l_kuasa: float) -> float:
	return H_TUMPU * p / l_kuasa


static func gaya_katrol(b: float, bk: float, n: int) -> float:
	return (b + (bk if n > 1 else 0.0)) / n


static func gaya_miring(b: float, h: float, s: float) -> float:
	return b * (h / s + GESEK * sqrt(maxf(0.0, 1.0 - h * h / (s * s))))


func _perlu() -> float:
	if tingkat == 1:
		return gaya_tuas(berat, g_x.nilai, batang - g_x.nilai)
	if tingkat == 2:
		return gaya_katrol(berat, b_katrol, g_n.idx + 1)
	return gaya_miring(berat, tinggi, maxf(g_x.nilai, tinggi + 0.01))


func _siapkan() -> void:
	penutur = {"nama": "Pak Samudra", "gaya": {"baju": "e0694a", "kulit": "9c6844", "topi": "f2b33d", "kumis": true}}
	if tingkat == 1:
		batang = rng.randi_range(8, 12) * 0.5
		var lb := snappedf(batang * rng.randf_range(0.2, 0.4), 0.1)
		berat = rng.randi_range(9, 20) * 100.0
		tinggi = floorf(naik_tuas(batang, batang - lb) * 100.0) / 100.0
		var f := gaya_tuas(berat, lb, batang - lb)
		f_maks = ceilf(f * 1.06 / 10.0) * 10.0
		kunci = {"x": lb, "f": ceilf(f / 5.0) * 5.0}
		masalah = "Mesin derek mogok, padahal peti ini menghalangi jalur perahu. Kami cuma punya balok kayu dan sebuah gentong untuk tumpuan. Raka mau menekan sekuat tenaga, tapi tumpuannya harus kamu yang taruh."
		tugas = "Angkat peti %s N setinggi minimal %s m. Tenaga Raka paling besar %s N." % [G.angka(berat), G.angka(tinggi, 2), G.angka(f_maks)]
		petunjuk = [
			"Tuas seimbang kalau gaya × lengan kuasa = berat × lengan beban. Lengan diukur dari tumpuan.",
			"Makin dekat tumpuan ke peti, makin ringan menekannya, tetapi peti hanya naik sedikit. Cari letak di antaranya.",
			"Coba lengan beban sekitar %s m. Gaya = %s × lengan beban : lengan kuasa." % [G.angka(lb), G.angka(berat)]]
	elif tingkat == 2:
		var n := rng.randi_range(2, 5)
		berat = rng.randi_range(8, 20) * 100.0
		b_katrol = rng.randi_range(2, 6) * 10.0
		tinggi = rng.randi_range(4, 7) * 0.5
		var f2 := gaya_katrol(berat, b_katrol, n)
		f_maks = ceilf(f2 * 1.05 / 10.0) * 10.0
		tali = n * tinggi + 1.0
		kunci = {"n": n - 1, "f": ceilf(f2 / 5.0) * 5.0}
		masalah = "Muatan perahu harus naik ke dermaga sebelum air surut. Ada tiang, tali, dan sekotak katrol tua. Makin banyak katrol makin ringan, tapi talinya terbatas. Pasang secukupnya!"
		tugas = "Naikkan peti %s N setinggi %s m. Tenaga maks. %s N, tali yang bisa ditarik %s m." % [G.angka(berat), G.angka(tinggi), G.angka(f_maks), G.angka(tali)]
		petunjuk = [
			"Hitung berapa ruas tali yang menahan peti. Bebannya terbagi rata ke semua ruas itu.",
			"Dengan n ruas tali, gaya = (%s + %s) : n, tetapi tali yang ditarik = n × %s m." % [G.angka(berat), G.angka(b_katrol), G.angka(tinggi)],
			"%d ruas butuh menarik %s m tali. Cocokkan dengan %s m yang tersedia." % [n, G.angka(n * tinggi), G.angka(tali)]]
	else:
		tinggi = rng.randi_range(2, 5) * 0.5
		berat = rng.randi_range(9, 20) * 100.0
		var s := ceilf(tinggi * rng.randf_range(2.6, 4.2) * 5.0) / 5.0
		var f3 := gaya_miring(berat, tinggi, s)
		f_maks = ceilf(f3 * 1.04 / 10.0) * 10.0
		ruang = ceilf(sqrt(s * s - tinggi * tinggi) * 10.0 + 2.0) / 10.0
		kunci = {"x": s, "f": ceilf(f3 / 5.0) * 5.0}
		masalah = "Es untuk ikan harus masuk ke bak truk sebelum mencair. Papan landai membuatnya ringan, tapi dermaga ini sempit. Dan ingat, papannya kasar: gesekan ikut melawan!"
		tugas = "Dorong peti %s N ke bak setinggi %s m. Tenaga maks. %s N, ruang mendatar %s m." % [G.angka(berat), G.angka(tinggi), G.angka(f_maks), G.angka(ruang)]
		petunjuk = [
			"Papan yang lebih panjang lebih landai, jadi gaya dorongnya lebih kecil. Tetapi papannya harus muat di dermaga.",
			"Tanpa gesekan, gaya = berat × tinggi : panjang papan. Di sini tambahkan gesekan sekitar %s%% dari berat." % G.angka(GESEK * 100),
			"Coba papan sekitar %s m, lalu cari gaya terkecil yang masih menggerakkan peti." % G.angka(s)]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	g_x = null
	g_n = null
	if tingkat == 1:
		g_x = geser(p, "Lengan beban", 0.6, batang - 0.6, 0.1, batang * 0.5, "m")
	elif tingkat == 2:
		g_n = pilihan(p, "Ruas tali penahan", ["1", "2", "3", "4", "5", "6"], 0, Callable(), 6)
	else:
		g_x = geser(p, "Panjang papan", ceilf(tinggi * 11.0) / 10.0, 14, 0.1, tinggi * 1.6, "m")
	g_f = geser(p, "Gaya Raka", 0, f_maks, 5, minf(100, f_maks), "N")
	var b := [["Berat peti", G.angka(berat) + " N"]]
	if tingkat == 1:
		b.append(["Panjang tuas", G.angka(batang) + " m"])
	elif tingkat == 2:
		b.append_array([["Berat katrol", G.angka(b_katrol) + " N"], ["Tinggi angkat", G.angka(tinggi) + " m"]])
	else:
		b.append_array([["Tinggi bak", G.angka(tinggi) + " m"], ["Koefisien gesek", G.angka(GESEK, 2)]])
	p.add_child(tabel([], b))


func _siap_lagi() -> void:
	w = 0.0
	maju = 0.0


func _mulai_jalan() -> void:
	w = 0.0
	maju = 0.0
	kuat = g_f.nilai >= _perlu() - 0.01


func _batas_maju() -> float:
	if tingkat == 2:
		return minf(1.0, tali / ((g_n.idx + 1) * tinggi))
	return 1.0


func _langkah(dt: float) -> void:
	w += dt
	if not kuat:
		maju = 0.035 * absf(sin(w * 9.0)) * (g_f.nilai / maxf(_perlu(), 1.0))
		if w > 1.8:
			maju = 0.0
			_nilai()
		return
	if tingkat == 3 and sqrt(g_x.nilai * g_x.nilai - tinggi * tinggi) > ruang + 0.001:
		if w > 1.4:
			_nilai()
		return
	maju = minf(_batas_maju(), smoothstep(0.0, 1.0, (w - 0.3) / 3.2))
	if w > 4.0:
		_nilai()


func _nilai() -> void:
	var perlu := _perlu()
	var d := [["Gaya Raka", G.angka(g_f.nilai) + " N"], ["Berat beban", G.angka(berat) + " N"]]
	var hemat := g_f.nilai <= perlu * 1.08 + 5.0
	if tingkat == 3 and sqrt(g_x.nilai * g_x.nilai - tinggi * tinggi) > ruang + 0.001:
		gagal("Papannya menjorok ke laut. Butuh %s m mendatar, tempatnya cuma %s m." % [G.angka(sqrt(g_x.nilai * g_x.nilai - tinggi * tinggi)), G.angka(ruang)], d)
		return
	if not kuat:
		var s: String = ["Peti cuma bergoyang. Momen Raka kalah oleh momen peti. Geser tumpuan mendekati peti, atau tambah gayanya.", "Tali menegang, tapi peti tidak naik. Tambah gaya, atau bagi bebannya ke lebih banyak ruas tali.", "Peti merosot kembali. Papannya terlalu curam untuk gaya sebesar itu."][tingkat - 1]
		gagal(s, d)
		return
	var usaha := 0.0
	if tingkat == 1:
		var naik := naik_tuas(batang, batang - g_x.nilai)
		d.append(["Peti naik", G.angka(naik, 2) + " m"])
		if naik < tinggi - 0.005:
			gagal("Ringan sekali, tapi peti hanya naik %s m. Perlu %s m. Geser tumpuan sedikit menjauhi peti." % [G.angka(naik, 2), G.angka(tinggi, 2)], d)
			return
		usaha = g_f.nilai * H_TUMPU * batang / g_x.nilai
	elif tingkat == 2:
		var tarik := (g_n.idx + 1) * tinggi
		d.append(["Tali ditarik", G.angka(minf(tarik, tali)) + " m"])
		if tarik > tali + 0.001:
			gagal("Talinya habis! %d ruas perlu tarikan %s m, yang ada %s m. Peti menggantung di tengah jalan." % [g_n.idx + 1, G.angka(tarik), G.angka(tali)], d)
			return
		usaha = g_f.nilai * tarik
	else:
		usaha = g_f.nilai * g_x.nilai
	d.append(["Usaha Raka", G.angka(usaha, 0) + " J"])
	berhasil(3 if hemat else 2, "Terangkat! " + ("Gaya yang dipakai pas, tidak terbuang." if hemat else "Raka masih memakai gaya berlebih. Bisa lebih hemat?"), d)


# --- gambar ---

func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 430, "siang")
	G.matahari(c, Vector2(L * 0.12, 96), 28)
	G.gunung(c, L, 424, 90, Color("7fb0c2"), 6.0)
	# derek & gudang jauh
	for i in 3:
		var x := L * (0.16 + i * 0.3)
		G.garis(c, Vector2(x, 424), Vector2(x, 270), Color("c98a4a"), 7)
		G.garis(c, Vector2(x - 50, 288), Vector2(x + 104, 270), Color("c98a4a"), 6)
		G.garis(c, Vector2(x, 246), Vector2(x + 100, 271), Color("9a6a3a"), 2)
		G.garis(c, Vector2(x, 270), Vector2(x, 244), Color("c98a4a"), 5)
	for i in 5:
		G.kotak(c, Rect2(L * 0.5 + i * 66, 392, 62, 32), 2, [Color("c9583f"), Color("4a86a8"), Color("d9a43a"), Color("5a9a72"), Color("8a6aa0")][i])
		for j in 5:
			c.draw_line(Vector2(L * 0.5 + i * 66 + 8 + j * 11, 396), Vector2(L * 0.5 + i * 66 + 8 + j * 11, 420), Color(0, 0, 0, 0.16), 2)


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 3, 46)
	G.laut(c, Rect2(-10, 426, L + 20, 240), t, Color("3a9fba"), Color("0f4d6e"), 3.0)
	G.riak(c, Rect2(0, 440, L, 90), t, 16)
	if tingkat == 1:
		_dermaga(c, -10, L + 10)
		_adegan_tuas(c)
	elif tingkat == 2:
		_adegan_katrol(c)
	else:
		_adegan_miring(c)


func _dermaga(c: CanvasItem, a: float, b: float) -> void:
	for i in int((b - a) / 110) + 1:
		G.gradasi_x(c, Rect2(a + 24 + i * 110, YT + 20, 24, 110), Color("6b4a30"), Color("4a3220"))
	G.gradasi(c, Rect2(a, YT, b - a, 26), Color("b98a58"), Color("8d6339"))
	for i in int((b - a) / 44) + 1:
		if a + i * 44 < b:
			c.draw_line(Vector2(a + i * 44, YT), Vector2(a + i * 44, YT + 26), Color("6b4a30"), 2)
	c.draw_line(Vector2(a, YT), Vector2(b, YT), Color("d9b07a"), 3, true)


func _peti(c: CanvasItem, p: Vector2, s := 78.0, putar := 0.0) -> void:
	c.draw_set_transform(p, putar)
	G.kotak(c, Rect2(-s * 0.5, -s, s, s), 4, Color("c08a4e"), Color("7a5230"), 4)
	for i in 3:
		c.draw_line(Vector2(-s * 0.5 + 4, -s + s * (i + 1) / 4.0), Vector2(s * 0.5 - 4, -s + s * (i + 1) / 4.0), Color("8f6238"), 2, true)
	G.garis(c, Vector2(-s * 0.42, -s * 0.08), Vector2(s * 0.42, -s * 0.92), Color("7a5230"), 6)
	G.label(c, Vector2(0, -s * 0.5), G.angka(berat) + " N", 20)
	c.draw_set_transform(Vector2.ZERO)


func _adegan_tuas(c: CanvasItem) -> void:
	var s := minf((L - 250.0) / batang, 118.0)
	var lb: float = g_x.nilai if g_x != null else batang * 0.5
	var lk := batang - lb
	var tp := Vector2(L * 0.5 - batang * s * 0.5 - 20 + lb * s, YT - H_TUMPU * s)
	var a0 := asin(clampf(H_TUMPU / lb, 0, 0.95))
	var a1 := -asin(clampf(H_TUMPU / lk, 0, 0.95))
	var a := lerpf(a0, a1, maju)   # sudut positif: ujung beban (kiri) turun
	var arah := Vector2(cos(a), -sin(a))
	var ub := tp - arah * lb * s
	var uk := tp + arah * lk * s
	# tanda tinggi target
	var yt := YT - tinggi * s
	G.putus(c, Vector2(ub.x - 90, yt), Vector2(ub.x + 90, yt), DAUN, 3)
	G.label(c, Vector2(maxf(ub.x - 40, 92), yt - 24 - (78 if maju > 0.5 else 0)), "naik min. %s m" % G.angka(tinggi, 2), 20, Color("a6ecc9"))
	# gentong tumpuan
	G.bayang(c, Vector2(tp.x, YT), 40)
	G.poli(c, PackedVector2Array([Vector2(tp.x - 9, tp.y + 4), Vector2(tp.x + 9, tp.y + 4), Vector2(tp.x + 34, YT), Vector2(tp.x - 34, YT)]), Color("4a86a8"))
	G.poli(c, PackedVector2Array([Vector2(tp.x - 4, tp.y + 10), Vector2(tp.x + 2, tp.y + 10), Vector2(tp.x - 6, YT - 4), Vector2(tp.x - 22, YT - 4)]), Color("7ab2cf"))
	# balok
	var n := Vector2(-arah.y, arah.x) * 7
	G.poli(c, PackedVector2Array([ub - arah * 30 - n, uk + arah * 14 - n, uk + arah * 14 + n, ub - arah * 30 + n]), Color("9a6a3f"))
	G.garis(c, ub - arah * 30 - n * 0.5, uk + arah * 14 - n * 0.5, Color("c79358"), 3)
	G.bulat(c, tp, 7, Color("2b3a42"))
	_peti(c, ub - Vector2(-n.x, absf(n.y)), 84, -a)
	var tekan := fase == "jalan"
	# tali penarik di ujung tuas agar terjangkau
	var tgn := Vector2(uk.x + 8, maxf(minf(uk.y + 20, YT - 20), YT - 82))
	G.garis(c, uk, tgn + Vector2(0, 26), Color("efe6d0"), 5)
	G.orang(c, Vector2(uk.x + 34, YT), 1.05, RAKA, t, {"dorong": true, "arah": -1} if tekan else {"angkat": lulus and fase == "akibat", "arah": -1})
	var f: float = g_f.nilai if g_f != null else 0.0
	if f > 0:
		G.panah(c, uk + Vector2(0, -30 - f / f_maks * 90), uk + Vector2(0, -12), KUNYIT, 9)
		G.label(c, uk + Vector2(0, -54 - f / f_maks * 90), G.angka(f) + " N", 22, KUNYIT)
	G.ukuran(c, Vector2(ub.x, YT + 50), Vector2(tp.x, YT + 50), "%s m" % G.angka(lb))
	G.ukuran(c, Vector2(tp.x, YT + 50), Vector2(uk.x, YT + 50), "%s m" % G.angka(lk))
	G.label(c, Vector2(tp.x, YT + 86), "lengan beban | lengan kuasa", 20, REDUP)


func _adegan_katrol(c: CanvasItem) -> void:
	var s := 72.0
	var xt := L * 0.5
	var n := g_n.idx + 1 if g_n != null else 1
	_dermaga(c, xt + 110, L + 10)
	# perahu & peti di bawah: dasar peti = garis geladak
	var yb := YT + 22.0
	G.perahu(c, Vector2(xt - 6, G.ombak(xt, yb + 12, t, 3)), 1.7, sin(t) * 0.015, Color("c9583f"))
	var naik := maju * tinggi * s
	var yp := yb - 8.0 - naik
	var yt := yb - 8.0 - tinggi * s
	# tiang derek
	G.gradasi_x(c, Rect2(xt + 136, 96, 22, YT - 96), Color("e0a23a"), Color("a8742a"))
	G.garis(c, Vector2(xt + 150, 108), Vector2(xt - 110, 108), Color("d99a35"), 16)
	G.garis(c, Vector2(xt + 146, 190), Vector2(xt + 40, 112), Color("a8742a"), 9)
	# katrol tetap (atas) & bergerak (bawah)
	var na := int(n / 2.0) + 1 if n > 1 else 1
	var ya := 148.0
	var yk := yp - 116.0
	var lebar := 26.0
	for i in n:
		var x := xt + (i - (n - 1) * 0.5) * lebar
		G.garis(c, Vector2(x, ya), Vector2(x, yk if n > 1 else yp - 80), Color("efe6d0"), 4)
		G.garis(c, Vector2(x + 1.5, ya), Vector2(x + 1.5, yk if n > 1 else yp - 80), Color("b9a988"), 1.5)
	G.kotak(c, Rect2(xt - (n * lebar) * 0.5 - 8, ya - 32, n * lebar + 16, 16), 6, Color("37474f"))
	for i in na:
		_roda(c, Vector2(xt + (i - (na - 1) * 0.5) * lebar * 1.7, ya), 17, maju * n * 6)
	if n > 1:
		var nb := maxi(1, int(n / 2.0))
		G.kotak(c, Rect2(xt - (n * lebar) * 0.5 - 8, yk + 14, n * lebar + 16, 14), 6, Color("37474f"))
		for i in nb:
			_roda(c, Vector2(xt + (i - (nb - 1) * 0.5) * lebar * 1.7, yk), 16, -maju * n * 6)
		G.garis(c, Vector2(xt, yk + 26), Vector2(xt, yp - 78), Color("37474f"), 5)
	_peti(c, Vector2(xt, yp), 80)
	# target
	G.putus(c, Vector2(xt - 170, yt), Vector2(xt + 120, yt), DAUN, 3)
	G.label(c, Vector2(xt - 210, yt), "naik %s m" % G.angka(tinggi), 20, Color("a6ecc9"))
	# tali ke Raka
	var pr := Vector2(xt + 250, YT)
	var tg := pr + Vector2(-26, -84 + sin(maju * 30) * 8)
	G.garis(c, Vector2(xt + (n * lebar) * 0.5 + 4, ya - 8), tg, Color("efe6d0"), 4)
	G.orang(c, pr, 1.05, RAKA, t, {"dorong": true, "arah": -1} if fase == "jalan" else {"angkat": lulus and fase == "akibat", "arah": -1})
	for i in 1 + int(maju * n):
		G.jalur(c, G.titik_elips(pr + Vector2(70, -4 - i * 7), 26, 8), Color("d9cba8") if i % 2 == 0 else Color("efe6d0"), 5)
	var f: float = g_f.nilai if g_f != null else 0.0
	if f > 0:
		var u := (tg - Vector2(xt + 60, ya)).normalized()
		G.panah(c, tg + u * 4, tg + u * (24 + f / f_maks * 50), KUNYIT, 8)
	G.label(c, pr + Vector2(20, -172), "tarik %s N" % G.angka(f), 22, KUNYIT)
	G.label(c, pr + Vector2(20, 54), "tali ditarik %s m" % G.angka(maju * n * tinggi), 20)
	G.label(c, Vector2(xt - n * lebar * 0.5 - 40, 150), "%d ruas tali menahan peti" % n, 20, G.PUTIH, Color(LATAR, 0.88), 2)


func _roda(c: CanvasItem, p: Vector2, r: float, a: float) -> void:
	G.bulat(c, p, r, Color("8a5c33"))
	G.bulat(c, p, r - 4, Color("d9a45c"))
	for i in 3:
		var u := Vector2(r - 5, 0).rotated(a + i * PI / 3)
		G.garis(c, p - u, p + u, Color("8a5c33"), 2.5)
	G.bulat(c, p, 4, Color("37474f"))


func _adegan_miring(c: CanvasItem) -> void:
	var s := minf((L - 330.0) / maxf(ruang, 2.0), 100.0)
	var xb := L - 190.0
	var pj: float = g_x.nilai if g_x != null else tinggi * 1.6
	var dt2 := sqrt(maxf(0.0, pj * pj - tinggi * tinggi))
	var tepi := xb - ruang * s
	_dermaga(c, tepi - 70, L + 10)
	# batas ruang
	G.ukuran(c, Vector2(tepi, YT + 48), Vector2(xb, YT + 48), "ruang %s m" % G.angka(ruang))
	G.garis(c, Vector2(tepi, YT - 24), Vector2(tepi, YT), BATA, 5)
	# truk
	var yk := YT - tinggi * s
	for x in [xb + 40, xb + 150]:
		G.bulat(c, Vector2(x, YT - 20), 20, Color("23292c"))
		G.bulat(c, Vector2(x, YT - 20), 9, Color("9aa7ad"))
	G.gradasi(c, Rect2(xb, yk, 210, maxf(14, YT - 26 - yk)), Color("4fb286"), Color("2f7a5b"))
	G.kotak(c, Rect2(xb, yk - 6, 210, 10), 3, Color("d7e4dc"))
	for i in 5:
		G.garis(c, Vector2(xb + 104 + i * 24, yk - 6), Vector2(xb + 104 + i * 24, yk - 60), Color("2f7a5b"), 5)
	G.garis(c, Vector2(xb + 96, yk - 60), Vector2(L + 10, yk - 60), Color("2f7a5b"), 6)
	# papan
	var bawah := Vector2(xb - dt2 * s, YT)
	var atas := Vector2(xb, yk - 4)
	var u := (atas - bawah).normalized()
	var n := Vector2(u.y, -u.x)
	G.poli(c, PackedVector2Array([bawah, atas, atas - n * 13, bawah + u * 10 - n * 4]), Color("b98a58"))
	G.garis(c, bawah, atas, Color("e0ba84"), 4)
	G.label(c, (bawah + atas) * 0.5 - n * 34 + Vector2(20, 6), "papan %s m" % G.angka(pj), 20)
	G.ukuran(c, Vector2(xb + 60, YT), Vector2(xb + 60, yk), "%s m" % G.angka(tinggi))
	# peti & pendorong
	var pjg := bawah.distance_to(atas)
	var mulai_s := 46.0
	var q := bawah + u * lerpf(mulai_s, pjg + 44.0, maju)
	var sd := u.angle()
	if q.x > xb:
		q.y = yk - 6
		sd = 0.0
	_peti(c, q, 72, sd)
	var kaki := q - u * 74
	var dorong := fase == "jalan"
	if kaki.x < bawah.x:
		kaki.y = YT
	G.orang(c, kaki + Vector2(-10, 0), 0.98, RAKA, t, {"dorong": true, "jalan": maju * 26} if dorong or fase == "atur" else {"angkat": lulus})
	var f: float = g_f.nilai if g_f != null else 0.0
	var pt := q + n * 92
	if f > 0 and maju < 0.8:
		G.panah(c, pt - u * 30, pt - u * 30 + u * (30 + f / f_maks * 70), KUNYIT, 8)
		G.label(c, pt - u * 30 + Vector2(-30, -52), "dorong %s N" % G.angka(f), 22, KUNYIT)


func _konsep() -> String:
	var s := ""
	var f := _perlu()
	if tingkat == 1:
		s = "Tuas seimbang bila momen kedua sisi sama:\n[color=#f2b33d]F × lengan kuasa = berat × lengan beban[/color]\n[color=#f2b33d]F = %s × %s : %s = %s N[/color]\nKeuntungan mekanisnya %s kali. Tetapi ujung yang ditekan Raka bergerak %s kali lebih jauh daripada peti." % [G.angka(berat), G.angka(g_x.nilai), G.angka(batang - g_x.nilai), G.angka(f, 0), G.angka(berat / f), G.angka((batang - g_x.nilai) / g_x.nilai)]
	elif tingkat == 2:
		var n := g_n.idx + 1
		s = "Beban digantung oleh %d ruas tali, jadi setiap ruas menahan sebagian:\n[color=#f2b33d]F = (%s + %s) : %d = %s N[/color]\nSupaya peti naik %s m, setiap ruas harus memendek %s m, sehingga tali yang ditarik [color=#f2b33d]%d × %s = %s m[/color]." % [n, G.angka(berat), G.angka(b_katrol if n > 1 else 0.0), n, G.angka(f, 0), G.angka(tinggi), G.angka(tinggi), n, G.angka(tinggi), G.angka(n * tinggi)]
	else:
		s = "Di bidang miring, hanya sebagian berat yang harus dilawan, ditambah gesekan:\n[color=#f2b33d]F = berat × tinggi : panjang + gesekan[/color]\n[color=#f2b33d]F = %s × %s : %s + %s = %s N[/color]\nTanpa papan, Raka harus mengangkat %s N sekaligus." % [G.angka(berat), G.angka(tinggi), G.angka(g_x.nilai), G.angka(f - berat * tinggi / g_x.nilai, 0), G.angka(f, 0), G.angka(berat)]
	return s + "\nIngat: [color=#f2b33d]usaha = gaya × perpindahan[/color]. Gaya mengecil, jaraknya membesar, jadi usahanya tidak pernah berkurang.\n[color=#a9c0c6]Penyederhanaan: %s[/color]" % ["berat balok dan gesekan di tumpuan diabaikan.", "gesekan katrol dan berat tali diabaikan.", "gesekan dianggap sebanding dengan gaya tekan pada papan, kelajuan tetap."][tingkat - 1]


func _cek() -> Array:
	var b := rng.randi_range(3, 8) * 100
	var n := rng.randi_range(2, 5)
	return [
		{"q": "Batu %d N berjarak 1 m dari tumpuan. Kamu menekan pada jarak %d m di sisi lain. Berapa gaya terkecil agar seimbang?" % [b, n], "pilihan": ["%s N" % G.angka(float(b) / n), "%d N" % (b * n), "%d N" % b], "benar": 0, "jelas": "F × %d = %d × 1, jadi F = %s N." % [n, b, G.angka(float(b) / n)]},
		{"q": "Pesawat sederhana membuat gaya yang diperlukan lebih kecil. Apa yang menjadi gantinya?", "pilihan": ["Jarak geraknya lebih jauh", "Berat bebannya berkurang", "Usahanya menjadi nol"], "benar": 0, "jelas": "Usaha minimal tetap sama, jadi gaya yang kecil harus bekerja sepanjang jarak yang lebih jauh."}]


func _isi_benar() -> void:
	if g_x != null:
		g_x.isi(kunci.x)
	if g_n != null:
		g_n.isi(kunci.n)
	g_f.isi(kunci.f)


func _isi_salah() -> void:
	_isi_benar()
	if tingkat == 2:
		g_n.isi(0)
	elif tingkat == 1:
		g_x.isi(batang * 0.5)
	else:
		g_x.isi(tinggi * 1.3)
