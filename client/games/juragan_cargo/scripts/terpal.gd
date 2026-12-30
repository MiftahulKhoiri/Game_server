extends RefCounted
## Terpal bak truk, dibuat saat bermain dari ukuran bak dan susunan muatan supaya selalu pas dan tidak menembus barang.
## Jenis: segitiga (atap pelana memanjang), ikat (mengikuti bentuk muatan, tali menyilang), kotak (atap datar).
## Bidang atas = tinggi(x, z) di ruang lokal kendaraan; sisi dan ujungnya menjuntai melewati bibir bak.

const JENIS := ["segitiga", "ikat", "kotak"]
const J := "res://games/juragan_cargo/"

var jenis := ""
var w := 1.2                 # setengah lebar luar bak
var z0 := 0.0
var z1 := 3.0
var bibir := 2.0             # tinggi bibir bak
var tepi := 2.0              # tinggi tepi atap
var naik := 0.0              # tinggi bubungan dari tepi
var kait := 1.0              # tinggi kait tali
var _kotak: Array = []       # [x0, x1, z0, z1, atas] tiap barang


## slot: hasil muatan.gd susun() / posisi barang (Vector3), uk = ukuran barang.
func siapkan(bak: Dictionary, jns: String, slot: Array = [], uk := Vector3.ZERO) -> void:
	jenis = jns
	w = float(bak.get("luar", float(bak.lebar) * 0.5 + 0.09))
	bibir = float(bak.lantai) + float(bak.dinding)
	kait = float(bak.lantai) - 0.05
	z0 = float(bak.depan) + 0.02
	z1 = float(bak.belakang) + 0.13
	_kotak.clear()
	var atas := 0.0
	var lx := 0.0
	for p: Vector3 in slot:
		_kotak.append([p.x - uk.x * 0.5, p.x + uk.x * 0.5, p.z - uk.z * 0.5, p.z + uk.z * 0.5, p.y + uk.y])
		z1 = maxf(z1, p.z + uk.z * 0.5 + 0.08)
		z0 = minf(z0, p.z - uk.z * 0.5 - 0.03)
		if p.y + uk.y > atas:
			atas = p.y + uk.y
			lx = 0.0
		if p.y + uk.y > atas - 0.01:
			lx = maxf(lx, absf(p.x) + uk.x * 0.5)
	match jenis:
		"segitiga":
			naik = 0.78
			tepi = maxf(bibir + 0.03, atas + 0.10 - naik * maxf(0.0, 1.0 - lx / w))
		"kotak":
			naik = 0.07
			tepi = maxf(bibir + 0.42, atas + 0.08)
		_:
			naik = 0.0
			tepi = bibir + 0.03


func tinggi(x: float, z: float) -> float:
	var a := minf(absf(x) / w, 1.0)
	match jenis:
		"segitiga":
			var kendur := 0.030 * sin(PI * a) * absf(sin((z - z0) / (z1 - z0) * PI * 4.0))
			return tepi + naik * (1.0 - a) - kendur
		"kotak":
			return tepi + naik * (1.0 - a * a) - 0.05 * smoothstep(0.90, 1.0, a)
	var h := tepi - 0.05 * (1.0 - a * a)
	for k: Array in _kotak:      # puncak barang lalu turun landai di sekelilingnya
		var dx := maxf(maxf(k[0] - x, x - k[1]) - 0.10, 0.0)
		var dz := maxf(maxf(k[2] - z, z - k[3]) - 0.12, 0.0)
		h = maxf(h, float(k[4]) + 0.045 - 1.35 * sqrt(dx * dx + dz * dz))
	h = lerpf(h, tepi, smoothstep(0.94, 1.0, a)) if h > tepi else h
	return h + 0.014 * (1.0 + sin(x * 9.0 + sin(z * 3.1) * 2.0) * sin(z * 7.3 + x * 2.0)) * smoothstep(1.0, 0.9, a)


## Mesh dua permukaan: "kain" dan "tali".
func bangun() -> ArrayMesh:
	var nx := 16 if jenis != "ikat" else 20
	var nz := clampi(int((z1 - z0) / 0.16), 16, 40)
	var jk := maxi(3, int(round((z1 - z0) / 0.62)))      # banyak kait tiap sisi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kolom: Array[float] = []
	for i in nx + 1:
		var t := i / float(nx) * 2.0 - 1.0
		kolom.append(w * t)
	if jenis == "segitiga":      # bubungan lancip: dua kolom rapat di tengah
		kolom.append(-0.035)
		kolom.append(0.035)
		kolom.sort()
	var m := kolom.size()
	# atap + rumbai sisi
	var baris := m + 4
	for j in nz + 1:
		var z := lerpf(z0, z1, j / float(nz))
		var juntai := bibir - 0.24 + 0.085 * absf(sin(PI * (z - z0) / (z1 - z0) * jk))      # melengkung naik di antara kait
		for i in baris:
			var v: Vector3
			var teduh := 1.0
			var u := 0.0
			if i < 2 or i >= m + 2:
				var s := -1.0 if i < 2 else 1.0
				var bawah := i == 0 or i == baris - 1
				var lip := 0.010 * sin(z * 23.0) + 0.008 * sin(z * 41.0)
				v = Vector3(s * (w + 0.018 + (lip if bawah else 0.0)), juntai if bawah else lerpf(juntai, tepi, 0.55), z)
				u = s * (w + (tepi - v.y))
				teduh = 0.90 if not bawah else 0.97
			else:
				var x := kolom[i - 2]
				v = Vector3(x, tinggi(x, z), z)
				u = x
				if jenis == "segitiga":
					teduh = 0.93 + 0.07 * absf(cos((z - z0) / (z1 - z0) * PI * 4.0))
			st.set_uv(Vector2(z, u))
			st.set_color(Color(teduh, teduh, teduh))
			st.add_vertex(v)
	for j in nz:
		for i in baris - 1:
			var a := j * baris + i
			for q in [a, a + 1, a + baris, a + 1, a + baris + 1, a + baris]:
				st.add_index(q)
	# ujung depan dan belakang
	var dasar := (nz + 1) * baris
	for ujung in 2:
		var z := z0 if ujung == 0 else z1
		var bawah := bibir - (0.02 if ujung == 0 else 0.24)
		for r in 5:
			for i in m:
				var x := kolom[i]
				var y := lerpf(tinggi(x, z), minf(bawah, tinggi(x, z)), r / 4.0)
				var lk := 0.022 * sin(PI * r / 4.0) * sin(x * 11.0) * (0.4 if jenis != "ikat" else 1.0)
				st.set_uv(Vector2(z + (1.0 if ujung else -1.0) * (r / 4.0) * 0.5, x))
				st.set_color(Color(0.90, 0.90, 0.90))
				st.add_vertex(Vector3(x, y, z + (lk if r > 0 else 0.0)))
		for r in 4:
			for i in m - 1:
				var a := dasar + r * m + i
				for q in ([a, a + 1, a + m, a + 1, a + m + 1, a + m] if ujung == 1 else [a, a + m, a + 1, a + 1, a + m, a + m + 1]):
					st.add_index(q)
		dasar += 5 * m
	st.generate_normals()
	var kain := st.commit_to_arrays()
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lz := (z1 - z0) / jk
	for i in jk:
		for s: float in [-1.0, 1.0]:
			var zk := z0 + (i + 0.5) * lz
			var kt := Vector3(s * (w + 0.030), kait, minf(zk, z1 - 0.2))
			if jenis == "ikat":      # tali menyilang di atas muatan, dari kait ke kait seberang berikutnya
				var zl := z0 + (i + 1.5) * lz if i + 1 < jk else z0 + (i - 0.5) * lz
				var jalur: Array[Vector3] = [kt]
				for q in 21:
					var f := q / 20.0
					var x := s * (w + 0.022) * (1.0 - 2.0 * f)
					var zz := lerpf(zk, zl, f)
					jalur.append(Vector3(x, tinggi(clampf(x, -w, w), zz) + 0.022, zz))
				jalur.append(Vector3(-s * (w + 0.030), kait, minf(zl, z1 - 0.2)))
				_tali(t, jalur, 0.013)
			else:      # tali pendek berbentuk V dari mata terpal ke kait bak
				for g in [-0.5, 0.5]:
					var zm := clampf(zk + g * lz, z0 + 0.03, z1 - 0.03)
					_tali(t, [Vector3(s * (w + 0.030), bibir - 0.21, zm), kt], 0.010)
	t.generate_normals()
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, kain)
	o.surface_set_name(0, "kain")
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.commit_to_arrays())
	o.surface_set_name(1, "tali")
	return o


func _tali(t: SurfaceTool, p: Array, r: float) -> void:
	var c := [Vector2(0, 1), Vector2(-0.87, -0.5), Vector2(0.87, -0.5)]
	for i in p.size() - 1:
		var a: Vector3 = p[i]
		var b: Vector3 = p[i + 1]
		var d := (b - a).normalized()
		var s := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * r
		var u := s.cross(d).normalized() * r
		for k in 3:
			var e: Vector2 = c[k]
			var f: Vector2 = c[(k + 1) % 3]
			var q := [a + s * e.x + u * e.y, a + s * f.x + u * f.y, b + s * f.x + u * f.y, b + s * e.x + u * e.y]
			for n in [0, 2, 1, 0, 3, 2]:
				t.set_color(Color("e8c878"))
				t.add_vertex(q[n])


static func bahan(warna: String, motif: int) -> ShaderMaterial:
	var b := ShaderMaterial.new()
	b.shader = load(J + "shader/terpal.gdshader")
	b.set_shader_parameter("warna", Color(warna))
	b.set_shader_parameter("motif", motif)
	return b


## Tali yang terpasang bertahap (animasi terpal hujan).
static func bahan_tali_bertahap() -> ShaderMaterial:
	var b := ShaderMaterial.new()
	b.shader = load(J + "shader/terpal.gdshader")
	b.set_shader_parameter("tali", true)
	return b


static func bahan_tali() -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.roughness = 0.9
	return s
