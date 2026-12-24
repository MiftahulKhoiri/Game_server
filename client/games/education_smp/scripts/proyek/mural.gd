extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Mural Taman: susun translasi, refleksi, rotasi, dilatasi supaya gambar menempati bayangan sasaran.

const BX := 8
const BY := 6
## Bentuk tak simetris dalam satuan petak: [warna, titik-titik]. Titik acuan A dan B = dua titik pertama bagian pertama.
const BENTUK := {
	"burung": [["e0694a", [Vector2(-1.5, -0.5), Vector2(1, -0.5), Vector2(1.5, 0.5), Vector2(0.5, 1), Vector2(-0.5, 0.5)]], ["f2b33d", [Vector2(1.5, 0.5), Vector2(2, 0.5), Vector2(1.3, 0.1)]], ["b5402f", [Vector2(-0.5, 0.2), Vector2(0.7, 0.2), Vector2(-0.7, 1.5)]], ["f6d9a8", [Vector2(-1.5, -0.5), Vector2(1, -0.5), Vector2(0.2, -0.1), Vector2(-0.8, -0.1)]]],
	"perahu": [["2f7f9f", [Vector2(-1.5, 0), Vector2(1.5, 0), Vector2(1, -1), Vector2(-1, -1)]], ["f6efe0", [Vector2(0, 0.2), Vector2(0, 2), Vector2(1.3, 0.2)]], ["f2b33d", [Vector2(-0.2, 0.2), Vector2(-0.2, 1.4), Vector2(-1, 0.2)]]],
	"ikan": [["4fb286", [Vector2(-1, 0), Vector2(1.5, -0.2), Vector2(2, 0.4), Vector2(1, 1), Vector2(0, 0.9)]], ["2f7a5b", [Vector2(-1, 0), Vector2(-2, 1), Vector2(-1.7, -0.5)]], ["f2b33d", [Vector2(0, 0.9), Vector2(1, 1), Vector2(0, 1.6)]]],
	"daun": [["5fa845", [Vector2(-1, -1), Vector2(1, 0), Vector2(1.5, 1.5), Vector2(0, 1.2), Vector2(-0.9, 0.2)]], ["8fd06a", [Vector2(-1, -1), Vector2(0.4, 0.6), Vector2(1.5, 1.5), Vector2(0, 1.2), Vector2(-0.9, 0.2)]], ["7a5230", [Vector2(-1, -1), Vector2(-1.6, -1.5), Vector2(-1.4, -1.6), Vector2(-0.8, -1)]]]}
const JENIS := ["Translasi", "Refleksi", "Rotasi", "Dilatasi"]
const CERMIN := ["sumbu x", "sumbu y", "y = x"]
const PUTAR := [90, 180, 270]
const SKALA := [0.5, 2.0]

var bentuk := "burung"
var awal := Transform2D.IDENTITY
var sasaran := Transform2D.IDENTITY
var kunci: Array = []
var langkah2: Array = []     # [{j, a, b}] buatan pemain
var maks_langkah := 2
var p_j: Pilihan
var g_a: Geser
var g_b: Geser
var p_r: Pilihan
var p_p: Pilihan
var p_s: Pilihan
var b_tambah: Button
var w := 0.0
var kini := Transform2D.IDENTITY
var ke_i := 0
var jejak: Array = []
var _kotak_label: Array = []


static func info() -> Dictionary:
	return {"id": "mural", "judul": "Mural Taman", "mapel": "matematika", "topik": "transformasi", "kelas": 9,
		"tujuan": "Memindahkan gambar ke tempat sasaran dengan transformasi geometri.",
		"cara": ["Bandingkan koordinat A dan B dengan A' dan B' sasaran.", "Pilih transformasi, tekan Tambah, dan susun urutannya.", "Cat! Gambar bergerak mengikuti langkahmu satu per satu."],
		"konsep": "Translasi, refleksi, dan rotasi menjaga ukuran; dilatasi mengubahnya."}


## Matriks satu langkah. l = {j: 0..3, a, b}: translasi (a,b), refleksi a, rotasi a (indeks), dilatasi a (indeks).
static func matriks(l: Dictionary, f := 1.0) -> Transform2D:
	match int(l.j):
		0:
			return Transform2D(Vector2(1, 0), Vector2(0, 1), Vector2(l.a, l.b) * f)
		1:
			var k := cos(PI * f)
			if l.a == 0:
				return Transform2D(Vector2(1, 0), Vector2(0, k), Vector2.ZERO)
			if l.a == 1:
				return Transform2D(Vector2(k, 0), Vector2(0, 1), Vector2.ZERO)
			var p := (1 + k) * 0.5
			var q := (1 - k) * 0.5
			return Transform2D(Vector2(p, q), Vector2(q, p), Vector2.ZERO)
		2:
			var s: float = deg_to_rad(PUTAR[int(l.a)]) * f
			return Transform2D(Vector2(cos(s), sin(s)), Vector2(-sin(s), cos(s)), Vector2.ZERO)
		_:
			var u: float = lerpf(1.0, SKALA[int(l.a)], f)
			return Transform2D(Vector2(u, 0), Vector2(0, u), Vector2.ZERO)


static func nama_langkah(l: Dictionary) -> String:
	match int(l.j):
		0: return "Translasi (%s, %s)" % [G.angka(l.a), G.angka(l.b)]
		1: return "Refleksi " + CERMIN[int(l.a)]
		2: return "Rotasi %d°" % PUTAR[int(l.a)]
		_: return "Dilatasi " + ("½" if l.a == 0 else "2")


func _muat(m: Transform2D) -> bool:
	for b in BENTUK[bentuk]:
		for q in b[1]:
			var p: Vector2 = m * q
			if absf(p.x) > BX + 0.01 or absf(p.y) > BY + 0.01:
				return false
	return true


func _sama(a: Transform2D, b: Transform2D) -> bool:
	return a.x.distance_to(b.x) < 0.02 and a.y.distance_to(b.y) < 0.02 and a.origin.distance_to(b.origin) < 0.02


func _siapkan() -> void:
	penutur = {"nama": "Naya", "gaya": {"baju": "4fb286", "jilbab": "f2d3a0", "kulit": "d3a075"}}
	langkah2 = []
	jejak = []
	maks_langkah = tingkat + 1
	for n in 5000:
		bentuk = BENTUK.keys()[rng.randi() % 4]
		awal = Transform2D(0.0, Vector2(rng.randi_range(2, 6) * (1 if rng.randf() < 0.5 else -1), rng.randi_range(2, 4) * (1 if rng.randf() < 0.5 else -1)))
		if not _muat(awal):
			continue
		kunci = []
		var urut := [[0, 1], [1, 0, 2], [2, 3, 0, 1]][tingkat - 1] as Array
		var m := awal
		var ok := true
		var pakai := {}
		for i in tingkat:
			var j: int = urut[rng.randi() % urut.size()]
			if pakai.has(j):
				ok = false
				break
			pakai[j] = true
			var l := {"j": j, "a": 0, "b": 0}
			if j == 0:
				l.a = rng.randi_range(-8, 8)
				l.b = rng.randi_range(-5, 5)
				ok = ok and absi(l.a) + absi(l.b) >= 4 and l.a != 0 and l.b != 0
			elif j == 3:
				l.a = rng.randi_range(0, 1)
			else:
				l.a = rng.randi_range(0, 2)
			m = matriks(l) * m
			ok = ok and _muat(m)
			kunci.append(l)
		if tingkat == 3 and not (pakai.has(2) and pakai.has(3)):
			ok = false
		if ok and m.origin.distance_to(awal.origin) > 3.0:
			sasaran = m
			break
	masalah = "Tembok taman kota mau kita cat supaya tidak dicoret-coret lagi. Aku sudah punya cetakannya, tapi letaknya salah. Robot pengecatnya cuma paham perintah matematika. Kamu bisa menyusunnya?"
	tugas = "Pindahkan gambar ke bayangan putih dengan paling banyak %d langkah. Bintang tiga: %d langkah." % [maks_langkah, tingkat]
	var pusat := "Perhatikan arah gambar: "
	if absf(sasaran.determinant()) > 1.1 or absf(sasaran.determinant()) < 0.9:
		pusat = "Ukuran sasaran berbeda, jadi pasti ada dilatasi. Lalu perhatikan arahnya: "
	pusat += "hasil cermin (terbalik kiri-kanan) berarti refleksi, hanya miring berarti rotasi, sama persis berarti translasi."
	petunjuk = [pusat,
		"Bandingkan koordinat. Refleksi sumbu y mengubah (x, y) menjadi (−x, y); rotasi 90° menjadi (−y, x); dilatasi 2 menjadi (2x, 2y).",
		"Salah satu langkahnya: %s%s" % [nama_langkah(kunci[0]), "." if tingkat == 1 else (", dilakukan pertama. Langkah berikutnya: %s." % JENIS[kunci[1].j].to_lower())]]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	p_j = pilihan(p, "", JENIS, 0, _ganti_jenis)
	g_a = geser(p, "Geser mendatar (a)", -10, 10, 1, 0, "")
	g_b = geser(p, "Geser tegak (b)", -10, 10, 1, 0, "")
	p_r = pilihan(p, "Cermin terhadap", CERMIN, 0, Callable(), 3)
	p_p = pilihan(p, "Berlawanan jarum jam, pusat O", ["90°", "180°", "270°"], 0, Callable(), 3)
	p_s = pilihan(p, "Faktor skala, pusat O", ["½", "2"], 1)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	b_tambah = tombol("Tambah", tambah, "daun")
	for b in [b_tambah, tombol("Hapus akhir", hapus, "garis")]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	_ganti_jenis(0)


func _ganti_jenis(i: int) -> void:
	g_a.visible = i == 0
	g_b.visible = i == 0
	p_r.visible = i == 1
	p_p.visible = i == 2
	p_s.visible = i == 3


func tambah() -> void:
	if fase != "atur":
		return
	if langkah2.size() >= maks_langkah:
		sfx("salah")
		pesan("Robot hanya bisa mengingat %d langkah. Hapus dulu yang tidak perlu." % maks_langkah, BATA)
		return
	var j := p_j.idx
	if j == 0 and g_a.nilai == 0 and g_b.nilai == 0:
		pesan("Translasi (0, 0) tidak memindahkan apa-apa. Atur dulu a dan b.", KUNYIT)
		return
	sfx("jatuh")
	langkah2.append({"j": j, "a": int(g_a.nilai) if j == 0 else [0, p_r.idx, p_p.idx, p_s.idx][j], "b": int(g_b.nilai) if j == 0 else 0})


func hapus() -> void:
	if fase == "atur" and not langkah2.is_empty():
		sfx("klik")
		langkah2.pop_back()


func _boleh_jalan() -> String:
	return "Belum ada langkah. Pilih transformasi lalu tekan Tambah." if langkah2.is_empty() else ""


func _siap_lagi() -> void:
	w = 0.0
	ke_i = 0
	kini = awal
	jejak = []


func _mulai_jalan() -> void:
	_siap_lagi()


func _langkah(dt: float) -> void:
	w += dt
	if ke_i < langkah2.size():
		var f := smoothstep(0.0, 1.0, clampf((w - 0.25) / 1.15, 0, 1))
		var dasar: Transform2D = jejak[-1] if not jejak.is_empty() else awal
		kini = matriks(langkah2[ke_i], f) * dasar
		if w >= 1.6:
			kini = matriks(langkah2[ke_i]) * dasar
			jejak.append(kini)
			ke_i += 1
			w = 0.0
			sfx("jatuh")
		return
	if w > 0.4:
		_nilai()


func _nilai() -> void:
	var a: Vector2 = BENTUK[bentuk][0][1][0]
	var b: Vector2 = BENTUK[bentuk][0][1][1]
	var d := [["A sasaran", _ttk(sasaran * a)], ["A hasilmu", _ttk(kini * a)], ["B sasaran", _ttk(sasaran * b)], ["B hasilmu", _ttk(kini * b)]]
	if _sama(kini, sasaran):
		berhasil(3 if langkah2.size() <= tingkat else 2, "Pas menutup bayangan! " + ("Kata Naya, urutan langkahmu paling ringkas." if langkah2.size() <= tingkat else "Kata Naya, masih ada cara yang lebih ringkas."), d)
	elif absf(absf(kini.determinant()) - absf(sasaran.determinant())) > 0.01:
		gagal("Ukurannya tidak sama dengan sasaran. Periksa dilatasinya.", d)
	elif signf(kini.determinant()) != signf(sasaran.determinant()):
		gagal("Gambarnya terbalik seperti di cermin. Jumlah refleksinya perlu diubah.", d)
	elif kini.x.distance_to(sasaran.x) > 0.02:
		gagal("Arahnya belum sama. Coba sudut putar atau cermin yang lain.", d)
	else:
		gagal("Bentuk dan arahnya sudah sama, tinggal letaknya. Bandingkan titik A sasaran dengan hasilmu.", d)


static func _ttk(p: Vector2) -> String:
	var koma := p.x != roundf(p.x) or p.y != roundf(p.y)
	return ("(%s;\u00a0%s)" if koma else "(%s,\u00a0%s)") % [G.angka(p.x, 2), G.angka(p.y, 2)]


# --- gambar ---

func _sel() -> float:
	return minf((L - 40.0) / (BX * 2 + 0.6), 42.5)


func _px(p: Vector2) -> Vector2:
	return Vector2(L * 0.5 + p.x * _sel(), 336.0 - p.y * _sel())


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 300, "siang")
	for i in int(L / 90) + 1:
		G.gedung(c, Rect2(i * 90 - 20, 20 + G.acak(i) * 60, 84, 300), i, [Color("6f93a6"), Color("8aa3a0"), Color("a0927f")][i % 3], 0.25)
	# tembok
	G.gradasi(c, Rect2(-10, 62, L + 20, 548), Color("f3ecdd"), Color("ddd0b6"))
	for j in 19:
		for i in int(L / 58) + 2:
			var q := Vector2(i * 58 - (29 if j % 2 else 0), 64 + j * 29)
			c.draw_rect(Rect2(q, Vector2(56, 27)), Color(0.72, 0.6, 0.45, 0.05 + 0.07 * G.acak(i * 3 + j * 7)))
	G.kotak(c, Rect2(-10, 54, L + 20, 14), 3, Color("b7a585"))
	G.tanah(c, L, 604, Color("5f9a4c"))
	for i in int(L / 26):
		G.rumput(c, Vector2(i * 26 + G.acak(i) * 14, 612), 0.8)
	# bidang koordinat
	for x in range(-BX, BX + 1):
		G.garis(c, _px(Vector2(x, -BY)), _px(Vector2(x, BY)), Color(0.2, 0.32, 0.38, 0.85 if x == 0 else 0.2), 3 if x == 0 else 1.2)
		if x % 2 == 0 and x != 0:
			G.teks(c, _px(Vector2(x, 0)) + Vector2(0, 14), G.angka(x), 20, Color("4a5f68"), 1)
	for y in range(-BY, BY + 1):
		G.garis(c, _px(Vector2(-BX, y)), _px(Vector2(BX, y)), Color(0.2, 0.32, 0.38, 0.85 if y == 0 else 0.2), 3 if y == 0 else 1.2)
		if y % 2 == 0 and y != 0:
			G.teks(c, _px(Vector2(0, y)) + Vector2(-8, 0), G.angka(y), 20, Color("4a5f68"), 2)
	G.teks(c, _px(Vector2.ZERO) + Vector2(-8, 14), "O", 20, Color("4a5f68"), 2)
	G.teks(c, _px(Vector2(BX, 0)) + Vector2(12, 0), "x", 22, Color("4a5f68"))
	G.teks(c, _px(Vector2(0, BY)) + Vector2(12, 4), "y", 22, Color("4a5f68"))


func _lukis(c: CanvasItem, m: Transform2D, alfa := 1.0, bayangan := false) -> void:
	if absf(m.determinant()) < 0.02:
		return
	for b in BENTUK[bentuk]:
		var a := PackedVector2Array()
		for q in b[1]:
			a.append(_px(m * q))
		if bayangan:
			G.poli(c, a, Color(1, 1, 1, 0.75))
			a.append(a[0])
			G.jalur(c, a, Color("7a8f98"), 2)
		else:
			G.poli(c, a, Color(Color(str(b[0])), alfa))
	if not bayangan:
		var mt: Vector2 = {"burung": Vector2(1.05, 0.55), "ikan": Vector2(1.4, 0.4), "perahu": Vector2(9, 9), "daun": Vector2(9, 9)}[bentuk]
		if mt.x < 9:
			G.bulat(c, _px(m * mt), 4.5 * sqrt(absf(m.determinant())), Color(G.TINTA, alfa))


func _gambar(c: CanvasItem) -> void:
	_lukis(c, sasaran, 1.0, true)
	if fase == "jalan" or fase == "akibat":
		_lukis(c, awal, 0.22)
		for i in jejak.size() - (1 if ke_i >= jejak.size() else 0):
			_lukis(c, jejak[i], 0.22)
	if fase == "jalan" and ke_i < langkah2.size():
		var l: Dictionary = langkah2[ke_i]
		if l.j == 1:
			var u: Vector2 = [Vector2(BX, 0), Vector2(0, BY), Vector2(BY, BY)][int(l.a)]
			G.garis(c, _px(-u), _px(u), Color(BATA, 0.8), 5)
		elif l.j >= 2:
			var o := awal if jejak.is_empty() else jejak[-1] as Transform2D
			G.putus(c, _px(Vector2.ZERO), _px(kini.origin), BATA, 3)
			if l.j == 2:
				var r := o.origin.length() * _sel()
				var a0 := -o.origin.angle()
				G.jalur(c, G.titik_elips(_px(Vector2.ZERO), r, r, a0, a0 - deg_to_rad(PUTAR[int(l.a)]) * clampf((w - 0.25) / 1.15, 0.01, 1), 30), Color(BATA, 0.7), 3)
			G.bulat(c, _px(Vector2.ZERO), 7, BATA)
	_lukis(c, kini)
	# titik acuan A, B
	_kotak_label.clear()
	var tt: Array = BENTUK[bentuk][0][1]
	for i in 2:
		var p := _px(kini * tt[i])
		var s := _px(sasaran * tt[i])
		if fase != "akibat" or not lulus:
			_titik(c, s, "%s' %s" % [["A", "B"][i], _ttk(sasaran * tt[i])], Color("4a6a78"), sasaran)
		if fase != "jalan":
			_titik(c, p, "%s %s" % [["A", "B"][i], _ttk(kini * tt[i])], BATA.darkened(0.2), kini)
	# daftar langkah
	var lb := (L - 24.0) / maks_langkah
	for i in maks_langkah:
		var r := Rect2(12 + i * lb, 8, lb - 8, 44)
		var ada := i < langkah2.size()
		var aktif := ada and fase == "jalan" and i == ke_i
		G.kotak(c, r, 12, KUNYIT if aktif else Color(LATAR, 0.92 if ada else 0.7), KUNYIT if ada else TEPI, 2)
		var s2 := "%d. %s" % [i + 1, nama_langkah(langkah2[i]) if ada else "kosong"]
		G.teks(c, r.get_center(), s2, 20, LATAR if aktif else (G.PUTIH if ada else REDUP), 1)


func _titik(c: CanvasItem, p: Vector2, s: String, wr: Color, m: Transform2D) -> void:
	G.bulat(c, p, 7, wr)
	G.bulat(c, p, 3, Color.WHITE)
	var pusat := _px(m * Vector2(0.1, 0.2))
	var arah := (p - pusat).normalized()
	var lbr := G.lebar_teks(s, 20) + 24
	var pos := p + Vector2(arah.x * (lbr * 0.5 + 6), arah.y * 24 + (10 if absf(arah.y) < 0.3 else 0))
	pos.x = clampf(pos.x, lbr * 0.5 + 4, L - lbr * 0.5 - 4)
	pos.y = clampf(pos.y, 82, 636)
	# hindari menimpa label lain
	for n in 8:
		var r := Rect2(pos - Vector2(lbr * 0.5, 16), Vector2(lbr, 32))
		var kena := false
		for q in _kotak_label:
			kena = kena or q.intersects(r)
		if not kena:
			break
		pos.y += 36.0 if p.y < 420 else -36.0
	_kotak_label.append(Rect2(pos - Vector2(lbr * 0.5, 16), Vector2(lbr, 32)))
	G.label(c, pos, s, 20, G.PUTIH, Color(wr, 0.92))


func _konsep() -> String:
	var a: Vector2 = awal * BENTUK[bentuk][0][1][0]
	var s := "Setiap transformasi adalah aturan untuk mengubah koordinat (x, y):\n[color=#f2b33d]Translasi (a, b): (x + a, y + b)\nRefleksi sumbu x: (x, −y);  sumbu y: (−x, y);  garis y = x: (y, x)\nRotasi 90°: (−y, x);  180°: (−x, −y);  270°: (y, −x)\nDilatasi k: (kx, ky)[/color]\nIkuti titik A pada langkahmu: %s" % _ttk(a)
	for l in langkah2:
		a = matriks(l) * a
		s += ", lalu %s" % _ttk(a)
	return s + ".\nTranslasi, refleksi, dan rotasi menghasilkan bangun yang kongruen. Dilatasi menghasilkan bangun yang sebangun: sudutnya sama, panjang sisinya dikali k. Mengubah urutan langkah bisa mengubah hasil akhirnya.\n[color=#a9c0c6]Di sini semua rotasi berlawanan arah jarum jam dan berpusat di O(0, 0).[/color]"


func _cek() -> Array:
	var x := rng.randi_range(2, 6)
	var y := x + rng.randi_range(1, 3)
	return [
		{"q": "Titik P(%d, %d) dicerminkan terhadap sumbu y. Di mana bayangannya?" % [x, y], "pilihan": ["(−%d, %d)" % [x, y], "(%d, −%d)" % [x, y], "(%d, %d)" % [y, x]], "benar": 0, "jelas": "Cermin di sumbu y membalik kiri-kanan: x berubah tanda, y tetap."},
		{"q": "Titik Q(%d, %d) diputar 90° berlawanan arah jarum jam dengan pusat O. Hasilnya?" % [x, y], "pilihan": ["(−%d, %d)" % [y, x], "(%d, −%d)" % [y, x], "(−%d, −%d)" % [x, y]], "benar": 0, "jelas": "Aturannya (x, y) menjadi (−y, x), jadi (−%d, %d)." % [y, x]}]


func _isi(l: Dictionary) -> void:
	p_j.isi(l.j)
	if l.j == 0:
		g_a.isi(l.a)
		g_b.isi(l.b)
	else:
		[null, p_r, p_p, p_s][l.j].isi(l.a)
	tambah()


func _isi_benar() -> void:
	while not langkah2.is_empty():
		hapus()
	for l in kunci:
		_isi(l)


func _isi_salah() -> void:
	while not langkah2.is_empty():
		hapus()
	_isi({"j": 0, "a": 1, "b": 1})
