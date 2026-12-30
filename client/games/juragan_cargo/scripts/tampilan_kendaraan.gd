extends Node3D
## Tampilan kendaraan pemain: badan (sedikit permukaan), roda berputar/membelok, setir, wiper, lampu, jarum panel,
## cat + corak, stiker, bendera, dan lampu atap (aksesori).

const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const Gabung := preload("res://games/juragan_cargo/scripts/gabung.gd")
const Variasi := preload("res://games/juragan_cargo/scripts/variasi.gd")
const Terpal := preload("res://games/juragan_cargo/scripts/terpal.gd")
const M := "res://games/juragan_cargo/assets/model/"

var data: Dictionary
var hemat := false                   # pakai mesh ringkas (grafis Hemat), diatur sebelum siapkan()
var bahan: ShaderMaterial            # permukaan gabungan + lampu
var cat: ShaderMaterial
var roda: Array[Node3D] = []         # sejajar dengan daftar roda fisika
var setir: Node3D
var bodi: MeshInstance3D
var _setir_dasar: Basis
var _wiper: Array = []
var _pintu: Array = []                # daun pintu boks: [node, basis tertutup, tanda ayun]
var buka_pintu := false              # diatur permainan.gd saat memuat dan membongkar
var _t_pintu := 0.0
var _jarum: Array[Node3D] = []
var _panel: StandardMaterial3D
var _aksesori: Node3D
var bahan_variasi: ShaderMaterial    # ban, pelek, bumper, lampu, klakson pilihan pemain
var _mroda: Array[MeshInstance3D] = []
var _roda_asli: ArrayMesh
var _roda_kini := ["", ""]
var _pendar: MeshInstance3D          # cahaya hias di bawah kendaraan
var _gelap := 0.0
var ayun: Node3D                     # semua yang ikut bergoyang di atas roda (bodi, kabin, bak, terpal)
var oleng := 0.0                     # goyang oleng: 0 mati, 0.5 sedang, 1 kuat (hanya truk; tampilan saja, fisika tetap)
var tenang := 1.0                    # < 1 di dekat lalu lintas, sekolah, pasar: ayunan mengecil sendiri
var _miring := 0.0
var _v_miring := 0.0
var _terpal: MeshInstance3D
var sorot: SpotLight3D
var cahaya_kabin: OmniLight3D       # dasbor remang saat malam di kamera kabin
var bayangan: MeshInstance3D
var _t_wiper := 0.0
var _t_sein := 0.0
var _depan := false
var _nyala := PackedFloat32Array([0, 0, 0, 0, 0, 0])
var sein := 0                         # -1 kiri, 1 kanan, 2 bahaya
var sein_menyala := false


func siapkan(d: Dictionary, warna: Color, fisika := true) -> void:
	data = d
	for c in get_children():
		remove_child(c)
		c.queue_free()
	roda.clear()
	_wiper.clear()
	_pintu.clear()
	_jarum.clear()
	var id: String = d.id
	ayun = Node3D.new()
	add_child(ayun)
	_terpal = null
	_pendar = null
	_mroda.clear()
	_roda_kini = ["", ""]
	bahan_variasi = Variasi.bahan()
	bahan = Gabung.baru()
	cat = ShaderMaterial.new()
	cat.shader = load("res://games/juragan_cargo/shader/cat.gdshader")
	cat.set_shader_parameter("pinggang", float(d.pinggang))
	ganti_warna(warna)
	var umum := Bahan.mobil(Color.WHITE, true)
	_panel = umum.panel.duplicate()
	var lain := {"gabung": bahan, "cat": cat, "kaca": umum.kaca, "panel": _panel, "pelat": umum.pelat, "lukis": _lukis()}
	bodi = _mesh(load(M + id + ("_bodi_h.res" if hemat else "_bodi.res")), lain)
	ayun.add_child(bodi)
	var letak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(M + id + "_letak.json"))
	for n in letak:
		var m := _mesh(load(M + "%s_%s.res" % [id, n]), lain)
		var a: Array = letak[n]
		m.transform = Transform3D(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), Vector3(a[9], a[10], a[11]))
		m.visibility_range_end = 30.0 if not n.begins_with("pintu") else 0.0
		ayun.add_child(m)
		if n.begins_with("pintu"):
			_pintu.append([m, m.transform.basis, -1.0 if n == "pintu_kiri" else 1.0])
		elif n == "setir":
			setir = m
			_setir_dasar = m.transform.basis
		else:
			_wiper.append([m, m.transform.basis])
	var mr: ArrayMesh = load(M + id + ("_roda_h.res" if hemat else "_roda.res"))
	_roda_asli = mr
	for g: Dictionary in d.gandar:
		for s in [-1.0, 1.0]:
			var poros := Node3D.new()
			poros.position = Vector3(s * g.x, g.jari, g.z)
			add_child(poros)
			var putar := Node3D.new()
			poros.add_child(putar)
			for dx in ([0.0] if not g.ganda else [0.10, -0.145]):
				var m := _mesh(mr, lain)
				m.position.x = s * dx
				if s < 0:
					m.rotation.y = PI
				putar.add_child(m)
				_mroda.append(m)
			roda.append(poros)
	_buat_jarum()
	bayangan = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(d.ukuran[0] * 1.5, d.ukuran[2] * 1.16)
	bayangan.mesh = q
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://games/juragan_cargo/shader/bayang.gdshader")
	bayangan.material_override = bm
	bayangan.position = Vector3(0, 0.03, d.kotak_pusat[2])
	bayangan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bayangan)
	if fisika:
		sorot = SpotLight3D.new()
		# lebih tinggi dari lampu sebenarnya: dari ketinggian 1 m cahaya menyapu jalan terlalu landai dan nyaris tak terlihat
		sorot.position = Vector3(0, d.lampu_y + 2.0, d.lampu_z - 0.3)
		sorot.rotation_degrees = Vector3(-11, 0, 0)
		sorot.spot_range = 60.0
		sorot.spot_angle = 34.0
		sorot.spot_attenuation = 0.55
		sorot.spot_angle_attenuation = 0.7
		sorot.light_color = Color("ffe9c4")
		sorot.light_energy = 22.0
		sorot.shadow_enabled = false
		sorot.visible = false
		add_child(sorot)
		cahaya_kabin = OmniLight3D.new()
		var m: Array = d.kamera.mata
		cahaya_kabin.position = Vector3(m[0] * 0.4, float(m[1]) + 0.12, float(m[2]) + 0.05)
		cahaya_kabin.omni_range = 1.9
		cahaya_kabin.omni_attenuation = 0.8
		cahaya_kabin.light_energy = 1.7
		cahaya_kabin.light_color = Color("ffd2a0")
		cahaya_kabin.shadow_enabled = false
		cahaya_kabin.visible = false
		ayun.add_child(cahaya_kabin)
	_lampu_kirim()


func _mesh(m: ArrayMesh, lain: Dictionary) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	for i in m.get_surface_count():
		var b: Material = lain.get(m.surface_get_name(i))
		if b != null:
			o.set_surface_override_material(i, b)
	return o


## Lukisan bak truk sayur (assets/tekstur/lukisan_bak.png, dibuat tools/lukisan.py).
static func _lukis() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://games/juragan_cargo/assets/tekstur/lukisan_bak.png")
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.42
	return m


## Pasang terpal menurut pilihan pemain; slot = letak barang di bak supaya terpal tidak menembusnya.
func terpal(g: Dictionary, slot: Array = [], uk := Vector3.ZERO) -> void:
	if _terpal != null:
		_terpal.queue_free()
		_terpal = null
	var jenis: String = g.get("terpal", "")
	if not jenis in Terpal.JENIS or data.bak.get("tertutup", false) or data.kelas != "truk":
		return
	var t := Terpal.new()
	t.siapkan(data.bak, jenis, slot, uk)
	_terpal = MeshInstance3D.new()
	_terpal.mesh = t.bangun()
	_terpal.set_surface_override_material(0, Terpal.bahan(g.get("terpal_warna", "1c5796"), int(g.get("terpal_motif", 0))))
	_terpal.set_surface_override_material(1, Terpal.bahan_tali())
	ayun.add_child(_terpal)


## Terpal hujan: memakai terpal milik pemain (atau terpal sederhana gratis), juga untuk pickup. Dipasang bertahap lewat
## majukan_terpal(kain, tali) 0..1.
func terpal_hujan(g: Dictionary, slot: Array, uk: Vector3) -> void:
	terpal({})
	if data.bak.get("tertutup", false):
		return
	var jenis: String = g.get("terpal", "")
	if not jenis in Terpal.JENIS or data.kelas != "truk":
		jenis = "ikat"
		for q in ["segitiga", "kotak"]:
			if data.kelas == "truk" and "terpal_" + q in g.get("punya", []):
				jenis = q
	var t := Terpal.new()
	t.siapkan(data.bak, jenis, slot, uk)
	if data.kelas != "truk":
		t.tepi += 0.05      # bibir bak pickup membulat
	_terpal = MeshInstance3D.new()
	_terpal.mesh = t.bangun()
	var kain := Terpal.bahan(g.get("terpal_warna", "1c5796"), int(g.get("terpal_motif", 0)))
	var tali := Terpal.bahan_tali_bertahap()
	for b in [kain, tali]:
		b.set_shader_parameter("ujung", Vector2(t.z0, t.z1))
	_terpal.set_surface_override_material(0, kain)
	_terpal.set_surface_override_material(1, tali)
	ayun.add_child(_terpal)
	majukan_terpal(1.0, 1.0)


func majukan_terpal(kain: float, tali: float) -> void:
	if _terpal != null:
		for i in 2:
			var b := _terpal.get_surface_override_material(i) as ShaderMaterial
			if b != null:
				b.set_shader_parameter("buka", ([kain, tali][i] as float) * 1.01 - 0.008 if [kain, tali][i] < 0.999 else 1.0)


func ganti_warna(w: Color) -> void:
	cat.set_shader_parameter("warna", w)


## Pasang corak, stiker, dan aksesori sesuai pilihan pemain ({corak, warna2, stiker, bendera, ban, pelek, bumper, lampu_*, klakson}).
func gaya(g: Dictionary) -> void:
	cat.set_shader_parameter("corak", int(g.get("corak", 0)))
	cat.set_shader_parameter("warna2", Color(g.get("warna2", "e6e6e2")))
	if _aksesori != null:
		_aksesori.queue_free()
	_aksesori = Node3D.new()
	ayun.add_child(_aksesori)
	var u: Dictionary = data.aksesori
	if str(g.get("stiker", "")) != "":
		var l := Label3D.new()
		l.text = g.stiker
		l.font_size = 64
		var lb := ThemeDB.fallback_font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
		l.pixel_size = float(u.stiker[3]) / maxf(lb, 430.0)
		l.outline_size = 10
		l.modulate = Color("fff4d8")
		l.outline_modulate = Color(0.05, 0.05, 0.06)
		l.position = Vector3(u.stiker[0], u.stiker[1], u.stiker[2])
		l.double_sided = false
		l.visibility_range_end = 45.0
		l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_aksesori.add_child(l)
	var vb := Variasi.new().badan(data, g, hemat)
	if vb != null:
		var m := MeshInstance3D.new()
		m.mesh = vb
		m.material_override = bahan_variasi
		m.visibility_range_end = 70.0
		_aksesori.add_child(m)
	_ganti_roda(str(g.get("ban", "")), str(g.get("pelek", "")))
	bahan_variasi.set_shader_parameter("gaya", int(g.get("lampu_gaya", 0)))
	if g.get("lampu_bawah", false):
		if _pendar == null:
			_pendar = MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(float(data.ukuran[0]) * 1.75, float(data.ukuran[2]) * 1.22)
			_pendar.mesh = q
			var b := ShaderMaterial.new()
			b.shader = preload("res://games/juragan_cargo/shader/pendar_bawah.gdshader")
			b.render_priority = 2
			_pendar.material_override = b
			_pendar.position = Vector3(0, 0.06, data.kotak_pusat[2])
			_pendar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(_pendar)
		var w: Color = Variasi.warna_hias(str(g.get("lampu_warna", "kuning")))[0]
		(_pendar.material_override as ShaderMaterial).set_shader_parameter("warna", w)
		(_pendar.material_override as ShaderMaterial).set_shader_parameter("gaya", int(g.get("lampu_gaya", 0)))
	elif _pendar != null:
		_pendar.queue_free()
		_pendar = null
	redup(_gelap)


## Ban dan pelek pilihan: satu mesh untuk semua roda, seukuran roda asli. Kosong keduanya = roda bawaan.
func _ganti_roda(ban: String, pelek: String) -> void:
	if not ban in Variasi.BAN:
		ban = ""
	if not pelek in Variasi.PELEK:
		pelek = ""
	if [ban, pelek] == _roda_kini:
		return
	_roda_kini = [ban, pelek]
	var m: ArrayMesh = _roda_asli
	if ban != "" or pelek != "":
		m = Variasi.new().roda(ban, pelek, data.gandar[0].jari, _roda_asli.get_aabb().size.x, hemat)
	for q in _mroda:
		q.mesh = m
		q.material_override = bahan_variasi if m != _roda_asli else null


## Seberapa gelap sekitar (0 siang, 1 malam): lampu hias lebih terang saat malam.
func redup(v: float) -> void:
	_gelap = v
	bahan_variasi.set_shader_parameter("gelap", v)
	if _pendar != null:
		(_pendar.material_override as ShaderMaterial).set_shader_parameter("gelap", v)


func _buat_jarum() -> void:
	var pc: Array = data.panel.pusat
	var pu: Array = data.panel.ukuran
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color("ff5a1c")
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for c in [[330.0, 0.030], [694.0, 0.030], [96.0, 0.016]]:
		var poros := Node3D.new()
		poros.position = Vector3(pc[0] + (c[0] / 1024.0 - 0.5) * pu[0], pc[1] + (0.0 if c[1] > 0.02 else -0.006), pc[2] + 0.006)
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.0022, c[1], 0.001)
		m.mesh = b
		m.position.y = c[1] * 0.5
		m.material_override = bm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 3.0
		poros.add_child(m)
		ayun.add_child(poros)
		_jarum.append(poros)


## Samakan dengan fisika (dipanggil tiap frame).
func perbarui(k: RigidBody3D, dt: float) -> void:
	var pj: float = data.suspensi.panjang
	for i in roda.size():
		var r: Dictionary = k.roda[i]
		var y: float = r.pasang.y - (pj * 0.5 - r.tekan) if r.kontak else r.pasang.y - pj * 0.5
		var p := roda[i]
		p.position.y = lerpf(p.position.y, y, 1.0 - exp(-dt * 30.0))
		p.rotation.y = -k.sudut_setir if r.g.belok else 0.0
		(p.get_child(0) as Node3D).rotation.x = -r.putar
	_goyang(k, dt)
	setir.transform.basis = _setir_dasar * Basis(Vector3.UP, -k.sudut_setir / deg_to_rad(data.belok_maks) * deg_to_rad(data.setir.kunci))
	if _jarum.size() == 3:
		_jarum[0].rotation.z = deg_to_rad(135.0 - 270.0 * clampf(k.kmj() / 160.0, 0, 1))
		_jarum[1].rotation.z = deg_to_rad(135.0 - 270.0 * clampf(k.rpm / 8000.0, 0, 1))
		_jarum[2].rotation.z = deg_to_rad(65.0 - 130.0 * clampf(k.bensin / float(data.tangki), 0, 1))
	bayangan.visible = k.di_tanah > 1


## Goyang oleng: badan truk mengayun lentur berlawanan arah belokan di atas rodanya. Hanya tampilan; tidak memengaruhi
## kestabilan, muatan, maupun bayaran.
func _goyang(k: RigidBody3D, dt: float) -> void:
	if oleng <= 0.0 or data.kelas != "truk":
		ayun.transform = Transform3D.IDENTITY
		_miring = 0.0
		_v_miring = 0.0
		return
	var maks := deg_to_rad(8.0 * pow(oleng, 1.35)) * tenang      # Sedang sekitar 3 derajat, Kuat 8
	var tuju := clampf(-k.angular_velocity.y * k.laju * lerpf(0.008, 0.055, oleng), -maks, maks)
	var w := lerpf(7.6, 4.9, oleng)
	var sisa := minf(dt, 0.05)
	while sisa > 0.0:      # langkah kecil supaya pegas tetap stabil saat FPS rendah
		var h := minf(sisa, 1.0 / 120.0)
		_v_miring += ((tuju - _miring) * w * w - _v_miring * 2.0 * lerpf(0.42, 0.17, oleng) * w) * h
		_miring += _v_miring * h
		sisa -= h
	_miring = clampf(_miring, -maks * 1.35, maks * 1.35)
	var p := Vector3(0, float(data.gandar[0].jari) + 0.15, 0)
	ayun.transform = Transform3D(Basis(Vector3.BACK, _miring), p - Basis(Vector3.BACK, _miring) * p + Vector3.UP * absf(sin(_miring)) * 0.35)


## Daun pintu boks mengayun terbuka selama barang dimuat atau dibongkar.
func pintu(dt: float) -> void:
	if _pintu.is_empty():
		return
	var tuju := 1.0 if buka_pintu else 0.0
	if _t_pintu == tuju:
		return
	_t_pintu = move_toward(_t_pintu, tuju, dt * 1.5)
	var a := smoothstep(0.0, 1.0, _t_pintu) * deg_to_rad(112.0)
	for p in _pintu:
		p[0].transform.basis = Basis(Vector3.UP, a * p[2]) * p[1]


func wiper(nyala: bool, dt: float) -> void:
	if nyala or _t_wiper > 0.02:
		_t_wiper = fmod(_t_wiper + dt * 0.85, 1.0)
		if not nyala and _t_wiper < 0.05:
			_t_wiper = 0.0
	var a := (0.5 - 0.5 * cos(_t_wiper * TAU)) * 1.45
	for w in _wiper:      # poros = tegak lurus kaca yang condong ke belakang
		w[0].transform.basis = Basis(Vector3(0, 0.62, -0.78).normalized(), a) * w[1]


func lampu(depan: bool, rem: bool, mundur: bool, dt: float) -> bool:
	var klik := false
	if sein == 0:
		_t_sein = 0.0
		sein_menyala = false
	else:
		var lalu := sein_menyala
		_t_sein += dt
		sein_menyala = fmod(_t_sein, 0.72) < 0.38
		klik = lalu != sein_menyala
	var b := PackedFloat32Array([3.0 if depan else 0.0, 3.5 if depan else 0.0, 3.2 if rem else (0.9 if depan else 0.0),
		4.0 if sein_menyala and (sein == -1 or sein == 2) else 0.0, 4.0 if sein_menyala and (sein == 1 or sein == 2) else 0.0, 2.0 if mundur else 0.0])
	if b != _nyala:
		_nyala = b
		_lampu_kirim()
	if sorot != null:
		sorot.visible = depan
	if depan != _depan:
		_depan = depan
		bahan_variasi.set_shader_parameter("depan", 1.0 if depan else 0.0)
	_panel.emission_energy_multiplier = 1.4 if depan else 0.5
	return klik


func _lampu_kirim() -> void:
	bahan.set_shader_parameter("lampu", _nyala)
