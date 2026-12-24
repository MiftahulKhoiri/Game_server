extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Sawah Sukajati: rantai makanan padi - tikus - ular - elang (persamaan mangsa-pemangsa, dihitung RK4).

const S := preload("res://games/education_smp/scripts/proyek/satwa.gd")
const MUSIM := 8
const DETIK_MUSIM := 1.5
const W := [Color("8fd06a"), Color("d8b9a4"), Color("c9a0f2"), Color("5aa9e6")]
const LANGKA := [0.0, 8.0, 3.0, 2.0]  # di bawah ini = langka, tidak cukup untuk pulih
const NAMA := ["padi", "tikus", "ular", "elang"]

var awal := [70.0, 40.0, 4.0, 1.0]
var target := 60.0
var terbaik := 60.0
var kunci := {}
var g_ular: Geser
var g_elang: Geser
var g_jebak: Geser
var g_racun: Pilihan
var kini := [70.0, 40.0, 4.0, 1.0]
var seri: Array = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
var w := 0.0
var panen: Array = []
var _rendah: Array = []
var _n := 0


static func info() -> Dictionary:
	return {"id": "ekosistem", "judul": "Penjaga Sawah", "mapel": "ipa", "topik": "ekologi", "kelas": 7,
		"tujuan": "Menyeimbangkan rantai makanan di sawah supaya padi aman selama 8 musim.",
		"cara": ["Tentukan berapa ular dan elang yang dilepas ke sawah.", "Jalankan 8 musim dan amati grafik jumlah tiap makhluk.", "Padi harus aman dan tidak ada makhluk yang langka."],
		"konsep": "Perubahan satu populasi merambat ke yang lain."}


## Laju perubahan per musim. y = [padi %, tikus, ular, elang]
static func laju(y: Array) -> Array:
	var p: float = y[0]
	var k: float = y[1]
	var u: float = y[2]
	var e: float = y[3]
	return [
		2.4 * p * (1.0 - p / 100.0) - 0.03 * p * k,
		k * (0.024 * p - 0.4 - 0.12 * u - 0.13 * e),
		u * (0.032 * k - 0.62 - 0.05 * e),
		e * (0.008 * k + 0.03 * u - 0.38 - 0.03 * e)]


static func rk4(y: Array, h: float) -> Array:
	var k1 := laju(y)
	var k2 := laju(_geser_y(y, k1, h * 0.5))
	var k3 := laju(_geser_y(y, k2, h * 0.5))
	var k4 := laju(_geser_y(y, k3, h))
	var o := []
	for i in 4:
		o.append(maxf(0.0, y[i] + h / 6.0 * (k1[i] + 2.0 * k2[i] + 2.0 * k3[i] + k4[i])))
	return o


static func _geser_y(y: Array, k: Array, h: float) -> Array:
	return [y[0] + k[0] * h, y[1] + k[1] * h, y[2] + k[2] * h, y[3] + k[3] * h]


## Keadaan awal setelah tindakan pemain. racun membunuh tikus, tapi ikut meracuni pemangsa.
static func terapkan(a: Array, ular: float, elang: float, jebak: float, racun: bool) -> Array:
	var y := [a[0], maxf(1.0, a[1] - jebak), a[2] + ular, a[3] + elang]
	if racun:
		y[1] *= 0.2
		y[2] *= 0.2
		y[3] *= 0.15
	return y


## Ringkasan 8 musim: jumlah terendah tiap makhluk & apakah tidak ada yang langka.
static func ramal(y0: Array, h := 0.05) -> Dictionary:
	var y := y0.duplicate()
	var n := int(roundf(MUSIM / h))
	var rendah := y0.duplicate()
	for i in n:
		y = rk4(y, h)
		for j in 4:
			rendah[j] = minf(rendah[j], y[j])
	return {"rendah": rendah, "akhir": y, "hidup": rendah[1] >= LANGKA[1] and rendah[2] >= LANGKA[2] and rendah[3] >= LANGKA[3]}


func _siapkan() -> void:
	penutur = {"nama": "Pak Darsa", "gaya": {"baju": "6b7f3f", "kulit": "a8714a", "caping": true, "kumis": true, "rambut": "4a4440"}}
	awal = [float(rng.randi_range(66, 76)), float(rng.randi_range(40, 48) + 5 * (tingkat - 1)), float(rng.randi_range(2, 4)), 2.0 if tingkat == 1 else 1.0]
	terbaik = -1.0
	for u in range(0, 21):
		for e in ([0] if tingkat == 1 else [1, 2, 4]):
			for j in ([0, 10, 20] if tingkat < 3 else [0, 10]):
				if (tingkat > 1 and u % 2 == 1):
					continue
				var r := ramal(terapkan(awal, u, e, j, false), 0.125)
				if r.rendah[1] >= 9.0 and r.rendah[2] >= 3.0 and r.rendah[3] >= 2.0 and r.rendah[0] > terbaik:
					terbaik = r.rendah[0]
					kunci = {"u": u, "e": e, "j": j}
	target = floorf(terbaik * 0.95)
	masalah = "Tikus menghabiskan padi kami. Dulu di sini banyak ular dan elang, tapi warga mengusirnya karena takut. Sekarang coba lihat sawahku... Berapa penjaga alami yang harus kita kembalikan?"
	if tingkat == 3:
		masalah = "Hama meledak lagi! Ada yang menawarkan racun tikus, katanya beres dalam semalam. Raka setuju, Naya curiga. Kalian putuskan: racun, atau penjaga alami?"
	tugas = "Selama 8 musim padi tidak pernah di bawah %d%%, dan tidak ada yang langka (tikus min. 8, ular 3, elang 2)." % int(target)
	petunjuk = [
		"Ular makan tikus. Kalau tikus terlalu sedikit, ularnya kelaparan. Cari jumlah yang cukup, bukan yang paling banyak.",
		"Lihat puncak garis tikus. Kalau puncaknya tinggi di awal, tambah ular atau jebakan. Kalau garis ular jatuh ke nol, kurangi ularnya." if tingkat < 3 else "Racun terbawa ke tubuh ular dan elang yang makan tikus. Setelah pemangsa mati, tikus bebas berkembang lagi.",
		"Coba lepas sekitar %d ular%s dan pasang jebakan untuk %d tikus." % [kunci.u, "" if tingkat == 1 else ", %d elang," % kunci.e, kunci.j]]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	g_racun = null
	g_elang = null
	g_ular = geser(p, "Ular dilepas", 0, 20, 1, 0, "ekor", _ubah)
	if tingkat > 1:
		g_elang = geser(p, "Elang dilepas", 0, 10, 1, 0, "ekor", _ubah)
	g_jebak = geser(p, "Tikus dijebak", 0, 20 if tingkat < 3 else 10, 5, 0, "ekor", _ubah)
	if tingkat == 3:
		g_racun = pilihan(p, "Racun tikus", ["Tanpa racun", "Pakai racun"], 0, _ubah)
	else:
		p.add_child(tabel([], [["Tikus sekarang", "%d ekor" % awal[1]], ["Ular sekarang", "%d ekor" % awal[2]], ["Elang sekarang", "%d ekor" % awal[3]]]))


func _ubah(_v) -> void:
	kini = _mulai_y()


func _mulai_y() -> Array:
	if g_ular == null:
		return awal.duplicate()
	return terapkan(awal, g_ular.nilai, g_elang.nilai if g_elang != null else 0.0, g_jebak.nilai, g_racun != null and g_racun.idx == 1)


func _siap_lagi() -> void:
	w = 0.0
	if fase != "" and is_instance_valid(g_ular):
		kini = _mulai_y()
	else:
		kini = awal.duplicate()
	for i in 4:
		seri[i] = PackedVector2Array()
	panen = []


func _mulai_jalan() -> void:
	_siap_lagi()
	_rendah = kini.duplicate()
	_n = 0
	for i in 4:
		seri[i].append(Vector2(0, kini[i]))


func _langkah(dt: float) -> void:
	var h := dt / DETIK_MUSIM
	kini = rk4(kini, h)
	w += h
	for i in 4:
		_rendah[i] = minf(_rendah[i], kini[i])
	_n += 1
	if _n % 6 == 0:
		for i in 4:
			seri[i].append(Vector2(w, kini[i]))
	if int(w + 0.0001) > panen.size():
		panen.append(kini[0])
		sfx("klik")
	if w >= MUSIM - 0.0001:
		_nilai()


func _nilai() -> void:
	var d := [["Padi terendah", "%s%%" % G.angka(_rendah[0])], ["Batas aman", "%d%%" % int(target)], ["Tikus terendah", "%d ekor" % floori(_rendah[1])], ["Ular terendah", "%d ekor" % floori(_rendah[2])], ["Elang terendah", "%d ekor" % floori(_rendah[3])]]
	var racun: bool = g_racun != null and g_racun.idx == 1
	var ekor := " Racunnya ikut membunuh pemangsa yang memakan tikus." if racun else ""
	if _rendah[3] < LANGKA[3]:
		gagal("Elang tinggal kurang dari sepasang, jadi tidak bisa berkembang biak." + ekor, d)
	elif _rendah[2] < LANGKA[2]:
		gagal("Ular menjadi langka." + (ekor if racun else " Pemangsa terlalu banyak untuk makanan yang ada."), d)
	elif _rendah[1] < LANGKA[1]:
		gagal("Tikus hampir habis. Kedengarannya bagus, tapi ular dan elang kehilangan makanannya." + (ekor if racun else " Kurangi pemangsa atau jebakan."), d)
	elif _rendah[0] < target:
		gagal("Padi sempat turun sampai %s%%. Lihat grafik: saat itu tikus paling banyak." % G.angka(_rendah[0]) + ekor, d)
	else:
		berhasil(3 if _rendah[0] >= lerpf(target, terbaik, 0.5) else 2, "Sawah pulih tanpa ada makhluk yang langka. Pak Darsa melambaikan capingnya untuk kalian!", d)


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 330, "pagi")
	G.matahari(c, Vector2(L * 0.86, 90), 30)
	G.gunung(c, L, 300, 190, Color("86a9ba"), 5.0, true)
	G.gunung(c, L, 316, 80, Color("6c9c7c"), 1.0)
	G.tanah(c, L, 300, Color("7a9c4f"))
	G.kelapa(c, Vector2(L * 0.95, 345), 0.75)
	G.kelapa(c, Vector2(40, 338), 0.6, 0.0, -20)
	G.rumah(c, Vector2(L * 0.82, 340), 0.6)
	# petak sawah berair
	for i in 3:
		var y := 340.0 + i * 34.0
		var a := PackedVector2Array([Vector2(-10, y), Vector2(L + 10, y - 6), Vector2(L + 10, y + 29), Vector2(-10, y + 34)])
		G.poligrad(c, a, PackedColorArray([Color("7fb4b0"), Color("8cc2bd"), Color("5b8f86"), Color("548a80")]))
		G.jalur(c, PackedVector2Array([a[3], a[2]]), Color("6b5636"), 7)
		G.jalur(c, PackedVector2Array([a[3] + Vector2(0, -3), a[2] + Vector2(0, -3)]), Color("8fae55"), 3)


func _gambar(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 2, 40)
	var subur: float = clampf(kini[0] / 85.0, 0.0, 1.0)
	var m := fposmod(w, 1.0) if fase == "jalan" else 0.5
	var kol := int(L / 34.0)
	for i in 3:
		for j in kol:
			var hidup: bool = G.acak(i * 40 + j) < 0.12 + subur
			var p := Vector2(18 + j * 34.0 + (i % 2) * 12, 366.0 + i * 34.0)
			G.padi(c, p, 1.05, t, m, subur if hidup else 0.12)
	# satwa
	var k := mini(int(ceilf(kini[1] / 3.0)), 26)
	for i in k:
		var a := G.acak(i * 5 + 2)
		var x := fposmod(a * L + sin(t * (0.5 + a) + i) * 40.0, L - 60.0) + 30.0
		S.gambar(c, "tikus", Vector2(x, 372 + (i % 3) * 33 - absf(sin(t * 6 + i)) * 4), 0.42, t + i)
	for i in mini(int(ceilf(kini[2])), 18):
		var x2 := fposmod(G.acak(i * 7 + 4) * L + t * (8 + i % 4 * 3), L - 40.0) + 20.0
		S.gambar(c, "ular", Vector2(x2, 368 + (i % 3) * 34), 0.55, t + i)
	for i in mini(int(ceilf(kini[3])), 10):
		var f := t * 0.35 + i * 1.7
		S.gambar(c, "elang", Vector2(L * 0.5 + cos(f) * L * (0.25 + 0.03 * i), 170 + sin(f * 1.3) * 60), 0.62, t + i)
	# papan jumlah
	var lb := (L - 32.0) / 4.0
	for i in 4:
		var q := Rect2(16 + i * lb, 14, lb - 8, 44)
		G.kotak(c, q, 10, Color(LATAR, 0.88), W[i], 2)
		G.teks(c, q.position + Vector2(12, 22), NAMA[i].capitalize(), 20, W[i])
		G.teks(c, Vector2(q.end.x - 12, q.position.y + 22), "%d%%" % roundi(kini[0]) if i == 0 else "%d" % roundi(kini[i]), 22, G.PUTIH, 2)
	# grafik
	var s := []
	for i in 4:
		var sk := 1.0 if i < 2 else 4.0
		var a := PackedVector2Array()
		for q in seri[i]:
			a.append(Vector2(q.x, q.y * sk))
		s.append({"warna": W[i], "titik": a})
	G.grafik(c, Rect2(12, 446, L - 24, 202), {"judul": "Padi (%) dan tikus; ular & elang dikali 4", "x_label": "musim ke-", "x_maks": MUSIM, "bagi_x": 8, "y_maks": 100, "bagi_y": 2, "seri": s, "target": [target, "batas aman padi %d%%" % int(target)]})


func _konsep() -> String:
	return "Padi dimakan tikus, tikus dimakan ular, ular dan tikus dimakan elang:\n[color=#f2b33d]padi (produsen), tikus (konsumen I), ular (konsumen II), elang (konsumen puncak)[/color]\nJumlah tikus naik saat padi berlimpah, lalu ular ikut naik karena makanannya banyak. Setelah tikus menurun, ular pun berkurang. Naik-turun yang saling mengejar itulah tanda keseimbangan. Kalau satu mata rantai hilang, akibatnya menjalar ke semuanya.\nRacun tikus sering ikut membunuh pemangsa lewat bangkai tikus yang mereka makan, jadi hama justru bisa kembali lebih banyak.\n[color=#a9c0c6]Penyederhanaan: hanya 4 makhluk, tanpa cuaca dan penyakit; padi dianggap terus tumbuh (persamaan mangsa-pemangsa).[/color]"


func _cek() -> Array:
	return [
		{"q": "Semua ular di sawah ditangkap warga. Apa yang paling mungkin terjadi lebih dulu?", "pilihan": ["Tikus bertambah, lalu padi berkurang", "Padi bertambah karena sawah lebih aman", "Elang bertambah karena tidak ada saingan"], "benar": 0, "jelas": "Pemangsa tikus berkurang, jadi tikus berkembang lebih cepat dan memakan lebih banyak padi."},
		{"q": "Kenapa melepas ular sebanyak-banyaknya bukan pilihan terbaik?", "pilihan": ["Tikus cepat habis, lalu ular kelaparan", "Ular akan memakan padi", "Ular berubah menjadi produsen"], "benar": 0, "jelas": "Jumlah pemangsa dibatasi oleh jumlah mangsanya. Ekosistem butuh seimbang, bukan sebanyak-banyaknya."}]


func _isi_benar() -> void:
	g_ular.isi(kunci.u)
	g_jebak.isi(kunci.j)
	if g_elang != null:
		g_elang.isi(kunci.e)
	if g_racun != null:
		g_racun.isi(0)


func _isi_salah() -> void:
	g_ular.isi(0)
	g_jebak.isi(0)
	if g_elang != null:
		g_elang.isi(0)
	if g_racun != null:
		g_racun.isi(1)
