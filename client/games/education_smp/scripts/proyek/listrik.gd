extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Rangkaian rumah susun: seri/paralel, V = I·R, daya, sekering, lalu tagihan kWh.

const DODI := {"baju": "4a6fa0", "rambut": "3a3532", "kumis": true, "kulit": "b8804f"}
const SEK := [1.0, 2.0, 3.0, 5.0, 10.0]
const HARI := 30
const TARIF := 1500  # rupiah per kWh, tarif contoh untuk permainan

var sumber := 12.0
var bagian: Array = []     # isi rak: komponen
var kunci: Array = []      # indeks bagian untuk 6 dudukan (null = kosong)
var perlu_saklar := false
var kartu2: Array = []
var dudukan: Array = [null, null, null, null, null, null]
var p_sek: Pilihan
var kunci_sek := 0
var kabel_kuat := 5.0
var hitung := {}
var tahap := 0
var w := 0.0
var saklar_mati := -1
var catat_mati: Array = []
# tagihan
var alat: Array = []       # {nama, watt, perlu, maks, hemat}
var g_jam: Array = []
var p_lampu: Pilihan
var anggaran := 0
var hari := 0.0


static func info() -> Dictionary:
	return {"id": "listrik", "judul": "Listrik Rumah Susun", "mapel": "ipa", "topik": "listrik_magnet", "kelas": 9,
		"tujuan": "Merangkai lampu dengan aman dan menghemat tagihan listrik.",
		"cara": ["Seret komponen ke papan rangkaian baterai 12 volt.", "Nyalakan. Lihat arus, terang lampu, dan sekeringnya.", "Lanjutkan dengan mengatur pemakaian listrik satu bulan."],
		"konsep": "I = V : R, P = V × I, energi = daya × waktu."}


static func lampu(v: float, p: float) -> Dictionary:
	return {"t": "lampu", "v": v, "w": p}


func _siapkan() -> void:
	penutur = {"nama": "Pak RT Dodi", "gaya": DODI}
	babak = 0
	babak_total = 2
	mutu = []
	dudukan = [null, null, null, null, null, null]
	hitung = {}
	saklar_mati = -1
	perlu_saklar = tingkat >= 2
	var daya := [3.0, 6.0, 12.0]
	var n := 2 if tingkat == 1 else 3
	bagian = []
	kunci = [null, null, null, null, null, null]
	if tingkat < 3:
		for i in n:
			kunci[i * 2] = bagian.size()
			bagian.append(lampu(12.0, daya[rng.randi_range(0, 2)]))
			kunci[i * 2 + 1] = bagian.size()
			bagian.append({"t": "saklar", "nyala": true} if perlu_saklar else {"t": "kabel"})
		if tingkat == 1:
			bagian.append({"t": "kabel"})
	else:
		# dua lampu 6 V harus seri, dua lampu 12 V paralel dengan saklar
		var p6: float = [3.0, 6.0][rng.randi_range(0, 1)]
		kunci = [0, 1, 2, 3, 4, 5]
		bagian = [lampu(6.0, p6), lampu(6.0, p6), lampu(12.0, daya[rng.randi_range(0, 2)]), {"t": "saklar", "nyala": true}, lampu(12.0, daya[rng.randi_range(0, 2)]), {"t": "saklar", "nyala": true}]
	var i_tot: float = H.listrik_hitung(sumber, _cabang(kunci), 999.0).i_total
	kunci_sek = 0
	while SEK[kunci_sek] < i_tot + 0.05:
		kunci_sek += 1
	kabel_kuat = SEK[mini(kunci_sek + 1, SEK.size() - 1)]
	_buat_tagihan()
	_teks_babak()
	masalah = "Lampu tangga rumah susun Kota Tunas redup, padam bergantian, dan tagihannya membengkak. Sebelum memperbaiki yang asli, aku mau mencoba rancangannya di papan latihan bertegangan rendah. Bantu aku merangkainya, ya."


func _teks_babak() -> void:
	if babak == 0:
		tugas = {1: "1/2 Nyalakan kedua lampu dengan terang penuh memakai baterai 12 V.",
			2: "1/2 Tiga lampu terang penuh, masing-masing punya saklar. Pilih sekering yang aman.",
			3: "1/2 Empat lampu terang penuh. Lampu 6 V jangan sampai putus! Pilih sekeringnya."}[tingkat]
		petunjuk = ["Setiap cabang di papan mendapat tegangan 12 V. Dua lampu di satu cabang harus berbagi tegangan.",
			"Lampu 12 V: satu per cabang, sisanya diisi kabel atau saklar. " + ("Dua lampu 6 V yang sama: taruh berdua dalam satu cabang." if tingkat == 3 else "Rangkaian paralel membuat tiap lampu dapat 12 V."),
			"Arus tiap lampu = daya : tegangan. Jumlahkan, lalu pilih sekering sedikit di atasnya: %s A." % G.angka(SEK[kunci_sek]) if tingkat > 1 else "Cabang 1: lampu + kabel. Cabang 2: lampu + kabel. Cabang 3 dibiarkan kosong."]
	else:
		tugas = "2/2 Tagihan 30 hari paling banyak %s, tanpa mengurangi kebutuhan warga." % G.rupiah(anggaran)
		petunjuk = ["Energi (kWh) = daya (watt) × jam × 30 hari : 1000. Alat mana yang paling boros?",
			"LED memberi terang yang sama dengan daya jauh lebih kecil. Lalu kurangi jam sampai batas kebutuhan.",
			"Pakai LED, lalu %s." % ", ".join(alat.map(func(a): return "%s %d jam" % [str(a.nama).to_lower(), a.perlu]))]


func _buat_tagihan() -> void:
	var jl := rng.randi_range(4, 8)
	alat = [
		{"nama": "Lampu tangga", "watt": jl * 60, "led": jl * 9, "n": jl, "perlu": rng.randi_range(10, 12), "alasan": "malam sampai pagi"},
		{"nama": "Pompa air", "watt": [250, 375, 500][rng.randi_range(0, 2)], "perlu": rng.randi_range(2, 4), "alasan": "mengisi tandon"},
		{"nama": "Kipas aula", "watt": [100, 150, 200][rng.randi_range(0, 2)], "perlu": rng.randi_range(4, 7), "alasan": "latihan warga"}]
	var e := 0.0
	for i in 3:
		e += H.kwh(alat[i].get("led", alat[i].watt), alat[i].perlu, HARI)
	anggaran = int(ceilf(e * TARIF * {1: 1.25, 2: 1.12, 3: 1.05}[tingkat] / 1000.0)) * 1000


func _cabang(isi: Array) -> Array:
	var o: Array = []
	for i in 3:
		var b: Array = []
		for j in 2:
			var k = isi[i * 2 + j]
			if k is Control:
				k = bagian[k.data]
			elif k != null:
				k = bagian[k]
			b.append(k)
		o.append(b)
	return o


func _ganti_babak() -> void:
	hitung = {}
	hari = 0.0
	_teks_babak()
	isi_ulang_panel()


func _buat_panel(p: VBoxContainer) -> void:
	buang_kartu(kartu2)
	if babak == 0:
		if tingkat > 1:
			var nm: Array = []
			for s in SEK:
				nm.append(G.angka(s) + " A")
			p_sek = pilihan(p, "Sekering", nm, 0, Callable(), 3)
			p.add_child(teks_l("Kabel papan kuat sampai %s A. Sekering harus putus lebih dulu." % G.angka(kabel_kuat), 20, REDUP))
		else:
			p_sek = null
			p.add_child(teks_l("Sekering terpasang: 3 A", 20, REDUP))
		p.add_child(teks_l("Angka pada lampu adalah tegangan dan daya saat terang penuh.", 20, REDUP))
		p.add_child(teks_l("Ini baterai 12 V. Jangan pernah mencobanya pada stopkontak rumah: 220 V bisa mematikan.", 20, BATA.lightened(0.35)))
		p.add_child(tombol("Kosongkan papan", _kosongkan, "garis"))
		dudukan = [null, null, null, null, null, null]
		for i in bagian.size():
			kartu2.append(kartu(_rak(i), Vector2(108, 96), _nama(bagian[i]), _ikon.bind(bagian[i]), i))
	else:
		p_lampu = pilihan(p, "Jenis lampu tangga", ["Pijar 60 W", "LED 9 W"], 0, func(_i): pass, 2)
		g_jam = []
		for a in alat:
			g_jam.append(geser(p, "%s (min. %d)" % [a.nama, a.perlu], 0, 24, 1, 14 if a.nama == "Lampu tangga" else 8, "jam"))
		p.add_child(teks_l("Lama menyala per hari. Angka min. adalah kebutuhan warga.", 20, REDUP))
		p.add_child(teks_l("Tarif contoh: %s per kWh" % G.rupiah(TARIF), 20, REDUP))


static func _nama(b: Dictionary) -> String:
	if b.t == "lampu":
		return "%s V %s W" % [G.angka(b.v), G.angka(b.w)]
	return "Saklar" if b.t == "saklar" else "Kabel"


# --- papan -----------------------------------------------------------------------------------------------------------

func _rak(i: int) -> Vector2:
	return Vector2(L * 0.5 + (i - (bagian.size() - 1) * 0.5) * 122.0, 592)


func _xc(i: int) -> float:
	return L * 0.44 + i * minf(L * 0.21, 200.0)


func _duduk(i: int) -> Vector2:
	return Vector2(_xc(i / 2), 196 + (i % 2) * 132)


func _tata_ulang() -> void:
	for i in kartu2.size():
		var k = kartu2[i]
		k.rumah = _rak(i)
		var d := dudukan.find(k)
		k.ke(_duduk(d) if d >= 0 else k.rumah, 0.0)


func _kosongkan() -> void:
	if fase != "atur":
		return
	dudukan = [null, null, null, null, null, null]
	for k in kartu2:
		k.pulang()


func _kartu_dilepas(k: Control, pos: Vector2) -> bool:
	var dari := dudukan.find(k)
	for i in 6:
		if pos.distance_to(_duduk(i)) < 74:
			if dari == i:
				k.ke(_duduk(i))
				return true
			var lama = dudukan[i]
			dudukan[i] = k
			if dari >= 0:
				dudukan[dari] = lama
				if lama != null:
					lama.ke(_duduk(dari))
			elif lama != null:
				lama.pulang()
			k.ke(_duduk(i))
			return true
	if dari >= 0:
		dudukan[dari] = null
	return false


func _nilai_sek() -> float:
	return SEK[p_sek.idx] if p_sek != null else 3.0


func _boleh_jalan() -> String:
	if babak == 0:
		for d in dudukan:
			if d != null:
				return ""
		return "Papannya masih kosong. Seret komponen dari bawah."
	return ""


func _mulai_jalan() -> void:
	w = 0.0
	tahap = 0
	saklar_mati = -1
	hari = 0.0
	if babak == 0:
		for b in bagian:
			if b.t == "saklar":
				b.nyala = true
		_hitung()


func _hitung() -> void:
	hitung = H.listrik_hitung(sumber, _cabang(dudukan), _nilai_sek())


func _langkah(dt: float) -> void:
	w += dt
	if babak == 1:
		_langkah_tagihan(dt)
		return
	if tahap == 0:
		if hitung.sekering_putus and w > 0.8:
			percik(_pos_sek(), "api", 24)
			sfx("salah")
			if hitung.korslet:
				gagal("Hubungan singkat! Ada cabang tanpa lampu, jadi hampir tidak ada hambatan dan arusnya melonjak. Untung sekeringnya putus.", _data())
			else:
				gagal("Sekering putus. Arus %s A melewati batas %s A." % [G.angka(hitung.i_minta, 2), G.angka(_nilai_sek())], _data())
			return
		if w > 2.6:
			_periksa()
		return
	# uji saklar satu per satu
	var sk := _daftar_saklar()
	var j := int(w / 1.1)
	if j >= sk.size():
		for b in bagian:
			if b.t == "saklar":
				b.nyala = true
		saklar_mati = -1
		_hitung()
		_lulus_rangkaian()
		return
	if saklar_mati != sk[j]:
		saklar_mati = sk[j]
		sfx("klik")
		for i in bagian.size():
			if bagian[i].t == "saklar":
				bagian[i].nyala = i != saklar_mati
		_hitung()


func _daftar_saklar() -> Array:
	var o: Array = []
	for d in dudukan:
		if d != null and bagian[d.data].t == "saklar":
			o.append(d.data)
	return o


func _data() -> Array:
	var d := [["Arus total", G.angka(hitung.i_minta, 2) + " A" if not hitung.korslet else "sangat besar"], ["Sekering", G.angka(_nilai_sek()) + " A"]]
	if not hitung.sekering_putus:
		d.append(["Daya total", G.angka(hitung.i_total * sumber, 1) + " W"])
	return d


func _periksa() -> void:
	var redup := 0
	var putus := 0
	var pas := 0
	for c in hitung.lampu:
		for l in c:
			if l == null:
				continue
			if l.rasio > 1.5:
				putus += 1
			elif l.rasio < 0.85:
				redup += 1
			else:
				pas += 1
	var perlu := 0
	for b in bagian:
		if b.t == "lampu":
			perlu += 1
	if putus > 0:
		for i in 6:
			if dudukan[i] != null and hitung.lampu[i / 2][i % 2] != null and hitung.lampu[i / 2][i % 2].rasio > 1.5:
				percik(_duduk(i), "asap", 10)
		gagal("Lampu 6 V putus! Ia menerima tegangan terlalu besar, dayanya %s kali lipat dari seharusnya." % G.angka(_rasio_maks(), 1), _data())
	elif redup > 0:
		gagal("%d lampu redup atau padam. Lampu yang diseri membagi tegangan, sedangkan cabang yang belum tersambung tidak dialiri arus." % redup, _data())
	elif pas < perlu:
		gagal("Masih ada %d lampu yang belum dipasang." % (perlu - pas), _data())
	elif perlu_saklar and not _saklar_lengkap():
		gagal("Terang semua, tetapi tiap lampu 12 V harus punya saklarnya sendiri.", _data())
	elif tingkat > 1 and _nilai_sek() > kabel_kuat:
		gagal("Lampunya menyala, tetapi sekering %s A terlalu besar. Kabelnya hanya kuat %s A, jadi kabel bisa terbakar sebelum sekering putus." % [G.angka(_nilai_sek()), G.angka(kabel_kuat)], _data())
	else:
		tahap = 1
		w = 0.0


func _rasio_maks() -> float:
	var m := 0.0
	for c in hitung.lampu:
		for l in c:
			if l != null:
				m = maxf(m, l.rasio)
	return m


func _saklar_lengkap() -> bool:
	for c in _cabang(dudukan):
		var ada := false
		var l12 := false
		for k in c:
			if k != null:
				ada = ada or k.t == "saklar"
				l12 = l12 or (k.t == "lampu" and k.v > 6.0)
		if l12 and not ada:
			return false
	return true


func _lulus_rangkaian() -> void:
	var q := 3
	if tingkat > 1 and p_sek.idx != kunci_sek:
		q = 2
	babak_selesai(q, "Semua lampu terang penuh, arus total %s A.%s Sekarang urus tagihannya." % [G.angka(hitung.i_total, 2), " Satu saklar dimatikan, lampu lain tetap menyala." if perlu_saklar else ""], _data())


func _watt(i: int) -> float:
	return float(alat[i].led) if i == 0 and p_lampu.idx == 1 else float(alat[i].watt)


func _energi() -> float:
	var e := 0.0
	for i in 3:
		e += H.kwh(_watt(i), g_jam[i].nilai, HARI)
	return e


func _langkah_tagihan(dt: float) -> void:
	hari = minf(hari + dt * 6.5, HARI)
	if hari < HARI or w < 5.0:
		return
	var e := _energi()
	var biaya := int(roundf(e * TARIF))
	var d: Array = []
	for i in 3:
		d.append([alat[i].nama, G.angka(H.kwh(_watt(i), g_jam[i].nilai, HARI), 1) + " kWh"])
	d.append(["Tagihan", G.rupiah(biaya)])
	for i in 3:
		if g_jam[i].nilai < alat[i].perlu:
			gagal("Hemat, tetapi warga protes: %s hanya %d jam, padahal perlu %d jam untuk %s." % [str(alat[i].nama).to_lower(), int(g_jam[i].nilai), alat[i].perlu, alat[i].alasan], d)
			return
	if biaya > anggaran:
		gagal("Tagihan %s, lebih %s dari anggaran. Cari batang yang paling tinggi." % [G.rupiah(biaya), G.rupiah(biaya - anggaran)], d)
	else:
		babak_selesai(3, "Tagihan turun menjadi %s dan kebutuhan warga tetap terpenuhi." % G.rupiah(biaya), d)


func _siap_lagi() -> void:
	hitung = {}
	hari = 0.0
	saklar_mati = -1
	for b in bagian:
		if b.t == "saklar":
			b.nyala = true


# --- gambar ----------------------------------------------------------------------------------------------------------

func _gambar_latar(c: CanvasItem) -> void:
	if babak == 0:
		G.gradasi(c, Rect2(-10, -300, L + 20, 830), Color("40606e"), Color("2c4754"))
		for i in 5:
			for j in 4:
				G.kotak(c, Rect2(L * i / 5.0 + 8, j * 132 + 6, L / 5.0 - 16, 118), 6, Color(1, 1, 1, 0.025))
		G.kotak(c, Rect2(26, 60, L - 52, 450), 20, Color("e8dcc0"), Color("b99b68"), 6, 10)
		for x in [48.0, L - 48]:
			for y in [82.0, 488.0]:
				G.bulat(c, Vector2(x, y), 7, Color("8f8a80"))
		c.draw_rect(Rect2(-10, 530, L + 20, 140), Color("1a2f39"))
	else:
		G.langit(c, L, 420, "malam")
		for i in 7:
			G.gedung(c, Rect2(L * i / 7.0, 190 + G.acak(i) * 120, L / 7.0 + 4, 400), i, Color("34566a"), 0.35)
		G.tanah(c, L, 560, Color("33454e"))
		# rusun terpotong
		G.kotak(c, Rect2(30, 110, L * 0.46, 456), 6, Color("c9b79b"), Color("8d7a60"), 5)
		c.draw_rect(Rect2(22, 98, L * 0.46 + 16, 16), Color("a8523a"))


func _pos_sek() -> Vector2:
	return Vector2(L * 0.27, 104)


func _gambar(c: CanvasItem) -> void:
	if babak == 0:
		_gambar_papan(c)
	else:
		_gambar_rusun(c)


func _gambar_papan(c: CanvasItem) -> void:
	var xb := L * 0.13
	var ya := 104.0
	var yb := 452.0
	var kbl := Color("b5472f")
	var kb2 := Color("37474f")
	var xk := _xc(2)
	G.garis(c, Vector2(xb, ya), Vector2(xk, ya), kbl, 6, true)
	G.garis(c, Vector2(xb, yb), Vector2(xk, yb), kb2, 6, true)
	G.garis(c, Vector2(xb, ya), Vector2(xb, 230), kbl, 6, true)
	G.garis(c, Vector2(xb, 330), Vector2(xb, yb), kb2, 6, true)
	for i in 3:
		var x := _xc(i)
		var g := _duduk(i * 2)
		var h := _duduk(i * 2 + 1)
		G.garis(c, Vector2(x, ya), g, kbl, 6, true)
		G.garis(c, g, h, Color("8a6a4a"), 6)
		G.garis(c, h, Vector2(x, yb), kb2, 6, true)
		G.bulat(c, Vector2(x, ya), 7, kbl)
		G.bulat(c, Vector2(x, yb), 7, kb2)
		G.teks(c, Vector2(x, yb + 28), "Cabang %d" % (i + 1), 20, Color("5b4a33"), 1)
	# baterai
	G.kotak(c, Rect2(xb - 40, 222, 80, 116), 10, Color("2f7f6a"), Color("1d4f43"), 3)
	c.draw_rect(Rect2(xb - 12, 212, 24, 12), Color("8f8a80"))
	G.teks(c, Vector2(xb, 248), "+", 26, TEKS, 1)
	G.teks(c, Vector2(xb, 282), "12 V", 24, KUNYIT, 1)
	G.teks(c, Vector2(xb, 316), "−", 26, TEKS, 1)
	# sekering
	var ps := _pos_sek()
	var ptus: bool = hitung.get("sekering_putus", false) and (w > 0.8 or fase == "akibat")
	G.kotak(c, Rect2(ps - Vector2(46, 17), Vector2(92, 34)), 16, Color("e9f3f6"), Color("7d8b91"), 3)
	if ptus:
		G.garis(c, ps + Vector2(-32, 0), ps + Vector2(-9, 5), Color("4a3b33"), 3)
		G.garis(c, ps + Vector2(12, -5), ps + Vector2(32, 0), Color("4a3b33"), 3)
	else:
		G.garis(c, ps + Vector2(-32, 0), ps + Vector2(32, 0), Color("c9812e"), 3)
	G.teks(c, ps + Vector2(0, 34), "Sekering %s A" % G.angka(_nilai_sek()), 20, Color("5b4a33"), 1)
	# dudukan
	for i in 6:
		if dudukan[i] == null:
			var p := _duduk(i)
			G.kotak(c, Rect2(p - Vector2(56, 50), Vector2(112, 100)), 12, Color("f6efdd"), Color("b99b68"), 3)
			G.teks(c, p, "kosong", 20, Color("9a8562"), 1)
	# arus
	if not hitung.is_empty() and not hitung.sekering_putus:
		_arus(c, PackedVector2Array([Vector2(xb, 222), Vector2(xb, ya), Vector2(_xc(0), ya)]), hitung.i_total)
		_arus(c, PackedVector2Array([Vector2(_xc(0), yb), Vector2(xb, yb), Vector2(xb, 338)]), hitung.i_total)
		var sisa: float = hitung.i_total
		for i in 3:
			var ic: float = hitung.cabang[i].i
			if ic > 0:
				_arus(c, PackedVector2Array([Vector2(_xc(i), ya), Vector2(_xc(i), yb)]), ic)
				G.label(c, Vector2(_xc(i) + 56, 262), "%s A" % G.angka(ic, 2), 20, KUNYIT)
			sisa -= ic
			if i < 2 and sisa > 0.001:
				_arus(c, PackedVector2Array([Vector2(_xc(i), ya), Vector2(_xc(i + 1), ya)]), sisa)
				_arus(c, PackedVector2Array([Vector2(_xc(i + 1), yb), Vector2(_xc(i), yb)]), sisa)
		G.label(c, Vector2(L * 0.27, yb - 42), "Arus total %s A" % G.angka(hitung.i_total, 2), 20, KUNYIT)
	if saklar_mati >= 0:
		G.label(c, Vector2(L * 0.5, 30), "Uji saklar: satu dimatikan, yang lain harus tetap menyala", 20, KUNYIT)


func _arus(c: CanvasItem, jl: PackedVector2Array, i: float) -> void:
	var pj := 0.0
	for k in jl.size() - 1:
		pj += jl[k].distance_to(jl[k + 1])
	var n := int(pj / 26.0)
	for j in n:
		var s := fposmod(j * 26.0 + t * (18.0 + 70.0 * minf(i, 3.0)), n * 26.0)
		for k in jl.size() - 1:
			var d := jl[k].distance_to(jl[k + 1])
			if s <= d:
				G.bulat(c, jl[k].lerp(jl[k + 1], s / d), 4.5, KUNYIT)
				break
			s -= d


func _gambar_atas(c: CanvasItem) -> void:
	if babak != 0 or hitung.is_empty():
		return
	for i in 6:
		if dudukan[i] == null:
			continue
		var l = hitung.lampu[i / 2][i % 2]
		if l == null:
			continue
		var p := _duduk(i) + Vector2(0, -18)
		var r: float = l.rasio
		if r > 1.5 and (w > 0.5 or fase == "akibat"):
			G.garis(c, p + Vector2(-13, -13), p + Vector2(13, 13), BATA, 5, true)
			G.garis(c, p + Vector2(13, -13), p + Vector2(-13, 13), BATA, 5, true)
		elif r > 0.01:
			for k in 5:
				G.bulat(c, p, (16 + k * 13) * (0.55 + 0.45 * minf(r, 1.4)), Color(1, 0.87, 0.35, 0.2 * minf(sqrt(r), 1.2)))
			G.bulat(c, p, 13, Color(1, 0.97, 0.78, clampf(r, 0.15, 1.0)))


func _ikon(c: CanvasItem, r: Rect2, b: Dictionary) -> void:
	var m := r.get_center()
	match str(b.t):
		"lampu":
			G.bulat(c, m + Vector2(0, -3), 18, Color("fff3c4"))
			G.cincin(c, m + Vector2(0, -3), 18, Color("b99b68"), 2)
			G.jalur(c, PackedVector2Array([m + Vector2(-6, 8), m + Vector2(-6, -4), m + Vector2(-2, 1), m + Vector2(2, -4), m + Vector2(6, 1), m + Vector2(6, 8)]), Color("a8671f"), 2)
			G.kotak(c, Rect2(m + Vector2(-8, 14), Vector2(16, 11)), 3, Color("7d8b91"))
		"kabel":
			G.jalur(c, G.kurva(m + Vector2(-34, 8), m + Vector2(0, -26), m + Vector2(34, 8)), Color("b5472f"), 7)
			for k in [-34, 34]:
				G.bulat(c, m + Vector2(k, 8), 6, Color("c9a26b"))
		"saklar":
			G.bulat(c, m + Vector2(-24, 8), 6, Color("37474f"))
			G.bulat(c, m + Vector2(24, 8), 6, Color("37474f"))
			G.garis(c, m + Vector2(-24, 8), m + (Vector2(24, 6) if b.nyala else Vector2(16, -18)), DAUN if b.nyala else BATA, 7, true)
	if b.t == "saklar" and fase == "jalan":
		c.queue_redraw()


func _gambar_rusun(c: CanvasItem) -> void:
	var lb := L * 0.46
	var jam := fposmod(hari * 24.0, 24.0)
	for i in 3:
		var y := 118.0 + i * 149.0
		var r := Rect2(38, y, lb - 16, 140)
		G.kotak(c, r, 4, Color("efe3cb") if fase != "jalan" else Color("efe3cb").darkened(0.12))
		var on: bool = fase == "jalan" and fposmod(jam + i * 5.0, 24.0) < g_jam[i].nilai
		if fase != "jalan":
			on = g_jam[i].nilai > 0
		match i:
			0:
				for k in 5:
					c.draw_rect(Rect2(r.position + Vector2(40 + k * 42, 120 - k * 18), Vector2(42, 20 + k * 18)), Color("b9a585"))
				for k in 2:
					var q := r.position + Vector2(70 + k * 190, 22)
					G.garis(c, q + Vector2(0, -22), q, Color("37474f"), 3)
					if on:
						for z in 3:
							G.bulat(c, q + Vector2(0, 8), 14 + z * 14, Color(1, 0.86, 0.4, 0.2))
					G.bulat(c, q + Vector2(0, 8), 10, Color("fff0a8") if on else Color("8f8a80"))
			1:
				G.kotak(c, Rect2(r.position + Vector2(40, 14), Vector2(110, 84)), 12, Color("4f8fc0"))
				var naik := 60.0 * (0.5 + 0.5 * sin(t * 0.8)) if on else 24.0
				c.draw_rect(Rect2(r.position + Vector2(48, 90 - naik), Vector2(94, naik)), Color("9fd6f0"))
				G.garis(c, r.position + Vector2(150, 80), r.position + Vector2(230, 80), Color("7d8b91"), 8)
				G.garis(c, r.position + Vector2(230, 80), r.position + Vector2(230, 116), Color("7d8b91"), 8)
				var gt := Vector2(sin(t * 40) * 1.5, 0) if on and fase == "jalan" else Vector2.ZERO
				G.kotak(c, Rect2(r.position + Vector2(200, 100) + gt, Vector2(74, 34)), 8, BATA)
			2:
				var q := r.position + Vector2(r.size.x * 0.5, 40)
				G.garis(c, q + Vector2(0, -40), q, Color("37474f"), 5)
				var a := t * (12.0 if on else 0.0)
				for k in 4:
					var u := Vector2(cos(a + k * PI / 2) * 72, sin(a + k * PI / 2) * 13)
					G.garis(c, q, q + u, Color("8a623c"), 10, true)
				G.bulat(c, q, 9, Color("5b4128"))
				for k in 3:
					G.orang(c, r.position + Vector2(70 + k * 100, 138), 0.55, {"baju": ["3f8f86", "b8593f", "5a78b0"][k]}, t + k, {"angkat": k == 1})
		G.label(c, Vector2(r.position.x + 8, r.end.y - 17), "%s %s W" % [alat[i].nama, G.angka(_watt(i))], 20, TEKS, Color(LATAR, 0.85), 0)
	# grafik batang
	var gr := Rect2(L * 0.51, 60, L * 0.47, 500)
	G.kotak(c, gr, 16, Color(LATAR, 0.94), TEPI, 2)
	G.teks(c, gr.position + Vector2(20, 30), "Pemakaian %d hari" % HARI, 22, KUNYIT)
	var f := hari / HARI if fase in ["jalan", "akibat"] else 1.0
	var maks := 1.0
	var tot := 0.0
	for i in 3:
		maks = maxf(maks, H.kwh(_watt(i), g_jam[i].nilai, HARI))
	for i in 3:
		var e := H.kwh(_watt(i), g_jam[i].nilai, HARI) * f
		tot += e
		var x := gr.position.x + gr.size.x * (0.2 + i * 0.3)
		var h := 210.0 * e / maks
		G.kotak(c, Rect2(x - 34, 372 - h, 68, h + 2), 6, [KUNYIT, LANGIT, DAUN][i])
		G.teks(c, Vector2(x, 372 - h - 16), G.angka(e, 1), 20, TEKS, 1)
		G.teks(c, Vector2(x, 392), ["Lampu", "Pompa", "Kipas"][i], 20, REDUP, 1)
	G.teks(c, Vector2(gr.end.x - 20, 90), "kWh", 20, REDUP, 2)
	c.draw_line(Vector2(gr.position.x + 16, 374), Vector2(gr.end.x - 16, 374), TEPI, 2)
	var biaya := int(tot * TARIF)
	G.teks(c, Vector2(gr.position.x + 20, 432), "Hari %d" % int(hari) if fase == "jalan" else "Perkiraan", 20, REDUP)
	G.teks(c, Vector2(gr.end.x - 20, 432), "%s kWh" % G.angka(tot, 1), 22, TEKS, 2)
	G.teks(c, Vector2(gr.position.x + 20, 466), "Biaya", 20, REDUP)
	G.teks(c, Vector2(gr.end.x - 20, 466), G.rupiah(biaya), 26, BATA.lightened(0.25) if biaya > anggaran else DAUN.lightened(0.25), 2)
	G.kotak(c, Rect2(gr.position.x + 20, 494, gr.size.x - 40, 16), 8, TEPI)
	G.kotak(c, Rect2(gr.position.x + 20, 494, (gr.size.x - 40) * clampf(float(biaya) / anggaran * 0.6, 0.04, 1), 16), 8, BATA if biaya > anggaran else DAUN)
	var xa := gr.position.x + 20 + (gr.size.x - 40) * 0.6
	G.garis(c, Vector2(xa, 488), Vector2(xa, 516), TEKS, 3)
	G.teks(c, Vector2(xa, 534), "batas " + G.rupiah(anggaran), 20, TEKS, 1)


func _konsep() -> String:
	var i1: float = hitung.get("i_total", 0.0)
	var l0: Dictionary = {}
	for b in bagian:
		if b.t == "lampu" and b.v > 6.0:
			l0 = b
	var i0: float = l0.w / l0.v
	return "Pada rangkaian [b]paralel[/b], setiap cabang mendapat tegangan penuh, dan satu cabang bisa dimatikan tanpa memadamkan yang lain. Karena itu instalasi rumah memakai paralel. Pada rangkaian [b]seri[/b], tegangan terbagi.\n[color=#f2b33d]I = P : V = %s : 12 = %s A,   R = V : I = %s Ω[/color]\nArus semua cabang dijumlahkan. Sekering dipilih sedikit di atas arus normal dan di bawah batas kabel.\n[color=#f2b33d]Energi = daya × waktu. Lampu tangga: %s W × %s jam × 30 : 1.000 = %s kWh[/color]\n[color=#e0694a]Ingat: jangan membongkar stopkontak atau kabel rumah. Itu tugas teknisi berizin.[/color]\n[color=#a9c0c6]Penyederhanaan: hambatan lampu dianggap tetap dan kabel tanpa hambatan. Tarif %s per kWh hanya contoh. Titik kuning menunjukkan arah arus dari + ke −; elektron bergerak sebaliknya.[/color]" % [G.angka(l0.w), G.angka(i0, 2), G.angka(12.0 / i0, 1), G.angka(_watt(0)), G.angka(g_jam[0].nilai), G.angka(H.kwh(_watt(0), g_jam[0].nilai, HARI), 1), G.rupiah(TARIF)]


func _cek() -> Array:
	var p: int = [40, 50, 100, 200][rng.randi_range(0, 3)]
	var j := rng.randi_range(4, 10)
	var e := p * j * 30 / 1000.0
	return [
		{"q": "Kipas %d watt menyala %d jam setiap hari. Berapa energi yang dipakai selama 30 hari?" % [p, j], "pilihan": [G.angka(e, 1) + " kWh", G.angka(e * 1000) + " kWh", G.angka(p * j / 1000.0, 2) + " kWh"], "benar": 0, "jelas": "%d × %d × 30 = %s watt-jam, dibagi 1.000 menjadi %s kWh." % [p, j, G.angka(e * 1000), G.angka(e, 1)]},
		{"q": "Dua lampu 12 V yang sama dipasang seri pada baterai 12 V. Bagaimana nyalanya?", "pilihan": ["Redup, karena masing-masing hanya mendapat 6 V", "Terang penuh, karena baterainya 12 V", "Lebih terang, karena lampunya dua"], "benar": 0, "jelas": "Tegangan 12 V terbagi rata, masing-masing 6 V. Arusnya juga menjadi setengah."}]


func _isi_benar() -> void:
	if babak == 0:
		_pasang(kunci)
		if p_sek != null:
			p_sek.isi(kunci_sek)
	else:
		p_lampu.isi(1)
		for i in 3:
			g_jam[i].isi(alat[i].perlu)


func _pasang(isi: Array) -> void:
	_kosongkan()
	for i in 6:
		if isi[i] != null:
			jatuhkan(kartu2[isi[i]], _duduk(i))


func _isi_salah() -> void:
	if babak == 0:
		_kosongkan()
		var n := 0
		for i in bagian.size():
			if bagian[i].t == "lampu" and n < 2:
				jatuhkan(kartu2[i], _duduk(n if tingkat < 3 else n * 2))
				n += 1
	else:
		p_lampu.isi(0)
