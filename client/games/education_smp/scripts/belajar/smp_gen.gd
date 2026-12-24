extends RefCounted
## Pembuat soal hitungan SMP. Semua kunci jawaban DIHITUNG; dipakai saat soal bank untuk topik itu kurang.
## Spesifikasi: topics[].gen["<kelas>"] bila ada, atau BAWAAN di bawah (per topik).

const BAWAAN := {
	"bilangan_bulat": {"7": ["tambah_negatif", "kurang_negatif", "kali_negatif", "campuran"]},
	"rasio": {"7": ["senilai", "skala"]},
	"aljabar": {"7": ["substitusi"]},
	"bilangan_berpangkat": {"8": ["pangkat", "kali_pangkat"]},
	"pythagoras": {"8": ["sisi_miring", "sisi_siku"]},
	"plsv": {"8": ["plsv"]},
	"garis_lurus": {"8": ["gradien", "nilai_y"]},
	"statistika": {"8": ["rata", "median"]},
	"spldv": {"9": ["spldv"]},
	"bangun_ruang": {"9": ["volume_tabung", "volume_balok"]},
	"peluang": {"9": ["peluang_bola", "harapan"]},
	"usaha_energi": {"8": ["usaha"]},
	"tekanan": {"9": ["tekanan"]},
	"listrik_magnet": {"9": ["ohm", "kwh"]},
}
const TRIPEL := [[3, 4, 5], [6, 8, 10], [5, 12, 13], [8, 15, 17], [9, 12, 15], [12, 16, 20], [7, 24, 25]]


static func make(kind: String, topic: String, grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var q: Dictionary = {}
	var sulit := 1
	match kind:
		"tambah_negatif":
			var x := rng.randi_range(-40, 20)
			var y := rng.randi_range(-30, 30)
			q = _a("%d + %s = …" % [x, _paren(y)], x + y, "Mulai dari %d pada garis bilangan, lalu %s %d langkah. Hasilnya %d." % [x, "maju" if y >= 0 else "mundur", absi(y), x + y])
		"kurang_negatif":
			var x := rng.randi_range(-30, 30)
			var y := rng.randi_range(-25, -2)
			q = _a("%d − %s = …" % [x, _paren(y)], x - y, "Mengurangi sama dengan menambah lawannya: %d + %d = %d." % [x, -y, x - y])
		"kali_negatif":
			var x := rng.randi_range(-12, -2)
			var y := rng.randi_range(-9, 12)
			if y == 0:
				y = 3
			q = _a("%d × %s = …" % [x, _paren(y)], x * y, "Tanda %s menghasilkan bilangan %s, jadi hasilnya %d." % ["sama" if y < 0 else "berbeda", "positif" if y < 0 else "negatif", x * y])
		"campuran":
			var x := rng.randi_range(2, 20)
			var y := rng.randi_range(-9, -2)
			var z := rng.randi_range(2, 9)
			sulit = 2
			q = _a("%d + %s × %d = …" % [x, _paren(y), z], x + y * z, "Perkalian lebih dulu: %s × %d = %d. Lalu %d + %s = %d." % [_paren(y), z, y * z, x, _paren(y * z), x + y * z])
		"senilai":
			var porsi := rng.randi_range(2, 6)
			var per := rng.randi_range(4, 18) * 5
			var mau := porsi * rng.randi_range(2, 5) + rng.randi_range(1, porsi - 1)
			sulit = 2
			q = _a("Resep untuk %d porsi memakai %d gram tepung. Berapa gram tepung untuk %d porsi?" % [porsi, per * porsi, mau], per * mau,
				"Satu porsi: %d : %d = %d gram. Untuk %d porsi: %d × %d = %d gram." % [per * porsi, porsi, per, mau, mau, per, per * mau], "gram")
		"skala":
			var sk: int = [10000, 20000, 25000, 50000][rng.randi_range(0, 3)]
			var cm := rng.randi_range(2, 12)
			sulit = 2
			q = _a("Pada peta berskala 1 : %s, jarak dua desa %d cm. Berapa meter jarak sebenarnya?" % [_n(sk), cm], cm * sk / 100,
				"%d cm × %s = %s cm = %s m." % [cm, _n(sk), _n(cm * sk), _n(cm * sk / 100)], "m")
		"substitusi":
			var a := rng.randi_range(2, 7)
			var b := rng.randi_range(-9, 9)
			var x := rng.randi_range(-4, 8)
			q = _a("Jika x = %d, berapa nilai %dx %s %d?" % [x, a, "+" if b >= 0 else "−", absi(b)], a * x + b,
				"Ganti x dengan %d: %d × %s = %d, lalu %s %d = %d." % [x, a, _paren(x), a * x, "ditambah" if b >= 0 else "dikurangi", absi(b), a * x + b])
		"pangkat":
			var a := rng.randi_range(2, 6)
			var n := rng.randi_range(2, 4)
			q = _a("%d%s = …" % [a, _sup(n)], int(pow(a, n)), "%s = %d." % [" × ".join(PackedStringArray(range(n).map(func(_i): return str(a)))), int(pow(a, n))])
		"kali_pangkat":
			var a := rng.randi_range(2, 5)
			var m := rng.randi_range(2, 6)
			var n := rng.randi_range(2, 6)
			sulit = 2
			q = _a("%d%s × %d%s sama dengan %d pangkat berapa?" % [a, _sup(m), a, _sup(n), a], m + n, "Bilangan pokoknya sama, jadi pangkatnya dijumlahkan: %d + %d = %d." % [m, n, m + n])
		"sisi_miring", "sisi_siku":
			var t: Array = TRIPEL[rng.randi_range(0, TRIPEL.size() - 1)]
			if kind == "sisi_miring":
				q = _a("Segitiga siku-siku punya sisi siku-siku %d m dan %d m. Berapa meter sisi miringnya?" % [t[0], t[1]], t[2],
					"c² = %d² + %d² = %d, jadi c = %d m." % [t[0], t[1], int(t[2]) * int(t[2]), t[2]], "m")
			else:
				sulit = 2
				q = _a("Kabel sepanjang %d m ditarik dari puncak tiang ke tanah, %d m dari kaki tiang. Berapa meter tinggi tiangnya?" % [t[2], t[0]], t[1],
					"t² = %d² − %d² = %d, jadi t = %d m." % [t[2], t[0], int(t[1]) * int(t[1]), t[1]], "m")
		"plsv":
			var a := rng.randi_range(2, 8)
			var x := rng.randi_range(-6, 12)
			var b := rng.randi_range(-15, 20)
			q = _a("Tentukan x bila %dx %s %d = %d." % [a, "+" if b >= 0 else "−", absi(b), a * x + b], x,
				"%dx = %d, lalu kedua ruas dibagi %d: x = %d." % [a, a * x, a, x])
		"gradien":
			var m := rng.randi_range(-4, 5)
			if m == 0:
				m = 2
			var dx := rng.randi_range(1, 4)
			var x1 := rng.randi_range(-3, 4)
			var y1 := rng.randi_range(-4, 5)
			sulit = 2
			q = _a("Garis melalui titik (%d, %d) dan (%d, %d). Berapa gradiennya?" % [x1, y1, x1 + dx, y1 + m * dx], m,
				"m = selisih y : selisih x = %d : %d = %d." % [m * dx, dx, m])
		"nilai_y":
			var m := rng.randi_range(2, 5) * (1 if rng.randf() < 0.6 else -1)
			var c := rng.randi_range(-6, 8)
			var x := rng.randi_range(1, 7)
			q = _a("Garis y = %dx %s %d. Berapa y saat x = %d?" % [m, "+" if c >= 0 else "−", absi(c), x], m * x + c,
				"y = %s × %d %s %d = %d." % [_paren(m), x, "+" if c >= 0 else "−", absi(c), m * x + c])
		"rata":
			var n := rng.randi_range(4, 5)
			var arr := _acak(rng, 4, 20, n)
			var s := 0
			for v in arr:
				s += int(v)
			var kurang := (n - s % n) % n
			arr[0] = int(arr[0]) + kurang
			s += kurang
			q = _a("Hasil tangkapan (kg): %s. Berapa rata-ratanya?" % _gabung(arr), s / n, "Jumlahnya %d, dibagi %d data = %d kg." % [s, n, s / n], "kg")
		"median":
			var arr := _acak(rng, 3, 30, 5)
			var u := arr.duplicate()
			u.sort()
			q = _a("Tentukan median data: %s." % _gabung(arr), u[2], "Diurutkan: %s. Data tengahnya %d." % [_gabung(u), u[2]])
		"spldv":
			var x := rng.randi_range(2, 9)
			var y := rng.randi_range(2, 9)
			sulit = 3
			q = _a("x + y = %d dan 2x + y = %d. Berapa nilai x?" % [x + y, 2 * x + y], x,
				"Kurangkan persamaan pertama dari yang kedua: x = %d − %d = %d." % [2 * x + y, x + y, x])
		"volume_tabung":
			var r: int = [7, 14, 21][rng.randi_range(0, 2)]
			var t := rng.randi_range(5, 20)
			sulit = 2
			q = _a("Tabung berjari-jari %d cm dan tinggi %d cm. Berapa volumenya? (π = 22/7)" % [r, t], 22 * r * r / 7 * t,
				"V = 22/7 × %d × %d × %d = %s cm³." % [r, r, t, _n(22 * r * r / 7 * t)], "cm³")
		"volume_balok":
			var a := rng.randi_range(4, 15)
			var b := rng.randi_range(4, 12)
			var c := rng.randi_range(3, 10)
			q = _a("Kotak kemasan berukuran %d cm × %d cm × %d cm. Berapa volumenya?" % [a, b, c], a * b * c, "V = p × l × t = %s cm³." % _n(a * b * c), "cm³")
		"peluang_bola":
			var m := rng.randi_range(2, 8)
			q = _a("Sebuah kotak berisi %d kelereng merah dan %d biru. Berapa persen peluang terambil merah?" % [m, 10 - m], m * 10, "Peluang = %d/10 = %d%%." % [m, m * 10], "%")
		"harapan":
			var n := rng.randi_range(3, 20) * 6
			sulit = 2
			q = _a("Dadu dilempar %d kali. Berapa frekuensi harapan munculnya mata 4?" % n, n / 6, "Frekuensi harapan = 1/6 × %d = %d kali." % [n, n / 6], "kali")
		"usaha":
			var f := rng.randi_range(2, 20) * 10
			var s := rng.randi_range(2, 15)
			q = _a("Gerobak didorong dengan gaya %d N sejauh %d m searah gaya. Berapa usahanya?" % [f, s], f * s, "W = F × s = %d × %d = %s J." % [f, s, _n(f * s)], "J")
		"tekanan":
			var p := rng.randi_range(2, 30) * 50
			var a := rng.randi_range(2, 6)
			q = _a("Gaya %s N menekan tegak lurus bidang seluas %d m². Berapa tekanannya?" % [_n(p * a), a], p, "p = F : A = %s : %d = %s Pa." % [_n(p * a), a, _n(p)], "Pa")
		"ohm":
			var i := rng.randi_range(2, 6)
			var r := rng.randi_range(2, 20)
			q = _a("Arus %d A mengalir melalui hambatan %d Ω. Berapa tegangannya?" % [i, r], i * r, "V = I × R = %d × %d = %d V." % [i, r, i * r], "V")
		"kwh":
			var w := rng.randi_range(1, 10) * 100
			var j := rng.randi_range(2, 10)
			sulit = 2
			q = _a("Alat %s W dipakai %d jam sehari selama 30 hari. Berapa kWh energinya?" % [_n(w), j], w * j * 30 / 1000,
				"E = %s W × %d jam × 30 = %s Wh = %d kWh." % [_n(w), j, _n(w * j * 30), w * j * 30 / 1000], "kWh")
		_:
			return {}
	q["topic"] = topic
	q["grade"] = grade
	q["generated"] = true
	q["id"] = "gen-%s-%d-%s" % [topic, grade, str(q.q).md5_text().substr(0, 8)]
	q["difficulty"] = sulit
	q["points"] = 10 * sulit
	return q


static func _a(teks: String, jawab, jelas: String, satuan := "") -> Dictionary:
	return {"type": "angka", "q": teks, "answer": jawab, "tolerance": 0, "unit": satuan, "explain": jelas}


static func _acak(rng: RandomNumberGenerator, lo: int, hi: int, n: int) -> Array:
	var out: Array = []
	while out.size() < n:
		var v := rng.randi_range(lo, hi)
		if not out.has(v):
			out.append(v)
	return out


static func _gabung(arr: Array) -> String:
	return ", ".join(PackedStringArray(arr.map(func(x): return str(x))))


static func _paren(v: int) -> String:
	return "(%d)" % v if v < 0 else str(v)


static func _sup(n: int) -> String:
	return ["⁰", "¹", "²", "³", "⁴", "⁵", "⁶", "⁷", "⁸", "⁹"][n]


## Angka dengan titik ribuan, koma desimal (gaya Indonesia).
static func angka(v: float) -> String:
	if is_equal_approx(v, round(v)):
		return _n(int(round(v)))
	var bagi := ("%.3f" % absf(v)).rstrip("0").split(".")
	return ("-" if v < 0 else "") + _n(int(bagi[0])) + "," + bagi[1]


static func _n(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if v < 0 else "") + s + out


## Selisih bila lupa menyimpan pada penjumlahan bersusun (0 bila tanpa simpanan). Dipakai pengenal jenis kesalahan.
static func _carry(x: int, y: int) -> int:
	var a := absi(x)
	var b := absi(y)
	var wrong := 0
	var place := 1
	while a >= 10 or b >= 10:
		wrong += ((a % 10 + b % 10) % 10) * place
		a /= 10
		b /= 10
		place *= 10
	return absi(x) + absi(y) - (wrong + (a + b) * place)


## Selisih bila tiap kolom dihitung "angka besar dikurangi angka kecil" (0 bila tidak perlu meminjam).
static func _borrow(x: int, y: int) -> int:
	if x < 0 or y < 0 or y > x:
		return 0
	var wrong := 0
	var place := 1
	var a := x
	var b := y
	while a > 0 or b > 0:
		wrong += absi(a % 10 - b % 10) * place
		a /= 10
		b /= 10
		place *= 10
	return wrong - (x - y)
