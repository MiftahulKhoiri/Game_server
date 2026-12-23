extends Node3D
## Satu warga berangka: gerak dibuat dari putaran tulang (bernapas, menoleh, berbicara, menunjuk, melambai, berjalan,
## berlari, menendang). Badan dari assets/model/orang_<nama>.res, satu tekstur per orang.

const J := "res://games/juragan_cargo/assets/"
const TULANG := ["upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "spine_01", "spine_02", "spine_03", "neck_01", "head", "pelvis"]

var nama := ""
var lihat: Node3D                 # yang ditatap bila dekat
var bicara := 0.0                 # sisa detik
var lambai := 0.0
var tunjuk := 0.0
var tendang := 0.0
var laju := 0.0                   # m/s: 0 diam, < 2 berjalan, selebihnya berlari
var arah := 0.0                   # hadap yang dituju (rad)
var kerangka: Skeleton3D
var rinci := 1.0                  # < 1: bentuk lebih sederhana di kejauhan (grafis Hemat)
var badan: MeshInstance3D
var bahan: StandardMaterial3D
var _i: Dictionary = {}           # tulang -> indeks
var _g: Dictionary = {}           # tulang -> putaran global diam
var _r: Dictionary = {}           # tulang -> putaran lokal diam
var _kini: Dictionary = {}        # tulang -> Quaternion yang sedang dipakai
var _t := 0.0
var _langkah := 0.0
var _hitung := 0


func siapkan(n: String, arah_y: float) -> void:
	nama = n
	var a: Node3D = (load(J + "model/orang_%s.res" % n) as PackedScene).instantiate()
	a.rotation.y = PI               # model menghadap +Z, dunia memakai -Z sebagai depan
	a.scale = Vector3.ONE * (0.87 if n.begins_with("anak") else 0.93)
	add_child(a)
	kerangka = a.find_children("*", "Skeleton3D", true, false)[0]
	badan = a.find_children("*", "MeshInstance3D", true, false)[0]
	bahan = StandardMaterial3D.new()
	bahan.albedo_texture = load(J + "orang/%s_k.png" % n)
	bahan.vertex_color_use_as_albedo = true
	bahan.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	bahan.alpha_scissor_threshold = 0.4
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.roughness = 0.72
	bahan.metallic_specular = 0.28
	badan.material_override = bahan
	badan.visibility_range_end = 75.0 if rinci >= 1.0 else 55.0
	badan.lod_bias = rinci
	badan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for b in TULANG:
		var i := kerangka.find_bone(b)
		if i < 0:
			continue
		_i[b] = i
		_g[b] = kerangka.get_bone_global_rest(i).basis.get_rotation_quaternion()
		_r[b] = kerangka.get_bone_rest(i).basis.get_rotation_quaternion()
		_kini[b] = Quaternion.IDENTITY
	arah = arah_y
	rotation.y = arah_y
	_t = float(hash(n + str(get_index())) % 1000) * 0.01
	_gerak(1.0)


## Percakapan: pakai tekstur tajam.
func dari_dekat(v: bool) -> void:
	bahan.albedo_texture = load(J + "orang/%s%s.png" % [nama, "" if v else "_k"])
	badan.lod_bias = 2.0 if v else rinci


func _putar(b: String, x: float, y := 0.0, z := 0.0, w := 1.0) -> void:
	if not _i.has(b):
		return
	var q := Quaternion.from_euler(Vector3(x, y, z))
	_kini[b] = (_kini[b] as Quaternion).slerp(q, w)
	var g: Quaternion = _g[b]
	kerangka.set_bone_pose_rotation(_i[b], _r[b] * (g.inverse() * _kini[b] * g))


func _process(dt: float) -> void:
	_t += dt
	bicara = maxf(0.0, bicara - dt)
	lambai = maxf(0.0, lambai - dt)
	tunjuk = maxf(0.0, tunjuk - dt)
	tendang = maxf(0.0, tendang - dt)
	_langkah += dt * (laju * 2.6 + (2.0 if laju > 0.1 else 0.0))
	var k := get_viewport().get_camera_3d()
	var d := k.global_position.distance_to(global_position) if k != null else 0.0
	_hitung += 1
	if d > 70.0 or (d > 25.0 and _hitung % 3 != 0):
		return
	_gerak(dt * (3.0 if d > 25.0 else 1.0))


func _gerak(dt: float) -> void:
	var w := 1.0 - exp(-dt * 8.0)
	var tuju := arah
	var toleh := sin(_t * 0.37) * 0.35 if laju < 0.1 else 0.0
	var tunduk := 0.0
	if lihat != null and is_instance_valid(lihat) and laju < 0.1:
		var o := lihat.global_position - global_position
		if o.length() < 22.0:
			var a := atan2(-o.x, -o.z)
			var beda := wrapf(a - rotation.y, -PI, PI)
			if absf(beda) > 0.9 or bicara > 0.0:
				tuju = a
			toleh = clampf(beda, -0.9, 0.9)
	rotation.y = lerp_angle(rotation.y, tuju, 1.0 - exp(-dt * 4.0))
	var n := sin(_t * 1.6)
	# lengan turun dari sikap A ke samping badan
	var kl := Vector3(-0.06, 0, -0.60)
	var kr := Vector3(-0.06, 0, 0.60)
	var sl := Vector3(-0.22 - n * 0.02, 0, 0)
	var sr := sl
	var pl := 0.0
	var pr := 0.0
	var ll := 0.0
	var lr := 0.0
	var condong := 0.0
	var naik := 0.0
	if laju > 0.1:
		var lari := laju > 2.0
		var f := sin(_langkah)
		var am := 0.75 if lari else 0.42
		pl = -f * am
		pr = f * am
		ll = maxf(0.0, cos(_langkah)) * (1.35 if lari else 0.65) + 0.05
		lr = maxf(0.0, -cos(_langkah)) * (1.35 if lari else 0.65) + 0.05
		kl.x = f * am * 0.8
		kr.x = -f * am * 0.8
		sl.x = -1.35 if lari else -0.35
		sr.x = sl.x
		condong = 0.14 if lari else 0.03
		naik = absf(sin(_langkah)) * (0.05 if lari else 0.02)
	else:      # berdiri santai: berat badan berpindah pelan
		var g := sin(_t * 0.45) * 0.03
		condong = 0.01 * n
		_putar("spine_01", 0, 0, g, w)
	if bicara > 0.0:
		var a := sin(_t * 2.6)
		var b := sin(_t * 1.7 + 1.0)
		kr = Vector3(-0.35 - 0.12 * a, 0, 0.42)
		sr = Vector3(-1.05 - 0.28 * b, 0.35 * a, 0)
		if sin(_t * 0.6) > 0.2:
			kl = Vector3(-0.30 - 0.1 * b, 0, -0.45)
			sl = Vector3(-0.95 + 0.25 * a, -0.3 * b, 0)
		tunduk = sin(_t * 3.1) * 0.05
	if tunjuk > 0.0:            # menunjuk barang di samping
		kr = Vector3(-0.75, 0, -0.35)
		sr = Vector3(-0.25, 0, 0)
	if lambai > 0.0:
		kr = Vector3(-0.25, 0, -1.75)
		sr = Vector3(0, 0, -0.65 + sin(_t * 9.0) * 0.35)
	if tendang > 0.0:
		var f := sin((0.5 - tendang) * TAU)
		pr = -f * 1.1
		lr = maxf(0.0, -f) * 1.2
	_putar("upperarm_l", kl.x, kl.y, kl.z, w)
	_putar("upperarm_r", kr.x, kr.y, kr.z, w)
	_putar("lowerarm_l", sl.x, sl.y, sl.z, w)
	_putar("lowerarm_r", sr.x, sr.y, sr.z, w)
	_putar("thigh_l", pl, 0, 0, w)
	_putar("thigh_r", pr, 0, 0, w)
	_putar("calf_l", ll, 0, 0, w)
	_putar("calf_r", lr, 0, 0, w)
	_putar("spine_02", condong + n * 0.008, 0, 0, w)
	_putar("spine_03", -n * 0.012, toleh * 0.2, 0, w)
	_putar("neck_01", tunduk * 0.5, toleh * 0.35, 0, w)
	_putar("head", tunduk * 0.5 - condong * 0.8, toleh * 0.45, sin(_t * 0.8) * 0.03, w)
	kerangka.position.y = naik
