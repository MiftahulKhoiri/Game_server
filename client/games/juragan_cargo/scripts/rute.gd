extends RefCounted
## Rute terpendek di jaringan jalan (satu jalan melingkar + cabang buntu): ruas-ruas, sisa jarak, garis untuk peta, dan
## petunjuk belok. Dihitung ulang terus dari posisi sekarang; arah memutar hanya berganti bila arah lain jelas lebih pendek.

var jalan: Array = []              # Jalur: [utama, cabang 1, ...]
var nama_jalan: Array = []
var ruas: Array = []               # [[indeks jalan, s awal, s akhir, arah], ...]
var arah := 0                      # arah tempuh ruas pertama (+1 searah s), 0 = belum ada rute
var jarak := 0.0
var id := ""
var hitung_ulang := 0              # berapa kali arah berganti (salah jalan)
var simpul: Array = []             # jaringan bersimpul banyak (kota): [[[jalan, s], ...], ...]; kosong = jalan memutar + cabang buntu
var _putar := 0                    # arah memutar di jalan utama


func atur(dunia) -> void:
	jalan = dunia.jalan
	nama_jalan = [dunia.info.get("nama_utama", "")]
	simpul = dunia.info.get("simpul", [])
	for c: Dictionary in dunia.info.get("cabang", []):
		nama_jalan.append(c.nama)


## t: data tempat {s, jalan, sisi, pos, arah, uk}; pos: hasil dunia.cari_jalan(). false bila tidak ada tujuan.
func perbarui(idt: String, t: Dictionary, pos: Array) -> bool:
	ruas = []
	if idt == "" or t.is_empty():
		id = ""
		arah = 0
		_putar = 0
		return false
	var dj: int = pos[0]
	var ds: float = pos[1]
	var kj: int = t.jalan
	var ks: float = t.s
	var baru := idt != id
	if baru:
		id = idt
		hitung_ulang = 0
		_putar = 0
	if not simpul.is_empty():
		var lama := arah if not baru else 0
		var jl: int = _j_lalu
		_cari(dj, ds, kj, ks, lama if jl == dj else 0)
		if not ruas.is_empty():
			if lama != 0 and jl == dj and ruas[0][3] != lama:
				hitung_ulang += 1
			_j_lalu = dj
	elif dj == kj and dj > 0:
		_tambah(dj, ds, ks)
	else:
		var m0: float = jalan[dj].simpang if dj > 0 else ds
		var m1: float = jalan[kj].simpang if kj > 0 else ks
		if dj > 0:
			_tambah(dj, ds, 0.0)
		var d: float = jalan[0].beda(m0, m1)
		var pendek := 1 if d >= 0.0 else -1
		var lain: float = jalan[0].panjang - absf(d)
		if _putar == 0:
			_putar = pendek
		elif pendek != _putar and (absf(d) < 60.0 or lain - absf(d) > 80.0):
			_putar = pendek
			hitung_ulang += 1
		var p: float = absf(d) if pendek == _putar else lain
		if p > 0.5 or kj == 0:
			ruas.append([0, m0, m0 + p * _putar, _putar])
		if kj > 0:
			_tambah(kj, 0.0, ks)
	jarak = 0.0
	for r in ruas:
		jarak += absf(r[2] - r[1])
	arah = ruas[0][3] if not ruas.is_empty() else 1
	return true


var _j_lalu := -1


## Dijkstra di jaringan simpul; berbalik arah diberi biaya supaya rute tidak bolak-balik.
func _cari(dj: int, ds: float, kj: int, ks: float, lama: int) -> void:
	var di: Dictionary = {}             # jalan -> [[s, simpul], ...]
	for i in simpul.size():
		for q: Array in simpul[i]:
			var n := int(q[0])
			if not di.has(n):
				di[n] = []
			di[n].append([float(q[1]), i])
	for q in [[dj, ds, -1], [kj, ks, -2]]:
		if not di.has(q[0]):
			di[q[0]] = []
		di[q[0]].append([q[1], q[2]])
	var tepi: Dictionary = {}           # simpul -> [[simpul tujuan, jalan, s awal, arah, panjang], ...]
	for n: int in di:
		var l: Array = di[n]
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var m := l.size()
		for i in m if jalan[n].tutup and m > 1 else m - 1:
			var a: Array = l[i]
			var b: Array = l[(i + 1) % m]
			var p: float = b[0] - a[0] if i + 1 < m else jalan[n].panjang - a[0] + b[0]
			for e in [[a, b, 1], [b, a, -1]]:
				if not tepi.has(e[0][1]):
					tepi[e[0][1]] = []
				tepi[e[0][1]].append([e[1][1], n, e[0][0], e[2], p])
	var jr := {-1: 0.0}
	var asal := {}
	var buka := [-1]
	while not buka.is_empty():
		var k := 0
		for i in buka.size():
			if jr[buka[i]] < jr[buka[k]]:
				k = i
		var u: int = buka[k]
		buka.remove_at(k)
		if u == -2:
			break
		for e: Array in tepi.get(u, []):
			var b: float = jr[u] + e[4] + (70.0 if u == -1 and lama != 0 and e[3] != lama else 0.0)
			if not jr.has(e[0]) or b < jr[e[0]] - 0.001:
				jr[e[0]] = b
				asal[e[0]] = [u, e]
				if not e[0] in buka:
					buka.append(e[0])
	var o := []
	var v := -2
	while asal.has(v) and v != -1:
		o.push_front(asal[v][1])
		v = asal[v][0]
	for e: Array in o:
		if not ruas.is_empty() and ruas[-1][0] == e[1] and ruas[-1][3] == e[3]:
			ruas[-1][2] += e[4] * e[3]
		elif e[4] > 0.01:
			ruas.append([e[1], e[2], e[2] + e[4] * e[3], e[3]])


func _tambah(j: int, a: float, b: float) -> void:
	ruas.append([j, a, b, 1 if b >= a else -1])


## Batas waktu santai rute ini (detik), dasar kolom "waktu" di misi.json: jalan utama 30 km/jam, cabang desa 20 km/jam,
## jalan kota 25 km/jam, tiap lampu lalu lintas 20 detik, keluar dan parkir 45 detik, lalu dilonggarkan 40%.
func waktu_santai(info: Dictionary) -> float:
	var t := 45.0 + 20.0 * lampu_dilewati(info)
	for r: Array in ruas:
		t += absf(r[2] - r[1]) / (25.0 / 3.6 if not simpul.is_empty() else (30.0 / 3.6 if r[0] == 0 else 20.0 / 3.6))
	return ceilf(t * 1.4 / 10.0) * 10.0


func lampu_dilewati(info: Dictionary) -> int:
	var n := 0
	for l: Dictionary in info.get("lampu_lalin", []):
		var kena := false
		for r: Array in ruas:
			for i in 2:
				if int(l.j[i]) == int(r[0]):
					for p in [-1, 0, 1]:
						var s: float = float(l.s[i]) + p * jalan[r[0]].panjang
						kena = kena or (s > minf(r[1], r[2]) - 1.0 and s < maxf(r[1], r[2]) + 1.0)
		n += 1 if kena else 0
	return n


## Titik di sepanjang rute, tiap `langkah` meter. geser = jarak ke kiri dari garis tengah.
func titik(langkah := 4.0, geser := 0.0, maks := 1e9) -> PackedVector3Array:
	var P := 10.0 if simpul.is_empty() else 12.0              # belokan simpang dibuat melengkung mulai 10 m sebelum sampai 10 m sesudahnya
	var o := PackedVector3Array()
	var total := 0.0
	var loncat := 0.0
	for i in ruas.size():
		var r: Array = ruas[i]
		var j = jalan[r[0]]
		var pj := absf(r[2] - r[1])
		var x := 0.0 if i == 0 else minf(maxf(P, loncat), pj)
		loncat = 0.0
		var akhir := pj - (P if i + 1 < ruas.size() else 0.0)
		while x < akhir:
			if total + x > maks:
				return o
			o.append(_lajur(j, r[1] + x * r[3], r[3], geser))
			x += langkah
		if i + 1 < ruas.size():
			var n: Array = ruas[i + 1]
			var a := _lajur(j, r[1] + maxf(akhir, 0.0) * r[3], r[3], geser)
			var c := _lajur(jalan[n[0]], n[1] + minf(P, absf(n[2] - n[1])) * n[3], n[3], geser)
			var bd := _di_bundaran(j, r[2])
			if bd and pj > 14.0 and absf(n[2] - n[1]) > 14.0:      # keliling bundaran searah jarum jam
				var pb: Vector3 = j.di(r[2])
				while o.size() > 1 and o[-1].distance_to(pb) < 15.2:
					o.remove_at(o.size() - 1)
				var masuk: Vector3 = _lajur(j, r[2] - 13.0 * r[3], r[3], maxf(geser, 0.01)) - pb
				var luar: Vector3 = _lajur(jalan[n[0]], n[1] + 13.0 * n[3], n[3], maxf(geser, 0.01)) - pb
				var a0 := atan2(masuk.z, masuk.x)
				var a1 := atan2(luar.z, luar.x)
				while a1 < a0:
					a1 += TAU
				var nb := maxi(3, int((a1 - a0) * 14.6 / langkah))
				for q in nb + 1:
					var u: float = lerpf(a0, a1, float(q) / nb)
					o.append(pb + Vector3(cos(u), 0, sin(u)) * 14.6)
				total += pj
				loncat = 14.0
				continue
			var ta: Vector3 = j.arah(r[1] + maxf(akhir, 0.0) * r[3]) * float(r[3])
			var tc: Vector3 = jalan[n[0]].arah(n[1] + P * n[3]) * float(n[3])
			# titik potong dua garis lajur = puncak lengkung
			var d := ta.x * tc.z - ta.z * tc.x
			var b := (a + c) * 0.5
			if absf(d) > 0.2:
				var u := clampf(((c.x - a.x) * tc.z - (c.z - a.z) * tc.x) / d, 2.0, 16.0)
				b = a + ta * u
			var m := maxi(3, int(20.0 / langkah))
			for q in m:
				var f := float(q) / m
				o.append(a.lerp(b, f).lerp(b.lerp(c, f), f))
		total += pj
	if not ruas.is_empty() and o.is_empty():
		o.append(jalan[ruas[-1][0]].di(ruas[-1][2]))
	if simpul.is_empty():
		return o
	var rapat := PackedVector3Array()      # celah di sambungan simpang/bundaran diisi supaya garisnya menerus
	for i in o.size():
		if i > 0:
			var m := int(o[i].distance_to(o[i - 1]) / (langkah * 1.2))
			for q in range(1, m + 1):
				rapat.append(o[i - 1].lerp(o[i], float(q) / (m + 1)))
		rapat.append(o[i])
	return rapat


func _dekat_bundaran(j, s: float) -> bool:
	for b: float in j.bundar:
		if absf(j.beda(s, b)) < 26.0:
			return true
	return false


func _di_bundaran(j, s: float) -> bool:
	for b: float in j.bundar:
		if absf(j.beda(s, b)) < 1.5:
			return true
	return false


func _lajur(j, s: float, ar: int, geser: float) -> Vector3:
	if geser == 0.0 and simpul.is_empty():
		return j.di(s)
	return j.di(s) if geser == 0.0 and not _dekat_bundaran(j, s) else j.lajur(s, ar, minf(geser, j.lebar * 0.25))


## Garis (x,z) untuk peta: mengikuti jalan sampai depan lapak lalu masuk ke lapak.
func garis(t: Dictionary) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p in titik(6.0):
		o.append(Vector2(p.x, p.z))
	if arah != 0:
		var q: Vector3 = jalan[int(t.jalan)].di(t.s)
		o.append(Vector2(q.x, q.z))
		o.append(Vector2(t.pos[0], t.pos[2]))
	return o


## Petunjuk terdekat: {teks, sudut} — sudut untuk ikon panah (negatif = kiri).
func petunjuk(t: Dictionary, hidung: Vector3) -> Dictionary:
	if arah == 0 or ruas.is_empty():
		return {"teks": "", "sudut": 0.0}
	var r: Array = ruas[0]
	var j = jalan[r[0]]
	var s0: float = r[1]
	var maju: Vector3 = j.arah(s0) * float(arah)
	var sisa := absf(r[2] - r[1])
	if jarak > 18.0 and sisa > 12.0 and hidung.dot(maju) < -0.35:
		return {"teks": "Putar balik", "sudut": PI}
	if ruas.size() > 1 and sisa < 150.0 and _di_bundaran(j, r[2]):
		var n: Array = ruas[1]
		return {"teks": "Bundaran, ambil arah %s" % nama_jalan[n[0]] + ("" if sisa < 16.0 else " %d m" % _bulat(sisa)), "sudut": -0.7}
	if ruas.size() > 1 and sisa < 150.0:      # simpang berikutnya
		var n: Array = ruas[1]
		var a: Vector3 = j.arah(r[2]) * float(r[3])
		var b: Vector3 = jalan[n[0]].arah(n[1] + 6.0 * n[3]) * float(n[3])
		var kn := a.x * b.z - a.z * b.x
		var k := "kanan" if kn > 0.0 else "kiri"
		var ke: String = " ke " + str(nama_jalan[n[0]]) if nama_jalan[n[0]] != "" else ""
		return {"teks": ("Belok %s%s" % [k, ke]) + ("" if sisa < 16.0 else " %d m" % _bulat(sisa)), "sudut": PI * 0.5 * signf(kn)}
	if ruas.size() == 1:
		# lapak di kanan (+1) atau kiri (-1) menurut arah tempuh
		var sisi := float(t.sisi) * arah
		var kata := "kanan" if sisi > 0.0 else "kiri"
		if jarak < 14.0:
			return {"teks": "Sampai, parkir di %s" % kata, "sudut": PI * 0.5 * sisi}
		if jarak < 130.0:
			return {"teks": "Tujuan di %s %d m" % [kata, _bulat(jarak)], "sudut": PI * 0.5 * sisi}
	for d in range(12, int(minf(120.0, sisa)), 8):       # tikungan tajam berikutnya
		if j.lengkung(s0 + d * arah - (12.0 if arah < 0 else 0.0), 12.0) > 0.030:
			var a: Vector3 = j.arah(s0 + d * arah) * float(arah)
			var b: Vector3 = j.arah(s0 + (d + 14.0) * arah) * float(arah)
			var kr: float = signf(a.x * b.z - a.z * b.x)
			return {"teks": "Tikungan %s %d m" % ["kanan" if kr > 0 else "kiri", _bulat(d)], "sudut": 0.9 * kr}
	return {"teks": "Lurus ikuti jalan", "sudut": 0.0}


static func _bulat(m: float) -> int:
	return maxi(10, int(round(m / 10.0)) * 10)
