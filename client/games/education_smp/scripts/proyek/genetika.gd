extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Kebun atap: persilangan satu sifat (monohibrid) pada ercis, persegi Punnett, dan hasil tanam acak.

const DODI := {"baju": "4a6fa0", "rambut": "3a3532", "kumis": true, "kulit": "b8804f"}
## huruf, nama sifat, dominan, resesif, jenis gambar
const SIFAT := [
	{"h": "B", "nama": "bentuk biji", "dom": "bulat", "res": "keriput"},
	{"h": "K", "nama": "warna biji", "dom": "kuning", "res": "hijau"},
	{"h": "U", "nama": "warna bunga", "dom": "ungu", "res": "putih"}]
const BANYAK := [4, 20, 100]

var sifat: Dictionary
var pot: Array = []        # {nama, g: genotipe, tahu: bool}
var target := 0.75         # tingkat 1
var misteri: Array = []    # indeks pot yang ditanya
var jawab_murni := -1      # tingkat 3: pot murni; tingkat 2: 0
var p_ibu: Pilihan
var p_ayah: Pilihan
var p_tanam: Pilihan
var p_simpul: Pilihan
var sel: Array = [0, 0, 0, 0]   # pengisian Punnett: 0 kosong, 1 = XX, 2 = Xx, 3 = xx
var hasil: Array = []      # genotipe anakan yang tampil
var hasil2: Array = []     # tanam besar
var tampil := 0
var w := 0.0
var lapor := false
var catatan: Array = []    # [ibu, ayah, dominan, resesif]
var benih_n := 0
var kesempatan := 0


static func info() -> Dictionary:
	return {"id": "genetika", "judul": "Kebun Atap", "mapel": "ipa", "topik": "pewarisan_sifat", "kelas": 9,
		"tujuan": "Memilih induk ercis untuk mendapatkan keturunan yang diinginkan.",
		"cara": ["Pilih dua tanaman induk.", "Tanam bijinya, lalu hitung sifat keturunannya.", "Bandingkan hasil dengan persegi Punnett dan ambil kesimpulan."],
		"konsep": "Tiap induk mewariskan satu dari dua alelnya secara acak."}


func _g(k: int) -> String:
	var b: String = sifat.h
	return [b + b, b + b.to_lower(), b.to_lower() + b.to_lower()][k]


func _siapkan() -> void:
	penutur = {"nama": "Pak RT Dodi", "gaya": DODI}
	sifat = SIFAT[rng.randi_range(0, 2)]
	pot = []
	misteri = []
	sel = [0, 0, 0, 0]
	hasil = []
	hasil2 = []
	tampil = 0
	catatan = []
	lapor = false
	benih_n = 0
	jawab_murni = -1
	kesempatan = {1: 99, 2: 4, 3: 5}[tingkat]
	var b: String = sifat.h
	if tingkat == 1:
		var urut := [0, 1, 2]
		_kocok(urut)
		for i in 3:
			pot.append({"nama": "Pot %d" % (i + 1), "g": _g(urut[i]), "tahu": true})
		target = [0.5, 0.75][rng.randi_range(0, 1)]
		if rng.randf() < 0.25:
			target = 1.0
		masalah = "Kebun atap rumah susun menerima pesanan bibit ercis. Pembeli meminta perbandingan %s dan %s tertentu. Kalau asal menyilangkan, hasilnya bisa meleset." % [sifat.dom, sifat.res]
		tugas = "Pilih dua induk agar peluang keturunan %s = %d%%, lalu lengkapi persegi Punnett di kiri." % [_d(), int(target * 100)]
		petunjuk = ["Huruf besar (%s) dominan: satu saja sudah cukup membuat sifat %s muncul." % [b, sifat.dom],
			"Tiap kotak menggabungkan satu huruf dari atas dan satu huruf dari samping. Ketuk kotak untuk mengganti isinya.",
			{1.0: "Salah satu induk harus %s%s." % [b, b], 0.75: "Coba %s disilangkan dengan %s." % [_g(1), _g(1)], 0.5: "Coba %s disilangkan dengan %s." % [_g(1), _g(2)]}[target]]
	elif tingkat == 2:
		pot = [{"nama": "Pot X", "g": _g(rng.randi_range(0, 1)), "tahu": false}, {"nama": "Pot 1", "g": _g(0), "tahu": true}, {"nama": "Pot 2", "g": _g(2), "tahu": true}]
		misteri = [0]
		masalah = "Label Pot X hilang tertiup angin! Tanamannya %s, tetapi genotipenya bisa %s atau %s. Dari luar keduanya tampak sama." % [_d(), _g(0), _g(1)]
		tugas = "Cari tahu genotipe Pot X lewat persilangan. Kesempatan menanam: %d kali." % kesempatan
		petunjuk = ["Kalau Pot X membawa alel tersembunyi, alel itu baru terlihat bila bertemu alel resesif lain.",
			"Silangkan Pot X dengan tanaman %s (%s). Cara ini disebut uji silang." % [sifat.res, _g(2)],
			"Tanam 20 biji atau lebih dari Pot X × Pot 2. Kalau muncul satu saja yang %s, berarti Pot X = %s." % [sifat.res, _g(1)]]
	else:
		var m := rng.randi_range(0, 2)
		for i in 3:
			pot.append({"nama": "Pot " + ["X", "Y", "Z"][i], "g": _g(0) if i == m else _g(1), "tahu": false})
			misteri.append(i)
		pot.append({"nama": "Pot 1", "g": _g(2), "tahu": true})
		jawab_murni = m
		masalah = "Toko bibit ingin induk yang keturunannya selalu %s. Dari tiga pot tanpa label ini, hanya satu yang galur murni. Salah kirim, pelanggan kecewa." % _d()
		tugas = "Temukan satu pot galur murni (%s) dari X, Y, Z. Kesempatan menanam: %d kali." % [_g(0), kesempatan]
		petunjuk = ["Tanaman %s bisa %s atau %s. Yang murni tidak menyimpan alel %s." % [sifat.dom, _g(0), _g(1), b.to_lower()],
			"Uji silang tiap pot dengan Pot 1 (%s). Pakai biji yang cukup banyak." % _g(2),
			"Uji dua pot saja sudah cukup kalau bijinya 20 atau lebih. Pot yang semua anaknya %s adalah yang murni. Kalau dua-duanya memunculkan %s, sisanya yang murni." % [sifat.dom, sifat.res]]


func _kocok(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var x = a[i]
		a[i] = a[j]
		a[j] = x


func _d() -> String:
	return ("berbiji " if sifat.h != "U" else "berbunga ") + str(sifat.dom)


func _buat_panel(p: VBoxContainer) -> void:
	var nm: Array = []
	for q in pot:
		nm.append(("%s %s" % [q.nama, q.g if q.tahu else "?"]).trim_prefix("Pot " if tingkat == 3 else ""))
	p_ibu = pilihan(p, "Induk 1", nm, 0, func(_i): _induk_ganti(), pot.size())
	p_ayah = pilihan(p, "Induk 2", nm, 0, func(_i): _induk_ganti(), pot.size())
	if tingkat == 1:
		p.add_child(teks_l("Ketuk kotak Punnett di kiri untuk mengisi genotipenya.", 20, REDUP))
		atur_jalankan("Tanam")
		return
	p_tanam = pilihan(p, "Banyak biji", ["4", "20", "100"], 0, Callable(), 3)
	var b := tombol("Tanam", tanam, "daun")
	p.add_child(b)
	if tingkat == 2:
		p_simpul = pilihan(p, "Kesimpulan: Pot X adalah", [_g(0) + " (murni)", _g(1) + " (pembawa)"], -1, Callable(), 2)
	else:
		p_simpul = pilihan(p, "Kesimpulan: galur murni", ["Pot X", "Pot Y", "Pot Z"], -1, Callable(), 3)
	atur_jalankan("Kirim")


func _induk_ganti() -> void:
	sel = [0, 0, 0, 0]
	hasil = []
	hasil2 = []
	tampil = 0


func _ibu() -> String:
	return pot[p_ibu.idx].g


func _ayah() -> String:
	return pot[p_ayah.idx].g


func tanam() -> void:
	if fase != "atur":
		return
	if kesempatan <= 0:
		sfx("salah")
		pesan("Lahan kebunnya sudah penuh. Ambil kesimpulan dari catatanmu.", BATA)
		return
	kesempatan -= 1
	lapor = false
	coba += 1
	fase = "jalan"
	_tutup_pesan()
	tombol_jalan.visible = false
	tombol_petunjuk.visible = false
	_cepat_b.visible = true
	_kunci_panel(true)
	_sisa = 0.0
	_tanam_biji(BANYAK[p_tanam.idx])
	if uji_cepat:
		_habiskan()


func _tanam_biji(n: int) -> void:
	benih_n += 1
	var r2 := RandomNumberGenerator.new()
	r2.seed = hash([_benih, tingkat, benih_n])
	hasil = H.tanam(r2, _ibu(), _ayah(), n)
	hasil2 = H.tanam(r2, _ibu(), _ayah(), 400) if tingkat == 1 else []
	tampil = 0
	w = 0.0


func _boleh_jalan() -> String:
	if tingkat == 1:
		if 0 in sel:
			return "Lengkapi dulu keempat kotak Punnett. Ketuk kotaknya."
		return ""
	if p_simpul.idx < 0:
		return "Pilih kesimpulanmu dulu."
	if catatan.is_empty():
		return "Belum ada bukti. Tanam dulu hasil persilangannya."
	return ""


func _mulai_jalan() -> void:
	w = 0.0
	if tingkat == 1:
		_tanam_biji(20)
	else:
		lapor = true


func _langkah(dt: float) -> void:
	w += dt
	if lapor:
		if w > 1.2:
			_nilai_simpul()
		return
	var laju := maxf(6.0, hasil.size() / 3.0)
	var lama := tampil
	tampil = mini(int(w * laju), hasil.size())
	if tampil != lama and tampil % 3 == 0:
		sfx("geser")
	if tampil < hasil.size() or w < hasil.size() / laju + (1.2 if tingkat > 1 else 3.6):
		return
	if tingkat == 1:
		_nilai_punnett()
		return
	var d := 0
	for g in hasil:
		d += 1 if H.dominan(g) else 0
	catatan.append([p_ibu.idx, p_ayah.idx, d, hasil.size() - d])
	kembali_atur()


func _dom_n(a: Array) -> int:
	var n := 0
	for g in a:
		if H.dominan(g):
			n += 1
	return n


func _nilai_punnett() -> void:
	var pn := H.punnett(_ibu(), _ayah())
	var p := H.peluang_dominan(_ibu(), _ayah())
	var d20 := _dom_n(hasil)
	var d400 := _dom_n(hasil2)
	var d := [["Peluang " + sifat.dom, "%s%%" % G.angka(p * 100)], ["20 biji", "%s%%" % G.angka(d20 * 5.0)], ["400 biji", "%s%%" % G.angka(d400 / 4.0, 1)]]
	for i in 4:
		if _g(sel[i] - 1) != pn[i]:
			gagal("Ada isi persegi Punnett yang keliru (kotak bertanda merah). Gabungkan huruf di atas dengan huruf di samping.", d)
			return
	if not is_equal_approx(p, target):
		gagal("Persegi Punnettmu benar, tetapi peluang %s hanya %s%%, sedangkan pesanan %s%%." % [sifat.dom, G.angka(p * 100), G.angka(target * 100)] if p < target else "Persegi Punnettmu benar, tetapi peluang %s mencapai %s%%, sedangkan pesanan %s%%." % [sifat.dom, G.angka(p * 100), G.angka(target * 100)], d)
		return
	berhasil(3, "Pesanan siap! Dari 20 biji hasilnya %s%%, dari 400 biji %s%%. Makin banyak biji, makin dekat ke %s%%." % [G.angka(d20 * 5.0), G.angka(d400 / 4.0, 1), G.angka(target * 100)], d)


## Untuk satu pot: "pembawa" bila pernah muncul anak resesif, "murni" bila buktinya cukup, selain itu "".
func bukti(i: int) -> String:
	var ragu := 1.0  # peluang tidak melihat anak resesif seandainya pot ini pembawa
	for c in catatan:
		if not (c[0] == i or c[1] == i):
			continue
		var lain: int = c[1] if c[0] == i else c[0]
		var g: String = pot[lain].g
		if c[3] > 0:
			return "pembawa"
		if lain == i:
			ragu *= pow(0.75, c[2])
		elif pot[lain].tahu:
			ragu *= pow({_g(0): 1.0, _g(1): 0.75, _g(2): 0.5}[g], c[2])
	return "murni" if ragu < 0.01 else ""


func _nilai_simpul() -> void:
	var d: Array = [["Silang", "%s : %s" % [sifat.dom, sifat.res]]]
	for c in catatan:
		d.append(["%s × %s" % [str(pot[c[0]].nama).trim_prefix("Pot "), str(pot[c[1]].nama).trim_prefix("Pot ")], "%d : %d" % [c[2], c[3]]])
	var q := 3 if catatan.size() <= (2 if tingkat == 2 else 3) else 2
	if tingkat == 2:
		var kira: String = "murni" if p_simpul.idx == 0 else "pembawa"
		var b := bukti(0)
		if b == "":
			gagal("Buktinya belum cukup. Kebetulan bisa membuat semua anak tampak %s, apalagi kalau bijinya sedikit atau pasangannya kurang tepat." % sifat.dom, d)
		elif b != kira:
			gagal("Coba lihat catatanmu lagi. " + ("Ada anak yang %s, jadi Pot X pasti menyumbang alel %s." % [sifat.res, str(sifat.h).to_lower()] if b == "pembawa" else "Tidak ada satu pun anak yang %s walau bijinya banyak." % sifat.res), d)
		else:
			_singkap(true)
			berhasil(q, "Benar! Genotipe Pot X adalah %s, dan catatanmu membuktikannya." % pot[0].g, d)
		return
	var i := p_simpul.idx
	var bk: Array = [bukti(0), bukti(1), bukti(2)]
	if bk[i] == "pembawa":
		gagal("%s pernah menghasilkan anak yang %s, jadi pasti menyimpan alel resesif." % [pot[i].nama, sifat.res], d)
	elif bk[i] == "" and bk.count("pembawa") < 2:
		gagal("Buktinya belum cukup untuk %s. Uji dengan tanaman %s dan biji yang lebih banyak." % [pot[i].nama, sifat.res], d)
	else:
		_singkap(true)
		berhasil(q, "Tepat! %s galur murni %s. Toko bibit langsung memesan." % [pot[i].nama, _g(0)], d)


## Setelah kesimpulan benar, genotipe asli diperlihatkan juga di label dan persegi Punnett.
func _singkap(buka: bool) -> void:
	for i in misteri:
		pot[i].tahu = buka


func _siap_lagi() -> void:
	_singkap(false)
	lapor = false
	w = 0.0
	if tingkat > 1 and kesempatan <= 0:
		kesempatan = 2
		pesan("Pak RT Dodi membuka satu petak lagi: kamu dapat 2 kesempatan menanam tambahan.", KUNYIT)


# --- sentuh & gambar -------------------------------------------------------------------------------------------------

func _pn() -> Vector2:
	return Vector2(L * 0.05 + 74, 280)


func _sentuh(jenis: String, pos: Vector2) -> void:
	if tingkat != 1 or jenis != "tekan":
		return
	for i in 4:
		if _kotak_pn(i).has_point(pos):
			sfx("klik")
			sel[i] = sel[i] % 3 + 1
			hasil = []
			hasil2 = []


func _kotak_pn(i: int) -> Rect2:
	var u := 96.0
	return Rect2(_pn() + Vector2((i % 2) * u, (i / 2) * u), Vector2(u - 4, u - 4))


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 260, "siang")
	for i in 10:
		G.gedung(c, Rect2(L * i / 10.0, 90 + G.acak(i + 3) * 90, L / 10.0 + 3, 200), i, Color("7f9fac"), 0.12)
	# atap & pagar
	G.gradasi(c, Rect2(-10, 226, L + 20, 440), Color("b9a58a"), Color("8f7c64"))
	for i in 24:
		G.garis(c, Vector2(L * i / 23.0, 188), Vector2(L * i / 23.0, 232), Color("e9efe9"), 4)
	G.garis(c, Vector2(-10, 188), Vector2(L + 10, 188), Color("e9efe9"), 7)
	for i in 7:
		c.draw_line(Vector2(L * i / 6.0 - 60, 660), Vector2(L * 0.5 + (i - 3) * L * 0.09, 232), Color(0, 0, 0, 0.07), 3, true)


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 2, 10)
	# deretan pot induk
	for i in pot.size():
		var p := Vector2(L * (0.5 + (i - (pot.size() - 1) * 0.5) * 0.17), 226)
		var pilih: bool = p_ibu != null and (p_ibu.idx == i or p_ayah.idx == i)
		if pilih:
			G.elips(c, p + Vector2(0, 2), 56, 13, Color(KUNYIT, 0.55))
		_tanaman(c, p, pot[i].g, 1.0)
		G.label(c, p + Vector2(0, 26), "%s: %s" % [pot[i].nama, pot[i].g if pot[i].tahu else "?"], 20, KUNYIT if pilih else TEKS)
	_gambar_punnett(c)
	_gambar_petak(c)


func _tanaman(c: CanvasItem, p: Vector2, g: String, s: float) -> void:
	G.poli(c, PackedVector2Array([p + Vector2(-26, -34) * s, p + Vector2(26, -34) * s, p + Vector2(19, 0) * s, p + Vector2(-19, 0) * s]), Color("b5623f"))
	c.draw_rect(Rect2(p + Vector2(-29, -40) * s, Vector2(58, 9) * s), Color("cf7a52"))
	var a := p + Vector2(0, -38) * s
	var g0 := sin(t * 1.2 + p.x) * 3 * s
	G.jalur(c, G.kurva(a, a + Vector2(-10, -50) * s, a + Vector2(g0, -98 * s)), Color("4f8f3f"), 4 * s)
	for k in 5:
		var q := a + Vector2(g0 * k / 5.0 - 3 * s, (-14 - k * 17) * s)
		var sd := 1.0 if k % 2 == 0 else -1.0
		G.elips(c, q + Vector2(15 * sd, -3) * s, 14 * s, 7 * s, Color("5fa84a").lightened(0.05 * k), -0.4 * sd)
	var u := a + Vector2(g0, -100 * s)
	if sifat.h == "U":
		_sifat(c, u, g, 1.5 * s)
	else:
		G.elips(c, a + Vector2(20, -52) * s, 24 * s, 9 * s, Color("8cc46a"), 0.5)
		for k in 3:
			_sifat(c, a + Vector2(8 + k * 12, -59 + k * 7) * s, g, 0.62 * s)


## Gambar satu biji/bunga menurut fenotipenya.
func _sifat(c: CanvasItem, p: Vector2, g: String, s: float) -> void:
	var d := H.dominan(g)
	match str(sifat.h):
		"B":
			if d:
				G.bulat(c, p, 11 * s, Color("e3c24a"))
				G.bulat(c, p + Vector2(-3, -4) * s, 3 * s, Color(1, 1, 1, 0.6))
			else:
				var a := PackedVector2Array()
				for i in 14:
					a.append(p + Vector2.RIGHT.rotated(i * TAU / 14) * (11.0 if i % 2 == 0 else 8.0) * s)
				G.poli(c, a, Color("c9a63c"))
				G.jalur(c, G.kurva(p + Vector2(-6, -2) * s, p + Vector2(0, 5) * s, p + Vector2(6, -3) * s, 6), Color("8a6d20"), 2 * s)
				G.jalur(c, G.kurva(p + Vector2(-4, 5) * s, p + Vector2(1, 0) * s, p + Vector2(5, 5) * s, 6), Color("8a6d20"), 1.6 * s)
		"K":
			G.bulat(c, p, 11 * s, Color("f0c93c") if d else Color("5f9f45"))
			G.bulat(c, p + Vector2(-3, -4) * s, 3 * s, Color(1, 1, 1, 0.6))
		_:
			var ww := Color("8e4fc0") if d else Color("fbf8ff")
			for i in 5:
				G.elips(c, p + Vector2.UP.rotated(i * TAU / 5) * 6.5 * s, 5 * s, 6.5 * s, ww if i % 2 == 0 else ww.darkened(0.08), i * TAU / 5)
			G.bulat(c, p, 3.4 * s, Color("f2c94c"))


func _gambar_punnett(c: CanvasItem) -> void:
	if p_ibu == null:
		return
	var o := _pn()
	G.kotak(c, Rect2(o.x - 78, o.y - 6, 284, 262), 16, Color(LATAR, 0.93), TEPI, 2)
	var sembunyi: bool = not (pot[p_ibu.idx].tahu and pot[p_ayah.idx].tahu)
	var a := _ibu()
	var b := _ayah()
	for i in 2:
		var hu: String = b[i] if pot[p_ayah.idx].tahu else (sifat.h if i == 0 else "?")
		var hk: String = a[i] if pot[p_ibu.idx].tahu else (sifat.h if i == 0 else "?")
		G.teks(c, _kotak_pn(i).get_center() + Vector2(0, 126 + 96 - 48), hu, 28, KUNYIT, 1)
		G.teks(c, Vector2(o.x - 32, _kotak_pn(i * 2).get_center().y), hk, 28, KUNYIT, 1)
	var pn := H.punnett(a, b)
	for i in 4:
		var r := _kotak_pn(i)
		r.position.y += 4
		var isi := ""
		var tepi := TEPI
		if tingkat == 1:
			isi = _g(sel[i] - 1) if sel[i] > 0 else ""
			if fase == "akibat" and isi != pn[i]:
				tepi = BATA
		elif not sembunyi:
			isi = pn[i]
		G.kotak(c, r, 10, Color("fbf6ea"), tepi, 3)
		if isi != "":
			G.teks(c, r.get_center() + Vector2(0, 24), isi, 26, LATAR, 1)
			_sifat(c, r.get_center() + Vector2(0, -16), isi, 1.35)
		else:
			G.teks(c, r.get_center(), "ketuk" if tingkat == 1 else "?", 20 if tingkat == 1 else 34, Color("9a8562"), 1)


func _gambar_petak(c: CanvasItem) -> void:
	var x0 := _pn().x + 224
	var r := Rect2(x0, 274, L - x0 - 16, 262)
	G.kotak(c, r, 14, Color("6b4a33"), Color("8a623c"), 7)
	for i in 5:
		c.draw_line(Vector2(r.position.x + 12, r.position.y + 48 + i * 48), Vector2(r.end.x - 12, r.position.y + 48 + i * 48), Color("573a27"), 5)
	if hasil.is_empty():
		G.teks(c, r.get_center(), "Petak semai kosong", 22, Color("d9c3a0"), 1)
	else:
		var n := hasil.size()
		var kol := 4 if n <= 4 else (10 if n <= 20 else 20)
		var brs := ceili(float(n) / kol)
		var s := minf(1.4, minf(r.size.x / kol / 26.0, r.size.y / brs / 30.0))
		for i in tampil:
			var q := r.position + Vector2((i % kol + 0.5) * r.size.x / kol, (i / kol + 0.5) * (r.size.y - 12) / brs + 6)
			var e := clampf((w * maxf(6.0, n / 3.0) - i) * 0.5, 0, 1) if fase == "jalan" else 1.0
			_sifat(c, q, hasil[i], s * e)
	# batang perbandingan / catatan
	var k := Rect2(16, 546, L - 32, 100)
	G.kotak(c, k, 14, Color(LATAR, 0.95), TEPI, 2)
	if tingkat == 1:
		if hasil.is_empty():
			G.teks(c, k.get_center(), "Hasil tanam akan dibandingkan di sini", 20, REDUP, 1)
			return
		_batang(c, Rect2(k.position + Vector2(16, 8), Vector2(k.size.x - 32, 38)), "20 biji", hasil.slice(0, tampil))
		var f := clampf((w - 3.6) / 2.2, 0, 1) if fase == "jalan" else 1.0
		_batang(c, Rect2(k.position + Vector2(16, 54), Vector2(k.size.x - 32, 38)), "400 biji", hasil2.slice(0, int(400 * f)))
	else:
		G.teks(c, k.position + Vector2(16, 22), "Catatan silang (sisa %d kali tanam)" % kesempatan, 20, KUNYIT)
		if fase == "jalan" and not lapor:
			var d := _dom_n(hasil.slice(0, tampil))
			G.teks(c, Vector2(k.end.x - 16, k.position.y + 22), "%d %s, %d %s" % [d, sifat.dom, tampil - d, sifat.res], 20, TEKS, 2)
		var m := catatan.slice(-3)
		for i in m.size():
			var lb := (k.size.x - 24) / 3.0
			var q := Rect2(k.position + Vector2(12 + i * lb, 40), Vector2(lb - 8, 52))
			G.kotak(c, q, 8, KARTU_W)
			G.teks(c, q.position + Vector2(10, 15), "%s × %s" % [pot[m[i][0]].nama, pot[m[i][1]].nama], 20, TEKS)
			G.teks(c, q.position + Vector2(10, 38), "%d %s, %d %s" % [m[i][2], sifat.dom, m[i][3], sifat.res], 20, REDUP if m[i][3] == 0 else BATA.lightened(0.35))


func _batang(c: CanvasItem, r: Rect2, nama: String, a: Array) -> void:
	G.teks(c, Vector2(r.position.x, r.get_center().y), nama, 20, REDUP)
	var b := Rect2(r.position + Vector2(96, 4), Vector2(r.size.x - 96, r.size.y - 8))
	G.kotak(c, b, 8, TEPI)
	if a.is_empty():
		return
	var d := _dom_n(a)
	var f := float(d) / a.size()
	if f > 0:
		G.kotak(c, Rect2(b.position, Vector2(b.size.x * f, b.size.y)), 8, KUNYIT)
	G.teks(c, b.position + Vector2(12, b.size.y * 0.5), "%s %d (%s%%)" % [sifat.dom, d, G.angka(f * 100, 1)], 20, LATAR if f > 0.25 else TEKS)
	if f < 0.76:
		G.teks(c, Vector2(b.end.x - 12, b.get_center().y), "%s %d" % [sifat.res, a.size() - d], 20, TEKS, 2)
	if tingkat == 1:
		G.garis(c, Vector2(b.position.x + b.size.x * target, b.position.y - 4), Vector2(b.position.x + b.size.x * target, b.end.y + 4), BATA, 4)


func _konsep() -> String:
	var a := _ibu()
	var b := _ayah()
	var s := "Tiap tanaman punya dua alel untuk satu sifat, dan hanya satu yang diwariskan ke setiap anak. Alel %s dominan menutupi alel %s. Karena itu %s dan %s tampak sama ([b]fenotipe[/b]) walau [b]genotipenya[/b] berbeda.\n" % [sifat.h, str(sifat.h).to_lower(), _g(0), _g(1)]
	if tingkat == 1:
		s += "[color=#f2b33d]%s × %s: %s, peluang %s = %s%%[/color]\n" % [a, b, ", ".join(H.punnett(a, b)), sifat.dom, G.angka(H.peluang_dominan(a, b) * 100)]
	else:
		s += "Menyilangkan dengan tanaman resesif disebut [b]uji silang[/b]:\n[color=#f2b33d]%s × %s: semua %s.   %s × %s: kira-kira separuh %s[/color]\n" % [_g(0), _g(2), sifat.dom, _g(1), _g(2), sifat.res]
	return s + "Persegi Punnett memberi peluang, bukan kepastian. Dengan 4 biji hasilnya bisa jauh meleset, dengan ratusan biji hasilnya mendekati peluang.\n[color=#a9c0c6]Penyederhanaan: satu sifat diatur satu gen dengan dominansi penuh, seperti percobaan Mendel pada ercis. Biji di gambar pot menunjukkan sifat biji asal tanaman itu. Banyak sifat, termasuk pada manusia, dipengaruhi banyak gen dan lingkungan.[/color]"


func _cek() -> Array:
	var h: String = ["T", "M", "R"][rng.randi_range(0, 2)]
	var k := h.to_lower()
	var n := rng.randi_range(2, 6) * 40
	return [
		{"q": "%s%s disilangkan dengan %s%s. Dari %d keturunan, kira-kira berapa yang menunjukkan sifat resesif?" % [h, k, h, k, n], "pilihan": [str(n / 4), str(n / 2), str(n * 3 / 4)], "benar": 0, "jelas": "Peluang %s%s = 1/4, jadi 1/4 × %d = %d." % [k, k, n, n / 4]},
		{"q": "Dua tanaman berbunga ungu menghasilkan satu anak berbunga putih (putih resesif). Apa kesimpulannya?", "pilihan": ["Kedua induknya membawa alel putih", "Hanya satu induk yang membawa alel putih", "Salah satu induknya galur murni ungu"], "benar": 0, "jelas": "Anak resesif menerima satu alel resesif dari setiap induk."}]


func _isi_benar() -> void:
	if tingkat == 1:
		for i in 3:
			for j in 3:
				if is_equal_approx(H.peluang_dominan(pot[i].g, pot[j].g), target):
					p_ibu.isi(i)
					p_ayah.isi(j)
		var pn := H.punnett(_ibu(), _ayah())
		for i in 4:
			while sel[i] == 0 or _g(sel[i] - 1) != pn[i]:
				_sentuh("tekan", _kotak_pn(i).get_center())
		return
	p_tanam.isi(2)
	p_ayah.isi(2 if tingkat == 2 else 3)
	for i in (1 if tingkat == 2 else 2):
		p_ibu.isi(i)
		if bukti(i) == "":
			tanam()
	if tingkat == 2:
		p_simpul.isi(0 if bukti(0) == "murni" else 1)
	else:
		p_simpul.isi(0 if bukti(0) == "murni" else (1 if bukti(1) == "murni" else 2))


func _isi_salah() -> void:
	if tingkat == 1:
		for i in 4:
			while sel[i] != 1:
				_sentuh("tekan", _kotak_pn(i).get_center())
		for i in 3:
			if pot[i].g == _g(2):
				p_ibu.isi(i)
				p_ayah.isi(i)
		for i in 4:
			while sel[i] != 1:
				_sentuh("tekan", _kotak_pn(i).get_center())
		return
	p_ibu.isi(0)
	p_ayah.isi(1 if tingkat == 2 else 0)
	p_tanam.isi(0)
	if catatan.is_empty():
		tanam()
	p_simpul.isi((1 if pot[0].g == _g(0) else 0) if tingkat == 2 else (jawab_murni + 1) % 3)
