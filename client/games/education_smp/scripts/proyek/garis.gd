extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Radar perahu: haluan y = mx + c pada bidang koordinat, menghindari karang sampai dermaga.

const XM := 12
const YM := 8
const WARNA_H := [Color("f2b33d"), Color("c9a0f2")]

var ruas: Array = []     # [{m, c, a: Vector2, b: Vector2}]
var karang: Array = []   # [{p, r}]
var g_m: Array = []
var g_c: Array = []
var w := 0.0
var kapal := Vector2.ZERO
var arah := 0.0
var ke_ruas := 0
var jejak := PackedVector2Array()
var lama: Array = []
var kandas := false


static func info() -> Dictionary:
	return {"id": "garis", "judul": "Radar Perahu", "mapel": "matematika", "topik": "garis_lurus", "kelas": 8,
		"tujuan": "Menentukan gradien dan konstanta garis lurus supaya perahu tiba dengan selamat.",
		"cara": ["Baca koordinat perahu, karang, dan dermaga di radar.", "Atur gradien m dan konstanta c pada y = mx + c.", "Berlayar. Garisnya harus melewati perahu dan dermaga."],
		"konsep": "Gradien m = perubahan y dibagi perubahan x."}


func _siapkan() -> void:
	penutur = {"nama": "Pak Darma", "gaya": {"baju": "3f6f8f", "kulit": "9c6844", "peci": true, "kumis": true, "rambut": "6b6460"}}
	lama = []
	for k in 4000:
		ruas = []
		var x1 := 0 if tingkat == 1 else rng.randi_range(1, 2)
		var xs := [x1, rng.randi_range(9, 11)] if tingkat < 3 else [x1, rng.randi_range(5, 7), rng.randi_range(10, 11)]
		var a := Vector2(x1, rng.randi_range(1, 7))
		var ok := true
		for i in xs.size() - 1:
			var daftar: Array = [-0.75, -0.5, -0.25, 0.25, 0.5, 0.75] if tingkat < 3 else [-1.5, -1.0, -0.5, 0.5, 1.0, 1.5]
			var m: float = daftar[rng.randi() % 6]
			var b := Vector2(xs[i + 1], a.y + m * (xs[i + 1] - a.x))
			var c := a.y - m * a.x
			ok = ok and b.y >= 1 and b.y <= 7 and is_equal_approx(b.y * 2, roundf(b.y * 2)) and is_equal_approx(c * 2, roundf(c * 2))
			ok = ok and c >= -10 and c <= 14 and absf(c) > 0.1 and (i == 0 or absf(m - ruas[0].m) > 0.6)
			ruas.append({"m": m, "c": c, "a": a, "b": b})
			a = b
		if ok:
			break
	karang = []
	for k in 900:
		if karang.size() >= [2, 5, 6][tingkat - 1]:
			break
		var p := Vector2(rng.randf_range(1, 11.5), rng.randf_range(0.8, 7.2))
		var r := rng.randf_range(0.4, 0.7)
		var ok := true
		for u in ruas:
			var j := Geometry2D.get_closest_point_to_segment(p, u.a, u.b).distance_to(p)
			ok = ok and j > r + 0.55 and p.distance_to(u.a) > r + 1.1 and p.distance_to(u.b) > r + 1.1
			if ruas.size() == 1:
				ok = ok and j < 2.6
		ok = ok and p.distance_to(ruas[-1].b + Vector2(0.75, 0)) > r + 1.2
		for q in karang:
			ok = ok and q.p.distance_to(p) > q.r + r + 0.2
		if ok:
			karang.append({"p": p, "r": r})
	var u0: Dictionary = ruas[0]
	masalah = "Kabut turun, mercusuar masih padam, dan perahu Pak Made membawa obat untuk puskesmas pulau. Kemudinya cuma mengerti satu perintah: persamaan garis. Kamu yang pegang radarnya!"
	tugas = "Buat y = mx + c dari perahu %s ke dermaga %s." % [_ttk(u0.a), _ttk(ruas[-1].b)]
	if tingkat == 3:
		masalah = "Karang menutup jalur lurus ke dermaga. Kita harus berbelok di pelampung! Dua haluan, dua persamaan. Salah sedikit, lunas kita beradu dengan karang."
		tugas = "Haluan 1: %s ke pelampung %s. Haluan 2: dari pelampung ke dermaga %s." % [_ttk(u0.a), _ttk(u0.b), _ttk(ruas[-1].b)]
	var e := "Haluan 1: " if tingkat == 3 else ""
	petunjuk = [
		"Gradien m = naik atau turunnya y dibagi majunya x. Garis yang turun ke kanan gradiennya negatif.",
		"%sm = (%s − %s) : (%s − %s). Setelah dapat m, cari c dengan c = y − m × x memakai titik perahu." % [e, G.angka(u0.b.y), G.angka(u0.a.y), G.angka(u0.b.x), G.angka(u0.a.x)],
		"%sm = %s. Hitung c = %s − (%s × %s).%s" % [e, G.angka(u0.m, 2), G.angka(u0.a.y), G.angka(u0.m, 2), G.angka(u0.a.x), " Haluan 2: m = %s." % G.angka(ruas[1].m, 2) if tingkat == 3 else ""]]
	_siap_lagi()


static func _ttk(p: Vector2) -> String:
	return "(%s; %s)" % [G.angka(p.x), G.angka(p.y)] if p.y != roundf(p.y) else "(%s, %s)" % [G.angka(p.x), G.angka(p.y)]


func _buat_panel(p: VBoxContainer) -> void:
	g_m = []
	g_c = []
	for i in ruas.size():
		var e := " %d" % (i + 1) if tingkat == 3 else ""
		g_m.append(geser(p, "Gradien m" + e, -3, 3, 0.25, 0, ""))
		g_c.append(geser(p, "Konstanta c" + e, -12, 15, 0.5, 0, ""))


func _siap_lagi() -> void:
	w = 0.0
	ke_ruas = 0
	kandas = false
	kapal = ruas[0].a
	arah = 0.0
	jejak = PackedVector2Array()


func _mulai_jalan() -> void:
	_siap_lagi()
	arah = atan(g_m[0].nilai)
	jejak.append(kapal)


func _y(i: int, x: float) -> float:
	return g_m[i].nilai * x + g_c[i].nilai


func _langkah(dt: float) -> void:
	w += dt
	if w < 0.7:
		return
	var u: Dictionary = ruas[ke_ruas]
	var m: float = g_m[ke_ruas].nilai
	var akhir := ke_ruas == ruas.size() - 1
	if kapal.is_equal_approx(u.a) and absf(_y(ke_ruas, u.a.x) - u.a.y) > 0.01:
		_gagal("Garis%s tidak melewati %s. Di x = %s garismu menunjuk y = %s, seharusnya y = %s." % [" haluan 2" if ke_ruas > 0 else "", "pelampung" if ke_ruas > 0 else "perahu", G.angka(u.a.x), G.angka(_y(ke_ruas, u.a.x), 2), G.angka(u.a.y)])
		return
	kapal.x = minf(kapal.x + 2.1 * dt / sqrt(1.0 + m * m), u.b.x)
	kapal.y = _y(ke_ruas, kapal.x)
	arah = lerp_angle(arah, atan(m), 0.12)
	if int(w * 60) % 5 == 0:
		jejak.append(kapal)
	for q in karang:
		if q.p.distance_to(kapal) < q.r + 0.28:
			kandas = true
			percik(_px(kapal), "air", 20)
			_gagal("Kandas! Haluanmu menabrak karang di sekitar x = %s." % G.angka(q.p.x))
			return
	if kapal.y < -0.3 or kapal.y > YM + 0.3:
		_gagal("Perahu keluar dari jangkauan radar. Periksa tanda dan besar gradien %s." % G.angka(m, 2))
		return
	if kapal.x >= u.b.x - 0.0001:
		if absf(kapal.y - u.b.y) > 0.05:
			_gagal("Di x = %s perahu ada di y = %s, padahal %s di y = %s. Periksa gradiennya." % [G.angka(u.b.x), G.angka(kapal.y, 2), "dermaga" if akhir else "pelampung", G.angka(u.b.y)])
		elif not akhir:
			ke_ruas += 1
			kapal = ruas[ke_ruas].a
			jejak.append(kapal)
			w = 0.3
			sfx("klik")
			percik(_px(kapal), "kilau", 10)
		else:
			var d := []
			for i in ruas.size():
				d.append(["Haluan %d" % (i + 1) if ruas.size() > 1 else "Haluan", _rumus(i)])
			berhasil(3, "Merapat dengan selamat! Obat sampai, dan warga pulau menyambut di dermaga.", d)


func _gagal(s: String) -> void:
	lama.append(jejak.duplicate())
	gagal(s, [["Garismu", _rumus(ke_ruas)]])


func _rumus(i: int) -> String:
	if g_m.size() <= i:
		return "y = mx + c"
	var m: float = g_m[i].nilai
	var c: float = g_c[i].nilai
	if m == 0:
		return "y = " + G.angka(c)
	var a := "x" if m == 1 else ("−x" if m == -1 else G.angka(m, 2) + "x")
	return "y = " + a + ("" if c == 0 else (" + " if c > 0 else " − ") + G.angka(absf(c)))


# --- gambar ---

func _sel() -> float:
	return minf((L - 110.0) / XM, 65.0)


func _px(p: Vector2) -> Vector2:
	var s := _sel()
	return Vector2((L - XM * s) * 0.5 + 8 + p.x * s, 604 - p.y * s)


func _gambar_latar(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 902), Color("0f4a60"))
	G.gradasi(c, Rect2(-10, 0, L + 20, 660), Color("0f4a60"), Color("0a2c40"))
	for i in 70:
		var q := Vector2(G.acak(i) * L, G.acak(i + 90) * 650)
		G.jalur(c, G.kurva(q, q + Vector2(9, -5), q + Vector2(18, 0), 5), Color(1, 1, 1, 0.06), 2)
	for x in XM + 1:
		G.garis(c, _px(Vector2(x, 0)), _px(Vector2(x, YM)), Color(0.6, 0.9, 0.95, 0.6 if x == 0 else 0.16), 3 if x == 0 else 1.5)
		G.teks(c, _px(Vector2(x, 0)) + Vector2(0, 22), str(x), 20, REDUP, 1)
	for y in YM + 1:
		G.garis(c, _px(Vector2(0, y)), _px(Vector2(XM, y)), Color(0.6, 0.9, 0.95, 0.6 if y == 0 else 0.16), 3 if y == 0 else 1.5)
		if y > 0:
			G.teks(c, _px(Vector2(0, y)) + Vector2(-14, 0), str(y), 20, REDUP, 2)
	G.teks(c, _px(Vector2(XM, 0)) + Vector2(20, 0), "x", 24, KUNYIT)
	G.teks(c, _px(Vector2(0, YM)) + Vector2(0, -24), "y", 24, KUNYIT, 1)
	for k in karang:
		var p := _px(k.p)
		var r: float = k.r * _sel()
		G.bulat(c, p, r + 13, Color(0.55, 0.88, 0.9, 0.16))
		G.bulat(c, p, r + 6, Color(0.7, 0.95, 0.95, 0.25))
		var a := PackedVector2Array()
		for i in 11:
			a.append(p + Vector2(r * (0.82 + 0.2 * G.acak(i + k.p.x * 9)), 0).rotated(i * TAU / 11))
		G.poli(c, a, Color("6d6156"))
		var b := PackedVector2Array()
		for q in a:
			b.append(p + (q - p) * 0.62 + Vector2(-3, -4))
		G.poli(c, b, Color("93867a"))
	var z := _px(ruas[-1].b)
	G.elips(c, z + Vector2(46, 0), 40, 50, Color("d9c08a"))
	G.elips(c, z + Vector2(51, 0), 30, 38, Color("5f9a55"))
	for q in [Vector2(48, -18), Vector2(62, 6), Vector2(44, 16)]:
		G.bulat(c, z + q, 9, Color("3f7d4a"))
		G.bulat(c, z + q + Vector2(-2, -3), 5, Color("5fa35e"))
	G.kotak(c, Rect2(z + Vector2(4, -7), Vector2(30, 14)), 2, Color("a87442"))


## Potongan garis y = mx + k yang masih di dalam radar.
func _garis_px(m: float, k: float, x0: float, x1: float) -> PackedVector2Array:
	if m != 0.0:
		var ya := (0.0 - k) / m
		var yb := (YM - k) / m
		x0 = maxf(x0, minf(ya, yb))
		x1 = minf(x1, maxf(ya, yb))
	elif k < 0.0 or k > YM:
		return PackedVector2Array()
	return PackedVector2Array([_px(Vector2(x0, m * x0 + k)), _px(Vector2(x1, m * x1 + k))]) if x1 > x0 + 0.02 else PackedVector2Array()


func _gambar(c: CanvasItem) -> void:
	var o := _px(ruas[0].a)
	var s := fposmod(t * 0.7, TAU)
	for i in 14:
		var a := s - i * 0.035
		var tg := Color(0.5, 1, 0.85, 0.1 * (1 - i / 14.0))
		c.draw_primitive(PackedVector2Array([o, o + Vector2(1300, 0).rotated(a), o + Vector2(1300, 0).rotated(a - 0.036)]), PackedColorArray([tg, Color(tg, tg.a * 0.3), Color(tg, tg.a * 0.3)]), PackedVector2Array())
	for j in range(maxi(0, lama.size() - 3), lama.size()):
		var jl := PackedVector2Array()
		for q in lama[j]:
			jl.append(_px(q))
		G.jalur(c, jl, Color(1, 0.6, 0.5, 0.4), 3)
	# haluan: tingkat 1 terlihat penuh, tingkat 2-3 hanya awalnya sampai dijalankan
	for i in g_m.size():
		var u: Dictionary = ruas[i]
		var x0: float = u.a.x if i > 0 else 0.0
		var x1: float = u.b.x
		if fase == "atur" and tingkat > 1:
			x0 = maxf(0.0, u.a.x - 1.0)
			x1 = u.a.x + 1.5
		var g := _garis_px(g_m[i].nilai, g_c[i].nilai, x0, x1)
		if g.size() == 2 and (fase != "jalan" or i <= ke_ruas):
			G.putus(c, g[0], g[1], WARNA_H[i], 4, 14)
	if tingkat == 3:
		var pl := _px(ruas[0].b)
		G.cincin(c, pl, 16 + fposmod(t, 1.0) * 16, Color(1, 1, 1, 0.4 * (1 - fposmod(t, 1.0))), 2)
		G.bulat(c, pl, 12, BATA)
		G.bulat(c, pl, 6, Color.WHITE)
		G.label(c, pl + Vector2(0, -36 if ruas[0].b.y < 6.5 else 36), "pelampung " + _ttk(ruas[0].b), 20)
	var z: Vector2 = ruas[-1].b
	var a0: Vector2 = ruas[0].a
	var lz := _px(z) + Vector2(-16, 68 if z.y > 4 else -68)
	lz.x = minf(lz.x, L - 100)
	G.label(c, lz, "dermaga " + _ttk(z), 20, KUNYIT)
	if fase == "atur" or fase == "buka":
		G.label(c, _px(a0) + Vector2(60, 42 if a0.y > 1.6 else -42), "perahu " + _ttk(a0), 20)
	var jp := PackedVector2Array()
	for q in jejak:
		jp.append(_px(q))
	jp.append(_px(kapal))
	G.jalur(c, jp, Color(1, 1, 1, 0.35), 9)
	_kapal(c, _px(kapal), -arah + (0.5 if kandas else 0.0))
	for i in ruas.size():
		G.label(c, Vector2(L * 0.5 + (0 if ruas.size() == 1 else -130 + i * 260), 26), _rumus(i), 26, WARNA_H[i])


func _kapal(c: CanvasItem, p: Vector2, a: float) -> void:
	c.draw_set_transform(p, a)
	G.poli(c, PackedVector2Array([Vector2(-24, -9), Vector2(8, -11), Vector2(28, 0), Vector2(8, 11), Vector2(-24, 9)]), Color("d9583f"))
	G.poli(c, PackedVector2Array([Vector2(-20, -6), Vector2(6, -7), Vector2(20, 0), Vector2(6, 7), Vector2(-20, 6)]), Color("f3dcb0"))
	G.kotak(c, Rect2(-14, -5, 15, 10), 3, Color("2f7f9f"))
	c.draw_set_transform(Vector2.ZERO)


func _konsep() -> String:
	var u: Dictionary = ruas[0]
	return "Pada [color=#f2b33d]y = mx + c[/color], m adalah gradien (kemiringan) dan c adalah nilai y saat garis memotong sumbu y, yaitu ketika x = 0.\n[color=#f2b33d]m = (y₂ − y₁) : (x₂ − x₁) = (%s − %s) : (%s − %s) = %s[/color]\nSetelah m diketahui, masukkan satu titik yang dilewati garis untuk mencari c:\n[color=#f2b33d]c = y − m × x = %s − (%s × %s) = %s[/color]\nm positif berarti garis naik ke kanan, m negatif berarti turun, dan m = 0 berarti mendatar.\n[color=#a9c0c6]Penyederhanaan: arus dan angin diabaikan, perahu bisa berbelok seketika di pelampung.[/color]" % [G.angka(u.b.y), G.angka(u.a.y), G.angka(u.b.x), G.angka(u.a.x), G.angka(u.m, 2), G.angka(u.a.y), G.angka(u.m, 2), G.angka(u.a.x), G.angka(u.c)]


func _cek() -> Array:
	var m := rng.randi_range(2, 4)
	var x := rng.randi_range(1, 3)
	var y := rng.randi_range(1, 5)
	var c := rng.randi_range(1, 6)
	return [
		{"q": "Garis melewati (%d, %d) dan (%d, %d). Berapa gradiennya?" % [x, y, x + 2, y + 2 * m], "pilihan": [str(m), str(2 * m), "1/%d" % m], "benar": 0, "jelas": "y naik %d saat x maju 2, jadi m = %d : 2 = %d." % [2 * m, 2 * m, m]},
		{"q": "Garis y = −2x + %d memotong sumbu y di titik mana?" % c, "pilihan": ["(0, %d)" % c, "(%d, 0)" % c, "(0, −2)"], "benar": 0, "jelas": "Di sumbu y, x = 0, sehingga y = %d." % c}]


func _isi_benar() -> void:
	for i in ruas.size():
		g_m[i].isi(ruas[i].m)
		g_c[i].isi(ruas[i].c)


## Kesalahan umum: tanda gradien terbalik.
func _isi_salah() -> void:
	_isi_benar()
	g_m[-1].isi(-ruas[-1].m)
