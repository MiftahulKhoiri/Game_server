extends Node3D
## Sepeda buatan sendiri (bentuk dari kode): rangka, roda berjari-jari, engkol, pedal, setang, sadel, keranjang. Depan = -Z.
## Dua mesh: rangka (diam) dan dua roda + engkol (berputar). Total ±2.300 segitiga.

const Bahan := preload("res://games/education_smp/scripts/dunia/bahan.gd")
const R := 0.335
const Z_DEPAN := -0.56
const Z_BELAKANG := 0.50
const ENGKOL := Vector3(0, 0.30, 0.02)

var kayuh := 0.0
var _putar := 0.0
var _roda: Array[MeshInstance3D] = []
var _engkol: MeshInstance3D
var _setang: Node3D
var _st: SurfaceTool


func bangun(cat: Color) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_roda.clear()
	var bh := Bahan.warna(0.38, 0.1)
	var hitam := Color("16181a")
	var krom := Color("b8bcc0")
	_mulai()
	var kepala := Vector3(0, 0.80, -0.36)
	var sadel := Vector3(0, 0.83, 0.20)
	var bk := Vector3(0, R, Z_BELAKANG)
	_pipa(ENGKOL, kepala + Vector3(0, -0.12, 0.03), 0.019, cat)
	_pipa(kepala + Vector3(0, 0.0, 0.0), Vector3(0, 0.62, 0.135), 0.016, cat)
	_pipa(ENGKOL, sadel, 0.017, cat)
	_pipa(sadel + Vector3(0, 0, 0), sadel + Vector3(0, 0.07, 0.02), 0.012, krom)
	for s in [-0.055, 0.055]:
		_pipa(ENGKOL + Vector3(s * 0.6, 0, 0), bk + Vector3(s, 0, 0), 0.010, cat)
		_pipa(Vector3(s * 0.4, 0.66, 0.125), bk + Vector3(s, 0, 0), 0.009, cat)
		_pipa(Vector3(s, 0.70, 0.74), bk + Vector3(s, 0, 0), 0.006, krom)
		_pipa(Vector3(s * 1.3, 0.71, 0.20), Vector3(s * 1.3, 0.71, 0.78), 0.007, krom)
	for z in [0.30, 0.42, 0.54, 0.66, 0.78]:
		_pipa(Vector3(-0.072, 0.71, z), Vector3(0.072, 0.71, z), 0.006, krom)
	_kotak(sadel + Vector3(0, 0.105, 0.04), Vector3(0.15, 0.05, 0.16), hitam)
	_kotak(sadel + Vector3(0, 0.105, -0.075), Vector3(0.06, 0.042, 0.13), hitam)
	_sayap(bk, cat)
	_kotak(Vector3(0, 0.60, 0.845), Vector3(0.055, 0.045, 0.02), Color("c01a14"))
	_pipa(Vector3(0.062, 0.375, 0.0), Vector3(0.062, 0.385, 0.50), 0.010, hitam)      # penutup rantai
	_pipa(Vector3(0.062, 0.235, 0.0), Vector3(0.062, 0.300, 0.50), 0.010, hitam)
	_tambah(_selesai(bh), self)
	_setang = Node3D.new()
	_setang.position = kepala
	add_child(_setang)
	_mulai()
	var dp := Vector3(0, R, Z_DEPAN) - kepala
	_pipa(Vector3(0, 0.10, 0.03), Vector3(0, -0.16, -0.045), 0.020, cat)
	for s in [-0.05, 0.05]:
		_pipa(Vector3(s, -0.16, -0.045), dp + Vector3(s, 0, 0), 0.011, cat)
	_pipa(Vector3(-0.05, -0.16, -0.045), Vector3(0.05, -0.16, -0.045), 0.014, cat)
	_pipa(Vector3(0, 0.10, 0.03), Vector3(0, 0.17, 0.02), 0.014, krom)
	for s in [-1.0, 1.0]:
		_pipa(Vector3(0, 0.17, 0.02), Vector3(s * 0.15, 0.24, 0.0), 0.011, krom)
		_pipa(Vector3(s * 0.15, 0.24, 0.0), Vector3(s * 0.27, 0.245, 0.09), 0.011, krom)
		_pipa(Vector3(s * 0.25, 0.245, 0.075), Vector3(s * 0.285, 0.243, 0.19), 0.016, hitam)
	_sayap(dp, cat)
	var k0 := Vector3(0, 0.10, -0.17)       # keranjang kawat
	for y in [0.0, 0.08, 0.16]:
		var l: float = 0.13 + y * 0.18
		var q := [k0 + Vector3(-l, y, -l * 0.8), k0 + Vector3(l, y, -l * 0.8), k0 + Vector3(l, y, l * 0.8), k0 + Vector3(-l, y, l * 0.8)]
		for i in 4:
			_pipa(q[i], q[(i + 1) % 4], 0.005, krom)
	for i in 14:
		var f := (i % 7) / 6.0 * 2.0 - 1.0
		var z := -1.0 if i < 7 else 1.0
		_pipa(k0 + Vector3(f * 0.13, 0, z * 0.104), k0 + Vector3(f * 0.159, 0.16, z * 0.127), 0.003, krom)
		_pipa(k0 + Vector3(z * 0.13, 0, f * 0.104), k0 + Vector3(z * 0.159, 0.16, f * 0.127), 0.003, krom)
		_pipa(k0 + Vector3(f * 0.13, 0, -0.104), k0 + Vector3(f * 0.13, 0, 0.104), 0.003, krom)
	_kotak(Vector3(0, 0.02, -0.10), Vector3(0.06, 0.06, 0.05), Color("e8e4d0"))
	_tambah(_selesai(bh), _setang)
	_mulai()
	_cincin(R - 0.022, 0.022, hitam)
	_cincin(R - 0.052, 0.011, krom)
	for i in 18:
		var a := TAU * i / 18.0
		_pipa(Vector3((i % 2) * 0.05 - 0.025, 0, 0), Vector3(0, sin(a), cos(a)) * (R - 0.055), 0.0022, krom, 3)
	_pipa(Vector3(-0.05, 0, 0), Vector3(0.05, 0, 0), 0.018, krom)
	var mr := _selesai(bh)
	_roda.append(_tambah(mr, _setang, dp))
	_roda.append(_tambah(mr, self, bk))
	_mulai()
	_pipa(Vector3(-0.07, 0, 0), Vector3(0.07, 0, 0), 0.016, krom)
	_cincin(0.085, 0.010, krom, 0.062)
	for s in [1.0, -1.0]:
		_pipa(Vector3(s * 0.075, 0, 0), Vector3(s * 0.08, 0, -s * 0.16), 0.010, krom)
		_kotak(Vector3(s * 0.125, 0, -s * 0.16), Vector3(0.085, 0.022, 0.07), hitam)
	_engkol = _tambah(_selesai(bh), self, ENGKOL)


## maju: meter yang ditempuh sejak panggilan terakhir; belok: -1..1.
func gerak(maju: float, belok: float, mengayuh: bool) -> void:
	_putar = fmod(_putar + maju / R, TAU)
	for r in _roda:
		r.rotation.x = -_putar
	if mengayuh:
		kayuh = fmod(kayuh + maju / R * 0.42, TAU)
	_engkol.rotation.x = -kayuh
	_setang.rotation.y = lerpf(_setang.rotation.y, belok * 0.4, 0.2)


func _tambah(m: Mesh, induk: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = p
	mi.visibility_range_end = 60.0
	induk.add_child(mi)
	return mi


func _mulai() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


func _selesai(b: Material) -> ArrayMesh:
	_st.index()
	var m := _st.commit()
	m.surface_set_material(0, b)
	return m


func _pipa(a: Vector3, b: Vector3, r: float, c: Color, sisi := 6) -> void:
	var t := (b - a).normalized()
	var u := t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := t.cross(u)
	_st.set_color(c)
	for i in sisi:
		var n0 := u * cos(TAU * i / sisi) + w * sin(TAU * i / sisi)
		var n1 := u * cos(TAU * (i + 1) / sisi) + w * sin(TAU * (i + 1) / sisi)
		for q in [[a, n0], [b, n1], [b, n0], [a, n0], [a, n1], [b, n1]]:
			_st.set_normal(q[1])
			_st.add_vertex(q[0] + q[1] * r)


func _kotak(p: Vector3, uk: Vector3, c: Color) -> void:
	var b := BoxMesh.new()
	b.size = uk
	var a := b.surface_get_arrays(0)
	_st.set_color(c)
	for i in a[Mesh.ARRAY_INDEX]:
		_st.set_normal(a[Mesh.ARRAY_NORMAL][i])
		_st.add_vertex(a[Mesh.ARRAY_VERTEX][i] + p)


func _cincin(r: float, tebal: float, c: Color, x := 0.0) -> void:
	_st.set_color(c)
	const N := 28
	const M := 6
	for i in N:
		for j in M:
			var q := []
			for e in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]:
				var a: float = TAU * (i + e[0]) / N
				var b: float = TAU * (j + e[1]) / M
				var ar := Vector3(0, sin(a), cos(a))
				var n := ar * cos(b) + Vector3.RIGHT * sin(b)
				q.append([ar * r + n * tebal + Vector3.RIGHT * x, n])
			for e in q:
				_st.set_normal(e[1])
				_st.add_vertex(e[0])


## Spatbor di atas roda.
func _sayap(o: Vector3, c: Color) -> void:
	_st.set_color(c)
	for i in 9:
		var a0 := deg_to_rad(20.0 + i * 15.0)
		var a1 := deg_to_rad(20.0 + (i + 1) * 15.0)
		var p := []
		for a in [a0, a1]:
			var ar := Vector3(0, sin(a), cos(a))
			p.append([o + ar * (R + 0.022) + Vector3.LEFT * 0.032, ar])
			p.append([o + ar * (R + 0.022) + Vector3.RIGHT * 0.032, ar])
		for k in [0, 1, 3, 0, 3, 2, 0, 3, 1, 0, 2, 3]:
			_st.set_normal(p[k][1])
			_st.add_vertex(p[k][0])
