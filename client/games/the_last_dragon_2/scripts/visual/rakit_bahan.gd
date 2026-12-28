extends RefCounted
## Perakit mesh berbahan larik (Bahan.padat()): tambah kotak/tabung/bola/bidang/mesh dari banyak bahan, lalu jadi() = SATU mesh.
##   var r := RakitBahan.new()
##   r.kotak(Vector3(2, 1.5, 0.2), Transform3D(Basis(), pos), "batu_dinding")          # UV otomatis seukuran nyata
##   r.tabung(0.1, 0.12, 1.8, Transform3D(...), "papan_gelap", Color(1, 0.9, 0.8))
##   r.pasang(root, "Dinding")
## `rona` dikalikan warna tekstur (1 = apa adanya, sampai 2 = lebih terang); `nyala` 1 = lampu malam, 2 = selalu menyala.
const Bahan = preload("res://games/the_last_dragon_2/scripts/visual/bahan.gd")

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _u := PackedVector2Array()
var _u2 := PackedVector2Array()
var _c := PackedColorArray()
var _t := PackedFloat32Array()


func kosong() -> bool:
	return _v.is_empty()


func _titik(p: Vector3, n: Vector3, t: Vector3, uv: Vector2, l2: Vector2, c: Color) -> void:
	_v.append(p)
	_n.append(n)
	_u.append(uv)
	_u2.append(l2)
	_c.append(c)
	_t.append_array([t.x, t.y, t.z, 1.0])


static func _rona(r: Color, lumut: float) -> Color:
	return Color(clampf(r.r * 0.5, 0, 1), clampf(r.g * 0.5, 0, 1), clampf(r.b * 0.5, 0, 1), lumut)


## Segi empat a-b-c-d (berlawanan jarum jam dilihat dari depan); UV dalam petak dibagi ukuran bahan.
func bidang(a: Vector3, b: Vector3, c: Vector3, d: Vector3, bahan: String, rona := Color.WHITE, nyala := 0.0, uv0 := Vector2.ZERO, lumut := 0.0) -> void:
	var n := (b - a).cross(d - a).normalized()
	var t := (b - a).normalized()
	var s: float = Bahan.UKURAN.get(bahan, 1.0)
	var l2 := Vector2(Bahan.LAPIS[bahan], nyala)
	var col := _rona(rona, lumut)
	var bt := n.cross(t)
	var p := [a, b, c, a, c, d]
	for q: Vector3 in [p[0], p[2], p[1], p[3], p[5], p[4]]:   # Godot: muka depan searah jarum jam
		var o := q - a
		_titik(q, n, t, uv0 + Vector2(o.dot(t), -o.dot(bt)) / s, l2, col)


func kotak(uk: Vector3, xf: Transform3D, bahan: String, rona := Color.WHITE, nyala := 0.0, lumut := 0.0) -> void:
	var h := uk * 0.5
	var acak := Vector2(fposmod(xf.origin.x * 0.37 + xf.origin.y * 0.73, 1.0), fposmod(xf.origin.z * 0.61 + xf.origin.y * 0.17, 1.0))
	for m: Array in [[Vector3.BACK, Vector3.RIGHT], [Vector3.FORWARD, Vector3.LEFT], [Vector3.RIGHT, Vector3.FORWARD], [Vector3.LEFT, Vector3.BACK], [Vector3.UP, Vector3.RIGHT], [Vector3.DOWN, Vector3.RIGHT]]:
		var n: Vector3 = m[0]
		var t: Vector3 = m[1]
		var b := n.cross(t)
		var c := n * h
		var tt := t * absf(t.dot(h))
		var bb := b * absf(b.dot(h))
		bidang(xf * (c - tt - bb), xf * (c + tt - bb), xf * (c + tt + bb), xf * (c - tt + bb), bahan, rona, nyala, acak, lumut)


## Tabung/kerucut tegak (sumbu y lokal), pusat di tengah; `tutup` = tutup atas & bawah.
func tabung(r_atas: float, r_bawah: float, tinggi: float, xf: Transform3D, bahan: String, rona := Color.WHITE, seg := 10, tutup := true, nyala := 0.0, lumut := 0.0) -> void:
	var s: float = Bahan.UKURAN.get(bahan, 1.0)
	var l2 := Vector2(Bahan.LAPIS[bahan], nyala)
	var col := _rona(rona, lumut)
	var kel := maxf(1.0, roundf(TAU * maxf(r_atas, r_bawah) / s)) if maxf(r_atas, r_bawah) > 0.12 else TAU * maxf(r_atas, r_bawah) / s
	var nb := xf.basis.inverse().transposed()
	for i in seg:
		var q := []
		for e: Array in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 1]]:
			var a := TAU * float(e[0]) / seg
			var d := Vector3(sin(a), 0, cos(a))
			var r := r_atas if e[1] == 1 else r_bawah
			q.append([xf * (d * r + Vector3(0, (float(e[1]) - 0.5) * tinggi, 0)), (nb * (d + Vector3(0, (r_bawah - r_atas) / maxf(tinggi, 0.001), 0))).normalized(),
				(xf.basis * Vector3(cos(a), 0, -sin(a))).normalized(), Vector2(float(e[0]) / seg * kel, (1.0 - float(e[1])) * tinggi / s)])
		for k in [0, 2, 1, 0, 3, 2]:
			_titik(q[k][0], q[k][1], q[k][2], q[k][3], l2, col)
		if tutup:
			var a0 := TAU * float(i) / seg
			var a1 := TAU * float(i + 1) / seg
			for sg: float in [1.0, -1.0]:
				var rr := r_atas if sg > 0.0 else r_bawah
				if rr < 0.002:
					continue
				var pp := [Vector3.ZERO, Vector3(sin(a0), 0, cos(a0)) * rr, Vector3(sin(a1), 0, cos(a1)) * rr]
				for k: int in ([0, 2, 1] if sg > 0.0 else [0, 1, 2]):
					var o: Vector3 = pp[k]
					_titik(xf * (o + Vector3(0, sg * tinggi * 0.5, 0)), (nb * Vector3(0, sg, 0)).normalized(), (xf.basis * Vector3.RIGHT).normalized(), Vector2(o.x, o.z) / s, l2, col)


func bola(r: float, xf: Transform3D, bahan: String, rona := Color.WHITE, seg := 10, cincin := 6, nyala := 0.0, lumut := 0.0) -> void:
	var s: float = Bahan.UKURAN.get(bahan, 1.0)
	var l2 := Vector2(Bahan.LAPIS[bahan], nyala)
	var col := _rona(rona, lumut)
	var nb := xf.basis.inverse().transposed()
	for j in cincin:
		for i in seg:
			var q := []
			for e: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var a := TAU * float(e[0]) / seg
				var f := PI * float(e[1]) / cincin
				var d := Vector3(sin(f) * sin(a), cos(f), sin(f) * cos(a))
				q.append([xf * (d * r), (nb * d).normalized(), (xf.basis * Vector3(cos(a), 0, -sin(a))).normalized(), Vector2(float(e[0]) / seg * TAU * r, float(e[1]) / cincin * PI * r) / s])
			for k in [0, 1, 2, 0, 2, 3]:
				_titik(q[k][0], q[k][1], q[k][2], q[k][3], l2, col)


## Tambahkan mesh lain yang sudah berformat larik (hasil jadi() atau assets/**.res), diputar/digeser/dirona.
func mesh(m: Mesh, xf: Transform3D, rona := Color.WHITE) -> void:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var u2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	var idx := PackedInt32Array()
	if a[Mesh.ARRAY_INDEX] != null:
		idx = a[Mesh.ARRAY_INDEX]
	if idx.is_empty():
		idx = PackedInt32Array(range(v.size()))
	var nb := xf.basis.inverse().transposed()
	for i in idx:
		var k := c[i]
		_v.append(xf * v[i])
		_n.append((nb * n[i]).normalized())
		_u.append(u[i])
		_u2.append(u2[i])
		_c.append(Color(minf(k.r * rona.r, 1.0), minf(k.g * rona.g, 1.0), minf(k.b * rona.b, 1.0), k.a))
		var tg := (xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])).normalized()
		_t.append_array([tg.x, tg.y, tg.z, t[i * 4 + 3]])


## Mesh jadi (berindeks, atribut dimampatkan).
func jadi() -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_TEX_UV] = _u
	a[Mesh.ARRAY_TEX_UV2] = _u2
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_TANGENT] = _t
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.index()
	st.set_material(Bahan.padat())
	return st.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)


func pasang(root: Node3D, nama := "Rakitan", bayangan := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nama
	mi.mesh = jadi()
	mi.material_override = Bahan.padat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bayangan else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi
