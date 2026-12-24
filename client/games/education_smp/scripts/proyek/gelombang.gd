extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Sonar Teluk Biru: s = v·t/2, panjang gelombang = v/f, jangkauan; memetakan dasar laut untuk robot selam.

const YA := 150.0       # permukaan air di pentas
const YB := 640.0
const FREK := [5.0, 15.0, 50.0, 200.0]           # kHz
const JANGKAU := [2000.0, 1000.0, 300.0, 100.0]  # m (disederhanakan)
const HURUF := ["A", "B", "C", "D", "E"]

var n := 3
var dalam: Array = []
var v := 1500.0
var maks := 160.0
var acuan := 0.0        # kedalaman tiang acuan (tingkat 3)
var benda := 0.0        # ukuran benda yang dicari (m), tingkat 2-3
var letak_benda := 0
var tanda: Array = []   # kedalaman buatan pemain
var terukur: Array = []
var pilih := 0
var p_titik: Pilihan
var g_d: Geser
var p_f: Pilihan
var ping := {}          # {i, u, ok}
var x_kapal := 0.0
var seret := false
var w := 0.0
var robot := Vector2.ZERO
var tampak := 0.0


static func info() -> Dictionary:
	return {"id": "gelombang", "judul": "Mata Sonar", "mapel": "ipa", "topik": "gelombang_cahaya", "kelas": 8,
		"tujuan": "Memetakan dasar laut memakai waktu gema dan cepat rambat bunyi.",
		"cara": ["Pilih titik, lalu kirim ping. Catat lama gemanya.", "Hitung kedalaman: bunyi pergi dan pulang, jadi dibagi dua.", "Pasang tanda kedalaman (seret atau geser), lalu turunkan robot."],
		"konsep": "Kedalaman = cepat rambat × waktu gema : 2."}


static func waktu_gema(kedalaman: float, cepat: float) -> float:
	return 2.0 * kedalaman / cepat


static func panjang_gel(cepat: float, khz: float) -> float:
	return cepat / (khz * 1000.0)


func _siapkan() -> void:
	penutur = {"nama": "Bang Togar", "gaya": {"baju": "2b4a63", "kulit": "9c6844", "rambut": "231a17", "kumis": true}}
	n = 2 + tingkat
	v = 1500.0 if tingkat < 3 else [1450.0, 1480.0, 1520.0, 1540.0][rng.randi() % 4]
	benda = 0.0
	maks = 160.0
	var kecil := tingkat > 1 and rng.randf() < 0.4
	var bts := 6 if kecil else 9
	dalam = []
	for i in n:
		var d := rng.randi_range(2, bts) * 15.0 if tingkat < 3 else float(rng.randi_range(12, 47 if kecil else 74) * 2)
		if i > 0 and absf(d - dalam[i - 1]) < 14.0:
			d = d + 30.0 if d < 60.0 else d - 30.0
		dalam.append(d)
	if tingkat > 1:
		benda = 0.02 if kecil else [0.05, 0.2][rng.randi() % 2]
		letak_benda = rng.randi_range(1, n - 1)
	acuan = float(rng.randi_range(14, 30) * 2)
	pilih = 0
	x_kapal = 0.0
	ping = {}
	tanda = []
	terukur = []
	for i in n:
		tanda.append(20.0)
		terukur.append(false)
	masalah = "Lampu mercusuar jatuh ke laut waktu badai. Robot selam kita bisa mencarinya, tapi kamera robot buta di air keruh. Kita harus memberinya peta dasar laut dulu, memakai bunyi!"
	tugas = "Tentukan kedalaman titik A sampai %s (selisih paling jauh 4 m). Cepat rambat bunyi di air laut 1.500 m/s." % HURUF[n - 1]
	petunjuk = [
		"Ping merambat turun, memantul, lalu naik lagi. Waktu yang tercatat adalah waktu pergi DAN pulang.",
		"Kedalaman = cepat rambat × waktu : 2.",
		"Titik A: %s × %s : 2 = ... Lakukan hal yang sama untuk titik lain." % [G.angka(v), G.angka(waktu_gema(dalam[0], v), 4)]]
	if tingkat > 1:
		masalah = "Yang jatuh sekarang lebih kecil: %s. Bunyi bernada rendah menembus jauh, tapi gelombangnya terlalu panjang untuk melihat benda kecil. Pilih frekuensinya, lalu petakan dasarnya." % ("lensa lampu, sekitar 2 cm" if benda < 0.03 else ("kotak lampu, sekitar 5 cm" if benda < 0.1 else "pelampung suar, sekitar 20 cm"))
		tugas = "Petakan titik A sampai %s (±4 m). Panjang gelombang tidak boleh lebih besar dari bendanya (%s cm)." % [HURUF[n - 1], G.angka(benda * 100)]
		petunjuk[2] = "Panjang gelombang = %s : frekuensi. 15 kHz memberi sekitar 10 cm, 50 kHz sekitar 3 cm, 200 kHz kurang dari 1 cm. Tetapi makin tinggi frekuensinya, makin pendek jangkauannya." % G.angka(v)
	if tingkat == 3:
		tugas += " Cepat rambat hari ini belum diketahui."
		petunjuk[1] = "Pakai tiang acuan dulu: v = 2 × %s : %s. Setelah itu kedalaman = v × waktu : 2." % [G.angka(acuan), G.angka(waktu_gema(acuan, v), 4)]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	p_f = null
	if tingkat == 3:
		p.add_child(teks_l("Acuan: tiang sedalam %s m, gemanya %s s." % [G.angka(acuan), G.angka(waktu_gema(acuan, v), 4)], 20, KUNYIT))
	if tingkat > 1:
		p_f = pilihan(p, "Frekuensi (kHz)", ["5", "15", "50", "200"], 0, _ganti_f, 4)
	p_titik = pilihan(p, "Titik", HURUF.slice(0, n), 0, _ganti_titik, 5)
	var b := tombol("Kirim ping", _kirim, "daun")
	b.name = "Ping"
	p.add_child(b)
	g_d = geser(p, "Kedalaman titik A", 0, 160, 5 if tingkat < 3 else 2, 20, "m", func(x: float) -> void: tanda[pilih] = x)


func _ganti_f(_i: int) -> void:
	for i in n:
		terukur[i] = false


func _ganti_titik(i: int) -> void:
	pilih = i
	(g_d.get_child(0).get_child(0) as Label).text = "Kedalaman titik %s" % HURUF[i]
	g_d.isi(tanda[i])


func _frek() -> int:
	return p_f.idx if p_f != null else 1


func _kirim() -> void:
	if fase != "atur" or not ping.is_empty():
		return
	sfx("geser")
	ping = {"i": pilih, "u": 0.0, "ok": dalam[pilih] <= JANGKAU[_frek()]}
	if uji_cepat:
		_ping_tiba()


func _ping_tiba() -> void:
	if ping.ok:
		terukur[ping.i] = true
		sfx("klik")
	else:
		sfx("salah")
		pesan("Gemanya hilang. Dengan %s kHz jangkauannya cuma sekitar %s m. Titik %s lebih dalam dari itu." % [G.angka(FREK[_frek()]), G.angka(JANGKAU[_frek()]), HURUF[ping.i]], BATA)
	ping = {}


func _process(dt: float) -> void:
	super._process(dt)
	if fase != "atur":
		return
	x_kapal = lerpf(x_kapal, float(pilih), minf(1.0, dt * 5.0))
	if not ping.is_empty():
		ping.u += dt / 1.8
		if ping.u >= 1.0:
			_ping_tiba()


func _boleh_jalan() -> String:
	for i in n:
		if not terukur[i]:
			return "Titik %s belum terukur. Kirim ping dulu ke sana." % HURUF[i]
	return ""


func _siap_lagi() -> void:
	w = 0.0
	tampak = 0.0


func _mulai_jalan() -> void:
	w = 0.0
	tampak = 0.0
	robot = Vector2(0, 0)


## Kedalaman asli pada posisi pecahan x (0..n-1), halus antar titik.
func _dasar(x: float) -> float:
	var i := clampi(int(x), 0, n - 2)
	return lerpf(dalam[i], dalam[i + 1], smoothstep(0, 1, clampf(x - i, 0, 1)))


func _buatan(x: float) -> float:
	var i := clampi(int(x), 0, n - 2)
	return lerpf(tanda[i], tanda[i + 1], smoothstep(0, 1, clampf(x - i, 0, 1)))


func _langkah(dt: float) -> void:
	w += dt
	if w < 1.0:
		robot = Vector2(0, maxf(0, _buatan(0) - 5.0) * smoothstep(0, 1, w))
		return
	var x := (w - 1.0) / 1.25
	tampak = x
	robot = Vector2(minf(x, n - 1), maxf(0, _buatan(minf(x, n - 1)) - 5.0))
	if int(w * 60) % 14 == 0:
		percik(_px(robot.x, robot.y) + Vector2(-20, -10), "kilau", 1, Color(1, 1, 1, 0.6))
	# diperiksa saat melewati tiap titik ukur
	var i := int(minf(x, n - 1) + 0.0001)
	if absf(tanda[i] - dalam[i]) > 4.01 and x >= i:
		var d := [["Titik %s menurutmu" % HURUF[i], G.angka(tanda[i]) + " m"], ["Waktu gema", G.angka(waktu_gema(dalam[i], v), 4) + " s"]]
		if tanda[i] > dalam[i]:
			percik(_px(i, dalam[i]), "debu", 14)
			var dua := absf(tanda[i] - 2 * dalam[i]) < 9.0
			gagal("Buk! Robot menabrak dasar di titik %s. %s" % [HURUF[i], "Petamu dua kali terlalu dalam: waktu gema itu pergi dan pulang." if dua else "Petamu terlalu dalam."], d)
		else:
			gagal("Robot melayang terlalu tinggi di titik %s, kameranya tidak melihat apa-apa. Petamu terlalu dangkal." % HURUF[i], d)
		return
	if x >= n - 1 + 0.3:
		_nilai()


func _nilai() -> void:
	var beda := 0.0
	for i in n:
		beda = maxf(beda, absf(tanda[i] - dalam[i]))
	var d := [["Selisih terbesar", G.angka(beda) + " m"]]
	if benda > 0.0:
		var l := panjang_gel(v, FREK[_frek()])
		d.append(["Panjang gelombang", G.angka(l * 100, 1) + " cm"])
		d.append(["Ukuran benda", G.angka(benda * 100) + " cm"])
		if l > benda:
			gagal("Robot selamat, tetapi bendanya tidak terdeteksi. Gelombang %s cm melewati begitu saja benda sekecil itu. Naikkan frekuensinya." % G.angka(l * 100, 1), d)
			return
	berhasil(3 if beda <= 2.01 else 2, "Ketemu! Robot meluncur tepat di atas dasar laut dan membawa pulang barangnya.", d)


# --- pentas ---

func _px(x: float, d: float) -> Vector2:
	return Vector2(110.0 + x * (L - 220.0) / (n - 1), YA + 20 + d * (YB - YA - 40) / maks)


func _sentuh(jenis: String, pos: Vector2) -> void:
	if jenis == "lepas":
		seret = false
		return
	if jenis == "tekan":
		if pos.y < YA:
			return
		var i := clampi(roundi((pos.x - 110.0) * (n - 1) / (L - 220.0)), 0, n - 1)
		p_titik.isi(i)
		seret = true
	if seret:
		g_d.isi((pos.y - YA - 20) * maks / (YB - YA - 40))


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 170, "pagi")
	G.gunung(c, L, 152, 60, Color("86a9ba"), 3.0)
	G.gradasi(c, Rect2(-10, YA, L + 20, 510), Color("2f93b0"), Color("08283d"))


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 3, 26)
	G.laut(c, Rect2(-10, YA, L + 20, 60), t, Color(0.35, 0.72, 0.8, 0.8), Color(0.2, 0.55, 0.68, 0), 3.0)
	# berkas cahaya
	for i in 5:
		var x := L * (0.1 + i * 0.2) + sin(t * 0.3 + i) * 20
		c.draw_primitive(PackedVector2Array([Vector2(x, YA + 6), Vector2(x + 34, YA + 6), Vector2(x - 40, 470), Vector2(x - 120, 470)]), PackedColorArray([Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.1), Color(1, 1, 1, 0), Color(1, 1, 1, 0)]), PackedVector2Array())
	# skala kedalaman
	for i in 5:
		var d := i * 40.0
		var y := _px(0, d).y
		G.garis(c, Vector2(0, y), Vector2(L, y), Color(1, 1, 1, 0.09), 1.5)
		G.teks(c, Vector2(12, y - 12 if i == 4 else y + (14 if i == 0 else 0)), "%d m" % d, 20, Color(1, 1, 1, 0.65))
	# ikan
	for i in 6:
		var xf := fposmod(G.acak(i) * L + t * (14 + i * 4), L + 60) - 30
		var yf := 230.0 + G.acak(i + 3) * 170 + sin(t + i) * 6
		G.elips(c, Vector2(xf, yf), 11, 5, Color(1, 0.8, 0.5, 0.55))
		G.poli(c, PackedVector2Array([Vector2(xf - 10, yf), Vector2(xf - 19, yf - 6), Vector2(xf - 19, yf + 6)]), Color(1, 0.8, 0.5, 0.55))
	# dasar asli terungkap mengikuti robot
	var sampai := tampak + 0.25 if fase == "jalan" else (float(n) if fase in ["akibat", "konsep", "cek", "hasil"] and lulus else tampak + 0.25)
	if (fase != "atur" and fase != "buka") and w >= 1.0:
		var a := PackedVector2Array()
		var ws := PackedColorArray()
		var ujung := minf(sampai, n - 1 + 0.9)
		var x := -0.9
		while x < ujung + 0.001:
			a.append(_px(x, _dasar(clampf(x, 0, n - 1)) + sin(x * 23.0) * 1.0))
			ws.append(Color("c9a873"))
			x += 0.05
		var tepi := a.duplicate()
		a.append(Vector2(a[a.size() - 1].x, 700))
		a.append(Vector2(a[0].x, 700))
		ws.append(Color("4a3a2c"))
		ws.append(Color("4a3a2c"))
		G.poligrad(c, a, ws)
		G.jalur(c, tepi, Color("e8cc98"), 4)
		for i in 18:
			var xr := G.acak(i) * (n - 1)
			if xr < ujung:
				var q := _px(xr, _dasar(xr))
				if i % 3 == 0:
					for k in 3:
						G.jalur(c, G.kurva(q + Vector2(k * 7, 2), q + Vector2(k * 7 + sin(t + k) * 5, -16), q + Vector2(k * 7 + sin(t * 1.3 + k) * 9, -32 - k * 4), 8), Color("4f9a6a"), 4)
				elif i % 3 == 1:
					G.elips(c, q + Vector2(0, 2), 10, 6, Color("8f7a5e"))
		if benda > 0.0 or tingkat == 1:
			var q2 := _px(letak_benda if tingkat > 1 else n - 1, dalam[letak_benda if tingkat > 1 else n - 1])
			if (letak_benda if tingkat > 1 else n - 1) < ujung:
				G.kotak(c, Rect2(q2 + Vector2(-12, -20), Vector2(24, 20)), 5, KUNYIT, Color("7a5230"), 2)
				if lulus:
					G.cincin(c, q2 + Vector2(0, -10), 24 + sin(t * 4) * 4, Color(1, 0.9, 0.5, 0.8), 3)
	else:
		# kabut gelap di dasar
		G.gradasi(c, Rect2(-10, 470, L + 20, 200), Color(0.02, 0.1, 0.16, 0), Color(0.02, 0.1, 0.16, 0.9))
	# peta buatan pemain
	var pt := PackedVector2Array()
	for i in (n - 1) * 12 + 1:
		pt.append(_px(i / 12.0, _buatan(i / 12.0)))
	for i in range(0, pt.size() - 1, 2):
		G.garis(c, pt[i], pt[i + 1], KUNYIT, 3)
	for i in n:
		var q := _px(i, tanda[i])
		G.putus(c, _px(i, -4), q, Color(1, 1, 1, 0.28), 2)
		G.bulat(c, q, 15 if i == pilih and fase == "atur" else 11, KUNYIT)
		G.teks(c, q, HURUF[i], 20, G.TINTA, 1)
		if fase == "atur":
			G.label(c, q + Vector2(62 if i < n - 1 else -62, 0), "%s m" % G.angka(tanda[i]), 20, G.PUTIH if i != pilih else KUNYIT)
	# kapal
	var xk := x_kapal if fase == "atur" or fase == "buka" else float(n - 1)
	var pk := _px(xk, 0)
	pk.y = G.ombak(pk.x, YA + 2, t, 3)
	G.kotak(c, Rect2(pk + Vector2(-34, -44), Vector2(46, 30)), 5, Color("f3f6f4"))
	G.kotak(c, Rect2(pk + Vector2(-28, -38), Vector2(14, 12)), 2, LANGIT)
	G.kotak(c, Rect2(pk + Vector2(-10, -38), Vector2(14, 12)), 2, LANGIT)
	G.perahu(c, pk, 1.0, sin(t) * 0.02, Color("2f7f9f"))
	# waktu gema tiap titik
	for i in n:
		var ps := Vector2(clampf(_px(i, 0).x, 78, L - 78), 30)
		var s := "%s: %s" % [HURUF[i], G.angka(waktu_gema(dalam[i], v), 4) + " s" if terukur[i] else "..."]
		if not ping.is_empty() and ping.i == i:
			s = "%s: %s s" % [HURUF[i], G.angka(waktu_gema(dalam[i], v) * minf(1.0, ping.u), 4)]
		G.label(c, ps, s, 22, KUNYIT if i == pilih and fase == "atur" else G.PUTIH)
	# gelombang ping
	if not ping.is_empty():
		var x0 := _px(ping.i, 0).x
		var turun: bool = ping.u < 0.5
		var f: float = ping.u * 2 if turun else 2 - ping.u * 2
		var dy: float = f * dalam[ping.i]
		if not ping.ok:
			dy = ping.u * dalam[ping.i]
		var l: float = [26.0, 18.0, 11.0, 6.0][_frek()]
		for k in 5:
			var y2: float = _px(0, dy).y - k * l * (1 if turun else -1)
			if y2 < YA + 14:
				continue
			var al: float = (0.9 - k * 0.15) * (1.0 if ping.ok else maxf(0, 1 - ping.u * 1.8))
			var wr := Color(0.75, 1, 0.9, al) if turun else Color(1, 0.85, 0.45, al * 0.9)
			var lb := 18 + (y2 - YA) * 0.12
			G.jalur(c, G.kurva(Vector2(x0 - lb, y2 - (8 if turun else -8)), Vector2(x0, y2 + (8 if turun else -8)), Vector2(x0 + lb, y2 - (8 if turun else -8)), 12), wr, 4)
		G.label(c, Vector2(L * 0.5, 76), "waktu diperlambat", 20, REDUP)
	elif fase == "atur" and p_f != null:
		var lam := panjang_gel(v if tingkat < 3 else 1500.0, FREK[p_f.idx])
		G.label(c, Vector2(L * 0.5, 76), "panjang gelombang %s%s cm, jangkauan %s m" % ["" if tingkat < 3 else "kira-kira ", G.angka(lam * 100, 1), G.angka(JANGKAU[p_f.idx])], 20)
	# robot
	if fase == "jalan" or (fase != "atur" and fase != "buka" and w > 0):
		var r := _px(robot.x, robot.y) + Vector2(0, -12)
		G.garis(c, Vector2(r.x, YA + 8), r, Color(1, 1, 1, 0.25), 2)
		c.draw_primitive(PackedVector2Array([r + Vector2(0, 8), r + Vector2(44, 60), r + Vector2(-44, 60)]), PackedColorArray([Color(1, 0.95, 0.6, 0.5), Color(1, 0.95, 0.6, 0), Color(1, 0.95, 0.6, 0)]), PackedVector2Array())
		G.kotak(c, Rect2(r + Vector2(-26, -14), Vector2(52, 26)), 13, KUNYIT, Color("a8742a"), 2)
		G.bulat(c, r + Vector2(12, -1), 8, Color("23485a"))
		G.bulat(c, r + Vector2(14, -3), 3, Color.WHITE)
		G.garis(c, r + Vector2(-30, -8 + sin(t * 30) * 6), r + Vector2(-30, 8 - sin(t * 30) * 6), Color("d7e4dc"), 4)


func _konsep() -> String:
	var s := "Bunyi merambat turun, memantul di dasar, lalu kembali. Jarak yang ditempuh dua kali kedalaman, jadi:\n[color=#f2b33d]kedalaman = v × t : 2[/color]\n[color=#f2b33d]titik A = %s × %s : 2 = %s m[/color]\n" % [G.angka(v), G.angka(waktu_gema(dalam[0], v), 4), G.angka(dalam[0])]
	if tingkat == 3:
		s += "Cepat rambat berubah menurut suhu dan kadar garam. Karena itu sonar dikalibrasi dulu: v = 2 × %s : %s = %s m/s.\n" % [G.angka(acuan), G.angka(waktu_gema(acuan, v), 4), G.angka(v)]
	if tingkat > 1:
		s += "[color=#f2b33d]Panjang gelombang = v : frekuensi[/color]. Frekuensi tinggi berarti gelombang pendek, sehingga benda kecil terlihat, tetapi energinya cepat diserap air. Amplitudo menentukan kuat bunyi, bukan kecepatannya.\n"
	else:
		s += "Bunyi merambat lebih cepat di air (sekitar 1.500 m/s) daripada di udara (sekitar 340 m/s), karena partikel air lebih rapat dan sulit dimampatkan.\n"
	return s + "[color=#a9c0c6]Penyederhanaan: cepat rambat dianggap sama di semua kedalaman" + ("; angka jangkauan dibulatkan." if tingkat > 1 else ".") + "[/color]"


func _cek() -> Array:
	var ms := rng.randi_range(2, 6) * 0.2
	return [
		{"q": "Kapal mengirim bunyi (1.500 m/s) dan menerima gema setelah %s s. Berapa kedalaman lautnya?" % G.angka(ms), "pilihan": ["%s m" % G.angka(750 * ms), "%s m" % G.angka(1500 * ms), "%s m" % G.angka(3000 * ms)], "benar": 0, "jelas": "1.500 × %s = %s m adalah jarak pergi-pulang. Dibagi dua: %s m." % [G.angka(ms), G.angka(1500 * ms), G.angka(750 * ms)]},
		{"q": "Frekuensi bunyi dinaikkan dua kali, sedangkan cepat rambatnya tetap. Apa yang terjadi pada panjang gelombangnya?", "pilihan": ["Menjadi setengahnya", "Menjadi dua kali", "Tetap"], "benar": 0, "jelas": "Panjang gelombang = v : f. Pembaginya dua kali lebih besar, jadi hasilnya setengah."}]


func _isi_tanda(kali: float) -> void:
	if p_f != null:
		p_f.isi(3 if benda < 0.03 else (2 if benda < 0.1 else 1))
	for i in n:
		p_titik.isi(i)
		ping = {}
		_kirim()
		g_d.isi(dalam[i] * kali)


func _isi_benar() -> void:
	_isi_tanda(1.0)


## Kesalahan umum: lupa membagi dua.
func _isi_salah() -> void:
	_isi_tanda(2.0)
