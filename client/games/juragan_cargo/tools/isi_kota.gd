extends "res://games/juragan_cargo/tools/isi_pantai.gd"
## Isi peta Kota: jalan beraspal dengan trotoar, simpang berlampu, bundaran, jalan layang, deretan ruko, taman, dan gedung.

const SUDUT := 5.0            # jari-jari lengkung sudut simpang
const TROT := 2.6
const RAMPING := {"rumah_p": 0.7, "rumah_b": 0.6, "gerobak": 0.6, "halte": 0.8}      # benda kecil di kota sangat banyak
var _air_tab := PackedVector3Array()


# --- Jalan ------------------------------------------------------------------------------------------------

func jalan() -> void:
	var mat: ShaderMaterial = p.mat_shader("jalan_kota", {"aspal_d": "aspal_d", "derau": "derau"})
	mat.resource_name = "jalan_kota"
	var ind := Node3D.new()
	ind.name = "Jalan"
	p.tambah(ind)
	for ji in p.cabang.size() + 1:
		_badan_jalan(ji, mat, ind)
	_muka_simpang(mat, ind)
	for ji in p.cabang.size() + 1:
		_trotoar(ji)
	p._tabrakan(_trot_f, "beton", ind)
	_jalan_layang(ind)


func _di_layang(ji: int, s: float) -> bool:
	if ji != 0:
		return false
	var i: int = int(round(s / p.jalur.langkah)) % p.jalur.titik.size()
	return p.layang[i] == 1


func _badan_jalan(ji: int, mat: Material, ind: Node) -> void:
	var j = p.jalan_ke(ji)
	var w: float = j.lebar * 0.5
	var pen := [[-w, -0.03], [-w * 0.5, 0.02], [0.0, 0.05], [w * 0.5, 0.02], [w, -0.03]]
	var n := int(ceil(j.panjang / 2.0))
	var st: float = j.panjang / n
	var i0 := 0
	while i0 < n:
		var i1 := mini(i0 + 110, n)
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(i0, i1 + 1):
			var s := minf(i * st, j.panjang)
			var c: Vector3 = j.di(s)
			var a: Vector3 = j.arah(s)
			var k := Vector3(-a.z, 0, a.x).normalized()
			for q in pen:
				var v: Vector3 = c + k * float(q[0]) + Vector3.UP * float(q[1])
				t.set_normal(Vector3.UP)
				t.set_uv(Vector2(q[0], s))
				t.set_uv2(Vector2(w, 0))
				t.set_color(Color(0, 1, 1))
				t.add_vertex(v)
		var m := pen.size()
		for i in i1 - i0:
			for e in m - 1:
				var a := i * m + e
				for q in [a, a + m, a + 1, a + 1, a + m, a + m + 1]:
					t.add_index(q)
		_jadi_jalan(t, mat, "J%d_%d" % [ji, i0], ind)
		i0 = i1


func _jadi_jalan(t: SurfaceTool, mat: Material, nama: String, ind: Node) -> void:
	var mesh := t.commit()
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.name = nama
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.tambah(mi, ind)
	p._tabrakan(mesh.get_faces(), "aspal", ind)


## Lengan simpang: [arah keluar, setengah lebar, jalan, s, tanda arah] untuk tiap jalan yang keluar dari simpul.
func _lengan(e: Array) -> Array:
	var o := []
	for q in [e[0], e[1]]:
		var j = p.jalan_ke(q[0])
		for ar in [1.0, -1.0]:
			var s: float = q[1] + ar * 14.0
			if not j.tutup and (s < 0.0 or s > j.panjang):
				continue
			var d: Vector3 = j.di(q[1] + ar * 10.0) - j.di(q[1])
			d.y = 0.0
			o.append([d.normalized(), j.lebar * 0.5, q[0], q[1], ar])
	o.sort_custom(func(a: Array, b: Array) -> bool: return atan2(a[0].z, a[0].x) < atan2(b[0].z, b[0].x))
	return o


## Bidang aspal simpang (tanpa marka) dengan sudut melengkung, zebra, dan garis henti.
func _muka_simpang(mat: Material, ind: Node) -> void:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e: Array in p.simpul:
		var o := Vector3(e[2].x, 5.0, e[2].z)
		if e[2].bundar:
			_bundaran(t, o, e)
			continue
		var l := _lengan(e)
		var pol := PackedVector2Array()
		for i in l.size():      # keliling: ujung lengan, lalu sudut ke lengan berikutnya
			var a: Array = l[i]
			var b: Array = l[(i + 1) % l.size()]
			var ka := Vector2(-a[0].z, a[0].x)      # kiri-kanan lengan (berlawanan jarum jam di bidang x-z)
			var da := Vector2(a[0].x, a[0].z)
			var db := Vector2(b[0].x, b[0].z)
			var pj: float = _lebar_lain(e, a) + SUDUT + 4.6
			pol.append(da * pj - ka * float(a[1]))
			pol.append(da * pj + ka * float(a[1]))
			if absf(da.dot(db)) < 0.3:
				var pusat: Vector2 = da * (float(b[1]) + SUDUT) + db * (float(a[1]) + SUDUT)
				for k in 6:
					var u := k / 5.0 * PI * 0.5
					pol.append(pusat - db * SUDUT * cos(u) - da * SUDUT * sin(u))
			else:
				pass
		for i in Geometry2D.triangulate_polygon(pol):
			_v_jalan(t, o + Vector3(pol[i].x, 0.075, pol[i].y), Color(0, 0, 1))
		for a: Array in l:
			var muka := _lebar_lain(e, a) + SUDUT
			var kn := Vector3(-a[0].z, 0, a[0].x)
			var w: float = a[1]
			var x := -w + 0.5
			while x < w - 0.3:      # zebra
				_kotak_cat(t, o + a[0] * (muka + 0.4) + kn * (x + 0.25), a[0] * 2.6, kn * 0.5)
				x += 1.0
			# garis henti di sisi kendaraan yang datang (lajur kiri dari arah datang = kanan arah keluar dibalik)
			_kotak_cat(t, o + a[0] * (muka + 3.7) + kn * (w * 0.5), a[0] * 0.4, kn * (w - 0.5))
	_jadi_jalan(t, mat, "Simpang", ind)


## Setengah lebar jalan yang dipotong lengan ini.
func _lebar_lain(e: Array, a: Array) -> float:
	var lain: Array = e[1] if int(e[0][0]) == int(a[2]) else e[0]
	return p.jalan_ke(lain[0]).lebar * 0.5


func _v_jalan(t: SurfaceTool, v: Vector3, c: Color) -> void:
	t.set_normal(Vector3.UP)
	t.set_uv(Vector2(v.x, v.z))
	t.set_uv2(Vector2(50.0, 0))
	t.set_color(c)
	t.add_vertex(v)


func _kotak_cat(t: SurfaceTool, a: Vector3, maju: Vector3, lebar: Vector3) -> void:
	a.y += 0.10
	var v := [a - lebar * 0.5, a + lebar * 0.5, a + lebar * 0.5 + maju, a - lebar * 0.5 + maju]
	var ur := [0, 1, 2, 0, 2, 3]
	if (v[1] - v[0]).cross(v[2] - v[0]).y > 0.0:
		ur = [0, 2, 1, 0, 3, 2]
	for i in ur:
		_v_jalan(t, v[i], Color(1, 0, 1))


func _bundaran(t: SurfaceTool, o: Vector3, e: Array) -> void:
	for i in 40:
		var a := TAU * i / 40.0
		var b := TAU * (i + 1) / 40.0
		for v in [Vector3.ZERO, Vector3(cos(a), 0, sin(a)) * 20.5, Vector3(cos(b), 0, sin(b)) * 20.5]:
			_v_jalan(t, o + v + Vector3.UP * 0.085, Color(0, 0, 1))
	for i in 26:      # garis lingkar putus-putus
		var a := TAU * i / 26.0
		var d := Vector3(cos(a), 0, sin(a))
		_kotak_cat(t, o + d * 19.3 - d.cross(Vector3.UP) * 0.7 - Vector3.UP * 0.01, d.cross(Vector3.UP) * 1.4, d * 0.16)
	for l: Array in _lengan(e):
		var kn := Vector3(-l[0].z, 0, l[0].x)
		var x: float = -l[1] + 0.5
		while x < l[1] - 0.3:
			_kotak_cat(t, o + l[0] * 24.5 + kn * (x + 0.25), l[0] * 2.6, kn * 0.5)
			x += 1.0


var _trot_f := PackedVector3Array()


## Trotoar dua sisi dengan kanstin belang; terputus di simpang, landai di depan lapak.
func _trotoar(ji: int) -> void:
	var j = p.jalan_ke(ji)
	var w: float = j.lebar * 0.5
	var n := int(ceil(j.panjang / 3.0))
	var st: float = j.panjang / n
	for sisi in [-1.0, 1.0]:
		var dulu := []
		for i in n + 1:
			var s := minf(i * st, j.panjang)
			var c: Vector3 = j.di(s)
			var a: Vector3 = j.arah(s)
			var k := Vector3(-a.z, 0, a.x).normalized() * float(sisi)
			var ada := not _di_layang(ji, s) and _boleh_trotoar(ji, s, c + k * (w + 1.0), c)
			var h := 0.15
			for q: Dictionary in p.pads:
				if q.jalan == ji and int(q.sisi) == int(sisi) and not q.hias and not (q.umum and q.t.get("jenis", "") in ["taman"]) and absf(j.beda(s, q.s)) < q.uk.x * 0.5 - 1.0:
					h = 0.035
			var kini := [c + k * w + Vector3.UP * -0.05, c + k * (w + 0.04) + Vector3.UP * h, c + k * (w + 0.30) + Vector3.UP * h, c + k * (w + TROT) + Vector3.UP * (h - 0.02), c + k * (w + TROT + 0.05) + Vector3.UP * -0.35]
			if ada and not dulu.is_empty():
				var g = _sel("besar", c)
				var belang := i % 2 == 0
				_lembar(g, dulu, kini, sisi, s, belang)
			dulu = kini if ada else []


func _boleh_trotoar(ji: int, s: float, pt: Vector3, c: Vector3) -> bool:
	for e: Array in p.simpul:
		var jr := Vector2(c.x - e[2].x, c.z - e[2].z).length()
		if e[2].bundar:
			if jr < 21.5:
				return false
			continue
		if jr > 40.0:
			continue
		for q in [e[0], e[1]]:
			if int(q[0]) == ji:
				continue
			var lain = p.jalan_ke(q[0])
			var sl: float = lain.terdekat(pt)
			if not lain.tutup and (sl < 0.6 or sl > lain.panjang - 0.6) and lain.jarak_ke(pt, sl) > lain.lebar * 0.5 + 0.2:
				continue      # sisi seberang simpang tiga: trotoar menerus
			if lain.jarak_ke(pt, sl) < lain.lebar * 0.5 + SUDUT - 0.4:
				return false
	return true


func _lembar(g, a: Array, b: Array, sisi: float, s: float, belang: bool) -> void:
	for lapis in 2:
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		for e in [0, 1] if lapis == 0 else [2, 3]:
			var v := [a[e], a[e + 1], b[e + 1], b[e]]
			var nr: Vector3 = (v[1] - v[0]).cross(v[3] - v[0]).normalized()
			var ur := [0, 1, 2, 0, 2, 3]
			if nr.y < 0.0 or (absf(nr.y) < 0.02 and nr.dot(v[0] - v[1]) < 0.0):
				nr = -nr
			if ((v[1] - v[0]) as Vector3).cross(v[2] - v[0]).dot(nr) > 0.0:
				ur = [0, 2, 1, 0, 3, 2]
			for i in ur:
				t.set_normal(Vector3.UP if e in [1, 2] else nr)
				t.set_color(Color.WHITE)
				t.set_uv(Vector2(v[i].x, v[i].z))
				t.add_vertex(v[i])
				_trot_f.append(v[i])
		var m := t.commit()
		m.surface_set_material(0, _nama("paving#f4f0e8" if lapis == 1 else ("polos#c8c8c2" if belang else "polos#26282c")))
		g.tambah(m)


## Jalan layang: pelat, dinding penahan di tanjakan, pilar, dan pagar tepi.
func _jalan_layang(ind: Node) -> void:
	var j = p.jalur
	_jst = SurfaceTool.new()
	_jst.begin(Mesh.PRIMITIVE_TRIANGLES)
	_jtab = PackedVector3Array()
	var w: float = j.lebar * 0.5 + 0.35
	var n: int = j.titik.size()
	for i in n:
		if p.layang[i] == 0:
			continue
		var s: float = i * j.langkah
		var a: Vector3 = j.di(s)
		var b: Vector3 = j.di(s + j.langkah)
		var h: float = minf(a.y, b.y) - 5.0
		var kn: Vector3 = j.arah(s).cross(Vector3.UP).normalized()
		if h > 0.25:
			if h < 4.0:      # tanjakan pejal
				_balok(a, b, w * 2.0 + 0.3, h + 0.6, Vector3.DOWN * (0.12 + (h + 0.6) * 0.5))
			else:
				_balok(a, b, w * 2.0 + 0.3, 0.9, Vector3.DOWN * 0.57)
				if absf(a.z) > 8.4 and i % 8 == 0:
					for g in [-0.55, 0.55]:
						var q: Vector3 = a + kn * w * g
						_balok(q - Vector3(0, 0, 0.45), q + Vector3(0, 0, 0.45), 0.9, h + 0.2, Vector3.DOWN * (h * 0.5 + 0.8))
		for g in [-1.0, 1.0]:
			if h > 0.12:
				_balok(a + kn * w * g, b + kn * w * g, 0.28, 0.85, Vector3.UP * 0.38)
	var m := _jst.commit()
	m.surface_set_material(0, _nama("beton#c8c6c0"))
	_sel("besar", Vector3(p.spek.layang.x, 0, p.spek.layang.z)).tambah(m)
	p._tabrakan(_jtab, "beton", ind)


# --- Tumbuhan ------------------------------------------------------------------------------------------------

func _tumbuhan() -> void:
	var b: Array = p.spek.batas
	var n := {}
	for ji in p.cabang.size() + 1:      # pohon peneduh di tepi trotoar
		var j = p.jalan_ke(ji)
		var s := 14.0
		while s < j.panjang - 10.0:
			for sisi in [-1.0, 1.0]:
				var a: Vector3 = j.arah(s)
				var pos: Vector3 = j.di(s) + Vector3(-a.z, 0, a.x).normalized() * float(sisi) * (j.lebar * 0.5 + TROT - 0.7)
				pos.y = 5.0
				if _di_layang(ji, s) or _dekat_simpul(pos, 22.0) or _depan_lapak(ji, s, sisi):
					continue
				if _dekat(n, pos, 6.0):
					continue
				tanam("mangga" if int(s / 26.0) % 3 != 1 else "pohon_a", _acak(pos, 0.50, 0.66, 0.02), _rona(0.12))
				_pot.append(pos)
			s += 26.0
	for q: Dictionary in p.pads:
		if q.t.get("jenis", "") == "taman":
			_taman(q, n)
	for i in 5200:
		var x := rng.randf_range(b[0] + 8, b[2] - 8)
		var z := rng.randf_range(b[1] + 8, b[3] - 8)
		var pos := Vector3(x, 0, z)
		if not _bebas(pos, 2.6) or p.dari_tepi(x, z) < 7.0:
			continue
		pos.y = p.h_di(x, z) - 0.1
		var luar := maxf(maxf(-262.0 - x, x - 262.0), maxf(-262.0 - z, z - 262.0))
		var r := rng.randf()
		if r < (0.45 if luar > 25.0 else 0.26):
			if _dekat(n, pos, 4.6):
				continue
			var k := rng.randf()
			tanam("mangga" if k < 0.35 else ("pohon_a" if k < 0.6 else ("pohon_b" if k < 0.8 else ("pisang" if k < 0.9 else "kelapa"))), _acak(pos, 0.7, 1.1), _rona())
		elif r < 0.62:
			tanam("semak" if rng.randf() < 0.8 else "kembang", _acak(pos, 0.5, 1.2), _rona(0.2))


var _pot: Array[Vector3] = []


func _dekat_simpul(o: Vector3, r: float) -> bool:
	for e: Array in p.simpul:
		if Vector2(o.x - e[2].x, o.z - e[2].z).length() < r + (8.0 if e[2].bundar else 0.0):
			return true
	return false


func _depan_lapak(ji: int, s: float, sisi: float) -> bool:
	for q: Dictionary in p.pads:
		if q.jalan == ji and int(q.sisi) == int(sisi) and not q.hias and absf(p.jalan_ke(ji).beda(s, q.s)) < q.uk.x * 0.5 + 1.0:
			return true
	return false


## Taman kota: rumput, pohon besar melingkar, semak berbunga di tepi jalur setapak.
func _taman(q: Dictionary, n: Dictionary) -> void:
	for i in 46:
		var u := Vector3(rng.randf_range(-0.47, 0.47) * q.uk.x, 0, rng.randf_range(-0.47, 0.47) * q.uk.y)
		if absf(u.x) < 5.0 or absf(u.z) < 5.0 or u.length() < 17.0:
			continue
		var pos: Vector3 = _t_pad(q, u).origin
		if _dekat(n, pos, 7.5):
			continue
		tanam(["mangga", "pohon_a", "pohon_b"][i % 3], _acak(pos, 0.75, 1.05), _rona(0.12))
	for i in 60:
		var g := (i % 30) / 29.0 - 0.5
		var u := Vector3(g * q.uk.x * 0.94, 0, 3.6 if i < 30 else -3.6)
		if absf(u.x) < 14.0:
			continue
		tanam("kembang", _t_pad(q, u, i).scaled_local(Vector3.ONE * 0.55), _rona(0.15))
	for i in 60:
		var g := (i % 30) / 29.0 - 0.5
		var u := Vector3(3.6 if i < 30 else -3.6, 0, g * q.uk.y * 0.94)
		if absf(u.z) < 14.0:
			continue
		tanam("kembang", _t_pad(q, u, i).scaled_local(Vector3.ONE * 0.55), _rona(0.15))


func _rumput() -> void:
	for i in 5200:
		var ji: int = rng.randi() % (p.cabang.size() + 1)
		var j = p.jalan_ke(ji)
		var s := rng.randf() * float(j.panjang)
		var a: Vector3 = j.arah(s)
		var pos: Vector3 = j.di(s) + Vector3(-a.z, 0, a.x).normalized() * (j.lebar * 0.5 + 3.4 + pow(rng.randf(), 1.5) * 26.0) * (1.0 if i % 2 == 0 else -1.0)
		if p.dari_tepi(pos.x, pos.z) < 3.2 or _di_muka(pos, -1.4):
			continue
		pos.y = p.h_di(pos.x, pos.z) - 0.04
		tanam("bunga" if rng.randf() < 0.08 else "rumput", _acak(pos, 0.5, 1.0), _rona(0.14) * 1.1)
	for q: Dictionary in p.pads:
		if q.t.get("jenis", "") == "taman":
			for i in 1100:
				var u := Vector3(rng.randf_range(-0.49, 0.49) * q.uk.x, -0.02, rng.randf_range(-0.49, 0.49) * q.uk.y)
				if absf(u.x) < 2.6 or absf(u.z) < 2.6 or Vector2(u.x, u.z).length() < 13.0:
					continue
				var t := _t_pad(q, u)
				tanam("bunga" if i % 13 == 0 else "rumput", _acak(t.origin, 0.4, 0.8), _rona(0.12) * 1.1)


func _bebas(pos: Vector3, r: float) -> bool:
	if p.dari_tepi(pos.x, pos.z) < 3.4:
		return false
	for q in p.pads:
		if p.jarak_pad(q, pos.x, pos.z) < r:
			return false
	return true


# --- Bangunan dan perabot jalan ---------------------------------------------------------------------------------

func mesh_glb(nama: String) -> ArrayMesh:
	if RAMPING.has(nama) and not _mesh.has(nama):
		var m := super(nama)
		_mesh[nama] = Gabung.ringkas(m, RAMPING[nama])
	return super(nama)


func _bangunan(ind: Node) -> void:
	for q: Dictionary in p.pads:
		var jn: String = q.t.get("jenis", "")
		if jn == "taman" or q.t.bangunan == "" and q.umum:
			continue
		var bh := "paving#e8e4dc"
		if jn in ["pom", "gudang", "pabrik_minuman", "terminal_sayur", "pasar_induk"]:
			bh = "beton#e0dcd4"
		elif q.t.bangunan == "proyek":
			bh = "tanah"
		_alas(q, bh)
	super(ind)


## Kotak kecil mengikuti arah lapak.
func _kotak_arah(q: Dictionary, geser: Vector3, u: Vector3, bahan: String) -> void:
	_sel("kecil", q.pos).tambah(_mesh_kotak(u, bahan), _t_pad(q, geser))


## Alas halaman setinggi trotoar landai.
func _alas(q: Dictionary, bahan: String) -> void:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u: Vector2 = q.uk * 0.5
	for v in [Vector3(-u.x, 0.07, -u.y - 1.3), Vector3(u.x, 0.07, -u.y - 1.3), Vector3(u.x, 0.07, u.y), Vector3(-u.x, 0.07, -u.y - 1.3), Vector3(u.x, 0.07, u.y), Vector3(-u.x, 0.07, u.y)]:
		t.set_normal(Vector3.UP)
		t.set_color(Color.WHITE)
		t.set_uv(Vector2(v.x, v.z))
		t.add_vertex(v)
	var m := t.commit()
	m.surface_set_material(0, _nama(bahan))
	_sel("besar", q.pos).tambah(m, _t_pad(q, Vector3.ZERO))


## Halaman ruko: motor parkir, pot, bangku.
func _motor() -> String:
	return "motor%d" % (rng.randi() % 3)


func _halaman(q: Dictionary) -> void:
	var u: Vector2 = q.uk
	if q.has("gedung"):
		for i in 3:
			taruh(_motor(), _t_pad(q, Vector3(-u.x * 0.5 + 2.0 + i * 1.2, 0.05, -u.y * 0.5 + 2.4), 0.2), "kecil", "kotak")
		for s in [-1.0, 1.0]:
			tanam("semak", _t_pad(q, Vector3(s * (u.x * 0.5 - 2.0), 0.05, -u.y * 0.5 + 1.2)).scaled_local(Vector3.ONE * 0.8), _rona(0.1))
		return
	if (q.t.bangunan as String).begins_with("rumah"):
		super(q)
		return
	for i in maxi(0, rng.randi_range(-1, 2)):
		taruh(_motor(), _t_pad(q, Vector3(-u.x * 0.5 + 1.6 + i * 1.15, 0.05, -u.y * 0.5 + 1.5), rng.randf_range(-0.2, 0.2)), "kecil", "kotak")
	if rng.randf() < 0.16:
		taruh("gerobak", _t_pad(q, Vector3(u.x * 0.5 - 2.2, 0.05, -u.y * 0.5 + 1.3), rng.randf_range(-0.2, 0.2)), "kecil", "kotak")
	elif rng.randf() < 0.4:
		tanam("kembang", _t_pad(q, Vector3(u.x * 0.5 - 1.2, 0.05, -u.y * 0.5 + 1.0)).scaled_local(Vector3.ONE * 0.5), _rona(0.1))


func _hiasan_tempat(q: Dictionary) -> void:
	var u: Vector2 = q.uk
	var j: String = q.t.jenis
	var kiri := -u.x * 0.5
	if j in ["pasar_induk", "swalayan", "rumah_makan", "kantor_paket", "sekolah", "apotek", "toko_elektronik", "rumah_warga"]:
		for i in 7 if j == "pasar_induk" else 4:
			taruh(_motor(), _t_pad(q, Vector3(kiri + 2.0 + i * 1.2, 0.05, 3.4 - u.y * 0.5 + (i % 2) * 0.4), 0.15 * (i % 3) - 0.15), "kecil", "kotak")
	if j == "pasar_induk":
		var isi := ["gerobak", "tumpukan_sayur", "tumpukan_peti", "tumpukan_sayur", "gerobak"]
		for i in isi.size():
			taruh(isi[i], _t_pad(q, Vector3(8.0 + i * 3.6, 0.05, 5.0 - u.y * 0.5 + (i % 2) * 1.0), 0.3 * i), "kecil", "kotak")
	if j == "terminal_sayur":
		for i in 5:
			taruh("tumpukan_sayur" if i % 2 == 0 else "tumpukan_peti", _t_pad(q, Vector3(kiri + 3.0 + i * 3.2, 0.05, 1.0 + (i % 2)), 0.3 * i), "kecil", "kotak")
	if j in ["toko_kelontong", "toko_bangunan", "garasi", "pom", "rumah_makan"]:
		for i in 6 if j == "rumah_makan" else 2:
			taruh("umbul", _t_pad(q, Vector3(kiri + 1.0 + i * (u.x - 2.0) / (5.0 if j == "rumah_makan" else 1.0), 0, -u.y * 0.5 + 0.7)), "kecil", "")
	var kanan := u.x * 0.5
	var isi: Array = {
		"garasi": [["drum", kiri + 2.4, 3.0], ["parkir_b1", kiri + 3.2, -3.4], ["tong", kanan - 2.4, 2.0]],
		"pom": [["parkir_a2", kanan - 3.6, 6.5], ["parkir_c1", kanan - 6.8, 6.5], ["drum", kiri + 3.0, 7.0], ["tong", kiri + 5.6, 7.2]],
		"pasar_induk": [["parkir_b0", kiri + 3.4, -6.5], ["parkir_b1", kiri + 6.6, -6.5], ["parkir_c0", kiri + 9.8, -6.5], ["parkir_b0", kiri + 13.0, -6.5], ["pedagang0", kanan - 4.0, -8.0], ["pedagang1", kanan - 8.4, -8.4], ["kursi_meja", kanan - 6.2, -10.6], ["tong", kanan - 2.0, -5.0]],
		"swalayan": [["parkir_a0", kanan - 3.0, -4.6], ["parkir_a1", kanan - 6.0, -4.6], ["tong", kiri + 1.6, -2.0], ["pedagang2", kiri + 9.0, -10.4]],
		"toko_elektronik": [["parkir_a2", kanan - 2.6, -4.0], ["tong", kiri + 1.4, -1.0]],
		"toko_mebel": [["parkir_b0", kanan - 3.0, -4.0], ["parkir_b1", kanan - 6.0, -4.0], ["tumpukan_peti", kiri + 3.0, -1.0], ["drum", kiri + 3.0, -4.0]],
		"kantor_paket": [["parkir_b1", kanan - 3.0, -4.4], ["parkir_c1", kanan - 6.0, -4.4], ["tong", kiri + 1.6, -1.6]],
		"pabrik_minuman": [["parkir_b0", kiri + 4.0, -7.0], ["parkir_b1", kiri + 7.2, -7.0], ["parkir_a0", kanan - 4.0, -7.0], ["parkir_a1", kanan - 7.0, -7.0], ["parkir_a2", kanan - 10.0, -7.0], ["drum", kanan - 2.6, -1.0], ["drum", kanan - 4.0, -2.0], ["peti_susun", kiri + 3.0, -2.0]],
		"gudang": [["parkir_b1", kanan - 4.0, -6.4], ["parkir_b0", kanan - 7.2, -6.4], ["drum", kanan - 2.6, 0.0], ["tumpukan_peti", kiri + 9.4, -4.0]],
		"rumah_makan": [["parkir_a1", kanan - 2.8, -4.4], ["kursi_meja", kiri + 3.0, -2.6], ["kursi_meja", kiri + 6.0, -2.6], ["pedagang1", kiri + 3.0, -8.6]],
		"sekolah": [["parkir_a0", kanan - 3.6, -5.0], ["parkir_c0", kanan - 7.0, -5.0], ["pedagang0", kiri + 5.0, -14.4], ["pedagang2", kiri + 9.4, -14.4], ["tong", 3.0, -1.0]],
		"terminal_sayur": [["parkir_b0", kanan - 3.6, -5.0], ["parkir_b1", kanan - 6.8, -5.0], ["parkir_b0", kiri + 3.4, -5.0], ["drum", kanan - 2.6, -0.5]],
		"apotek": [["parkir_a2", kanan - 2.8, -4.0], ["tong", kiri + 1.6, -1.4]],
		"rumah_warga": [["parkir_a1", kanan - 3.0, -3.0], ["tong", kiri + 1.6, -3.0]],
		"toko_kelontong": [["pedagang2", kanan - 3.0, -4.0], ["kursi_meja", kanan - 3.4, -1.0]],
		"toko_bangunan": [["parkir_b1", kanan - 3.0, -3.6], ["drum", kiri + 2.4, -2.0]],
	}.get(j, [])
	for e in isi:
		taruh(e[0], _t_pad(q, Vector3(e[1], 0.06, e[2]), rng.randf_range(-0.06, 0.06)), "kecil", "kotak")
		if (e[0] as String).begins_with("parkir"):      # garis petak parkir
			for g in [-1.55, 1.55]:
				_kotak_arah(q, Vector3(e[1] + g, 0.085, e[2]), Vector3(0.11, 0.02, 4.6), "polos#ecebe4")
	if u.x > 27.0 and j != "pom":      # pagar belakang-samping dan pohon peneduh di sudut
		var x := kiri + 2.2
		while x < kanan - 1.5:
			taruh("pagar_kota", _t_pad(q, Vector3(x, 0.05, u.y * 0.5 - 0.2)), "besar", "kotak")
			x += 4.0
		for s in [-1.0, 1.0]:
			var z := u.y * 0.5 - 2.2
			while z > -u.y * 0.5 + 9.0:
				taruh("pagar_kota", _t_pad(q, Vector3(s * (kanan - 0.2), 0.05, z), PI * 0.5), "besar", "kotak")
				z -= 4.0
			tanam_langsung("mangga", _t_pad(q, Vector3(s * (kanan - 1.8), 0.0, u.y * 0.5 - 2.2), s).scaled_local(Vector3.ONE * 0.72))
			tanam_langsung("mangga", _t_pad(q, Vector3(s * (kanan - 1.5), 0.0, -u.y * 0.5 + 9.6), s * 2.0).scaled_local(Vector3.ONE * 0.6))
	if j == "gudang":
		for i in 3:
			taruh("peti_kemas%d" % i, _t_pad(q, Vector3(kiri + 4.5, 0.05, -2.0 + i * 5.8), 0.0), "besar", "kotak")


func _simpang() -> void:
	var data := []
	for i in p.simpul.size():
		var e: Array = p.simpul[i]
		var o := Vector3(e[2].x, 5.0, e[2].z)
		var l := _lengan(e)
		var tiang := []
		var muka := [0.0, 0.0]
		for a: Array in l:
			var m := _lebar_lain(e, a) + SUDUT + 4.1
			var sisi := 0 if int(e[0][0]) == int(a[2]) else 1
			muka[sisi] = m
			var kn := Vector3(-a[0].z, 0, a[0].x)
			# tiang di sudut kiri jauh dari arah kendaraan datang: seberang simpang, menghadap lengan ini
			if e[2].lampu:
				var q: Vector3 = o + a[0] * (_lebar_lain(e, a) + SUDUT - 0.6) + kn * (float(a[1]) + 1.0)
				var t := Transform3D(Basis.looking_at(a[0], Vector3.UP), q)
				taruh("lampu_lalin", t, "besar", "")
				_kotak_tiang(q, 0.14)
				var kepala: Vector3 = t * Vector3(3.3, 5.15, 0.0)      # ujung lengan tiang (di atas lajur)
				tiang.append([kepala.x, kepala.y, kepala.z, t.basis.get_euler().y, sisi])
				var samping: Vector3 = t * Vector3(0.0, 2.75, 0.0)
				tiang.append([samping.x, samping.y, samping.z, t.basis.get_euler().y, sisi])
			elif int(a[2]) >= 2 and not e[2].bundar and int(e[1][0]) == int(a[2]):
				_papan(-1, Transform3D(), 0, 0, 0)
		if e[2].lampu:
			data.append({"j": [e[0][0], e[1][0]], "s": [e[0][1], e[1][1]], "muka": muka, "geser": i * 4.7, "tiang": tiang})
	p.akar.set_meta("lampu_lalin", data)
	# penunjuk arah: [x, z, menghadap x, z, papan]
	for r in [[215.0, 158.8, 1, 0, 1], [98.8, 100.0, 0, 1, 8], [-98.8, 60.0, 0, -1, 4], [-60.0, -158.8, -1, 0, 5], [60.0, -141.2, 1, 0, 4], [-210.0, 8.4, 1, 0, 1], [130.0, -8.4, -1, 0, 7], [11.0, 258.8, 1, 0, 2], [258.8, 60.0, 0, 1, 6], [258.8, -60.0, 0, -1, 7], [-258.8, 128.0, 0, 1, 9]]:
		_papan(int(r[4]), Transform3D(Basis.looking_at(Vector3(r[2], 0, r[3]), Vector3.UP), Vector3(r[0], 5.05, r[1])), 3.0, 0.75, 2.7)


func _papan(idx: int, t: Transform3D, w: float, h: float, tinggi: float) -> void:
	if idx >= 0:
		super(idx, t, w, h, tinggi)


func _tepi_jalan(_ind: Node) -> void:
	for o in _pot:      # bak pohon
		_kotak(o + Vector3(0, 0.10, 0), Vector3(1.3, 0.30, 1.3), "beton#a8a69e", "kecil")
	for ji in p.cabang.size() + 1:
		var j = p.jalan_ke(ji)
		var s := 7.0
		var n := 0
		var kabel: Array[Vector3] = []
		while s < j.panjang - 5.0:
			var c: Vector3 = j.di(s)
			var a: Vector3 = j.arah(s)
			a.y = 0
			a = a.normalized()
			var kanan := Vector3(-a.z, 0, a.x)
			var sisi := 1.0 if n % 2 == 0 else -1.0
			var pos: Vector3 = c + kanan * sisi * (j.lebar * 0.5 + 0.55)
			var naik := _di_layang(ji, s)
			if naik:
				pos = c + kanan * sisi * (j.lebar * 0.5 + 0.35)
			if not _dekat_simpul(pos, 14.0):
				taruh("lampu_kota", Transform3D(Basis.looking_at(-kanan * sisi, Vector3.UP), pos), "kecil", "")
				if not naik:
					_kotak_tiang(pos, 0.12)
				lampu.append([pos.x - kanan.x * sisi * 2.0, pos.y + 6.7, pos.z - kanan.z * sisi * 2.0])
			if ji in [3, 4, 5]:      # tiang listrik hanya di jalan kecil
				var tl: Vector3 = c + kanan * (j.lebar * 0.5 + 2.3)
				if n % 2 == 0 and not _dekat_simpul(tl, 13.0):
					taruh("tiang_listrik", Transform3D(Basis.looking_at(a, Vector3.UP), tl), "besar", "")
					_kotak_tiang(tl, 0.16)
					kabel.append(tl)
				elif n % 2 == 0:
					kabel.append(Vector3.INF)
			s += 23.0
			n += 1
		_kabel(kabel)


func _tambahan(ind: Node) -> void:
	for e: Array in p.simpul:
		if e[2].bundar:
			var o := Vector3(e[2].x, 5.0, e[2].z)
			taruh("tugu", Transform3D(Basis(Vector3.UP, PI * 0.5), o), "besar", "mesh", "", ind)
			for i in 20:
				var a := TAU * i / 20.0
				tanam_langsung("kembang", Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * 0.55), o + Vector3(cos(a), 0.035, sin(a)) * 6.6 + Vector3.UP * 0.35))
	for q: Dictionary in p.pads:
		if q.t.get("jenis", "") == "taman":
			_isi_taman(q, ind)
	for h in [[0, -118.0, 159.4, 0, -1], [0, 122.0, -159.4, 0, 1], [1, -99.4, -122.0, 1, 0], [1, 99.4, 118.0, -1, 0], [2, 60.0, 9.0, 0, -1], [0, 259.4, -118.0, -1, 0]]:      # halte: jalan, x, z, hadap
		var t := Transform3D(Basis.looking_at(Vector3(h[3], 0, h[4]), Vector3.UP), Vector3(h[1], 5.12, h[2]))
		taruh("halte", t, "besar", "mesh", "", ind)
	for r in [[-140.0, 159.6, 0, -1, 0], [140.0, -159.4, 0, 1, 1], [99.6, -40.0, -1, 0, 2], [-99.6, 118.0, 1, 0, 1], [259.6, 40.0, -1, 0, 0]]:
		taruh("reklame%d" % r[4], Transform3D(Basis.looking_at(Vector3(r[2], 0, r[3]), Vector3.UP) * Basis(Vector3.UP, PI * 0.5), Vector3(r[0], 5.1, r[1])), "besar", "")
	_kampung_dalam()
	_pedagang_jalan()
	_kaki_langit()


## Rumah kampung kota di bagian dalam blok dan di pinggir kota (terlihat di sela ruko).
func _kampung_dalam() -> void:
	var n := 0
	var x := -330.0
	while x < 340.0:
		var z := -330.0
		while z < 350.0:
			var o := Vector3(x + rng.randf_range(-2.5, 2.5), 5.0, z + rng.randf_range(-2.5, 2.5))
			z += 15.5
			if p.dari_tepi(o.x, o.z) < 21.0 or (p.dekat_jalan(o.x, o.z)[0] > 48.0 and (absf(o.x) > 245.0 or absf(o.z) > 245.0)) or not _bebas(o, 7.0) or rng.randf() < 0.16:
				continue
			if absf(o.x - p.spek.layang.x) < 30.0 and absf(o.z) < 125.0 or absf(o.y - p.h_di(o.x, o.z)) > 0.8:
				continue
			o.y = p.h_di(o.x, o.z) + 0.05
			taruh(["rumah_p", "rumah_b", "rumah_d", "rumah_p", "rumah_a"][n % 5], Transform3D(Basis(Vector3.UP, PI * 0.5 * (rng.randi() % 4)), o), "besar", "kotak", p.spek.warna_rumah[n * 3 % 10])
			n += 1
		x += 15.5
	print("rumah dalam blok: ", n)


## Pedagang di trotoar beserta orangnya.
func _pedagang_jalan() -> void:
	var orang := []
	var n := 0
	for ji in p.cabang.size() + 1:
		var j = p.jalan_ke(ji)
		var s := 38.0
		while s < j.panjang - 20.0:
			var sisi := 1.0 if n % 2 == 0 else -1.0
			var a: Vector3 = j.arah(s)
			var kn := Vector3(-a.z, 0, a.x).normalized() * sisi
			var o: Vector3 = j.di(s) + kn * (j.lebar * 0.5 + 1.75)
			s += 61.0
			if _dekat_simpul(o, 18.0) or _di_layang(ji, s - 61.0) or _depan_lapak(ji, s - 61.0, sisi) or _pot.any(func(q: Vector3) -> bool: return q.distance_to(o) < 3.2):
				continue
			o.y = 5.14
			taruh("pedagang%d" % (n % 3), _hadap(o, -kn), "kecil", "kotak")
			orang.append([o.x + kn.x * 0.9, 5.14, o.z + kn.z * 0.9, atan2(kn.x, kn.z), ["bapak_b", "ibu", "tukang_b", "pemuda", "ibu_b"][n % 5]])
			var g := o + a * 2.3 - kn * 0.2
			orang.append([g.x, 5.14, g.z, atan2(a.x, a.z), ["anak_a", "ibu_b", "bapak_c", "nenek", "anak_c", "pemuda"][n % 6]])
			n += 1
	p.akar.set_meta("warga_jalan", orang)
	print("pedagang: ", n)


func tanam_langsung(jenis: String, t: Transform3D) -> void:
	_tanam.append([jenis, t, _rona(0.12)])


func _isi_taman(q: Dictionary, ind: Node) -> void:
	var u: Vector2 = q.uk
	for s in [[Vector3(0, 0.05, 0), Vector2(4.4, u.y)], [Vector3(0, 0.055, 0), Vector2(u.x, 4.4)]]:      # jalur setapak
		var t := SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		var w: Vector2 = s[1] * 0.5
		for v in [Vector3(-w.x, 0, -w.y), Vector3(w.x, 0, -w.y), Vector3(w.x, 0, w.y), Vector3(-w.x, 0, -w.y), Vector3(w.x, 0, w.y), Vector3(-w.x, 0, w.y)]:
			t.set_normal(Vector3.UP)
			t.set_color(Color.WHITE)
			t.set_uv(Vector2(v.x, v.z))
			t.add_vertex(v)
		var m := t.commit()
		m.surface_set_material(0, _nama("paving#d8b8a0"))
		_sel("besar", q.pos).tambah(m, _t_pad(q, s[0]))
	taruh("air_mancur", _t_pad(q, Vector3(0, 0.05, 0)), "besar", "mesh", "", ind)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		taruh("bangku_jalan", _t_pad(q, Vector3(cos(a) * 12.0, 0.03, sin(a) * 12.0), -a + PI * 0.5 + PI), "kecil", "kotak")
	for i in 3:
		taruh(["ayunan", "perosotan", "jungkat"][i], _t_pad(q, Vector3(-u.x * 0.32 + i * 6.0, 0.0, u.y * 0.28)), "besar", "kotak")
	for s in [-1.0, 1.0]:
		taruh("gerobak", _t_pad(q, Vector3(s * 8.0, 0.05, -u.y * 0.5 + 2.6), 0.2), "kecil", "kotak")
	_papan(12, _t_pad(q, Vector3(-9.0, 0, -u.y * 0.5 + 1.2)), 4.0, 1.0, 2.0)


## Siluet gedung jauh di kaki langit: satu mesh, tanpa batas jarak.
func _kaki_langit() -> void:
	var g := Gabung.new()
	for i in 90:
		var a := rng.randf() * TAU
		if absf(wrapf(a + 1.9, -PI, PI)) < 0.35:
			continue
		var r := rng.randf_range(470.0, 640.0)
		var h := rng.randf_range(18.0, 62.0) * (1.4 if rng.randf() < 0.15 else 1.0)
		var b := _mesh_kotak(Vector3(rng.randf_range(16, 34), h, rng.randf_range(16, 30)), "kaca_gedung#%s" % ["a8b8c4", "c8c0b0", "b0bcb8"][i % 3] if i % 2 == 0 else "samping#%s" % ["c8ccd0", "d8ccb8", "c0ccc8", "d8d0c8"][i % 4])
		g.tambah(b, Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)), Vector3(cos(a) * r - 35.0, 5.0 + h * 0.5 - 4.0, sin(a) * r)))
	var mi := MeshInstance3D.new()
	mi.name = "KakiLangit"
	mi.mesh = g.jadi({}, null, false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.tambah(mi)
