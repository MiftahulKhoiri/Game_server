extends Node3D
## Ruang pamer: kendaraan 3D di atas lantai beton untuk menu dan pilih kendaraan. Usap untuk memutar.

const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const Tampilan := preload("res://games/juragan_cargo/scripts/tampilan_kendaraan.gd")
const Muatan := preload("res://games/juragan_cargo/scripts/muatan.gd")
const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")

const PUTAR := 0.78      # papan nama garasi agak ke samping kendaraan di menu

var _isi: Node3D
var _kend: Node3D
var _id := ""
var _kam: Camera3D
var _geser := 0.0
var _geser_tuju := 0.0
var _yaw := 0.55
var _yaw_tuju := 9.0
var _pitch := 0.07
var _diam := 9.0
var _t := 0.0
var turun := 0.0           # menu modifikasi: kendaraan lebih rendah, tidak tertutup deret tab
var _turun := 0.0
var redup := false          # tab lampu: suasana senja supaya lampu hias terlihat
var _env: Environment
var _mh: DirectionalLight3D
var _redup := 0.0
var _slot: Array = []        # muatan contoh di ruang pamer
var _uk := Vector3.ZERO
var _terpal: Array = []


func _bangun() -> void:
	_isi = Node3D.new()
	add_child(_isi)
	# langit = panorama halaman Garasi Juragan sore hari (tests/juragan_foto.gd mode panorama + tools/panorama.py)
	var env := Environment.new()
	var sk := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load("res://games/juragan_cargo/assets/peta/pamer.jpg")
	sk.sky_material = pm
	sk.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.sky_rotation = Vector3(0, PI - PUTAR, 0)      # bangunan dan papan garasi di belakang kendaraan
	env.sky = sk
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	_isi.add_child(we)
	_env = env
	var mh := DirectionalLight3D.new()
	mh.light_color = Color("ffd49a")
	mh.light_energy = 2.0
	_mh = mh
	mh.shadow_enabled = true
	mh.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	mh.directional_shadow_max_distance = 26.0
	mh.shadow_blur = 1.4
	_isi.add_child(mh)
	mh.look_at_from_position(Vector3.ZERO, -Vector3(-0.60, 0.52, -0.61).rotated(Vector3.UP, -PUTAR), Vector3.UP)      # searah matahari di panorama
	var lt := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(26, 26)
	lt.mesh = q
	var b := ShaderMaterial.new()
	b.shader = load("res://games/juragan_cargo/shader/lantai_pamer.gdshader")
	b.set_shader_parameter("tanah_d", Bahan._tex("tanah_d"))
	lt.material_override = b
	_isi.add_child(lt)
	_kam = Camera3D.new()
	_kam.fov = 38
	_kam.near = 0.8      # ketelitian kedalaman: kisi-kisi depan tidak berkedip
	_kam.far = 120.0
	_isi.add_child(_kam)
	_id = ""


func tampil(id: String, warna: String, geser: float, gaya := {}) -> void:
	if _isi == null:
		_bangun()
	_isi.visible = true
	_isi.process_mode = Node.PROCESS_MODE_INHERIT
	_kam.current = true
	_geser_tuju = geser
	turun = 0.0
	redup = false
	var w := Data.warna(warna)
	var baru := _id != id
	if baru:
		_slot = []
		if _kend != null:
			_isi.remove_child(_kend)
			_kend.queue_free()
		_kend = Tampilan.new()
		_isi.add_child(_kend)
		var d := Data.kendaraan(id)
		_kend.siapkan(d, w, false)
		if d.has("contoh"):      # truk sayur dipamerkan bersama muatannya
			var uk: Array = Data.muatan(d.contoh[0]).ukuran
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = Muatan.mesh_barang(d.contoh[0])
			var s := Muatan.susun(d.bak, Vector3(uk[0], uk[1], uk[2]), int(d.contoh[1]))
			mm.instance_count = s.size()
			_uk = Vector3(uk[0], uk[1], uk[2])
			_slot = s.map(func(e: Array) -> Vector3: return e[0])
			for i in s.size():
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, sin(i * 2.4) * 0.05), s[i][0]))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			_kend.ayun.add_child(mi)
		_id = id
	else:
		_kend.ganti_warna(w)
	_kend.gaya(gaya)
	var tp := [gaya.get("terpal", ""), gaya.get("terpal_warna", ""), gaya.get("terpal_motif", 0)]
	if tp != _terpal or baru:
		_terpal = tp
		_kend.terpal(gaya, _slot, _uk)


## Putar pratinjau ke arah tertentu lalu diam sejenak supaya bagian yang diganti terlihat.
func hadap(yaw: float) -> void:
	_yaw_tuju = yaw
	_diam = -7.0


func sembunyi() -> void:
	if _isi != null:
		_isi.visible = false


func lepas() -> void:
	if _isi != null:
		_isi.queue_free()
		_isi = null
		_kend = null
		_id = ""


func _unhandled_input(e: InputEvent) -> void:
	if _isi == null or not _isi.visible:
		return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_yaw -= e.relative.x * 0.008
		_pitch = clampf(_pitch + e.relative.y * 0.004, 0.04, 0.6)
		_diam = 0.0


func _process(dt: float) -> void:
	if _isi == null or not _isi.visible or _id == "":
		return
	_diam += dt
	if _diam < 0.0 and _yaw_tuju < 8.0:
		_yaw = lerp_angle(_yaw, _yaw_tuju, 1.0 - exp(-dt * 5.0))
	_redup = move_toward(_redup, 1.0 if redup and _geser_tuju > 0.5 else 0.0, dt * 2.0)
	_env.background_energy_multiplier = lerpf(1.0, 0.30, _redup)
	_env.ambient_light_energy = lerpf(1.55, 0.55, _redup)
	_mh.light_energy = lerpf(2.0, 0.25, _redup)
	if _kend._gelap != _redup:
		_kend.redup(_redup)
		_kend.lampu(_redup > 0.5, false, false, 0.0)
	if _diam > 2.5 and _geser_tuju > 0.5:
		_yaw += dt * 0.16
	elif _diam > 2.5:      # menu utama: berayun pelan, garasi tetap di belakang
		_t += dt
		_yaw = lerp_angle(_yaw, 0.52 + 0.30 * sin(_t * 0.22), 1.0 - exp(-dt * 0.8))
		_pitch = lerpf(_pitch, 0.07, 1.0 - exp(-dt * 0.8))
	_geser = lerpf(_geser, _geser_tuju, 1.0 - exp(-dt * 5.0))
	_turun = lerpf(_turun, turun, 1.0 - exp(-dt * 5.0))
	var pj: float = Data.kendaraan(_id).ukuran[2]
	var jauh := pj * 1.75 + 1.2
	var a := Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), -cos(_yaw) * cos(_pitch))
	_kam.position = Vector3(0, 0.95, 0) + a * jauh
	_kam.look_at(Vector3(0, 0.95, 0), Vector3.UP)
	# menu: kendaraan di kanan judul; pilih kendaraan: di kiri panel
	_kam.v_offset = _turun * pj * 0.115
	_kam.h_offset = lerpf(-1.55, 1.35, _geser)
