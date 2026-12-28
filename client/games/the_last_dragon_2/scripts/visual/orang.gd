extends RefCounted
## Perakit manusia The Last Dragon 3.0 (pahlawan, sekutu, warga, tokoh). Potongan (kepala, tangan, rambut, baju, zirah, senjata)
## berasal dari assets/orang/data_{m,f,a,b}.res; semuanya memakai satu rangka bersama dan digabung saat dirakit menjadi:
##   "Wajah" (kulit + alis/bulu mata; bentuk-campur kedip & bicara), "Busana" (mata, rambut, busana+senjata), dan "Jauh" (LOD).
## Bahan busana, rambut, mata dipakai bersama semua orang; warna disimpan di titik. Jadi seorang manusia = 5 panggilan gambar dekat, 3 jauh.
##
## Resep: {"jk": m|f|a|b, "kulit": Color, "umur": ""|"paruh"|"tua", "mata": Color, "alis": nama, "alis_warna": Color, "rambut": nama|"",
##   "rambut_warna": Color, "jenggot": [nama...], "cukur": 0..1, "morf": {nama: nilai}, "tutup": bool (kepala tertutup),
##   "busana": [[potongan, lapisan ("" = bawaan), Color, pendar 0..1], ...], "lengan": bool, "lipstik": 0..1}

const D := "res://games/the_last_dragon_2/assets/orang/"
const GERAK := "res://games/the_last_dragon_2/assets/gerak/gerak.glb"
## Jarak ganti ke LOD (meter dunia permainan; 1 petak = 1 satuan).
const JAUH := 11.0
## Menurut mutu (Hemat, Seimbang, Tinggi): jarak ganti ke "Jauh", dan jarak tokoh tidak digambar lagi.
const GANTI := [5.0, 7.0, 13.0]
const HILANG := [24.0, 32.0, 48.0]
const BAYANG_AKHIR := 11.0      # bayangan matahari hanya untuk tokoh sedekat ini dari kamera

## Lapisan tekstur bawaan tiap potongan.
const LAPIS := {
	"kemeja": "k_linen", "celana": "c_kain", "celana_bawah": "c_kain", "celana_luar": "c_kulit", "tunik": "t_kain", "rok_panjang": "rp_kain", "jubah_badan": "j_kain", "sepatu_rendah": "sr_kulit", "sepatu_tinggi": "st_kulit", "sabaton": "sr_besi",
	"sarung": "sg_kulit", "zirah_ksatria": "z_ksatria", "zirah_besi": "z_besi", "zirah_berat": "z_berat", "zirah_legenda": "z_legenda", "zirah_kulit": "z_kulit", "lamela": "z_lamela",
	"rompi": "r_kulit", "rok_rompi": "rr_kulit", "mantel_bahu": "mt_kain", "mantel_panjang": "mp_kain", "dublet": "d_beludru", "tabir": "tb_kain", "selempang": "sl_kain", "bulu_bahu": "bb_bulu", "kilt": "kl_kulit",
	"jubah": "jb_polos", "tudung": "td_kain", "tudung_turun": "tt_kain", "tabung_panah": "tp",
	"belati": "senjata_a", "pedang_pendek": "senjata_a", "pedang_panjang": "senjata_a", "pedang_dua_tangan": "senjata_a", "pedang_legenda": "senjata_a", "pedang_naga_purba": "senjata_a",
	"kapak_tangan": "senjata_b", "kapak_besar": "senjata_b", "palu_perang": "senjata_b", "tombak_besi": "senjata_b", "tombak_naga": "senjata_b", "palu_tempa": "senjata_b", "cangkul": "senjata_b",
	"tongkat_kayu": "senjata_c", "tongkat_kristal": "senjata_c", "tongkat_tetua": "senjata_c", "tongkat_malzareth": "senjata_c", "busur_pendek": "senjata_c", "busur_panjang": "senjata_c",
	"perisai_kayu": "perisai", "perisai_besi": "perisai", "perisai_legenda": "perisai", "perisai_punggung": "perisai",
	"helm_kulit": "helm", "helm_besi": "helm", "helm_baja": "helm", "helm_ksatria": "helm", "helm_legenda": "helm",
	"topi_petualang": "topi", "mahkota": "topi", "tiara": "topi", "topi_jerami": "topi", "kopiah": "topi", "topi_koki": "topi", "kerudung": "topi", "ikat_kepala": "topi",
	"kalung": "aksesori", "cincin": "aksesori", "ornamen_bahu": "aksesori", "kacamata": "aksesori", "sayap_malaikat": "sayap", "sayap_naga": "sayap",
	"sabuk": "kecil_a", "kantong": "kecil_a", "tali_silang": "kecil_a", "kerah": "kecil_a", "lipatan_sepatu": "kecil_b", "gelang_kulit": "kecil_b", "manset_besi": "kecil_b", "bulu_betis": "kecil_b",
	"busana_ksatria": "bs_ksatria", "busana_penyihir": "bs_penyihir", "busana_pemanah": "bs_pemanah", "busana_tombak": "bs_tombak", "busana_kapak": "bs_kapak", "busana_warga": "bs_warga", "busana_wargi": "bs_wargi", "busana_bangsawan": "bs_bangsawan",
	"celemek": "kecil_c", "kerah_tinggi": "kecil_c",
}
## Penguat terang kain konsep saat diwarnai (hasil/gain.json dari proyeksi.py).
const GAIN := {"busana_penyihir": 6.88, "busana_ksatria": 4.17, "busana_pemanah": 2.53, "busana_tombak": 6.99}
const TEK_JENGGOT := {"kumis": "kumis", "jenggot_tebal": "jenggot", "jenggot_kambing": "jenggot", "jenggot_penyihir": "jenggot"}

static var _data: Dictionary = {}
static var _bahan: Dictionary = {}
static var _gerak: AnimationLibrary = null
static var _pinggul_m := 1.0


static func ada() -> bool:
	return ResourceLoader.exists(D + "data_m.res")


static func data(jk: String) -> Dictionary:
	if not _data.has(jk):
		_data[jk] = (load(D + "data_%s.res" % jk) as Resource).get_meta("d")
	return _data[jk]


static func gerak() -> AnimationLibrary:
	if _gerak == null:
		var s := (load(GERAK) as PackedScene).instantiate()
		for n in s.find_children("*", "AnimationPlayer", true, false):
			_gerak = (n as AnimationPlayer).get_animation_library("")
		for k in _gerak.get_animation_list():
			var a := _gerak.get_animation(k)
			for i in a.get_track_count():      # jalur trek: selalu "Skeleton3D:tulang"
				a.track_set_path(i, NodePath("Skeleton3D:" + a.track_get_path(i).get_concatenated_subnames()))
			a.loop_mode = Animation.LOOP_LINEAR if _berulang(k) else Animation.LOOP_NONE
		s.free()
	return _gerak


static func _berulang(k: String) -> bool:
	return k in ["idle", "jalan", "jalan_tenang", "lari", "sprint", "bawa", "duduk", "duduk_bicara", "siaga", "siaga_perisai", "siaga_dua", "tidur", "lipat_tangan", "obor", "menari", "palu", "tebang", "rapal_tahan", "bicara", "mengangguk", "siram", "panen", "kerja_lutut", "tangkis_perisai"]


# --- rangka ---
static func rangka(jk: String) -> Skeleton3D:
	return _rangka_dari(data(jk).rangka, jk != "m")


static func _rangka_dari(r: Dictionary, samakan: bool) -> Skeleton3D:
	var sk := Skeleton3D.new()
	sk.name = "Skeleton3D"
	var g: Array[Transform3D] = []
	for i in (r.tulang as Array).size():
		sk.add_bone(str(r.tulang[i]))
		var m: Array = r.basis[i]
		var p: Array = r.letak[i]
		g.append(Transform3D(Vector3(m[0][0], m[1][0], m[2][0]), Vector3(m[0][1], m[1][1], m[2][1]), Vector3(m[0][2], m[1][2], m[2][2]), Vector3(p[0], p[1], p[2])))
	for i in g.size():
		var ind := int(r.induk[i])
		if ind >= 0:
			sk.set_bone_parent(i, ind)
		sk.set_bone_rest(i, g[i] if ind < 0 else g[ind].affine_inverse() * g[i])
	sk.reset_bone_poses()
	if samakan:
		sk.motion_scale = g[1].origin.y / _pinggul_pria()
	return sk


static func _pinggul_pria() -> float:
	return float(data("m").rangka.letak[1][1])


# --- bahan ---
static func _tek(n: String) -> Texture:
	return load(D + "tek/" + n) as Texture


static func _mat(kunci: String, shader: String, isi: Dictionary) -> ShaderMaterial:
	if not _bahan.has(kunci):
		var m := ShaderMaterial.new()
		m.shader = load(D + "bahan/" + shader + ".gdshader")
		for k: String in isi:
			m.set_shader_parameter(k, isi[k])
		_bahan[kunci] = m
	return _bahan[kunci]


static func bahan_busana(pendar := Color(1.0, 0.75, 0.3)) -> ShaderMaterial:
	return _mat("busana", "busana", {"tex_a": _tek("busana_a.webp"), "tex_t": _tek("busana_t.png"), "tex_n": _tek("busana_n.webp"), "tex_o": _tek("busana_o.webp")})


static func bahan_rambut() -> ShaderMaterial:
	return _mat("rambut", "rambut", {"tex": _tek("rambut.webp")})


static func _bahan_kulit(r: Dictionary) -> ShaderMaterial:
	var jk := str(r.get("jk", "m"))
	var pria := jk in ["m", "a"]
	var um := str(r.get("umur", ""))
	var t := "kulit_" + ("pria" if pria else "wanita") + ("_" + um if um != "" else "")
	var rw: Color = r.get("rambut_warna", Color("2a1c12"))
	var lebar := (r.get("busana", []) as Array).any(func(x: Array) -> bool: return x[0] in ["topi_jerami", "topi_petualang"])
	var isi := {"tex": _tek(t + ".png"), "tex_n": _tek(t + "_n.png"), "kulit": r.get("kulit", Color("e0ac86")), "terang": (1.16 if bool(r.get("tutup", false)) else 1.0) * (1.0 if pria else 0.93), "bayang": 0.75 if lebar else (0.4 if bool(r.get("tutup", false)) else 0.25), "bibir_kuat": float(r.get("lipstik", 0.0)), "jenggot": rw if pria else (r.get("kulit", Color("e0ac86")) as Color) * Color(1.02, 0.66, 0.62), "jenggot_kuat": float(r.get("cukur", 0.0)) if pria else 0.55,
		"rambut": rw, "kulit_kepala": 0.0 if str(r.get("rambut", "")) == "" else 0.9}
	return _mat("kulit" + var_to_str(isi.values().slice(2)) + t, "kulit", isi)


# --- merakit ---
class Tumpukan:
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var T := PackedFloat32Array()
	var U := PackedVector2Array()
	var U2 := PackedVector2Array()
	var C := PackedColorArray()
	var B := PackedInt32Array()
	var W := PackedFloat32Array()
	var I := PackedInt32Array()

	func tambah(q: Dictionary, warna: Color, lapis: int, posisi: PackedVector3Array, pakai_warna_titik := false, mode := 0.0) -> void:
		var n0 := P.size()
		var n: int = posisi.size()
		P.append_array(posisi)
		N.append_array(q.N)
		T.append_array(q.T)
		U.append_array(q.U)
		B.append_array(q.B)
		W.append_array(q.W)
		var u2 := PackedVector2Array()
		u2.resize(n)
		u2.fill(Vector2(lapis, mode))
		U2.append_array(u2)
		if pakai_warna_titik and q.has("C"):
			C.append_array(q.C)
		else:
			var c := PackedColorArray()
			c.resize(n)
			c.fill(warna)
			C.append_array(c)
		var ii: PackedInt32Array = (q.I as PackedInt32Array).duplicate()
		if n0 > 0:
			for k in ii.size():
				ii[k] += n0
		I.append_array(ii)

	func larik() -> Array:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = P
		a[Mesh.ARRAY_NORMAL] = N
		a[Mesh.ARRAY_TANGENT] = T
		a[Mesh.ARRAY_TEX_UV] = U
		a[Mesh.ARRAY_TEX_UV2] = U2
		a[Mesh.ARRAY_COLOR] = C
		a[Mesh.ARRAY_BONES] = B
		a[Mesh.ARRAY_WEIGHTS] = W
		a[Mesh.ARRAY_INDEX] = I
		return a


static func _bentuk(q: Dictionary, morf: Dictionary) -> PackedVector3Array:
	var P: PackedVector3Array = q.P
	var M: Dictionary = q.M
	var disalin := false
	for m: String in morf:
		var w := float(morf[m])
		if absf(w) < 0.01 or not M.has(m):
			continue
		if not disalin:
			P = P.duplicate()
			disalin = true
		var d: PackedVector3Array = M[m]
		for i in P.size():
			P[i] += d[i] * w
	return P


## Rambut di bawah helm/topi: bagian di atas telinga dirapatkan ke tengkorak supaya tidak menembus.
static func _rapatkan(P: PackedVector3Array, kepala: Vector3, tinggi: float) -> PackedVector3Array:
	var o := P.duplicate()
	var s := tinggi / 1.8
	var c := kepala + Vector3(0, 0.09, 0.015) * s
	for i in o.size():
		var d := o[i] - c
		var k := smoothstep(-0.075 * s, -0.015 * s, d.y)
		o[i] = c + d * lerpf(1.0, 0.80, k)
	return o


static func _tambah_kulit(t: Tumpukan, d: Dictionary, r: Dictionary, lod: int) -> void:
	var pot: Dictionary = d.pot
	var morf: Dictionary = r.get("morf", {})
	var nm: Array = ["kepala"]
	if bool(r.get("tangan", true)):
		nm.append("tangan")
	if bool(r.get("lengan", false)):
		nm.append("lengan")
	for n: String in nm:
		var q: Dictionary = pot[n][lod]
		t.tambah(q, Color(0, 1, 0, 0), 0, _bentuk(q if lod == 0 else pot[n][1], morf), true)


static func _tambah_rambut(t: Tumpukan, d: Dictionary, r: Dictionary, lod: int) -> void:
	var pot: Dictionary = d.pot
	var morf: Dictionary = r.get("morf", {})
	var c: Color = r.get("rambut_warna", Color("2a1c12"))
	c.a = 1.0
	var h := str(r.get("rambut", ""))
	if h != "" and pot.has("r_" + h):
		var q: Dictionary = pot["r_" + h][lod]
		var P := _bentuk(q, morf)
		if bool(r.get("tutup", false)):
			var l: Array = d.rangka.letak[6]
			P = _rapatkan(P, Vector3(l[0], l[1], l[2]), float(d.rangka.tinggi))
		t.tambah(q, c, int(d.rambut["r_" + h]), P)
	for j: String in r.get("jenggot", []):
		if pot.has(j):
			var q2: Dictionary = pot[j][lod]
			t.tambah(q2, c, int(d.rambut[TEK_JENGGOT[j]]), _bentuk(q2, morf))


static func _tambah_busana(t: Tumpukan, d: Dictionary, r: Dictionary, lod: int) -> void:
	var pot: Dictionary = d.pot
	var morf: Dictionary = r.get("morf", {})
	var berok := false
	for b: Array in r.get("busana", []):
		berok = berok or b[0] in ["tunik", "kilt", "lamela", "rok_panjang", "jubah_badan"]
	for b: Array in r.get("busana", []):
		var n := str(b[0])
		if n == "celana" and berok:
			n = "celana_bawah"
		if not pot.has(n):
			continue
		var q: Variant = pot[n][lod]
		if q == null:
			q = pot[n][0]
		var c: Color = b[2] if b.size() > 2 else Color(0.5, 0.5, 0.5)
		c.a = maxf(0.0, float(b[3])) if b.size() > 3 else 0.0
		var mode := 0.0
		if n.begins_with("busana_"):      # pendar -1 = warna asli konsep
			mode = 1.0 if b.size() > 3 and float(b[3]) < 0.0 else 2.0 + float(GAIN.get(n, 1.6))
		var lp := str(b[1]) if str(b[1]) != "" else str(LAPIS.get(n, "k_linen"))
		t.tambah(q, c, int(d.lapis.get(lp, d.lapis.z_besi)), _bentuk(q, morf), false, mode)


static func _permukaan(m: ArrayMesh, t: Tumpukan, mat: Material, bs := []) -> void:
	if t.I.is_empty():
		return
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.larik(), bs)
	m.surface_set_material(m.get_surface_count() - 1, mat)


## Mesh untuk sebuah resep: {"wajah": ArrayMesh, "busana": ArrayMesh, "jauh": ArrayMesh}
static func jala(r: Dictionary) -> Dictionary:
	var jk := str(r.get("jk", "m"))
	var d := data(jk)
	var pot: Dictionary = d.pot
	var morf: Dictionary = r.get("morf", {})
	var kulit := _bahan_kulit(r)
	# wajah: kulit + alis, dengan kedip & bicara
	var wj := ArrayMesh.new()
	wj.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
	wj.add_blend_shape("kedip")
	wj.add_blend_shape("bicara")
	var tk := Tumpukan.new()
	_tambah_kulit(tk, d, r, 0)
	_permukaan(wj, tk, kulit, _selisih(tk.P.size(), [[pot.kepala[0], 0]]))
	var ta := Tumpukan.new()
	var al := "alis_" + str(r.get("alis", "tegas"))
	if not pot.has(al):
		al = "alis_tegas"
	var aw: Color = r.get("alis_warna", (r.get("rambut_warna", Color("2a1c12")) as Color).darkened(0.25))
	ta.tambah(pot[al][0], aw, 0, _bentuk(pot[al][0], morf))
	var n1 := ta.P.size()
	ta.tambah(pot.bulu_mata[0], Color(0.09, 0.06, 0.05), 0, _bentuk(pot.bulu_mata[0], morf))
	var s := "m" if jk in ["m", "a"] else "f"
	_permukaan(wj, ta, _mat("alis" + s, "alis", {"tex": _tek("alis_%s.png" % s)}), _selisih(ta.P.size(), [[pot[al][0], 0], [pot.bulu_mata[0], n1]]))
	# busana: mata, rambut, pakaian
	var bs := ArrayMesh.new()
	var tm := Tumpukan.new()
	var mc: Color = r.get("mata", Color("5a3a22"))
	mc.a = 0.95
	tm.tambah(pot.mata[0], mc, 0, _bentuk(pot.mata[0], morf))
	_permukaan(bs, tm, _mat("mata" + ("1" if float(r.get("mata_pendar", 0.0)) > 0.0 else ""), "mata", {"tex": _tek("mata.png"), "pendar": float(r.get("mata_pendar", 0.0))}))
	var tr := Tumpukan.new()
	_tambah_rambut(tr, d, r, 0)
	_permukaan(bs, tr, bahan_rambut())
	var tb := Tumpukan.new()
	_tambah_busana(tb, d, r, 0)
	_permukaan(bs, tb, bahan_busana())
	var dh := "d_" + str(r.get("rambut", ""))      # helai tipis beralfa lembut di garis rambut
	if pot.has(dh) and not bool(r.get("tutup", false)):
		var th := Tumpukan.new()
		var ch: Color = r.get("rambut_warna", Color("2a1c12"))
		ch.a = 1.0
		th.tambah(pot[dh][0], ch, int(d.rambut.helai), _bentuk(pot[dh][0], morf))
		_permukaan(bs, th, _mat("helai", "helai", {"tex": _tek("rambut.webp")}))
	# jauh
	var jh := ArrayMesh.new()
	var k1 := Tumpukan.new()
	_tambah_kulit(k1, d, r, 1)
	_permukaan(jh, k1, kulit)
	var r1 := Tumpukan.new()
	_tambah_rambut(r1, d, r, 1)
	_permukaan(jh, r1, bahan_rambut())
	var b1 := Tumpukan.new()
	_tambah_busana(b1, d, r, 1)
	_permukaan(jh, b1, bahan_busana())
	return {"wajah": wj, "busana": bs, "jauh": jh}


static func _selisih(n: int, isi: Array) -> Array:
	var out := []
	for nm: String in ["kedip", "bicara"]:
		var v := PackedVector3Array()
		v.resize(n)
		for p: Array in isi:
			var M: Dictionary = (p[0] as Dictionary).M
			if M.has(nm):
				var d: PackedVector3Array = M[nm]
				var o := int(p[1])
				for i in d.size():
					v[o + i] = d[i]
		var nn := PackedVector3Array()
		nn.resize(n)
		var tt := PackedFloat32Array()
		tt.resize(n * 4)
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = nn
		a[Mesh.ARRAY_TANGENT] = tt
		out.append(a)
	return out


static var _simpanan: Dictionary = {}   # resep -> mesh (warga yang sama tidak dirakit dua kali)
static var _urut: Array = []


static func _jala_simpan(r: Dictionary) -> Dictionary:
	var k := var_to_str(r).hash()
	if not _simpanan.has(k):
		_simpanan[k] = _lengkapi(jala(r))
		_urut.append(k)
		if _urut.size() > 60:
			_simpanan.erase(_urut.pop_front())
	return _simpanan[k]


## Orang baru: Node3D "Orang" berisi Skeleton3D (Wajah, Busana, Jauh) dan AnimationPlayer dengan semua klip.
static func rakit(r: Dictionary) -> Node3D:
	var n := Node3D.new()
	n.name = "Orang"
	var sk := rangka(str(r.get("jk", "m")))
	n.add_child(sk)
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	n.add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", gerak())
	pasang(n, r)
	return n


## Ganti seluruh penampilan (dipakai saat ganti perlengkapan/penampilan). Rangka diganti bila jenis kelamin berubah.
static func pasang(n: Node3D, r: Dictionary) -> void:
	var sk := n.get_node("Skeleton3D") as Skeleton3D
	var jk := str(r.get("jk", "m"))
	if str(n.get_meta("jk", jk)) != jk:
		var d: Dictionary = data(jk).rangka
		var baru := rangka(jk)
		for i in baru.get_bone_count():
			sk.set_bone_rest(i, baru.get_bone_rest(i))
		sk.motion_scale = baru.motion_scale
		sk.reset_bone_poses()
		baru.free()
		n.set_meta("tinggi", float(d.tinggi))
	n.set_meta("jk", jk)
	n.set_meta("resep", r)
	var j := _jala_simpan(r)
	_pasang_jala(sk, j)


## Jala "jauh" diberi LOD otomatis, dan dibuatkan "bayang": satu permukaan ringan khusus untuk bayangan matahari.
static func _lengkapi(j: Dictionary) -> Dictionary:
	var jh: ArrayMesh = j.jauh
	var im := ImporterMesh.new()
	var gab := {"P": PackedVector3Array(), "N": PackedVector3Array(), "B": PackedInt32Array(), "W": PackedFloat32Array(), "I": PackedInt32Array()}
	for i in jh.get_surface_count():
		var a := jh.surface_get_arrays(i)
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, jh.surface_get_material(i), str(i))
		var n: int = gab.P.size()
		for x: int in a[Mesh.ARRAY_INDEX]:
			gab.I.append(x + n)
		gab.P.append_array(a[Mesh.ARRAY_VERTEX])
		gab.N.append_array(a[Mesh.ARRAY_NORMAL])
		gab.B.append_array(a[Mesh.ARRAY_BONES])
		gab.W.append_array(a[Mesh.ARRAY_WEIGHTS])
	im.generate_lods(60.0, 25.0, [])
	j.jauh = im.get_mesh()
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = gab.P
	b[Mesh.ARRAY_NORMAL] = gab.N
	b[Mesh.ARRAY_BONES] = gab.B
	b[Mesh.ARRAY_WEIGHTS] = gab.W
	b[Mesh.ARRAY_INDEX] = gab.I
	if _mat_bayang == null:
		_mat_bayang = StandardMaterial3D.new()
		_mat_bayang.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ib := ImporterMesh.new()
	ib.add_surface(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, _mat_bayang, "bayang")
	ib.generate_lods(60.0, 25.0, [])
	j["bayang"] = ib.get_mesh()
	return j


static var _mat_bayang: StandardMaterial3D


static func _mutu() -> int:
	var t := Engine.get_main_loop() as SceneTree
	var ses: Node = t.root.get_node_or_null("Session") if t != null else null
	return clampi(int(ses.get("quality")), 0, 2) if ses != null else 1


static func _pasang_jala(sk: Skeleton3D, j: Dictionary) -> void:
	var kulit := sk.create_skin_from_rest_transforms()
	var q := _mutu()
	for nm: String in ["Wajah", "Busana", "Jauh", "Bayang"]:
		var mi := sk.get_node_or_null(nm) as MeshInstance3D
		if mi == null:
			mi = MeshInstance3D.new()
			mi.name = nm
			sk.add_child(mi)
			mi.skeleton = NodePath("..")
		mi.mesh = j[nm.to_lower()]
		mi.skin = kulit
		mi.extra_cull_margin = 0.6
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if nm == "Bayang":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			mi.lod_bias = 0.5
			mi.visibility_range_end = BAYANG_AKHIR
		elif nm == "Jauh":
			mi.lod_bias = [0.35, 0.55, 1.0][q]
			mi.visibility_range_begin = GANTI[q]
			mi.visibility_range_begin_margin = 0.6
			mi.visibility_range_end = HILANG[q]
		else:
			mi.visibility_range_end = GANTI[q]
			mi.visibility_range_end_margin = 0.6


# --- tokoh utuh (bukan rakitan): Ametis ---

const TOKOH := ["ametis"]


static func ada_tokoh(id: String) -> bool:
	return id in TOKOH and ResourceLoader.exists(D + "data_%s.res" % id)


static var _jala_tokoh: Dictionary = {}


## Tokoh bermodel sendiri di rangka bersama; susunan node sama dengan rakit() sehingga semua gerak berlaku.
static func rakit_tokoh(id: String) -> Node3D:
	var d := data(id)
	var pot: Dictionary = d.pot
	if not _jala_tokoh.has(id):
		var bk := _mat("tokohk_" + id, "tokoh", {"tex_a": _tek(id + "_ka.webp"), "tex_n": _tek(id + "_kn.webp"), "tex_o": _tek(id + "_ko.webp")})
		var bj := _mat("tokohj_" + id, "tokoh", {"tex_a": _tek(id + "_ja.webp"), "tex_n": _tek(id + "_jn.webp"), "tex_o": _tek(id + "_jo.webp")})
		var bd := _mat("tokoh_" + id, "tokoh", {"tex_a": _tek(id + "_a.webp"), "tex_n": _tek(id + "_n.webp"), "tex_o": _tek(id + "_o.webp")})
		var wj := ArrayMesh.new()
		wj.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
		wj.add_blend_shape("kedip")
		wj.add_blend_shape("bicara")
		for k: Array in [["kepala", bk], ["kelopakR", null], ["kelopakL", null]]:
			var t := Tumpukan.new()
			t.tambah(pot[k[0]][0], Color(1, 1, 1), 0, pot[k[0]][0].P)
			_permukaan(wj, t, k[1] if k[1] != null else _mat(id + k[0], "kelopak", {"tex": _tek("%s_%s.png" % [id, k[0]])}), _selisih(t.P.size(), [[pot[k[0]][0], 0]]))
		var bs := ArrayMesh.new()
		var jh := ArrayMesh.new()
		var ungu := Color(0.72, 0.42, 1.0, 0.8)
		for q: Array in [[bs, "badan", 0], [jh, "jauh", 0]]:
			var t := Tumpukan.new()
			t.tambah(pot[q[1]][0], Color(1, 1, 1), 0, pot[q[1]][0].P)
			_permukaan(q[0], t, bd if q[1] == "badan" else bj)
			var g := Tumpukan.new()
			var tk: Variant = pot.tongkat[0 if q[1] == "badan" else 1]
			g.tambah(tk, ungu, int(data("f").lapis.senjata_c), tk.P)
			_permukaan(q[0], g, bahan_busana())
		_jala_tokoh[id] = _lengkapi({"wajah": wj, "busana": bs, "jauh": jh})
	var n := Node3D.new()
	n.name = "Orang"
	var sk := _rangka_dari(d.rangka, true)
	n.add_child(sk)
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	n.add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", gerak())
	n.set_meta("jk", id)
	n.set_meta("resep", {"jk": id, "rambut": "panjang", "busana": [["jubah", ""], ["tongkat_kristal", ""]]})
	_pasang_jala(sk, _jala_tokoh[id])
	return n
