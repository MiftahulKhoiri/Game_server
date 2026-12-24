extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Mercusuar Teluk Biru: kabel penyangga, tangga, dan kabel ke perahu (dua kali Pythagoras).

const YT := 540.0
const NAYA := {"baju": "4fb286", "jilbab": "f2d3a0", "kulit": "d3a075"}
const RAKA := {"baju": "2f7f9f", "celana": "3a4a58"}

var h := 12.0       # tinggi (m)
var d := 9.0        # jarak mendatar (m)
var sisi := 15.0    # panjang tangga (tingkat 2)
var px := 6.0       # letak perahu: timur (m)
var py := 8.0       # utara (m)
var g_c: Geser
var g_d: Geser
var w := 0.0
var sudut := 0.0    # sudut kabel/tangga terhadap garis tegak
var sudut_akhir := 0.0


static func info() -> Dictionary:
	return {"id": "pythagoras", "judul": "Kabel Mercusuar", "mapel": "matematika", "topik": "pythagoras", "kelas": 8,
		"tujuan": "Menghitung sisi segitiga siku-siku untuk memasang kabel dan tangga dengan tepat.",
		"cara": ["Cari segitiga siku-siku di gambar dan baca ukurannya.", "Hitung sisi yang belum diketahui, lalu atur panjangnya.", "Pasang. Kependekan tidak sampai, kepanjangan kendur."],
		"konsep": "Pada segitiga siku-siku, a² + b² = c²."}


func _siapkan() -> void:
	penutur = {"nama": "Pak Darma", "gaya": {"baju": "3f6f8f", "kulit": "9c6844", "peci": true, "kumis": true, "rambut": "6b6460"}}
	if tingkat == 1:
		h = float(rng.randi_range(12, 24))
		d = float(rng.randi_range(8, 20))
		masalah = "Angin barat semalam memutus kabel penyangga mercusuar. Kalau tidak dipasang sebelum malam, menaranya bisa roboh dan nelayan kehilangan arah. Kabelnya mahal, jadi hitung dulu sebelum memotong!"
		tugas = "Potong kabel dari puncak (%d m) ke patok (%d m dari kaki). Harus sampai, sisa paling banyak 0,4 m." % [h, d]
	elif tingkat == 2:
		for k in 300:
			h = rng.randi_range(40, 90) * 0.1
			sisi = rng.randi_range(12, 22) * 0.5
			d = sqrt(maxf(0.0, sisi * sisi - h * h))
			if d > 2.0 and d < sisi * 0.6:
				break
		masalah = "Lampu cadangan ada di balik jendela atas, pintunya terkunci dari dalam. Untung ada tangga. Kalau kakinya terlalu dekat atau terlalu jauh, ujungnya tidak pas di jendela."
		tugas = "Tangga %s m harus menyentuh jendela setinggi %s m (±0,15 m). Atur jarak kaki tangga dari dinding." % [G.angka(sisi), G.angka(h)]
	else:
		px = float(rng.randi_range(6, 14))
		py = float(rng.randi_range(4, 12))
		h = float(rng.randi_range(10, 22))
		d = sqrt(px * px + py * py)
		masalah = "Perahu suar tertambat serong di depan mercusuar, dan kami perlu kabel listrik dari puncak langsung ke perahu itu. Di peta, yang tertulis cuma jaraknya ke timur dan ke utara. Bisa dihitung?"
		tugas = "Cari jarak mendatar ke perahu, lalu panjang kabel dari puncak %d m. Sisa kabel paling banyak 0,4 m." % h
	var c := sqrt(h * h + d * d)
	petunjuk = [
		"Dinding dan tanah membentuk sudut siku-siku. Sisi terpanjang (miring) selalu ada di depan sudut siku-siku itu.",
		["c² = %s² + %s² = %s. Panjang kabel adalah akarnya." % [G.angka(h), G.angka(d), G.angka(h * h + d * d, 0)], "Yang dicari bukan sisi miring: jarak² = %s² − %s² = %s." % [G.angka(sisi), G.angka(h), G.angka(d * d, 2)], "Dua segitiga: di permukaan laut jarak² = %s² + %s² = %s. Lalu kabel² = jarak² + %s²." % [G.angka(px), G.angka(py), G.angka(d * d, 0), G.angka(h)]][tingkat - 1],
		["Akar dari %s ada di antara %d dan %d." % [G.angka(c * c, 0), floori(c), floori(c) + 1], "Akar dari %s kira-kira %s." % [G.angka(d * d, 2), G.angka(roundf(d * 2) / 2)], "Jarak mendatar kira-kira %s m, dan kabelnya di antara %d dan %d m." % [G.angka(d), floori(c), floori(c) + 1]][tingkat - 1]]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	g_d = null
	g_c = null
	if tingkat == 1:
		g_c = geser(p, "Panjang kabel", 5, 40, 0.1, 10, "m")
		p.add_child(tabel([], [["Tinggi puncak", "%d m" % h], ["Jarak patok", "%d m" % d]]))
	elif tingkat == 2:
		g_d = geser(p, "Jarak kaki tangga", 0.5, 8, 0.1, 1, "m")
		p.add_child(tabel([], [["Panjang tangga", G.angka(sisi) + " m"], ["Tinggi jendela", G.angka(h) + " m"]]))
	else:
		g_d = geser(p, "Jarak mendatar", 0, 25, 0.1, 5, "m")
		g_c = geser(p, "Panjang kabel", 5, 40, 0.1, 10, "m")
		p.add_child(tabel([], [["Perahu ke timur", "%d m" % px], ["Perahu ke utara", "%d m" % py], ["Tinggi puncak", "%d m" % h]]))


func _siap_lagi() -> void:
	w = 0.0
	sudut = 0.0


func _boleh_jalan() -> String:
	if tingkat == 2 and g_d.nilai >= sisi - 0.2:
		return "Jaraknya hampir sepanjang tangga, jadi tangganya rebah di tanah."
	return ""


func _mulai_jalan() -> void:
	w = 0.0
	sudut = 0.0
	if tingkat == 2:
		sudut_akhir = asin(clampf(g_d.nilai / sisi, 0, 1))
	elif g_c.nilai <= h:
		sudut_akhir = 0.35
	else:
		sudut_akhir = minf(acos(h / g_c.nilai), atan2(d, h))


func _langkah(dt: float) -> void:
	w += dt
	if tingkat != 2 and g_c.nilai <= h:
		sudut = sin(w * 2.4) * sudut_akhir * exp(-w * 0.5)
	else:
		sudut = sudut_akhir * smoothstep(0.1, 1.0, w / 2.6)
	if w >= 3.2:
		_nilai()


func _nilai() -> void:
	var c := sqrt(h * h + d * d)
	if tingkat == 2:
		var sampai := sqrt(maxf(0.0, sisi * sisi - g_d.nilai * g_d.nilai))
		var beda := sampai - h
		var dt2 := [["Ujung tangga", G.angka(sampai, 2) + " m"], ["Jendela", G.angka(h) + " m"]]
		if absf(beda) <= 0.15:
			berhasil(3 if absf(beda) <= 0.08 else 2, "Tangga bersandar tepat di jendela. Raka langsung naik mengambil lampu cadangan!", dt2)
		else:
			gagal("Ujung tangga %s m di %s jendela. Kakinya perlu %s dinding." % [G.angka(absf(beda), 2), "atas" if beda > 0 else "bawah", "menjauhi" if beda > 0 else "mendekati"], dt2)
		return
	var lebih := g_c.nilai - c
	var data := [["Kabelmu", G.angka(g_c.nilai) + " m"]]
	if tingkat == 3 and absf(g_d.nilai - d) > 0.25:
		gagal("Jarak mendatarmu %s m belum cocok. Dari kaki mercusuar, perahu berada %s m ke timur dan %s m ke utara. Itu segitiga yang pertama." % [G.angka(g_d.nilai), G.angka(px), G.angka(py)], data)
	elif lebih < -0.051:
		gagal("Kabelnya tidak sampai. " + ("Bahkan belum menyentuh bawah." if g_c.nilai <= h else "Ujungnya berhenti %s m sebelum %s." % [G.angka(d - sqrt(g_c.nilai * g_c.nilai - h * h)), "patok" if tingkat == 1 else "perahu"]), data)
	elif lebih > 0.4:
		gagal("Kabelnya sampai, tetapi kendur karena kepanjangan. Angin akan mengayunkannya.", data)
	else:
		data.append(["Hasil hitung", G.angka(c, 2) + " m"])
		berhasil(3 if lebih <= 0.15 else 2, "Kencang dan pas! " + ("Mercusuar berdiri kokoh lagi." if tingkat == 1 else "Lampu perahu suar menyala untuk pertama kalinya."), data)


# --- gambar ---

func _sk() -> float:
	if tingkat == 2:
		return 400.0 / maxf(h + 0.4, sisi * 0.95)
	return minf(400.0 / h, (L - (300 if tingkat == 1 else 470)) / d)


func _kaki() -> Vector2:
	return Vector2(L * 0.62, YT) if tingkat == 2 else Vector2(L - 130.0, YT)


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 440, "senja")
	G.matahari(c, Vector2(L * 0.3, 392), 34, Color("ffdf9a"))
	G.gunung(c, L, 440, 70, Color("6d7396"), 2.0)


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 2, 60)
	var k := _kaki()
	var s := _sk()
	G.laut(c, Rect2(-10, 436, L + 20, 230), t, Color("c98a78"), Color("2b5673"), 2.0)
	G.riak(c, Rect2(0, 446, L, 80), t, 16, Color(1, 0.85, 0.6, 0.45))
	var ujung := k + Vector2(-d * s, 0)
	if tingkat == 3:
		G.laut(c, Rect2(-10, YT, L + 20, 130), t, Color("3a7f98"), Color("123f5c"), 3.0)
		G.poli(c, PackedVector2Array([Vector2(k.x - 74, YT + 2), Vector2(k.x - 50, YT - 8), Vector2(k.x + 160, YT - 8), Vector2(k.x + 160, 670), Vector2(k.x - 110, 670)]), Color("6f6a63"))
		for i in 7:
			G.elips(c, Vector2(k.x - 60 + i * 34, YT + 34 + G.acak(i) * 60), 20, 13, Color("85807a"))
	else:
		G.gradasi(c, Rect2(-10, YT, L + 20, 130), Color("e6cb93"), Color("b8945c"))
		G.jalur(c, PackedVector2Array([Vector2(-10, YT), Vector2(L + 10, YT)]), Color("f3dfb0"), 4)
		for i in 26:
			G.elips(c, Vector2(G.acak(i) * L, YT + 18 + G.acak(i + 60) * 90), 4, 2, Color("cfae74"))
		G.kelapa(c, Vector2(48, YT + 8), 1.0, t, 34)
	if tingkat == 2:
		_adegan_tangga(c, k, s)
		return
	var puncak := k + Vector2(0, -h * s)
	var beres := lulus and fase == "akibat"
	G.mercusuar(c, k, h * s / 0.8, 1.0 if beres else 0.0, t)
	G.orang(c, k + Vector2(88, 0), 0.8, NAYA, t, {"angkat": beres})
	if tingkat == 1:
		G.kotak(c, Rect2(ujung + Vector2(-7, -14), Vector2(14, 28)), 3, Color("5b4128"))
		G.cincin(c, ujung + Vector2(0, -4), 8, Color("8d9aa1"), 4)
	else:
		G.perahu(c, Vector2(ujung.x, G.ombak(ujung.x, YT + 6, t, 3)), 0.85, sin(t) * 0.03, BATA)
		G.bulat(c, ujung, 9, KUNYIT if beres else Color("8d9aa1"))
	# segitiga
	G.putus(c, puncak, k, Color(1, 1, 1, 0.85), 2)
	G.putus(c, k, ujung, Color(1, 1, 1, 0.85), 2)
	G.jalur(c, PackedVector2Array([k + Vector2(-18, 0), k + Vector2(-18, -18), k + Vector2(0, -18)]), G.PUTIH, 2.5)
	G.label(c, k + Vector2(0, -h * s * 0.42), "%d m" % h, 22)
	G.label(c, Vector2(minf((k.x + ujung.x) * 0.5 - 20, k.x - (60 if tingkat == 1 else 130)), YT + 34), "%d m" % d if tingkat == 1 else "%s m (hitunganmu)" % G.angka(g_d.nilai if g_d != null else 5.0), 22)
	# kabel
	var wk := Color("2b2f36")
	if fase == "atur" or fase == "buka":
		G.putus(c, puncak, ujung, Color(KUNYIT, 0.9), 3)
		G.label(c, (puncak + ujung) * 0.5 + Vector2(-44, -24), "? m", 24, KUNYIT)
		for i in 3:
			G.jalur(c, G.titik_elips(k + Vector2(26, 40 - i * 7), 34, 11), wk.lightened(i * 0.12), 5)
	else:
		var c0 := sqrt(h * h + d * d)
		var e := puncak + Vector2(-sin(sudut), cos(sudut)) * float(g_c.nilai) * s
		var sampai: bool = g_c.nilai >= c0 - 0.051 and w > 2.6
		if sampai:
			e = ujung
		elif e.y > YT:
			e = puncak + (e - puncak) * ((YT - puncak.y) / (e.y - puncak.y))
		var kendur: float = clampf((g_c.nilai - c0) * s * 1.5, 0, 130) if sampai else sin(clampf(w / 2.6, 0, 1) * PI) * 40
		var kb := G.kurva(puncak, (puncak + e) * 0.5 + Vector2(0, kendur + (sin(t * 3) * 6 if kendur > 20 else 0.0)), e, 20)
		G.jalur(c, kb, wk, 6)
		G.jalur(c, kb, Color("8d9aa1"), 2)
		G.bulat(c, e, 6, KUNYIT)
		G.label(c, (puncak + e) * 0.5 + Vector2(-62, -22), "%s m" % G.angka(g_c.nilai), 24, KUNYIT)
	if tingkat == 3:
		_peta(c)
	elif beres:
		G.label(c, Vector2(L * 0.38, 46), "%d² + %d² = %s, akarnya %s m" % [h, d, G.angka(h * h + d * d, 0), G.angka(sqrt(h * h + d * d), 2)], 24, KUNYIT)


func _peta(c: CanvasItem) -> void:
	var r := Rect2(16, 16, 292, 270)
	G.kotak(c, r, 14, Color(LATAR, 0.93), TEPI, 2)
	G.teks(c, r.position + Vector2(14, 20), "Dilihat dari atas", 20, REDUP)
	var s := minf(170.0 / px, 160.0 / py)
	var o := r.position + Vector2(40, 226)
	var p := o + Vector2(px * s, -py * s)
	var q := o + Vector2(px * s, 0)
	G.garis(c, o, q, LANGIT, 4)
	G.garis(c, q, p, LANGIT, 4)
	G.putus(c, o, p, KUNYIT, 4)
	G.jalur(c, PackedVector2Array([q + Vector2(-12, 0), q + Vector2(-12, -12), q + Vector2(0, -12)]), G.PUTIH, 2)
	G.bulat(c, o, 10, BATA)
	G.bulat(c, p, 8, KUNYIT)
	G.teks(c, (o + q) * 0.5 + Vector2(10, 24), "%d m ke timur" % px, 20, G.PUTIH, 1)
	G.teks(c, (q + p) * 0.5 + Vector2(10, 0), "%d m" % py, 20, G.PUTIH)


func _adegan_tangga(c: CanvasItem, k: Vector2, s: float) -> void:
	var tg := h * s
	var atas := YT - tg - 74
	G.gradasi_x(c, Rect2(k.x, atas, L - k.x + 20, YT - atas), Color("efe4cf"), Color("cdbb9a"))
	for i in int((tg + 74) / 26):
		for j in int((L - k.x) / 60) + 1:
			if G.acak(i * 9 + j) > 0.72:
				G.kotak(c, Rect2(k.x + 8 + j * 60 + (i % 2) * 24, YT - i * 26 - 24, 44, 18), 3, Color(0.72, 0.6, 0.44, 0.35))
	G.poli(c, PackedVector2Array([Vector2(k.x - 34, atas + 4), Vector2(k.x + 40, atas - 46), Vector2(L + 20, atas - 46), Vector2(L + 20, atas + 4)]), Color("a8523a"))
	var jd := Vector2(k.x, YT - tg)
	G.kotak(c, Rect2(jd + Vector2(-9, 0), Vector2(26, 9)), 3, Color("6b452c"))
	G.kotak(c, Rect2(jd + Vector2(16, -58), Vector2(96, 58)), 4, Color("6b452c"))
	G.kotak(c, Rect2(jd + Vector2(22, -52), Vector2(84, 46)), 3, Color("ffe5a0"))
	G.garis(c, jd + Vector2(64, -52), jd + Vector2(64, -6), Color("6b452c"), 4)
	G.kotak(c, Rect2(Vector2(L - 100, YT - 116), Vector2(64, 116)), 4, Color("6b452c"))
	G.bulat(c, Vector2(L - 48, YT - 56), 4, KUNYIT)
	G.ukuran(c, Vector2(k.x + 64, YT), Vector2(k.x + 64, YT - tg + 10), "%s m" % G.angka(h), Color("3a2c26"))
	G.label(c, Vector2(k.x + 64, YT - tg * 0.5), "%s m" % G.angka(h), 22)
	var jr: float = g_d.nilai if g_d != null else 1.0
	var kk := k + Vector2(-jr * s, 0)
	var uj := k
	if fase == "atur" or fase == "buka":
		# tangga masih rebah; hanya kakinya yang ditandai
		var rb := Vector2(maxf(24, k.x - sisi * s - 20), YT + 62)
		_tangga(c, rb, rb + Vector2(sisi * s, 0))
		G.label(c, rb + Vector2(sisi * s * 0.5, 0), "tangga %s m" % G.angka(sisi), 20)
		G.panah(c, kk + Vector2(0, -74), kk + Vector2(0, -6), KUNYIT, 6)
		G.orang(c, Vector2(maxf(120, kk.x - 60), YT), 0.95, RAKA, t)
	else:
		# kaki digeser menjauh sambil ujungnya merambat turun dari dinding
		kk = k + Vector2(-sin(sudut) * sisi * s, 0)
		uj = k + Vector2(0, -cos(sudut) * sisi * s)
		_tangga(c, kk, uj)
		G.label(c, (kk + uj) * 0.5 + Vector2(-70, -10), "%s m" % G.angka(sisi), 22)
		if fase == "akibat" and lulus:
			var f := clampf(_t_hasil * 0.3, 0, 0.72)
			G.orang(c, kk.lerp(uj, f) + Vector2(-6, 6), 0.8, RAKA, t, {"angkat": true, "jalan": _t_hasil * 6} if f < 0.72 else {"angkat": true})
			G.label(c, Vector2(L * 0.3, 46), "%s² − %s² = %s, akarnya %s m" % [G.angka(sisi), G.angka(h), G.angka(d * d, 2), G.angka(d, 2)], 24, KUNYIT)
		else:
			G.orang(c, Vector2(maxf(120, kk.x - 60), YT), 0.95, RAKA, t, {"dorong": fase == "jalan"})
	if absf(kk.x - k.x) > 30:
		G.ukuran(c, kk + Vector2(0, 14), k + Vector2(0, 14), "", LATAR)
		G.label(c, (kk + k) * 0.5 + Vector2(0, 22), "%s m" % G.angka(jr if fase == "atur" or fase == "buka" else sin(sudut) * sisi), 22, KUNYIT)
	G.jalur(c, PackedVector2Array([k + Vector2(-18, 0), k + Vector2(-18, -18), k + Vector2(0, -18)]), Color("6b452c"), 2.5)


func _tangga(c: CanvasItem, a: Vector2, b: Vector2) -> void:
	var u := (b - a).normalized()
	var n := u.orthogonal() * 9
	G.garis(c, a - n, b - n, Color("8a5c33"), 6)
	G.garis(c, a + n, b + n, Color("a87442"), 6)
	for i in int(a.distance_to(b) / 26):
		var q := a + u * (14 + i * 26)
		G.garis(c, q - n, q + n, Color("c79358"), 4)


func _konsep() -> String:
	var c := sqrt(h * h + d * d)
	var s := "Di segitiga siku-siku, luas persegi pada sisi miring sama dengan jumlah luas persegi pada dua sisi lainnya:\n[color=#f2b33d]a² + b² = c²[/color]\n"
	if tingkat == 1:
		s += "[color=#f2b33d]c = √(%s² + %s²) = √%s = %s m[/color]\nKabel tidak bisa lebih pendek dari itu, karena garis lurus adalah jarak terdekat." % [G.angka(h), G.angka(d), G.angka(c * c, 0), G.angka(c, 2)]
	elif tingkat == 2:
		s += "Kali ini sisi miringnya sudah diketahui (tangga), jadi sisi tegaknya dicari dengan pengurangan:\n[color=#f2b33d]jarak = √(%s² − %s²) = √%s = %s m[/color]\nMakin dekat kaki tangga ke dinding, makin tinggi ujungnya." % [G.angka(sisi), G.angka(h), G.angka(d * d, 2), G.angka(d, 2)]
	else:
		s += "Kamu memakainya dua kali. Di permukaan laut: [color=#f2b33d]√(%s² + %s²) = %s m[/color]\nLalu tegak ke puncak: [color=#f2b33d]√(%s² + %s²) = %s m[/color]\nIni sama dengan diagonal ruang sebuah balok." % [G.angka(px), G.angka(py), G.angka(d, 2), G.angka(d, 2), G.angka(h), G.angka(c, 2)]
	return s + "\n[color=#a9c0c6]Penyederhanaan: kabel dan tangga dianggap lurus, tanah datar, dinding tegak lurus.[/color]"


func _cek() -> Array:
	var tr: Array = [[3, 4, 5], [6, 8, 10], [5, 12, 13], [9, 12, 15], [8, 15, 17]][rng.randi() % 5]
	return [
		{"q": "Tiang setinggi %d m ditahan kabel ke patok berjarak %d m. Berapa panjang kabel terpendek?" % [tr[1], tr[0]], "pilihan": ["%d m" % tr[2], "%d m" % (tr[0] + tr[1]), "%d m" % (tr[1] - tr[0])], "benar": 0, "jelas": "%d² + %d² = %d, dan akarnya %d." % [tr[0], tr[1], tr[2] * tr[2], tr[2]]},
		{"q": "Papan sepanjang 13 m bersandar di dinding. Kakinya 5 m dari dinding. Setinggi apa ujungnya?", "pilihan": ["12 m", "8 m", "18 m"], "benar": 0, "jelas": "Papan adalah sisi miring: 13² − 5² = 144, dan akarnya 12."}]


func _isi_benar() -> void:
	if g_d != null:
		g_d.isi(d)
	if g_c != null:
		g_c.isi(ceilf(sqrt(h * h + d * d) * 10.0 - 0.001) / 10.0)


## Kesalahan umum: menjumlahkan kedua sisi, atau menaruh tangga terlalu jauh.
func _isi_salah() -> void:
	if tingkat == 2:
		g_d.isi(d + 1.0)
		return
	if g_d != null:
		g_d.isi(d)
	g_c.isi(minf(h + d, 40))
