extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Gerobak pasar: resultan gaya, a = F/m, gesekan, berhenti tepat di garis.

const GR := 9.8
const JALAN := [["aspal", 0.04, "5c6670"], ["tanah padat", 0.08, "a97f55"], ["rumput", 0.13, "6fa04f"], ["kerikil", 0.17, "9a958a"]]
const Y := 536.0
const RAKA := {"baju": "2f7f9f", "celana": "3a4a58"}

var massa := 40.0
var mu := 0.08
var mu2 := 0.08
var j1 := 1
var j2 := 1
var batas := 9999.0   # letak ganti permukaan (m)
var target := 10.0
var a_maks := 0.0     # 0 = bebas
var f_ada := 80.0
var t_ada := 2.0
var g_f: Geser
var g_t: Geser
# gerak
var x := 0.0
var v := 0.0
var w := 0.0
var a_kini := 0.0
var a_dorong := 0.0
var jejak: Array = []
var titik_v := PackedVector2Array()


static func info() -> Dictionary:
	return {"id": "gaya", "judul": "Gerobak Pasar", "mapel": "ipa", "topik": "gerak_gaya", "kelas": 7,
		"tujuan": "Membuat gerobak berhenti tepat di garis lapak dengan mengatur gaya dan lama dorongan.",
		"cara": ["Baca massa gerobak dan jenis jalan di gambar.", "Atur gaya dorong (dan lamanya), lalu jalankan.", "Lihat bekas roda: kurang jauh atau kelewatan? Perbaiki."],
		"konsep": "Percepatan = resultan gaya : massa."}


## Jarak berhenti dari hitungan rumus (tanpa simulasi). Dipakai membuat soal dan dicocokkan uji.
static func jarak_henti(f: float, td: float, m: float, m1: float, m2: float, bts: float) -> float:
	var a := f / m - m1 * GR
	if a <= 0.0:
		return 0.0
	var s1 := 0.5 * a * td * td
	var v2 := pow(a * td, 2)
	var s2 := v2 / (2.0 * m1 * GR)
	if s1 + s2 <= bts:
		return s1 + s2
	v2 -= 2.0 * m1 * GR * (bts - s1)
	return bts + v2 / (2.0 * m2 * GR)


func _siapkan() -> void:
	penutur = {"nama": "Raka", "gaya": RAKA}
	jejak = []
	for n in 400:
		massa = rng.randi_range(6, 14) * 5.0
		j1 = rng.randi_range(0, 2)
		j2 = j1
		mu = JALAN[j1][1]
		f_ada = float(rng.randi_range(40, 160))
		t_ada = 2.0 if tingkat == 1 else rng.randi_range(12, 34) * 0.1
		batas = 9999.0
		if tingkat == 3:
			j2 = (j1 + rng.randi_range(1, 2)) % 4
			batas = rng.randi_range(5, 9)
		mu2 = JALAN[j2][1]
		target = jarak_henti(f_ada, t_ada, massa, mu, mu2, batas)
		var a := f_ada / massa - mu * GR
		if a < 0.35 or target < 7.0 or target > 18.0 or 0.5 * a * t_ada * t_ada > minf(batas, target) - 0.5:
			continue
		if tingkat == 3 and target < batas + 1.5:
			continue
		if absf(jarak_henti(f_ada + 1, t_ada, massa, mu, mu2, batas) - target) < 0.35:
			break
	target = snappedf(target, 0.1)
	a_maks = 0.0
	masalah = "Lapak Bu Tini pindah ke ujung jalan, dan gerobak sayurnya tidak punya rem! Kita cuma bisa mendorong di awal, lalu gerobaknya meluncur sendiri. Kalau kelewatan, tomatnya nyemplung ke got."
	tugas = "Hentikan gerobak %s kg di garis %s m (selisih paling jauh 0,5 m)." % [G.angka(massa), G.angka(target)]
	if tingkat == 3:
		a_maks = ceilf((f_ada / massa - mu * GR) * 10.0 + 0.5) / 10.0
		masalah = "Hari ini gerobaknya penuh telur, dan jalannya berganti permukaan di tengah! Dorong terlalu kasar, telurnya pecah. Pelan tapi harus sampai, tanpa rem."
		tugas = "Berhenti di garis %s m (±0,5 m). Percepatan saat didorong tidak boleh lebih dari %s m/s²." % [G.angka(target), G.angka(a_maks)]
	var ges := mu * massa * GR
	petunjuk = [
		"Gerobak baru bergerak kalau dorongan lebih besar dari gaya gesek: %s × %s × 9,8 = %s N." % [G.angka(mu, 2), G.angka(massa), G.angka(ges)],
		"Percepatan a = (F − %s) : %s. Lebih lama atau lebih kuat mendorong membuat gerobak makin cepat, jadi meluncur makin jauh." % [G.angka(ges), G.angka(massa)],
		"Coba gaya di sekitar %d N%s." % [int(roundf(f_ada / 5.0) * 5.0), "" if tingkat == 1 else " selama kira-kira %s detik" % G.angka(t_ada)]]


func _buat_panel(p: VBoxContainer) -> void:
	g_f = geser(p, "Gaya dorong", 0, 200, 1, 30, "N")
	g_t = null
	if tingkat > 1:
		g_t = geser(p, "Lama mendorong", 0.5, 4.0, 0.1, 1.0, "detik")
	var b := [["Massa", G.angka(massa) + " kg"], ["Gesek " + JALAN[j1][0], G.angka(mu * massa * GR) + " N"]]
	if tingkat == 3:
		b.append(["Gesek " + JALAN[j2][0], G.angka(mu2 * massa * GR) + " N"])
	else:
		b.append(["Lama dorong" if tingkat == 1 else "Kekuatan maks.", "2 detik" if tingkat == 1 else "200 N"])
	p.add_child(tabel([], b))


func _td() -> float:
	return g_t.nilai if g_t != null else 2.0


func _mulai_jalan() -> void:
	x = 0.0
	v = 0.0
	w = 0.0
	a_dorong = 0.0
	titik_v = PackedVector2Array([Vector2.ZERO])


func _langkah(dt: float) -> void:
	w += dt
	var ges := (mu if x < batas else mu2) * GR
	var dorong := w <= _td() + dt * 0.5
	a_kini = -ges
	if dorong:
		a_kini = g_f.nilai / massa - ges
		if a_kini <= 0.0 and v <= 0.0:
			a_kini = 0.0
		a_dorong = maxf(a_dorong, a_kini)
	var vb := v + a_kini * dt
	if vb <= 0.0 and not dorong:
		x += v * v / (2.0 * ges)
		v = 0.0
		a_kini = 0.0
		titik_v.append(Vector2(w, 0))
		_nilai()
		return
	x += (v + vb) * 0.5 * dt
	v = maxf(vb, 0.0)
	if int(w * 60.0) % 4 == 0:
		titik_v.append(Vector2(w, v))
		if v > 0.6 and int(w * 60.0) % 12 == 0:
			percik(_px(x) + Vector2(-70, 0), "debu", 1)


func _nilai() -> void:
	jejak.append(x)
	var beda := x - target
	var d := [["Berhenti di", G.angka(x, 2) + " m"], ["Garis", G.angka(target) + " m"], ["Percepatan", G.angka(a_dorong, 2) + " m/s²"]]
	if x < 0.01:
		gagal("Gerobak tidak bergerak. Doronganmu %s N, masih kalah oleh gaya gesek %s N." % [G.angka(g_f.nilai), G.angka(mu * massa * GR)], d)
	elif a_maks > 0.0 and a_dorong > a_maks + 0.005:
		gagal("Krak! Percepatan melewati %s m/s², telurnya retak. Kurangi gaya, lalu dorong lebih lama." % G.angka(a_maks), d)
	elif absf(beda) <= 0.5:
		berhasil(3 if absf(beda) <= 0.2 else (2 if absf(beda) <= 0.35 else 1), "Gerobak berhenti %s cm dari garis. Bu Tini langsung bisa berjualan." % G.angka(absf(beda) * 100, 0), d)
	else:
		gagal("Kelewatan %s m." % G.angka(beda, 2) + " Gerobak terlalu cepat saat dilepas." if beda > 0 else "Kurang %s m. Gerobak terlalu pelan saat dilepas." % G.angka(-beda, 2), d)


func _siap_lagi() -> void:
	_mulai_jalan()
	titik_v = PackedVector2Array()
	a_kini = 0.0


func _px(m: float) -> Vector2:
	return Vector2(190.0 + m * (L - 290.0) / (target + 3.0), Y)


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 420, "pagi")
	G.matahari(c, Vector2(L * 0.72, 110), 30)
	G.gunung(c, L, 400, 210, Color("7fa3b5"), 2.0, true)
	G.gunung(c, L, 410, 90, Color("6f9f82"), 4.0)
	G.tanah(c, L, 400, Color("7fae57"))
	for i in 5:
		G.gradasi(c, Rect2(-10, 408 + i * 14, L + 20, 9), Color("a9c55e"), Color("8bb04f"))
	G.rumah(c, Vector2(L * 0.44, 462), 0.95)
	G.rumah(c, Vector2(L * 0.63, 456), 0.75, Color("d9e2d0"), Color("7a5a48"))
	G.pohon(c, Vector2(L * 0.30, 470), 0.95)
	G.semak(c, Vector2(L * 0.54, 474), 0.7)
	G.semak(c, Vector2(60, 478), 0.9)
	# jalan
	var xb := minf(_px(batas).x, L + 10) if tingkat == 3 else L + 10
	_jalan(c, -10, xb, j1)
	if tingkat == 3:
		_jalan(c, xb, L + 10, j2)
		G.label(c, Vector2((190 + xb) * 0.5, 632), str(JALAN[j1][0]))
		G.label(c, Vector2((xb + L) * 0.5, 632), str(JALAN[j2][0]))
	else:
		G.label(c, Vector2(L * 0.5, 632), "jalan %s, koefisien gesek %s" % [JALAN[j1][0], G.angka(mu, 2)])
	var n := int(target + 3)
	for i in range(0, n + 1):
		var q := _px(i)
		G.garis(c, q + Vector2(0, 26), q + Vector2(0, 38 if i % 2 == 0 else 32), G.PUTIH, 2)
		if i % 2 == 0:
			G.teks(c, q + Vector2(0, 54), "%d m" % i if i == 0 or i >= n - 1 else str(i), 20, G.PUTIH, 1, true)


func _jalan(c: CanvasItem, a: float, b: float, j: int) -> void:
	var w0 := Color(str(JALAN[j][2]))
	G.gradasi(c, Rect2(a, Y - 26, b - a, 150), w0.lightened(0.12), w0.darkened(0.18))
	for i in int((b - a) / 11.0):
		var q := Vector2(a + G.acak(i + j * 50) * (b - a), Y - 16 + G.acak(i * 1.7 + 9) * 32)
		if j == 2:
			G.rumput(c, q, 0.5, 0.0, Color("5d8f42"))
		elif j == 0:
			c.draw_line(q, q + Vector2(5, 0), Color(1, 1, 1, 0.12), 2.0)
		else:
			G.elips(c, q, 2.0 + G.acak(i) * (4.5 if j == 3 else 2.0), 1.8, w0.darkened(0.2) if i % 2 else w0.lightened(0.2))


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 3, 50)
	# garis lapak
	var tj := _px(target)
	var t5 := _px(target + 0.5).x - tj.x
	c.draw_rect(Rect2(tj.x - t5, Y - 24, t5 * 2, 48), Color(KUNYIT, 0.35))
	for i in 6:
		c.draw_rect(Rect2(tj.x - 4, Y - 24 + i * 8, 8, 8), Color.WHITE if i % 2 == 0 else BATA)
	G.garis(c, tj + Vector2(0, -24), tj + Vector2(0, -170), Color("7a5636"), 5)
	var kb := sin(t * 2.2) * 5
	G.poli(c, PackedVector2Array([tj + Vector2(2, -170), tj + Vector2(66, -160 + kb), tj + Vector2(62, -138 + kb), tj + Vector2(2, -134)]), BATA)
	G.label(c, tj + Vector2(0, -192), "Garis %s m" % G.angka(target), 20, KUNYIT)
	for i in jejak.size():
		var q := _px(minf(jejak[i], target + 3.5))
		if i >= jejak.size() - 4:
			G.bulat(c, q + Vector2(0, 14), 13, TINTA_A)
			G.teks(c, q + Vector2(0, 14), str(i + 1), 20, G.PUTIH, 1)
	var p := _px(minf(x, target + 3.6))
	var dorong := fase == "jalan" and w <= _td()
	var px_raka := p if dorong or fase != "jalan" else _px(minf(x, 0.5 * a_dorong * _td() * _td()))
	if fase == "atur" or fase == "buka":
		px_raka = p
	elif fase != "jalan":
		px_raka = _px(0.5 * a_dorong * _td() * _td())
	G.orang(c, px_raka + Vector2(-134, -2), 0.98, RAKA, t, {"dorong": true, "jalan": x * 3.0} if dorong else {"angkat": lulus and fase == "akibat"})
	_gerobak(c, p)
	# gaya
	if fase == "jalan" or fase == "atur":
		var f: float = g_f.nilai if fase == "atur" or dorong else 0.0
		var ges: float = (mu if x < batas else mu2) * massa * GR
		if fase == "atur":
			ges = minf(ges, f)
		if f > 0:
			G.panah(c, p + Vector2(-20, -118), p + Vector2(-20 + 30 + f * 0.62, -118), KUNYIT, 8, "%s N" % G.angka(f))
		if ges > 0:
			G.panah(c, p + Vector2(-118, -8), p + Vector2(-118 - 20 - ges * 0.62, -8), BATA, 8, "gesek %s N" % G.angka(ges) if p.x > 420 else "")
	if titik_v.size() > 1:
		var tm := maxf(4.0, ceilf(w / 4.0) * 4.0)
		var vm := 1.0
		for q in titik_v:
			vm = maxf(vm, q.y)
		G.grafik(c, Rect2(18, 18, 350, 210), {"judul": "Kelajuan (m/s)", "x_label": "detik", "x_maks": tm, "y_maks": ceilf(vm), "seri": [{"warna": KUNYIT, "titik": titik_v}]})
		if fase == "jalan":
			G.label(c, p + Vector2(-40, -160), "%s m/s" % G.angka(v), 22)


const TINTA_A := Color(0.075, 0.15, 0.185, 0.8)


func _gerobak(c: CanvasItem, p: Vector2) -> void:
	G.bayang(c, p + Vector2(-50, 2), 72, 9)
	G.garis(c, p + Vector2(-92, -56), p + Vector2(-122, -66), Color("6b452c"), 7, true)
	# muatan
	var telur := tingkat == 3
	for i in 9:
		var q := p + Vector2(-88 + (i % 5) * 19 + (9 if i > 4 else 0), -70 - (13 if i > 4 else 0))
		if telur:
			G.elips(c, q, 9, 11, Color("f7e3c4") if a_dorong <= a_maks + 0.005 else Color("f2c14e"))
		else:
			G.bulat(c, q, 11, [Color("d9442f"), Color("e8743b"), Color("5fa845")][i % 3])
			G.bulat(c, q + Vector2(-3, -4), 3, Color(1, 1, 1, 0.45))
	G.poli(c, PackedVector2Array([p + Vector2(-104, -66), p + Vector2(4, -66), p + Vector2(-6, -26), p + Vector2(-94, -26)]), Color("b8814e"))
	for i in 3:
		G.garis(c, p + Vector2(-102 + i * 3, -56 + i * 11), p + Vector2(2 - i * 3, -56 + i * 11), Color("8f6038"), 2)
	G.label(c, p + Vector2(-50, -45), "%s kg" % G.angka(massa), 20)
	for k in [-80.0, -20.0]:
		var o := p + Vector2(k, -17)
		G.bulat(c, o, 18, Color("33302e"))
		G.bulat(c, o, 13, Color("c9a26b"))
		var s := x * 6.0
		for j in 3:
			var u := Vector2(13, 0).rotated(s + j * PI / 3.0)
			G.garis(c, o - u, o + u, Color("5b4128"), 3)
		G.bulat(c, o, 4, Color("33302e"))


func _konsep() -> String:
	var ges := mu * massa * GR
	var td := _td()
	return "Saat didorong, ada dua gaya mendatar: dorongan ke depan dan gesekan ke belakang. Selisihnya (resultan) menentukan percepatan:\n[color=#f2b33d]a = (F − f) : m = (%s − %s) : %s = %s m/s²[/color]\nSetelah dilepas, F = 0. Yang tersisa hanya gesekan, jadi gerobak melambat sampai berhenti. Benda tidak berhenti karena \"tenaganya habis\", tetapi karena ada gaya yang melawan geraknya.\n[color=#f2b33d]Kelajuan saat dilepas = a × t = %s m/s[/color]\n[color=#a9c0c6]Penyederhanaan: gesekan dianggap tetap, hambatan udara diabaikan, g = 9,8 m/s².[/color]" % [G.angka(g_f.nilai), G.angka(ges), G.angka(massa), G.angka(g_f.nilai / massa - ges / massa, 2), G.angka((g_f.nilai / massa - ges / massa) * td, 2)]


func _cek() -> Array:
	var m := 10 * rng.randi_range(2, 5)
	var a := rng.randi_range(2, 4)
	var f := 10 * rng.randi_range(2, 4)
	return [
		{"q": "Gerobak %d kg didorong %d N, gaya geseknya %d N. Berapa percepatannya?" % [m, m * a + f, f], "pilihan": ["%d m/s²" % a, "%s m/s²" % G.angka(float(m * a + f) / m), "%d m/s²" % (a * 10)], "benar": 0, "jelas": "Resultan = %d − %d = %d N, lalu dibagi %d kg = %d m/s²." % [m * a + f, f, m * a, m, a]},
		{"q": "Muatan gerobak ditambah, tetapi gaya dorong dan permukaannya tetap. Apa yang terjadi pada percepatannya?", "pilihan": ["Mengecil", "Membesar", "Tetap sama"], "benar": 0, "jelas": "Massa lebih besar, dan gesekannya ikut membesar. Dengan dorongan yang sama, percepatan mengecil."}]


func _isi_benar() -> void:
	g_f.isi(f_ada)
	if g_t != null:
		g_t.isi(t_ada)


func _isi_salah() -> void:
	_isi_benar()
	g_f.isi(f_ada * 0.7)
