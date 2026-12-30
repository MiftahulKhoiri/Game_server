extends SceneTree
## Pembuat peta (dijalankan pengembang, hasilnya ikut paket): data/peta_<id>.json -> peta/<id>/dunia.scn + jalur.json
## Perlu tampilan/Xvfb (MultiMesh kosong bila --headless). Pakai: godot --path client --rendering-driver opengl3 -s res://games/juragan_cargo/tools/bangun_peta.gd -- desa

const D := "res://games/juragan_cargo/"
const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const Jalur := preload("res://games/juragan_cargo/scripts/jalur.gd")
const SEL := 4.0

var spek: Dictionary
var jalur := Jalur.new()
var cabang: Array = []                 # Jalur tiap jalan cabang (indeks jalan = i + 1)
var pads: Array[Dictionary] = []
var akar: Node3D
var x0: float
var z0: float
var nx: int
var nz: int
var tinggi := PackedFloat32Array()
var warna := PackedColorArray()
var noise := FastNoiseLite.new()
var jemb_a := 0.0
var jemb_b := 0.0
var jembs: Array = []                  # semua jembatan jalan utama: [s awal, s akhir]
var kebun: Array = []                  # kebun berteras (peta gunung): {o, U, V, lebar, langkah, jumlah, turun, atas, jenis}
var _kasar: Array[Vector3] = []
var _grid: Dictionary = {}
var pesisir: Array[Vector3] = []       # garis pantai: x, z, lebar pasir (kosong = tanpa laut)
var layang := PackedByteArray()        # titik jalan utama yang melayang di atas tanah
var simpul: Array = []                 # kota: [[jalan a, s a], [jalan b, s b], data spek]
var isi
var param_s := PackedFloat32Array()   # s untuk tiap titik kontrol


func _initialize() -> void:
	var id := OS.get_cmdline_user_args()[0]
	spek = JSON.parse_string(FileAccess.get_file_as_string(D + "data/peta_%s.json" % id))
	akar = Node3D.new()
	akar.name = "Dunia"
	noise.seed = 11
	noise.frequency = 0.006
	noise.fractal_octaves = 4
	_buat_pesisir()
	_buat_jalur()
	_buat_cabang()
	_buat_simpul()
	_buat_pad()
	_buat_kebun()
	_buat_tinggi()
	isi = load(D + "tools/%s.gd" % spek.get("isi", "bangun_isi")).new()
	isi.rencana(self)
	_buat_medan()
	_buat_jalan()
	if spek.has("teras"):
		_buat_teras()
	_buat_air()
	_buat_gunung()
	isi.bangun()
	_simpan(id)
	quit()


func tambah(n: Node, induk: Node = null) -> void:
	(induk if induk != null else akar).add_child(n)


func _buat_jalur() -> void:
	var cp: Array = spek.titik
	var n := cp.size()
	var raw := PackedVector3Array()
	var jn := PackedByteArray()
	var ks := PackedInt32Array()
	for i in n:
		ks.append(raw.size())
		var p: Array[Vector3] = []
		for k in [-1, 0, 1, 2]:
			var q: Array = cp[(i + k + n) % n]
			p.append(Vector3(q[0], q[2], q[1]))
		for j in 40:
			var t := j / 40.0
			var v := p[1].cubic_interpolate(p[2], p[0], p[3], t)
			v.y = lerpf(p[1].y, p[2].y, t)
			raw.append(v)
			jn.append(1 if cp[i][3] == "tanah" else 0)
	# sampel ulang jarak rata
	var total := 0.0
	var kum := PackedFloat32Array([0.0])
	for i in raw.size():
		total += Vector2(raw[i].x - raw[(i + 1) % raw.size()].x, raw[i].z - raw[(i + 1) % raw.size()].z).length()
		kum.append(total)
	var m := int(round(total / 2.0))
	var st := total / m
	var j := 0
	var pts := PackedVector3Array()
	var jj := PackedByteArray()
	for i in m:
		var s := i * st
		while kum[j + 1] < s:
			j += 1
		var f := (s - kum[j]) / maxf(kum[j + 1] - kum[j], 1e-5)
		pts.append(raw[j].lerp(raw[(j + 1) % raw.size()], f))
		jj.append(jn[j])
	for k in ks:
		param_s.append(kum[k])
	param_s.append(total)
	# haluskan tinggi (lereng berubah perlahan)
	for it in 14:
		var h := PackedFloat32Array()
		for i in m:
			h.append((pts[(i - 3 + m) % m].y + pts[(i - 1 + m) % m].y * 2.0 + pts[i].y * 2.0 + pts[(i + 1) % m].y * 2.0 + pts[(i + 3) % m].y) / 8.0)
		for i in m:
			pts[i].y = h[i]
	jalur.titik = pts
	jalur.jenis = jj
	jalur.langkah = st
	jalur.lebar = spek.lebar_jalan
	jalur.panjang = total
	layang.resize(m)
	if spek.has("layang"):
		for i in m:
			layang[i] = 1 if absf(pts[i].x - spek.layang.x) < 12.0 and absf(pts[i].z - spek.layang.z) < float(spek.layang.setengah) else 0
	if spek.has("jembatan"):
		var sm := s_dari_t(spek.jembatan.t)
		jemb_a = sm - spek.jembatan.panjang * 0.5
		jemb_b = sm + spek.jembatan.panjang * 0.5
		jembs = [[jemb_a, jemb_b]]
		for q: Dictionary in spek.get("jembatan_lain", []):
			jembs.append([s_dari_t(q.t) - q.panjang * 0.5, s_dari_t(q.t) + q.panjang * 0.5])
	else:
		jemb_a = -99.0
		jemb_b = -99.0
	for i in m:
		var kk := Vector2i(floori(pts[i].x / 24.0), floori(pts[i].z / 24.0))
		if not _grid.has(kk):
			_grid[kk] = PackedInt32Array()
		_grid[kk].append(i)
		if i % 9 == 0 and layang[i] == 0:
			_kasar.append(pts[i])
	var maks := 0.0
	var rmin := 1e9
	for i in m:
		maks = maxf(maks, absf(pts[(i + 5) % m].y - pts[i].y) / (5 * st))
		rmin = minf(rmin, 1.0 / maxf(jalur.lengkung(i * st), 1e-5))
	print("jalan: panjang %.0f m, tanjakan maks %.1f%%, jari-jari tikungan min %.1f m" % [total, maks * 100.0, rmin])


func _buat_cabang() -> void:
	for c: Dictionary in spek.cabang:
		if not c.has("t"):
			_jalan_mandiri(c)
			continue
		var s0 := s_dari_t(c.t)
		var a := jalur.di(s0)
		var kp: Array[Vector3] = [a]
		for q: Array in c.titik:
			kp.append(Vector3(q[0], q[2], q[1]))
		var raw := PackedVector3Array()
		for i in kp.size() - 1:
			var p0 := kp[i - 1] if i > 0 else kp[0] * 2.0 - kp[1]
			var p3 := kp[i + 2] if i + 2 < kp.size() else kp[i + 1] * 2.0 - kp[i]
			for j in 30:
				var v := kp[i].cubic_interpolate(kp[i + 1], p0, p3, j / 30.0)
				v.y = lerpf(kp[i].y, kp[i + 1].y, j / 30.0)
				raw.append(v)
		raw.append(kp[-1])
		var pts := PackedVector3Array([raw[0]])
		var sisa := 2.0
		for i in raw.size() - 1:
			var d := Vector2(raw[i + 1].x - raw[i].x, raw[i + 1].z - raw[i].z).length()
			var dari := 0.0
			while d - dari >= sisa:
				dari += sisa
				pts.append(raw[i].lerp(raw[i + 1], dari / d))
				sisa = 2.0
			sisa -= d - dari
		for it in 10:
			for i in range(1, pts.size() - 1):
				pts[i].y = (pts[i - 1].y + pts[i].y * 2.0 + pts[i + 1].y) * 0.25
		for i in mini(5, pts.size()):       # datar dengan jalan utama di mulut simpang
			pts[i].y = lerpf(a.y, pts[i].y, smoothstep(2.0, 5.0, i))
		var j := Jalur.new()
		j.titik = pts
		j.langkah = 2.0
		j.lebar = spek.lebar_cabang
		j.tutup = false
		j.simpang = s0
		j.panjang = (pts.size() - 1) * 2.0
		cabang.append(j)
		var maks := 0.0
		for i in pts.size():
			var kk := Vector2i(floori(pts[i].x / 24.0), floori(pts[i].z / 24.0))
			if not _grid.has(kk):
				_grid[kk] = PackedInt32Array()
			_grid[kk].append(cabang.size() * 100000 + i)
			if i % 9 == 0:
				_kasar.append(pts[i])
			if i > 4:
				maks = maxf(maks, absf(pts[i].y - pts[i - 4].y) / 8.0)
		print("cabang %s: %.0f m, tanjakan maks %.1f%%" % [c.id, j.panjang, maks * 100.0])


## Jalan kota: garis tengah ditulis lengkap di spek (memutar atau terbuka), tidak bergantung jalan utama.
func _jalan_mandiri(c: Dictionary) -> void:
	var a: Array = c.titik
	var tutup: bool = c.get("tutup", false)
	var raw := PackedVector3Array()
	for q: Array in a:
		raw.append(Vector3(q[0], q[2], q[1]))
	if tutup:
		raw.append(raw[0])
	var kum := PackedFloat32Array([0.0])
	for i in raw.size() - 1:
		kum.append(kum[i] + raw[i].distance_to(raw[i + 1]))
	var total := kum[-1]
	var m := int(round(total / 2.0))
	var j := Jalur.new()
	j.langkah = total / m
	j.lebar = c.lebar
	j.tutup = tutup
	j.panjang = total
	var k := 0
	for i in m if tutup else m + 1:
		var s := i * j.langkah
		while k < raw.size() - 2 and kum[k + 1] < s:
			k += 1
		j.titik.append(raw[k].lerp(raw[k + 1], clampf((s - kum[k]) / maxf(kum[k + 1] - kum[k], 1e-5), 0.0, 1.0)))
	cabang.append(j)
	for i in j.titik.size():
		var kk := Vector2i(floori(j.titik[i].x / 24.0), floori(j.titik[i].z / 24.0))
		if not _grid.has(kk):
			_grid[kk] = PackedInt32Array()
		_grid[kk].append(cabang.size() * 100000 + i)
		if i % 9 == 0:
			_kasar.append(j.titik[i])
	print("jalan %s: %.0f m" % [c.id, total])


## Simpang yang ditulis di spek -> letak s di kedua jalan; bundaran dicatat di jalan utama.
func _buat_simpul() -> void:
	for q: Array in spek.get("simpang", []):
		var p := Vector3(q[0], 5.0, q[1])
		var a := jalan_ke(int(q[2]))
		var b := jalan_ke(int(q[3]))
		simpul.append([[int(q[2]), a.terdekat(p)], [int(q[3]), b.terdekat(p)], {"x": q[0], "z": q[1], "lampu": q[4] == 1, "bundar": q[5] == 1}])
		if q[5] == 1:
			a.bundar.append(a.terdekat(p))
			b.bundar.append(b.terdekat(p))


func jalan_ke(j: int) -> Jalur:
	return jalur if j == 0 else cabang[j - 1]


func indeks_cabang(id: String) -> int:
	for i in spek.cabang.size():
		if spek.cabang[i].id == id:
			return i + 1
	return 0


## Jarak dari tepi perkerasan jalan terdekat (negatif = di atas jalan).
func dari_tepi(x: float, z: float) -> float:
	var d := dekat_jalan(x, z)
	return d[0] - jalan_ke(d[3]).lebar * 0.5


func s_dari_t(t: float) -> float:
	var i := clampi(int(t), 0, param_s.size() - 2)
	return lerpf(param_s[i], param_s[i + 1], t - i)


const CAT := ["dccba8", "b9cfc6", "e2b9a0", "c8d2dc", "d8c6d0", "cfd4b0", "e6d8b0", "b4c8a4", "d8a898", "e8e0d0"]


func _buat_pad() -> void:
	for t: Dictionary in spek.tempat:
		if t.has("di"):
			pads.append(_pad_di(t))
			continue
		var j := indeks_cabang(t.get("cabang", ""))
		pads.append(_pad(t, t.s if j > 0 else s_dari_t(t.t), int(t.sisi), t.get("uk", [30, 26]), j))
	for t: Dictionary in spek.umum:
		if t.has("di"):
			pads.append(_pad_di(t))
			pads[-1].umum = true
			continue
		var jc := indeks_cabang(t.cabang)
		var q := _pad(t, t.s if jc > 0 else s_dari_t(t.t), int(t.sisi), t.uk, jc)
		q.umum = true
		pads.append(q)
	for i in cabang.size():      # tempat berputar di ujung cabang
		var j: Jalur = cabang[i]
		if j.tutup or spek.cabang[i].get("tembus", false):
			continue
		var a := j.arah(j.panjang)
		a.y = 0
		a = a.normalized()
		pads.append({"t": {"id": "", "bangunan": ""}, "s": j.panjang, "sisi": 1, "pos": j.di(j.panjang) - Vector3(0, 0.05, 0), "arah": -a, "uk": Vector2(23, 23), "hias": false, "umum": true, "kiri": Vector3(-a.z, 0, a.x), "jalan": i + 1})
	for g: Array in spek.get("gedung", []):
		var q := _pad_di({"id": "", "bangunan": g[2], "jalan": g[0], "di": g[1], "uk": g[3]})
		q.hias = true
		q["gedung"] = true
		if _pad_bebas(q):
			pads.append(q)
		else:
			print("gedung tidak muat: ", g)
	if not simpul.is_empty():
		for j in cabang.size() + 1:
			for sisi in [1, -1]:
				var x := 3.0
				while x < jalan_ke(j).panjang - 2.0:
					_coba_rumah(x, sisi, j)
					x += float(spek.langkah_rumah)
		print("lapak: ", pads.size())
		return
	for h: Array in spek.rumah_hias:
		_coba_rumah(s_dari_t(h[0]), int(h[1]), 0)
	# isi sela-sela desa dengan rumah rapat; di bukit jarang
	var s := 4.0
	while s < jalur.panjang:
		var desa := di_rentang(s, spek.get("kampung", [[0, 4.4], [16.4, 99]]))
		for sisi in [1, -1]:
			if desa or fmod(s, 96.0) < 4.0:
				_coba_rumah(s, sisi, 0)
		s += 4.0
	for cr: int in spek.get("cabang_rumah", [1]):
		for i in range(8, int(cabang[cr - 1].panjang) - 12, 4):
			for sisi in [1, -1]:
				_coba_rumah(i, sisi, cr)
	print("lapak: ", pads.size())


func _coba_rumah(s: float, sisi: int, j: int) -> void:
	var n := pads.size()
	var rm: Array = spek.rumah_jalan[str(j)] if spek.get("rumah_jalan", {}).has(str(j)) else spek.get("rumah", ["rumah_c", "rumah_d", "rumah_a", "rumah_e", "rumah_c", "rumah_b", "rumah_d"])
	var cat: Array = spek.get("warna_rumah", CAT)
	var q := _pad({"id": "", "bangunan": rm[n * 5 % rm.size()], "warna": cat[n * 3 % cat.size()]}, s, sisi, spek.get("kavling_jalan", {}).get(str(j), spek.get("kavling", [15.5, 16])), j)
	q.hias = true
	if jurang(q.pos.x, q.pos.z)[1] < 26.0 or jarak_sungai(q.pos.x, q.pos.z) < 15.0 or di_teras(q.pos.x, q.pos.z + 6.0) >= 0.0 or not _pad_bebas(q):
		return
	for r: Array in spek.get("tanpa_rumah", []):      # sisi jalan yang dibiarkan terbuka (pandangan ke laut)
		if j == 0 and sisi == int(r[0]) and di_rentang(s, [[r[1], r[2]]]):
			return
	pads.append(q)


func _pad_di(t: Dictionary) -> Dictionary:
	var jl := jalan_ke(int(t.jalan))
	var o := Vector3(t.di[0], 5.0, t.di[1])
	var s := jl.terdekat(o)
	var a := jl.arah(s)
	return _pad(t, s, 1 if (o - jl.di(s)).dot(Vector3(-a.z, 0, a.x)) > 0.0 else -1, t.get("uk", [30, 26]), int(t.jalan))


func _pad_bebas(q: Dictionary) -> bool:
	if q.jalan == 0 and layang.size() > 0 and spek.has("layang") and absf(q.pos.z - spek.layang.z) < float(spek.layang.setengah) + 8.0 and absf(q.pos.x - spek.layang.x) < 30.0:
		return false
	for o in pads:
		if (o.pos as Vector3).distance_to(q.pos) > maxf(45.0, (o.uk.length() + q.uk.length()) * 0.5 + 2.0):
			continue
		for u in [-1, 0, 1]:
			for v in [-1, 0, 1]:
				var e: Vector3 = q.pos + q.kiri * (q.uk.x * 0.5 * u) + q.arah * (q.uk.y * 0.5 * v)
				if jarak_pad(o, e.x, e.z) < (0.6 if not spek.has("simpang") else 0.05):
					return false
	for u in [-1, -0.5, 0, 0.5, 1]:        # jangan menimpa jalan lain atau tikungan
		for v in [-1, 0, 0.9]:
			var e: Vector3 = q.pos + q.kiri * (q.uk.x * 0.5 * u) + q.arah * (q.uk.y * 0.5 * v)
			var d := dekat_jalan(e.x, e.z)
			if d[2] >= 0.0 and d[0] < jalan_ke(d[3]).lebar * 0.5 + 0.9 + float(spek.get("trotoar", 0.0)):
				return false
	for e in simpul:
		if e[2].bundar and Vector2(q.pos.x - e[2].x, q.pos.z - e[2].z).length() < 25.0 + minf(q.uk.x, q.uk.y) * 0.5:
			return false
	return absf(q.pos.y - _tinggi_alami(q.pos.x, q.pos.z, 20.0)) <= 5.0


## Lapak persegi di sisi jalan. basis: -Z menghadap jalan.
func _pad(t: Dictionary, s: float, sisi: int, uk: Array, j := 0) -> Dictionary:
	var jl := jalan_ke(j)
	var c := jl.di(s)
	var a := jl.arah(s)
	a.y = 0
	a = a.normalized()
	var kanan := Vector3(-a.z, 0, a.x) * sisi
	var pos: Vector3 = c + kanan * (jl.lebar * 0.5 + 1.2 + float(spek.get("trotoar", 0.0)) + uk[1] * 0.5)
	return {"t": t, "s": s, "sisi": sisi, "pos": Vector3(pos.x, c.y - 0.05, pos.z), "arah": -kanan, "uk": Vector2(uk[0], uk[1]), "hias": false, "umum": false, "kiri": a, "jalan": j}


func jarak_pad(p: Dictionary, x: float, z: float) -> float:
	var r := Vector2(x - p.pos.x, z - p.pos.z)
	var u: float = absf(r.dot(Vector2(p.kiri.x, p.kiri.z))) - p.uk.x * 0.5
	var v: float = absf(r.dot(Vector2(p.arah.x, p.arah.z))) - p.uk.y * 0.5
	return Vector2(maxf(u, 0), maxf(v, 0)).length() + minf(maxf(u, v), 0.0)


## [jarak ke garis tengah, tinggi jalan di sana, s, indeks jalan]
func dekat_jalan(x: float, z: float, di_tanah := false) -> Array:
	var best := INF
	var bi := -1
	var c := Vector2i(floori(x / 24.0), floori(z / 24.0))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for i in _grid.get(c + Vector2i(dx, dz), PackedInt32Array()):
				if di_tanah and i < 100000 and layang[i] == 1:
					continue
				var q := jalan_ke(i / 100000).titik[i % 100000]
				var d := (q.x - x) * (q.x - x) + (q.z - z) * (q.z - z)
				if d < best:
					best = d
					bi = i
	if bi < 0:
		return [99.0, 0.0, -1.0, 0]
	var jid := bi / 100000
	var j := jalan_ke(jid)
	bi = bi % 100000
	var s := bi * j.langkah
	var a := j.titik[bi]
	var t := j.arah(s)
	var t2 := Vector2(t.x, t.z).normalized()
	var o := Vector2(x - a.x, z - a.z)
	var l := clampf(o.dot(t2), -j.langkah, j.langkah)
	return [absf(o.dot(Vector2(-t2.y, t2.x))) if absf(o.dot(t2)) < 3.0 else sqrt(best), j.di(s + l).y, s + l, jid]


func jarak_sungai(x: float, z: float, dengan_laut := true) -> float:
	var p := Vector2(x, z)
	var a: Array = spek.air.get("sungai", [])
	var best := 1e6
	for tl: Array in ([spek.air.telaga] if spek.air.has("telaga") else []) + spek.air.get("telaga_lain", []):
		var tg := p - Vector2(tl[0], tl[1])
		var sd := tg.angle()
		var jr := float(tl[2]) * (0.92 + 0.17 * sin(sd * 2.0 + 0.8) + 0.10 * sin(sd * 3.0 + 2.1) + 0.05 * sin(sd * 5.0))
		best = minf(best, tg.length() - jr)
	for i in a.size() - 1:
		var u := Vector2(a[i][0], a[i][1])
		var w := Vector2(a[i + 1][0], a[i + 1][1])
		var q := Geometry2D.get_closest_point_to_segment(p, u, w)
		var lb: float = lerpf(a[i][2] if a[i].size() > 2 else spek.air.lebar, a[i + 1][2] if a[i + 1].size() > 2 else spek.air.lebar, clampf(q.distance_to(u) / maxf(u.distance_to(w), 0.1), 0.0, 1.0))
		best = minf(best, p.distance_to(q) - lb * 0.5)
	if dengan_laut and not pesisir.is_empty():
		best = minf(best, laut(x, z)[0])
	return best     # negatif = di dalam air


func di_rentang(s: float, r: Array) -> bool:
	for q: Array in r:
		if s >= (s_dari_t(q[0]) if q[0] > 0 else -1.0) and s <= (s_dari_t(q[1]) if q[1] < 99 else 1e9):
			return true
	return false


## Garis pantai halus dari titik kasar spek.laut.pantai [x, z, lebar pasir].
func _buat_pesisir() -> void:
	if not spek.has("laut"):
		return
	var a: Array = spek.laut.pantai
	for i in a.size() - 1:
		var q: Array[Vector3] = []
		for k in [-1, 0, 1, 2]:
			var e: Array = a[clampi(i + k, 0, a.size() - 1)]
			q.append(Vector3(e[0], e[1], e[2]))
		for j in 10:
			pesisir.append(q[1].cubic_interpolate(q[2], q[0], q[3], j / 10.0))
	pesisir.append(Vector3(a[-1][0], a[-1][1], a[-1][2]))


## [jarak ke garis pantai (+ darat, - laut), lebar pasir]. Laut selalu di selatan (+Z).
func laut(x: float, z: float) -> Array:
	var p := Vector2(x, z)
	var best := 1e9
	var lb := 20.0
	var sisi := 1.0
	for i in pesisir.size() - 1:
		var u := pesisir[i]
		var w := pesisir[i + 1]
		var r := w - u
		var t := clampf(((x - u.x) * r.x + (z - u.y) * r.y) / maxf(r.x * r.x + r.y * r.y, 0.01), 0.0, 1.0)
		var dx := u.x + r.x * t - x
		var dz := u.y + r.y * t - z
		var d := dx * dx + dz * dz
		if d < best:
			best = d
			lb = u.z + r.z * t
			sisi = 1.0 if r.x * (z - u.y) - r.y * (x - u.x) < 0.0 else -1.0
	return [sqrt(best) * sisi, lb]


func di_jembatan(s: float, lebih := 1.0) -> bool:
	return jembs.any(func(q: Array) -> bool: return s > q[0] - lebih and s < q[1] + lebih)


## Jurang/sungai gunung: [dasar, tinggi tebing dari garis tengah sejauh d] pada titik; dasar < -900 bila jauh.
func jurang(x: float, z: float) -> Array:
	var a: Array = spek.get("jurang", [])
	var p := Vector2(x, z)
	var best := 1e9
	var o := [-999.0, 1e9, 5.0]
	for i in a.size() - 1:
		var u := Vector2(a[i][0], a[i][1])
		var w := Vector2(a[i + 1][0], a[i + 1][1])
		var q := Geometry2D.get_closest_point_to_segment(p, u, w)
		var d := p.distance_to(q)
		if d < best:
			best = d
			var f := clampf(q.distance_to(u) / maxf(u.distance_to(w), 0.1), 0.0, 1.0)
			o = [lerpf(a[i][2], a[i + 1][2], f), d, lerpf(a[i][3], a[i + 1][3], f)]
	return o


## Kebun berteras: letak lokal (u melintang, k indeks teras pecahan) pada kebun ke-i.
func lokal_kebun(q: Dictionary, x: float, z: float) -> Vector2:
	var r := Vector2(x - q.o.x, z - q.o.y)
	var u := r.dot(q.U)
	return Vector2(u, (r.dot(q.V) - lekuk_kebun(q, u)) / float(q.langkah))


## Garis teras berkelok mengikuti lereng.
func lekuk_kebun(q: Dictionary, u: float) -> float:
	return 3.2 * sin(u * 0.055 + float(q.o.x)) + 1.4 * sin(u * 0.13 + float(q.o.y))


## Kebun yang memuat titik, {} bila tidak ada. lebih = tambahan tepi (m).
func di_kebun(x: float, z: float, lebih := 0.0) -> Dictionary:
	for q in kebun:
		var l := lokal_kebun(q, x, z)
		if absf(l.x) < q.lebar * 0.5 + lebih and l.y > -lebih / q.langkah and l.y < q.jumlah + lebih / q.langkah:
			return q
	return {}


func _buat_kebun() -> void:
	for k: Dictionary in spek.get("kebun", []):
		var a := deg_to_rad(float(k.arah))
		var q := {"o": Vector2(k.di[0], k.di[1]), "V": Vector2(cos(a), sin(a)), "U": Vector2(-sin(a), cos(a)), "lebar": float(k.lebar), "langkah": float(k.langkah), "jumlah": int(k.jumlah), "jenis": k.jenis}
		var b: Vector2 = q.o + q.V * q.jumlah * q.langkah
		var ha := _tinggi_alami(q.o.x, q.o.y, minf(dekat_jalan(q.o.x, q.o.y, true)[0], 60.0))
		var hb := _tinggi_alami(b.x, b.y, minf(dekat_jalan(b.x, b.y, true)[0], 60.0))
		q["atas"] = ha + 0.3
		q["turun"] = clampf((ha - hb) / q.jumlah, 0.45, 2.0)
		kebun.append(q)
		print("kebun %s: atas %.1f, turun %.2f m x %d" % [k.jenis, q.atas, q.turun, q.jumlah])


func _teras_z(k: float, x: float) -> float:
	var t: Dictionary = spek.teras
	return t.z0 + k * t.langkah + 5.5 * sin(x * 0.045) + 3.0 * sin(x * 0.11 + 1.3)


func di_teras(x: float, z: float) -> float:   # indeks petak pecahan, atau -1
	if spek.has("tambak"):
		var tb: Dictionary = spek.tambak
		return 1.0 if x > tb.x0 - 4.0 and x < tb.x0 + tb.nx * tb.ux + 4.0 and z > tb.z0 - 4.0 and z < tb.z0 + tb.nz * tb.uz + 4.0 else -1.0
	if not kebun.is_empty():
		return -1.0 if di_kebun(x, z, 1.5).is_empty() else 1.0
	if not spek.has("teras"):
		return -1.0
	var t: Dictionary = spek.teras
	if x < t.x0 or x > t.x1:
		return -1.0
	var k: float = (z - _teras_z(0.0, x)) / float(t.langkah)
	return k if k >= 0.0 and k < t.jumlah else -1.0


func _tinggi_alami(x: float, z: float, dj: float) -> float:
	var sw := 0.0
	var sh := 0.0
	for q in _kasar:
		var d2 := (q.x - x) * (q.x - x) + (q.z - z) * (q.z - z) + 60.0
		var w := 1.0 / (d2 * sqrt(d2))
		sw += w
		sh += w * q.y
	var h := sh / sw
	var j := smoothstep(16.0, 110.0, dj)
	h += noise.get_noise_2d(x, z) * float(spek.get("gelombang", 15.0)) * j + noise.get_noise_2d(x * 4.0, z * 4.0) * 1.6 * smoothstep(9.0, 30.0, dj)
	var b: Array = spek.batas
	if spek.has("simpang"):      # dasar kota rata, bergelombang di luar kota saja
		h = lerpf(4.86, h, smoothstep(0.0, 60.0, maxf(absf(x) - 275.0, absf(z) - 275.0)) if x > -300.0 else smoothstep(0.0, 60.0, maxf(-440.0 - x, absf(z) - 275.0)))
	var tepi := maxf(maxf(b[0] + 95 - x, x - b[2] + 95), maxf(b[1] + 95 - z, z - b[3] + 95))
	if tepi > 0.0:
		var bukit := pow(tepi / 95.0, 1.6) * (42.0 + 22.0 * noise.get_noise_2d(x * 1.7 + 90, z * 1.7)) * smoothstep(18.0, 80.0, dj)
		if not pesisir.is_empty():
			bukit *= smoothstep(30.0, 130.0, laut(x, z)[0])
		h += bukit * float(spek.get("bukit_tepi", 1.0))
	return h


func _buat_tinggi() -> void:
	var b: Array = spek.batas
	x0 = b[0]
	z0 = b[1]
	nx = int((b[2] - b[0]) / SEL) + 1
	nz = int((b[3] - b[1]) / SEL) + 1
	tinggi.resize(nx * nz)
	warna.resize(nx * nz)
	var hw := jalur.lebar * 0.5
	var ta: Dictionary = spek.get("teras", {})
	var tb: Dictionary = spek.get("tambak", {})
	for iz in nz:
		for ix in nx:
			var x := x0 + ix * SEL
			var z := z0 + iz * SEL
			var dj := dekat_jalan(x, z, true)
			var djk: float = dj[0]
			if djk > 40.0:
				for q in _kasar:
					djk = minf(djk, Vector2(q.x - x, q.z - z).length()) if djk < 99.0 else Vector2(q.x - x, q.z - z).length()
					if djk < 40.0:
						break
			var h := _tinggi_alami(x, z, djk if djk < 99.0 else 120.0)
			var tanah := 0.0
			# teras sawah
			var kx := clampf(minf(x - ta.x0, ta.x1 - x) / 14.0 + 1.0, 0.0, 1.0) if not ta.is_empty() else 0.0
			if not pesisir.is_empty():      # pantai landai lalu dasar laut
				var lt := laut(x, z)
				var dl: float = lt[0]
				var pasir: float = lt[1]
				if dl < 160.0:
					var landai: float = spek.air.tinggi + (dl * 0.062 if dl > 0.0 else maxf(dl * 0.075, -3.6))
					h = lerpf(landai, maxf(h, spek.air.tinggi + 1.2), smoothstep(pasir * 0.75, pasir * 0.9 + 16.0, dl))
					tanah = maxf(tanah, 1.0 - smoothstep(pasir * 1.0, pasir * 1.0 + 12.0, dl + noise.get_noise_2d(x * 6.0, z * 6.0) * 12.0))
					tanah = maxf(tanah, smoothstep(0.02, 0.35, noise.get_noise_2d(x * 3.0 + 70.0, z * 3.0)) * 0.62 * (1.0 - smoothstep(60.0, 160.0, dl)))
			if kx > 0.0:
				var k: float = (z - _teras_z(0.0, x)) / float(ta.langkah)
				var m := kx * smoothstep(-2.0, 0.0, k) * (1.0 - smoothstep(float(ta.jumlah), float(ta.jumlah) + 2.0, k))
				if m > 0.0:
					var lev: float = ta.atas - clampf(floorf(k), 0, ta.jumlah - 1) * float(ta.turun)
					h = lerpf(h, lev - (1.9 if m > 0.97 else 0.0), m)
			if not tb.is_empty():      # tambak: bidang datar
				var dt := Vector2(maxf(maxf(tb.x0 - 3.0 - x, x - tb.x0 - tb.nx * tb.ux - 3.0), 0.0), maxf(maxf(tb.z0 - 3.0 - z, z - tb.z0 - tb.nz * tb.uz - 3.0), 0.0)).length()
				if dt < 16.0:
					h = lerpf(float(tb.y) - 0.28, h, smoothstep(1.0, 16.0, dt))
					tanah = maxf(tanah, 0.72 * (1.0 - smoothstep(0.0, 5.0, dt)))
			# kebun berteras: tanah di bawah lembar teras, tepinya menyatu dengan lereng
			for q in kebun:
				var l := lokal_kebun(q, x, z)
				var luar := Vector2(maxf(absf(l.x) - q.lebar * 0.5, 0.0), maxf(maxf(-l.y, l.y - q.jumlah), 0.0) * q.langkah).length()
				if luar < 12.0:
					var lev: float = q.atas - clampf(l.y, 0.0, q.jumlah) * q.turun
					h = lerpf(lev - (1.1 + q.turun if luar < 0.01 and absf(l.x) < q.lebar * 0.5 - 4.0 and l.y > 0.8 and l.y < q.jumlah - 0.8 else 0.35), h, smoothstep(0.5, 12.0, luar))
					tanah = maxf(tanah, 0.75 * (1.0 - smoothstep(0.0, 3.0, luar)))
			if spek.has("jurang"):
				var jr := jurang(x, z)
				if jr[1] < 70.0:
					var tebing: float = jr[0] + maxf(0.0, jr[1] - jr[2]) * (1.25 + 0.35 * noise.get_noise_2d(x * 4.0, z * 4.0)) - 1.7 * (1.0 - smoothstep(jr[2] * 0.75, jr[2] + 1.5, jr[1]))
					h = minf(h, tebing)
					tanah = maxf(tanah, 0.7 * (1.0 - smoothstep(jr[2], jr[2] + 2.5, jr[1])))
			# lapak
			for p in pads:
				var dp := jarak_pad(p, x, z)
				if dp < 11.0:
					h = lerpf(p.pos.y, h, smoothstep(1.0, 11.0, dp))
					if not p.hias:
						var muka: float = (Vector3(x, p.pos.y, z) - p.pos).dot(p.arah) + 11.0 - p.uk.y * 0.5       # > 0 = area parkir depan
						var isi: float = 0.25 if p.t.id == "lapangan" else lerpf(0.47, 0.80, smoothstep(-2.0, 3.0, muka))
						tanah = maxf(tanah, isi * (1.0 - smoothstep(-1.5, 2.5, dp)))
					else:
						tanah = maxf(tanah, 0.55 * (1.0 - smoothstep(-3.0, 1.0, dp)))
			# air
			var da := jarak_sungai(x, z, false)
			var air: float = spek.air.tinggi
			var jemb: bool = dj[3] == 0 and di_jembatan(dj[2])
			if da < 30.0:      # tepi landai: pantai lumpur lalu rumput
				var tepi := air + (da * 0.11 if da > 0.0 else maxf(da * 0.30, -1.9))
				if not pesisir.is_empty():      # di mulut muara dasar laut tidak boleh terangkat
					tepi = minf(tepi, h) if laut(x, z)[0] < 14.0 else tepi
				h = lerpf(tepi, h, smoothstep(5.0, 30.0, da))
				tanah = maxf(tanah, 0.75 * (1.0 - smoothstep(0.5, 3.5, da)))
			# jalan
			hw = jalan_ke(dj[3]).lebar * 0.5
			if dj[2] >= 0.0 and djk < 26.0 and not jemb:
				var jh: float = dj[1]
				var bh := jh - 0.30 if djk < hw + 0.6 else jh - 0.30 + 0.16 * smoothstep(hw + 0.6, hw + 3.0, djk)
				h = lerpf(bh, h, smoothstep(hw + 3.2, hw + 17.0, djk))
				tanah = maxf(tanah, 0.8 * (1.0 - smoothstep(hw + 1.0, hw + 3.4, djk)))
			elif jemb and djk < hw + 3.0:      # tepi sungai di ujung jembatan tidak menembus lantai
				h = minf(h, dj[1] - 0.45)
			tinggi[iz * nx + ix] = h
			warna[iz * nx + ix] = Color(tanah, 0, 0, 1)
	# bobot batu/hutan dari lereng dan derau
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var x := x0 + ix * SEL
			var z := z0 + iz * SEL
			var gx := (tinggi[iz * nx + mini(ix + 1, nx - 1)] - tinggi[iz * nx + maxi(ix - 1, 0)]) / (2 * SEL)
			var gz := (tinggi[mini(iz + 1, nz - 1) * nx + ix] - tinggi[maxi(iz - 1, 0) * nx + ix]) / (2 * SEL)
			var c := warna[i]
			c.g = smoothstep(0.62, 1.05, Vector2(gx, gz).length())
			c.b = smoothstep(0.02, 0.30, noise.get_noise_2d(x * 2.2 + 300, z * 2.2)) * smoothstep(10.0, 34.0, tinggi[i]) * (1.0 - c.r)
			warna[i] = c


func h_di(x: float, z: float) -> float:
	var fx := clampf((x - x0) / SEL, 0, nx - 1.001)
	var fz := clampf((z - z0) / SEL, 0, nz - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	fx -= ix
	fz -= iz
	var a := tinggi[iz * nx + ix]
	var b := tinggi[iz * nx + ix + 1]
	var c := tinggi[(iz + 1) * nx + ix]
	var d := tinggi[(iz + 1) * nx + ix + 1]
	return a + (b - a) * fx + (d - b) * fz if fx > fz else a + (d - c) * fx + (c - a) * fz


func normal_di(x: float, z: float) -> Vector3:
	return Vector3(h_di(x - 2, z) - h_di(x + 2, z), 4.0, h_di(x, z - 2) - h_di(x, z + 2)).normalized()


func mat_shader(nama: String, tex: Dictionary, par: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(D + "shader/%s.gdshader" % nama)
	for k in tex:
		m.set_shader_parameter(k, Bahan._tex(tex[k]))
	for k in par:
		m.set_shader_parameter(k, par[k])
	return m


func _buat_medan() -> void:
	var mat := mat_shader("medan", {"rumput_d": "rumput_d", "rumput_n": "rumput_n", "tanah_d": spek.get("tanah", "tanah_d"), "batu_d": "batu_d", "hutan_d": "hutan_d", "derau": "derau"})
	mat.resource_name = "medan"
	for k: String in spek.get("rona", {}):
		mat.set_shader_parameter(k, Vector3(spek.rona[k][0], spek.rona[k][1], spek.rona[k][2]))
	var induk := Node3D.new()
	induk.name = "Medan"
	tambah(induk)
	var C := int(spek.get("keping_medan", 40)) if simpul.is_empty() else 80      # kota datar: kepingan lebih besar dan lebih jarang
	var kali := 1 if simpul.is_empty() else 2
	for cz in ceili((nz - 1) / float(C)):
		for cx in ceili((nx - 1) / float(C)):
			for lod in [1, 2]:
				var mesh := _kepingan(cx * C, cz * C, mini((cx + 1) * C, nx - 1), mini((cz + 1) * C, nz - 1), lod * kali)
				mesh.surface_set_material(0, mat)
				var mi := MeshInstance3D.new()
				mi.mesh = mesh
				mi.name = "K%d_%d_%d" % [cx, cz, lod]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if lod == 1:
					mi.visibility_range_end = 230.0
					mi.set_meta("kel", "medan_dekat")
				else:
					mi.visibility_range_begin = 230.0
					mi.set_meta("kel", "medan_jauh")
				tambah(mi, induk)
				if lod == 1:
					_tabrakan(mesh.get_faces(), "rumput", induk)


func _kepingan(ax: int, az: int, bx: int, bz: int, lod: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := int(ceil((bx - ax) / float(lod))) + 1
	var h := int(ceil((bz - az) / float(lod))) + 1
	for j in h:
		for i in w:
			var ix := mini(ax + i * lod, bx)
			var iz := mini(az + j * lod, bz)
			var x := x0 + ix * SEL
			var z := z0 + iz * SEL
			st.set_color(warna[iz * nx + ix])
			st.set_normal(normal_di(x, z))
			st.set_tangent(Plane(1, 0, 0, 1))
			st.set_uv(Vector2(x, z))
			var y := tinggi[iz * nx + ix]
			if lod > 1 and simpul.is_empty() and dari_tepi(x, z) < 5.5:
				y -= 0.35
			st.add_vertex(Vector3(x, y, z))
	for j in h - 1:
		for i in w - 1:
			var a := j * w + i
			for k in [a, a + 1, a + w + 1, a, a + w + 1, a + w]:
				st.add_index(k)
	if lod > 1:     # rok menutup celah antar-LOD
		var dasar := w * h
		var tepi: Array[int] = []
		for i in w: tepi.append(i)
		for j in range(1, h): tepi.append(j * w + w - 1)
		for i in range(w - 2, -1, -1): tepi.append((h - 1) * w + i)
		for j in range(h - 2, -1, -1): tepi.append(j * w)
		for e in tepi:
			var ix := mini(ax + (e % w) * lod, bx)
			var iz := mini(az + (e / w) * lod, bz)
			st.set_color(warna[iz * nx + ix])
			st.set_normal(Vector3.UP)
			st.set_tangent(Plane(1, 0, 0, 1))
			st.add_vertex(Vector3(x0 + ix * SEL, tinggi[iz * nx + ix] - 4.0, z0 + iz * SEL))
		for k in tepi.size() - 1:
			for q in [tepi[k], dasar + k, tepi[k + 1], tepi[k + 1], dasar + k, dasar + k + 1]:
				st.add_index(q)
	return st.commit()


func _tabrakan(faces: PackedVector3Array, permukaan: String, induk: Node = null) -> void:
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.set_meta("permukaan", permukaan)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	sb.add_child(cs)
	tambah(sb, induk)


func _buat_jalan() -> void:
	if not simpul.is_empty():
		isi.jalan()
		return
	var tex := {"aspal_d": "aspal_d", "aspal_n": "aspal_n", "tanah_d": spek.get("bahu", "tanah_jalan_d"), "derau": "derau"}
	var m_aspal := mat_shader("jalan", tex, {"setengah": jalur.lebar * 0.5})
	m_aspal.resource_name = "jalan_aspal"
	var m_tanah := mat_shader("jalan_tanah", {"tanah_d": spek.get("bahu", "tanah_jalan_d"), "tanah_n": "tanah_jalan_n", "rumput_d": "rumput_d", "derau": "derau"}, {"setengah": jalur.lebar * 0.5})
	m_tanah.resource_name = "jalan_tanah"
	var induk := Node3D.new()
	induk.name = "Jalan"
	tambah(induk)
	var n := jalur.titik.size()
	var w := jalur.lebar * 0.5
	# penampang: [x, y]; sedikit melengkung (punggung jalan) + bahu
	var pen := [[-w - 2.5, -0.42], [-w - 1.6, -0.10], [-w - 0.1, -0.03], [-w * 0.5, 0.03], [0.0, 0.05], [w * 0.5, 0.03], [w + 0.1, -0.03], [w + 1.6, -0.10], [w + 2.5, -0.42]]
	var L := int(spek.get("keping_jalan", 60))
	var i0 := 0
	while i0 < n:
		var jn := jalur.jenis[i0]
		var i1 := i0
		while i1 < n and i1 < i0 + L and jalur.jenis[i1] == jn:
			i1 += 1
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(i0, i1 + 1):
			var s := i * jalur.langkah
			var c := jalur.di(s)
			var t := jalur.arah(s)
			var k := Vector3(-t.z, 0, t.x).normalized()
			var jb := di_jembatan(s)
			for q in pen:
				var px: float = clampf(q[0], -w - 0.4, w + 0.4) if jb else q[0]
				var py: float = q[1] if not jb else maxf(q[1], -0.03)
				if jn == 1:    # jalan tanah: alur roda dan gelombang
					var ax := absf(px)
					if ax < w:
						py += 0.035 * noise.get_noise_2d(px * 30.0, s * 22.0) - 0.035
				st.set_normal((k.cross(t)).normalized() * (1.0 if k.cross(t).y > 0 else -1.0))
				st.set_tangent(Plane(k.x, k.y, k.z, 1))
				st.set_uv(Vector2(px, s))
				st.set_color(Color.WHITE)
				st.add_vertex(c + k * px + Vector3.UP * py)
		var m := pen.size()
		for i in i1 - i0:
			for j in m - 1:
				var a := i * m + j
				for q in [a, a + m, a + 1, a + 1, a + m, a + m + 1]:
					st.add_index(q)
		var mesh := st.commit()
		mesh.surface_set_material(0, m_tanah if jn == 1 else m_aspal)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.name = "J%d" % i0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tambah(mi, induk)
		_tabrakan(mesh.get_faces(), "tanah" if jn == 1 else "aspal", induk)
		i0 = i1
	_buat_jalan_cabang(induk)


## Jalan cabang tanah: mulutnya melebar dan menyelip di bawah tepi jalan utama.
func _buat_jalan_cabang(induk: Node) -> void:
	var w := float(spek.lebar_cabang) * 0.5
	var mat := mat_shader("jalan_tanah", {"tanah_d": spek.get("bahu", "tanah_jalan_d"), "tanah_n": "tanah_jalan_n", "rumput_d": "rumput_d", "derau": "derau"}, {"setengah": w})
	mat.resource_name = "jalan_cabang"
	var wu := jalur.lebar * 0.5
	var pen := [[-1.0, -2.0, -0.40], [-1.0, -0.9, -0.12], [-1.0, 0.0, -0.02], [-0.5, 0.0, 0.02], [0.0, 0.0, 0.04], [0.5, 0.0, 0.02], [1.0, 0.0, -0.02], [1.0, 0.9, -0.12], [1.0, 2.0, -0.40]]
	for ci in cabang.size():
		var j: Jalur = cabang[ci]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var s := wu - 0.6
		var n := 0
		while s <= j.panjang + 0.01:
			var c := j.di(s)
			var t := j.arah(s)
			t.y = 0
			t = t.normalized()
			var k := Vector3(-t.z, 0, t.x)
			var lb := w + 3.0 * (1.0 - smoothstep(wu - 0.6, wu + 7.0, s))
			var dkt := 1.0 - smoothstep(wu + 0.5, wu + 6.0, s)
			for q in pen:
				var px: float = q[0] * lb + q[1]
				var v: Vector3 = c + k * px
				var y: float = c.y + q[2]
				if dkt > 0.0:
					var sm := jalur.terdekat(v, j.simpang)
					y = lerpf(y, jalur.di(sm).y - 0.02 + maxf(q[2], -0.12) * 0.5 - (0.07 if s < wu + 0.2 else 0.0), dkt)
				if absf(q[0]) < 0.9:
					y += 0.03 * noise.get_noise_2d(px * 30.0, s * 22.0 + ci * 500.0)
				st.set_normal(Vector3.UP)
				st.set_tangent(Plane(k.x, k.y, k.z, 1))
				st.set_uv(Vector2(q[0] * w + q[1], s + ci * 37.0))
				st.set_color(Color.WHITE)
				st.add_vertex(Vector3(v.x, y, v.z))
			if n > 0:
				for e in pen.size() - 1:
					var a := (n - 1) * pen.size() + e
					for q in [a, a + pen.size(), a + 1, a + 1, a + pen.size(), a + pen.size() + 1]:
						st.add_index(q)
			n += 1
			s += 1.0 if s < wu + 8.0 else 2.0
		var mesh := st.commit()
		mesh.surface_set_material(0, mat)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.name = "Cabang%d" % ci
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tambah(mi, induk)
		_tabrakan(mesh.get_faces(), "tanah", induk)


func _buat_teras() -> void:
	var t: Dictionary = spek.teras
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vi := 0
	var langkah := 6.0
	var nn := int((t.x1 - t.x0) / langkah)
	for k in int(t.jumlah):
		var lev: float = t.atas - k * float(t.turun)
		for i in nn + 1:
			var x: float = t.x0 + i * langkah
			var za := _teras_z(k, x)
			var zb := _teras_z(k + 1, x)
			# datar, pematang, dinding turun
			var pr := [[za - 0.15, lev, 0.35], [zb - 1.1, lev, 0.35], [zb - 0.95, lev + 0.30, 0.0], [zb - 0.45, lev + 0.30, 0.0], [zb + 0.05, lev - float(t.turun) - 0.15, 0.25]]
			for q in pr:
				st.set_uv(Vector2(x, q[0]))
				st.set_color(Color(q[2], 0, 0, 1))
				st.set_tangent(Plane(1, 0, 0, 1))
				st.add_vertex(Vector3(x, q[1], q[0]))
			if i > 0:
				for j in 4:
					var a := vi - 5 + j
					for q in [a, a + 5, a + 1, a + 1, a + 5, a + 6]:
						st.add_index(q)
			vi += 5
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, (akar.get_node("Medan").get_child(0) as MeshInstance3D).mesh.surface_get_material(0))
	var mi := MeshInstance3D.new()
	mi.name = "Teras"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tambah(mi)
	_tabrakan(mesh.get_faces(), "rumput")
	# air petak yang baru ditanami (petak selang-seling)
	var air := SurfaceTool.new()
	air.begin(Mesh.PRIMITIVE_TRIANGLES)
	vi = 0
	for k in int(t.jumlah):
		var lev: float = t.atas - k * float(t.turun) + 0.07
		for i in nn + 1:
			var x: float = t.x0 + i * langkah
			var isi: bool = petak_air(k, x)
			for z in [_teras_z(k, x) + 0.1, _teras_z(k + 1, x) - 1.02]:
				air.set_normal(Vector3.UP)
				air.add_vertex(Vector3(x, lev, z))
			if i > 0 and isi:
				for q in [vi - 2, vi, vi - 1, vi - 1, vi, vi + 1]:
					air.add_index(q)
			vi += 2
	var am := air.commit()
	am.surface_set_material(0, mat_shader("air", {"derau": "derau"}, {"warna": Color(0.16, 0.15, 0.10), "arus": Vector2.ZERO}))
	var ami := MeshInstance3D.new()
	ami.name = "AirSawah"
	ami.mesh = am
	ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tambah(ami)


func petak_air(k: int, x: float) -> bool:
	return (k * 7 + int(floorf((x + 200.0) / 36.0)) * 3) % 5 < 2


func _buat_air() -> void:
	var a: Dictionary = spek.air
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y: float = a.tinggi
	var b := []
	# bidang air per sel 8 m di dalam sungai/telaga (tepi tertutup tanah)
	var x := x0
	while x < x0 + (nx - 1) * SEL and pesisir.is_empty():
		var z := z0
		while z < z0 + (nz - 1) * SEL:
			if jarak_sungai(x + 4, z + 4) < 9.0 and h_di(x + 4, z + 4) < y + 2.5:
				for q in [[0, 0], [8, 0], [8, 8], [0, 0], [8, 8], [0, 8]]:
					st.set_normal(Vector3.UP)
					st.add_vertex(Vector3(x + q[0], y, z + q[1]))
				b.append(1)
			z += 8.0
		x += 8.0
	if not pesisir.is_empty():
		_air_laut(st, y)
	if b.is_empty() and pesisir.is_empty():
		return
	st.index()
	var m := st.commit()
	var mat := mat_shader("air" if pesisir.is_empty() else "laut", {"derau": "derau"})
	mat.resource_name = "air"
	m.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "Air"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tambah(mi)
	print("sel air: ", b.size())


## Laut, muara, dan telaga dalam satu mesh; COLOR.r = kedalaman / 4 m (warna dan buih di shader).
func _air_laut(st: SurfaceTool, y: float) -> void:
	st.set_normal(Vector3.UP)
	var X := x0 + (nx - 1) * SEL
	var Z := z0 + (nz - 1) * SEL
	var x := x0
	while x < X:
		var z := z0
		while z < Z:
			var d := jarak_sungai(x + 8, z + 8)
			if d < 16.0:
				var g := 4.0 if d > -24.0 else 16.0      # rapat hanya di dekat pantai (warna dangkal dan buih)
				for a in int(16.0 / g):
					for b in int(16.0 / g):
						if g < 16.0 and jarak_sungai(x + (a + 0.5) * g, z + (b + 0.5) * g) > 6.0:
							continue
						for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
							var u: float = x + (a + q[0]) * g
							var v: float = z + (b + q[1]) * g
							st.set_color(Color(clampf((y - h_di(u, v)) / 4.0, 0.0, 1.0), 0, 0, 1))
							st.add_vertex(Vector3(u, y, v))
			z += 16.0
		x += 16.0
	st.set_color(Color(1, 0, 0, 1))
	for k: Array in [[-1600.0, Z, 1600.0, 1700.0], [-1600.0, -60.0, x0, Z], [X, -60.0, 1600.0, Z]]:
		for i in 8:      # dipotong supaya kabut dan pantulan halus
			var a := lerpf(k[0], k[2], i / 8.0)
			var b := lerpf(k[0], k[2], (i + 1) / 8.0)
			for q in [[a, k[1]], [b, k[1]], [b, k[3]], [a, k[1]], [b, k[3]], [a, k[3]]]:
				st.add_vertex(Vector3(q[0], y - 0.02, q[1]))


func _buat_gunung() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nn := 96
	var c := Vector2((spek.batas[0] + spek.batas[2]) * 0.5, (spek.batas[1] + spek.batas[3]) * 0.5)
	var pr := [[560.0, 10.0], [700.0, 0.45], [860.0, 1.0], [1000.0, 0.55]]
	for i in nn + 1:
		var a := TAU * (i % nn) / nn
		var d := Vector2(cos(a), sin(a))
		var h := 95.0 + 85.0 * noise.get_noise_2d(d.x * 260, d.y * 260 + 500) + 45.0 * noise.get_noise_2d(d.x * 900, d.y * 900)
		var gg := maxf(0.0, 1.0 - absf(wrapf(a + 1.9, -PI, PI)) / 0.42)     # satu gunung berapi khas
		h += 250.0 * pow(gg, 1.35) * (1.0 if gg < 0.93 else 0.93)
		var darat := 1.0 if pesisir.is_empty() else 1.0 - smoothstep(-0.12, 0.10, d.y)
		h *= float(spek.get("gunung", 1.0))
		for q in pr:
			var hh: float = q[1] if q[1] > 2.0 else h * q[1] * (1.0 + 0.25 * noise.get_noise_2d(d.x * q[0] * 3, d.y * q[0] * 3))
			hh = lerpf(-30.0, hh, darat)
			st.set_color(Color(0, 0.05, 0.8, 0.85))
			st.set_uv(d * q[0])
			st.add_vertex(Vector3(c.x + d.x * q[0], hh, c.y + d.y * q[0]))
	for i in nn:
		for j in 3:
			var a := i * 4 + j
			for q in [a, a + 1, a + 4, a + 4, a + 1, a + 5]:
				st.add_index(q)
	var dasar := (nn + 1) * 4
	for pl: Array in spek.get("laut", {}).get("pulau", []):      # pulau di kaki langit [x, z, jari, tinggi]
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			for r in 4:
				var f: float = [1.0, 0.72, 0.36, 0.0][r]
				var g := noise.get_noise_2d(cos(a) * 160.0 * f + pl[0], sin(a) * 160.0 * f + pl[1])
				st.set_color(Color(0.9 if r == 0 else 0.0, 0.05, 0.7, 0.9))
				st.set_uv(Vector2(cos(a), sin(a)) * pl[2])
				st.add_vertex(Vector3(pl[0] + cos(a) * pl[2] * f * (1.0 + g * 0.5), -1.0 if r == 0 else pl[3] * (1.0 - f) * (1.0 + g) + 2.0, pl[1] + sin(a) * pl[2] * f * 0.7))
		for i in 24:
			for j in 3:
				var a := dasar + i * 4 + j
				for q in [a, a + 1, a + 4, a + 4, a + 1, a + 5]:
					st.add_index(q)
		dasar += 100
	st.generate_normals()
	st.generate_tangents()
	var m := st.commit()
	m.surface_set_material(0, (akar.get_node("Medan").get_child(0) as MeshInstance3D).mesh.surface_get_material(0))
	var mi := MeshInstance3D.new()
	mi.name = "Gunung"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tambah(mi)


func _simpan(id: String) -> void:
	var dir := D + "peta/" + id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for n in akar.find_children("*", "", true, false):
		n.owner = akar
	var ps := PackedScene.new()
	ps.pack(akar)
	var e := ResourceSaver.save(ps, dir + "/dunia.scn", ResourceSaver.FLAG_COMPRESS)
	var t := []
	for p in jalur.titik:
		t.append_array([snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)])
	var tempat := {}
	for p in pads:
		if p.hias or p.umum:
			continue
		var d: Dictionary = p.t
		tempat[d.id] = {"nama": d.nama, "jenis": d.jenis, "s": p.s, "jalan": p.jalan, "sisi": p.sisi, "pos": [p.pos.x, p.pos.y, p.pos.z], "arah": [p.arah.x, p.arah.z], "uk": [p.uk.x, p.uk.y], "npc": d.npc, "npc_nama": d.npc_nama,
			"npc_pos": p.get("npc_pos", [])}
	var cb := []
	for i in cabang.size():
		var q := []
		for v: Vector3 in cabang[i].titik:
			q.append_array([snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)])
		cb.append({"id": spek.cabang[i].id, "nama": spek.cabang[i].nama, "titik": q, "langkah": 2.0, "lebar": cabang[i].lebar, "tutup": cabang[i].tutup, "simpang": cabang[i].simpang, "aspal": spek.cabang[i].get("aspal", false), "tembus": spek.cabang[i].get("tembus", false), "bundar": cabang[i].bundar})
		cb[-1].langkah = cabang[i].langkah
	var um := {}
	for p in pads:
		if p.umum and p.t.has("nama"):
			um[p.t.id] = {"nama": p.t.nama, "jenis": p.t.jenis, "pos": [p.pos.x, p.pos.y, p.pos.z], "arah": [p.arah.x, p.arah.z], "uk": [p.uk.x, p.uk.y]}
	var js := {"cabang": cb, "umum": um, "wajah": spek.get("wajah", {}), "orang": spek.get("orang", []), "pejalan": spek.get("pejalan", []), "ayam": spek.get("ayam", []), "kucing": spek.get("kucing", []), "unggas": spek.get("unggas", "burung"), "campur": spek.get("campur", []), "pejalan_lain": spek.get("pejalan_lain", []), "warga_jalan": akar.get_meta("warga_jalan", []), "lintas": spek.get("lintas", []).map(func(v: float) -> float: return s_dari_t(v)), "gembala": akar.get_meta("gembala", []), "id": id, "panjang": jalur.panjang, "langkah": jalur.langkah, "lebar": jalur.lebar, "jenis": Array(jalur.jenis), "titik": t, "tempat": tempat, "awal": spek.awal.tempat, "batas": spek.batas, "lampu": akar.get_meta("lampu", [])}
	if not simpul.is_empty():
		js["simpul"] = simpul.map(func(e: Array) -> Array: return [e[0], e[1]])
		js["bundar"] = jalur.bundar
		js["nama_utama"] = spek.nama_utama
		js["lampu_lalin"] = akar.get_meta("lampu_lalin", [])
	var f := FileAccess.open(dir + "/jalur.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(js))
	f.close()
	print("simpan: ", error_string(e), "  dunia.scn ", FileAccess.get_file_as_bytes(dir + "/dunia.scn").size() / 1024, " KB")
