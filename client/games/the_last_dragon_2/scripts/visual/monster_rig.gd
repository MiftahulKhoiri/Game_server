extends "res://games/the_last_dragon_2/scripts/model_rig.gd"
## Rangka gerak musuh & makhluk (The Last Dragon 3.0.0). Antarmuka sama dengan model_rig.gd: play_attack,
## play_hurt, play_die, is_dead, set_pose, moving, move_speed, loop_action; tambahan: play_roar, play_breath.
## Klip dibuat tools/tld_aset/monster/ (idle, walk, run, attack, attack2, hurt, die, roar; naga: breath, fly).

const MATI_MAKS := 1.4      # dtk; permainan melepas musuh 1,6 dtk setelah tumbang
const JAUH := 20.0          # petak; lebih jauh dari ini gerak dihitung lebih jarang
const LANGKAH_JAUH := 0.066

var meta := {}              # <jala>.json: lama klip, laju alami (satuan model/dtk), titik mulut
var bos := false
var naga := false
var besar := 1.0            # skala model terhadap petak (untuk mencocokkan langkah kaki)
var _kini := ""
var _sekali := ""           # klip sekali jalan yang sedang diputar
var _sisa := 0.0
var _giliran := 0
var _tunda := 0.0
var _raung_lagi := 0.0
var _api: CPUParticles3D = null
var _ap: AnimationPlayer = null


func siapkan(ap: AnimationPlayer, m: Dictionary, skala: float) -> void:
	_ap = ap
	anim_player = ap
	meta = m
	besar = skala
	kind = "monster"
	if has_node("body"):
		pivots = {"body": get_node("body")}
	for k: String in ["idle", "walk", "attack", "hurt", "die"]:
		if ap.has_animation(k):
			_anim_names[k] = k
	ap.playback_default_blend_time = 0.16
	ap.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for k in ap.get_animation_list():
		var a := ap.get_animation(k)
		a.loop_mode = Animation.LOOP_LINEAR if bool((meta.klip.get(str(k), {}) as Dictionary).get("ulang", false)) else Animation.LOOP_NONE
	_putar("idle")
	ap.advance(randf() * 3.0)  # tiap ekor mulai di saat berbeda
	_raung_lagi = 0.7 if bos else 1e9


func _punya(k: String) -> bool:
	return _ap != null and _ap.has_animation(k)


func _putar(k: String, campur := -1.0) -> void:
	if _kini == k and _sekali == "":
		return
	_kini = k
	_ap.play(k, campur)


func _mulai(k: String, cepat := 1.0, campur := 0.09) -> void:
	if _dead > 0.0 or not _punya(k):
		return
	_sekali = k
	_kini = k
	_ap.stop(true)
	_ap.play(k, campur)
	_ap.speed_scale = cepat
	_sisa = float(_ap.get_animation(k).length) / maxf(cepat, 0.05) - 0.05


## Serangan bergantian: utama, utama, kedua (naga: gigit, sembur, cakar).
func play_attack() -> void:
	_attack = ATTACK_TIME
	_giliran += 1
	if naga and _giliran % 3 == 2:
		play_breath()
	elif _giliran % 3 == 0 and _punya("attack2"):
		_mulai("attack2", 1.1)
	else:
		_mulai("attack", 1.1)


func play_action(_action: String) -> bool:
	play_attack()
	return false


func play_breath() -> void:
	if not _punya("breath"):
		play_roar()
		return
	_mulai("breath", 1.25)
	_nyalakan_api()


func play_roar() -> void:
	_mulai("roar")


func play_hurt() -> void:
	_hurt = HURT_TIME
	if _sekali in ["attack", "attack2", "breath"] and _sisa > 0.25 and bos:
		return  # bos tidak batal menyerang karena terkena
	_mulai("hurt", 1.15, 0.05)


func play_die() -> void:
	if _dead > 0.0:
		return
	if _api != null:
		_api.emitting = false
	if _punya("die"):
		var lama := _ap.get_animation("die").length
		_mulai("die", maxf(1.0, lama / MATI_MAKS), 0.1)
	_dead = 0.001


## Pose diam: makhluk tidak duduk; "tidur" merebahkan (pose akhir klip mati).
func set_pose(p: String) -> void:
	if p == pose:
		return
	pose = p
	if p == "tidur" and _punya("die"):
		_ap.play("die", 0.3)
		_ap.seek(_ap.get_animation("die").length, true)
		_kini = "die"
	else:
		_kini = ""


func stop_action() -> void:
	_sekali = ""


func _process(delta: float) -> void:
	if _ap == null:
		return
	_t += delta
	_attack = maxf(0.0, _attack - delta)
	_hurt = maxf(0.0, _hurt - delta)
	if _dead > 0.0:
		_dead = minf(1.0, _dead + delta * 1.6)
		_ap.advance(delta)
		return
	if pose == "tidur":
		return
	if _sekali != "":
		_sisa -= delta
		if _sisa <= 0.0:
			_sekali = ""
			_kini = ""
	if _sekali == "":
		_gerak_dasar(delta)
	# makhluk jauh: gerak dihitung ±15 kali per detik
	_tunda += delta
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null and cam.is_position_behind(global_position + Vector3(0, 0.5, 0) - cam.global_basis.z * 3.0):
		_tunda = minf(_tunda, 0.2)
		return  # di belakang kamera: tidak perlu digerakkan
	if cam != null and _tunda < LANGKAH_JAUH and cam.global_position.distance_squared_to(global_position) > JAUH * JAUH:
		return
	_ap.advance(_tunda)
	_tunda = 0.0


func _gerak_dasar(delta: float) -> void:
	if not moving:
		if bos:
			_raung_lagi -= delta
			if _raung_lagi <= 0.0:
				_raung_lagi = randf_range(13.0, 20.0)
				play_roar()
				return
		_putar("idle", 0.22)
		_ap.speed_scale = 1.0
		return
	var laju: Dictionary = meta.get("laju", {})
	var skala := besar * global_transform.basis.get_scale().y if is_inside_tree() else besar
	var jalan := maxf(0.05, float(laju.get("walk", 1.0)) * skala)
	var lari := maxf(jalan * 1.2, float(laju.get("run", 2.0)) * skala)
	var v := move_speed if move_speed > 0.01 else jalan
	var cepat := v > (jalan + lari) * 0.42 or v > jalan * 2.0
	if _kini == "run" and v > jalan * 1.35:
		cepat = true  # jangan bolak-balik di batas
	_putar("run" if cepat and _punya("run") else "walk", 0.2)
	_ap.speed_scale = clampf(v / (lari if _kini == "run" else jalan), 0.55, 2.2)


## Semburan api dari mulut naga (partikel CPU, bercahaya, mati sendiri).
func _nyalakan_api() -> void:
	if _api == null:
		var sk := find_children("*", "Skeleton3D", true, false)
		if sk.is_empty():
			return
		var pegang := BoneAttachment3D.new()
		pegang.bone_name = "kepala"
		sk[0].add_child(pegang)
		_api = CPUParticles3D.new()
		pegang.add_child(_api)
		# tulang kepala: pangkal -> ujung moncong = sumbu Y tulang
		_api.position = Vector3(0, float(meta.get("panjang_kepala", 0.08)), 0)
		_api.direction = Vector3(0, 1, -0.12)
		_api.emitting = false
		_api.amount = 48
		_api.lifetime = 0.55
		_api.local_coords = false
		_api.spread = 9.0
		_api.gravity = Vector3(0, 0.8, 0)
		_api.initial_velocity_min = 5.0
		_api.initial_velocity_max = 7.5
		_api.scale_amount_min = 0.5
		_api.scale_amount_max = 1.0
		var c := Curve.new()
		c.add_point(Vector2(0, 0.25))
		c.add_point(Vector2(0.5, 1.0))
		c.add_point(Vector2(1, 0.7))
		_api.scale_amount_curve = c
		var g := Gradient.new()
		g.set_color(0, api_warna.lightened(0.55))
		g.set_color(1, Color(0.12, 0.05, 0.03, 0.0))
		g.add_point(0.45, api_warna)
		_api.color_ramp = g
		var q := QuadMesh.new()
		q.size = Vector2(0.55, 0.55)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		var t := GradientTexture2D.new()
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		var gt := Gradient.new()
		gt.set_color(0, Color.WHITE)
		gt.set_color(1, Color(1, 1, 1, 0))
		t.gradient = gt
		m.albedo_texture = t
		q.material = m
		_api.mesh = q
	get_tree().create_timer(0.75).timeout.connect(func() -> void: if is_instance_valid(_api) and _dead <= 0.0 and _sekali == "breath": _api.emitting = true)
	get_tree().create_timer(1.55).timeout.connect(func() -> void: if is_instance_valid(_api): _api.emitting = false)


var api_warna := Color("ff7a1e")
