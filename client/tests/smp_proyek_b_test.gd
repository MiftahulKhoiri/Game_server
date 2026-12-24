extends SceneTree
## Uji 9 proyek PROYEK-B: tiap proyek x tingkat x 20 benih, salah -> ulang -> benar, sinyal tepat sekali, rumus.
const DIR := "res://games/education_smp/scripts/proyek/"
const H := preload("res://games/education_smp/scripts/proyek/b_hitung.gd")
const ID := ["pasar", "campuran", "pemandu", "robot", "listrik", "tekanan", "peluang", "genetika", "hoaks"]
const BENIH := 20
var gagal_n := 0
var cek_n := 0


func cek(ok: bool, nama: String, senyap := false) -> void:
	cek_n += 1
	if not ok:
		gagal_n += 1
		print("GAGAL ", nama)
	elif not senyap:
		print("ok ", nama)


func dekat(a: float, b: float, tol := 0.001) -> bool:
	return absf(a - b) <= tol


func _initialize() -> void:
	await process_frame
	root.size = Vector2i(1280, 720)
	rumus()
	for id in ID:
		var skrip = load(DIR + id + ".gd")
		if skrip == null or not skrip.can_instantiate():
			cek(false, id + " bisa dimuat")
			continue
		var inf: Dictionary = skrip.info()
		cek(inf.id == id and (inf.cara as Array).size() == 3 and inf.has_all(["judul", "mapel", "topik", "kelas", "tujuan", "konsep"]), id + " info lengkap")
		for tk in [1, 2, 3]:
			var lolos := 0
			var beda := {}
			for sd in range(1, BENIH + 1):
				if await satu(skrip, id, tk, sd, beda):
					lolos += 1
			cek(lolos == BENIH, "%s tingkat %d: %d/%d benih selesai, %d variasi soal" % [id, tk, lolos, BENIH, beda.size()])
	await batal_uji()
	print("HASIL: %s (%d pemeriksaan, %d gagal)" % ["LULUS" if gagal_n == 0 else "GAGAL", cek_n, gagal_n])
	quit(0 if gagal_n == 0 else 1)


func satu(skrip, id: String, tk: int, sd: int, beda: Dictionary) -> bool:
	var sebelum := gagal_n
	var nm := "%s t%d b%d" % [id, tk, sd]
	var p = skrip.new()
	root.add_child(p)
	var dapat: Array = []
	var bt: Array = []
	p.selesai.connect(func(h): dapat.append(h))
	p.batal.connect(func(): bt.append(1))
	p.mulai(tk, {"nama": "Uji", "seed": sd, "sfx": func(_n): pass})
	beda[sidik(p, id)] = true
	cek((p.petunjuk as Array).size() == 3 and p.tugas != "" and p.masalah != "", nm + " teks soal", true)
	# hanya beberapa benih menjalani jalur salah lebih dulu
	var salah := 0
	if sd % 4 == 1:
		for i in 2:
			p.uji_salah()
			salah += 1
			cek(p.fase == "akibat" and not p.lulus and dapat.is_empty(), nm + " salah tidak lulus", true)
			p.tekan_lanjut()
			cek(p.fase == "akibat", nm + " tidak bisa lanjut setelah salah", true)
	p.uji_selesaikan()
	p.tekan_selesai()
	p.uji_selesaikan()
	cek(dapat.size() == 1, nm + " sinyal tepat sekali (%d) fase %s %s" % [dapat.size(), p.fase, p._pesan_akhir], true)
	cek(bt.is_empty(), nm + " tidak batal", true)
	if dapat.size() == 1:
		var h: Dictionary = dapat[0]
		cek(h.id == id and h.lulus == true and h.bintang >= 1 and h.bintang <= 3 and h.coba > salah, nm + " isi hasil %s" % str(h), true)
		cek(h.bintang == 3 if salah == 0 else h.bintang >= 2, nm + " bintang %d" % h.bintang, true)
	cek((p._cek() as Array).size() == 2, nm + " dua soal cek", true)
	for s in p._cek():
		var u := {}
		for o in s.pilihan:
			u[str(o)] = true
		cek(u.size() == (s.pilihan as Array).size(), nm + " pilihan cek kembar: " + str(s.pilihan), true)
	p.queue_free()
	await process_frame
	return gagal_n == sebelum


func sidik(p, id: String) -> String:
	match id:
		"pasar": return str(p.hari, p.kas_awal, p.barang)
		"campuran": return str(p.awal, p.target, p.gram)
		"pemandu": return str(p.kunci_arah, p.tujuan, p.jadwal, p.soal.q)
		"robot": return str(p.teka)
		"listrik": return str(p.bagian, p.alat)
		"tekanan": return str(p.massa, p.kunci_a, p.panjang, p.garis_maks, p.lebar_opsi)
		"peluang": return str(p.mesin[0].p, p.produk, p.pesanan)
		"genetika": return str(p.pot, p.sifat.h, p.target)
	return str(p.kasus.map(func(k): return k.j))


func batal_uji() -> void:
	for id in ID:
		var p = load(DIR + id + ".gd").new()
		root.add_child(p)
		var n: Array = []
		p.batal.connect(func(): n.append(1))
		p.mulai(1, {"seed": 3})
		p.kembali()
		p.kembali()
		p.queue_free()
		await process_frame
		cek(n.size() == 1, id + " batal tepat sekali dari layar buka")


func rumus() -> void:
	# pasar: 9 pembeli rela 5000, 4500, ..., 1000. Harga 3000 -> 5 pembeli.
	var h := {"maks": 5000, "turun": 500, "banyak": 10, "modal": 1000, "sewa": 2000, "langkah": 500, "stok_maks": 30}
	var r := H.pasar_hari(3000, 4, h)
	cek(r.minta == 5 and r.terjual == 4 and r.modal == 6000 and r.pendapatan == 12000 and r.laba == 6000 and dekat(r.persen, 100.0), "pasar: 4 x 3.000 - (4 x 1.000 + 2.000) = 6.000, untung 100%")
	r = H.pasar_hari(3000, 8, h)
	cek(r.terjual == 5 and r.sisa == 3 and r.laba == 5000, "pasar: sisa stok tetap memakan modal")
	var kasar := -999999
	for q in range(0, 31):
		for pr in range(500, 5001, 500):
			var minta := 0
			for k in 10:
				if 5000 - k * 500 >= pr:
					minta += 1
			kasar = maxi(kasar, mini(minta, q) * pr - q * 1000 - 2000)
	cek(H.pasar_terbaik(h).laba == kasar, "pasar: laba terbaik = pencarian menyeluruh (%d)" % kasar)
	# campuran
	var c := H.campuran_jalankan(["pasir", "garam"], ["air", "saring", "uapkan"])
	cek(c.wadah == [["pasir"], ["garam"]], "campuran: air, saring, uapkan memisahkan pasir dan garam")
	cek(not H.campuran_lulus(H.campuran_jalankan(["pasir", "garam", "air"], ["uapkan"]).wadah, ["garam"]), "campuran: menguapkan tanpa menyaring tetap tercampur")
	cek(not H.campuran_alat(["air", "garam"], "saring").ok, "campuran: zat terlarut tidak tersaring")
	# pemandu
	cek(H.pemandu_sisi(Vector2i(2, 2), 0, Vector2i(2, 1)) == "sisi_kanan" and H.pemandu_sisi(Vector2i(2, 2), 2, Vector2i(2, 1)) == "sisi_kiri", "pemandu: kiri/kanan terbalik saat menghadap selatan")
	var g := H.pemandu_jalan(Vector2i(0, 4), 0, ["lurus2", "kanan", "lurus1"], Vector2i(6, 5))
	cek(g.pos == Vector2i(1, 2) and g.arah == 1 and not g.tabrak, "pemandu: jalan 2 blok, belok kanan, 1 blok")
	# robot: semua teka-teki asli dan cerminnya
	var R = load(DIR + "robot.gd")
	var n := 0
	var ok := true
	for tk in [1, 2, 3]:
		for q in R.daftar(tk):
			n += 1
			for pt in q.peta:
				ok = ok and H.robot_jalankan(q.kunci, pt).lulus and H.robot_jalankan(H.robot_cermin_program(q.kunci), H.robot_cermin(pt)).lulus
	cek(ok and n >= 8, "robot: %d teka-teki (dan cerminnya) punya jawaban" % n)
	cek("tanpa henti" in H.robot_jalankan([{"b": "sampai", "isi": [{"b": "kiri"}]}], R.daftar(1)[0].peta[0]).salah, "robot: program tanpa henti dihentikan")
	# listrik
	var l := {"t": "lampu", "v": 12.0, "w": 6.0}
	var kb := {"t": "kabel"}
	var e := H.listrik_hitung(12.0, [[l, kb], [l, kb], [null, null]], 3.0)
	cek(dekat(e.i_total, 1.0) and dekat(e.lampu[0][0].p, 6.0), "listrik: dua lampu 12 V 6 W paralel = 1 A, masing-masing 6 W")
	e = H.listrik_hitung(12.0, [[l, l], [null, null], [null, null]], 3.0)
	cek(dekat(e.i_total, 0.25) and dekat(e.lampu[0][0].p, 1.5) and dekat(e.lampu[0][0].v, 6.0), "listrik: seri = 0,25 A, 6 V, 1,5 W tiap lampu")
	cek(H.listrik_hitung(12.0, [[kb, kb]], 10.0).korslet and H.listrik_hitung(12.0, [[l, kb], [l, kb]], 0.9).sekering_putus, "listrik: hubungan singkat dan kelebihan arus memutus sekering")
	cek(dekat(H.kwh(60, 10, 30), 18.0), "listrik: 60 W x 10 jam x 30 hari = 18 kWh")
	# tekanan
	var d := H.dongkrak(150.0, 5.0, 400.0, 1200.0, 25.0, 10.0)
	cek(dekat(d.tekanan, 30.0) and dekat(d.f2, 12000.0) and d.angkat and d.pompa == 32, "tekanan: 150 N x 400/5 = 12.000 N, 32 pompaan")
	cek(dekat(150.0 * 25.0, d.f2 * d.naik_per), "tekanan: usaha masuk = usaha keluar")
	cek(dekat(H.sarat(205000, 20, 5, 1025), 2.0) and H.sarat(205000, 20, 5, 1000) > 2.0, "tekanan: 205 ton pada 20 x 5 m = 2 m di laut, lebih dalam di sungai")
	# peluang
	var rn := RandomNumberGenerator.new()
	rn.seed = 7
	var f1 := H.jumlah(H.peluang_deret(rn, 0.2, 40000)) / 40000.0
	cek(dekat(f1, 0.2, 0.01), "peluang: frekuensi relatif 40.000 percobaan = %.3f (peluang 0,2)" % f1)
	# genetika
	cek(H.punnett("Bb", "Bb") == ["BB", "Bb", "Bb", "bb"] and dekat(H.peluang_dominan("Bb", "Bb"), 0.75) and dekat(H.peluang_dominan("Bb", "bb"), 0.5) and dekat(H.peluang_dominan("BB", "bb"), 1.0), "genetika: Punnett 3:1, 1:1, semua dominan")
	var a := H.tanam(rn, "Bb", "Bb", 40000)
	cek(dekat(a.count("bb") / 40000.0, 0.25, 0.01) and dekat(a.count("Bb") / 40000.0, 0.5, 0.012), "genetika: hasil acak mendekati 1:2:1")
