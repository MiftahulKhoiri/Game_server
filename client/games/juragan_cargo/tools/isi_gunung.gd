extends "res://games/juragan_cargo/tools/isi_pantai.gd"
## Isi peta Pegunungan & Kebun Sayur: teras sayur berdinding batu, baris perdu teh, jurang dengan air terjun, jembatan
## lengkung baja, hutan pinus, rumah gunung, rumah plastik, pemetik teh.

const RONA_KEBUN := {"kol": ["ccd4cc", "bcc8c0"], "wortel": ["98b078", "8ca46c"], "selada": ["c4d090", "d09c90"], "kentang": ["809868", "8ca070"]}
var _orang: Array = []


func taruh(nama: String, t: Transform3D, kel := "besar", tabrak := "mesh", dinding := "", ind: Node = null, papan := -1) -> void:
	super(nama, t, kel, tabrak, dinding, ind, 215 if nama == "rambu" else papan)


## Dataran tinggi: tanpa kelapa dan pisang.
func tanam(jenis: String, t: Transform3D, warna := Color.WHITE) -> void:
	if jenis == "kelapa":
		jenis = "pohon_c"
		t = t.scaled_local(Vector3.ONE * 0.8)
	elif jenis == "pisang":
		jenis = "semak"
	super(jenis, t, warna)


func _jurang(pos: Vector3) -> float:      # jarak dari tepi air sungai gunung
	var j: Array = p.jurang(pos.x, pos.z)
	return j[1] - j[2]


func _bebas(pos: Vector3, r: float) -> bool:
	return super(pos, r) and _jurang(pos) > 1.0


## Letak dunia dari koordinat lokal kebun: u melintang, v menuruni lereng (m).
func _di_kebun(q: Dictionary, u: float, v: float) -> Vector2:
	return q.o + q.U * u + q.V * (v + p.lekuk_kebun(q, u))


func _kosong(o: Vector2, r := 2.5) -> bool:
	if p.dari_tepi(o.x, o.y) < r + 1.0 or _jurang(Vector3(o.x, 0, o.y)) < 4.0:
		return false
	for q in p.pads:
		if p.jarak_pad(q, o.x, o.y) < r:
			return false
	return true


# --- Kebun sayur berteras ---------------------------------------------------------------------------------------

func _segi(st: SurfaceTool, v: Array, uv: Array, n: Vector3) -> void:
	var ur := [0, 1, 2, 0, 2, 3]
	if ((v[1] - v[0]) as Vector3).cross(v[2] - v[0]).dot(n) > 0.0:
		ur = [0, 2, 1, 0, 3, 2]
	for i in ur:
		st.set_normal(n)
		st.set_color(Color.WHITE)
		st.set_uv(uv[i])
		st.add_vertex(v[i])


func _teras(ind: Node) -> void:
	var tab := PackedVector3Array()
	for q: Dictionary in p.kebun:
		var n := int(ceil(q.lebar / 6.0))
		var du: float = q.lebar / n
		for k in int(q.jumlah):
			var y: float = q.atas - k * q.turun
			var y2: float = y - q.turun
			var v0: float = k * q.langkah
			var v1: float = v0 + q.langkah - 0.30
			for i in n:
				var u0: float = -q.lebar * 0.5 + i * du
				var u1 := u0 + du
				var c := _di_kebun(q, (u0 + u1) * 0.5, (v0 + v1) * 0.5)
				if not _kosong(c, 3.5):
					continue
				var f := func(u: float, v: float, h: float) -> Vector3:
					var o := _di_kebun(q, u, v)
					return Vector3(o.x, h, o.y)
				var datar := SurfaceTool.new()
				datar.begin(Mesh.PRIMITIVE_TRIANGLES)
				_segi(datar, [f.call(u0, v0, y), f.call(u1, v0, y), f.call(u1, v1, y), f.call(u0, v1, y)], [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, v1 - v0), Vector2(u0, v1 - v0)], Vector3.UP)
				var bera: bool = (k * 5 + i / 5 + int(q.lebar)) % 9 == 0      # petak yang baru diolah
				var m := datar.commit()
				m.surface_set_material(0, _nama("tanah#8a6a50" if bera else "kebun_petak#" + RONA_KEBUN[q.jenis][(i / 5 + k) % 2]))
				var g = _sel("besar", Vector3(c.x, y, c.y))
				g.tambah(m)
				var batu := SurfaceTool.new()
				batu.begin(Mesh.PRIMITIVE_TRIANGLES)
				var luar := Vector3(q.V.x, 0.25, q.V.y).normalized()
				var bt: float = y2 - 0.25
				var rumput := SurfaceTool.new()      # dinding teras ditumbuhi rumput, bibirnya batu
				rumput.begin(Mesh.PRIMITIVE_TRIANGLES)
				_segi(rumput, [f.call(u0, v1, y - 0.10), f.call(u1, v1, y - 0.10), f.call(u1, v1 + 0.42, bt), f.call(u0, v1 + 0.42, bt)], [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, y - bt), Vector2(u0, y - bt)], luar)
				var mr := rumput.commit()
				mr.surface_set_material(0, _nama("daun_teh#" + ["8a9c6a", "9aa870"][(k + i / 3) % 2]))
				g.tambah(mr)
				tab.append_array(mr.get_faces())
				_segi(batu, [f.call(u0, v1, y + 0.12), f.call(u1, v1, y + 0.12), f.call(u1, v1 + 0.04, y - 0.12), f.call(u0, v1 + 0.04, y - 0.12)], [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 0.24), Vector2(u0, 0.24)], luar)
				_segi(batu, [f.call(u0, v1 - 0.28, y + 0.12), f.call(u1, v1 - 0.28, y + 0.12), f.call(u1, v1, y + 0.12), f.call(u0, v1, y + 0.12)], [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 0.28), Vector2(u0, 0.28)], Vector3.UP)
				for s in [[0, u0, -1.0], [n - 1, u1, 1.0]]:
					if i == s[0]:
						_segi(batu, [f.call(s[1], v0, y), f.call(s[1], v1, y + 0.12), f.call(s[1], v1, y - 3.0), f.call(s[1], v0, y - 3.0)], [Vector2(0, 0), Vector2(5, 0), Vector2(5, 3), Vector2(0, 3)], Vector3(q.U.x, 0.1, q.U.y) * float(s[2]))
				var mb := batu.commit()
				mb.surface_set_material(0, _nama("batu#c4bcae"))
				g.tambah(mb)
				tab.append_array(m.get_faces())
				tab.append_array(mb.get_faces())
				if i % 7 == 3 and k % 3 == 1 and p.dekat_jalan(c.x, c.y)[0] < 75.0 and _orang.size() < 9:
					_orang.append([c.x, y, c.y, float(i), ["petani", "petani_b", "bu_sayur", "ibu"][_orang.size() % 4]])
	if not tab.is_empty():
		p._tabrakan(tab, "rumput", ind)


## Tanaman tiga dimensi di atas lembar kebun (hanya terlihat dari dekat).
func _sawah() -> void:
	for q: Dictionary in p.pads:      # kebun di belakang dan samping pondok
		if q.t.get("jenis", "") != "kebun_sayur":
			continue
		for i in range(-27, 28):
			for r in 26:
				var pos: Vector3 = q.pos + q.arah * (q.uk.y * 0.5 - 7.0 - r * 1.25) + q.kiri * (i * 0.95)
				if _bebas(pos, 1.2) and p.dari_tepi(pos.x, pos.z) > 3.0 and p.di_teras(pos.x, pos.z) < 0.0 and r % 7 != 6:
					pos.y = p.h_di(pos.x, pos.z) - 0.02
					tanam("sayur", _acak(pos, 0.62, 0.95), [Color(0.95, 1.18, 0.92), Color(0.80, 1.0, 0.6), Color(1.2, 1.3, 0.72)][(r / 7) % 3])
	for q: Dictionary in p.kebun:
		var w: Color = {"kol": Color(0.95, 1.18, 0.92), "wortel": Color(0.80, 1.05, 0.55), "selada": Color(1.25, 1.35, 0.70), "kentang": Color(0.72, 0.95, 0.60)}[q.jenis]
		var tg: float = {"kol": 0.62, "wortel": 0.86, "selada": 0.58, "kentang": 1.0}[q.jenis]
		var n := int(ceil(q.lebar / 6.0))
		for k in int(q.jumlah):
			for b in int((q.langkah - 0.6) / 0.8):
				var u: float = -q.lebar * 0.5 + 0.6
				while u < q.lebar * 0.5 - 0.5:
					var i := clampi(int((u + q.lebar * 0.5) / (q.lebar / n)), 0, n - 1)
					u += 0.92
					if (k * 5 + i / 5 + int(q.lebar)) % 9 == 0:
						continue
					var o := _di_kebun(q, u + rng.randf_range(-0.08, 0.08), k * q.langkah + (b + 0.5) * 0.8)
					if not _kosong(o, 4.0) or p.dekat_jalan(o.x, o.y)[0] > 68.0:
						continue
					tanam("sayur", _acak(Vector3(o.x, q.atas - k * q.turun - 0.02, o.y), tg * 0.85, tg * 1.1), w * rng.randf_range(0.9, 1.1))


# --- Kebun teh ---------------------------------------------------------------------------------------------------

func _teh(ind: Node) -> void:
	var tab := PackedVector3Array()
	var jml := 0
	for k: Dictionary in p.spek.teh:
		var a := deg_to_rad(float(k.arah))
		var V := Vector2(cos(a), sin(a))
		var U := Vector2(-sin(a), cos(a))
		var o := Vector2(k.di[0], k.di[1])
		var n := int(ceil(float(k.lebar) / 4.4))
		var r := 0
		var v := 0.0
		while v < float(k.panjang):
			r += 1
			v += 1.62 if r % 9 != 0 else 3.0      # jalur petik tiap sembilan baris
			for i in n:
				var u0 := -float(k.lebar) * 0.5 + i * 4.4
				if (i + r / 9) % 11 == 10:      # jalan setapak menuruni lereng
					continue
				var t := []
				var ok := true
				for u in [u0, u0 + 4.4]:
					var vv: float = v + 4.0 * sin(u * 0.045 + o.x) + 1.6 * sin(u * 0.12)
					var c: Vector2 = o + U * float(u) + V * vv
					if not _kosong(c, 2.0) or p.di_teras(c.x, c.y) >= 0.0:
						ok = false
					t.append(c)
				if not ok:
					continue
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var tg := 0.82 + 0.10 * sin(i * 1.7 + r * 2.3)
				var pen := [[-0.68, 0.0], [-0.44, 1.0], [0.44, 1.0], [0.68, 0.0]]
				for e in 3:
					var pt := []
					var uv := []
					for q in [[0, e], [1, e], [1, e + 1], [0, e + 1]]:
						var c: Vector2 = t[q[0]] + V * float(pen[q[1]][0])
						pt.append(Vector3(c.x, p.h_di(c.x, c.y) - 0.12 + tg * float(pen[q[1]][1]), c.y))
						uv.append(Vector2(u0 + q[0] * 4.4, v + q[1] * 0.9))
					var nr: Vector3 = [Vector3(-V.x, 0.75, -V.y), Vector3.UP, Vector3(V.x, 0.75, V.y)][e].normalized()
					_segi(st, pt, uv, nr)
				var m := st.commit()
				m.surface_set_material(0, _nama("daun_teh#" + ["a4b890", "94a884", "b0b888"][(r + i / 4) % 3]))
				_sel("besar", Vector3(t[0].x, 0, t[0].y)).tambah(m)
				tab.append_array(m.get_faces())
				jml += 1
				if r % 9 == 4 and i % 6 == 2 and p.dekat_jalan(t[0].x, t[0].y)[0] < 55.0 and _orang.size() < 20:
					var c: Vector2 = t[0] + V * 0.95
					_orang.append([c.x, p.h_di(c.x, c.y), c.y, a + float(i), ["bu_sayur", "ibu_b", "petani_b", "ibu"][_orang.size() % 4]])
	p._tabrakan(tab, "rumput", ind)
	print("ruas teh: ", jml)


# --- Sungai gunung, air terjun, jembatan baja -------------------------------------------------------------------------

func _sungai(ind: Node) -> void:
	var a: Array = p.spek.jurang
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lalu := []
	for i in a.size() - 1:
		var u := Vector3(a[i][0], a[i][2] + 0.25, a[i][1])
		var w := Vector3(a[i + 1][0], a[i + 1][2] + 0.25, a[i + 1][1])
		if i == 2:      # air terjun digambar sendiri
			lalu = []
			continue
		var n := int(ceil(u.distance_to(w) / 8.0))
		for k in n + 1:
			var c := u.lerp(w, k / float(n))
			var d := (w - u)
			d.y = 0.0
			var kn := d.cross(Vector3.UP).normalized() * (lerpf(a[i][3], a[i + 1][3], k / float(n)) + 1.2)
			var kini := [c - kn, c + kn]
			if not lalu.is_empty():
				for v: Vector3 in [lalu[0], kini[1], lalu[1], lalu[0], kini[0], kini[1]]:
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
			lalu = kini
	st.index()
	var m := st.commit()
	var mt: ShaderMaterial = p.mat_shader("air", {"derau": "derau"}, {"warna": Color(0.20, 0.30, 0.27), "arus": Vector2(0.02, -0.16)})
	mt.resource_name = "air"
	m.surface_set_material(0, mt)
	var mi := MeshInstance3D.new()
	mi.name = "SungaiGunung"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.tambah(mi)
	# air terjun: lembar melengkung dari bibir tebing ke kolam
	var at := Vector3(a[2][0], a[2][2] + 0.3, a[2][1])
	var bw := Vector3(a[3][0], a[3][2] + 0.2, a[3][1])
	var kn := (bw - at).cross(Vector3.UP).normalized()
	var maju := Vector3(bw.x - at.x, 0, bw.z - at.z).normalized()
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lapis in 2:
		for i in 10:
			for k in 6:
				var v := []
				var uv := []
				for e in [[k, i], [k + 1, i], [k + 1, i + 1], [k, i + 1]]:
					var f: float = e[1] / 10.0
					var g: float = e[0] / 6.0 * 2.0 - 1.0
					var lb := lerpf(3.6, 5.4, f) * (1.0 if lapis == 0 else 0.62)
					var o := at + maju * (1.0 + 9.0 * sqrt(f) + lapis * 0.7 - absf(g) * 0.8) + kn * g * lb
					o.y = lerpf(at.y, bw.y - 0.3, f * f * 0.45 + f * 0.55)
					v.append(o)
					uv.append(Vector2(e[0] / 6.0, f))
				for q in [0, 1, 2, 0, 2, 3]:
					st.set_normal(maju)
					st.set_uv(uv[q])
					st.set_color(Color(1, 1, 1, 1.0 if lapis == 0 else 0.6))
					st.add_vertex(v[q])
	m = st.commit()
	var am := ShaderMaterial.new()
	am.shader = load(p.D + "shader/air_terjun.gdshader")
	am.set_shader_parameter("derau", p.Bahan._tex("derau"))
	am.resource_name = "air_terjun"
	m.surface_set_material(0, am)
	mi = MeshInstance3D.new()
	mi.name = "AirTerjun"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.tambah(mi)
	# batu besar di tebing air terjun dan sepanjang sungai
	for i in 46:
		var g := rng.randf_range(-1.0, 1.0)
		var f := rng.randf()
		var o := at + maju * (rng.randf_range(-1.0, 3.0) + 9.0 * f) + kn * signf(g) * (4.6 + absf(g) * 9.0)
		o.y = p.h_di(o.x, o.z) - 0.4
		taruh("batu_alam", _acak(o, 1.6, 4.6, 0.6), "besar", "")
	for i in a.size() - 1:
		var u := Vector3(a[i][0], a[i][2], a[i][1])
		var w := Vector3(a[i + 1][0], a[i + 1][2], a[i + 1][1])
		if i == 2:
			continue
		for k in int(u.distance_to(w) / 4.2):
			var c := u.lerp(w, rng.randf())
			var s := (w - u).cross(Vector3.UP).normalized() * (5.0 + rng.randf_range(-2.6, 2.2)) * (1.0 if k % 2 == 0 else -1.0)
			c += s
			if p.dari_tepi(c.x, c.z) < 1.5 and not p.di_jembatan(p.jalur.terdekat(c), -2.0):
				continue
			c.y = maxf(p.h_di(c.x, c.z), c.y - 0.2) - 0.15
			taruh("batu_alam", _acak(c, 0.5, 1.9, 0.5), "besar", "")
	# lengkung baja di bawah jembatan jurang
	var s: float = (p.jemb_a + p.jemb_b) * 0.5
	var arah: Vector3 = p.jalur.arah(s)
	arah.y = 0.0
	taruh("lengkung_baja", Transform3D(Basis(Vector3.UP, atan2(-arah.z, arah.x)), p.jalur.di(s)), "besar", "", "", ind)


# --- Tumbuhan ----------------------------------------------------------------------------------------------------------

func _di_teh(x: float, z: float) -> bool:
	for k: Dictionary in p.spek.teh:
		var a := deg_to_rad(float(k.arah))
		var r := Vector2(x - k.di[0], z - k.di[1])
		var v := r.dot(Vector2(cos(a), sin(a)))
		if absf(r.dot(Vector2(-sin(a), cos(a)))) < float(k.lebar) * 0.5 + 3.0 and v > -5.0 and v < float(k.panjang) + 7.0:
			return true
	return false


func _tumbuhan() -> void:
	var b: Array = p.spek.batas
	var n := {}
	for i in 8600:
		var x := rng.randf_range(b[0] + 8, b[2] - 8)
		var z := rng.randf_range(b[1] + 8, b[3] - 8)
		if p.di_teras(x, z) >= 0.0:
			continue
		var pos := Vector3(x, p.h_di(x, z) - 0.12, z)
		if p.normal_di(x, z).y < 0.50 or not _bebas(pos, 3.2):
			continue
		if _di_teh(x, z):      # pohon pelindung jarang di kebun teh
			if rng.randf() < 0.035 and not _dekat(n, pos, 16.0):
				tanam("pohon_b", _acak(pos, 0.55, 0.75), _rona(0.1))
			continue
		var dj: float = p.dekat_jalan(x, z)[0]
		var hutan := smoothstep(-0.02, 0.24, p.noise.get_noise_2d(x * 2.2 + 300, z * 2.2)) * smoothstep(18.0, 40.0, pos.y)
		var tepi := maxf(maxf(b[0] + 110 - x, x - b[2] + 110), maxf(b[1] + 100 - z, z - b[3] + 100))
		hutan = maxf(hutan, smoothstep(0.0, 60.0, tepi) * 0.95)
		var r := rng.randf()
		if r < (0.16 if pos.y > 24.0 else 0.22) + hutan * 0.62:
			var k := rng.randf()
			var jn := "pohon_c" if k < 0.62 else ("pohon_b" if k < 0.86 else "pohon_a")      # cemara gunung paling banyak
			if pos.y < 22.0 and tepi < 40.0:
				jn = ["mangga", "pohon_a", "bambu", "pisang", "pohon_c"][int(k * 5.0) % 5]
			if dj < p.jalur.lebar * 0.5 + 2.7 or _dekat(n, pos, 3.8):
				continue
			tanam(jn, _acak(pos, 0.78, 1.32), _rona(0.14) * (Color(0.82, 0.98, 0.90) if jn == "pohon_c" else Color.WHITE))
		elif r < 0.60 and dj < 120.0:
			tanam("kembang" if rng.randf() < 0.22 else "semak", _acak(pos, 0.5, 1.35), _rona(0.2))
		elif r > 0.972:
			_batu.append(_acak(pos, 0.5, 2.0, 0.4))
	# bunga berjajar di tepi jalan kota kecil
	var s := 10.0
	while s < p.s_dari_t(4.4):
		var a: Vector3 = p.jalur.arah(s)
		for sisi in [-1.0, 1.0]:
			var pos: Vector3 = p.jalur.di(s) + Vector3(-a.z, 0, a.x).normalized() * float(sisi) * (p.jalur.lebar * 0.5 + 2.6)
			if _bebas(pos, 0.4) and p.dari_tepi(pos.x, pos.z) > 2.0:
				pos.y = p.h_di(pos.x, pos.z) - 0.05
				tanam("kembang", _acak(pos, 0.42, 0.62), _rona(0.12))
		s += 5.2


# --- Benda khas ------------------------------------------------------------------------------------------------------------

func _tambahan(ind: Node) -> void:
	_teras(ind)
	_teh(ind)
	_sungai(ind)
	for tt in [[0.18, 1], [4.42, -1]]:
		var s: float = p.s_dari_t(tt[0])
		taruh("gapura", Transform3D(p.jalur.basis_di(s, tt[1]), p.jalur.di(s) - Vector3(0, 0.1, 0)), "besar", "mesh", "", ind, 112)
	# gazebo pandang, rumah plastik, tandon: letak di dekat jalan, dicari tempat datar yang kosong
	for q in [["gazebo", 11.55, 1, 13.0], ["gazebo", 17.35, 1, 12.0], ["gazebo", 22.6, 1, 13.0], ["tandon", 5.9, -1, 14.0], ["tandon", 23.7, 1, 14.0], ["musholla", 9.3, 1, 14.0], ["pos_ronda", 1.42, 1, 9.0], ["pos_ronda", 26.6, 1, 9.5]]:
		_dekat_jalan(q[0], p.s_dari_t(q[1]), float(q[2]), q[3], ind)
	for q in [[2, 34.0, 1.0], [2, 96.0, -1.0], [5, 96.0, 1.0], [5, 30.0, -1.0], [1, 24.0, 1.0]]:
		var j = p.jalan_ke(q[0])
		for i in 2:
			var a: Vector3 = j.arah(q[1] + i * 7.0)
			var kn := Vector3(-a.z, 0, a.x).normalized() * float(q[2])
			var o: Vector3 = j.di(q[1] + i * 7.0) + kn * (j.lebar * 0.5 + 10.5)
			var ys := [p.h_di(o.x, o.z), p.h_di(o.x + kn.x * 5, o.z + kn.z * 5), p.h_di(o.x - kn.x * 5, o.z - kn.z * 5)]
			if _bebas(o, 7.0) and p.di_teras(o.x, o.z) < 0.0 and ys.max() - ys.min() < 1.6:
				o.y = ys.max() - 0.1
				taruh("rumah_plastik", _hadap(o, -kn), "besar", "kotak")
	p.akar.set_meta("warga_jalan", _orang)
	print("pekerja kebun: ", _orang.size())


func _dekat_jalan(nama: String, s: float, sisi: float, jarak: float, ind: Node) -> void:
	for geser in 14:
		for ss: float in [sisi, -sisi]:
			var sg := s + (geser / 2 + geser % 2) * 7.0 * (1.0 if geser % 2 == 0 else -1.0)
			var a: Vector3 = p.jalur.arah(sg)
			var kn := Vector3(-a.z, 0, a.x).normalized() * ss
			var o: Vector3 = p.jalur.di(sg) + kn * (p.jalur.lebar * 0.5 + jarak - 4.7)
			o.y = p.h_di(o.x, o.z)
			if _bebas(o, 5.0) and p.dari_tepi(o.x, o.z) > 4.2 and p.di_teras(o.x, o.z) < 0.0 and absf(o.y - p.jalur.di(sg).y) < 1.8:
				taruh(nama, _hadap(o - Vector3(0, 0.05, 0), -kn), "besar", "mesh", "", ind)
				return
	print("tidak ada tempat untuk ", nama)


func _hiasan_tempat(q: Dictionary) -> void:
	super(q)
	var u: Vector2 = q.uk
	var j: String = q.t.jenis
	var kiri := -u.x * 0.5
	var kanan := u.x * 0.5
	var isi: Array = {
		"terminal_sayur": [["tumpukan_sayur", kiri + 3.0, -3.0], ["tumpukan_sayur", kiri + 6.2, -3.4], ["tumpukan_peti", kiri + 9.6, -3.0], ["parkir_b0", kanan - 11.4, -4.4], ["parkir_b1", kanan - 14.6, -4.4], ["drum", kanan - 2.4, 0.5], ["pedagang0", kiri + 4.0, -9.4]],
		"pasar": [["parkir_a1", kanan - 3.0, -6.5], ["parkir_c0", kanan - 6.0, -6.5], ["pedagang1", kiri + 6.0, -11.6]],
		"kios_tani": [["parkir_b1", kanan - 3.2, -3.4], ["tong", kiri + 1.6, -1.0], ["tumpukan_sayur", kiri + 3.0, -4.0]],
		"pabrik_teh": [["parkir_b0", kiri + 4.0, -6.0], ["parkir_b1", kiri + 7.2, -6.0], ["parkir_a0", kanan - 3.0, -5.0], ["parkir_c1", kanan - 7.0, -6.0], ["tumpukan_peti", kanan - 11.0, -4.0], ["drum", kanan - 2.4, -1.0]],
		"peternakan": [["parkir_b0", kanan - 3.6, -5.0], ["drum", kanan - 7.0, -4.6], ["drum", kanan - 8.4, -4.2], ["tong", kiri + 2.0, -2.0]],
		"kebun_teh": [["parkir_b1", kanan - 3.6, -3.4], ["tumpukan_peti", kanan - 7.4, 1.5]],
		"kebun_sayur": [["parkir_b0", kanan - 3.4, -3.0], ["tong", kanan - 6.6, 1.6]],
		"gudang": [["parkir_b1", kanan - 4.0, -6.0], ["tumpukan_peti", kiri + 6.0, -4.0]],
		"rumah_makan": [["parkir_a2", kiri + 9.0, -5.0]],
	}.get(j, [])
	for e in isi:
		taruh(e[0], _t_pad(q, Vector3(e[1], 0, e[2]), rng.randf_range(-0.12, 0.12)), "kecil", "kotak")
	if j in ["kios_tani", "pabrik_teh", "peternakan", "terminal_sayur", "rumah_makan"]:
		for i in 6:
			taruh("umbul", _t_pad(q, Vector3(kiri + 1.0 + i * (u.x - 2.0) / 5.0, 0, -u.y * 0.5 + 0.7)), "kecil", "")
