extends Node3D
## Animasi sederhana untuk model 3D buatan kode: mengayun sendi (pivot) dengan sinus.
## Tidak memerlukan Skeleton. Bila model GLB pengganti punya AnimationPlayer
## (klip idle/walk/attack), klip itu yang dipakai (lihat Models.create).
##
## Pivot standar (semua opsional): arm_l, arm_r, leg_l, leg_r, head, tail, wing_l,
## wing_r, body, seg_0..seg_N (ular). Arah depan model = +Z.

var kind := "biped"  # biped | quad | snake | bat | golem | hopper
var pivots: Dictionary = {}
var moving := false
var anim_player: AnimationPlayer = null
var base_y := 0.0
## Kecepatan gerak sebenarnya (petak/detik), diisi pemanggil. Klip jalan diputar sebanding
## kecepatan supaya kaki tidak meluncur (roadmap no. 6); di atas RUN_SPEED pahlawan berlari (no. 7).
var move_speed := 0.0
const WALK_REF := 1.5    # kecepatan (petak/detik) saat klip jalan diputar 1x
const RUN_SPEED := 2.4   # mulai dari sini dianggap berlari
const MAX_CLIP_SPEED := 2.3
## Gerakan berulang di tempat (mis. "palu", roadmap no. 35) selama tidak berjalan; "" = tidak ada.
var loop_action := ""
## Pose diam: "" (berdiri), "duduk" (no. 36), atau "tidur" (no. 38). Pakai set_pose().
var pose := ""
const SIT_DROP := 0.12    # turun (petak) saat duduk (di atas batu)
const SLEEP_LIFT := 0.12  # naik (petak) saat berbaring

const HeroActions = preload("res://games/the_last_dragon_2/scripts/hero_actions.gd")
const GerakOrang = preload("res://games/the_last_dragon_2/scripts/visual/gerak_orang.gd")

## Manusia rakitan (visual/orang.gd); null = model lain. gaya = gaya senjata (pedang/kapak/busur/tombak/sihir/"").
var orang: Node3D = null
var gaya := ""
const LAJU_JALAN := 1.15   # m/dt klip jalan 1x
const LAJU_LARI := 6.3
var _siaga := 0.0          # sisa waktu kuda-kuda setelah bertarung
var _kedip := 2.0
var _wajah: MeshInstance3D = null
## Klip diam khas (mis. "lipat_tangan", "obor"); "" = berdiri biasa.
var diam := ""

var _rest: Dictionary = {}  # nama pivot -> rotasi awal
var _actions: SkeletonModifier3D = null   # gerakan tubuh pahlawan (hero_actions.gd), dibuat saat pertama dipakai
var _actions_checked := false
var _t := 0.0
var _attack := 0.0
var _hurt := 0.0
var _dead := 0.0
var _anim_names: Dictionary = {}

const ATTACK_TIME := 0.5
const HURT_TIME := 0.35


func setup(p_kind: String, p_pivots: Dictionary) -> void:
	kind = p_kind
	pivots = p_pivots
	for n: String in pivots:
		_rest[n] = (pivots[n] as Node3D).rotation
	base_y = position.y


## Pasang manusia rakitan: klip dasar lewat AnimationPlayer, aksi lewat gerak_orang.gd.
func pakai_orang(o: Node3D) -> void:
	orang = o
	kind = "biped"
	anim_player = o.get_node("AnimationPlayer") as AnimationPlayer
	anim_player.playback_default_blend_time = 0.22
	_anim_names = {"idle": "idle", "walk": "jalan", "attack": "tebas_cepat", "hurt": "kena", "die": "mati"}
	_actions_checked = true
	_actions = GerakOrang.new()
	_actions.name = "GerakOrang"
	o.get_node("Skeleton3D").add_child(_actions)
	orang_berubah("")
	anim_player.play("idle")
	anim_player.seek(randf() * 2.0, true)
	_kedip = randf_range(1.0, 5.0)


## Dipanggil Models setelah penampilan diganti.
func orang_berubah(p_gaya: String) -> void:
	gaya = p_gaya
	var r: Dictionary = orang.get_meta("resep", {})
	var ada_perisai := (r.get("busana", []) as Array).any(func(x: Array) -> bool: return str(x[0]).begins_with("perisai_") and x[0] != "perisai_punggung")
	_actions.call("atur", gaya, ada_perisai, r)
	_wajah = orang.get_node_or_null("Skeleton3D/Wajah") as MeshInstance3D


func _putar(k: String, laju_klip := 1.0) -> void:
	if anim_player.current_animation != k:
		anim_player.play(k)
	anim_player.speed_scale = laju_klip


func _gerak_orang(delta: float) -> void:
	_siaga = maxf(0.0, _siaga - delta)
	# kedip dan bibir
	if _wajah != null and _wajah.mesh != null and _wajah.is_visible_in_tree():
		_kedip -= delta
		if _kedip < 0.16:
			_wajah.set_blend_shape_value(0, 1.0 if pose == "tidur" else clampf(1.0 - absf(_kedip - 0.08) / 0.08, 0.0, 1.0))
			if _kedip <= 0.0:
				_kedip = randf_range(1.8, 5.5)
				_wajah.set_blend_shape_value(0, 0.0)
		elif pose == "tidur":
			_wajah.set_blend_shape_value(0, 1.0)
		var bc := str(_actions.call("current")) == "bicara"
		_wajah.set_blend_shape_value(1, (0.25 + 0.75 * absf(sin(_t * 9.0) * sin(_t * 5.3 + 1.0))) if bc else 0.0)
	_actions.set("laju", move_speed)
	_actions.set("jalan", moving)
	_actions.set("siaga", _siaga > 0.0 and gaya in ["kapak", "tombak"])
	var run_k := clampf((move_speed - RUN_SPEED) / WALK_REF, 0.0, 1.0) if moving else 0.0
	_actions.set("lean", run_k)
	if loop_action != "" and not moving and pose == "" and str(_actions.call("current")) == "":
		_actions.call("play", loop_action)
	if pose != "" and not moving:
		_putar("duduk" if pose == "duduk" else "tidur")
	elif moving:
		var v := move_speed * 1.8 / maxf(0.2, absf(scale.y) * 1.8) if move_speed > 0.0 else LAJU_JALAN   # m/dt menurut ukuran tokoh
		if v < 2.4:
			_putar("jalan", clampf(v / LAJU_JALAN, 0.7, 2.1))
		else:
			_putar("lari", clampf(v / LAJU_LARI, 0.62, 1.6))
	elif _siaga > 0.0 and gaya != "":
		_putar({"kapak": "siaga_dua", "tombak": "siaga_dua", "pedang": "siaga_perisai"}.get(gaya, "idle"))
	else:
		_putar(diam if diam != "" else "idle")


func use_animation_player(ap: AnimationPlayer) -> void:
	anim_player = ap
	for name: String in ap.get_animation_list():
		var low := name.to_lower()
		for key: String in ["idle", "walk", "attack", "hurt", "die"]:
			if low.contains(key) and not _anim_names.has(key):
				_anim_names[key] = name
	if _anim_names.has("idle"):
		ap.play(_anim_names.idle)


func play_attack() -> void:
	_attack = ATTACK_TIME
	if orang != null:
		_siaga = 5.0
		_actions.call("play", {"kapak": "hantam", "tombak": "tusuk", "busur": "bidik", "sihir": "rapal", "pedang": "hantam"}.get(gaya, "tinju"))
		return
	if anim_player != null and _anim_names.has("attack"):
		anim_player.play(_anim_names.attack)


## Gerakan tubuh pahlawan berangka KayKit (tinju, tebas, tusuk, tendang, tendang2, lompat, tangkis).
## Model lain (tanpa tulang itu) memakai klip serang biasa. Mengembalikan true bila gerakannya berjalan.
func play_action(action: String) -> bool:
	_ensure_actions()
	if orang != null and action in ["tinju", "tebas", "tusuk", "hantam", "tendang", "tendang2", "bidik", "rapal", "tangkis"]:
		_siaga = 5.0
	if _actions == null:
		play_attack()
		return false
	return _actions.call("play", action)


## Pengubah tulang pahlawan (hero_actions.gd), dibuat sekali bila rangkanya punya tulang KayKit.
func _ensure_actions() -> void:
	if _actions_checked:
		return
	_actions_checked = true
	for n in find_children("*", "Skeleton3D", true, false):
		var sk := n as Skeleton3D
		if sk != null and sk.find_bone("upperarm.r") >= 0:
			_actions = HeroActions.new()
			sk.add_child(_actions)
			break


## Ganti pose diam. Tulang diatur hero_actions.gd; tinggi dan rebahan badan diatur di sini.
func set_pose(p: String) -> void:
	if p == pose:
		return
	pose = p
	_ensure_actions()
	if _actions != null:
		_actions.set("pose", p)
		if p != "":
			_actions.call("stop")
	position.y = base_y - SIT_DROP if p == "duduk" else (base_y + SLEEP_LIFT if p == "tidur" else base_y)
	rotation.x = -PI / 2.0 if p == "tidur" else 0.0


## Sedang berlari (dipakai uji dan efek).
func is_running() -> bool:
	return moving and move_speed >= RUN_SPEED


func stop_action() -> void:
	if _actions != null:
		_actions.call("stop")


func play_hurt() -> void:
	_hurt = HURT_TIME
	if orang != null:
		_siaga = 5.0
		_actions.call("play", "kena")
		return
	if anim_player != null and _anim_names.has("hurt"):
		anim_player.play(_anim_names.hurt)


func play_die() -> void:
	_dead = 0.001
	if orang != null:
		_actions.call("stop")
		anim_player.speed_scale = 1.5
		anim_player.play("mati", 0.1)
		return
	if anim_player != null and _anim_names.has("die"):
		anim_player.play(_anim_names.die)


func is_dead() -> bool:
	return _dead > 0.0


func _rot(name: String, x := 0.0, y := 0.0, z := 0.0) -> void:
	if not pivots.has(name):
		return
	var r: Vector3 = _rest[name]
	(pivots[name] as Node3D).rotation = r + Vector3(x, y, z)


## Hemat (3.0.0): tokoh jauh digerakkan ±15 kali per detik, yang di belakang kamera atau terlalu jauh tidak digerakkan.
const GERAK_JAUH := 9.0
const GERAK_HILANG := 48.0
var _tunda_gerak := 0.0


func _hemat_gerak(delta: float) -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or DisplayServer.get_name() == "headless":
		return
	var d := cam.global_position.distance_to(global_position)
	# titik uji digeser 3 petak ke depan kamera supaya yang di tepi layar tetap bergerak
	var tak_tampak := d > GERAK_HILANG or cam.is_position_behind(global_position + Vector3(0, 0.5, 0) - cam.global_basis.z * 3.0)
	if d < GERAK_JAUH and not tak_tampak:
		if anim_player.callback_mode_process != AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE:
			anim_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
			_tunda_gerak = 0.0
		return
	anim_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_tunda_gerak += delta
	if tak_tampak:
		_tunda_gerak = minf(_tunda_gerak, 0.2)
	elif _tunda_gerak >= 0.066:
		anim_player.advance(_tunda_gerak)
		_tunda_gerak = 0.0


func _process(delta: float) -> void:
	if anim_player != null:
		_hemat_gerak(delta)
	_t += delta
	_attack = maxf(0.0, _attack - delta)
	_hurt = maxf(0.0, _hurt - delta)
	if _dead > 0.0:
		_dead = minf(1.0, _dead + delta * 1.6)
		if not _anim_names.has("die"):  # tanpa klip mati: roboh ke samping
			rotation.z = lerpf(0.0, PI / 2.0, _dead)
			position.y = base_y - 0.15 * _dead
		return
	if orang != null:
		_gerak_orang(delta)
		return
	if anim_player != null and not _anim_names.is_empty():
		_drive_animation_player()
		return
	var amount := 1.0 if moving else 0.0
	var ph := _t * (9.0 if kind != "golem" and kind != "static" else 5.0)
	var swing := sin(ph) * 0.55 * amount
	var idle := sin(_t * 2.0) * 0.03
	var atk := 0.0
	if _attack > 0.0:
		atk = sin((1.0 - _attack / ATTACK_TIME) * PI)

	match kind:
		"static":
			# Model tanpa rangka (hasil gambar-ke-3D): badan utuh bergoyang, maju saat serang.
			_rot("body", 0.0, 0.0, sin(ph) * 0.05 * amount)
			if pivots.has("body"):
				(pivots["body"] as Node3D).position.y = absf(sin(ph)) * 0.06 * amount + sin(_t * 2.0) * 0.015
		"biped", "golem":
			_rot("leg_l", swing)
			_rot("leg_r", -swing)
			_rot("arm_l", -swing * 0.8 + idle)
			_rot("arm_r", swing * 0.8 - idle - atk * 2.2)
			_rot("head", 0.0, sin(_t * 1.1) * 0.05)
			_rot("body", 0.0, 0.0, sin(ph) * 0.03 * amount)
		"quad":
			_rot("leg_fl", swing)
			_rot("leg_br", swing)
			_rot("leg_fr", -swing)
			_rot("leg_bl", -swing)
			_rot("tail", 0.0, sin(_t * 5.0) * 0.4)
			_rot("head", -atk * 0.5 + idle)
		"snake":
			for i in 10:
				var n := "seg_%d" % i
				if pivots.has(n):
					_rot(n, 0.0, sin(_t * 4.0 - i * 0.7) * (0.35 + 0.3 * amount) + atk * 0.0)
		"bat":
			var flap := sin(_t * 14.0) * 0.9
			_rot("wing_l", 0.0, 0.0, flap)
			_rot("wing_r", 0.0, 0.0, -flap)
			position.y = base_y + sin(_t * 3.0) * 0.06
		"hopper":
			var hop := absf(sin(_t * 6.0)) * 0.12 * (1.0 if moving else 0.25)
			_rot("body", 0.0, 0.0, 0.0)
			_rot("leg_l", -hop * 3.0)
			_rot("leg_r", -hop * 3.0)
			position.y = base_y + hop
	var lunge := atk * 0.35  # serang: badan maju sedikit lalu kembali
	if pivots.has("body"):
		(pivots["body"] as Node3D).position.z = lunge
	if _hurt > 0.0:
		# Terkena: terhuyung ke belakang.
		var k := _hurt / HURT_TIME
		if pivots.has("body"):
			(pivots["body"] as Node3D).position.z -= sin(k * PI) * 0.15
			(pivots["body"] as Node3D).rotation.x = -sin(k * PI) * 0.25


func _drive_animation_player() -> void:
	_overlay_without_clips()
	if loop_action != "" and not moving and pose == "":
		_ensure_actions()
		if _actions != null and str(_actions.call("current")) == "":
			_actions.call("play", loop_action)
	var want := "idle"
	if _hurt > 0.0 and _anim_names.has("hurt"):
		want = "hurt"
	elif _attack > 0.0 and _anim_names.has("attack"):
		want = "attack"
	elif moving and _anim_names.has("walk"):
		want = "walk"
	if _anim_names.has(want) and anim_player.current_animation != _anim_names[want]:
		anim_player.play(_anim_names[want])
	# Jalan/lari: kecepatan klip mengikuti kecepatan gerak; selain itu kecepatan normal.
	if want == "walk" and move_speed > 0.0:
		anim_player.speed_scale = clampf(move_speed / WALK_REF, 0.6, MAX_CLIP_SPEED)
	else:
		anim_player.speed_scale = 1.0
	var run_k := clampf((move_speed - RUN_SPEED) / (WALK_REF), 0.0, 1.0) if want == "walk" else 0.0
	if run_k > 0.0 or _actions != null:
		_ensure_actions()
		if _actions != null:
			_actions.set("lean", run_k)


## Model berangka yang tidak punya klip serang/terkena (hewan Quaternius hanya idle dan jalan):
## badan utuh (pivot "body") maju saat menyerang dan terhuyung saat terkena.
func _overlay_without_clips() -> void:
	if not pivots.has("body"):
		return
	var b := pivots["body"] as Node3D
	var z := 0.0
	var rx := 0.0
	if not _anim_names.has("attack") and _attack > 0.0:
		z += sin((1.0 - _attack / ATTACK_TIME) * PI) * 0.35
	if not _anim_names.has("hurt") and _hurt > 0.0:
		var k := _hurt / HURT_TIME
		z -= sin(k * PI) * 0.15
		rx = -sin(k * PI) * 0.25
	b.position.z = z
	b.rotation.x = rx
