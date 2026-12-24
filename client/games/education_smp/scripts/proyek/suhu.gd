extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Dapur Mbah Lastri: suhu campuran (asas Black) dan pendinginan lewat dinding wadah (penghantar/penyekat).

const KALOR := 4200.0      # J/(kg K)
const H_UDARA := 10.0      # W/(m2 K), pelepasan kalor permukaan luar ke udara tenang
const LUAS := 0.09         # m2
const WADAH := [["Panci aluminium", 205.0, 0.002, "b9c4ca"], ["Gerabah", 0.9, 0.01, "b5623c"], ["Ember kayu", 0.15, 0.02, "9a6a3f"], ["Termos", 0.0011, 0.002, "3f8f86"]]
const BAHAN := [["Kain", 0.05, 3, "c9785a"], ["Sabut kelapa", 0.045, 4, "8f6a3c"], ["Gabus", 0.035, 8, "f0ede4"]]
const YM := 520.0

var tp := 90.0
var td := 26.0
var tu := 27.0
var m_total := 2.0
var target := 40.0
var menit := 0.0
var awal_maks := 100.0
var biaya_maks := 0
var kunci := {}
var g_p: Geser
var g_d: Geser
var g_w: Pilihan
var g_t: Geser
var w := 0.0
var ap := 0.0
var ad := 0.0
var suhu := 27.0
var suhu_awal := 0.0
var lalu := 0.0
var titik := PackedVector2Array()


static func info() -> Dictionary:
	return {"id": "suhu", "judul": "Dapur Mbah Lastri", "mapel": "ipa", "topik": "suhu_kalor", "kelas": 7,
		"tujuan": "Membuat campuran air bersuhu tepat dan menjaganya tetap hangat sampai tujuan.",
		"cara": ["Baca suhu air termos dan air kendi.", "Atur banyaknya masing-masing (dan wadahnya), lalu tuang.", "Baca termometer. Terlalu panas atau dingin? Atur lagi."],
		"konsep": "Kalor yang dilepas air panas sama dengan kalor yang diterima air dingin."}


static func campur(m1: float, t1: float, m2: float, t2: float) -> float:
	return (m1 * t1 + m2 * t2) / maxf(m1 + m2, 0.0001)


## Koefisien perpindahan kalor dinding berlapis: 1/U = 1/h + tebal/k + tebal2/k2
static func koef_u(k1: float, d1: float, k2 := 1.0, d2 := 0.0) -> float:
	return 1.0 / (1.0 / H_UDARA + d1 / k1 + d2 / k2)


## Suhu setelah `mnt` menit (hukum pendinginan Newton).
static func dingin(t0: float, luar: float, massa: float, u: float, mnt: float) -> float:
	return luar + (t0 - luar) * exp(-u * LUAS * mnt * 60.0 / (massa * KALOR))


func _u(idx: int, tebal: float) -> float:
	if tingkat == 3:
		return koef_u(WADAH[0][1], WADAH[0][2], BAHAN[idx][1], tebal * 0.01)
	return koef_u(WADAH[idx][1], WADAH[idx][2])


func _siapkan() -> void:
	penutur = {"nama": "Mbah Lastri", "gaya": {"baju": "8f4a5f", "kulit": "b57f57", "jilbab": "d9c7a8", "kacamata": true}}
	for n in 300:
		tp = float(rng.randi_range(16, 19) * 5)
		td = float(rng.randi_range(22, 28))
		tu = float(rng.randi_range(26, 30))
		var mp := rng.randi_range(6, 30) * 0.05
		m_total = rng.randi_range(4, 7) * 0.5 if tingkat == 1 else rng.randi_range(3, 5) * 0.5
		kunci = {"p": mp, "d": m_total - mp, "w": 0, "t": 0.0}
		if m_total - mp < 0.2:
			continue
		var t0 := campur(mp, tp, m_total - mp, td)
		menit = 0.0
		if tingkat == 1:
			target = t0
			if t0 < 33 or t0 > 62:
				continue
		else:
			menit = float(rng.randi_range(3, 6) * 10 if tingkat == 2 else rng.randi_range(6, 9) * 10)
			kunci.w = rng.randi_range(2, 3) if tingkat == 2 else rng.randi_range(0, 2)
			kunci.t = 0.0 if tingkat == 2 else rng.randi_range(4, 9) * 0.5
			target = dingin(t0, tu, m_total, _u(kunci.w, kunci.t), menit)
			awal_maks = ceilf(t0 + 0.6)
			biaya_maks = int(ceilf(BAHAN[kunci.w][2] * kunci.t)) if tingkat == 3 else 0
			if t0 < 42 or t0 > 68 or t0 - target < 2.0 and tingkat == 3:
				continue
			# pilihan gampang (tanpa sekat baik) harus gagal
			if absf(dingin(t0 + 1.0, tu, m_total, _u(0, 0.0), menit) - target) < 2.5:
				continue
		break
	target = roundf(target * 2.0) / 2.0
	if tingkat == 1:
		masalah = "Mbah mau membuat adonan apem untuk kenduri. Raginya manja: airnya harus hangat pas. Kepanasan raginya mati, kedinginan adonannya tidak naik. Termometer sudah ada, tinggal kalian yang menakar."
		tugas = "Buat %s kg air bersuhu %s °C (selisih paling jauh 1,5 °C)." % [G.angka(m_total), G.angka(target)]
	elif tingkat == 2:
		masalah = "Wedang jahe ini untuk warga yang kerja bakti di seberang sungai. Jalannya %d menit! Kalau dimasukkan ke wadah yang salah, sampai sana sudah dingin. Tapi jangan juga terlalu panas, nanti tumpah melukai kalian." % int(menit)
		tugas = "%s kg air, saat berangkat paling panas %s °C, dan %s °C (±1,5) setelah %d menit." % [G.angka(m_total), G.angka(awal_maks), G.angka(target), int(menit)]
	else:
		masalah = "Termosnya pecah. Tinggal panci aluminium, padahal wedang ini harus sampai ke balai desa %d menit lagi. Bungkus pancinya dengan sesuatu. Uang kembalian Mbah cuma Rp%d.000." % [int(menit), biaya_maks]
		tugas = "%s kg air, berangkat maks. %s °C, tiba %s °C (±1,5) setelah %d menit. Biaya maks. Rp%d.000." % [G.angka(m_total), G.angka(awal_maks), G.angka(target), int(menit), biaya_maks]
	var t_camp := campur(kunci.p, tp, kunci.d, td)
	petunjuk = [
		"Suhu campuran selalu di antara %s °C dan %s °C, lebih dekat ke air yang jumlahnya lebih banyak." % [G.angka(td), G.angka(tp)],
		"Kalor lepas = kalor terima: m panas × (%s − T) = m dingin × (T − %s). Jumlah keduanya harus %s kg." % [G.angka(tp), G.angka(td), G.angka(m_total)] if tingkat == 1 else "Bahan yang sulit menghantarkan kalor (k kecil) dan lapisan yang tebal membuat wedang tetap hangat. Aluminium menghantarkan kalor sangat baik.",
		"Coba air panas sekitar %s kg%s." % [G.angka(snappedf(kunci.p, 0.1), 1), "" if tingkat == 1 else (" (campuran kira-kira %s °C) dalam %s" % [G.angka(t_camp, 0), WADAH[kunci.w][0].to_lower()] if tingkat == 2 else " dan %s setebal sekitar %s cm" % [BAHAN[kunci.w][0].to_lower(), G.angka(roundf(kunci.t))])]]
	_kosongkan()


func _buat_panel(p: VBoxContainer) -> void:
	g_w = null
	g_t = null
	g_p = geser(p, "Air panas (%s °C)" % G.angka(tp), 0, 3.5, 0.05, 0.5, "kg", _ubah)
	g_d = geser(p, "Air kendi (%s °C)" % G.angka(td), 0, 3.5, 0.05, 0.5, "kg", _ubah)
	if tingkat == 2:
		g_w = pilihan(p, "Wadah", ["Panci alum.", "Gerabah", "Ember kayu", "Termos"], 0, _ubah)
	elif tingkat == 3:
		g_w = pilihan(p, "", ["Kain", "Sabut", "Gabus"], 0, _ubah, 3)
		g_t = geser(p, "Tebal bungkus", 0, 6, 0.5, 0, "cm", _ubah)


func _ubah(_v) -> void:
	if tingkat == 3 and is_instance_valid(g_t):
		g_t._l.text = "%s cm, Rp%s" % [G.angka(g_t.nilai), G.angka(_biaya() * 1000.0)]


func _biaya() -> float:
	return BAHAN[g_w.idx][2] * g_t.nilai if tingkat == 3 else 0.0


func _boleh_jalan() -> String:
	if g_p.nilai + g_d.nilai < 0.1:
		return "Wadahnya masih kosong. Takar dulu airnya."
	if _biaya() > biaya_maks + 0.01:
		return "Biaya bungkusnya Rp%s, uangnya cuma Rp%d.000." % [G.angka(_biaya() * 1000.0), biaya_maks]
	return ""


func _kosongkan() -> void:
	w = 0.0
	ap = 0.0
	ad = 0.0
	suhu = tu
	lalu = 0.0
	titik = PackedVector2Array()


func _siap_lagi() -> void:
	_kosongkan()


func _mulai_jalan() -> void:
	_kosongkan()
	suhu_awal = campur(g_p.nilai, tp, g_d.nilai, td)


func _langkah(dt: float) -> void:
	w += dt
	var a := clampf((w - 0.5) / 1.3, 0, 1)
	var b := clampf((w - 2.4) / 1.3, 0, 1)
	ap = g_p.nilai * a
	ad = g_d.nilai * b
	if ap + ad > 0.0:
		suhu = campur(ap, tp, ad, td)
	if (a > 0 and a < 1) or (b > 0 and b < 1):
		if int(w * 60) % 5 == 0:
			percik(Vector2(L * 0.5, _muka()), "air", 1)
	if w > 4.4 and menit > 0.0:
		if titik.is_empty():
			titik.append(Vector2(0, suhu_awal))
		lalu = minf(menit, (w - 4.4) / 5.0 * menit)
		suhu = dingin(suhu_awal, tu, g_p.nilai + g_d.nilai, _u(g_w.idx, g_t.nilai if g_t != null else 0.0), lalu)
		if int(w * 60) % 6 == 0:
			titik.append(Vector2(lalu, suhu))
	if suhu > 45 and int(w * 60) % 22 == 0 and w > 0.6:
		percik(Vector2(L * 0.5 + randf_range(-50, 50), _muka() - 10), "asap", 1)
	if w >= (4.6 if menit == 0.0 else 9.4 + dt):
		_nilai()


func _nilai() -> void:
	var m := g_p.nilai + g_d.nilai
	var beda := suhu - target
	var d := [["Jumlah air", G.angka(m, 2) + " kg"], ["Suhu campuran", G.angka(suhu_awal) + " °C"]]
	if menit > 0.0:
		d.append(["Tiba", G.angka(suhu) + " °C"])
	d.append(["Diminta", G.angka(target) + " °C"])
	if absf(m - m_total) > 0.051:
		gagal("Airnya %s kg, padahal yang diminta %s kg." % [G.angka(m, 2), G.angka(m_total)], d)
	elif menit > 0.0 and suhu_awal > awal_maks + 0.05:
		gagal("Terlalu panas saat dibawa: %s °C. Batas amannya %s °C. Jaga hangatnya lewat wadah, bukan dengan air mendidih." % [G.angka(suhu_awal), G.angka(awal_maks)], d)
	elif absf(beda) <= 1.5:
		berhasil(3 if absf(beda) <= 0.6 else (2 if absf(beda) <= 1.0 else 1), "Pas! Selisihnya cuma %s °C. Kata Mbah, tanganmu tangan juru masak." % G.angka(absf(beda)), d)
	elif beda > 0:
		gagal("Kepanasan %s °C." % G.angka(beda) + (" Raginya bisa mati." if menit == 0.0 else " Kurangi air panasnya."), d)
	else:
		gagal("Kurang hangat %s °C." % G.angka(-beda) + (" Tambah bagian air panas." if menit == 0.0 else " Kalornya bocor lewat dinding wadah selama perjalanan."), d)


func _muka() -> float:
	return YM - 26 - (ap + ad) / 3.5 * 120.0


func _gambar_latar(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 1000), Color("7a5236"))
	G.gradasi(c, Rect2(-10, 0, L + 20, 496), Color("a8764a"), Color("c99a63"))
	for i in int(L / 56) + 1:
		c.draw_line(Vector2(i * 56, -100), Vector2(i * 56, 496), Color("8d6039"), 2.0, true)
		for j in 3:
			G.elips(c, Vector2(i * 56 + 14 + G.acak(i + j) * 28, 60 + j * 140 + G.acak(i * 3 + j) * 70), 5, 9, Color(0.45, 0.28, 0.14, 0.99))
	# jendela berpemandangan
	var r := Rect2(L * 0.5 - 116, 40, 232, 150)
	G.kotak(c, r.grow(10), 6, Color("6b452c"), Color.TRANSPARENT, 0, 10)
	G.gradasi(c, r, Color("8ccbe0"), Color("f6ecc9"))
	G.poligrad(c, PackedVector2Array([Vector2(r.position.x, 150), Vector2(r.position.x + 90, 92), Vector2(r.position.x + 180, 150)]), PackedColorArray([Color("9ab8c4"), Color("7d9fb0"), Color("9ab8c4")]))
	G.gradasi(c, Rect2(r.position.x, 146, 232, 44), Color("93b85c"), Color("6f9a45"))
	for i in 9:
		G.padi(c, Vector2(r.position.x + 16 + i * 25, 186), 0.7, 0.0, 0.5)
	G.garis(c, Vector2(L * 0.5, 40), Vector2(L * 0.5, 190), Color("6b452c"), 8)
	G.garis(c, Vector2(r.position.x, 115), Vector2(r.end.x, 115), Color("6b452c"), 6)
	# rak
	if L > 1000 or tingkat == 1:
		for s in [70.0]:
			G.kotak(c, Rect2(s - 40, 206, 200, 12), 3, Color("6b452c"), Color.TRANSPARENT, 0, 5)
			for i in 4:
				var q := Vector2(s - 10 + i * 45, 206)
				G.kotak(c, Rect2(q + Vector2(-15, -42), Vector2(30, 42)), 6, [Color("d9a441"), Color("b5623c"), Color("6f9a45"), Color("e8d9b8")][i])
				G.kotak(c, Rect2(q + Vector2(-17, -50), Vector2(34, 11)), 4, Color("5b4128"))
	# meja
	G.gradasi(c, Rect2(-10, YM - 26, L + 20, 66), Color("d8a566"), Color("b98348"))
	G.gradasi(c, Rect2(-10, YM + 40, L + 20, 14), Color("8a5c33"), Color("6f4826"))
	G.gradasi(c, Rect2(-10, YM + 54, L + 20, 90), Color("5c3e28"), Color("3c2819"))
	for i in 9:
		c.draw_line(Vector2(G.acak(i) * L, YM - 14 + i * 5.5), Vector2(G.acak(i) * L + 130, YM - 14 + i * 5.5), Color(0.5, 0.3, 0.12, 0.25), 2.0, true)


func _tuang(mulai_t: float) -> float:
	return clampf(minf((w - mulai_t) / 0.4, (mulai_t + 1.9 - w) / 0.4), 0, 1) if fase == "jalan" else 0.0


func _gambar(c: CanvasItem) -> void:
	var tg := Vector2(L * 0.5, YM)
	_wadah(c, tg)
	# termos & kendi
	var a := _tuang(0.05)
	var b := _tuang(1.95)
	var pa := Vector2(L * 0.2, YM).lerp(Vector2(L * 0.5 - 128, 268), smoothstep(0, 1, a))
	var pb := Vector2(L * 0.8, YM).lerp(Vector2(L * 0.5 + 128, 268), smoothstep(0, 1, b))
	if a >= 1.0:
		_aliran(c, Vector2(L * 0.5 - 24, 246), Color("f3b08a"))
	if b >= 1.0:
		_aliran(c, Vector2(L * 0.5 + 24, 252), Color("8fd3ea"))
	G.bayang(c, Vector2(pa.x, YM + 2), 46 * (1.0 - a * 0.5), 8)
	c.draw_set_transform(pa, a * 1.2)
	G.gradasi_x(c, Rect2(-36, -140, 72, 138), Color("c94f43"), Color("8f2f2a"))
	G.kotak(c, Rect2(-40, -12, 80, 12), 5, Color("3a2c26"))
	G.kotak(c, Rect2(-40, -148, 80, 14), 5, Color("d9dee0"))
	G.kotak(c, Rect2(-24, -174, 48, 28), 8, Color("d9dee0"))
	G.jalur(c, G.kurva(Vector2(-36, -120), Vector2(-76, -80), Vector2(-36, -34), 12), Color("d9dee0"), 8)
	for i in 4:
		G.bulat(c, Vector2(0, -76) + Vector2(0, -15).rotated(i * PI / 2), 10, Color("f7d9a0"))
	G.bulat(c, Vector2(0, -76), 7, Color("d98a3a"))
	c.draw_set_transform(pb, -b * 1.2)
	G.poli(c, PackedVector2Array([Vector2(26, -112), Vector2(-60, -128), Vector2(-62, -118), Vector2(-20, -74)]), Color("a65a36"))
	G.elips(c, Vector2(0, -58), 52, 56, Color("b9683f"))
	G.elips(c, Vector2(-14, -74), 20, 24, Color("cd8156"))
	G.kotak(c, Rect2(-16, -152, 32, 50), 6, Color("b9683f"))
	G.kotak(c, Rect2(-22, -158, 44, 12), 5, Color("9c5230"))
	G.jalur(c, G.titik_elips(Vector2(0, -48), 51, 9, 0.1, PI - 0.1, 14), Color("8a4527"), 3)
	c.draw_set_transform(Vector2.ZERO)
	if a < 0.05:
		G.label(c, Vector2(L * 0.2, YM + 26), "air panas %s °C" % G.angka(tp), 20, Color("ffc9a8"))
	if b < 0.05:
		G.label(c, Vector2(L * 0.8, YM + 26), "air kendi %s °C" % G.angka(td), 20, Color("b8e4f4"))
	_termometer(c, Vector2(L * 0.5 + 152, YM - 34))
	if menit > 0.0:
		var ts := titik.duplicate()
		G.grafik(c, Rect2(14, 14, L * 0.5 - 144, 236), {"judul": "Suhu (°C)", "x_label": "menit", "x_maks": menit, "bagi_x": 2, "y_maks": 100, "bagi_y": 4, "seri": [{"warna": BATA, "titik": ts}], "target": [target, "target %s" % G.angka(target)]})
		var jm := Vector2(L - 104, 112)
		G.bulat(c, jm, 66, Color("6b452c"))
		G.bulat(c, jm, 58, Color("fbf6ea"))
		for i in 12:
			var u := Vector2.UP.rotated(i * TAU / 12)
			G.garis(c, jm + u * 48, jm + u * 54, LATAR, 3)
		G.poli(c, _juring(jm, 44, menit / 60.0), Color(KUNYIT, 0.4))
		G.garis(c, jm, jm + Vector2.UP.rotated(lalu / 60.0 * TAU) * 44, BATA, 5, true)
		G.bulat(c, jm, 5, LATAR)
		G.label(c, jm + Vector2(0, 88), "%d / %d menit" % [int(lalu), int(menit)], 20)
		G.label(c, Vector2(L * 0.5, 612), "udara luar %s °C" % G.angka(tu), 20, REDUP)


func _juring(p: Vector2, r: float, bagian: float) -> PackedVector2Array:
	var a := PackedVector2Array([p])
	bagian = minf(bagian, 0.999)
	for i in 25:
		a.append(p + Vector2.UP.rotated(TAU * bagian * i / 24.0) * r)
	return a


func _aliran(c: CanvasItem, dari: Vector2, wr: Color) -> void:
	var y := _muka()
	G.jalur(c, PackedVector2Array([dari, dari + Vector2(sin(t * 20) * 1.5, (y - dari.y) * 0.5), Vector2(dari.x, y)]), wr, 11)
	G.jalur(c, PackedVector2Array([dari + Vector2(-2, 0), Vector2(dari.x - 2, y)]), Color(1, 1, 1, 0.5), 3)


func _warna_suhu(s: float) -> Color:
	return Color("5fb8dc").lerp(Color("e8c06a"), clampf((s - 22) / 24.0, 0, 1)).lerp(Color("e2664a"), clampf((s - 46) / 40.0, 0, 1))


func _wadah(c: CanvasItem, p: Vector2) -> void:
	var i := g_w.idx if g_w != null and tingkat == 2 else 0
	var wr := Color(str(WADAH[i][3])) if tingkat > 1 else Color("dfe7ea")
	var tb := 8.0 + (8.0 if i == 2 else (4.0 if i == 1 else 0.0))
	var bung := g_t.nilai * 7.0 if g_t != null else 0.0
	G.bayang(c, p + Vector2(0, 2), 120 + bung, 13)
	var r := Rect2(p.x - 100, p.y - 176, 200, 172)
	if bung > 0.0:
		var wb := Color(str(BAHAN[g_w.idx][3]))
		G.kotak(c, Rect2(r.position.x - bung, r.position.y + 22, 200 + bung * 2, 154 + bung * 0.25), 18 + bung * 0.3, wb)
		for k in 7:
			c.draw_line(Vector2(r.position.x - bung + 4, r.position.y + 42 + k * 18), Vector2(r.position.x - 3, r.position.y + 36 + k * 18), wb.darkened(0.2), 2, true)
			c.draw_line(Vector2(r.end.x + 3, r.position.y + 36 + k * 18), Vector2(r.end.x + bung - 4, r.position.y + 42 + k * 18), wb.darkened(0.2), 2, true)
	# penampang wadah: dinding + isi terlihat
	G.kotak(c, r, 20, wr.darkened(0.12))
	G.kotak(c, Rect2(r.position + Vector2(tb, -4), r.size - Vector2(tb * 2, tb - 4)), 14, Color("2c3f47"))
	if ap + ad > 0.01:
		var y := _muka()
		var ws := _warna_suhu(suhu)
		G.laut(c, Rect2(r.position.x + tb, y, 200 - tb * 2, r.end.y - tb - y), t * 2.0, ws.lightened(0.15), ws.darkened(0.15), 2.5)
	G.kotak(c, Rect2(r.position + Vector2(-8, -6), Vector2(216, 12)), 6, wr.lightened(0.12))
	if i == 3 and tingkat == 2:
		G.kotak(c, Rect2(r.position + Vector2(-14, 20), Vector2(14, 140)), 6, wr)
		G.kotak(c, Rect2(Vector2(r.end.x, r.position.y + 20), Vector2(14, 140)), 6, wr)
	if tingkat != 2 or i == 0:
		for k in [-1.0, 1.0]:
			G.jalur(c, G.kurva(Vector2(p.x + k * (100 + bung), p.y - 138), Vector2(p.x + k * (134 + bung), p.y - 122), Vector2(p.x + k * (100 + bung), p.y - 104), 10), wr.darkened(0.3), 8)
	# panah kalor bocor saat perjalanan
	if lalu > 0.0 and fase == "jalan":
		var bocor := _u(g_w.idx, g_t.nilai if g_t != null else 0.0) * LUAS * (suhu - tu)
		var pj := clampf(bocor * 1.9, 0, 62)
		for k in 3:
			var y2 := p.y - 40 - k * 36
			var ge := fposmod(t * 1.5 + k * 0.3, 1.0) * 8
			G.panah(c, Vector2(p.x - 106 - bung - ge, y2), Vector2(p.x - 110 - bung - ge - pj, y2), Color("ff9d5c"), 6)
		G.label(c, Vector2(p.x, p.y + 26), "kalor lepas %s joule per detik" % G.angka(bocor, 0), 20, Color("ffc08f"))
	elif ap + ad > 0.01:
		G.label(c, Vector2(p.x, p.y + 26), "%s kg" % G.angka(ap + ad, 2), 20)
	elif tingkat == 2:
		G.label(c, Vector2(p.x, p.y + 26), str(WADAH[i][0]), 20)


func _termometer(c: CanvasItem, p: Vector2) -> void:
	var tg := 210.0
	G.kotak(c, Rect2(p.x - 30, p.y - tg - 26, 92, tg + 62), 14, Color("fbf6ea"), Color("6b452c"), 3, 6)
	G.kotak(c, Rect2(p.x - 9, p.y - tg, 18, tg), 9, Color("d5dfe2"))
	var h := clampf(suhu / 100.0, 0, 1) * (tg - 20)
	var ws := Color("d6433a")
	c.draw_rect(Rect2(p.x - 5, p.y - h, 10, h + 6), ws)
	G.bulat(c, p + Vector2(0, 10), 16, ws)
	G.bulat(c, p + Vector2(-5, 5), 4, Color(1, 1, 1, 0.6))
	for i in 5:
		var y := p.y - i * 25 / 100.0 * (tg - 20)
		G.garis(c, Vector2(p.x + 11, y), Vector2(p.x + 18, y), LATAR, 2)
		G.teks(c, Vector2(p.x + 21, y), str(i * 25), 16 + 4, LATAR)
	var yt := p.y - target / 100.0 * (tg - 20)
	G.poli(c, PackedVector2Array([Vector2(p.x - 9, yt), Vector2(p.x - 26, yt - 9), Vector2(p.x - 26, yt + 9)]), Color("2f9e6e"))
	G.label(c, Vector2(p.x + 12, p.y - tg - 48), "%s °C" % G.angka(suhu), 24, G.PUTIH)


func _konsep() -> String:
	var s := "Air panas melepas kalor, air dingin menerimanya, sampai suhunya sama. Ini asas Black:\n[color=#f2b33d]m panas × c × (T panas − T) = m dingin × c × (T − T dingin)[/color]\n[color=#f2b33d]T = (%s × %s + %s × %s) : %s = %s °C[/color]\n" % [G.angka(g_p.nilai, 2), G.angka(tp), G.angka(g_d.nilai, 2), G.angka(td), G.angka(g_p.nilai + g_d.nilai, 2), G.angka(suhu_awal)]
	if tingkat > 1:
		s += "Selama perjalanan kalor bocor lewat dinding ke udara. Aluminium adalah penghantar (konduktor), sedangkan kayu, sabut, gabus, dan ruang hampa termos adalah penyekat (isolator). Makin tebal penyekat dan makin kecil selisih suhu, makin lambat kalor bocor.\n"
	else:
		s += "Suhunya bukan rata-rata biasa dari kedua suhu, kecuali kalau massanya sama.\n"
	return s + "[color=#a9c0c6]Penyederhanaan: kalor yang diserap wadah saat menuang diabaikan" + ("; suhu air dianggap merata dan wadah tertutup rapat." if tingkat > 1 else ".") + "[/color]"


func _cek() -> Array:
	var a := rng.randi_range(2, 4) * 10
	var b := a + 40
	return [
		{"q": "1 kg air bersuhu %d °C dicampur 1 kg air bersuhu %d °C. Berapa suhu akhirnya (tanpa kalor yang hilang)?" % [a, b], "pilihan": ["%d °C" % (a + 20), "%d °C" % (a + b), "%d °C" % b], "benar": 0, "jelas": "Massanya sama, jadi suhunya tepat di tengah: (%d + %d) : 2 = %d °C." % [a, b, a + 20]},
		{"q": "Kenapa gagang panci biasanya dibuat dari kayu atau plastik?", "pilihan": ["Sulit menghantarkan kalor, jadi tidak panas di tangan", "Membuat panci lebih cepat panas", "Menyerap semua kalor dari api"], "benar": 0, "jelas": "Kayu dan plastik adalah isolator, jadi kalor dari panci sulit merambat ke tangan."}]


func _isi_benar() -> void:
	g_p.isi(kunci.p)
	g_d.isi(kunci.d)
	if g_w != null:
		g_w.isi(kunci.w)
	if g_t != null:
		g_t.isi(kunci.t)


func _isi_salah() -> void:
	g_p.isi(m_total * (0.95 if kunci.p < m_total * 0.6 else 0.15))
	g_d.isi(m_total - g_p.nilai)
