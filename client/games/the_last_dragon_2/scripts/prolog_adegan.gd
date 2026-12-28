extends Control
## Adegan pembuka The Last Dragon (paket adventure 1.3.0): empat potongan gambar 3D singkat sebelum layar prolog.
##
##   1. Senja damai: Aldragor terbang di atas desa.            "Dahulu Eldoria hidup damai ..."
##   2. Malam: monster dari hutan menyerbu, rumah terbakar.      "Semalam, Desa Awal diserang ..."
##   3. Malzareth mengangkat Elara dalam bola sihir ungu.        "... seorang penyihir menculik Elara"
##   4. Pahlawan berlari, penyihir lenyap dalam kabut hitam.     "Kamu berusaha melawan ..."
##
## Dunia adegan dibuat sendiri di SubViewport (World3D terpisah), jadi peta yang sedang dimuat tidak tersentuh.
## Semua dari model & bentuk yang sudah ada di paket (tanpa berkas baru). Tombol "Lewati" langsung mengakhiri.
## Selesai/lewati -> sinyal `selesai` (story.gd lalu menampilkan layar teks prolog seperti biasa).

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
signal selesai

const Models = preload("res://games/the_last_dragon_2/scripts/models.gd")
const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")
const WorldBuild = preload("res://games/the_last_dragon_2/scripts/world_build.gd")
const HeroFx = preload("res://games/the_last_dragon_2/scripts/hero_fx.gd")
const Atmo = preload("res://games/the_last_dragon_2/scripts/atmosphere.gd")

const SHOT_TIME := 4.6
const CAPTIONS := [
	"Dahulu Eldoria hidup damai di bawah perlindungan Aldragor, naga terakhir.",
	"Semalam, monster datang dari arah hutan dan menyerbu Desa Awal.",
	"Di tengah kekacauan, penyihir Malzareth menculik Elara, putri Kepala Desa.",
	"Kamu berusaha melawan, tetapi penyihir itu menghilang dalam kabut hitam.",
]

var shot := -1                 # potongan yang sedang tampil (untuk uji)
var _vp: SubViewport
var _world: Node3D
var _env: Environment
var _cam: Camera3D
var _moon: DirectionalLight3D
var _caption: Label
var _fade: ColorRect
var _t := 0.0
var _done := false
var _dragon: Node3D
var _foes: Array = []           # [node, mulai, akhir]
var _fires: Array[OmniLight3D] = []
var _fire_nodes: Array[Node3D] = []    # api + bara: hanya saat malam
var _malz: Node3D
var _orb: Node3D
var _hero: Node3D
var _cam_from := Transform3D()
var _cam_to := Transform3D()


## Titik adegan di peta Desa Awal (jalan di selatan alun-alun); pemeran diletakkan relatif terhadap titik ini.
const O := Vector3(22.5, 0.0, 22.0)
var _desa: Node3D
var _dasar := {}
var _induk: Viewport
var _jam_lama := -1.0


func _ready() -> void:
	_jam_lama = Atmo.hour_override
	_induk = get_viewport()
	_induk.disable_3d = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = Tema.tema()
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := SubViewportContainer.new()
	box.stretch = true
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	box.add_child(_vp)
	_build_world()
	# pita sinematik atas-bawah + teks
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		bar.custom_minimum_size = Vector2(0, 58)
		if not top:
			bar.offset_top = -118
	_caption = Label.new()
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.add_theme_font_size_override("font_size", 28)
	_caption.add_theme_color_override("font_color", Color("f2ead8"))
	_caption.add_theme_color_override("font_outline_color", Color.BLACK)
	_caption.add_theme_constant_override("outline_size", 8)
	add_child(_caption)
	_caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_caption.offset_top = -116
	_caption.offset_left = 60
	_caption.offset_right = -60
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var skip := Button.new()
	skip.text = "Lewati"
	skip.focus_mode = Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size", 22)
	skip.custom_minimum_size = Vector2(150, 56)
	add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -200
	skip.offset_top = 12
	skip.offset_right = -24
	skip.offset_bottom = 68
	skip.pressed.connect(finish)
	_go(0)


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	var k := clampf(_t / SHOT_TIME, 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	_cam.global_transform = _cam_from.interpolate_with(_cam_to, e)
	_fade.color.a = clampf(1.0 - _t / 0.45, 0.0, 1.0) + clampf((_t - (SHOT_TIME - 0.45)) / 0.45, 0.0, 1.0)
	_animate(delta, k)
	if _t >= SHOT_TIME:
		if shot >= CAPTIONS.size() - 1:
			finish()
		else:
			_go(shot + 1)


func finish() -> void:
	if _done:
		return
	_done = true
	_pulihkan()
	selesai.emit()
	queue_free()


## Dunia di belakang adegan tidak digambar selama adegan berjalan; jam permainan dikembalikan sesudahnya.
func _pulihkan() -> void:
	if _induk != null and is_instance_valid(_induk):
		_induk.disable_3d = false
		_induk = null
		Atmo.hour_override = _jam_lama


func _exit_tree() -> void:
	_pulihkan()


## Mulai potongan `i`: atur suasana, aktor, kamera, dan teks.
func _go(i: int) -> void:
	shot = i
	_t = 0.0
	_caption.text = CAPTIONS[i]
	var night := i > 0
	Atmo.rain = 0.0
	Atmo.hour_override = 21.3 if night else 17.65
	Atmo.apply(_env, _moon, _dasar, Maps.DEFAULT_MAP)
	WorldBuild.set_night(_desa, Atmo.night())
	_env.ambient_light_energy *= 1.25 if night else 1.0
	_moon.light_energy *= 1.6 if night else 1.0
	for f in _fire_nodes:
		f.visible = night
	_dragon.visible = i == 0
	for fe: Array in _foes:
		(fe[0] as Node3D).visible = i == 1
	_malz.visible = i >= 2
	_orb.visible = i >= 2
	_hero.visible = i == 3
	match i:
		0:
			_cam_from = _look(Vector3(-5.5, 2.4, 8.5), Vector3(1, 4.2, -14))
			_cam_to = _look(Vector3(-2.0, 3.4, 7.0), Vector3(3, 5.2, -16))
		1:
			_cam_from = _look(Vector3(2.2, 2.6, 5.5), Vector3(0, 1.0, -12))
			_cam_to = _look(Vector3(1.2, 1.7, 3.5), Vector3(0, 0.9, -8))
		2:
			_malz.position = Vector3(1.0, 0, -1.0)
			_orb.position = Vector3(-0.6, 1.1, -1.0)
			_orb.scale = Vector3.ONE
			_cam_from = _look(Vector3(-1.5, 1.4, 4.2), Vector3(0.2, 0.95, -1.0))
			_cam_to = _look(Vector3(-0.5, 1.9, 3.0), Vector3(0.2, 1.35, -1.0))
		3:
			_hero.position = Vector3(-3.5, 0, 4.0)
			_cam_from = _look(Vector3(-5.0, 1.7, 6.6), Vector3(-1.4, 0.6, 0.6))
			_cam_to = _look(Vector3(-3.4, 1.6, 4.6), Vector3(-0.2, 0.9, -0.6))


func _look(from: Vector3, to: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(to - from, Vector3.UP), from + O)


func _animate(delta: float, k: float) -> void:
	match shot:
		0:  # Aldragor melintas di langit senja
			_dragon.position = Vector3(-14.0 + 30.0 * k, 6.6 + sin(_t * 1.4) * 0.4, -12.0 + 3.0 * sin(k * PI))
			_dragon.rotation.y = PI * 0.5
		1:  # monster berlari dari hutan ke desa, api berkedip
			for fe: Array in _foes:
				var n := fe[0] as Node3D
				n.position = (fe[1] as Vector3).lerp(fe[2] as Vector3, k)
		2:  # bola sihir naik perlahan
			_orb.position.y = 1.1 + 1.4 * k
			_orb.rotation.y += delta * 1.5
		3:  # pahlawan berlari, penyihir & bola mengecil lalu lenyap
			_hero.position = Vector3(-3.5, 0, 4.0).lerp(Vector3(-1.2, 0, 1.2), minf(1.0, k * 1.4))
			var s := clampf(1.0 - (k - 0.35) / 0.4, 0.0, 1.0)
			_malz.scale = Vector3.ONE * maxf(0.001, s)
			_orb.scale = Vector3.ONE * maxf(0.001, s)
			_orb.position.y = 2.5 + (1.0 - s) * 1.5
	for f in _fires:
		f.light_energy = 2.2 + sin(_t * 13.0 + f.position.x) * 0.5 + sin(_t * 7.3) * 0.3


# --- dunia adegan ---

func _build_world() -> void:
	_world = Node3D.new()
	_vp.add_child(_world)
	_env = WorldBuild.environment_for(Maps.DEFAULT_MAP)
	var we := WorldEnvironment.new()
	we.environment = _env
	_world.add_child(we)
	_moon = DirectionalLight3D.new()
	_moon.light_energy = WorldBuild.light_energy_for(Maps.DEFAULT_MAP)
	_moon.light_color = WorldBuild.light_color_for(Maps.DEFAULT_MAP)
	_moon.shadow_enabled = Session.quality >= 1
	_moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_moon.directional_shadow_max_distance = 22.0
	_world.add_child(_moon)
	_dasar = Atmo.capture(_env, _moon)
	_cam = Camera3D.new()
	_cam.fov = 48.0
	_cam.far = 90.0
	_world.add_child(_cam)
	_cam.make_current()
	# 3.0.0: panggungnya Desa Awal yang sesungguhnya
	_desa = WorldBuild.build(Maps.DEFAULT_MAP)
	_world.add_child(_desa)
	load("res://games/the_last_dragon_2/scripts/visual/luar.gd").fokus(0.0)
	var peran := Node3D.new()
	peran.position = O
	_world.add_child(peran)
	_world = peran
	for f: Vector3 in [Vector3(6.5, 2.3, -20), Vector3(-5.5, 2.3, -20), Vector3(9.0, 2.2, -2.2), Vector3(-9.0, 2.2, -2.2)]:
		_fire(f)
	# Aldragor
	_dragon = Models.create("aldragor")
	_dragon.scale *= 1.6
	_world.add_child(_dragon)
	_set_moving(_dragon, true, 3.0)
	# penyerbu dari hutan
	var kinds := ["goblin", "serigala_hutan", "goblin", "orc_penyerbu", "goblin_penyerbu", "serigala_hitam", "goblin"]
	for i in kinds.size():
		var m := Models.create(kinds[i])
		_world.add_child(m)
		var x := -4.0 + i * 1.3
		if absf(x) < 1.4:
			x = 1.7 * (1.0 if x >= 0.0 else -1.0)
		var start := Vector3(x, 0, -16.0 - (i % 3) * 1.5)
		var end := Vector3(x * 0.8, 0, -2.0 - (i % 3) * 1.2)
		m.position = start
		m.rotation.y = 0.0  # depan model = +Z (menuju desa)
		_set_moving(m, true, 3.2)
		_foes.append([m, start, end])
	# Malzareth dan Elara dalam bola sihir
	_malz = Models.create("malzareth")
	_malz.rotation.y = -PI * 0.5
	_world.add_child(_malz)
	_orb = Node3D.new()
	_world.add_child(_orb)
	var elara_def: Dictionary = {}
	for wd: Dictionary in Maps.WARGA:
		if str(wd.get("id", "")) == "elara":
			elara_def = wd
			break
	if not elara_def.is_empty():
		var el := Models.create_warga(elara_def)
		el.position = Vector3(0, -0.45, 0)
		el.rotation.y = PI * 0.15
		_orb.add_child(el)
	var bola := HeroFx.aura(Color(0.62, 0.34, 1.0, 0.28), 0.78)
	bola.position = Vector3.ZERO
	bola.visible = true
	_orb.add_child(bola)
	var ol := OmniLight3D.new()
	ol.light_color = Color("b070ff")
	ol.light_energy = 2.0
	ol.omni_range = 5.0
	_orb.add_child(ol)
	# pahlawan (penampilan pemain)
	var st: Dictionary = Session.player.get("state", {}) if Session.player is Dictionary else {}
	var hero_id := str(st.get("hero", "ksatria"))
	_hero = Models.create(hero_id if Models.is_hero(hero_id) else "ksatria")
	_hero.rotation.y = PI * 0.75
	_world.add_child(_hero)
	Models.dress_current(_hero)
	_set_moving(_hero, true, 3.5)


func _set_moving(n: Node, on: bool, speed: float) -> void:
	if "moving" in n:
		n.set("moving", on)
	if "move_speed" in n:
		n.set("move_speed", speed)


func _fire(p: Vector3) -> void:
	var grp := Node3D.new()
	_world.add_child(grp)
	_fire_nodes.append(grp)
	var fm := HeroFx._bahan("api")
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.center_offset = Vector3(0, 0.5, 0)
	for k in 6:
		var f := MeshInstance3D.new()
		f.mesh = q
		f.material_override = fm
		f.position = p + Vector3((k - 2.5) * 0.42, -0.25 + 0.25 * (k % 2), 0.5 * (k % 3) - 0.4)
		f.scale = Vector3(2.6, 1.8 + 1.1 * ((k * 7) % 5) / 5.0, 1.0)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grp.add_child(f)
	var asap := CPUParticles3D.new()  # asap tebal membubung
	asap.mesh = HeroFx._kartu("asap_efek", Vector2(1.6, 1.6))
	asap.amount = 16
	asap.lifetime = 3.2
	asap.preprocess = 3.0
	asap.direction = Vector3(0.35, 1, 0)
	asap.spread = 14.0
	asap.gravity = Vector3(0.3, 0.2, 0)
	asap.initial_velocity_min = 1.0
	asap.initial_velocity_max = 1.8
	asap.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	asap.emission_box_extents = Vector3(1.0, 0.2, 0.6)
	asap.color_ramp = HeroFx._ramp([0.0, 0.2, 1.0], [Color(0.35, 0.16, 0.08, 0.0), Color(0.12, 0.09, 0.08, 0.6), Color(0.08, 0.07, 0.08, 0.0)])
	asap.position = p + Vector3(0, 1.4, 0)
	grp.add_child(asap)
	var l := OmniLight3D.new()
	l.light_color = Color("ff8a30")
	l.omni_range = 9.0
	l.position = p + Vector3(0, 0.5, 1.0)
	grp.add_child(l)
	_fires.append(l)
	var bara := Atmo.make_embers(Vector3(1.4, 0.6, 1.0), 40)
	bara.position = p
	grp.add_child(bara)
	bara.emitting = true  # setelah masuk pohon adegan (partikel dunia butuh transformasi global)
