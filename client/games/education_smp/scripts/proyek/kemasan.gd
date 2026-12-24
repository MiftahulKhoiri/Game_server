extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Pabrik minuman Kota Tunas: volume dan luas permukaan tabung, kerucut, tabung + tutup setengah bola.

const YB := 500.0       # permukaan ban berjalan
const WADAH := ["Kaleng tabung", "Gelas kerucut", "Botol berkubah"]
const CAIR := [Color("f2a33d"), Color("e06a8a"), Color("7fc45a")]
const LOGAM := Color("cfd9dd")

var target := 330.0     # mL
var batas := 260.0      # cm2
var terbaik := 250.0
var kunci := Vector2(3, 10)
var g_r: Geser
var g_t: Geser
var w := 0.0
var isi := 0.0          # mL yang sudah dituang
var tumpah := false


static func info() -> Dictionary:
	return {"id": "kemasan", "judul": "Pabrik Kemasan", "mapel": "matematika", "topik": "bangun_ruang", "kelas": 9,
		"tujuan": "Merancang kemasan dengan volume tepat dan bahan sesedikit mungkin.",
		"cara": ["Atur jari-jari dan tinggi kemasan.", "Jalankan mesin: lembaran dipotong, dibentuk, lalu diisi.", "Isinya harus pas dan bahannya di bawah batas. Bandingkan bentuknya!"],
		"konsep": "Volume sama bisa memakai bahan yang sangat berbeda."}


## tk 1 tabung tertutup, 2 kerucut tanpa tutup, 3 tabung + setengah bola di atas. cm -> cm3 = mL
static func volume(tk: int, r: float, h: float) -> float:
	match tk:
		1: return PI * r * r * h
		2: return PI * r * r * h / 3.0
		_: return PI * r * r * h + 2.0 / 3.0 * PI * r * r * r


static func luas(tk: int, r: float, h: float) -> float:
	match tk:
		1: return 2.0 * PI * r * (r + h)
		2: return PI * r * sqrt(r * r + h * h)
		_: return 3.0 * PI * r * r + 2.0 * PI * r * h


func _siapkan() -> void:
	penutur = {"nama": "Pak Gunawan", "gaya": {"baju": "35796b", "kulit": "b9805a", "topi": "f2b33d", "kacamata": true}}
	target = rng.randi_range(50, 124) * 5.0 if tingkat != 2 else rng.randi_range(30, 64) * 5.0
	terbaik = 1e9
	for i in range(20, 71):
		var r := i * 0.1
		for j in range(4, 49):
			var h := j * 0.5
			if absf(volume(tingkat, r, h) / target - 1.0) <= 0.015 and luas(tingkat, r, h) < terbaik:
				terbaik = luas(tingkat, r, h)
				kunci = Vector2(r, h)
	batas = ceilf(terbaik * [1.10, 1.08, 1.06][tingkat - 1])
	masalah = "Pabrik minuman ini ingin mengurangi sampah logam. Kaleng yang sekarang tinggi kurus dan boros bahan. Kalau kalian bisa merancang yang isinya sama tetapi lebih hemat, desainnya dipakai di pameran kota!"
	if tingkat == 2:
		masalah = "Untuk pameran kita butuh gelas kertas berbentuk kerucut, tanpa tutup. Kertasnya daur ulang dan jumlahnya terbatas. Lebar atau runcing, mana yang lebih hemat?"
	elif tingkat == 3:
		masalah = "Ini tantangan terakhir: botol dengan kubah setengah bola di atasnya. Bagus dilihat, tetapi rumusnya dua bangun sekaligus. Batas bahannya juga ketat."
	tugas = "Rancang %s berisi %s mL (±3%%) dengan bahan paling banyak %s cm²." % [WADAH[tingkat - 1].to_lower(), G.angka(target), G.angka(batas)]
	petunjuk = [
		"Jari-jari dikuadratkan dalam rumus volume. Menambah jari-jari sedikit saja membuat isinya bertambah banyak.",
		["Volume tabung = π × r² × t. Pilih r dulu, lalu hitung t = volume : (π × r²).", "Volume kerucut = π × r² × t : 3. Pilih r dulu, lalu hitung t = 3 × volume : (π × r²).", "Volume = π × r² × t + ⅔ × π × r³. Pilih r, hitung isi kubahnya, sisanya untuk tabung."][tingkat - 1],
		["Kaleng paling hemat kalau tingginya kira-kira sama dengan garis tengahnya (t = 2r).", "Kerucut tanpa tutup paling hemat kalau tingginya sekitar 1,4 kali jari-jarinya.", "Botol ini paling hemat kalau tinggi tabungnya kira-kira sama dengan jari-jarinya."][tingkat - 1] + " Coba r sekitar %s cm." % G.angka(roundf(kunci.x * 2) / 2)]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	g_r = geser(p, "Jari-jari r", 2, 7, 0.1, 2.5, "cm")
	g_t = geser(p, "Tinggi t" if tingkat < 3 else "Tinggi tabung t", 2, 24, 0.5, 14 if tingkat == 1 else 10, "cm")
	p.add_child(tabel(["Rumus", "π = 3,14"], [
		[["Volume", "πr²t"], ["Bahan", "2πr(r + t)"]],
		[["Volume", "πr²t : 3"], ["Bahan", "πrs"], ["s", "√(r² + t²)"]],
		[["Volume", "πr²t + ⅔πr³"], ["Bahan", "3πr² + 2πrt"]]][tingkat - 1]))


func _siap_lagi() -> void:
	w = 0.0
	isi = 0.0
	tumpah = false


func _mulai_jalan() -> void:
	_siap_lagi()


func _langkah(dt: float) -> void:
	w += dt
	var v := volume(tingkat, g_r.nilai, g_t.nilai)
	if w > 2.4 and w < 5.0:
		isi = target * clampf((w - 2.4) / 2.4, 0, 1)
		if isi > v * 1.03 and not tumpah:
			tumpah = true
		if tumpah and int(w * 60) % 3 == 0 and isi < target:
			percik(Vector2(_pusat().x + (g_r.nilai * _sk() * (1 if randf() < 0.5 else -1)), _pusat().y - _tinggi_total() * _sk() + 6), "air", 1, Color(CAIR[tingkat - 1], 0.9))
	if w >= 5.6:
		_nilai()


func _nilai() -> void:
	var v := volume(tingkat, g_r.nilai, g_t.nilai)
	var l := luas(tingkat, g_r.nilai, g_t.nilai)
	var d := [["Volume", G.angka(v, 0) + " mL"], ["Diminta", G.angka(target) + " mL"], ["Bahan", G.angka(l, 0) + " cm²"], ["Batas bahan", G.angka(batas) + " cm²"]]
	if v < target * 0.97:
		gagal("Tumpah! Kemasanmu hanya muat %s mL." % G.angka(v, 0), d)
	elif v > target * 1.03:
		gagal("Terlalu longgar. Ada ruang kosong %s mL, pembeli bisa merasa tertipu." % G.angka(v - target, 0), d)
	elif l > batas + 0.05:
		gagal("Isinya pas, tetapi bahannya boros %s cm². Bentuknya terlalu %s." % [G.angka(l - batas, 0), "kurus" if g_r.nilai < kunci.x else "lebar"], d)
	else:
		var k := (l - terbaik) / (batas - terbaik)
		berhasil(3 if k <= 0.55 else 2, "Lolos! Tiap 1.000 kemasan menghemat %s m² bahan dibanding desain lama." % G.angka((_luas_lama() - l) / 10.0, 1), d)


## Desain lama: jari-jari 60% dari yang terbaik dengan isi sama.
func _luas_lama() -> float:
	var r := kunci.x * 0.6
	var h := target / (PI * r * r) * (3.0 if tingkat == 2 else 1.0) - (2.0 / 3.0 * r if tingkat == 3 else 0.0)
	return luas(tingkat, r, h)


# --- gambar ---

func _tinggi_total() -> float:
	return g_t.nilai + (g_r.nilai if tingkat == 3 else 0.0)


func _sk() -> float:
	return minf(19.0, 330.0 / maxf(_tinggi_total(), 1.0))


func _pusat() -> Vector2:
	return Vector2(L * 0.68, YB - 6)


func _gambar_latar(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 902), Color("3d5d6b"))
	G.gradasi(c, Rect2(-10, 0, L + 20, 500), Color("48707f"), Color("7da0a8"))
	# jendela pabrik dengan kota
	for i in int(L / 250) + 1:
		var r := Rect2(30 + i * 250, 34, 200, 130)
		G.kotak(c, r.grow(8), 6, Color("2b444f"))
		G.gradasi(c, r, Color("9fd3e8"), Color("f3ead0"))
		for j in 5:
			var h := 40 + G.acak(i * 7 + j) * 70
			G.gedung(c, Rect2(r.position.x + 6 + j * 38, r.end.y - h, 34, h), i + j, Color("7b9caa"), 0.2)
		G.garis(c, Vector2(r.position.x + 100, 34), Vector2(r.position.x + 100, 164), Color("2b444f"), 6)
	for i in 3:
		G.garis(c, Vector2(-10, 186 + i * 13), Vector2(L + 10, 186 + i * 13), [Color("c98a4a"), Color("5f8a96"), Color("a9583f")][i], 8)
	G.gradasi(c, Rect2(-10, 536, L + 20, 124), Color("56666c"), Color("39464b"))
	for i in int(L / 60) + 1:
		G.poli(c, PackedVector2Array([Vector2(i * 60, 640), Vector2(i * 60 + 30, 640), Vector2(i * 60 + 14, 658), Vector2(i * 60 - 16, 658)]), KUNYIT)


func _gambar(c: CanvasItem) -> void:
	if g_r == null:
		return
	# ban berjalan
	G.kotak(c, Rect2(-20, YB, L + 40, 46), 10, Color("2f3b40"))
	c.draw_rect(Rect2(-20, YB, L + 40, 9), Color("4a5a61"))
	var gs := t * 40 if fase == "jalan" and w < 0.8 else 0.0
	for i in int(L / 56) + 2:
		var q := Vector2(i * 56, YB + 27)
		G.bulat(c, q, 14, Color("7f9097"))
		G.garis(c, q - Vector2(9, 0).rotated(gs * 0.1), q + Vector2(9, 0).rotated(gs * 0.1), Color("4a5a61"), 3)
	var r: float = g_r.nilai
	var h: float = g_t.nilai
	_jaring(c, r, h)
	_mesin(c)
	var bentuk := 1.0 if fase != "jalan" else smoothstep(1.1, 2.0, w)
	_wadah(c, _pusat(), r, h, _sk(), bentuk)
	_ukur_volume(c)


func _mesin(c: CanvasItem) -> void:
	var p := _pusat()
	var y := p.y - _tinggi_total() * _sk()
	var x := p.x
	var ym := maxf(y - 74, 70)
	G.gradasi_x(c, Rect2(x - 16, -20, 32, ym + 20), Color("aebdc3"), Color("71838a"))
	G.kotak(c, Rect2(x - 40, ym - 22, 80, 34), 8, Color("e0694a"))
	G.poli(c, PackedVector2Array([Vector2(x - 14, ym + 12), Vector2(x + 14, ym + 12), Vector2(x + 7, ym + 30), Vector2(x - 7, ym + 30)]), Color("71838a"))
	if fase == "jalan" and w > 2.3 and w < 4.85:
		var v := volume(tingkat, g_r.nilai, g_t.nilai)
		var yy := minf(p.y - 4, _tinggi_isi(minf(isi, v)))
		G.garis(c, Vector2(x, ym + 30), Vector2(x, yy), CAIR[tingkat - 1], 10)
		G.garis(c, Vector2(x - 2, ym + 30), Vector2(x - 2, yy), Color(1, 1, 1, 0.45), 3)


## Letak y permukaan cairan untuk isi v (mL) di wadah sekarang.
func _tinggi_isi(v: float) -> float:
	var r: float = g_r.nilai
	var h: float = g_t.nilai
	var s := _sk()
	var y0 := _pusat().y
	if tingkat == 2:
		return y0 - h * s * pow(clampf(v / volume(2, r, h), 0, 1), 1.0 / 3.0)
	var vt := PI * r * r * h
	if v <= vt:
		return y0 - v / (PI * r * r) * s
	# di dalam kubah: V = π(r²z − z³/3), dicari dengan belah dua
	var a := 0.0
	var b := r
	for i in 24:
		var m := (a + b) * 0.5
		if PI * (r * r * m - m * m * m / 3.0) < v - vt:
			a = m
		else:
			b = m
	return y0 - (h + a) * s


func _wadah(c: CanvasItem, p: Vector2, r: float, h: float, s: float, muncul: float) -> void:
	if muncul <= 0.01:
		return
	var rx := r * s
	var ry := rx * 0.26
	var tg := h * s * muncul
	var v := volume(tingkat, r, h)
	var yi := _tinggi_isi(minf(isi, v))
	var wc: Color = CAIR[tingkat - 1]
	var kaca := Color(0.88, 0.95, 0.97, 0.42)
	G.bayang(c, p + Vector2(0, 4), rx * 1.25 if tingkat != 2 else rx * 0.6, 9)
	if tingkat == 2:
		# penyangga kerucut
		G.jalur(c, G.titik_elips(p + Vector2(0, -tg * 0.42), rx * 0.46, ry * 0.46), Color("4a5a61"), 5)
		for k in [-1.0, 1.0]:
			G.garis(c, p + Vector2(k * rx * 0.46, -tg * 0.42), p + Vector2(k * rx * 0.62, 0), Color("4a5a61"), 5)
		G.elips(c, p + Vector2(0, -tg), rx, ry, Color("d9c9a4"))
		G.poligrad(c, PackedVector2Array([p, p + Vector2(-rx, -tg), p + Vector2(rx, -tg)]), PackedColorArray([Color(0.96, 0.9, 0.76, 0.75), Color(0.96, 0.9, 0.76, 0.75), Color(0.8, 0.7, 0.52, 0.75)]))
		if isi > 0:
			var f := (p.y - yi) / (h * s)
			G.poli(c, PackedVector2Array([p, Vector2(p.x - rx * f, yi), Vector2(p.x + rx * f, yi)]), Color(wc, 0.92))
			G.elips(c, Vector2(p.x, yi), rx * f, ry * f, wc.lightened(0.25))
		G.jalur(c, _tutup_kurva(G.titik_elips(p + Vector2(0, -tg), rx, ry)), Color("fff6e0"), 3)
		G.jalur(c, PackedVector2Array([p + Vector2(-rx, -tg), p, p + Vector2(rx, -tg)]), Color("fff6e0"), 2.5)
	else:
		# badan tabung tembus pandang
		var badan := G._gab(PackedVector2Array([p + Vector2(-rx, -tg)]), G.titik_elips(p, rx, ry, PI, 0, 20))
		badan.append(p + Vector2(rx, -tg))
		badan.append_array(G.titik_elips(p + Vector2(0, -tg), rx, ry, TAU, PI, 20).slice(1, 20))
		if isi > 0:
			var yt := maxf(yi, p.y - h * s)
			var ci := G._gab(PackedVector2Array([Vector2(p.x - rx + 2, yt)]), G.titik_elips(p, rx - 2, ry - 1, PI, 0, 20))
			ci.append(Vector2(p.x + rx - 2, yt))
			G.poli(c, ci, wc.darkened(0.06))
			G.elips(c, Vector2(p.x, yt), rx - 2, ry - 1, wc.lightened(0.22))
			if tingkat == 3 and yi < p.y - h * s:
				var z := (p.y - h * s - yi) / s
				var a := PackedVector2Array()
				for i in 13:
					var zz := z * i / 12.0
					a.append(Vector2(p.x - maxf(3, sqrt(maxf(0, r * r - zz * zz)) * s - 2), p.y - h * s - zz * s))
				for i in range(12, -1, -1):
					var zz := z * i / 12.0
					a.append(Vector2(p.x + maxf(3, sqrt(maxf(0, r * r - zz * zz)) * s - 2), p.y - h * s - zz * s))
				G.poli(c, a, wc)
		G.poli(c, badan, kaca)
		G.gradasi(c, Rect2(p.x - rx * 0.78, p.y - tg + ry, rx * 0.2, maxf(2, tg - ry)), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.12))
		G.jalur(c, G.titik_elips(p, rx, ry, 0, PI, 20), LOGAM, 4)
		G.garis(c, p + Vector2(-rx, 0), p + Vector2(-rx, -tg), LOGAM, 3)
		G.garis(c, p + Vector2(rx, 0), p + Vector2(rx, -tg), LOGAM, 3)
		if tingkat == 1:
			var tutup := 1.0 if fase != "jalan" else 0.0
			if tutup > 0.5 and (fase != "akibat" or not tumpah):
				G.elips(c, p + Vector2(0, -tg), rx, ry, Color(LOGAM, 0.96))
				G.elips(c, p + Vector2(0, -tg), rx * 0.8, ry * 0.8, LOGAM.darkened(0.12))
				G.elips(c, p + Vector2(rx * 0.2, -tg), rx * 0.26, ry * 0.26, LOGAM.darkened(0.35))
			else:
				G.jalur(c, _tutup_kurva(G.titik_elips(p + Vector2(0, -tg), rx, ry)), LOGAM, 4)
		else:
			var kb := G.titik_elips(p + Vector2(0, -tg), rx, rx * muncul, PI, TAU, 24)
			G.poli(c, kb, kaca)
			G.jalur(c, kb, LOGAM, 3)
			G.jalur(c, G.titik_elips(p + Vector2(0, -tg), rx, ry, 0, PI, 20), Color(LOGAM, 0.8), 2.5)
			G.kotak(c, Rect2(p + Vector2(-11, -tg - rx * muncul - 12), Vector2(22, 14)), 4, BATA)
	# ukuran
	if muncul > 0.98:
		var xk := p.x + rx + 24
		G.ukuran(c, Vector2(xk, p.y), Vector2(xk, p.y - tg), "")
		G.label(c, Vector2(xk + 44, p.y - tg * 0.5), "t %s" % G.angka(h), 20)
		G.garis(c, p + Vector2(0, 24), p + Vector2(rx, 24), G.PUTIH, 3)
		G.label(c, p + Vector2(rx * 0.5, 44), "r %s cm" % G.angka(r), 20)


func _tutup_kurva(a: PackedVector2Array) -> PackedVector2Array:
	a.append(a[0])
	return a


## Jaring-jaring berskala: lembaran bahan yang dipotong mesin.
func _jaring(c: CanvasItem, r: float, h: float) -> void:
	var k := Rect2(16, 226, L * 0.46, 254)
	G.kotak(c, k, 14, Color("1d3844", 0.93), TEPI, 2)
	G.teks(c, k.position + Vector2(16, 20), "Bahan (jaring-jaring)", 20, REDUP)
	var potong := 1.0 if fase != "jalan" else clampf(w / 1.0, 0, 1)
	var a := Rect2(k.position + Vector2(14, 38), k.size - Vector2(28, 50))
	var wr := LOGAM if tingkat != 2 else Color("ecdcb4")
	var bag := []
	if tingkat == 2:
		var s := sqrt(r * r + h * h)
		var sd := TAU * r / s
		var sk := minf(a.size.x / (2.0 * s), a.size.y / (s * (1.0 - minf(0.0, cos(sd * 0.5)))))
		if sd < PI:
			sk = minf(a.size.x / maxf(2.0 * s * sin(sd * 0.5), 1.0), a.size.y / s)
		sk = minf(sk, 16.0)
		var o := Vector2(a.get_center().x, a.position.y + s * sk)
		var pts := G._gab(PackedVector2Array([o]), G.titik_elips(o, s * sk, s * sk, -PI * 0.5 - sd * 0.5, -PI * 0.5 + sd * 0.5, 40))
		bag.append(pts)
		G.poli(c, pts, wr)
		G.label(c, o + Vector2(0, -s * sk * 0.55), "juring πrs", 20)
	else:
		var lb := TAU * r
		var bul := 2.0 * r
		var rk := r if tingkat == 1 else r * 1.4142   # luas setengah bola 2πr² = lingkaran berjari-jari r√2
		var sk := minf(a.size.x / (lb + 0.6 + bul * (1.0 if tingkat == 1 else 1.4142)), a.size.y / maxf(h, 4.4 * r if tingkat == 1 else 2.0 * r + 2.9 * r))
		var ps := Rect2(a.position.x, a.get_center().y - h * sk * 0.5, lb * sk, h * sk)
		G.kotak(c, ps, 2, wr)
		bag.append(_tutup_kurva(PackedVector2Array([ps.position, ps.position + Vector2(ps.size.x, 0), ps.end, ps.position + Vector2(0, ps.size.y)])).slice(0, 4))
		G.label(c, ps.get_center(), "2πr × t", 20)
		var cx := ps.end.x + 0.6 * sk + rk * sk
		var y1 := a.get_center().y - (r + 0.2) * sk
		var y2 := a.get_center().y + (rk + 0.2) * sk
		if tingkat == 3:
			y1 = a.get_center().y - (rk + 0.1) * sk
			y2 = a.get_center().y + (r + 0.1) * sk
		for q in [[y1, rk], [y2, r]]:
			var rr: float = q[1] * sk
			G.bulat(c, Vector2(cx, q[0]), rr, wr if q[1] == r else wr.lerp(LANGIT, 0.25))
			bag.append(G.titik_elips(Vector2(cx, q[0]), rr, rr, 0, TAU, 40))
			if rr > 24:
				G.teks(c, Vector2(cx, q[0]), "πr²" if q[1] == r else "2πr²", 20, LATAR, 1)
	# pemotong laser menyusuri tepi
	if fase == "jalan" and potong < 1.0:
		for b in bag:
			var n := int(b.size() * potong)
			var q: Vector2 = b[mini(n, b.size() - 1)]
			G.bulat(c, q, 10, Color(1, 0.6, 0.3, 0.4))
			G.bulat(c, q, 5, Color("fff2c0"))
	if fase == "akibat" or fase == "konsep":
		var l := luas(tingkat, r, h)
		G.label(c, Vector2(k.end.x - 14, k.position.y + 22), "%s cm²" % G.angka(l, 0), 22, DAUN.lightened(0.3) if l <= batas else BATA.lightened(0.3), LATAR, 2)


func _ukur_volume(c: CanvasItem) -> void:
	if fase == "atur" or fase == "buka":
		return
	var r := Rect2(16, YB + 66, minf(L * 0.46, 480), 74)
	G.kotak(c, r, 12, Color(LATAR, 0.94), TEPI, 2)
	G.teks(c, r.position + Vector2(16, 22), "Tertuang", 20, REDUP)
	G.teks(c, Vector2(r.end.x - 16, r.position.y + 22), "%s / %s mL" % [G.angka(isi, 0), G.angka(target)], 22, G.PUTIH, 2)
	var b := Rect2(r.position + Vector2(16, 44), Vector2(r.size.x - 32, 16))
	G.kotak(c, b, 8, TEPI)
	var f := isi / target
	if f > 0.03:
		G.kotak(c, Rect2(b.position, Vector2(b.size.x * f, 16)), 8, BATA if tumpah else CAIR[tingkat - 1])


func _konsep() -> String:
	var r: float = g_r.nilai
	var h: float = g_t.nilai
	var v := volume(tingkat, r, h)
	var l := luas(tingkat, r, h)
	var s := ""
	if tingkat == 1:
		s = "[color=#f2b33d]Volume = π × %s² × %s = %s cm³[/color] (1 cm³ = 1 mL)\n[color=#f2b33d]Bahan = 2 × π × %s × (%s + %s) = %s cm²[/color]\nKaleng yang kurus punya selimut panjang, yang gepeng punya dua lingkaran besar. Titik terhematnya di tengah: saat tinggi = garis tengah." % [G.angka(r), G.angka(h), G.angka(v, 0), G.angka(r), G.angka(r), G.angka(h), G.angka(l, 0)]
	elif tingkat == 2:
		s = "[color=#f2b33d]Volume = π × %s² × %s : 3 = %s cm³[/color]\nKerucut hanya sepertiga dari tabung dengan alas dan tinggi yang sama.\n[color=#f2b33d]Bahan = π × %s × s = %s cm²[/color], dengan garis pelukis s = √(%s² + %s²) = %s cm. Lagi-lagi teorema Pythagoras!" % [G.angka(r), G.angka(h), G.angka(v, 0), G.angka(r), G.angka(l, 0), G.angka(r), G.angka(h), G.angka(sqrt(r * r + h * h))]
	else:
		s = "Bangun gabungan dihitung per bagian:\n[color=#f2b33d]Volume = tabung %s + setengah bola %s = %s cm³[/color]\n[color=#f2b33d]Bahan = alas πr² + selimut 2πrt + kubah 2πr² = %s cm²[/color]\nLingkaran di antara tabung dan kubah tidak dihitung, karena tidak ada bahan di sana." % [G.angka(PI * r * r * h, 0), G.angka(2.0 / 3.0 * PI * r * r * r, 0), G.angka(v, 0), G.angka(l, 0)]
	return s + "\nHemat sedikit per kemasan menjadi besar bila dibuat ribuan kali.\n[color=#a9c0c6]Penyederhanaan: tebal bahan, lipatan, sambungan, dan sisa potongan diabaikan" + ("; permukaan kubah digambar sebagai lingkaran yang luasnya sama." if tingkat == 3 else ".") + "[/color]"


func _cek() -> Array:
	var r := rng.randi_range(2, 5)
	var h := rng.randi_range(6, 10)
	return [
		{"q": "Tabung berjari-jari %d cm dan tinggi %d cm. Berapa volumenya?" % [r, h], "pilihan": ["%dπ cm³" % (r * r * h), "%dπ cm³" % (2 * r * h), "%dπ cm³" % (r * r * h * 2)], "benar": 0, "jelas": "π × %d² × %d = %dπ cm³." % [r, h, r * r * h]},
		{"q": "Jari-jari kaleng dijadikan dua kali, tingginya tetap. Isinya menjadi berapa kali?", "pilihan": ["4 kali", "2 kali", "8 kali"], "benar": 0, "jelas": "Jari-jari dikuadratkan: 2² = 4, jadi isinya 4 kali."}]


func _isi_benar() -> void:
	g_r.isi(kunci.x)
	g_t.isi(kunci.y)


func _isi_salah() -> void:
	g_r.isi(kunci.x * 0.75)
	g_t.isi(kunci.y)
