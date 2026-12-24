extends SceneTree
## Uji proyek SMP milik PROYEK-A (headless):
##   godot --headless --path client -s res://tests/smp_proyek_a_test.gd
## Tiap proyek x 3 tingkat x 20 benih: salah -> tidak lulus -> diulang benar -> lulus -> `selesai` tepat sekali; rumus dihitung mandiri.

const DIR := "res://games/education_smp/scripts/proyek/"
const IDS := ["ekosistem", "suhu", "gaya", "rasio", "klasifikasi", "pythagoras", "garis", "tuas", "gelombang", "mural", "kemasan"]
const BENIH := 20

var gagal_n := 0
var ok_n := 0


func cek(syarat: bool, nama: String) -> void:
	if syarat:
		ok_n += 1
	else:
		gagal_n += 1
		if gagal_n < 60:
			print("GAGAL ", nama)


func dekat(a: float, b: float, tol: float, nama: String) -> void:
	cek(absf(a - b) <= tol, "%s: %f vs %f" % [nama, a, b])


func _initialize() -> void:
	await process_frame
	for id in IDS:
		var sk = load(DIR + id + ".gd")
		cek(sk != null and sk.can_instantiate(), id + " bisa dimuat")
		if sk == null or not sk.can_instantiate():
			continue
		_info(id, sk.info())
		var g0 := gagal_n
		var bt := {1: 0, 2: 0, 3: 0}
		var variasi := {}
		for tk in [1, 2, 3]:
			for b in BENIH:
				var o = _main(id, sk, tk, b * 37 + 5, bt)
				variasi[str(tk) + o] = true
		cek(variasi.size() >= 45, "%s: variasi soal %d dari 60" % [id, variasi.size()])
		print("%s %s: 60 permainan, %d soal berbeda, bintang 3/2/1 = %d/%d/%d" % ["ok" if gagal_n == g0 else "GAGAL", id, variasi.size(), bt[3], bt[2], bt[1]])
		await process_frame
	await _tata()
	_alur()
	_rumus_umum()
	await process_frame
	print("ok %d pemeriksaan, gagal %d" % [ok_n, gagal_n])
	print("HASIL: LULUS" if gagal_n == 0 else "HASIL: GAGAL")
	quit(0 if gagal_n == 0 else 1)


func _info(id: String, i: Dictionary) -> void:
	for k in ["id", "judul", "mapel", "topik", "kelas", "tujuan", "cara", "konsep"]:
		cek(i.has(k), "%s info.%s" % [id, k])
	cek(i.id == id and i.kelas in [7, 8, 9] and i.cara.size() == 3, id + " info benar")


func _baru(sk, tk: int, seed_n: int) -> Array:
	var o = sk.new()
	o.size = Vector2(1280, 720)
	root.add_child(o)
	var hasil := []
	var batal := []
	o.selesai.connect(func(h): hasil.append(h))
	o.batal.connect(func(): batal.append(1))
	o.mulai(tk, {"nama": "Uji", "seed": seed_n, "sfx": func(_n): pass})
	return [o, hasil, batal]


func _main(id: String, sk, tk: int, seed_n: int, bt: Dictionary) -> String:
	var nm := "%s t%d b%d" % [id, tk, seed_n]
	var r := _baru(sk, tk, seed_n)
	var o = r[0]
	var tugas: String = o.tugas + o.masalah
	cek(o.fase == "buka" and o.petunjuk.size() == 3 and o.tugas != "" and o.masalah != "", nm + " pembuka lengkap")
	o.uji_salah()
	cek(o.fase == "akibat" and not o.lulus and r[1].is_empty(), nm + " salah harus gagal: " + o._pesan_akhir)
	cek(o._pesan_akhir != "", nm + " ada umpan balik")
	var c0: int = o.coba
	o.uji_selesaikan()
	cek(r[1].size() == 1, "%s selesai %dx (fase %s: %s)" % [nm, r[1].size(), o.fase, o._pesan_akhir])
	if r[1].size() == 1:
		var h: Dictionary = r[1][0]
		cek(h.id == id and h.lulus and h.bintang in [1, 2, 3] and h.coba == c0 + 1 and c0 == 1, nm + " isi hasil " + str(h))
		bt[h.bintang] += 1
	var sidik := tugas
	for k in ["kunci", "awal", "satwa", "dalam", "karang", "rute", "sasaran", "p0", "per"]:
		sidik += str(o.get(k))
	_rumus(id, o, tk, nm)
	o.tekan_selesai()
	o.kembali()
	cek(r[1].size() <= 1 and r[2].is_empty(), nm + " sinyal tidak ganda")
	# benih sama = soal sama
	var r2 := _baru(sk, tk, seed_n)
	cek(r2[0].tugas + r2[0].masalah == tugas, nm + " benih tetap")
	r2[0].kembali()
	cek(r2[2].size() == 1 and r2[1].is_empty(), nm + " batal tepat sekali")
	for x in [o, r2[0]]:
		root.remove_child(x)
		x.free()
	return sidik


## Hitungan mandiri dari pengaturan akhir pemain, dibandingkan dengan keadaan simulasi.
func _rumus(id: String, o, tk: int, nm: String) -> void:
	match id:
		"gaya":
			var a: float = o.g_f.nilai / o.massa - o.mu * 9.8
			var td: float = o._td()
			var v := a * td
			var s := v * td / 2.0
			var s2: float = v * v / (2 * 9.8 * o.mu)
			var total: float = s + s2
			if total > o.batas:
				var ek: float = v * v / 2.0 - o.mu * 9.8 * (o.batas - s)   # energi per kg tersisa di batas
				total = o.batas + ek / (o.mu2 * 9.8)
			dekat(o.x, total, 0.06, nm + " jarak henti")
			cek(absf(o.x - o.target) <= 0.5, nm + " dekat garis")
			if tk == 3:
				cek(a <= o.a_maks + 0.005, nm + " percepatan aman")
		"suhu":
			var mp: float = o.g_p.nilai
			var md: float = o.g_d.nilai
			var tc: float = (mp * o.tp + md * o.td) / (mp + md)
			# asas Black: kalor lepas = kalor terima
			dekat(mp * 4200 * (o.tp - tc), md * 4200 * (tc - o.td), 1.0, nm + " asas Black")
			dekat(o.suhu_awal, tc, 0.001, nm + " suhu campuran")
			if tk > 1:
				# integrasi numerik dQ = U A (T-Tu) dt
				var u := 0.0
				if tk == 2:
					u = 1.0 / (0.1 + [0.002 / 205.0, 0.01 / 0.9, 0.02 / 0.15, 0.002 / 0.0011][o.g_w.idx])
				else:
					u = 1.0 / (0.1 + 0.002 / 205.0 + o.g_t.nilai * 0.01 / [0.05, 0.045, 0.035][o.g_w.idx])
				var suhu := tc
				for i in int(o.menit * 60):
					suhu -= u * 0.09 * (suhu - o.tu) / ((mp + md) * 4200.0)
				dekat(o.suhu, suhu, 0.05, nm + " suhu tiba")
		"ekosistem":
			# Euler langkah kecil sebagai pembanding RK4
			var y: Array = o._mulai_y()
			var h := 0.0005
			var rendah := y.duplicate()
			for i in 16000:
				var p: float = y[0]
				var k: float = y[1]
				var u: float = y[2]
				var e: float = y[3]
				y = [p + h * (2.4 * p * (1 - p / 100) - 0.03 * p * k), k + h * k * (0.024 * p - 0.4 - 0.12 * u - 0.13 * e), u + h * u * (0.032 * k - 0.62 - 0.05 * e), e + h * e * (0.008 * k + 0.03 * u - 0.38 - 0.03 * e)]
				for j in 4:
					rendah[j] = minf(rendah[j], y[j])
			for j in 4:
				dekat(o.kini[j], y[j], 0.15, nm + " populasi akhir %d" % j)
				dekat(o._rendah[j], rendah[j], 0.15, nm + " populasi terendah %d" % j)
			cek(o.kunci.u > 0, nm + " perlu melepas ular")
		"rasio":
			if tk < 3:
				var kali: float = float(o.n) / o.p0
				var gula: float = o.g_g.nilai * (1000.0 if tk == 2 else 1.0)
				var air: float = o.g_a.nilai * (1000.0 if tk == 2 else 1.0)
				dekat(gula, o.per.gula * o.p0 * kali, 0.6, nm + " gula sebanding")
				dekat(air, o.per.air * o.p0 * kali, 1.0, nm + " air sebanding")
				if tk == 2:
					dekat(o.stok / o.g_n.nilai, o.per.kunyit, 0.001, nm + " kunyit per porsi")
			else:
				var cm := 0.0
				for i in 4:
					cm += o._ke_px(o.rute[i]).distance_to(o._ke_px(o.rute[i + 1])) / 46.0
				dekat(o._km(), cm * o.skala / 100.0 / 1000.0, 0.001, nm + " skala peta")
				dekat(o._menit(), o._km() / o.kecepatan * 60.0, 0.001, nm + " waktu tempuh")
				cek(o.catat.size() == 4, nm + " empat ruas terukur")
				for q in o.rute:
					cek(q.x > 0.5 and q.x < 17.3 and q.y > 0.5 and q.y < 10.8, nm + " rute di dalam peta")
		"klasifikasi":
			# telusuri kunci secara mandiri: tiap makhluk berakhir di kotak berbeda
			var kotak := {}
			for s in o.satwa:
				var i := 0
				while o.pasang.has(i):
					i = i * 2 + (1 if s in o.CIRI.get(o.pasang[i].data, []) else 2)
				kotak[i] = kotak.get(i, 0) + 1
			cek(kotak.size() == o.satwa.size(), nm + " semua terpisah")
			cek(o.pasang.size() == o.satwa.size() - 1, nm + " ciri paling hemat")
		"pythagoras":
			if tk == 2:
				dekat(o.g_d.nilai * o.g_d.nilai + o.h * o.h, o.sisi * o.sisi, 1.2, nm + " a2+b2=c2")
			else:
				var hor: float = o.d if tk == 1 else sqrt(o.px * o.px + o.py * o.py)
				var c: float = o.g_c.nilai
				cek(c * c >= hor * hor + o.h * o.h - 1e-3 and (c - 0.4) * (c - 0.4) < hor * hor + o.h * o.h, nm + " panjang kabel")
		"garis":
			var a: Vector2 = o.ruas[0].a
			for i in o.ruas.size():
				var m: float = o.g_m[i].nilai
				var c: float = o.g_c[i].nilai
				var b: Vector2 = o.ruas[i].b
				dekat(m, (b.y - a.y) / (b.x - a.x), 1e-4, nm + " gradien")
				dekat(m * a.x + c, a.y, 1e-4, nm + " konstanta")
				for q in o.karang:
					var dl := absf(m * q.p.x - q.p.y + c) / sqrt(m * m + 1)
					var dekat_ruas: bool = q.p.x > a.x and q.p.x < b.x
					cek(not dekat_ruas or dl > q.r + 0.28 or Geometry2D.get_closest_point_to_segment(q.p, a, b).distance_to(q.p) > q.r + 0.28, nm + " bebas karang")
				a = b
			cek(o.karang.size() >= 2, nm + " ada karang")
		"tuas":
			if tk == 1:
				var lb: float = o.g_x.nilai
				var lk: float = o.batang - lb
				cek(o.g_f.nilai * lk >= o.berat * lb - 0.5, nm + " momen cukup")
				var naik: float = 0.5 * o.batang / lk
				cek(naik >= o.tinggi - 0.005, nm + " tinggi tercapai")
				# usaha kuasa minimum = usaha beban
				dekat(o._perlu() * 0.5 * o.batang / lb, o.berat * naik, 0.5, nm + " usaha tuas")
			elif tk == 2:
				var n: int = o.g_n.idx + 1
				cek(o.g_f.nilai * n >= o.berat + (o.b_katrol if n > 1 else 0.0) - 0.5, nm + " gaya katrol")
				cek(n * o.tinggi <= o.tali, nm + " tali cukup")
				cek((o.berat + o.b_katrol) / (n - 1) > o.f_maks if n > 1 else true, nm + " ruas lebih sedikit tidak kuat")
			else:
				var s: float = o.g_x.nilai
				var sd := asin(o.tinggi / s)
				dekat(o._perlu(), o.berat * sin(sd) + 0.12 * o.berat * cos(sd), 0.05, nm + " gaya bidang miring")
				cek(s * cos(sd) <= o.ruang + 0.001, nm + " papan muat")
		"gelombang":
			for i in o.n:
				dekat(o.v * o.waktu_gema(o.dalam[i], o.v) / 2.0, o.dalam[i], 0.001, nm + " s = vt/2")
				# dari angka yang tampil (4 desimal) pemain tetap bisa sampai ke jawaban
				var tampil := snappedf(o.waktu_gema(o.dalam[i], o.v), 0.0001)
				var vt: float = 1500.0 if tk < 3 else 2 * o.acuan / snappedf(o.waktu_gema(o.acuan, o.v), 0.0001)
				dekat(vt * tampil / 2.0, o.dalam[i], 1.0, nm + " cukup teliti dari layar")
				cek(o.dalam[i] >= 10 and o.dalam[i] <= 150, nm + " kedalaman wajar %s" % o.dalam[i])
			if tk > 1:
				var f: float = [5e3, 15e3, 50e3, 200e3][o.p_f.idx]
				cek(o.v / f <= o.benda, nm + " panjang gelombang cukup kecil")
		"mural":
			# terapkan aturan koordinat secara mandiri
			for tt in [Vector2(-1.5, -0.5), Vector2(1, 0)]:
				var p: Vector2 = o.awal * tt
				for l in o.langkah2:
					match int(l.j):
						0: p = Vector2(p.x + l.a, p.y + l.b)
						1: p = [Vector2(p.x, -p.y), Vector2(-p.x, p.y), Vector2(p.y, p.x)][l.a]
						2: p = [Vector2(-p.y, p.x), Vector2(-p.x, -p.y), Vector2(p.y, -p.x)][l.a]
						3: p = p * [0.5, 2.0][l.a]
				cek(p.distance_to(o.kini * tt) < 0.01 and p.distance_to(o.sasaran * tt) < 0.01, nm + " aturan transformasi")
		"kemasan":
			var r: float = o.g_r.nilai
			var h: float = o.g_t.nilai
			# volume lewat irisan tipis
			var vol := 0.0
			var N := 4000
			if tk == 2:
				for i in N:
					vol += PI * pow(r * (i + 0.5) / N, 2) * h / N
			else:
				vol = PI * r * r * h
				if tk == 3:
					for i in N:
						vol += PI * (r * r - pow(r * (i + 0.5) / N, 2)) * r / N
			dekat(o.volume(tk, r, h), vol, 0.1, nm + " volume")
			cek(absf(vol / o.target - 1) <= 0.03, nm + " volume sesuai pesanan")
			var l: float = [2 * PI * r * r + TAU * r * h, PI * r * Vector2(r, h).length(), PI * r * r + TAU * r * h + TAU * r * r][tk - 1]
			dekat(o.luas(tk, r, h), l, 0.01, nm + " luas")
			cek(l <= o.batas, nm + " bahan di bawah batas")
			var salah_l: float = o._luas_lama()
			cek(salah_l > o.batas, nm + " desain lama memang boros")


## Tata letak: kartu muat di layar 720, panel tidak melebar atau perlu digulir.
func _tata() -> void:
	for id in IDS:
		var sk = load(DIR + id + ".gd")
		for tk in [1, 2, 3]:
			for b in [5, 42, 79]:
				var o = _baru(sk, tk, b)[0]
				var nm := "%s t%d b%d" % [id, tk, b]
				for i in 3:
					await process_frame
				_kartu_muat(o, nm + " pembuka")
				var pl: float = o.panel.get_combined_minimum_size().x
				cek(pl <= o._gulung.size.x + 0.5, "%s panel melebar %d > %d" % [nm, pl, o._gulung.size.x])
				var pt: float = o.panel.get_combined_minimum_size().y
				cek(pt <= o._gulung.size.y + 0.5, "%s panel perlu digulir %d > %d" % [nm, pt, o._gulung.size.y])
				o.uji_sampai_akibat(true)
				o.tekan_lanjut()
				for i in 3:
					await process_frame
				_kartu_muat(o, nm + " konsep")
				o.tekan_cek()
				for i in 2:
					o.jawab_cek(o._soal[i].benar)
					for k in 3:
						await process_frame
					_kartu_muat(o, nm + " cek %d" % i)
					o.tekan_terus()
				o.free()
	print("ok tata letak diperiksa")


func _kartu_muat(o, nm: String) -> void:
	for p in o._lapis.find_children("*", "PanelContainer", true, false):
		cek(p.size.y <= 716 and p.size.x <= 1260, "%s kartu %s" % [nm, p.size])


## Alur umum kerangka: petunjuk, bintang, cek pemahaman, soal baru, batal.
func _alur() -> void:
	var sk = load(DIR + "gaya.gd")
	var r := _baru(sk, 1, 3)
	var o = r[0]
	o.tekan_jalankan()
	cek(o.fase == "buka", "tidak bisa jalan sebelum mulai")
	for i in 4:
		o.uji_salah()
	cek(o.gagal_n == 4 and o.coba == 4, "empat gagal tercatat")
	o.uji_sampai_akibat(true)
	cek(o.lulus and o.bintang == 1, "bintang 1 setelah empat gagal: %d" % o.bintang)
	o.tekan_lanjut()
	o.tekan_cek()
	var s: Dictionary = o._soal[0]
	o.jawab_cek((int(s.benar) + 1) % s.pilihan.size())
	cek((o._lapis.find_child("Terus", true, false) as Button).disabled, "jawaban cek salah belum boleh lanjut")
	o.jawab_cek(s.benar)
	cek(not (o._lapis.find_child("Terus", true, false) as Button).disabled, "jawaban cek benar boleh lanjut")
	o.tekan_terus()
	o.jawab_cek(o._soal[1].benar)
	o.tekan_terus()
	cek(o.fase == "hasil" and r[1].is_empty(), "layar hasil sebelum sinyal")
	o._soal_baru()
	cek(o.fase == "buka" and o.gagal_n == 0, "soal baru mulai bersih")
	o._keluar()
	cek(r[1].size() == 1 and r[2].is_empty() and r[1][0].bintang == 1, "hasil lama tetap terkirim setelah soal baru")
	o.kembali()
	o._keluar()
	cek(r[1].size() == 1, "sinyal tetap satu")
	o.queue_free()
	r = _baru(sk, 2, 9)
	o = r[0]
	o.tekan_mulai()
	for i in 3:
		o.tekan_petunjuk()
	o.uji_sampai_akibat(true)
	cek(o.bintang == 2, "petunjuk ketiga membatasi bintang ke 2")
	o.kembali()
	cek(is_instance_valid(o._dialog) and r[2].is_empty(), "keluar minta konfirmasi")
	o.kembali()
	cek(r[2].is_empty(), "konfirmasi bisa ditutup")
	o.kembali()
	o._keluar()
	cek(r[2].size() == 1 and r[1].is_empty(), "batal sekali")
	o.queue_free()
	print("ok alur kerangka diperiksa")


func _rumus_umum() -> void:
	var G = load(DIR + "gambar.gd")
	for u in [[8000.0, 0, "8.000"], [1234567.0, 0, "1.234.567"], [0.125, 2, "0,13"], [-0.5, 1, "−0,5"], [12.0, 1, "12"], [999.96, 1, "1.000"]]:
		cek(G.angka(u[0], u[1]) == u[2], "angka %s -> %s" % [u[2], G.angka(u[0], u[1])])
	cek(G.rupiah(5500) == "Rp5.500", "rupiah")
	# racun di sawah: berapa sering bisa lulus dengan racun?
	var ek = load(DIR + "ekosistem.gd")
	var lolos := 0
	for b in 20:
		var o = _baru(ek, 3, b * 37 + 5)[0]
		for u in [0, 6, 12, 20]:
			for e in [0, 4, 10]:
				for j in [0, 10]:
					var h: Dictionary = ek.ramal(ek.terapkan(o.awal, u, e, j, true), 0.1)
					if h.hidup and h.rendah[0] >= o.target:
						lolos += 1
		o.free()
	cek(lolos == 0, "racun tidak pernah menjadi jalan keluar (lolos %d dari 480)" % lolos)
