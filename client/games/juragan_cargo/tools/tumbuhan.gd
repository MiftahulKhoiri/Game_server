extends RefCounted
## Mesh tumbuhan: semua memakai satu atlas (assets/tekstur/flora.png) dan satu bahan, supaya seluruh tumbuhan
## satu petak bisa digabung menjadi satu mesh. Versi jauh = papan menghadap kamera (assets/tekstur/pohon_jauh.png).

# petak atlas 4x4
const UBIN := {"daun_a": 0, "daun_b": 1, "daun_apel": 2, "bambu": 3, "pelepah": 4, "padi": 5, "sayur": 6, "rumput": 7, "bunga": 8,
	"kulit_kayu": 9, "kulit_kelapa": 10, "polos": 11, "semak": 12, "padi_tua": 13, "kembang": 14}
# urutan kolom atlas jauh + ukuran papan (lebar, tinggi) meter
const JAUH := {"pohon_a": [0, 6.6, 8.6], "pohon_b": [1, 6.4, 10.6], "pohon_c": [2, 5.2, 11.4], "mangga": [3, 8.4, 7.6], "apel": [4, 4.0, 4.2], "kelapa": [5, 8.6, 11.0],
	"pisang": [6, 4.6, 4.4], "bambu": [7, 7.4, 9.4]}

var rng := RandomNumberGenerator.new()
var _cache: Dictionary = {}
var _st: SurfaceTool
var _ubin := 11
var _bagi := Vector2(0, 1)      # bagian u di dalam petak (pelepah kelapa/pisang berbagi satu petak)


## Mesh dekat (satu permukaan, tanpa bahan).
func bentuk(jenis: String) -> ArrayMesh:
	if _cache.has(jenis):
		return _cache[jenis]
	rng.seed = hash(jenis)
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match jenis:
		"pohon_a": _pohon("daun_b", 3.6, [[0, 5.4, 0, 1.9], [1.35, 4.5, 0.4, 1.35], [-1.2, 4.7, 0.7, 1.4], [0.1, 4.3, -1.4, 1.3], [0.2, 6.7, 0.1, 1.3]], 92, 1.35)
		"pohon_b": _pohon("daun_a", 5.0, [[0, 7.0, 0, 1.9], [1.2, 5.8, 0.6, 1.3], [-1.3, 6.1, -0.2, 1.3], [0.2, 5.6, -1.2, 1.2], [0.1, 8.6, 0.2, 1.35]], 96, 1.35)
		"pohon_c": _pohon("daun_b", 6.5, [[0, 9.2, 0, 1.4], [0.5, 7.7, 0.4, 1.5], [-0.6, 6.4, -0.3, 1.4], [0.1, 10.3, 0, 0.8]], 78, 1.25)
		"mangga": _pohon("daun_a", 2.3, [[0, 4.6, 0, 2.3], [2.2, 3.7, 0.5, 1.5], [-2.0, 3.8, 0.9, 1.6], [0.4, 3.5, -2.1, 1.5], [-0.5, 3.6, 2.1, 1.4]], 112, 1.5)
		"apel": _pohon("daun_apel", 1.2, [[0, 2.7, 0, 1.15], [0.95, 2.15, 0.2, 0.75], [-0.8, 2.2, 0.5, 0.8], [0.1, 2.1, -0.9, 0.75]], 54, 0.95)
		"kelapa": _kelapa()
		"pisang": _pisang()
		"bambu": _bambu()
		"semak": _semak("semak", 8, 0.95)
		"kembang": _semak("kembang", 8, 1.05)
		"padi": _kartu_silang("padi", 1.35, 0.85, 2)
		"padi_tua": _kartu_silang("padi_tua", 1.35, 0.85, 2)
		"sayur": _kartu_silang("sayur", 0.75, 0.50, 2)
		"rumput": _kartu_silang("rumput", 1.0, 0.42, 2)
		"bunga": _kartu_silang("bunga", 1.0, 0.45, 2)
	_st.index()
	var m := _st.commit()
	_st = null
	_cache[jenis] = m
	return m


func _pakai(u: String, a := 0.0, b := 1.0) -> void:
	_ubin = UBIN[u]
	_bagi = Vector2(a, b)


func _v(p: Vector3, n: Vector3, u: float, v: float, c: Color) -> void:
	var e := 0.008
	var uu := lerpf(_bagi.x + e, _bagi.y - e, clampf(u, 0, 1))
	var vv := lerpf(e, 1.0 - e, clampf(v, 0, 1))
	_st.set_normal(n)
	_st.set_uv(Vector2((_ubin % 4 + uu) * 0.25, (_ubin / 4 + vv) * 0.25))
	_st.set_color(c)
	_st.add_vertex(p)


func _batang(titik: Array, jari: Array, seg: int, warna := Color(1, 1, 1, 0)) -> void:
	for i in titik.size() - 1:
		var arah: Vector3 = (titik[i + 1] - titik[i]).normalized()
		var sx: Vector3 = arah.cross(Vector3.BACK if absf(arah.z) < 0.9 else Vector3.RIGHT).normalized()
		var sz: Vector3 = arah.cross(sx)
		for k in seg:
			var q := []
			for e in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k + 1]]:
				var a: float = TAU * float(e[1] % seg) / seg
				var d: Vector3 = sx * cos(a) + sz * sin(a)
				q.append([titik[e[0]] + d * float(jari[e[0]]), d, Vector2(float(e[1]) / seg, float(e[0] - i))])
			for o in [0, 2, 1, 0, 3, 2]:
				_v(q[o][0], q[o][1], q[o][2].x, q[o][2].y, warna)


func _kartu(c: Vector3, kanan: Vector3, atas: Vector3, w: float, h: float, pusat: Vector3, ao: float, goyang: float) -> void:
	var v := [c - kanan * w * 0.5 - atas * h * 0.5, c + kanan * w * 0.5 - atas * h * 0.5, c + kanan * w * 0.5 + atas * h * 0.5, c - kanan * w * 0.5 + atas * h * 0.5]
	var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	for i in [0, 2, 1, 0, 3, 2]:
		var n: Vector3 = ((v[i] - pusat).normalized() + Vector3.UP * 0.35).normalized()
		_v(v[i], n, uv[i].x, uv[i].y, Color(ao, ao, ao, goyang))


## Pohon berdaun kecil: beberapa gumpal tajuk [x, y, z, jari], n kartu daun, uk = ukuran kartu.
func _pohon(daun: String, cabang_y: float, gumpal: Array, n: int, uk: float) -> void:
	var puncak: float = gumpal[0][1]
	var rb := puncak * 0.026 + 0.04
	_pakai("kulit_kayu")
	_batang([Vector3(0, -0.3, 0), Vector3(0.05, cabang_y * 0.5, 0.03), Vector3(-0.03, cabang_y, 0.05), Vector3(0.04, puncak, 0)], [rb * 1.5, rb, rb * 0.85, rb * 0.3], 6)
	var tengah := Vector3.ZERO
	var luas := 0.0
	for g in gumpal:
		tengah += Vector3(g[0], g[1], g[2]) * float(g[3])
		luas += float(g[3]) * float(g[3])
	var jr := 0.0
	for g in gumpal:
		jr += float(g[3])
	tengah /= jr
	for i in range(1, gumpal.size()):
		var g: Array = gumpal[i]
		var y0 := cabang_y * (0.72 + 0.09 * i)
		_batang([Vector3(0, y0, 0), Vector3(g[0] * 0.5, lerpf(y0, g[1], 0.55), g[2] * 0.5), Vector3(g[0], g[1], g[2])], [rb * 0.5, rb * 0.32, rb * 0.12], 4)
	_pakai(daun)
	var bawah := 1e9
	var atas := -1e9
	for g in gumpal:
		bawah = minf(bawah, g[1] - g[3])
		atas = maxf(atas, g[1] + g[3])
	for g in gumpal:
		var c0 := Vector3(g[0], g[1], g[2])
		var r: float = g[3]
		var jml := maxi(6, int(round(n * r * r / luas)))
		for i in jml:
			var y := 1.0 - 1.8 * (i + 0.5) / jml
			var a := i * 2.39996 + rng.randf_range(-0.3, 0.3)
			var rr := sqrt(maxf(0.0, 1.0 - y * y))
			var d := Vector3(cos(a) * rr, y * 0.86, sin(a) * rr)
			var dalam := rng.randf_range(0.62, 1.0)
			var c := c0 + d * r * dalam
			var hadap := (d + Vector3(rng.randf_range(-0.55, 0.55), rng.randf_range(-0.1, 0.6), rng.randf_range(-0.55, 0.55))).normalized()
			var kn := hadap.cross(Vector3.UP).normalized()
			if kn.length() < 0.5:
				kn = Vector3.RIGHT
			var at := kn.cross(hadap).normalized()
			var pt := Basis(hadap, rng.randf_range(-1.0, 1.0))
			var ao := clampf(0.42 + 0.42 * (c.y - bawah) / (atas - bawah) + 0.24 * (dalam - 0.6) / 0.4 + 0.12 * d.y, 0.38, 1.08)
			var s := uk * rng.randf_range(0.85, 1.15)
			_kartu(c, pt * kn, pt * at, s, s, tengah.lerp(c0, 0.45) - Vector3.UP * r * 0.4, ao, 0.7)


## Pita lengkung untuk pelepah: V dangkal, beberapa ruas.
func _pita(pangkal: Vector3, arah: Vector3, pj: float, lebar: float, naik: float, jatuh: float, ruas: int, lekuk: float, ao: float) -> void:
	var sm := arah.cross(Vector3.UP).normalized()
	var lalu := []
	for i in ruas + 1:
		var t := float(i) / ruas
		var c := pangkal + arah * pj * (t - 0.22 * jatuh * t * t) + Vector3.UP * pj * (naik * t - jatuh * t * t)
		var kini := [c - sm * lebar * 0.5 - Vector3.UP * lebar * lekuk, c, c + sm * lebar * 0.5 - Vector3.UP * lebar * lekuk]
		if i > 0:
			for s in 2:
				var q := [lalu[s], kini[s], kini[s + 1], lalu[s + 1]]
				var t0 := t - 1.0 / ruas
				var uv := [Vector2(s * 0.5, 1.0 - t0), Vector2(s * 0.5, 1.0 - t), Vector2(s * 0.5 + 0.5, 1.0 - t), Vector2(s * 0.5 + 0.5, 1.0 - t0)]
				var n := (Vector3.UP + arah * 0.35 + sm * (s * 2 - 1) * 0.35).normalized()
				for k in [0, 1, 2, 0, 2, 3]:
					_v(q[k], n, uv[k].x, uv[k].y, Color(ao, ao, ao, t * 1.4))
		lalu = kini


func _kelapa() -> void:
	var pt := []
	var jr := []
	for i in 6:
		var t := i / 5.0
		pt.append(Vector3(1.1 * t * t, -0.3 + 8.3 * t, 0.25 * sin(t * 2.0)))
		jr.append(lerpf(0.22, 0.11, minf(1.0, t * 1.5)) * (1.4 if i == 0 else 1.0))
	_pakai("kulit_kelapa")
	_batang(pt, jr, 5)
	var pc: Vector3 = pt[-1]
	_pakai("polos")
	for i in 3:      # buah
		var a := TAU * i / 3.0
		_bola(pc + Vector3(cos(a) * 0.22, -0.28, sin(a) * 0.22), 0.15, Color(0.20, 0.28, 0.06, 0) if i > 0 else Color(0.35, 0.22, 0.07, 0))
	_pakai("pelepah", 0.0, 0.5)
	for i in 15:
		var a := i * 2.39996
		var h := i / 15.0
		_pita(pc, Vector3(cos(a), 0, sin(a)), 3.4 + rng.randf() * 0.5, 1.2, lerpf(0.95, 0.05, h), lerpf(0.75, 0.62, h), 4, 0.22, lerpf(1.08, 0.70, h))


func _bola(c: Vector3, r: float, w: Color) -> void:
	for s in 5:
		for q in 3:
			var pp := []
			for e in [[q, s], [q + 1, s], [q + 1, s + 1], [q, s + 1]]:
				var f := PI * float(e[0]) / 3.0
				var g := TAU * float(e[1] % 5) / 5.0
				pp.append(Vector3(sin(f) * cos(g), cos(f), sin(f) * sin(g)))
			for k in [0, 1, 2, 0, 2, 3]:
				_v(c + pp[k] * r, pp[k], 0.5, 0.5, w)


func _pisang() -> void:
	_pakai("polos")
	for b in 3:      # serumpun: satu besar, dua anakan
		var o: Vector3 = [Vector3.ZERO, Vector3(0.7, 0, 0.35), Vector3(-0.55, 0, 0.6)][b]
		var s: float = [1.0, 0.68, 0.5][b]
		_pakai("polos")
		_batang([o + Vector3(0, -0.2, 0), o + Vector3(0.02, 1.0, 0) * s, o + Vector3(0, 2.0, 0.02) * s], [0.15 * s, 0.12 * s, 0.07 * s], 6, Color(0.20, 0.26, 0.09, 0))
		_pakai("pelepah", 0.5, 1.0)
		for i in [8, 6, 5][b]:
			var a: float = i * 2.39996 + b
			var h: float = i / 9.0
			_pita(o + Vector3(0, 1.9, 0) * s, Vector3(cos(a), 0, sin(a)), (1.75 + rng.randf() * 0.4) * s, 0.62 * s, lerpf(1.25, 0.35, h), lerpf(0.75, 0.85, h), 4, 0.16, lerpf(1.08, 0.74, h))


func _bambu() -> void:
	for i in 13:
		var a := i * 2.39996
		var r := 0.16 * sqrt(float(i))
		var o := Vector3(cos(a) * r, 0, sin(a) * r)
		var luar := Vector3(cos(a), 0, sin(a)) * (0.25 + r * 1.9)
		var h := rng.randf_range(6.2, 8.4)
		var g := rng.randf_range(0.8, 1.1)
		_pakai("polos")
		_batang([o + Vector3(0, -0.2, 0), o + luar * 0.35 + Vector3.UP * h * 0.5, o + luar * 1.3 + Vector3.UP * h * 0.88], [0.055, 0.045, 0.02], 4, Color(0.36 * g, 0.42 * g, 0.12 * g, 0))
		_pakai("bambu")
		for k in 4:
			var t := 0.48 + k * 0.17
			var c := o + luar * (0.4 + t * 0.9) + Vector3.UP * h * t
			var hd := (luar.normalized() + Vector3(rng.randf_range(-0.8, 0.8), 0.25, rng.randf_range(-0.8, 0.8))).normalized()
			var kn := hd.cross(Vector3.UP).normalized()
			_kartu(c, kn, kn.cross(hd).normalized(), 1.75, 1.75, Vector3(0, h * 0.45, 0), clampf(0.45 + t * 0.6, 0.5, 1.05), 1.0)


func _semak(u: String, n: int, s: float) -> void:
	_pakai(u)
	for i in n:
		var a := i * 2.39996
		var h := Vector3(cos(a), 0.45, sin(a)).normalized()
		var kn := h.cross(Vector3.UP).normalized()
		_kartu(Vector3(cos(a) * 0.30, 0.40 + 0.10 * (i % 3), sin(a) * 0.30), kn, kn.cross(h).normalized(), s, s, Vector3(0, -0.2, 0), 0.72 + 0.11 * (i % 3), 0.3)


func _kartu_silang(u: String, w: float, h: float, n: int) -> void:
	_pakai(u)
	for i in n:
		var a := PI * i / n + 0.3
		var kn := Vector3(cos(a), 0, sin(a))
		var v := [-kn * w * 0.5, kn * w * 0.5, kn * w * 0.5 + Vector3.UP * h, -kn * w * 0.5 + Vector3.UP * h]
		var uv := [Vector2(0, 0.99), Vector2(1, 0.99), Vector2(1, 0.01), Vector2(0, 0.01)]
		for k in [0, 2, 1, 0, 3, 2]:
			_v(v[k], Vector3.UP, uv[k].x, uv[k].y, Color(1, 1, 1, 0.8) if k >= 2 else Color(0.90, 0.90, 0.88, 0.0))
