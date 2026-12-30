extends RefCounted
## Penggabung mesh: banyak permukaan berbahan lain-lain -> satu permukaan berbahan "gabung" (shader/gabung.gdshader).
## Dipakai alat pembangun (tools/) dan saat bermain untuk benda kecil.

const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const LAPIS := ["polos", "plester", "bata", "beton", "genteng", "genteng_tua", "seng", "papan", "papan_tua", "kayu", "ubin", "tanah", "batu", "kulit_kayu", "kulit_kelapa", "papan_nama",
	"papan_pantai", "rambu_pantai", "papan_kota", "rambu_kota", "paving", "kaca_gedung", "keramik", "samping",
	"papan_gunung", "rambu_gunung", "daun_teh", "kebun_petak"]
const LAMPU := ["lampu_depan", "lampu_sorot", "lampu_rem", "sein_kiri", "sein_kanan", "lampu_mundur"]
const SKALA := {"papan_mobil": 0.9}

static var _bahan: ShaderMaterial
static var papan_ganti := []         # peta selain desa: [bahan papan, nomor papan atau -1, bahan rambu]
static var lalu_lintas := false      # kendaraan lalu lintas: cat & kaca ikut digabung

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var u := PackedVector2Array()
var w := PackedVector2Array()
var ix := PackedInt32Array()
var sisa: Dictionary = {}        # nama bahan -> SurfaceTool untuk yang tidak bisa digabung


static func shader_dasar() -> ShaderMaterial:
	if _bahan == null:
		_bahan = baru()
		_bahan.resource_name = "gabung"
	return _bahan


## Bahan baru dengan parameter lampu sendiri (satu per kendaraan).
static func baru() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://games/juragan_cargo/shader/gabung.gdshader")
	m.set_shader_parameter("tekstur", load("res://games/juragan_cargo/assets/tekstur/susun_d.jpg"))
	var wr := PackedColorArray()
	for l in LAMPU:
		wr.append(Color(Bahan.LAMPU[l][1]))
	m.set_shader_parameter("lampu_warna", wr)
	m.set_shader_parameter("lampu", PackedFloat32Array([0, 0, 0, 0, 0, 0]))
	return m


## [lapisan, skala uv, warna, kasar, logam] untuk nama bahan; [] bila tidak bisa digabung.
static func arti(nama: String, dinding := "") -> Array:
	var p := nama.split("#")
	var h := p[1] if p.size() > 1 else ""
	var kend := h == "mobil"
	var b := p[0]
	if b == "samping":
		return [LAPIS.find(b), 1.0 / 9.6, Color(h if h != "" else (dinding if dinding != "" else "e0d6c0")), 0.92, 0.0]
	if b == "dinding":
		b = "plester"
		h = dinding if dinding != "" else "e0d6c0"
	if b in LAMPU:
		return [100 + LAMPU.find(b), 1.0, Color(Bahan.LAMPU[b][0]), 0.12, 0.0]
	if b in ["papan", "papan2"] and kend:
		return [LAPIS.find("papan" if b == "papan" else "papan_tua"), 0.9, Color.WHITE, 0.85, 0.0]
	if kend:
		h = ""
	if kend and Bahan.MOBIL.has(b):
		var m: Array = Bahan.MOBIL[b]
		return [0, 1.0, Color(m[0]), m[2], m[1]]
	if b == "rambu":
		return [80, 1.0, Color.WHITE, 0.6, 0.0]
	if b.begins_with("papan_") and LAPIS.find(b) >= 15 or b.begins_with("rambu_"):
		return [LAPIS.find(b), 1.0, Color.WHITE, 0.6, 0.0]
	if lalu_lintas and b == "cat":
		return [90, 1.0, Color.WHITE, 0.3, 0.0]
	if lalu_lintas and b == "kaca":
		return [0, 1.0, Color("0b0f11"), 0.06, 0.3]
	if lalu_lintas and b == "pelat":
		return [0, 1.0, Color("e8e8e4"), 0.5, 0.0]
	if b in ["cat", "kaca", "panel", "pelat", "lukis"]:
		return []
	if b == "jendela_nyala":
		return [0, 1.0, Color("26323a"), 2.0, 0.0]
	if b == "kaca_rumah":
		return [0, 1.0, Color("20303a"), 0.1, 0.2]
	if b == "warna_licin" or b == "plastik":
		return [0, 1.0, Color(h) if h != "" else Color.WHITE, 0.35, 0.0]
	if b == "warna_logam" or b == "logam":
		return [0, 1.0, Color(h) if h != "" else Color.WHITE, 0.42, 0.6]
	if b in LAPIS and b != "polos":
		var d: Array = Bahan.DUNIA[b]
		if b == "kaca_gedung":
			return [LAPIS.find(b), d[1], Color(h) if h != "" else Color.WHITE, 0.12, 0.15]
		return [LAPIS.find(b), d[1], Color(h) if h != "" else (Color(0.78, 0.78, 0.80) if b == "seng" else Color.WHITE), 0.45 if b == "seng" else (0.4 if b == "ubin" else 0.92), 0.35 if b == "seng" else 0.0]
	return [0, 1.0, Color(h) if h != "" else Color.WHITE, 0.85, 0.0]


## Tambahkan mesh. mobil=true: nama bahan dibaca sebagai bahan kendaraan. warna_kali: rona tambahan.
func tambah(m: Mesh, t := Transform3D.IDENTITY, dinding := "", mobil := false, warna_kali := Color.WHITE) -> void:
	var nb := t.basis.inverse().transposed()
	for s in m.get_surface_count():
		var mt := m.surface_get_material(s)
		var nm := mt.resource_name if mt != null else "polos"
		var papan := -1
		if not papan_ganti.is_empty() and nm in ["papan_nama", "rambu"]:
			papan = int(papan_ganti[1]) if nm == "papan_nama" else -1
			nm = papan_ganti[0 if nm == "papan_nama" else 2]
		var ar := arti(nm + ("#mobil" if mobil and not "#" in nm and not nm in LAMPU else ""), dinding)
		var a := m.surface_get_arrays(s)
		var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var an: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var ac = a[Mesh.ARRAY_COLOR]
		var au = a[Mesh.ARRAY_TEX_UV]
		var ai = a[Mesh.ARRAY_INDEX]
		if ar.is_empty():
			var kunci := nm.split("#")[0]
			if not sisa.has(kunci):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				sisa[kunci] = st
			sisa[kunci].append_from(m, s, t)
			continue
		var o := v.size()
		var wr: Color = (ar[2] as Color).srgb_to_linear()
		var kode := Vector2(ar[0], ar[3])
		for i in av.size():
			v.append(t * av[i])
			n.append((nb * an[i]).normalized())
			var q: Color = ac[i] if ac != null and ac.size() > i else Color.WHITE
			c.append(Color(q.r * wr.r * warna_kali.r, q.g * wr.g * warna_kali.g, q.b * wr.b * warna_kali.b, 1.0 - float(ar[4])))
			var uv: Vector2 = au[i] * float(ar[1]) if au != null and au.size() > i else Vector2.ZERO
			if papan >= 0:
				uv = Vector2(fposmod(uv.x, 0.5) + (papan % 2) * 0.5, fposmod(uv.y, 0.125) + (papan / 2) * 0.125)
			u.append(uv)
			w.append(kode)
		if ai != null and ai.size() > 0:
			for i in ai:
				ix.append(o + i)
		else:
			for i in av.size():
				ix.append(o + i)


func kosong() -> bool:
	return v.is_empty() and sisa.is_empty()


## Mesh hasil. bahan_lain: nama -> Material untuk permukaan sisa. lod: buat tingkat detail (alat pembangun).
func jadi(bahan_lain: Dictionary = {}, bahan: Material = null, lod := false) -> ArrayMesh:
	var im := ImporterMesh.new()
	if not v.is_empty():
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = u
		a[Mesh.ARRAY_TEX_UV2] = w
		a[Mesh.ARRAY_INDEX] = ix
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, bahan if bahan != null else shader_dasar(), "gabung")
	for k in sisa:
		var m: ArrayMesh = sisa[k].commit()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0), [], {}, bahan_lain.get(k), k)
	if lod:
		im.generate_lods(25.0, 60.0, [])
	var o := im.get_mesh()
	for i in o.get_surface_count():
		o.surface_set_name(i, im.get_surface_name(i))
	return o


## Cara singkat: satu mesh berbahan banyak menjadi satu permukaan.
static func dari(m: Mesh, dinding := "", lod := false) -> ArrayMesh:
	var g = load("res://games/juragan_cargo/scripts/gabung.gd").new()
	g.tambah(m, Transform3D.IDENTITY, dinding)
	return g.jadi({}, null, lod)


## Kurangi segitiga kira-kira menjadi `rasio` (dipakai alat pembangun; bentuk tetap dekat dengan aslinya).
static func ringkas(m: ArrayMesh, rasio: float) -> ArrayMesh:
	var o := ArrayMesh.new()
	for s in m.get_surface_count():
		var im := ImporterMesh.new()
		var a := m.surface_get_arrays(s)
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
		im.generate_lods(25.0, 60.0, [])
		var ingin: float = (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() * rasio
		var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for l in im.get_surface_lod_count(0):
			var ix := im.get_surface_lod_indices(0, l)
			if m.surface_get_name(s) != "lukis" and ix.size() >= ingin * 0.7 and absf(ix.size() - ingin) < absf(best.size() - ingin):
				best = ix
		# buang titik yang tidak dipakai lagi
		var peta := {}
		var pakai := PackedInt32Array()
		var baru_ix := PackedInt32Array()
		for i in best:
			if not peta.has(i):
				peta[i] = pakai.size()
				pakai.append(i)
			baru_ix.append(peta[i])
		var b := []
		b.resize(Mesh.ARRAY_MAX)
		for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
			if a[k] == null or a[k].size() == 0:
				continue
			var isi = a[k].duplicate()
			isi.resize(pakai.size())
			for i in pakai.size():
				isi[i] = a[k][pakai[i]]
			b[k] = isi
		b[Mesh.ARRAY_INDEX] = baru_ix
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
		o.surface_set_material(o.get_surface_count() - 1, m.surface_get_material(s))
		o.surface_set_name(o.get_surface_count() - 1, m.surface_get_name(s))
	return o
