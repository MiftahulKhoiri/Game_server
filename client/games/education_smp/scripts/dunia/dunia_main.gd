extends Node3D
## Dunia 3D Petualangan Hidup SMP (Kontrak 4 di docs/SMP_PETUALANGAN_HIDUP.md; daftar tempat di TEMPAT.md).
## Peta + suasana + pemain + kamera + warga + keramaian + hewan + lalu lintas + penanda. Tidak tahu apa-apa tentang misi:
## INTI memasang tokoh/barang/tujuan dan mendengarkan sinyal.

signal interaksi(jenis: String, id: String)      # npc, tempat, barang, foto, rahasia, keluar
signal fokus(teks: String)                       # teks petunjuk di dekat tombol AKSI ("" = tidak ada)
signal tempat_masuk(id: String)
signal pemain_pulih(sebab: String)               # pemain dikembalikan ke titik aman (air/jatuh/macet)

const D := "res://games/education_smp/assets/dunia/"
const Tempat := preload("res://games/education_smp/scripts/dunia/tempat.gd")
const Jalur := preload("res://games/education_smp/scripts/dunia/jalur.gd")
const Suasana := preload("res://games/education_smp/scripts/dunia/suasana.gd")
const Pemain := preload("res://games/education_smp/scripts/dunia/pemain.gd")
const Kamera := preload("res://games/education_smp/scripts/dunia/kamera.gd")
const Kendali := preload("res://games/education_smp/scripts/dunia/kendali.gd")
const PetaMini := preload("res://games/education_smp/scripts/dunia/peta_mini.gd")
const Penanda := preload("res://games/education_smp/scripts/dunia/penanda.gd")
const Warga := preload("res://games/education_smp/scripts/dunia/warga.gd")
const Keramaian := preload("res://games/education_smp/scripts/dunia/keramaian.gd")
const Hewan := preload("res://games/education_smp/scripts/dunia/hewan.gd")
const LaluLintas := preload("res://games/education_smp/scripts/dunia/lalu_lintas.gd")
const LampuLalin := preload("res://games/education_smp/scripts/dunia/lampu_lalin.gd")
const Rute := preload("res://games/education_smp/scripts/dunia/rute.gd")
const Suara := preload("res://games/education_smp/scripts/dunia/suara.gd")
const Bahan := preload("res://games/education_smp/scripts/dunia/bahan.gd")
const Uji := preload("res://games/education_smp/scripts/dunia/uji_jalan.gd")

# jarak tampil per kelompok petak (m) untuk hemat, seimbang, tinggi
const JAUH := {"besar": [150.0, 250.0, 430.0], "kecil": [55.0, 95.0, 170.0], "rendah": [38.0, 60.0, 95.0]}
const RUMAH := [48.0, 85.0, 140.0]       # di luar ini rumah memakai bentuk sederhana
const POHON := [26.0, 50.0, 90.0]        # di luar ini pohon menjadi papan
const MEDAN := [100.0, 170.0, 240.0]
const JARAK_MASUK := 14.0
const CAT_SEPEDA := Color("1f6f8c")

var id := ""
var info: Dictionary
var jalur = Jalur.new()                  # jalan utama melingkar
var jalan: Array = []
var suasana: Node3D
var peta: Node3D
var pemain: CharacterBody3D
var kamera: Camera3D
var kendali: Control
var peta_mini: Control
var lalu: Node3D
var hewan: Node3D
var keramaian: Node3D
var penanda: Node3D
var suara: Node
var rute = Rute.new()
var lampu_jalan: Array[Vector3] = []
var punya_sepeda := true
var mutu := 1

var _bahan: Dictionary = {}
var _bola: Array[OmniLight3D] = []
var _pendar: MultiMeshInstance3D
var _tempat: Dictionary = {}             # id -> {id, nama, jenis, pos, hadap, npc, npc_nama, npc_pos, inti}
var _tokoh: Dictionary = {}              # id -> {node, nama, tanda: Label3D, nama3d: Label3D, badan}
var _barang: Dictionary = {}             # uid -> {node, jenis, label, pos}
var _tujuan := Vector3.INF
var _garis := PackedVector3Array()
var _fokus := ["", ""]
var _teks := ""
var _di_tempat := ""
var _t := 0.0
var _t2 := 0.0
var _t_rute := 9.0
var _bicara := ""
var _jeda := false
var _siap := false
var _bentuk := CapsuleShape3D.new()
var _sepeda_parkir: Node3D
var _uji = null
var uji_alasan := ""                     # sebab uji_jalan_ke terakhir gagal
var _pohon: Dictionary = {}              # petak 4 m -> letak batang
var _cat_sepeda := CAT_SEPEDA


func _init() -> void:
	kendali = Kendali.new()
	peta_mini = PetaMini.new()


func _notification(w: int) -> void:
	if w == NOTIFICATION_PREDELETE:      # Control yang belum dipasang INTI ikut dibuang
		for c in [kendali, peta_mini]:
			if is_instance_valid(c) and not c.is_inside_tree() and c.get_parent() == null:
				c.free()


# ---------------------------------------------------------------- membangun

func bangun(id_peta: String, ctx: Dictionary = {}) -> void:
	_bongkar()
	id = id_peta if Tempat.NAMA.has(id_peta) else "desa"
	mutu = clampi(int(ctx.get("mutu", 1)), 0, 2)
	info = JSON.parse_string(FileAccess.get_file_as_string(D + "peta/%s/jalur.json" % id))
	jalur = Jalur.new()
	jalur.muat(info)
	jalan = [jalur]
	for c: Dictionary in info.get("cabang", []):
		var j := Jalur.new()
		j.muat(c)
		jalan.append(j)
	peta = (load(D + "peta/%s/dunia.scn" % id) as PackedScene).instantiate()
	add_child(peta)
	_pohon_padat()
	suasana = Suasana.new()
	suasana.cuaca_acak = bool(ctx.get("cuaca_acak", false))
	suasana.jam = float(ctx.get("jam", 8.0))
	add_child(suasana)
	_kumpul_bahan()
	_papan_baru()
	suasana.wajah = info.get("wajah", {}).duplicate()
	if id == "kota":
		suasana.wajah["senja"] = 0.85
	for l: Array in info.get("lampu", []):
		lampu_jalan.append(Vector3(l[0], l[1], l[2]))
	suasana.malam_berubah.connect(_malam)
	suasana.terapkan()
	_bentuk.radius = 0.30
	_bentuk.height = 1.5
	rute = Rute.new()
	rute.siapkan(jalan)
	_susun_tempat()
	pemain = Pemain.new()
	add_child(pemain)
	pemain.siapkan(str(ctx.get("hero", "putra")))
	pemain.air = {"desa": 2.6, "pantai": 0.0}.get(id, -INF)
	pemain.pulih.connect(func(s: String) -> void: pemain_pulih.emit(s))
	kamera = Kamera.new()
	add_child(kamera)
	penanda = Penanda.new()
	add_child(penanda)
	suara = Suara.new()
	add_child(suara)
	suara.suasana = suasana
	suara.latar = {"pantai": "ombak", "kota": "ramai"}.get(id, "")
	pemain.langkah.connect(suara.langkah)
	_isi_warga()
	_isi_hidup()
	punya_sepeda = bool(ctx.get("sepeda", true))
	kendali.boleh_sepeda = punya_sepeda
	_pasang_kendali()
	peta_mini.pasang(info, daftar_tempat())
	var p = ctx.get("posisi")
	var awal: Dictionary = _tempat[str(info.awal)]
	if p is Array and p.size() == 3 or p is Vector3:
		var v: Vector3 = p if p is Vector3 else Vector3(p[0], p[1], p[2])
		pemain.taruh(_titik_bebas(v), awal.hadap)
	else:
		pemain.taruh(awal.pos, awal.hadap)
	kamera.siapkan(pemain)
	kamera.make_current()
	atur_mutu(mutu)
	_malam(suasana.malam)
	_cat_sepeda = CAT_SEPEDA
	atur_gaya(ctx.get("gaya", {}))
	_siap = true


func _bongkar() -> void:
	_siap = false
	if id == "":
		return
	if suara != null and is_instance_valid(suara):
		suara.diam()
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for q in [_bahan, _tempat, _tokoh, _barang, _pohon]:
		q.clear()
	_bola.clear()
	lampu_jalan.clear()
	_pendar = null
	_sepeda_parkir = null
	_uji = null
	_tujuan = Vector3.INF
	_garis = PackedVector3Array()
	_fokus = ["", ""]
	_teks = ""
	_di_tempat = ""
	_bicara = ""


func _kumpul_bahan() -> void:
	for mi: MeshInstance3D in peta.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as ShaderMaterial
			if m != null and not _bahan.has(m.resource_name):
				_bahan[m.resource_name] = m
	for n in ["medan", "jalan_aspal", "jalan_tanah", "jalan_cabang", "gabung", "jalan_kota"]:
		if _bahan.has(n):
			suasana.bahan_basah.append(_bahan[n])
	for n in ["air", "laut"]:
		if _bahan.has(n):
			suasana.bahan_air.append(_bahan[n])


func _papan_baru() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e: Array in Tempat.PAPAN[id]:
		var n := Vector3(e[1].x, 0, e[1].y).normalized()
		var kn := Vector3.UP.cross(n)              # kanan bila dilihat dari depan
		var w: float = float(e[2]) * 0.5
		var h: float = float(e[2]) * 0.125
		var l := float(e[3])
		var u0 := (int(e[4]) % 2) * 0.5 + 0.004
		var v0 := (int(e[4]) / 2) * 0.125 + 0.002
		for lapis in 2:            # muka bertulisan, lalu punggung gelap
			var p: Array = []
			for q in [[-1, 1], [1, 1], [1, -1], [-1, -1]]:
				p.append(e[0] + kn * w * q[0] * (1.0 if lapis == 0 else -1.0) + Vector3.UP * h * q[1] - n * 0.05 * lapis)
			var uv := [Vector2(u0, v0), Vector2(u0 + 0.492, v0), Vector2(u0 + 0.492, v0 + 0.121), Vector2(u0, v0 + 0.121)]
			for i in [0, 1, 2, 0, 2, 3]:
				st.set_normal(n if lapis == 0 else -n)
				st.set_color(Color.WHITE if lapis == 0 else Color(0.08, 0.08, 0.09))
				st.set_uv(uv[i])
				st.set_uv2(Vector2(l if lapis == 0 else 0.0, 0.6))
				st.add_vertex(p[i])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _bahan.gabung
	add_child(mi)


## Peta asal hanya memadatkan pohon di tepi jalan. Di sini semua batang pohon diberi tabrakan (silinder bersama).
func _pohon_padat() -> void:
	var sb := StaticBody3D.new()
	sb.name = "Batang"
	sb.collision_layer = 1
	sb.collision_mask = 0
	add_child(sb)
	var cy := CylinderShape3D.new()
	cy.radius = 0.24
	cy.height = 3.2
	var pemilik := sb.create_shape_owner(sb)
	var rid := sb.get_rid()
	sb.shape_owner_add_shape(pemilik, cy)
	PhysicsServer3D.body_set_shape_transform(rid, 0, Transform3D(Basis.IDENTITY, Vector3(0, -500, 0)))
	var ind := peta.get_node_or_null("Jauh")
	if ind == null:
		return
	for mi: MeshInstance3D in ind.get_children():
		var a := mi.mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
		for i in range(0, v.size() - 3, 4):
			var jenis := int((u[i].x + u[i + 1].x) * 4.0)
			if jenis == 6:             # pisang: batang lunak, boleh dilewati
				continue
			var kk := Vector2i(floori(v[i].x / 4.0), floori(v[i].z / 4.0))
			if not _pohon.has(kk):
				_pohon[kk] = PackedVector3Array()
			_pohon[kk].append(v[i])
			PhysicsServer3D.body_add_shape(rid, cy.get_rid(), Transform3D(Basis.IDENTITY, v[i] + Vector3.UP * 1.3))
	sb.set_meta("bentuk", cy)


func _isi_warga() -> void:
	for t: Dictionary in _tempat.values():
		if t.npc != "":
			_tokoh_baru(t.id, t.npc_nama, t.npc, t.npc_pos, t.npc_hadap, "")
	# pangkalan ojek / perahu cepat
	var o: Dictionary = _tempat[Tempat.OJEK[id]]
	var perahu := id == "pantai"
	var bs := Basis(Vector3.UP, o.hadap)
	var p := _titik_bebas(o.pos + bs * Vector3(4.6, 0, 1.0))
	_tokoh_baru("ojek", "Perahu Cepat" if perahu else "Pangkalan Ojek", "petugas" if id != "pantai" else "petani", p, o.hadap + PI * 0.5, "")
	_tokoh.ojek["keluar"] = true
	if not perahu:
		var mt := MeshInstance3D.new()
		mt.mesh = load(D + "model/sepedamotor_bodi.res")
		var b := Bahan.gabung()
		b.set_shader_parameter("cat", Color("1f7a44"))
		mt.material_override = b
		mt.position = _tanah(p + bs * Vector3(0.9, 0, 0.7), p.y)
		mt.rotation.y = o.hadap + 0.5
		mt.visibility_range_end = 70.0
		add_child(mt)


func _isi_hidup() -> void:
	var hemat := mutu == 0
	if info.has("lampu_lalin"):
		var ll := LampuLalin.new()
		add_child(ll)
		ll.siapkan(self)
		lalu = LaluLintas.new()
		lalu.lampu = ll
	else:
		lalu = LaluLintas.new()
	add_child(lalu)
	lalu.pemain = pemain
	lalu.jauh = [110.0, 160.0, 220.0][mutu]
	lalu.campur = info.get("campur", [])
	var lain := []
	for i in range(1, jalan.size()):
		if jalan[i].tutup:
			lain.append([jalan[i], [2, 4, 5][mutu]])
	lalu.siapkan(jalur, [4, 6, 8][mutu], 7, lain)
	lalu.klakson.connect(func(q: Vector3) -> void: suara.di("klakson", q.distance_to(pemain.global_position), 0.28))
	hewan = Hewan.new()
	add_child(hewan)
	hewan.siapkan(self, pemain, lalu, 0 if hemat else 1)
	hewan.bunyi.connect(func(j: String, q: Vector3) -> void: suara.di(j, q.distance_to(pemain.global_position), 0.45))
	keramaian = Keramaian.new()
	add_child(keramaian)
	keramaian.siapkan(self, pemain, 0 if hemat else 1)


func _pasang_kendali() -> void:
	for q in [[kendali.aksi, aksi], [kendali.lompat, _lompat], [kendali.sepeda, _tombol_sepeda], [kendali.kamera, _tombol_kamera], [kendali.usap, _usap]]:
		if not (q[0] as Signal).is_connected(q[1]):
			(q[0] as Signal).connect(q[1])


# ---------------------------------------------------------------- tempat

func _susun_tempat() -> void:
	var ubah: Dictionary = Tempat.UBAH[id]
	var pusat: Array = Tempat.INTI[id]
	var semua: Dictionary = info.tempat.duplicate()
	semua.merge(info.get("umum", {}))
	for k: String in semua:
		var t: Dictionary = semua[k]
		var u: Dictionary = ubah.get(k, {})
		var a := Vector3(t.arah[0], 0, t.arah[1])
		var o := Vector3(t.pos[0], t.pos[1], t.pos[2])
		var np: Vector3
		if t.get("npc_pos", []).size() == 3:
			np = Vector3(t.npc_pos[0], t.npc_pos[1], t.npc_pos[2])
		else:
			np = o + a * (float(t.uk[1]) * 0.5 - 6.0) + a.cross(Vector3.UP) * 2.5
		if u.has("npc_geser"):
			np += a.cross(Vector3.UP) * float(u.npc_geser[0]) + a * float(u.npc_geser[1])
		_catat(k, u.get("nama", t.nama), t.jenis, np, a, u.get("npc", t.get("npc", "")), u.get("npc_nama", t.get("npc_nama", "")), pusat)
	for k: String in Tempat.TAMBAH[id]:
		var t: Dictionary = Tempat.TAMBAH[id][k]
		var o := Vector3(t.pos[0], float(t.get("y", 60.0)), t.pos[1])
		if not t.has("y"):
			o = _tanah(o, 0.0)
		var a := Basis(Vector3.UP, deg_to_rad(float(t.get("hadap", 0.0)))) * Vector3.FORWARD
		_catat(k, t.nama, t.jenis, o, a, t.npc, t.npc_nama, pusat)


func _catat(k: String, nama: String, jenis: String, np: Vector3, a: Vector3, npc: String, npc_nama: String, pusat: Array) -> void:
	np = _titik_bebas(np, 0.0, jenis == "jembatan")
	var p := _titik_bebas(np + a * 2.3) if npc != "" else np
	if npc != "" and p.distance_to(np) < 1.2:
		p = _titik_bebas(np + a * 3.4)
	if npc != "" and p.distance_to(np) > 2.8:       # titik pemain bergeser (pohon/jalan): warganya ikut mendekat
		np = _titik_bebas(p + (np - p).normalized() * 2.1)
	var h := np - p
	_tempat[k] = {"id": k, "nama": nama, "jenis": jenis, "pos": p, "hadap": atan2(-h.x, -h.z) if npc != "" and h.length() > 0.3 else atan2(-a.x, -a.z), "npc": npc, "npc_nama": npc_nama,
		"npc_pos": np, "npc_hadap": atan2(-a.x, -a.z), "inti": Vector2(p.x - pusat[0], p.z - pusat[1]).length() < float(pusat[2])}


## Titik tanah/lantai di bawah p (mulai sedikit di atasnya).
func _tanah(p: Vector3, y_gagal: float) -> Vector3:
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.6, p + Vector3.DOWN * 90.0, 1))
	return h.position if not h.is_empty() else Vector3(p.x, y_gagal, p.z)


func _bebas(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _bentuk
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.98)
	q.collision_mask = 1 | 8
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _dekat_pohon(p: Vector3, r: float) -> bool:
	var k := Vector2i(floori(p.x / 4.0), floori(p.z / 4.0))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q: Vector3 in _pohon.get(k + Vector2i(dx, dz), PackedVector3Array()):
				if Vector2(q.x - p.x, q.z - p.z).length() < r:
					return true
	return false


## Titik terdekat yang bisa dijejak: ada tanah cukup datar, tidak di air, tidak di dalam benda, dan tidak terkurung.
func _titik_bebas(p: Vector3, r_awal := 0.0, boleh_jalan := false) -> Vector3:
	var ruang := get_world_3d().direct_space_state
	var air: float = {"desa": 2.6, "pantai": 0.0}.get(id, -INF)
	var cadangan := Vector3.INF
	for i in 90:
		var r := r_awal + sqrt(float(i)) * 0.62
		var a := i * 2.39996
		var o := p + Vector3(cos(a), 0, sin(a)) * (r if i > 0 or r_awal > 0.0 else 0.0)
		var h := ruang.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.6, o + Vector3.DOWN * 30.0, 1))
		if h.is_empty() or h.normal.y < 0.80 or h.position.y < air - 0.12:
			continue
		if absf(h.position.y - p.y) > 2.0 and p.y > -50.0 and cadangan != Vector3.INF:
			continue
		var t: Vector3 = h.position
		if not _bebas(t):
			continue
		if cadangan == Vector3.INF:
			cadangan = t
		if _dekat_pohon(t, 3.2) or (not boleh_jalan and rute.di_jalan(t)):         # jangan muncul di bawah tajuk atau di tengah jalan
			continue
		# tidak terkurung: sedikitnya 4 dari 8 arah terbuka sejauh 2,2 m
		var buka := 0
		for k in 8:
			var ar := Vector3(cos(TAU * k / 8.0), 0, sin(TAU * k / 8.0))
			if ruang.intersect_ray(PhysicsRayQueryParameters3D.create(t + Vector3.UP * 0.7, t + Vector3.UP * 0.7 + ar * 2.2, 1)).is_empty():
				buka += 1
		if buka >= 4:
			return t
	return cadangan if cadangan != Vector3.INF else p


func pos_tempat(k: String) -> Vector3:
	if not _tempat.has(k):
		push_warning("tempat tidak dikenal: " + k)
		return posisi_pemain()
	return _tempat[k].pos


func daftar_tempat() -> Array:
	return _tempat.values()


func ada_tempat(k: String) -> bool:
	return _tempat.has(k)


## Dipakai keramaian.gd / hewan.gd: data asli peta.
func tempat(k: String) -> Dictionary:
	return info.tempat.get(k, info.get("umum", {}).get(k, {}))


func posisi_pemain() -> Vector3:
	return pemain.global_position if pemain != null else Vector3.ZERO


func pindah(k: String) -> void:
	if not _tempat.has(k):
		push_warning("tempat tidak dikenal: " + k)
		return
	naik_sepeda(false)
	if _sepeda_parkir != null:
		_sepeda_parkir.queue_free()
		_sepeda_parkir = null
	var t: Dictionary = _tempat[k]
	pemain.taruh(_titik_bebas(t.pos), t.hadap)
	kamera.langsung()
	_di_tempat = ""
	_t2 = 9.0
	_t_rute = 9.0


# ---------------------------------------------------------------- tokoh & barang

func _tokoh_baru(k: String, nama: String, model: String, p: Vector3, yaw: float, td: String) -> void:
	var w := Warga.new()
	w.rinci = [0.30, 0.8, 1.0][mutu]
	add_child(w)
	w.global_position = p
	w.siapkan(model, yaw)
	w.lihat = pemain
	var sb := StaticBody3D.new()
	sb.collision_layer = 8
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = 0.24
	c.height = 1.6
	cs.shape = c
	cs.position.y = 0.8
	sb.add_child(cs)
	w.add_child(sb)
	var noda := Bahan.noda(0.40)
	noda.position.y = 0.035
	w.add_child(noda)
	var l: Label3D = penanda.tulis(w, nama, w.tinggi + 0.24, 40, 0.0046, Color.WHITE, 8.5)
	_tokoh[k] = {"node": w, "nama": nama, "nama3d": l, "tanda": null, "teks_tanda": "", "keluar": false}
	atur_tanda(k, td)


## d: {nama, model, tempat | pos, arah (derajat, opsional), tanda}
func tambah_tokoh(k: String, d: Dictionary) -> void:
	buang_tokoh(k)
	var p: Vector3
	var yaw := 0.0
	if d.get("pos") != null:
		var q = d.pos
		p = _titik_bebas(q if q is Vector3 else Vector3(q[0], q[1], q[2]))
		var h := posisi_pemain() - p
		yaw = atan2(-h.x, -h.z)
	else:
		var t: Dictionary = _tempat.get(str(d.get("tempat", info.awal)), _tempat[str(info.awal)])
		# berdiri menyebar setengah lingkaran di depan titik tempat, menghadap ke titik itu
		var bs := Basis(Vector3.UP, t.hadap)
		p = Vector3.INF
		for i in 26:
			var sd := deg_to_rad([-38.0, 38.0, -72.0, 72.0, 0.0, -104.0, 104.0, -20.0, 20.0, -55.0, 55.0, -88.0, 88.0][i % 13])
			var c := _titik_bebas(t.pos + bs * Vector3(sin(sd), 0, -cos(sd)) * (2.5 if i < 13 else 3.9))
			var jr := c.distance_to(t.pos)
			if jr < 1.3 or jr > 6.0 or absf(c.y - t.pos.y) > 1.2 or not _tersambung(t.pos, c):
				continue
			var rapat := false
			for e: Dictionary in _tokoh.values():
				rapat = rapat or (e.node as Node3D).global_position.distance_to(c) < 1.25
			for e: Dictionary in _barang.values():
				rapat = rapat or (e.pos as Vector3).distance_to(c) < 1.1
			if not rapat:
				p = c
				break
		if p == Vector3.INF:
			p = _titik_bebas(t.pos, 2.6)
		var h: Vector3 = t.pos - p
		yaw = atan2(-h.x, -h.z)
	if d.get("arah") != null and (d.arah is float or d.arah is int):
		yaw = deg_to_rad(float(d.arah))
	_tokoh_baru(k, str(d.get("nama", k)), str(d.get("model", "pemuda")), p, yaw, str(d.get("tanda", "")))


func buang_tokoh(k: String) -> void:
	if not _tokoh.has(k):
		return
	if _bicara == k:
		bicara(k, false)
	(_tokoh[k].node as Node).queue_free()
	_tokoh.erase(k)


func ada_tokoh(k: String) -> bool:
	return _tokoh.has(k)


func atur_tanda(k: String, td: String) -> void:
	if not _tokoh.has(k):
		return
	var e: Dictionary = _tokoh[k]
	if e.teks_tanda == td:
		return
	e.teks_tanda = td
	if e.tanda != null:
		e.tanda.queue_free()
		e.tanda = null
	if td != "":
		e.tanda = penanda.tanda(e.node, td, e.node.tinggi + 0.72)


## d: {jenis, tempat | pos, label}
func tambah_barang(uid: String, d: Dictionary) -> void:
	buang_barang(uid)
	var p: Vector3
	if d.get("pos") != null:
		var q = d.pos
		p = _titik_bebas(q if q is Vector3 else Vector3(q[0], q[1], q[2]))
	else:
		var o := pos_tempat(str(d.get("tempat", info.awal)))
		p = _titik_bebas(o, 3.2)
		for i in 14:       # sebar supaya tidak bertumpuk dengan barang/tokoh lain
			var a := i * 2.39996 + float(hash(uid) % 100) * 0.063
			var c := _titik_bebas(o + Vector3(cos(a), 0, sin(a)) * (3.4 + (i % 4) * 0.9))
			if absf(c.y - o.y) > 1.6 or c.distance_to(o) < 2.0 or c.distance_to(o) > 9.0:
				continue
			var bentrok := false
			for e: Dictionary in _barang.values():
				bentrok = bentrok or (e.pos as Vector3).distance_to(c) < 2.4
			for e: Dictionary in _tokoh.values():
				bentrok = bentrok or (e.node as Node3D).global_position.distance_to(c) < 2.0
			if not bentrok and _tersambung(o, c):
				p = c
				break
	var jenis := str(d.get("jenis", "barang"))
	var n: Node3D = penanda.barang(jenis, str(d.get("label", "")))
	add_child(n)
	n.global_position = p
	n.rotation.y = float(hash(uid) % 628) * 0.01
	_barang[uid] = {"node": n, "jenis": jenis, "label": str(d.get("label", "")), "pos": p, "kecil": 1.0}


## Garis lurus setinggi lutut dan dada dari a ke b tidak terhalang.
func _tersambung(a: Vector3, b: Vector3) -> bool:
	for y in [0.45, 1.2]:
		if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP * y, b + Vector3.UP * y, 1)).is_empty():
			return false
	return true


func buang_barang(uid: String) -> void:
	if not _barang.has(uid):
		return
	var n: Node3D = _barang[uid].node
	_barang.erase(uid)
	var tw := n.create_tween()      # mengecil sambil naik
	tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(n, "position:y", n.position.y + 0.9, 0.28)
	tw.tween_callback(n.queue_free)


func ada_barang(uid: String) -> bool:
	return _barang.has(uid)


# ---------------------------------------------------------------- tujuan

## p: Vector3, id tempat/tokoh (String), atau null
func atur_tujuan(p) -> void:
	if p is String:
		p = _tokoh[p].node.global_position if _tokoh.has(p) else (_tempat[p].pos if _tempat.has(p) else null)
	if p is Array and p.size() == 3:
		p = Vector3(p[0], p[1], p[2])
	_tujuan = p if p is Vector3 else Vector3.INF
	penanda.atur_tujuan(_tujuan)
	_t_rute = 9.0
	if _tujuan == Vector3.INF:
		_garis = PackedVector3Array()
		peta_mini.garis = PackedVector2Array()
		peta_mini.tujuan = Vector2.INF
	else:
		peta_mini.tujuan = Vector2(_tujuan.x, _tujuan.z)


## Sisa jarak berjalan ke tujuan (m), -1 bila tidak ada tujuan.
func jarak_tujuan() -> float:
	return -1.0 if _tujuan == Vector3.INF else (Rute.panjang(_garis) if _garis.size() > 1 else posisi_pemain().distance_to(_tujuan))


func _perbarui_rute() -> void:
	_garis = rute.cari(posisi_pemain(), _tujuan)
	var o := PackedVector2Array()
	for q in _garis:
		o.append(Vector2(q.x, q.z))
	peta_mini.garis = o
	penanda.perbarui(posisi_pemain(), _garis)


# ---------------------------------------------------------------- tindakan pemain

func aksi() -> void:
	if not _siap or _jeda or _bicara != "" or _fokus[0] == "":
		return
	var j: String = _fokus[0]
	var k: String = _fokus[1]
	if j == "npc" and _tokoh.has(k):
		if _tokoh[k].keluar:
			interaksi.emit("keluar", k)
			return
		naik_sepeda(false)
	interaksi.emit(j, k)


func _tombol_kamera() -> void:
	if not _siap or _jeda or _bicara != "":
		return
	var dekat := ""
	var bd := 7.0
	for uid: String in _barang:
		if _barang[uid].jenis == "foto":
			var d := posisi_pemain().distance_to(_barang[uid].pos)
			if d < bd:
				bd = d
				dekat = uid
	interaksi.emit("foto", dekat)


func _lompat() -> void:
	if _siap and not _jeda:
		pemain.minta_lompat = true


func _usap(d: Vector2) -> void:
	if _siap:
		kamera.usap(d)


func _tombol_sepeda() -> void:
	if _siap and not _jeda and _bicara == "":
		naik_sepeda(not pemain.bersepeda)


func naik_sepeda(v: bool) -> void:
	if pemain == null or v == pemain.bersepeda or (v and not punya_sepeda):
		return
	pemain.atur_sepeda(v)
	kendali.bersepeda = v
	if v:
		if _sepeda_parkir != null:
			_sepeda_parkir.queue_free()
			_sepeda_parkir = null
	else:       # sepeda ditinggal di samping pemain (hiasan; bisa dipanggil lagi dari mana saja)
		var s := Pemain.Sepeda.new()
		add_child(s)
		s.bangun(_cat_sepeda)
		var bs := Basis(Vector3.UP, pemain.hadap())
		s.global_position = _tanah(posisi_pemain() + bs * Vector3(0.75, 0, 0.1), posisi_pemain().y)
		s.rotation = Vector3(0, pemain.hadap(), -0.12)
		_sepeda_parkir = s


func punya_sepeda_baru(v: bool) -> void:
	punya_sepeda = v
	kendali.boleh_sepeda = v
	if not v:
		naik_sepeda(false)


## Kamera & gerak bicara. Pemain diam selama percakapan.
func bicara(k: String, v: bool) -> void:
	if v:
		if not _tokoh.has(k):
			return
		if _bicara != "" and _bicara != k:
			bicara(_bicara, false)
		naik_sepeda(false)
		_bicara = k
		var w: Node3D = _tokoh[k].node
		w.bicara = 9999.0
		w.dari_dekat(true)
		pemain.diam = true
		pemain.velocity = Vector3(0, pemain.velocity.y, 0)
		var d := w.global_position - posisi_pemain()
		pemain._hadap = atan2(-d.x, -d.z)
		kamera.lawan = w
		kendali.lepas()
	elif _bicara != "":
		if _tokoh.has(_bicara):
			var w: Node3D = _tokoh[_bicara].node
			w.bicara = 0.0
			w.dari_dekat(false)
		_bicara = ""
		pemain.diam = false
		kamera.lawan = null
	for e: Dictionary in _tokoh.values():
		e.nama3d.visible = false      # dihidupkan lagi oleh _tampil_tokoh
	_teks = "?"


## Gerak kecil tokoh: "lambai", "tunjuk", atau "bicara" selama beberapa detik.
func gerak_tokoh(k: String, macam: String, detik := 2.0) -> void:
	if _tokoh.has(k) and macam in ["lambai", "tunjuk", "bicara"]:
		_tokoh[k].node.set(macam, detik)


func jeda(v: bool) -> void:
	_jeda = v
	process_mode = Node.PROCESS_MODE_DISABLED if v else Node.PROCESS_MODE_INHERIT
	if v:
		kendali.lepas()
		pemain.arahan = Vector2.ZERO


func atur_jam(j: float) -> void:
	suasana.jam = fposmod(j, 24.0)
	suasana.terapkan()


func atur_hujan(v: float, langsung := false) -> void:
	suasana.atur_hujan(v, langsung)


## Warna baju atasan & rangka sepeda: {baju: hex | "" (seragam asli), sepeda: hex}. Bagian yang tidak disebut tidak berubah.
func atur_gaya(g: Dictionary) -> void:
	if g.has("baju"):
		pemain.orang.warna_baju(str(g.baju))
	if g.has("sepeda"):
		_cat_sepeda = Color(str(g.sepeda)) if Color.html_is_valid(str(g.sepeda)) else CAT_SEPEDA
		pemain.sepeda.bangun(_cat_sepeda)
		if _sepeda_parkir != null:
			_sepeda_parkir.bangun(_cat_sepeda)


func atur_suara(v: float) -> void:
	suara.vol = clampf(v, 0.0, 1.0)


# ---------------------------------------------------------------- tiap bingkai

func _physics_process(dt: float) -> void:
	if not _siap:
		return
	if _uji != null:
		_uji.langkah(dt)
	else:
		pemain.arahan = kendali.arahan if kendali.aktif else Vector2.ZERO
		pemain.lari = kendali.lari


func _process(dt: float) -> void:
	if not _siap:
		return
	_t += dt
	_t2 += dt
	_t_rute += dt
	for n in ["daun_dekat", "daun_rendah"]:
		if _bahan.has(n):
			_bahan[n].set_shader_parameter("pemain", posisi_pemain() + Vector3.UP * 1.3)
	for e: Dictionary in _tokoh.values():
		if e.tanda != null:
			e.tanda.position.y = e.node.tinggi + 0.72 + sin(_t * 2.6) * 0.06
	for e: Dictionary in _barang.values():
		var b: Node3D = e.node.get_child(0)
		b.rotation.y = _t * 0.9
	if _tujuan != Vector3.INF and _t_rute > 0.22:
		_t_rute = 0.0
		_perbarui_rute()
	if _t2 > 0.12:
		_t2 = 0.0
		_cari_fokus()
		_cari_tempat()
		_tampil_tokoh()
		suara.perbarui(pemain.laju() if pemain.bersepeda else 0.0)
		if id == "pantai":
			suara.kuat_latar = 0.34 * clampf(1.2 - posisi_pemain().y / 16.0, 0.1, 1.0)
		elif id == "kota":
			suara.kuat_latar = 0.14
		lalu.malam = suasana.gelap()
		_lampu_dekat()
		var l := []
		for e: Dictionary in _tokoh.values():
			if e.teks_tanda != "":
				l.append([Vector2(e.node.global_position.x, e.node.global_position.z), Penanda.KUNING if e.teks_tanda == "!" else Penanda.BIRU])
		peta_mini.titik_lain = l
	peta_mini.perbarui(posisi_pemain(), pemain.hadap(), kamera.yaw)


func _tampil_tokoh() -> void:
	var o := kamera.global_position
	var jauh := 48.0 if mutu == 0 else 75.0
	for e: Dictionary in _tokoh.values():
		var w: Node3D = e.node
		var v := w.global_position.distance_to(o) < (90.0 if e.tanda != null else jauh)
		if w.visible != v:
			w.visible = v
			w.set_process(v)
		if v:
			var n: Label3D = e.nama3d
			n.visible = _bicara == "" and w.global_position.distance_to(posisi_pemain()) < 7.5 and not _di_balik_hud(n.global_position)


## Nama tidak digambar bila jatuh di minimap atau tombol.
func _di_balik_hud(p: Vector3) -> bool:
	if kamera.is_position_behind(p):
		return true
	var q := kamera.unproject_position(p)
	if peta_mini.is_visible_in_tree() and Rect2(peta_mini.global_position, peta_mini.size).grow_individual(90, 16, 90, 22).has_point(q):
		return true
	if kendali.is_visible_in_tree():
		var t: Dictionary = kendali.tombol()
		for n: String in t:
			if q.distance_to(t[n][0]) < float(t[n][1]) + 60.0:
				return true
	return false


func _cari_fokus() -> void:
	var p := posisi_pemain()
	var depan := Vector3(-sin(pemain.hadap()), 0, -cos(pemain.hadap()))
	var best := 0.0
	var f := ["", ""]
	var teks := ""
	if _bicara == "":
		for k: String in _tokoh:
			var e: Dictionary = _tokoh[k]
			var n := _nilai(p, depan, e.node.global_position, 3.6)
			if n > 0.0:
				n += 1.0 + (0.4 if e.teks_tanda != "" else 0.0)
				if n > best:
					best = n
					f = ["npc", k]
					teks = ("Naik " if e.keluar else "Bicara dengan ") + e.nama
		for uid: String in _barang:
			var e: Dictionary = _barang[uid]
			var n := _nilai(p, depan, e.pos, 5.0 if e.jenis == "foto" else 2.5)
			if n > 0.0 and n + 1.05 > best:
				best = n + 1.05
				f = [e.jenis if e.jenis in ["foto", "rahasia"] else "barang", uid]
				teks = {"foto": "Foto ", "rahasia": "Buka "}.get(e.jenis, "Ambil ") + e.label
		if f[0] == "" and _di_tempat != "":
			var t: Dictionary = _tempat[_di_tempat]
			if p.distance_to(t.pos) < 5.0:
				f = ["tempat", t.id]
				teks = "Lihat " + t.nama
	_fokus = f
	kendali.teks_aksi = teks
	kendali.jenis_aksi = f[0] if not (f[0] == "npc" and _tokoh[f[1]].keluar) else "keluar"
	if teks != _teks:
		_teks = teks
		fokus.emit(teks)


func _nilai(p: Vector3, depan: Vector3, o: Vector3, jauh: float) -> float:
	var d := o - p
	if absf(d.y) > 2.2:
		return 0.0
	d.y = 0.0
	var l := d.length()
	if l > jauh:
		return 0.0
	return 1.0 - l / jauh * 0.7 + (0.25 * depan.dot(d / l) if l > 0.05 else 0.25)


func _cari_tempat() -> void:
	var p := posisi_pemain()
	var best := JARAK_MASUK
	var k := ""
	for t: Dictionary in _tempat.values():
		var d: float = p.distance_to(t.pos)
		if d < best:
			best = d
			k = t.id
	if _di_tempat != "" and k != _di_tempat and p.distance_to(_tempat[_di_tempat].pos) < JARAK_MASUK + 3.0 and (k == "" or best > 7.0):
		return
	if k != _di_tempat:
		_di_tempat = k
		if k != "":
			tempat_masuk.emit(k)


# ---------------------------------------------------------------- cahaya malam & mutu

func _malam(m: bool) -> void:
	if _bahan.has("gabung"):
		_bahan.gabung.set_shader_parameter("malam", 1.0 if m else 0.0)
	if m and _bola.is_empty() and not lampu_jalan.is_empty():
		for i in 4:
			var o := OmniLight3D.new()
			o.light_color = Color("ffd29a")
			o.light_energy = 6.5
			o.omni_range = 16.0
			o.omni_attenuation = 0.8
			o.shadow_enabled = false
			add_child(o)
			_bola.append(o)
	if m and _pendar == null and not lampu_jalan.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var q := QuadMesh.new()
		q.size = Vector2(1.7, 1.7)
		mm.mesh = q
		mm.instance_count = lampu_jalan.size()
		for i in lampu_jalan.size():
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, lampu_jalan[i] + Vector3.UP * 0.3))
		_pendar = MultiMeshInstance3D.new()
		_pendar.multimesh = mm
		var pm := ShaderMaterial.new()
		pm.shader = load(D + "shader/pendar.gdshader")
		_pendar.material_override = pm
		_pendar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pendar)
	if _pendar != null:
		_pendar.visible = m
	for i in _bola.size():
		_bola[i].visible = m and (i < 2 or mutu > 0)


## Lampu jalan nyata hanya yang terdekat (hemat untuk HP).
func _lampu_dekat() -> void:
	if _bola.is_empty() or not _bola[0].visible:
		return
	var p := kamera.global_position - kamera.global_transform.basis.z * 9.0
	var urut := lampu_jalan.duplicate()
	urut.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(p) < b.distance_squared_to(p))
	for i in mini(_bola.size(), urut.size()):
		_bola[i].global_position = urut[i]


func atur_mutu(m: int) -> void:
	mutu = clampi(m, 0, 2)
	if suasana == null:
		return
	var pohon: float = POHON[mutu]
	var rumah: float = RUMAH[mutu]
	var s: DirectionalLight3D = suasana.matahari
	s.shadow_enabled = mutu > 0
	suasana.kali_matahari = 1.0 if mutu == 0 else 0.42
	s.directional_shadow_max_distance = 32.0 if mutu == 1 else 70.0
	suasana.jarak_kabut = [1.5, 1.15, 1.0][mutu]
	for n: String in ["medan", "jalan_aspal", "jalan_tanah", "jalan_cabang"]:
		if _bahan.has(n):
			var f: String = "jalan" if n == "jalan_aspal" else ("jalan_tanah" if n.begins_with("jalan") else n)
			_bahan[n].shader = load(D + "shader/%s%s.gdshader" % [f, "_ringan" if mutu == 0 else ""])
	for n in ["daun_dekat", "daun_rendah"]:
		if _bahan.has(n):
			_bahan[n].shader = load("res://games/education_smp/scripts/dunia/shader/" + ("daun_halus" if mutu == 2 else "daun") + ".gdshader")
	for n in ["daun_dekat", "pohon_jauh"]:
		if _bahan.has(n):
			_bahan[n].set_shader_parameter("batas", pohon)
	for mi: GeometryInstance3D in peta.find_children("*", "GeometryInstance3D", true, false):
		var k: String = mi.get_meta("kel", "")
		if JAUH.has(k):
			mi.visibility_range_end = JAUH[k][mutu]
		elif k == "rumah":
			mi.visibility_range_end = rumah
		elif k == "rumahj":
			mi.visibility_range_begin = rumah
			mi.visibility_range_end = JAUH.besar[mutu] + (30.0 if mutu == 0 else 0.0)
		elif k == "dekat":
			mi.visibility_range_end = pohon + {"pantai": 33.0, "kota": 44.0}.get(id, 54.0)
		elif k == "medan_dekat":
			mi.visibility_range_end = MEDAN[mutu]
		elif k == "medan_jauh":
			mi.visibility_range_begin = MEDAN[mutu]
	for mi in peta.get_node("Jalan").get_children():      # ruas jalan yang jauh tertutup kabut
		if mi is MeshInstance3D:
			mi.visibility_range_end = [190.0, 380.0, 0.0][mutu]
	for e: Dictionary in _tokoh.values():
		e.node.rinci = [0.30, 0.8, 1.0][mutu]
		e.node.badan.lod_bias = e.node.rinci
	suasana.terapkan()


# ---------------------------------------------------------------- uji

## Berjalan sungguhan (fisika penuh) ke pos: menyusuri jalan lalu mencari celah di petak kecil. Selesai: true bila sampai.
func uji_jalan_ke(pos, batas_detik := 300.0) -> bool:
	if pos is String:
		pos = pos_tempat(pos)
	_uji = Uji.new()
	_uji.siapkan(self, pos, batas_detik)
	while _uji != null and not _uji.selesai:
		await get_tree().physics_frame
	var ok: bool = _uji != null and _uji.sampai
	uji_alasan = _uji.alasan if _uji != null else "dibuang"
	_uji = null
	if pemain != null:
		pemain.arahan = Vector2.ZERO
		pemain.lari = false
	return ok
