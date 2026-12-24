extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Lapak jamu: perbandingan senilai resep (porsi) dan skala peta untuk mengantar pesanan.

const YM := 486.0
const CM := 46.0      # piksel pentas per cm pada peta
const KEC := [12, 15]
const PEMBELI := [{"baju": "5aa9e6", "kulit": "c98f62"}, {"baju": "e0694a", "jilbab": "f3e3c0", "kulit": "d6a074"}, {"baju": "4fb286", "kulit": "a8714a", "kumis": true}, {"baju": "f2b33d", "kulit": "c08457", "topi": "35596a"}]

var p0 := 4
var n := 10
var per := {"kunyit": 25, "gula": 20, "air": 250}   # g, g, ml tiap porsi
var stok := 0
var g_n: Geser
var g_k: Geser
var g_g: Geser
var g_a: Geser
var g_km: Geser
var g_mnt: Geser
# peta
var skala := 50000
var rute := PackedVector2Array()  # cm
var cm_total := 0.0
var kecepatan := 12
var ukur_a := Vector2.INF
var ukur_b := Vector2.INF
var catat: Array = []
# gerak
var w := 0.0
var rasa := [0.0, 0.0, 0.0]


static func info() -> Dictionary:
	return {"id": "rasio", "judul": "Racikan Jamu", "mapel": "matematika", "topik": "rasio", "kelas": 7,
		"tujuan": "Memperbesar resep dengan perbandingan senilai dan membaca skala peta.",
		"cara": ["Baca resep dasar: untuk berapa porsi?", "Atur takaran supaya perbandingannya tetap sama, lalu racik.", "Lihat jarum rasa: bagian mana yang kurang atau berlebih?"],
		"konsep": "Resep n kali porsi berarti setiap bahan juga dikali n."}


func _siapkan() -> void:
	penutur = {"nama": "Mbah Lastri", "gaya": {"baju": "8f4a5f", "kulit": "b57f57", "jilbab": "d9c7a8", "kacamata": true}}
	catat = []
	ukur_a = Vector2.INF
	for k in 500:
		p0 = [4, 5, 6][rng.randi() % 3]
		n = rng.randi_range(7, 24)
		per = {"kunyit": [15, 20, 25, 30][rng.randi() % 4], "gula": [15, 20, 25, 30][rng.randi() % 4], "air": [200, 250][rng.randi() % 2]}
		if n % p0 == 0 and tingkat > 1 or per.kunyit == per.gula:
			continue
		if tingkat == 1 or (n * per.gula % 50 == 0 and n * per.air % 100 == 0):
			break
	stok = n * per.kunyit
	masalah = "Pesanan jamu kunyit asam membludak! Resep Mbah cuma untuk %d porsi. Kalau asal tambah, rasanya bisa pahit atau encer. Pelanggan Mbah lidahnya tajam semua." % p0
	tugas = "Racik jamu untuk %d porsi dengan rasa yang sama persis seperti resep." % n
	petunjuk = [
		"Cari dulu takaran untuk 1 porsi: bagi setiap bahan dengan %d." % p0,
		"%d porsi berarti %d : %d = %s kali resep. Kalikan semua bahan dengan bilangan yang sama." % [n, n, p0, G.angka(float(n) / p0, 2)],
		"Untuk 1 porsi: kunyit %d g, gula %d g, air %d ml. Tinggal dikali %d." % [per.kunyit, per.gula, per.air, n]]
	if tingkat == 2:
		masalah = "Kunyit di keranjang tinggal %d gram dan harus habis hari ini. Mbah mau tahu: bisa jadi berapa porsi, dan berapa gula serta airnya? Hati-hati, timbangan dan gayungnya memakai kg dan liter." % stok
		tugas = "Habiskan %d g kunyit. Tentukan jumlah porsi, gula (kg), dan air (liter)." % stok
		petunjuk = [
			"Resep %d porsi memakai %d g kunyit. Berapa gram untuk 1 porsi?" % [p0, per.kunyit * p0],
			"Porsi = %d : %d. Setelah itu kalikan gula dan air per porsi. Ingat 1 kg = 1.000 g dan 1 liter = 1.000 ml." % [stok, per.kunyit],
			"Bisa jadi %d porsi. Gula per porsi %d g, air per porsi %d ml." % [n, per.gula, per.air]]
	if tingkat == 3:
		_buat_rute()
		masalah = "Balai Dusun Karang memesan %d botol jamu. Yang ada cuma peta lama buatan Kakek Arsa. Ukur jalannya dengan penggaris, hitung jarak sebenarnya, lalu janjikan waktu tiba yang tepat." % n
		tugas = "Siapkan kunyit untuk %d porsi, tentukan jarak sebenarnya dan lama perjalanan (%d km/jam)." % [n, kecepatan]
		petunjuk = [
			"Geser jari di peta dari tikungan ke tikungan untuk mengukur tiap ruas. Jumlahkan semua ruasnya.",
			"Skala 1 : %s artinya 1 cm di peta = %s km sebenarnya. Waktu (menit) = jarak : %d × 60." % [_ribu(skala), G.angka(skala / 100000.0, 2), kecepatan],
			"Panjang rute di peta sekitar %s cm. Kunyit per porsi %d g." % [G.angka(cm_total), per.kunyit]]
	_siap_lagi()


static func _ribu(v: int) -> String:
	return G.angka(v, 0)


func _buat_rute() -> void:
	skala = [25000, 40000, 50000][rng.randi() % 3]
	kecepatan = KEC[rng.randi() % 2]
	for k in 200:
		rute = PackedVector2Array([Vector2(2.2, rng.randf_range(6.5, 8.5))])
		cm_total = 0.0
		var ok := true
		for i in 4:
			var pj := rng.randi_range(5, 9) * 0.5
			var sd: float = [-1.0, 0.25, -0.8, 0.5][i] + rng.randf_range(-0.25, 0.25)
			var q := rute[i] + Vector2(pj, 0).rotated(sd)
			ok = ok and q.x < 15.2 and q.y > 2.2 and q.y < 9.6
			rute.append(q)
			cm_total += pj
		if ok and rute[4].x > 10.5:
			break


func _km() -> float:
	return cm_total * skala / 100000.0


func _buat_panel(p: VBoxContainer) -> void:
	g_n = null
	g_g = null
	g_a = null
	g_km = null
	g_k = null
	if tingkat < 3:
		p.add_child(tabel(["Resep %d porsi" % p0, ""], [["Kunyit", "%d g" % (per.kunyit * p0)], ["Gula merah", "%d g" % (per.gula * p0)], ["Air", "%s ml" % _ribu(per.air * p0)]]))
	if tingkat == 1:
		g_k = geser(p, "Kunyit", 0, 800, 5, per.kunyit * p0, "g")
		g_g = geser(p, "Gula merah", 0, 800, 5, per.gula * p0, "g")
		g_a = geser(p, "Air", 0, 7000, 50, per.air * p0, "ml")
	elif tingkat == 2:
		g_n = geser(p, "Jumlah porsi", 1, 30, 1, p0, "porsi")
		g_g = geser(p, "Gula merah", 0, 1, 0.05, 0.1, "kg")
		g_a = geser(p, "Air", 0, 7, 0.1, 1, "liter")
	else:
		p.add_child(teks_l("Resep %d porsi memakai %d g kunyit." % [p0, per.kunyit * p0], 20, REDUP))
		g_k = geser(p, "Kunyit", 0, 800, 5, per.kunyit * p0, "g")
		g_km = geser(p, "Jarak sebenarnya", 0, 10, 0.1, 1, "km")
		g_mnt = geser(p, "Lama perjalanan", 0, 60, 1, 5, "menit")


func _porsi() -> float:
	return g_n.nilai if g_n != null else float(n)


func _siap_lagi() -> void:
	w = 0.0


func _mulai_jalan() -> void:
	w = 0.0
	var m := _porsi()
	if tingkat < 3:
		var k: float = g_k.nilai if g_k != null else float(stok)
		var fk := 1000.0 if tingkat == 2 else 1.0
		rasa = [k / (m * per.kunyit), g_g.nilai * fk / (m * per.gula), g_a.nilai * fk / (m * per.air)]
	else:
		rasa = [g_k.nilai / (m * per.kunyit), g_km.nilai / _km(), g_mnt.nilai / _menit()]


func _menit() -> float:
	return _km() / kecepatan * 60.0


func _langkah(dt: float) -> void:
	w += dt
	if tingkat < 3:
		if w < 3.0 and int(w * 60) % 8 == 0 and fposmod(w, 1.0) > 0.45:
			percik(Vector2(L * 0.44, YM - 150), "air", 2)
		if w > 1.0 and int(w * 60) % 18 == 0:
			percik(Vector2(L * 0.44 + randf_range(-50, 50), YM - 160), "asap", 1)
		if w > 7.2:
			_nilai_racik()
	elif w > 6.0:
		_nilai_antar()


func _nilai_racik() -> void:
	var beda := 0.0
	for r in rasa:
		beda = maxf(beda, absf(r - 1.0))
	var d := []
	for i in 3:
		d.append([["Kunyit", "Gula merah", "Air"][i], "%s%%" % G.angka(rasa[i] * 100, 0)])
	if tingkat == 2 and g_n.nilai != n:
		gagal("%d g kunyit untuk %d porsi berarti tiap gelas mendapat %s g, padahal resepnya %d g." % [stok, int(g_n.nilai), G.angka(stok / g_n.nilai), per.kunyit], d)
	elif beda <= 0.045:
		berhasil(3 if beda <= 0.012 else 2, "Semua gelas tandas! Kata pelanggan, rasanya persis buatan Mbah Lastri.", d)
	else:
		var kata := []
		if rasa[0] < 0.955: kata.append("kunyitnya kurang")
		if rasa[0] > 1.045: kata.append("terlalu pahit karena kunyitnya berlebih")
		if rasa[1] < 0.955: kata.append("kurang manis")
		if rasa[1] > 1.045: kata.append("kemanisan")
		if rasa[2] < 0.955: kata.append("terlalu pekat dan tidak cukup")
		if rasa[2] > 1.045: kata.append("encer")
		gagal("Pelanggan mengernyit: " + ", ".join(kata) + ".", d)


func _nilai_antar() -> void:
	var d := [["Rute di peta", "%s cm" % G.angka(cm_total)], ["Jarak tempuh", "%s km" % G.angka(_km(), 2)], ["Lama nyatanya", "%s menit" % G.angka(_menit())]]
	if absf(rasa[0] - 1.0) > 0.045:
		gagal("Jamunya %s. Untuk %d porsi, kunyitnya belum sebanding dengan resep." % ["kurang terasa" if rasa[0] < 1 else "terlalu pahit", n], [["Kunyit", "%s%% dari yang perlu" % G.angka(rasa[0] * 100, 0)]])
	elif absf(rasa[1] - 1.0) > 0.06:
		gagal("Perkiraan jarakmu %s km, tetapi roda sepeda mencatat jarak lain. Ukur ulang semua ruas jalannya." % G.angka(g_km.nilai), [["Rute di peta", "ukur lagi"], ["Skala", "1 : " + _ribu(skala)]])
	elif absf(g_mnt.nilai - _menit()) > maxf(1.6, _menit() * 0.06):
		gagal("Jaraknya benar, tetapi janji waktunya meleset. Kamu berjanji %d menit." % int(g_mnt.nilai), d)
	else:
		berhasil(3 if absf(rasa[1] - 1.0) <= 0.03 and absf(g_mnt.nilai - _menit()) <= 1.0 else 2, "Tiba tepat waktu! Warga dusun bertepuk tangan, dan jamunya masih hangat.", d)


# --- peta: mengukur dengan penggaris ---

func _peta() -> Rect2:
	return Rect2(L * 0.5 - 410, 20, 820, 520)


func _ke_px(q: Vector2) -> Vector2:
	return _peta().position + q * CM


func _tempel(p: Vector2) -> Vector2:
	for q in rute:
		if _ke_px(q).distance_to(p) < 30:
			return _ke_px(q)
	return p


func _sentuh(jenis: String, pos: Vector2) -> void:
	if tingkat != 3:
		return
	if jenis == "tekan":
		ukur_a = _tempel(pos)
		ukur_b = ukur_a
	elif ukur_a != Vector2.INF:
		ukur_b = _tempel(pos)
		if jenis == "lepas" and ukur_a.distance_to(ukur_b) > 20:
			sfx("klik")
			for i in rute.size() - 1:
				var a := _ke_px(rute[i])
				var b := _ke_px(rute[i + 1])
				if (a == ukur_a and b == ukur_b or a == ukur_b and b == ukur_a) and not catat.has(i):
					catat.append(i)


# --- gambar ---

func _gambar_latar(c: CanvasItem) -> void:
	if tingkat == 3:
		_latar_peta(c)
		return
	G.langit(c, L, 420, "pagi")
	G.gunung(c, L, 330, 170, Color("86a9ba"), 3.0, true)
	G.tanah(c, L, 320, Color("b89468"))
	for i in 5:
		var x := (i + 0.35) * L / 4.6
		var wr: Color = [Color("e0694a"), Color("4fb286"), Color("f2b33d"), Color("5aa9e6"), Color("b46fa8")][i]
		G.gradasi(c, Rect2(x - 78, 214, 156, 120), Color("8a6a4c"), Color("6d5038"))
		for j in 6:
			G.bulat(c, Vector2(x - 58 + j * 23, 296), 11, [Color("d9442f"), Color("6fae45"), Color("e8b13b")][(i + j) % 3])
		G.kotak(c, Rect2(x - 80, 300, 160, 36), 3, Color("9a7048"))
		for j in 6:
			var a := x - 90 + j * 30
			G.poli(c, PackedVector2Array([Vector2(a + 8, 176), Vector2(a + 34, 176), Vector2(a + 30, 226), Vector2(a, 226)]), wr if j % 2 == 0 else Color("fbf3e0"))
			G.poli(c, G.titik_elips(Vector2(a + 15, 225), 15, 9, 0, PI, 10), wr if j % 2 == 0 else Color("fbf3e0"))
	# umbul-umbul
	var tl := G.kurva(Vector2(-10, 60), Vector2(L * 0.5, 160), Vector2(L + 10, 50), 22)
	G.jalur(c, tl, Color("5b4128"), 2)
	for i in range(1, 22):
		G.poli(c, PackedVector2Array([tl[i] + Vector2(-10, 0), tl[i] + Vector2(10, 0), tl[i] + Vector2(0, 26)]), [KUNYIT, BATA, DAUN, LANGIT][i % 4])


func _latar_peta(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 1600), Color("6b4a30"))
	for i in 12:
		G.gradasi(c, Rect2(-10, i * 56, L + 20, 54), Color("8a6240").lightened(G.acak(i) * 0.08), Color("7a5536"))
	var r := _peta()
	G.kotak(c, r, 6, Color("efe0ba"), Color("c8ae7a"), 3, 14)
	for i in 5:
		G.kotak(c, Rect2(r.position + Vector2(G.acak(i) * 700, G.acak(i + 4) * 420), Vector2(110, 70)), 30, Color("e8d5a6"))
	# sungai, sawah, hutan pada peta
	var sg := G.kurva(r.position + Vector2(3, 60), r.position + Vector2(420, 330), r.position + Vector2(816, 70), 26)
	G.jalur(c, sg, Color("7cb7c9"), 22)
	G.jalur(c, sg, Color("9fd0dc"), 12)
	for i in 16:
		var q := r.position + Vector2(40 + G.acak(i) * 230, 26 + G.acak(i + 40) * 70)
		G.poli(c, PackedVector2Array([q + Vector2(-12, 10), q + Vector2(0, -16), q + Vector2(12, 10)]), Color("7ea36a"))
	for i in 4:
		G.kotak(c, Rect2(r.position + Vector2(560 + (i % 2) * 74, 400 + int(i / 2.0) * 44), Vector2(68, 38)), 3, Color("c5d08a"), Color("a4b56a"), 2)
	for i in rute.size() - 1:
		G.garis(c, _ke_px(rute[i]), _ke_px(rute[i + 1]), Color("a4552f"), 9, true)
	for i in rute.size() - 1:
		G.garis(c, _ke_px(rute[i]), _ke_px(rute[i + 1]), Color("f3c98a"), 4, true)
	# skala batang
	var s := r.position + Vector2(24, 492)
	for i in 4:
		c.draw_rect(Rect2(s + Vector2(i * CM, -8), Vector2(CM, 9)), LATAR if i % 2 == 0 else Color.WHITE)
	G.teks(c, s + Vector2(4 * CM + 14, -5), "4 cm      skala 1 : %s" % _ribu(skala), 22, LATAR)
	# mata angin
	var o := r.position + Vector2(768, 262)
	G.poli(c, PackedVector2Array([o + Vector2(0, -34), o + Vector2(9, 0), o + Vector2(-9, 0)]), BATA)
	G.poli(c, PackedVector2Array([o + Vector2(0, 34), o + Vector2(9, 0), o + Vector2(-9, 0)]), LATAR)
	G.teks(c, o + Vector2(0, -48), "U", 20, LATAR, 1)


func _gambar(c: CanvasItem) -> void:
	if tingkat == 3:
		_gambar_peta(c)
		return
	var m := int(_porsi())
	# pembeli
	var minum := smoothstep(5.0, 6.0, w)
	var bagus := lulus and fase == "akibat"
	for i in 4:
		var x := L * 0.66 + i * L * 0.095
		G.orang(c, Vector2(x, YM + 4 + (absf(sin(t * 5 + i)) * -10 if bagus else 0.0)), 1.45, PEMBELI[i], t + i, {"angkat": bagus})
	G.orang(c, Vector2(L * 0.21, YM + 4), 1.5, penutur.gaya, t)
	# meja lapak
	G.gradasi(c, Rect2(-10, YM - 34, L + 20, 40), Color("dcb27a"), Color("c4935a"))
	G.gradasi(c, Rect2(-10, YM + 6, L + 20, 170), Color("2f6b74"), Color("1c444c"))
	for i in int(L / 60) + 1:
		G.poli(c, PackedVector2Array([Vector2(i * 60, YM + 6), Vector2(i * 60 + 60, YM + 6), Vector2(i * 60 + 30, YM + 34)]), KUNYIT if i % 2 == 0 else Color("f3e3c0"))
	# bahan di mangkuk
	var amt := [_mangkuk(0), _mangkuk(1)]
	for i in 2:
		var q := Vector2(L * (0.06 + i * 0.27), YM - 14)
		if i == 1:
			q.x = L * 0.30
		var sisa := 1.0 - clampf((w - i) / 0.7, 0, 1)
		G.bayang(c, q + Vector2(0, 10), 44, 7)
		for j in int(ceilf(amt[i] * 14.0 * sisa)):
			var o := q + Vector2((j % 5 - 2) * 14 + (int(j / 5.0) % 2) * 6, -20 - int(j / 5.0) * 11)
			if i == 0:
				G.elips(c, o, 10, 6, Color("e08a24"), G.acak(j) * 2.0)
				G.elips(c, o + Vector2(3, -2), 4, 3, Color("f3b556"), 0)
			else:
				G.kotak(c, Rect2(o - Vector2(8, 6), Vector2(16, 11)), 3, Color("7a4426"))
		G.poli(c, G.titik_elips(q + Vector2(0, -14), 44, 28, 0, PI, 16), Color("f3ecdc"))
		G.garis(c, q + Vector2(-44, -14), q + Vector2(44, -14), Color("d8c9a8"), 4)
		# lemparan bahan
		var lt := clampf((w - i - 0.05) / 0.8, 0, 1)
		if lt > 0 and lt < 1:
			for j in 5:
				var s := clampf(lt * 1.4 - j * 0.09, 0, 1)
				var pt := q + Vector2(0, -20)
				var pos := pt.lerp(Vector2(L * 0.44, YM - 150), s) + Vector2(0, -130 * sin(s * PI))
				if s > 0 and s < 1:
					G.elips(c, pos, 10, 7, Color("e08a24") if i == 0 else Color("7a4426"), s * 9)
	_kuali(c, Vector2(L * 0.44, YM - 8))
	# gelas
	var isi := clampf((w - 4.0) / 1.0, 0, 1) * (1.0 - minum * 0.75)
	for i in 4:
		var g := Vector2(L * 0.66 + i * L * 0.095, YM - 12)
		G.kotak(c, Rect2(g + Vector2(-17, -50), Vector2(34, 50)), 6, Color(0.85, 0.95, 0.97, 0.45), Color(1, 1, 1, 0.8), 2)
		if isi > 0.02:
			G.kotak(c, Rect2(g + Vector2(-13, -4 - 42 * isi), Vector2(26, 42 * isi)), 4, _warna_jamu())
	G.label(c, Vector2(L * 0.8, YM + 58), "pesanan %d porsi" % m if tingkat == 1 or fase != "atur" else "porsi: %d" % m, 22, KUNYIT)
	var lk := ["kunyit %d g" % int(g_k.nilai if g_k != null else float(stok)), "gula %s" % (G.angka(g_g.nilai) + " g" if tingkat == 1 else G.angka(g_g.nilai, 2) + " kg")]
	G.label(c, Vector2(maxf(90, L * 0.07), YM + 58), lk[0], 20)
	G.label(c, Vector2(L * 0.30, YM + 58), lk[1], 20)
	if w > 4.6:
		_jarum(c, smoothstep(4.6, 6.6, w))
	else:
		G.label(c, Vector2(L * 0.44 + 20, YM + 104), "air %s" % (G.angka(g_a.nilai) + " ml" if tingkat == 1 else G.angka(g_a.nilai) + " liter"), 20)


func _mangkuk(i: int) -> float:
	var maks := 30.0 * 30.0
	if i == 0:
		return clampf((g_k.nilai if g_k != null else float(stok)) / maks * 1.6, 0.04, 1.4)
	return clampf(g_g.nilai * (1000.0 if tingkat == 2 else 1.0) / maks * 1.6, 0.0, 1.4)


func _warna_jamu() -> Color:
	var pekat: float = clampf(rasa[0] / maxf(rasa[2], 0.05), 0.2, 2.5)
	return Color("f7e6b0").lerp(Color("e39a1e"), clampf(pekat, 0, 1)).lerp(Color("a34f12"), clampf(pekat - 1.0, 0, 1))


func _kuali(c: CanvasItem, p: Vector2) -> void:
	for i in 5:
		var f := 12 + sin(t * 9 + i * 2) * 5
		if fase == "jalan" and w < 5.0:
			G.poli(c, PackedVector2Array([p + Vector2(-46 + i * 22, 2), p + Vector2(-36 + i * 22, -f - 8), p + Vector2(-26 + i * 22, 2)]), Color("ff9d3c") if i % 2 == 0 else Color("ffcf5c"))
	G.kotak(c, Rect2(p + Vector2(-62, -4), Vector2(124, 12)), 4, Color("3a4348"))
	var bd := PackedVector2Array([p + Vector2(-86, -118), p + Vector2(-80, -52), p + Vector2(-52, -16), p + Vector2(52, -16), p + Vector2(80, -52), p + Vector2(86, -118)])
	G.poligrad(c, bd, PackedColorArray([Color("b5623c"), Color("a9552f"), Color("7f3c20"), Color("7f3c20"), Color("8f4626"), Color("a9552f")]))
	G.elips(c, p + Vector2(0, -118), 88, 18, Color("c77a50"))
	G.elips(c, p + Vector2(0, -117), 78, 14, Color("4a2a1b"))
	var lv := clampf((w - 1.8) / 0.8, 0, 1) if fase == "jalan" or fase == "akibat" else 0.0
	if lv > 0:
		G.elips(c, p + Vector2(0, -115), 76 * lv, 12.5 * lv, _warna_jamu())
		for i in 4:
			G.cincin(c, p + Vector2(sin(t * 2 + i * 2) * 44, -115 + cos(t * 1.7 + i) * 5), 3 + (i % 3), Color(1, 1, 1, 0.5), 1.5)
	if w > 2.0 and w < 2.9:
		G.jalur(c, PackedVector2Array([p + Vector2(20, -300), p + Vector2(18, -118)]), Color("a9e2f2", 0.9), 10)
	if w > 2.8 and w < 4.2:
		var s := sin(w * 7) * 40
		G.garis(c, p + Vector2(s, -116), p + Vector2(s * 0.4 + 14, -240), Color("8a5c33"), 8, true)


func _jarum(c: CanvasItem, a: float) -> void:
	var r := Rect2(L * 0.44 - 170, 20, 340, 150)
	G.kotak(c, r, 14, Color(LATAR, 0.93), TEPI, 2)
	for i in 3:
		var y := r.position.y + 28 + i * 47
		G.teks(c, Vector2(r.position.x + 16, y), ["Kunyit", "Manis", "Air"][i], 20, REDUP)
		var x0 := r.position.x + 106
		var lb := 216.0
		G.kotak(c, Rect2(x0, y - 7, lb, 14), 7, TEPI)
		G.kotak(c, Rect2(x0 + lb * 0.5 - 12, y - 7, 24, 14), 4, DAUN)
		var k := clampf(0.5 + (rasa[i] - 1.0) * 1.2, 0.03, 0.97)
		var x := x0 + lb * lerpf(0.03, k, a)
		G.poli(c, PackedVector2Array([Vector2(x, y + 4), Vector2(x - 9, y - 16), Vector2(x + 9, y - 16)]), KUNYIT)


func _gambar_peta(c: CanvasItem) -> void:
	var a0 := _ke_px(rute[0])
	var a1 := _ke_px(rute[4])
	for q in rute:
		G.bulat(c, _ke_px(q), 8, Color("a4552f"))
		G.bulat(c, _ke_px(q), 4, Color.WHITE)
	if fase == "atur" and ukur_a != Vector2.INF and ukur_a.distance_to(ukur_b) > 6:
		var kiri := ukur_a if ukur_b.x >= ukur_a.x else ukur_b
		var d := (ukur_b - ukur_a) * (1.0 if ukur_b.x >= ukur_a.x else -1.0)
		c.draw_set_transform(kiri, d.angle())
		G.kotak(c, Rect2(-6, 2, d.length() + 30, 38), 4, Color(1, 0.88, 0.45, 0.88), Color("a67c1e"), 1)
		for i in int((d.length() + 20) / (CM / 10.0)):
			var pj := 14.0 if i % 10 == 0 else (10.0 if i % 5 == 0 else 6.0)
			c.draw_line(Vector2(i * CM / 10.0, 2), Vector2(i * CM / 10.0, 2 + pj), LATAR, 1.5)
		c.draw_set_transform(Vector2.ZERO)
	G.rumah(c, a0 + Vector2(0, -10), 0.42)
	G.rumah(c, a1 + Vector2(0, -10), 0.42, Color("d9e2d0"), Color("35796b"))
	G.label(c, a0 + Vector2(0, 28), "Lapak", 20)
	G.label(c, a1 + Vector2(0, 28), "Dusun Karang", 20)
	for i in catat:
		var tg := (_ke_px(rute[i]) + _ke_px(rute[i + 1])) * 0.5
		var nr := (rute[i + 1] - rute[i]).normalized().orthogonal() * 26
		if fase == "atur" and tg.distance_to((ukur_a + ukur_b) * 0.5) < 4:
			continue
		G.label(c, tg + nr, "%s cm" % G.angka(rute[i].distance_to(rute[i + 1])), 20, KUNYIT)
	if fase == "atur" and ukur_a != Vector2.INF and ukur_a.distance_to(ukur_b) > 6:
		var ar := ukur_b - ukur_a if ukur_b.x >= ukur_a.x else ukur_a - ukur_b
		G.label(c, (ukur_a + ukur_b) * 0.5 + ar.normalized().orthogonal() * 28, "%s cm" % G.angka(ar.length() / CM), 22, KUNYIT)
	if fase == "atur" and catat.is_empty():
		G.label(c, Vector2(L * 0.5, 566), "Geser jari dari tikungan ke tikungan untuk mengukur", 20, G.PUTIH)
	if fase == "jalan" or fase == "akibat":
		var f := clampf(w / 5.6, 0, 1)
		var sisa := f * cm_total
		var p := a1
		var k := 1.0
		for i in 4:
			var pj := rute[i].distance_to(rute[i + 1])
			if sisa <= pj:
				p = _ke_px(rute[i].lerp(rute[i + 1], sisa / pj))
				k = signf(rute[i + 1].x - rute[i].x)
				break
			sisa -= pj
		_sepeda(c, p + Vector2(0, -4), k)
		var r := Rect2(L * 0.5 - 290, 556, 580, 84)
		G.kotak(c, r, 14, Color(LATAR, 0.93), TEPI, 2)
		G.teks(c, r.position + Vector2(20, 26), "Jarak tempuh", 20, REDUP)
		G.teks(c, r.position + Vector2(20, 58), "%s km" % G.angka(_km() * f, 2), 26)
		G.teks(c, r.position + Vector2(215, 26), "Waktu", 20, REDUP)
		G.teks(c, r.position + Vector2(215, 58), "%s menit" % G.angka(_menit() * f), 26)
		G.teks(c, r.position + Vector2(400, 26), "Janjimu", 20, REDUP)
		G.teks(c, r.position + Vector2(400, 58), "%d menit" % int(g_mnt.nilai), 26, KUNYIT)


func _sepeda(c: CanvasItem, p: Vector2, k: float) -> void:
	for x in [-14.0, 14.0]:
		G.cincin(c, p + Vector2(x, -10), 10, LATAR, 3)
		var u := Vector2(9, 0).rotated(t * 8)
		G.garis(c, p + Vector2(x, -10) - u, p + Vector2(x, -10) + u, LATAR, 1.5)
	G.jalur(c, PackedVector2Array([p + Vector2(-14 * k, -10), p + Vector2(-4 * k, -26), p + Vector2(10 * k, -26), p + Vector2(14 * k, -10), p + Vector2(0, -10), p + Vector2(-4 * k, -26)]), BATA, 3)
	G.poli(c, PackedVector2Array([p + Vector2(-9 * k, -28), p + Vector2(3 * k, -28), p + Vector2(6 * k, -48), p + Vector2(-3 * k, -50)]), LANGIT)
	G.garis(c, p + Vector2(3 * k, -44), p + Vector2(12 * k, -32), Color("c98f62"), 4)
	G.wajah(c, p + Vector2(3 * k, -60), 9, {"baju": "5aa9e6"}, t, false)


func _konsep() -> String:
	if tingkat == 3:
		return "Skala 1 : %s artinya 1 cm di peta mewakili %s cm sebenarnya, yaitu %s km.\n[color=#f2b33d]jarak sebenarnya = %s cm × %s km = %s km[/color]\nWaktu dan jarak juga sebanding kalau kecepatannya tetap:\n[color=#f2b33d]waktu = %s km : %d km/jam × 60 = %s menit[/color]\nKunyit pun begitu: %d g untuk %d porsi berarti %d g untuk 1 porsi, dan %d g untuk %d porsi.\n[color=#a9c0c6]Penyederhanaan: kecepatan sepeda dianggap tetap dan jalannya datar.[/color]" % [_ribu(skala), _ribu(skala), G.angka(skala / 100000.0, 2), G.angka(cm_total), G.angka(skala / 100000.0, 2), G.angka(_km(), 2), G.angka(_km(), 2), kecepatan, G.angka(_menit()), per.kunyit * p0, p0, per.kunyit, per.kunyit * n, n]
	return "Rasa ditentukan oleh perbandingan bahan, bukan oleh jumlahnya. Supaya rasanya sama, semua bahan dikali bilangan yang sama. Ini perbandingan senilai:\n[color=#f2b33d]%d porsi : %d porsi = %d g : %d g kunyit = %d g : %d g gula[/color]\nCara aman: cari dulu nilai satu porsi, lalu kalikan.\n[color=#f2b33d]kunyit = %d : %d × %d = %d g[/color]\nMenambah setiap bahan dengan jumlah gram yang sama (misalnya semua +50 g) justru mengubah perbandingannya." % [p0, n, per.kunyit * p0, per.kunyit * n, per.gula * p0, per.gula * n, per.kunyit * p0, p0, n, per.kunyit * n]


func _cek() -> Array:
	var a := rng.randi_range(3, 6)
	var b := a + rng.randi_range(2, 5)
	var g := rng.randi_range(3, 8) * 10
	var s: Array = [["1 : 20.000", 0.2], ["1 : 50.000", 0.5], ["1 : 100.000", 1.0]][rng.randi() % 3]
	var cm := rng.randi_range(3, 8)
	return [
		{"q": "Sambal untuk %d porsi memakai %d g cabai. Berapa cabai untuk %d porsi?" % [a, a * g, b], "pilihan": ["%d g" % (b * g), "%d g" % (a * g + b - a), "%d g" % (a * g * b)], "benar": 0, "jelas": "Satu porsi %d g, jadi %d × %d = %d g." % [g, b, g, b * g]},
		{"q": "Di peta berskala %s, jarak dua desa %d cm. Berapa jarak sebenarnya?" % [s[0], cm], "pilihan": ["%s km" % G.angka(cm * s[1]), "%s km" % G.angka(cm * s[1] * 10), "%s km" % G.angka(cm * s[1] / 10.0, 2)], "benar": 0, "jelas": "1 cm mewakili %s km, jadi %d × %s = %s km." % [G.angka(s[1]), cm, G.angka(s[1]), G.angka(cm * s[1])]}]


func _isi_benar() -> void:
	if g_n != null:
		g_n.isi(n)
	if g_k != null:
		g_k.isi(per.kunyit * n)
	if g_g != null:
		g_g.isi(per.gula * n / (1000.0 if tingkat == 2 else 1.0))
		g_a.isi(per.air * n / (1000.0 if tingkat == 2 else 1.0))
	if g_km != null:
		for i in 4:
			_sentuh("tekan", _ke_px(rute[i]))
			_sentuh("lepas", _ke_px(rute[i + 1]))
		g_km.isi(_km())
		g_mnt.isi(_menit())


func _isi_salah() -> void:
	# kesalahan umum: menambah gram yang sama / lupa mengalikan
	if g_k != null:
		g_k.isi(per.kunyit * p0 + (n - p0))
	if g_n != null:
		g_n.isi(p0)
	if g_g != null:
		g_g.isi(per.gula * p0 / (1000.0 if tingkat == 2 else 1.0))
