extends RefCounted
## Hitungan murni proyek PROYEK-B (tanpa tampilan) supaya bisa diuji terpisah.

const G := 10.0  # m/s², pembulatan yang biasa dipakai di SMP

# ---------------------------------------------------------------- PASAR
## Setiap pembeli punya harga tertinggi yang rela ia bayar. Pembeli ke-i: maks - i*turun.
## Jadi banyaknya pembeli pada harga P membentuk kurva permintaan lurus yang menurun.
static func pasar_pembeli(maks: int, turun: int, banyak: int) -> Array[int]:
	var a: Array[int] = []
	for i in banyak:
		var h := maks - i * turun
		if h > 0:
			a.append(h)
	return a


static func pasar_permintaan(harga: int, maks: int, turun: int, banyak: int) -> int:
	var n := 0
	for h in pasar_pembeli(maks, turun, banyak):
		if h >= harga:
			n += 1
	return n


## hasil: {terjual, minta, sisa, modal, pendapatan, laba, persen}
static func pasar_hari(harga: int, stok: int, h: Dictionary) -> Dictionary:
	var minta := pasar_permintaan(harga, h.maks, h.turun, h.banyak)
	var jual := mini(minta, stok)
	var modal: int = stok * int(h.modal) + int(h.sewa)
	var masuk := jual * harga
	var laba := masuk - modal
	return {"terjual": jual, "minta": minta, "sisa": stok - jual, "modal": modal, "pendapatan": masuk,
		"laba": laba, "persen": (100.0 * laba / modal) if modal > 0 else 0.0}


static func pasar_terbaik(h: Dictionary) -> Dictionary:
	var best := {"laba": -999999999}
	var p: int = h.langkah
	while p <= int(h.maks):
		var q := mini(pasar_permintaan(p, h.maks, h.turun, h.banyak), int(h.stok_maks))
		var r := pasar_hari(p, q, h)
		if int(r.laba) > int(best.laba):
			best = r
			best["harga"] = p
			best["stok"] = q
		p += int(h.langkah)
	return best


# ---------------------------------------------------------------- CAMPURAN
## zat: sifat tiap bahan. jenis: padat | cair.
const ZAT := {
	"pasir": {"nama": "pasir", "jenis": "padat", "larut": false, "magnet": false, "kasar": false, "warna": Color("c9a26b")},
	"kerikil": {"nama": "kerikil", "jenis": "padat", "larut": false, "magnet": false, "kasar": true, "warna": Color("7f8793")},
	"garam": {"nama": "garam", "jenis": "padat", "larut": true, "magnet": false, "kasar": false, "warna": Color("ffffff")},
	"besi": {"nama": "serbuk besi", "jenis": "padat", "larut": false, "magnet": true, "kasar": false, "warna": Color("4a4f5c")},
	"air": {"nama": "air", "jenis": "cair", "didih": 100, "warna": Color("5fb4e8")},
	"minyak": {"nama": "minyak", "jenis": "cair", "didih": 300, "warna": Color("f0c63c")},
}
const ALAT := {
	"magnet": "Magnet", "ayakan": "Ayakan", "air": "Beri air", "saring": "Saringan",
	"corong": "Corong", "uapkan": "Uapkan", "suling": "Suling",
}


static func _cair(isi: Array) -> bool:
	for z in isi:
		if ZAT[z].jenis == "cair":
			return true
	return false


## Terapkan satu alat ke wadah utama. -> {isi: sisa di wadah utama, keluar: zat yang terpisah, ok, pesan}
static func campuran_alat(isi: Array, alat: String) -> Dictionary:
	var sisa := isi.duplicate()
	var keluar: Array = []
	var ok := true
	var pesan := ""
	match alat:
		"magnet":
			for z in isi:
				if ZAT[z].get("magnet", false):
					keluar.append(z)
			pesan = "Serbuk besi menempel pada magnet." if keluar else "Tidak ada bahan yang tertarik magnet."
			ok = not keluar.is_empty()
		"ayakan":
			if _cair(isi):
				ok = false
				pesan = "Campuran basah menyumbat ayakan. Ayakan untuk bahan kering."
			else:
				for z in isi:
					if ZAT[z].get("kasar", false):
						keluar.append(z)
				ok = not keluar.is_empty() and keluar.size() < isi.size()
				pesan = "Butiran besar tertahan, butiran halus lolos." if ok else "Ukuran butirnya mirip, jadi tidak terpisah."
				if not ok:
					keluar = []
		"air":
			if "air" in isi:
				ok = false
				pesan = "Sudah ada air di wadah."
			else:
				sisa.append("air")
				pesan = "Garam larut, bahan lain tidak." if "garam" in isi else "Air bercampur, tetapi tidak ada yang larut."
		"saring":
			if not _cair(isi):
				ok = false
				pesan = "Penyaringan butuh cairan yang membawa zat terlarut lewat kertas saring."
			else:
				for z in isi:
					if ZAT[z].jenis == "padat" and not (ZAT[z].larut and "air" in isi):
						keluar.append(z)
				ok = not keluar.is_empty()
				pesan = "Padatan tak larut tertahan, larutan lolos." if ok else "Semuanya lolos kertas saring. Zat terlarut tidak bisa disaring."
		"corong":
			if "minyak" in isi and "air" in isi:
				var padat := false
				for z in isi:
					if ZAT[z].jenis == "padat" and not ZAT[z].larut:
						padat = true
				if padat:
					ok = false
					pesan = "Butiran padat menyumbat keran corong. Singkirkan padatan dulu."
				else:
					keluar = ["minyak"]
					pesan = "Minyak mengapung di atas air karena massa jenisnya lebih kecil."
			else:
				ok = false
				pesan = "Corong pisah hanya untuk dua cairan yang tidak bercampur."
		"uapkan":
			if not _cair(isi):
				ok = false
				pesan = "Tidak ada cairan untuk diuapkan."
			elif "minyak" in isi:
				ok = false
				pesan = "Minyak tidak menguap pada suhu air mendidih. Pisahkan minyaknya dulu."
			else:
				sisa = []
				for z in isi:
					if ZAT[z].jenis == "padat":
						sisa.append(z)
				pesan = "Cairannya menguap ke udara dan hilang. Yang tertinggal hanya padatan."
				return {"isi": sisa, "keluar": [], "hilang": true, "ok": true, "pesan": pesan}
		"suling":
			var cair: Array = []
			for z in isi:
				if ZAT[z].jenis == "cair":
					cair.append(z)
			var padat := false
			for z in isi:
				if ZAT[z].jenis == "padat" and not ZAT[z].larut:
					padat = true
			if cair.is_empty():
				ok = false
				pesan = "Tidak ada cairan untuk disuling."
			elif padat:
				ok = false
				pesan = "Padatan tak larut membuat labu suling berkerak. Saring dulu."
			elif cair.size() == 1 and isi.size() == 1:
				ok = false
				pesan = "Isinya tinggal satu zat. Sudah murni."
			elif "minyak" in cair:
				ok = false
				pesan = "Minyak dan air cukup dipisahkan dengan corong pisah."
			else:
				cair.sort_custom(func(a, b): return ZAT[a].didih < ZAT[b].didih)
				keluar = [cair[0]]
				pesan = "%s mendidih pada %d °C, uapnya diembunkan lalu ditampung." % [str(ZAT[cair[0]].nama).capitalize(), ZAT[cair[0]].didih]
	for z in keluar:
		sisa.erase(z)
	return {"isi": sisa, "keluar": keluar, "hilang": false, "ok": ok, "pesan": pesan}


## -> {wadah: [[zat..]..] (termasuk sisa terakhir), langkah: [...]}
static func campuran_jalankan(awal: Array, urutan: Array) -> Dictionary:
	var isi := awal.duplicate()
	var wadah: Array = []
	var langkah: Array = []
	for a in urutan:
		var r := campuran_alat(isi, a)
		r["sebelum"] = isi.duplicate()
		r["alat"] = a
		langkah.append(r)
		isi = r.isi
		if not (r.keluar as Array).is_empty():
			wadah.append(r.keluar)
	if not isi.is_empty():
		wadah.append(isi)
	return {"wadah": wadah, "langkah": langkah}


static func campuran_lulus(wadah: Array, target: Array) -> bool:
	for t in target:
		if not ([t] in wadah):
			return false
	return true


## Cari urutan terpendek (BFS) dengan alat yang tersedia; [] bila tidak ada.
static func campuran_solusi(awal: Array, target: Array, alat: Array, maks := 6) -> Array:
	var antre: Array = [[]]
	while not antre.is_empty():
		var u: Array = antre.pop_front()
		var r := campuran_jalankan(awal, u)
		if campuran_lulus(r.wadah, target):
			return u
		if u.size() >= maks:
			continue
		for a in alat:
			var isi: Array = awal if u.is_empty() else r.langkah[-1].isi
			if campuran_alat(isi, a).ok:
				antre.append(u + [a])
	return []


# ---------------------------------------------------------------- PEMANDU
const ARAH := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]


## Jalan di petak jalan. perintah: "lurus1|lurus2|lurus3|kiri|kanan". -> {pos, arah, jejak, tabrak}
static func pemandu_jalan(pos: Vector2i, arah: int, perintah: Array, ukuran: Vector2i, tutup: Array = []) -> Dictionary:
	var jejak: Array = [[pos, arah]]
	for p in perintah:
		if p == "kiri":
			arah = (arah + 3) % 4
			jejak.append([pos, arah])
		elif p == "kanan":
			arah = (arah + 1) % 4
			jejak.append([pos, arah])
		else:
			for i in int(str(p).right(1)):
				var q: Vector2i = pos + ARAH[arah]
				if q.x < 0 or q.y < 0 or q.x >= ukuran.x or q.y >= ukuran.y or [pos, q] in tutup or [q, pos] in tutup:
					return {"pos": pos, "arah": arah, "jejak": jejak, "tabrak": true}
				pos = q
				jejak.append([pos, arah])
	return {"pos": pos, "arah": arah, "jejak": jejak, "tabrak": false}


## Blok bangunan (sel) berada di kiri/kanan pejalan? -> "sisi_kiri" | "sisi_kanan" | "" bila tidak menyentuh simpang.
static func pemandu_sisi(pos: Vector2i, arah: int, sel: Vector2i) -> String:
	var d := Vector2(sel) + Vector2(0.5, 0.5) - Vector2(pos)
	if absf(d.x) > 0.6 or absf(d.y) > 0.6:
		return ""
	var h := Vector2(ARAH[arah])
	return "sisi_kanan" if h.x * d.y - h.y * d.x > 0.0 else "sisi_kiri"


## Petunjuk jalan dengan kartu paling sedikit (BFS). [] bila tidak ada.
static func pemandu_solusi(pos: Vector2i, arah: int, sel: Vector2i, ukuran: Vector2i, tutup: Array = []) -> Array:
	var antre: Array = [[pos, arah, []]]
	var sudah := {[pos, arah]: true}
	while not antre.is_empty():
		var k: Array = antre.pop_front()
		var s := pemandu_sisi(k[0], k[1], sel)
		if s != "" and not (k[2] as Array).is_empty():
			return k[2] + [s]
		for p in ["lurus1", "lurus2", "lurus3", "kiri", "kanan"]:
			var r := pemandu_jalan(k[0], k[1], [p], ukuran, tutup)
			if r.tabrak or sudah.has([r.pos, r.arah]):
				continue
			sudah[[r.pos, r.arah]] = true
			antre.append([r.pos, r.arah, k[2] + [p]])
	return []


# ---------------------------------------------------------------- ROBOT
## Program: Array blok. Blok: {b:"maju"|"kiri"|"kanan"|"ambil"} | {b:"ulang", n, isi:[]} |
## {b:"jika", isi:[], lain:[]}  (jika jalan di depan terhalang) | {b:"sampai", isi:[]} (ulangi sampai di dermaga)
## Peta: {ukuran:Vector2i, mulai:Vector2i, arah:int, tujuan:Vector2i, halang:[Vector2i], kotak:[Vector2i]}
const LANGKAH_MAKS := 300


static func robot_jalankan(program: Array, peta: Dictionary) -> Dictionary:
	var s := {"pos": peta.mulai, "arah": int(peta.arah), "kotak": (peta.kotak as Array).duplicate(), "jejak": [], "salah": "",
		"blok": [], "n": 0, "peta": peta}
	_robot_isi(program, s, [])
	var lulus: bool = s.salah == "" and s.pos == peta.tujuan and (s.kotak as Array).is_empty()
	if s.salah == "" and not lulus:
		s.salah = "Robot belum berhenti di dermaga." if s.pos != peta.tujuan else "Masih ada kotak yang belum diambil."
	return {"lulus": lulus, "salah": s.salah, "blok": s.blok, "jejak": s.jejak, "pos": s.pos}


static func _robot_isi(isi: Array, s: Dictionary, jalur: Array) -> bool:
	for i in isi.size():
		var b: Dictionary = isi[i]
		var j := jalur + [i]
		s.n += 1
		if s.n > LANGKAH_MAKS:
			s.salah = "Program berputar tanpa henti."
			s.blok = j
			return false
		match str(b.b):
			"maju":
				var q: Vector2i = s.pos + ARAH[s.arah]
				if robot_terhalang(s.peta, q):
					s.salah = "Robot menabrak di blok ini."
					s.blok = j
					s.jejak.append({"pos": s.pos, "arah": s.arah, "blok": j, "aksi": "tabrak"})
					return false
				s.pos = q
				s.jejak.append({"pos": q, "arah": s.arah, "blok": j, "aksi": "maju"})
			"kiri", "kanan":
				s.arah = (int(s.arah) + (3 if b.b == "kiri" else 1)) % 4
				s.jejak.append({"pos": s.pos, "arah": s.arah, "blok": j, "aksi": b.b})
			"ambil":
				if not (s.pos in s.kotak):
					s.salah = "Tidak ada kotak di petak ini."
					s.blok = j
					s.jejak.append({"pos": s.pos, "arah": s.arah, "blok": j, "aksi": "kosong"})
					return false
				s.kotak.erase(s.pos)
				s.jejak.append({"pos": s.pos, "arah": s.arah, "blok": j, "aksi": "ambil"})
			"ulang":
				for k in int(b.n):
					if not _robot_isi(b.isi, s, j + ["isi"]):
						return false
			"sampai":
				while s.pos != s.peta.tujuan:
					s.n += 1
					if s.n > LANGKAH_MAKS or (b.isi as Array).is_empty():
						s.salah = "Program berputar tanpa henti."
						s.blok = j
						return false
					if not _robot_isi(b.isi, s, j + ["isi"]):
						return false
			"jika":
				var halang := robot_terhalang(s.peta, s.pos + ARAH[s.arah])
				s.jejak.append({"pos": s.pos, "arah": s.arah, "blok": j, "aksi": "cek_ya" if halang else "cek_tidak"})
				if not _robot_isi(b.isi if halang else b.lain, s, j + ["isi" if halang else "lain"]):
					return false
	return true


static func robot_terhalang(peta: Dictionary, q: Vector2i) -> bool:
	var u: Vector2i = peta.ukuran
	return q.x < 0 or q.y < 0 or q.x >= u.x or q.y >= u.y or q in peta.halang


static func robot_hitung(program: Array) -> int:
	var n := 0
	for b in program:
		n += 1 + robot_hitung(b.get("isi", [])) + robot_hitung(b.get("lain", []))
	return n


## Cerminkan peta kiri-kanan / tukar belok (variasi berbenih yang tetap punya jawaban).
static func robot_cermin(peta: Dictionary) -> Dictionary:
	var p := peta.duplicate(true)
	var w: int = p.ukuran.x - 1
	p.mulai = Vector2i(w - p.mulai.x, p.mulai.y)
	p.tujuan = Vector2i(w - p.tujuan.x, p.tujuan.y)
	p.arah = [0, 3, 2, 1][int(p.arah)]
	for k in ["halang", "kotak"]:
		var a: Array = []
		for q in p[k]:
			a.append(Vector2i(w - q.x, q.y))
		p[k] = a
	return p


static func robot_cermin_program(program: Array) -> Array:
	var a: Array = []
	for b in program:
		var c: Dictionary = b.duplicate(true)
		if c.b == "kiri":
			c.b = "kanan"
		elif c.b == "kanan":
			c.b = "kiri"
		if c.has("isi"):
			c.isi = robot_cermin_program(c.isi)
		if c.has("lain"):
			c.lain = robot_cermin_program(c.lain)
		a.append(c)
	return a


# ---------------------------------------------------------------- LISTRIK
## Papan: beberapa cabang paralel; tiap cabang berisi 2 dudukan seri.
## Dudukan: null (kosong/putus) | {t:"kabel"} | {t:"saklar", nyala} | {t:"lampu", v, w}
## Hambatan lampu dianggap tetap R = V²/P (lampu nyata berubah sedikit karena panas).
static func lampu_r(k: Dictionary) -> float:
	return float(k.v) * float(k.v) / float(k.w)


static func listrik_hitung(sumber: float, cabang: Array, sekering: float) -> Dictionary:
	var total := 0.0
	var hasil: Array = []
	var korslet := false
	for c in cabang:
		var r := 0.0
		var putus := false
		for k in c:
			if k == null or (k.t == "saklar" and not k.nyala):
				putus = true
			elif k.t == "lampu":
				r += lampu_r(k)
		var i := 0.0
		if not putus:
			if r <= 0.0:
				korslet = true
				i = INF
			else:
				i = sumber / r
		hasil.append({"r": INF if putus else r, "i": i, "putus": putus})
		total += i
	var putus_sekering := korslet or total > sekering + 1e-6
	var lampu: Array = []
	for n in cabang.size():
		var a: Array = []
		for k in cabang[n]:
			if k != null and k.t == "lampu":
				var i: float = 0.0 if putus_sekering else hasil[n].i
				a.append({"i": i, "v": i * lampu_r(k), "p": i * i * lampu_r(k), "rasio": i * i * lampu_r(k) / float(k.w)})
			else:
				a.append(null)
		lampu.append(a)
	return {"i_total": 0.0 if putus_sekering else total, "i_minta": total, "korslet": korslet, "sekering_putus": putus_sekering,
		"cabang": hasil, "lampu": lampu}


static func kwh(watt: float, jam: float, hari: int) -> float:
	return watt * jam * hari / 1000.0


# ---------------------------------------------------------------- TEKANAN
## Dongkrak ideal (tanpa gesekan, cairan tak termampatkan). Luas cm², gaya N, tekanan N/cm².
static func dongkrak(f1: float, a1: float, a2: float, massa: float, langkah_cm: float, naik_cm: float) -> Dictionary:
	var p := f1 / a1
	var f2 := p * a2
	var berat := massa * G
	var naik_per := langkah_cm * a1 / a2
	return {"tekanan": p, "f2": f2, "berat": berat, "angkat": f2 >= berat - 1e-6, "naik_per": naik_per,
		"pompa": ceili(naik_cm / naik_per - 1e-9)}


## Kapal berbentuk balok. massa kg, ukuran m, rho kg/m³ -> sarat air (bagian yang terbenam) dalam m.
static func sarat(massa: float, panjang: float, lebar: float, rho: float) -> float:
	return massa / (rho * panjang * lebar)


# ---------------------------------------------------------------- PELUANG
## Deret barang keluar pabrik: true = cacat. Awal giliran kerja mesin masih dingin sehingga lebih banyak cacat.
static func peluang_deret(rng: RandomNumberGenerator, p: float, n: int, awal := 0, p_awal := 0.0) -> PackedByteArray:
	var a := PackedByteArray()
	for i in n:
		a.append(1 if rng.randf() < (p_awal if i < awal else p) else 0)
	return a


static func jumlah(a: PackedByteArray) -> int:
	var n := 0
	for x in a:
		n += x
	return n


# ---------------------------------------------------------------- GENETIKA
## Genotipe ditulis 2 huruf, dominan di depan: "BB","Bb","bb".
static func punnett(a: String, b: String) -> Array[String]:
	var h: Array[String] = []
	for x in a:
		for y in b:
			h.append(gen(x, y))
	return h


static func gen(x: String, y: String) -> String:
	if x == x.to_lower() and y == y.to_upper():
		return y + x
	return x + y


static func dominan(g: String) -> bool:
	return g[0] == g[0].to_upper()


static func peluang_dominan(a: String, b: String) -> float:
	var n := 0
	for g in punnett(a, b):
		if dominan(g):
			n += 1
	return n / 4.0


static func tanam(rng: RandomNumberGenerator, a: String, b: String, n: int) -> Array[String]:
	var h: Array[String] = []
	for i in n:
		h.append(gen(a[rng.randi() % 2], b[rng.randi() % 2]))
	return h


# ---------------------------------------------------------------- UMUM
static func rupiah(n: int) -> String:
	var s := str(absi(n))
	var o := ""
	while s.length() > 3:
		o = "." + s.right(3) + o
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + "Rp" + s + o


static func angka(x: float, d := 2) -> String:
	var s := ("%." + str(d) + "f") % x
	if "." in s:
		s = s.rstrip("0").rstrip(".")
	if s == "-0":
		s = "0"
	return s.replace(".", ",")
