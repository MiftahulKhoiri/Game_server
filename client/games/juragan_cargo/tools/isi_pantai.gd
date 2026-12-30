extends "res://games/juragan_cargo/tools/bangun_isi.gd"
## Isi peta Pantai & Pelabuhan: kelapa berderet, perahu, dermaga, tambak garam, mercusuar.


func _sawah() -> void:
	pass


## Jarak ke laut (+ darat).
func _laut(pos: Vector3) -> float:
	return p.laut(pos.x, pos.z)[0]


func _tumbuhan() -> void:
	var b: Array = p.spek.batas
	var n := {}
	for q: Dictionary in p.pads:      # kebun kelapa: baris rapi di belakang pondok
		if q.t.get("jenis", "") == "kebun_kelapa":
			for i in range(-6, 7):
				for r in 8:
					var pos: Vector3 = q.pos - q.arah * (q.uk.y * 0.5 + 3.0 + r * 7.0) + q.kiri * (i * 7.0)
					pos += Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6))
					if _bebas(pos, 2.0):
						pos.y = p.h_di(pos.x, pos.z) - 0.1
						tanam("kelapa", _acak(pos, 0.85, 1.15), _rona(0.1))
						_dekat(n, pos, 4.0)
	# deretan kelapa tepi pantai: condong ke laut
	for i in p.pesisir.size() - 1:
		var u: Vector3 = p.pesisir[i]
		var w: Vector3 = p.pesisir[i + 1]
		if u.z < 9.0:
			continue
		var r := Vector2(w.x - u.x, w.y - u.y)
		var darat := Vector2(r.y, -r.x).normalized()
		for k in 7:
			var f := rng.randf()
			var o := Vector2(u.x, u.y) + r * f + darat * (u.z * rng.randf_range(0.62, 1.35))
			var pos := Vector3(o.x, 0, o.y)
			if not _bebas(pos, 2.2) or _dekat(n, pos, 4.4):
				continue
			pos.y = p.h_di(pos.x, pos.z) - 0.1
			var t := _acak(pos, 0.8, 1.2, 0.02)
			t.basis = Basis(Vector3(darat.y, 0, -darat.x).normalized(), rng.randf_range(-0.02, 0.20)) * t.basis
			tanam("kelapa", t, _rona(0.1))
	for r in [[0.0, 1.0], [2.05, 3.9], [17.6, 18.95], [19.55, 20.0]]:      # kelapa berderet di sisi laut jalan pesisir
		var s: float = p.s_dari_t(r[0])
		while s < p.s_dari_t(r[1]):
			var a: Vector3 = p.jalur.arah(s)
			var kn := Vector3(-a.z, 0, a.x).normalized()
			var pos: Vector3 = p.jalur.di(s) + kn * (p.jalur.lebar * 0.5 + rng.randf_range(3.6, 7.0))
			s += rng.randf_range(9.0, 15.0)
			if not _bebas(pos, 1.6) or _dekat(n, pos, 4.0) or _laut(pos) < 5.0:
				continue
			pos.y = p.h_di(pos.x, pos.z) - 0.1
			var t := _acak(pos, 0.9, 1.2, 0.02)
			t.basis = Basis(Vector3(kn.z, 0, -kn.x), rng.randf_range(0.02, 0.18)) * t.basis
			tanam("kelapa", t, _rona(0.1))
	for i in 6400:
		var x := rng.randf_range(b[0] + 8, b[2] - 8)
		var z := rng.randf_range(b[1] + 8, b[3] - 8)
		var pos := Vector3(x, 0, z)
		var ds: float = p.jarak_sungai(x, z)
		if ds < 2.0:
			continue
		var dl := _laut(pos)
		if dl < 26.0:
			continue
		var dj: float = p.dekat_jalan(x, z)[0]
		pos.y = p.h_di(x, z) - 0.1
		if p.normal_di(x, z).y < 0.58 or not _bebas(pos, 3.4) or p.di_teras(x, z) >= 0.0:
			continue
		var bukit := smoothstep(8.0, 22.0, pos.y)
		var hutan := smoothstep(0.0, 0.30, p.noise.get_noise_2d(x * 2.2 + 300, z * 2.2)) * bukit
		var tepi := maxf(maxf(b[0] + 100 - x, x - b[2] + 100), b[1] + 100 - z)
		hutan = maxf(hutan, smoothstep(0.0, 60.0, tepi) * 0.85)
		var r := rng.randf()
		if r < (0.34 if dl < 110.0 and bukit < 0.5 else 0.20) + hutan * 0.55:
			var k := rng.randf()
			var jn := "pohon_a" if k < 0.4 else ("pohon_b" if k < 0.7 else "pohon_c")
			if bukit < 0.5:
				jn = "kelapa" if k < 0.66 else ("mangga" if k < 0.90 else "pisang")
			elif k > 0.86:
				jn = "kelapa"
			if (dj < p.jalur.lebar * 0.5 + 2.7 and jn != "kelapa") or _dekat(n, pos, 4.2):
				continue
			tanam(jn, _acak(pos, 0.75, 1.2), _rona())
		elif r < 0.60 and dj < 120.0:
			tanam("kembang" if rng.randf() < 0.16 else "semak", _acak(pos, 0.5, 1.3), _rona(0.2) * Color(1.08, 1.04, 0.85))
		elif r > 0.975:
			_batu.append(_acak(pos, 0.5, 1.8, 0.4))
	for i in 900:      # bakau rapat di tepi muara dan laguna
		var x := rng.randf_range(-215.0, -50.0)
		var z := rng.randf_range(-90.0, 150.0)
		var pos := Vector3(x, 0, z)
		var ds: float = p.jarak_sungai(x, z, false)
		if ds < -2.5 or ds > 7.0 or _laut(pos) < 24.0 or p.dari_tepi(x, z) < 5.0 or not (ds < 0.5 or _bebas(pos, 2.0)):
			continue
		if _dekat(n, pos, 2.6):
			continue
		pos.y = p.h_di(x, z) - 0.15
		tanam("mangga" if rng.randf() < 0.45 else "semak", _acak(pos, 0.42, 0.7) if rng.randf() < 0.5 else _acak(pos, 1.0, 1.7), _rona(0.12) * Color(0.86, 0.98, 0.80))
	_karang()


## Karang di tanjung mercusuar dan pemecah gelombang pelabuhan.
func _karang() -> void:
	for i in p.pesisir.size() - 1:
		var u: Vector3 = p.pesisir[i]
		if u.z > 7.0:
			continue
		var w: Vector3 = p.pesisir[i + 1]
		for k in 7:
			var o := Vector2(u.x, u.y).lerp(Vector2(w.x, w.y), rng.randf()) + Vector2(rng.randf_range(-4, 4), rng.randf_range(-3, 6))
			if absf(o.x - 345.0) < 44.0:
				continue
			_batu.append(_acak(Vector3(o.x, p.h_di(o.x, o.y) - 0.3, o.y), 1.2, 3.6, 0.5))
	for i in 46:      # pemecah gelombang: dua lengan batu
		for lengan in [[270.0, 140.0, 296.0, 208.0], [432.0, 76.0, 424.0, 190.0]]:
			var f := i / 45.0
			var o := Vector2(lerpf(lengan[0], lengan[2], f), lerpf(lengan[1], lengan[3], f)) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3))
			_batu.append(_acak(Vector3(o.x, rng.randf_range(-1.1, 0.0), o.y), 2.0, 3.8, 0.7))


## Titik garis pantai pada x tertentu: [posisi, arah ke laut].
func _garis(x: float) -> Array:
	for i in p.pesisir.size() - 1:
		var u: Vector3 = p.pesisir[i]
		var w: Vector3 = p.pesisir[i + 1]
		if x >= u.x and x <= w.x:
			var f := (x - u.x) / maxf(w.x - u.x, 0.01)
			return [Vector3(x, 0, lerpf(u.y, w.y, f)), Vector3(-(w.y - u.y), 0, w.x - u.x).normalized()]
	return [Vector3.ZERO, Vector3.BACK]


## Kotak beton/tanah biasa dengan tabrakan. Titik = pusat.
func _kotak(c: Vector3, u: Vector3, bahan: String, kel := "besar", ind: Node = null) -> void:
	var m := _mesh_kotak(u, bahan)
	_sel(kel, c).tambah(m, Transform3D(Basis.IDENTITY, c))
	if ind != null:
		var f := PackedVector3Array()
		for v in m.get_faces():
			f.append(v + c)
		p._tabrakan(f, "beton", ind)


func _mesh_kotak(u: Vector3, bahan: String) -> ArrayMesh:
	var b := BoxMesh.new()
	b.size = u
	var st := SurfaceTool.new()      # UV dalam meter
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a: Array = b.surface_get_arrays(0)
	for i: int in a[Mesh.ARRAY_INDEX]:
		var v: Vector3 = a[Mesh.ARRAY_VERTEX][i]
		var n: Vector3 = a[Mesh.ARRAY_NORMAL][i]
		st.set_normal(n)
		st.set_color(Color.WHITE)
		st.set_uv(Vector2(v.x, v.z) if absf(n.y) > 0.5 else (Vector2(v.x, v.y) if absf(n.z) > 0.5 else Vector2(v.z, v.y)))
		st.add_vertex(v)
	st.index()
	var m := st.commit()
	m.surface_set_material(0, _nama(bahan))
	return m


func _hadap(pos: Vector3, arah: Vector3, putar := 0.0) -> Transform3D:
	return Transform3D(Basis.looking_at(arah, Vector3.UP) * Basis(Vector3.UP, putar), pos)


func _tambahan(ind: Node) -> void:
	_pantai(ind)
	_pelabuhan(ind)
	_tambak()
	var m := Vector3(-362.0, 0, 176.0)      # mercusuar di ujung tanjung
	m.y = p.h_di(m.x, m.z)
	taruh("mercusuar", _hadap(m, Vector3(-0.3, 0, -1).normalized()), "besar", "mesh", "", ind)
	lampu.append([m.x, m.y + 20.6, m.z])
	for tt in [[0.12, 1], [18.98, -1]]:
		var s: float = p.s_dari_t(tt[0])
		taruh("gapura", Transform3D(p.jalur.basis_di(s, tt[1]), p.jalur.di(s) - Vector3(0, 0.1, 0)), "besar", "mesh", "", ind, 112)


func _pantai(ind: Node) -> void:
	for x in [36.0, 112.0]:
		var g := _garis(x)
		var o: Vector3 = g[0] - g[1] * 5.0
		o.y = 0.35
		taruh("dermaga_kayu", _hadap(o, g[1]), "besar", "mesh", "", ind)
	var x := -36.0      # perahu di pasir kampung nelayan
	var i := 0
	while x < 178.0:
		var g := _garis(x)
		var o: Vector3 = g[0] - g[1] * rng.randf_range(6.0, 13.0)
		if absf(x - 36.0) > 5.0 and absf(x - 112.0) > 5.0 and _bebas(o, 3.0) and p.dari_tepi(o.x, o.z) > 5.5:
			o.y = p.h_di(o.x, o.z) - 0.02
			taruh("perahu_a%d" % (i % 3), _hadap(o, g[1], rng.randf_range(-0.35, 0.35)), "besar", "kotak")
		x += rng.randf_range(8.0, 15.0)
		i += 1
	for q in [[18.0, 15.0, 0.4], [54.0, 19.0, -0.5], [84.0, 26.0, 1.4], [98.0, 14.0, 0.2], [130.0, 17.0, -0.3], [156.0, 34.0, 2.0], [-60.0, 46.0, 1.2], [214.0, 58.0, 0.9], [-262.0, 62.0, -1.0], [30.0, 88.0, 1.8]]:
		var g := _garis(q[0])
		var o: Vector3 = g[0] + g[1] * float(q[1])
		o.y = -0.42
		taruh("perahu_b%d" % (i % 3), _hadap(o, g[1], q[2]), "besar", "")
		i += 1
	for q in [[-300.0, 26.0, 1.2], [-252.0, 21.0, 0.6], [-206.0, 30.0, -0.8], [198.0, 22.0, 0.9], [232.0, 30.0, -0.5], [262.0, 19.0, 1.7], [-176.0, 60.0, 0.4]]:      # perahu berlabuh di depan jalan pesisir
		var g := _garis(q[0])
		var o: Vector3 = g[0] + g[1] * float(q[1])
		o.y = -0.42
		taruh("perahu_b%d" % (i % 3), _hadap(o, g[1], q[2]), "besar", "")
		i += 1
	for q in [[-292.0, 5.0], [-262.0, 7.0], [-236.0, 8.0], [-196.0, 9.0], [178.0, 7.0], [206.0, 6.0], [244.0, 6.0]]:
		var g := _garis(q[0])
		var o: Vector3 = g[0] - g[1] * float(q[1])
		o.y = p.h_di(o.x, o.z) - 0.02
		taruh("perahu_a%d" % (i % 3), _hadap(o, g[1], rng.randf_range(-0.4, 0.4)), "besar", "kotak")
		i += 1
	for q in [[-268.0, 13.0], [-256.0, 10.0], [-244.0, 13.0], [-231.0, 10.0], [-218.0, 13.0], [-205.0, 10.0], [-66.0, 12.0], [-52.0, 10.0]]:
		var g := _garis(q[0])
		var o: Vector3 = g[0] - g[1] * float(q[1])
		o.y = p.h_di(o.x, o.z)
		taruh("payung", _hadap(o, g[1], rng.randf_range(-0.2, 0.2)), "kecil", "")
	for q in [[2.0, 23.0], [66.0, 21.0], [146.0, 20.0]]:
		var g := _garis(q[0])
		var o: Vector3 = g[0] - g[1] * float(q[1])
		o.y = p.h_di(o.x, o.z)
		if _bebas(o, 1.0):
			taruh("jaring_jemur", _hadap(o, g[1], 0.1), "kecil", "")
		for k in 3:
			var r: Vector3 = o + Vector3(8.0 + k * 4.4, 0, 0.6 * k)
			r.y = p.h_di(r.x, r.z)
			if _bebas(r, 1.5):
				taruh("rak_ikan", _hadap(r, g[1], rng.randf_range(-0.2, 0.2)), "kecil", "kotak")


## Dermaga beton, derek, peti kemas, dan kapal sandar.
func _pelabuhan(ind: Node) -> void:
	var q: Dictionary
	for e: Dictionary in p.pads:
		if e.t.id == "pelabuhan":
			q = e
	var c: Vector3 = q.pos
	var y := c.y + 0.02
	var z0: float = c.z + 11.0
	var z1 := z0 + 34.0
	_kotak(Vector3(c.x, y - 2.6, (z0 + z1) * 0.5), Vector3(74.0, 5.2, z1 - z0), "beton#b4b0a8", "besar", ind)
	_kotak(Vector3(c.x, y + 0.14, z1 - 0.25), Vector3(74.0, 0.28, 0.5), "polos#d8b030", "besar", ind)
	for s in [-1.0, 1.0]:
		_kotak(Vector3(c.x + s * 36.75, y + 0.14, (z0 + z1) * 0.5), Vector3(0.5, 0.28, z1 - z0), "polos#d8b030", "besar", ind)
	for i in 8:
		taruh("bolar", Transform3D(Basis.IDENTITY, Vector3(c.x - 32.0 + i * 9.1, y, z1 - 1.1)), "kecil", "kotak")
		_kotak(Vector3(c.x - 32.0 + i * 9.1, y - 1.4, z1 + 0.25), Vector3(1.6, 2.2, 0.5), "polos#17181a", "kecil")
	taruh("derek", _hadap(Vector3(c.x + 6.0, y, z1 - 6.5), Vector3.BACK), "besar", "mesh", "", ind)
	taruh("kapal", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x - 2.0, 0.0, z1 + 5.4)), "besar", "")
	var tata := [[-30.0, 6.0, 0], [-22.5, 6.0, 1], [-30.0, 13.0, 1], [-22.5, 13.0, 2], [26.0, 6.0, 1], [33.0, 6.0, 0], [26.0, 13.0, 2], [33.0, 13.5, 1], [-30.0, 21.0, 2]]
	for t in tata:
		taruh("peti_kemas%d" % t[2], Transform3D(Basis(Vector3.UP, 0.0), Vector3(c.x + t[0], y, z0 + t[1])), "besar", "kotak")
	for i in 4:
		var o := Vector3(c.x - 30.0 + i * 20.0, y, z0 + 26.0)
		taruh("lampu_jalan", _hadap(o, Vector3.BACK), "kecil", "")
		_kotak_tiang(o, 0.12)
		lampu.append([o.x, y + 5.6, o.z + 1.7])


## Petak tambak garam: pematang, air dangkal, gundukan garam, kincir.
func _tambak() -> void:
	var t: Dictionary = p.spek.tambak
	var y: float = t.y
	var X: float = t.nx * t.ux
	var Z: float = t.nz * t.uz
	for i in int(t.nx) + 1:
		_kotak(Vector3(t.x0 + i * t.ux, y - 0.10, t.z0 + Z * 0.5), Vector3(1.1, 0.5, Z + 1.1), "tanah#c8b898", "besar")
	for j in int(t.nz) + 1:
		_kotak(Vector3(t.x0 + X * 0.5, y - 0.10, t.z0 + j * t.uz), Vector3(X + 1.1, 0.5, 1.1), "tanah#c8b898", "besar")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in int(t.nx):
		for j in int(t.nz):
			var a := Vector3(t.x0 + i * t.ux, y - 0.06, t.z0 + j * t.uz)
			if (i * 3 + j) % 4 == 0:      # petak yang sedang dipanen: hamparan garam
				_kotak(a + Vector3(t.ux * 0.5, -0.06, t.uz * 0.5), Vector3(t.ux - 1.0, 0.04, t.uz - 1.0), "polos#dfe4e4", "besar")
				for k in 5:
					var o := a + Vector3(rng.randf_range(2.5, t.ux - 2.5), -0.05, rng.randf_range(2.5, t.uz - 2.5))
					taruh("gundukan", Transform3D(Basis(Vector3.UP, k).scaled(Vector3.ONE * rng.randf_range(0.6, 1.0)), o), "kecil", "")
				continue
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				st.add_vertex(a + Vector3(q[0] * t.ux, 0, q[1] * t.uz))
	var m := st.commit()
	m.surface_set_material(0, p.mat_shader("air", {"derau": "derau"}, {"warna": Color(0.30, 0.30, 0.27), "arus": Vector2(0.0, 0.006)}))
	var mi := MeshInstance3D.new()
	mi.name = "AirTambak"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.tambah(mi)
	for q in [[0.0, 0.0], [2.0, 4.0], [5.0, 2.0]]:
		taruh("kincir", Transform3D(Basis(Vector3.UP, 0.5 + q[0]), Vector3(t.x0 + q[0] * t.ux, y + 0.1, t.z0 + q[1] * t.uz)), "besar", "kotak")


func _hiasan_tempat(q: Dictionary) -> void:
	super(q)
	var u: Vector2 = q.uk
	var j: String = q.t.jenis
	var kiri := -u.x * 0.5
	if j in ["pasar_ikan", "tpi", "rumah_makan"]:
		for i in 5:
			taruh("motor", _t_pad(q, Vector3(kiri + 2.5 + i * 1.25, 0, 4.4 - u.y * 0.5 + (i % 2) * 0.6), 0.2 * (i % 3) - 0.2), "kecil", "kotak")
		for i in 6:
			taruh("umbul", _t_pad(q, Vector3(kiri + 1.0 + i * (u.x - 2.0) / 5.0, 0, -u.y * 0.5 + 0.7)), "kecil", "")
	if j in ["toko_alat", "koperasi"]:
		for i in 2:
			taruh("motor", _t_pad(q, Vector3(kiri + 2.6 + i * 1.2, 0, 1.5), 0.25), "kecil", "kotak")
	if j == "rumah_nelayan":
		taruh("perahu_a1", _t_pad(q, Vector3(kiri + 3.0, 0, -1.0), 0.1), "kecil", "kotak")
		taruh("jaring_jemur", _t_pad(q, Vector3(4.0, 0, u.y * 0.5 - 1.0)), "kecil", "")
	if j == "rumah_makan":
		tanam("kelapa", _t_pad(q, Vector3(kiri + 2.0, -0.1, 2.0), 1.0), _rona(0.1))
		tanam("kelapa", _t_pad(q, Vector3(-kiri - 2.0, -0.1, 6.0), 2.0), _rona(0.1))
	# barang kerja sesuai tempat, di sisi kiri-kanan supaya jalur parkir tetap kosong
	var kanan := u.x * 0.5
	var isi: Array = {
		"tpi": [["peti_susun", kiri + 3.0, 0.5], ["peti_susun", kiri + 3.2, -2.2], ["drum", kanan - 3.0, 1.0], ["jaring_susun", kanan - 3.6, -3.5], ["parkir_b0", kiri + 6.5, -4.5]],
		"pasar_ikan": [["peti_susun", kiri + 2.6, 0.0], ["drum", kanan - 2.6, 1.0], ["parkir_c0", kanan - 4.0, -8.0], ["parkir_b1", kanan - 7.2, -8.0], ["pedagang1", kiri + 9.5, -9.5], ["kursi_meja", kiri + 12.0, -9.6]],
		"rumah_makan": [["parkir_a1", kiri + 3.0, -2.0], ["parkir_a2", kiri + 6.0, -2.0], ["kursi_meja", kanan - 3.0, 1.0], ["kursi_meja", kanan - 3.2, 3.8], ["pedagang0", kanan - 3.0, -4.0]],
		"pelabuhan": [["drum", kiri + 4.0, 2.0], ["drum", kiri + 5.4, 3.0], ["peti_susun", kiri + 3.5, -1.5], ["jangkar", kanan - 3.0, 1.5], ["parkir_b1", kanan - 4.0, -4.0], ["parkir_a2", kanan - 7.0, -4.0]],
		"gudang_ikan": [["peti_susun", kiri + 3.0, 1.0], ["peti_susun", kiri + 3.0, 2.6], ["drum", kanan - 2.6, 1.0], ["parkir_b0", kanan - 3.4, -4.6]],
		"toko_alat": [["jaring_susun", kiri + 2.6, -2.4], ["jangkar", kanan - 2.6, -1.0], ["drum", kanan - 2.8, 1.4]],
		"koperasi": [["parkir_b1", kanan - 3.2, -3.0], ["drum", kiri + 5.6, 0.5], ["tong", kanan - 6.0, 1.5]],
		"tambak_garam": [["parkir_b0", kanan - 3.4, -4.0], ["drum", kanan - 3.0, 1.0], ["tong", kiri + 9.0, 3.0]],
		"kebun_kelapa": [["parkir_b0", kanan - 3.6, -3.4], ["drum", kanan - 3.0, 1.5], ["tumpukan_peti", kanan - 6.4, 2.0]],
		"rumput_laut": [["parkir_b1", kanan - 2.4, -6.0], ["drum", kiri + 3.0, -5.0], ["jaring_susun", kiri + 6.4, -5.4]],
		"mercusuar": [["parkir_a2", kanan - 3.4, -3.0], ["jangkar", kiri + 3.6, 0.5], ["perahu_a2", kanan - 3.0, 4.0]],
		"rumah_nelayan": [["jaring_susun", kanan - 3.4, -2.0], ["drum", kanan - 2.6, 2.0], ["peti_susun", kiri + 5.6, -2.0]],
		"rumah_dibangun": [["drum", kiri + 2.6, -3.0], ["parkir_b0", kanan - 3.0, -4.0]],
		"toko_kelontong": [["parkir_a0", kanan - 3.0, -3.0], ["pedagang2", kiri + 9.0, 0.2]],
	}.get(j, [])
	for e in isi:
		taruh(e[0], _t_pad(q, Vector3(e[1], 0, e[2]), rng.randf_range(-0.12, 0.12)), "kecil", "kotak")
	if j == "mercusuar":
		for i in 5:
			tanam("kembang", _t_pad(q, Vector3(-4.0 + i * 2.0, 0, -0.5)), _rona(0.1))
