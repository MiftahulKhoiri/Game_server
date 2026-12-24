extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Robot kapal: menyusun blok program (urutan, perulangan, percabangan) dan melihatnya berjalan di petak dermaga.

const NAMA := {"maju": "Maju", "kiri": "Belok kiri", "kanan": "Belok kanan", "ambil": "Ambil kotak", "ulang": "Ulangi", "jika": "Jika terhalang", "sampai": "Ulang sampai D"}
const WARNA := {"maju": "3b82b8", "kiri": "3b82b8", "kanan": "3b82b8", "ambil": "3c9a72", "ulang": "c98a24", "jika": "b85a7c", "sampai": "c98a24"}
## Peta: S mulai, D dermaga, K kotak, # halangan. a: arah awal (0 atas, 1 kanan, 2 bawah, 3 kiri).
## j: program contoh. M maju, L kiri, R kanan, A ambil, U<n>(..), S(..) sampai dermaga, J(..|..) jika terhalang | jika tidak.
const TEKA := {
	1: [
		{"n": "Antar pesan", "p": [["......", "..#...", "S...#.", "..#...", "...D..", "......"]], "a": 1, "j": "MMMRMM"},
		{"n": "Kotak di jalan", "p": [["......", "..#...", "#...D.", "...#..", "S.K...", "......"]], "a": 1, "j": "MMALMMRMM"},
		{"n": "Memutari karang", "p": [["......", "......", ".#....", "S##.D.", "......", "......"]], "a": 1, "j": "RMLMMMMLM"},
		{"n": "Dua muatan", "p": [["......", "...K.D", "..##..", "......", "S..K..", "......"]], "a": 1, "j": "MMMAMLMMMLMARRMM"},
		{"n": "Keluar gudang", "p": [["......", ".D....", "..#K..", "..#...", "..S...", "......"]], "a": 1, "j": "MLMMAMLMM"},
	],
	2: [
		{"n": "Tangga dermaga", "p": [["....D.", "....#.", "...#..", "..#...", "S#....", "......"]], "a": 0, "j": "U4(MRML)"},
		{"n": "Deret kotak", "p": [["......", "......", "SKKKKD", "......", "..#...", "......"]], "a": 1, "j": "U4(MA)M"},
		{"n": "Patroli keliling", "p": [["......", ".K..K.", "..##..", "..##..", ".D..K.", "......"]], "a": 0, "j": "U3(U3(M)AR)U3(M)", "mulai": [1, 4]},
		{"n": "Zigzag muatan", "p": [["......", "....D.", "..K..#", "##.#..", "K..#..", "S....."]], "a": 0, "j": "U2(MARMMLM)"},
		{"n": "Jalur panjang", "p": [["K....D", ".####.", ".####.", ".####.", ".####.", "S....."]], "a": 0, "j": "U5(M)ARU5(M)"},
	],
	3: [
		{"n": "Lorong berubah", "p": [["S...#.", "###...", "..#.#.", "..#.#.", "..#D#.", "..###."], ["S.....", ".####.", "..###.", "....#.", "..##D.", "..####"]], "a": 1, "j": "S(J(R|M))"},
		{"n": "Batu hanyut", "p": [["......", "......", "S.#..D", "......", "......", "......"], ["......", "......", "S..#.D", "......", "......", "......"]], "a": 1, "j": "S(J(LMRMMRML|M))"},
		{"n": "Kotak di tikungan", "p": [["K...K.", ".###..", ".###..", "D###..", "....S.", "......"], ["......", ".....#", "#K...K", "......", ".D....", ".....S"]], "a": 0, "j": "S(J(AL|M))"},
		{"n": "Buntu, putar balik", "p": [["......", "......", "D.S..#", "......", "......", "......"], ["......", "......", "D.S#..", "......", "......", "......"]], "a": 1, "j": "S(J(RR|M))"},
	],
}

var teka: Array = []     # 3 teka-teki: {n, peta: [..], kunci: program, batas}
var program: Array = []
var baris: Array = []    # baris tampilan
var kursor := 0
var pilih = null         # {list, i}
var hasil := {}
var peta_i := 0
var langkah_i := 0
var w := 0.0
var pos_r := Vector2.ZERO
var arah_r := 0.0
var blok_salah: Array = []
var diambil: Array = []
var gulir := 0.0
var seret := {}
var _tekan_pos := Vector2.ZERO
var _geser_gulir := false


static func info() -> Dictionary:
	return {"id": "robot", "judul": "Robot Kapal", "mapel": "informatika", "topik": "algoritma_blok", "kelas": 8,
		"tujuan": "Menyusun program supaya robot mengambil semua kotak dan berhenti di dermaga.",
		"cara": ["Ketuk atau seret blok dari kanan ke daftar program.", "Jalankan. Blok yang sedang dikerjakan akan menyala.", "Kalau robot salah jalan, lihat blok merah lalu perbaiki."],
		"konsep": "Program = urutan + perulangan + percabangan."}


static func urai(s: String) -> Array:
	return _urai(s, [0])


static func _urai(s: String, k: Array) -> Array:
	var o: Array = []
	while k[0] < s.length():
		var ch := s[k[0]]
		if ch == ")" or ch == "|":
			return o
		k[0] += 1
		match ch:
			"M": o.append({"b": "maju"})
			"L": o.append({"b": "kiri"})
			"R": o.append({"b": "kanan"})
			"A": o.append({"b": "ambil"})
			"U":
				var n := int(s[k[0]])
				k[0] += 2
				o.append({"b": "ulang", "n": n, "isi": _urai(s, k)})
				k[0] += 1
			"S":
				k[0] += 1
				o.append({"b": "sampai", "isi": _urai(s, k)})
				k[0] += 1
			"J":
				k[0] += 1
				var a := _urai(s, k)
				k[0] += 1
				var b := _urai(s, k)
				k[0] += 1
				o.append({"b": "jika", "isi": a, "lain": b})
	return o


static func baca_peta(b: Array, a: int, mulai_di = null) -> Dictionary:
	var p := {"ukuran": Vector2i(6, 6), "arah": a, "halang": [], "kotak": [], "mulai": Vector2i.ZERO, "tujuan": Vector2i.ZERO}
	for y in 6:
		for x in 6:
			match str(b[y])[x]:
				"#": p.halang.append(Vector2i(x, y))
				"K": p.kotak.append(Vector2i(x, y))
				"S": p.mulai = Vector2i(x, y)
				"D": p.tujuan = Vector2i(x, y)
	if mulai_di != null:
		p.mulai = Vector2i(mulai_di[0], mulai_di[1])
	return p


## Semua teka-teki tingkat ini sebagai {n, peta, kunci} (dipakai uji).
static func daftar(tk: int) -> Array:
	var o: Array = []
	for q in TEKA[tk]:
		var pt: Array = []
		for b in q.p:
			pt.append(baca_peta(b, q.a, q.get("mulai")))
		o.append({"n": q.n, "peta": pt, "kunci": urai(q.j)})
	return o


func _siapkan() -> void:
	penutur = {"nama": "Raka", "gaya": {"baju": "2f7f9f"}}
	var a := daftar(tingkat)
	while a.size() > 3:
		a.remove_at(rng.randi_range(0, a.size() - 1))
	teka = []
	for q in a:
		if rng.randf() < 0.5:
			var pt: Array = []
			for p in q.peta:
				pt.append(H.robot_cermin(p))
			q.peta = pt
			q.kunci = H.robot_cermin_program(q.kunci)
		q["batas"] = H.robot_hitung(q.kunci) + (3 if tingkat != 2 else 2)
		teka.append(q)
	babak = 0
	babak_total = 3
	mutu = []
	program = []
	kursor = 0
	pilih = null
	masalah = "Robot pengangkut di dermaga kehilangan programnya setelah kabelnya tersiram ombak. Tenang, kita tulis ulang! Robot hanya menuruti blok satu per satu, jadi urutannya harus pas."
	if tingkat == 3:
		masalah = "Letak barang di dermaga berubah-ubah setiap hari. Satu program harus bisa dipakai di dua keadaan. Robotnya perlu memeriksa dulu: di depan terhalang atau tidak?"
	_teks_babak()
	_pasang_peta(0)


func _teks_babak() -> void:
	var q: Dictionary = teka[babak]
	var kt: int = (q.peta[0].kotak as Array).size()
	tugas = "%d/3 %s: %sberhenti di dermaga D%s. Paling banyak %d blok." % [babak + 1, q.n, "ambil semua kotak, lalu " if kt > 0 else "", " pada kedua peta" if q.peta.size() > 1 else "", q.batas]
	var pj: Array = [
		"Bayangkan kamu berdiri di badan robot. Kiri dan kanan mengikuti arah hadap robot, bukan arah layar.",
		"Tulis langkahnya satu per satu di kepala, lalu cari bagian yang berulang."]
	if tingkat == 1:
		pj[1] = "Selesaikan sedikit demi sedikit: jalankan beberapa blok dulu, lihat berhentinya di mana, lalu sambung."
	elif tingkat == 3:
		pj[1] = "Pakai Ulang sampai D di luar, dan Jika terhalang di dalamnya."
	pj.append("Contoh susunan: %s." % _tulis(q.kunci))
	petunjuk = pj


static func _tulis(p: Array) -> String:
	var o: Array = []
	for b in p:
		match str(b.b):
			"ulang": o.append("ulangi %d kali (%s)" % [b.n, _tulis(b.isi)])
			"sampai": o.append("ulang sampai D (%s)" % _tulis(b.isi))
			"jika": o.append("jika terhalang (%s) jika tidak (%s)" % [_tulis(b.isi), _tulis(b.lain)])
			_: o.append(str(NAMA[b.b]).to_lower())
	return ", ".join(o)


func _pasang_peta(i: int) -> void:
	peta_i = i
	var p: Dictionary = teka[babak].peta[i]
	pos_r = Vector2(p.mulai)
	arah_r = p.arah * PI / 2
	diambil = []


func _ganti_babak() -> void:
	program = []
	kursor = 0
	pilih = null
	blok_salah = []
	gulir = 0.0
	_teks_babak()
	_pasang_peta(0)
	_susun_baris()


func _siap_lagi() -> void:
	_pasang_peta(peta_i if not lulus else 0)
	langkah_i = 0


# --- penyunting ------------------------------------------------------------------------------------------------------

func _buat_panel(p: VBoxContainer) -> void:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	p.add_child(g)
	var ada := ["maju", "ambil", "kiri", "kanan"]
	if tingkat >= 2:
		ada += ["ulang"]
	if tingkat >= 3:
		ada += ["sampai", "jika"]
	for b in ada:
		var k := BlokSumber.new()
		k.app = self
		k.jenis = b
		k.custom_minimum_size = Vector2(120, 58)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(k)
	p.add_child(teks_l("Blok terpilih", 20, REDUP))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	for x in [["Hapus", hapus_pilih], ["−", ubah_n.bind(-1)], ["+", ubah_n.bind(1)]]:
		if x[0] != "Hapus" and tingkat < 2:
			continue
		var b := tombol(x[0], x[1], "garis")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	p.add_child(tombol("Kosongkan program", _bersih, "garis"))
	if tingkat >= 2:
		p.add_child(teks_l("− dan + mengubah banyaknya ulangan.", 20, REDUP))
	_susun_baris()


## Blok di palet: ketuk untuk menyisipkan di garis kursor, atau seret ke daftar program.
class BlokSumber extends Control:
	var app
	var jenis := ""
	var _dari := Vector2.ZERO
	var _aktif := false

	func _gui_input(e: InputEvent) -> void:
		if app.fase != "atur":
			return
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			var g: Vector2 = app.pentas.get_global_transform().affine_inverse() * (get_global_transform() * e.position)
			if e.pressed:
				_dari = e.position
				_aktif = true
			elif _aktif:
				_aktif = false
				app.seret = {}
				if e.position.distance_to(_dari) < 24:
					app.sisip(jenis)
				elif g.x < app.L and g.x > app.kolom_x() - 20:
					app.kursor = app.baris_di(g.y)
					app.sisip(jenis)
			accept_event()
			queue_redraw()
		elif e is InputEventMouseMotion and _aktif and e.position.distance_to(_dari) >= 24:
			app.seret = {"blok": {"b": jenis, "n": 3}, "pos": app.pentas.get_global_transform().affine_inverse() * (get_global_transform() * e.position)}
			accept_event()

	func _draw() -> void:
		G.kotak(self, Rect2(Vector2.ZERO, size), 12, Color(str(WARNA[jenis])).lightened(0.15 if _aktif else 0.0))
		var s := {"kiri": "Kiri", "kanan": "Kanan", "ambil": "Ambil", "ulang": "Ulangi", "jika": "Jika", "sampai": "Sampai D"}
		app._tanda(self, Vector2(28, size.y * 0.5), jenis)
		G.teks(self, Vector2(52, size.y * 0.5), str(s.get(jenis, "Maju")), 20, TEKS)


static func _tanda(c: CanvasItem, p: Vector2, j: String) -> void:
	match j:
		"maju": G.panah(c, p + Vector2(0, 13), p + Vector2(0, -14), TEKS, 5)
		"kiri", "kanan":
			var k := -1.0 if j == "kiri" else 1.0
			G.jalur(c, G.kurva(p + Vector2(-7 * k, 13), p + Vector2(-7 * k, -5), p + Vector2(4 * k, -5), 8), TEKS, 5)
			G.panah(c, p + Vector2(0, -5), p + Vector2(14 * k, -5), TEKS, 5)
		"ambil":
			G.kotak(c, Rect2(p + Vector2(-9, -2), Vector2(18, 15)), 2, Color("e8c07a"))
			G.garis(c, p + Vector2(0, -14), p + Vector2(0, -3), TEKS, 4)
		"jika":
			G.poli(c, PackedVector2Array([p + Vector2(0, -14), p + Vector2(14, 0), p + Vector2(0, 14), p + Vector2(-14, 0)]), TEKS)
			G.teks(c, p, "?", 20, Color("b85a7c"), 1)
		_:
			c.draw_arc(p, 11, -0.4, TAU - 1.3, 20, TEKS, 4, true)
			G.poli(c, PackedVector2Array([p + Vector2(4, -7), p + Vector2(17, -7), p + Vector2(11, 3)]), TEKS)


func _susun_baris() -> void:
	baris = []
	_isi_baris(program, 0, [])
	baris.append({"t": "akhir", "list": program, "i": program.size(), "d": 0, "j": []})
	kursor = clampi(kursor, 0, baris.size() - 1)


func _isi_baris(l: Array, d: int, j: Array) -> void:
	for i in l.size():
		var b: Dictionary = l[i]
		baris.append({"t": "blok", "list": l, "i": i, "d": d, "j": j + [i], "b": b})
		if b.has("isi"):
			_isi_baris(b.isi, d + 1, j + [i, "isi"])
			if b.b == "jika":
				baris.append({"t": "lain", "list": b.isi, "i": b.isi.size(), "d": d, "j": []})
				_isi_baris(b.lain, d + 1, j + [i, "lain"])
				baris.append({"t": "tutup", "list": b.lain, "i": b.lain.size(), "d": d, "j": [], "b": b})
			else:
				baris.append({"t": "tutup", "list": b.isi, "i": b.isi.size(), "d": d, "j": [], "b": b})


## Menyisipkan blok sebelum baris kursor (jalur yang sama untuk ketuk, seret, dan uji).
func sisip(jenis: String, n := 3) -> void:
	if fase != "atur":
		return
	if H.robot_hitung(program) >= int(teka[babak].batas):
		sfx("salah")
		pesan("Batasnya %d blok. Hapus yang tidak perlu atau pakai perulangan." % teka[babak].batas, BATA)
		return
	var b := {"b": jenis}
	if jenis == "ulang":
		b["n"] = n
	if jenis in ["ulang", "sampai", "jika"]:
		b["isi"] = []
	if jenis == "jika":
		b["lain"] = []
	_masukkan(b)
	sfx("jatuh")


func _masukkan(b: Dictionary) -> void:
	var r: Dictionary = baris[kursor]
	var l: Array = r.list
	var i: int = r.i
	l.insert(i, b)
	pilih = {"list": l, "i": i}
	blok_salah = []
	_susun_baris()
	for k in baris.size():
		if baris[k].t == "blok" and is_same(baris[k].b, b):
			kursor = k + 1
	_ikut_kursor()


func hapus_pilih() -> void:
	if fase != "atur" or pilih == null:
		return
	sfx("geser")
	(pilih.list as Array).remove_at(pilih.i)
	pilih = null
	blok_salah = []
	_susun_baris()


func ubah_n(a: int) -> void:
	if fase != "atur":
		return
	if pilih != null and (pilih.list as Array)[pilih.i].b == "ulang":
		sfx("klik")
		var b: Dictionary = pilih.list[pilih.i]
		b.n = clampi(int(b.n) + a, 2, 9)
	else:
		pesan("Ketuk blok Ulangi di programmu dulu.", KUNYIT)


func _bersih() -> void:
	if fase == "atur":
		program = []
		pilih = null
		kursor = 0
		blok_salah = []
		_susun_baris()


func _boleh_jalan() -> String:
	return "Programnya masih kosong. Tambahkan blok dulu." if program.is_empty() else ""


# --- tata letak ------------------------------------------------------------------------------------------------------

func petak() -> float:
	return minf((L * 0.52 - 30) / 6.0, 82.0)


func papan() -> Vector2:
	return Vector2(18, 120 + (500 - petak() * 6) * 0.5)


func kolom_x() -> float:
	return papan().x + petak() * 6 + 26


func _tb() -> float:
	return clampf(536.0 / maxf(baris.size(), 1), 42.0, 52.0)


func _y0() -> float:
	return 86.0 - gulir


func _maks_gulir() -> float:
	return maxf(0.0, baris.size() * _tb() - 540.0)


func _ikut_kursor() -> void:
	var y := kursor * _tb()
	gulir = clampf(clampf(gulir, y - 490, y), 0.0, _maks_gulir())


func baris_di(y: float) -> int:
	return clampi(int((y - _y0()) / _tb() + 0.5), 0, baris.size() - 1)


func _sentuh(jenis: String, pos: Vector2) -> void:
	if jenis == "tekan":
		seret = {}
		_geser_gulir = false
		_tekan_pos = pos
		if pos.x > kolom_x() - 8 and pos.y > 80:
			var k := int((pos.y - _y0()) / _tb())
			if k >= 0 and k < baris.size():
				var r: Dictionary = baris[k]
				if r.t == "blok":
					pilih = {"list": r.list, "i": r.i}
					kursor = _setelah(k)
					seret = {"dari": k}
				else:
					pilih = null
					kursor = k
				sfx("klik")
	elif jenis == "geser":
		if pos.x > kolom_x() + 230 + L * 0.0 and seret.has("dari") and absf(pos.y - _tekan_pos.y) > 26 and _tekan_pos.x > L - 60:
			seret = {}
			_geser_gulir = true
		if _geser_gulir:
			gulir = clampf(gulir - (pos.y - _tekan_pos.y), 0, _maks_gulir())
			_tekan_pos = pos
		elif seret.has("dari") and pos.distance_to(_tekan_pos) > 20:
			seret["blok"] = baris[seret.dari].b
			seret["pos"] = pos
	else:
		if seret.has("blok"):
			_pindah(int(seret.dari), pos)
		seret = {}


func _setelah(k: int) -> int:
	for j in range(k + 1, baris.size()):
		if baris[j].d <= baris[k].d and baris[j].t != "lain" and not (baris[j].t == "tutup" and baris[j].d == baris[k].d and is_same(baris[j].b, baris[k].b)):
			return j
	return baris.size() - 1


func _pindah(dari: int, pos: Vector2) -> void:
	var r: Dictionary = baris[dari]
	if pos.x < kolom_x() - 30:
		hapus_pilih()
		return
	var ke := baris_di(pos.y)
	if ke >= dari and ke <= _setelah(dari):
		return
	var tj: Dictionary = baris[ke]
	var l: Array = tj.list
	var i: int = tj.i
	if is_same(l, r.list) and i > int(r.i):
		i -= 1
	(r.list as Array).remove_at(r.i)
	l.insert(i, r.b)
	pilih = {"list": l, "i": i}
	blok_salah = []
	_susun_baris()
	sfx("jatuh")


# --- jalan -----------------------------------------------------------------------------------------------------------

func _mulai_jalan() -> void:
	blok_salah = []
	seret = {}
	_pasang_peta(0)
	_mulai_peta()


func _mulai_peta() -> void:
	hasil = H.robot_jalankan(program, teka[babak].peta[peta_i])
	langkah_i = 0
	w = 0.0


func _lama(aksi: String) -> float:
	return {"maju": 0.42, "tabrak": 0.5, "kosong": 0.4, "ambil": 0.45}.get(aksi, 0.3) as float


func _langkah(dt: float) -> void:
	w += dt
	var jj: Array = hasil.jejak
	if langkah_i >= jj.size():
		if w > 0.45:
			_selesai_peta()
		return
	var s: Dictionary = jj[langkah_i]
	var f := clampf(w / _lama(s.aksi), 0, 1)
	var q0: Vector2 = Vector2(teka[babak].peta[peta_i].mulai) if langkah_i == 0 else Vector2(jj[langkah_i - 1].pos)
	var a0: float = (teka[babak].peta[peta_i].arah if langkah_i == 0 else jj[langkah_i - 1].arah) * PI / 2
	if s.aksi == "tabrak":
		pos_r = q0 + Vector2(H.ARAH[s.arah]) * 0.28 * sin(f * PI)
	else:
		pos_r = q0.lerp(Vector2(s.pos), smoothstep(0, 1, f))
	arah_r = lerp_angle(a0, s.arah * PI / 2, f)
	if f >= 1.0:
		if s.aksi == "ambil":
			diambil.append(s.pos)
			sfx("klik")
			percik(_px(Vector2(s.pos)), "kilau", 8)
		elif s.aksi == "tabrak":
			percik(_px(pos_r), "debu", 8)
		langkah_i += 1
		w = 0.0
		var row := _baris_aktif()
		if row >= 0:
			gulir = clampf(clampf(gulir, row * _tb() - 480, row * _tb()), 0.0, _maks_gulir())


func _selesai_peta() -> void:
	if not hasil.lulus:
		blok_salah = hasil.blok
		var no := 0
		for r in baris:
			if r.t == "blok":
				no += 1
				if r.j == blok_salah:
					break
		var di := " Lihat blok merah (baris %d)." % no if not blok_salah.is_empty() else " Semua blok sudah dikerjakan."
		gagal(("Peta %d. " % (peta_i + 1) if teka[babak].peta.size() > 1 else "") + str(hasil.salah) + di, [["Langkah berjalan", str(langkah_i)], ["Blok dipakai", str(H.robot_hitung(program))]])
		return
	if peta_i + 1 < (teka[babak].peta as Array).size():
		_pasang_peta(peta_i + 1)
		_mulai_peta()
		sfx("benar")
		return
	var n := H.robot_hitung(program)
	var ideal := H.robot_hitung(teka[babak].kunci)
	babak_selesai(3 if n <= ideal else (2 if n <= ideal + 2 else 1), "%s beres dengan %d blok.%s" % [teka[babak].n, n, "" if n <= ideal else " Bisa lebih ringkas: %d blok." % ideal], [["Blok dipakai", str(n)], ["Paling ringkas", str(ideal)]])


func _baris_aktif() -> int:
	if fase != "jalan" or not hasil.has("jejak") or langkah_i >= (hasil.jejak as Array).size():
		return -1
	for k in baris.size():
		if baris[k].t == "blok" and baris[k].j == hasil.jejak[langkah_i].blok:
			return k
	return -1


# --- gambar ----------------------------------------------------------------------------------------------------------

func _px(q: Vector2) -> Vector2:
	return papan() + (q + Vector2(0.5, 0.5)) * petak()


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 200, "pagi")
	G.laut(c, Rect2(-10, 84, L + 20, 600), 0.0, Color("3aa0b8"), Color("0f4d6e"), 3.0)
	G.mercusuar(c, Vector2(44, 98), 84)
	var p := papan()
	var s := petak() * 6
	G.kotak(c, Rect2(p - Vector2(12, 12), Vector2(s + 24, s + 24)), 10, Color("7b5c3f"))
	for x in [0.0, 0.33, 0.66, 1.0]:
		c.draw_rect(Rect2(p + Vector2(x * (s - 10), s + 12), Vector2(14, 60)), Color("5b4128"))
	for y in 6:
		for x in 6:
			var q := p + Vector2(x, y) * petak()
			c.draw_rect(Rect2(q, Vector2.ONE * petak()), Color("cfae82") if (x + y) % 2 == 0 else Color("c4a175"))
			for i in 2:
				c.draw_line(q + Vector2(0, petak() * (i + 1) / 3.0), q + Vector2(petak(), petak() * (i + 1) / 3.0), Color(0.35, 0.22, 0.1, 0.13), 1.5)
	# papan program
	G.kotak(c, Rect2(kolom_x() - 12, 12, L - kolom_x() + 2, 634), 16, Color(LATAR, 0.95), TEPI, 2)


func _gambar(c: CanvasItem) -> void:
	var p0 := papan()
	var u := petak()
	G.riak(c, Rect2(0, 96, kolom_x() - 20, 540), t, 12)
	G.kotak(c, Rect2(p0 - Vector2(12, 12), Vector2(u * 6 + 24, u * 6 + 24)), 10, Color("7b5c3f"))
	for y in 6:
		for x in 6:
			c.draw_rect(Rect2(p0 + Vector2(x, y) * u, Vector2.ONE * u), Color("cfae82") if (x + y) % 2 == 0 else Color("c4a175"))
	var pt: Dictionary = teka[babak].peta[peta_i]
	# dermaga
	var d := _px(Vector2(pt.tujuan))
	G.kotak(c, Rect2(d - Vector2.ONE * u * 0.46, Vector2.ONE * u * 0.92), 8, Color(DAUN, 0.55 + 0.15 * sin(t * 3)), TEKS, 3)
	G.teks(c, d, "D", 32, TEKS, 1, true)
	# jejak roda
	if hasil.has("jejak") and fase in ["jalan", "akibat"]:
		var a := PackedVector2Array([_px(Vector2(pt.mulai))])
		for i in mini(langkah_i, (hasil.jejak as Array).size()):
			if a[-1] != _px(Vector2(hasil.jejak[i].pos)):
				a.append(_px(Vector2(hasil.jejak[i].pos)))
		a.append(_px(pos_r))
		G.jalur(c, a, Color(LANGIT.darkened(0.25), 0.6), 7)
	for q in pt.halang:
		_halang(c, _px(Vector2(q)), u, q.x * 7 + q.y * 3)
	for q in pt.kotak:
		if not (q in diambil):
			_kotak(c, _px(Vector2(q)), u * 0.5)
	_robot(c, _px(pos_r), u, arah_r)
	# judul papan
	G.label(c, Vector2(p0.x + u * 3, 62), "%s%s" % [teka[babak].n, ", peta %d dari %d" % [peta_i + 1, teka[babak].peta.size()] if teka[babak].peta.size() > 1 else ""], 22, KUNYIT)
	for i in 3:
		G.bulat(c, Vector2(p0.x + u * 3 + (i - 1) * 26, 94), 8, DAUN if i < babak else (KUNYIT if i == babak else Color(LATAR, 0.6)))
	_gambar_program(c)
	if seret.has("blok"):
		_blok(c, Rect2(seret.pos - Vector2(80, 24), Vector2(200, 48)), seret.blok, false, false, 0.85)


func _gambar_program(c: CanvasItem) -> void:
	var x := kolom_x()
	var lb := L - x - 22
	G.teks(c, Vector2(x + 4, 38), "Program", 22, KUNYIT)
	G.teks(c, Vector2(L - 24, 38), "%d dari %d blok" % [H.robot_hitung(program), teka[babak].batas], 20, REDUP, 2)
	c.draw_line(Vector2(x, 62), Vector2(L - 20, 62), TEPI, 2)
	var tb := _tb()
	var ak := _baris_aktif()
	for k in baris.size():
		var y := _y0() + k * tb
		if y < 60 or y + tb > 648:
			continue
		var r: Dictionary = baris[k]
		var x0 := x + minf(r.d, 4) * 22.0
		match str(r.t):
			"blok":
				_blok(c, Rect2(x0, y + 2, lb - (x0 - x), tb - 4), r.b, k == ak, not blok_salah.is_empty() and r.j == blok_salah, 1.0, pilih != null and is_same(pilih.list, r.list) and pilih.i == r.i)
				if r.b.has("isi"):
					var n := k + 1
					while n < baris.size() and not (baris[n].t == "tutup" and is_same(baris[n].b, r.b)):
						n += 1
					var ye := minf(_y0() + n * tb + tb * 0.6, 644)
					c.draw_rect(Rect2(x0, y + tb - 8, 9, ye - y - tb + 8), Color(str(WARNA[r.b.b])))
			"lain":
				G.kotak(c, Rect2(x0, y + 4, lb - (x0 - x), tb - 10), 8, Color("7d4058"))
				G.teks(c, Vector2(x0 + 18, y + tb * 0.5), "Jika tidak terhalang", 20, TEKS)
			"tutup":
				var ww := Color(str(WARNA[r.b.b]))
				G.kotak(c, Rect2(x0, y + 4, (lb - (x0 - x)) * 0.55, tb * 0.45), 6, ww.darkened(0.15))
			"akhir":
				if program.is_empty():
					paragraf(c, Vector2(x + 6, y + 16), lb - 12, "Ketuk blok di kanan, atau seret ke sini. Robot mengerjakan dari atas ke bawah.", 20, REDUP)
	if fase == "atur":
		var y := _y0() + (baris_di(seret.pos.y) if seret.has("blok") else kursor) * tb
		if y > 60 and y < 646:
			var kd: int = baris[baris_di(seret.pos.y) if seret.has("blok") else kursor].d
			if baris[baris_di(seret.pos.y) if seret.has("blok") else kursor].t in ["tutup", "lain"]:
				kd += 1
			var xk := x + minf(kd, 4) * 22.0
			c.draw_rect(Rect2(xk, y - 2, lb - (xk - x), 4), Color(KUNYIT, 0.55 + 0.4 * sin(t * 5)))
	if _maks_gulir() > 0:
		var h := 560.0 * 540.0 / (540.0 + _maks_gulir())
		G.kotak(c, Rect2(L - 18, 72 + gulir / _maks_gulir() * (560 - h), 6, h), 3, REDUP)


func _blok(c: CanvasItem, r: Rect2, b: Dictionary, nyala: bool, salah: bool, al := 1.0, terpilih := false) -> void:
	var ww := Color(str(WARNA[b.b]))
	if salah:
		ww = Color("d8432f")
	elif nyala:
		ww = ww.lightened(0.25)
	G.kotak(c, r, 9, Color(ww, al), KUNYIT if nyala else TEKS, 3 if nyala or salah or terpilih else 0)
	_tanda(c, Vector2(r.position.x + 24, r.get_center().y), b.b)
	var s: String = NAMA[b.b]
	if b.b == "ulang":
		s = "Ulangi %d kali" % b.n
	G.teks(c, Vector2(r.position.x + 48, r.get_center().y), s, 20, TEKS)


func _halang(c: CanvasItem, p: Vector2, u: float, k: int) -> void:
	G.bayang(c, p + Vector2(0, u * 0.34), u * 0.42, u * 0.1)
	if k % 3 == 0:
		for i in 3:
			var q := p + Vector2((i - 1) * u * 0.24, u * 0.06 - (u * 0.2 if i == 1 else 0.0))
			G.kotak(c, Rect2(q - Vector2(u * 0.15, u * 0.22), Vector2(u * 0.3, u * 0.46)), 5, Color("c4553d") if i != 1 else Color("3f7f9f"))
			for j in 2:
				c.draw_rect(Rect2(q + Vector2(-u * 0.15, -u * 0.12 + j * u * 0.2), Vector2(u * 0.3, 3)), Color(0, 0, 0, 0.25))
	else:
		G.poli(c, PackedVector2Array([p + Vector2(-0.4, 0.32) * u, p + Vector2(-0.34, -0.08) * u, p + Vector2(-0.06, -0.34) * u, p + Vector2(0.28, -0.2) * u, p + Vector2(0.42, 0.3) * u]), Color("6f7b84"))
		G.poli(c, PackedVector2Array([p + Vector2(-0.34, -0.08) * u, p + Vector2(-0.06, -0.34) * u, p + Vector2(0.28, -0.2) * u, p + Vector2(0.02, 0.0) * u]), Color("95a2aa"))


func _kotak(c: CanvasItem, p: Vector2, s: float) -> void:
	G.bayang(c, p + Vector2(0, s * 0.5), s * 0.6, s * 0.14)
	G.kotak(c, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), 4, Color("e0a94e"), Color("9a6b28"), 3)
	c.draw_rect(Rect2(p + Vector2(-s * 0.1, -s * 0.5), Vector2(s * 0.2, s)), Color("f6dfae"))


func _robot(c: CanvasItem, p: Vector2, u: float, a: float) -> void:
	G.bayang(c, p + Vector2(0, u * 0.32), u * 0.4, u * 0.12)
	c.draw_set_transform(p, a, Vector2.ONE * u / 76.0)
	for k in [-1, 1]:
		G.kotak(c, Rect2(k * 27 - 7, -26, 14, 52), 6, Color("27343b"))
		for i in 5:
			var y := fposmod(i * 11 + (langkah_i + w * 2) * 20.0, 52) - 26
			c.draw_line(Vector2(k * 27 - 6, y), Vector2(k * 27 + 6, y), Color("56666f"), 2)
	G.kotak(c, Rect2(-23, -28, 46, 56), 12, Color("f2b33d"), Color("b9791d"), 3)
	G.kotak(c, Rect2(-17, -24, 34, 18), 8, Color("13262f"))
	G.bulat(c, Vector2(-8, -15), 4.5, Color("7fe3ff"))
	G.bulat(c, Vector2(8, -15), 4.5, Color("7fe3ff"))
	G.poli(c, PackedVector2Array([Vector2(0, -42), Vector2(10, -30), Vector2(-10, -30)]), Color("e0694a"))
	if not diambil.is_empty():
		G.kotak(c, Rect2(-13, 0, 26, 22), 3, Color("e0a94e"), Color("9a6b28"), 2)
	else:
		G.kotak(c, Rect2(-13, 2, 26, 18), 3, Color("d1922a"))
	c.draw_set_transform(Vector2.ZERO)


func _konsep() -> String:
	var s := "Komputer dan robot tidak menebak maksudmu. Mereka mengerjakan perintah persis menurut [b]urutan[/b]. Satu blok salah letak, hasil akhirnya ikut salah. Mencari letak salahnya disebut [b]debugging[/b].\n"
	if tingkat >= 2:
		s += "[color=#f2b33d]Perulangan[/color] menggantikan perintah yang sama berkali-kali, sehingga program pendek dan mudah diperbaiki.\n"
	if tingkat >= 3:
		s += "[color=#f2b33d]Percabangan[/color] membuat program memilih: jika syarat terpenuhi kerjakan A, jika tidak kerjakan B. Karena itu satu program bisa dipakai di dua peta.\n"
	s += "Programmu yang terakhir: %s.\n" % _tulis(program)
	return s + "[color=#a9c0c6]Penyederhanaan: robot sungguhan juga harus mengatasi roda selip dan sensor yang kadang salah baca.[/color]"


func _cek() -> Array:
	var n := rng.randi_range(3, 6)
	var m := rng.randi_range(2, 4)
	var a := {"q": "Program: ulangi %d kali (maju, maju, belok kanan). Berapa kali robot melakukan maju?" % n, "pilihan": [str(n * 2), str(n), str(n + 2)], "benar": 0, "jelas": "Tiap putaran ada 2 maju, jadi %d × 2 = %d." % [n, n * 2]}
	if tingkat == 1:
		a = {"q": "Robot menghadap ke atas (utara). Setelah belok kanan lalu belok kanan lagi, ke mana ia menghadap?", "pilihan": ["Ke bawah (selatan)", "Ke atas (utara)", "Ke kanan (timur)"], "benar": 0, "jelas": "Belok kanan pertama menghadap timur, yang kedua menghadap selatan."}
	var b := {"q": "Urutan \"maju, belok kiri\" diganti menjadi \"belok kiri, maju\". Apakah robot berhenti di petak yang sama?", "pilihan": ["Tidak, karena arah majunya sudah berbeda", "Ya, karena bloknya sama", "Ya, karena jumlah langkahnya sama"], "benar": 0, "jelas": "Urutan menentukan hasil. Setelah belok, maju membawanya ke petak lain."}
	if tingkat == 3:
		b = {"q": "Program: jika terhalang (belok kanan) jika tidak (maju). Di depan robot ada batu. Apa yang dikerjakan?", "pilihan": ["Hanya belok kanan", "Belok kanan lalu maju", "Hanya maju"], "benar": 0, "jelas": "Percabangan memilih satu cabang saja. Syaratnya benar, jadi hanya belok kanan."}
	elif tingkat == 2:
		b = {"q": "Ulangi %d kali (maju %d petak) sama hasilnya dengan ..." % [n, m], "pilihan": ["maju %d petak" % (n * m), "maju %d petak" % (n + m), "maju %d petak" % m], "benar": 0, "jelas": "%d × %d = %d petak." % [n, m, n * m]}
	return [a, b]


func _isi_benar() -> void:
	_isi_program(teka[babak].kunci)


func _isi_program(p: Array) -> void:
	_bersih()
	_pasang_isi(p, program)


func _pasang_isi(p: Array, _tujuan: Array) -> void:
	for b in p:
		sisip(b.b, b.get("n", 3))
		var ini: Dictionary = pilih.list[pilih.i]
		if ini.has("isi"):
			_pasang_isi(b.isi, ini.isi)
			if ini.b == "jika":
				kursor = _cari_tutup(ini)
				_pasang_isi(b.lain, ini.lain)
			kursor = _cari_tutup(ini) + 1


func _cari_tutup(b: Dictionary) -> int:
	for k in baris.size():
		if baris[k].t == "tutup" and is_same(baris[k].b, b):
			return k
	return baris.size() - 1


func _isi_salah() -> void:
	_bersih()
	sisip("kiri")
	sisip("kiri")
