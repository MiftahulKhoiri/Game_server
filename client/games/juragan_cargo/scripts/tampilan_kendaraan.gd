extends Node3D
## Tampilan kendaraan pemain: badan (sedikit permukaan), roda berputar/membelok, setir, wiper, lampu, jarum panel,
## cat + corak, stiker, bendera, dan lampu atap (aksesori).

const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const Gabung := preload("res://games/juragan_cargo/scripts/gabung.gd")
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
var _jarum: Array[Node3D] = []
var _panel: StandardMaterial3D
var _aksesori: Node3D
var sorot: SpotLight3D
var cahaya_kabin: OmniLight3D       # dasbor remang saat malam di kamera kabin
var bayangan: MeshInstance3D
var _t_wiper := 0.0
var _t_sein := 0.0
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
	_jarum.clear()
	var id: String = d.id
	bahan = Gabung.baru()
	cat = ShaderMaterial.new()
	cat.shader = load("res://games/juragan_cargo/shader/cat.gdshader")
	cat.set_shader_parameter("pinggang", float(d.pinggang))
	ganti_warna(warna)
	var umum := Bahan.mobil(Color.WHITE, true)
	_panel = umum.panel.duplicate()
	var lain := {"gabung": bahan, "cat": cat, "kaca": umum.kaca, "panel": _panel, "pelat": umum.pelat}
	bodi = _mesh(load(M + id + ("_bodi_h.res" if hemat else "_bodi.res")), lain)
	add_child(bodi)
	var letak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(M + id + "_letak.json"))
	for n in letak:
		var m := _mesh(load(M + "%s_%s.res" % [id, n]), lain)
		var a: Array = letak[n]
		m.transform = Transform3D(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), Vector3(a[9], a[10], a[11]))
		m.visibility_range_end = 30.0
		add_child(m)
		if n == "setir":
			setir = m
			_setir_dasar = m.transform.basis
		else:
			_wiper.append([m, m.transform.basis])
	var mr: ArrayMesh = load(M + id + ("_roda_h.res" if hemat else "_roda.res"))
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
		add_child(cahaya_kabin)
	_lampu_kirim()


func _mesh(m: ArrayMesh, lain: Dictionary) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	for i in m.get_surface_count():
		var b: Material = lain.get(m.surface_get_name(i))
		if b != null:
			o.set_surface_override_material(i, b)
	return o


func ganti_warna(w: Color) -> void:
	cat.set_shader_parameter("warna", w)


## Pasang corak, stiker, dan aksesori sesuai pilihan pemain ({corak, warna2, stiker, bendera, lampu_atap}).
func gaya(g: Dictionary) -> void:
	cat.set_shader_parameter("corak", int(g.get("corak", 0)))
	cat.set_shader_parameter("warna2", Color(g.get("warna2", "e6e6e2")))
	if _aksesori != null:
		_aksesori.queue_free()
	_aksesori = Node3D.new()
	add_child(_aksesori)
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
	if g.get("bendera", false):
		for s in [-1.0, 1.0]:
			var p := Vector3(s * float(u.bendera[0]), u.bendera[1], u.bendera[2])
			_balok(p + Vector3.UP * 0.28, Vector3(0.012, 0.56, 0.012), Color("c8ccd0"))
			_balok(p + Vector3(0, 0.50, 0.13), Vector3(0.006, 0.08, 0.25), Color("c01018"))
			_balok(p + Vector3(0, 0.42, 0.13), Vector3(0.006, 0.08, 0.25), Color("f2f2ee"))
	if g.get("lampu_atap", false):
		var p := Vector3(u.atap[0], u.atap[1], u.atap[2])
		_balok(p, Vector3(1.15, 0.05, 0.09), Color("16171a"))
		for i in 6:
			var x := -0.46 + i * 0.184
			_balok(p + Vector3(x, 0.055, 0), Vector3(0.155, 0.10, 0.08), Color("202226"))
			_balok(p + Vector3(x, 0.055, -0.045), Vector3(0.135, 0.08, 0.012), Color("fff2cc"), true)


func _balok(p: Vector3, uk: Vector3, w: Color, lampu_kecil := false) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = uk
	m.mesh = b
	var s := StandardMaterial3D.new()
	s.albedo_color = w
	s.roughness = 0.5
	if lampu_kecil:
		s.emission_enabled = true
		s.emission = Color("fff0c8")
		s.emission_energy_multiplier = 0.4
	m.material_override = s
	m.position = p
	m.visibility_range_end = 60.0
	_aksesori.add_child(m)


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
		add_child(poros)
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
	setir.transform.basis = _setir_dasar * Basis(Vector3.UP, -k.sudut_setir / deg_to_rad(data.belok_maks) * deg_to_rad(data.setir.kunci))
	if _jarum.size() == 3:
		_jarum[0].rotation.z = deg_to_rad(135.0 - 270.0 * clampf(k.kmj() / 160.0, 0, 1))
		_jarum[1].rotation.z = deg_to_rad(135.0 - 270.0 * clampf(k.rpm / 8000.0, 0, 1))
		_jarum[2].rotation.z = deg_to_rad(65.0 - 130.0 * clampf(k.bensin / float(data.tangki), 0, 1))
	bayangan.visible = k.di_tanah > 1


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
	_panel.emission_energy_multiplier = 1.4 if depan else 0.5
	return klik


func _lampu_kirim() -> void:
	bahan.set_shader_parameter("lampu", _nyala)
