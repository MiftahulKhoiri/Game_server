extends Node3D
## Satu orang berangka: semua gerak dibuat dari putaran tulang (bernapas, menoleh, bicara, menunjuk, melambai, berjalan, berlari,
## melompat, bersepeda, menendang) dan berpindah halus. Remaja & guru dari assets/tokoh/, warga dari assets/dunia/model/.

const T := "res://games/education_smp/assets/tokoh/"
const J := "res://games/education_smp/assets/dunia/"
const TULANG := ["upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "spine_01", "spine_02", "spine_03", "neck_01", "head", "pelvis"]
# nama -> [skala badan, skala kepala]
const TOKOH := {"putra": [1.02, 0.97], "raka": [1.04, 0.97], "bima": [0.905, 1.03], "putri": [1.09, 0.96], "naya": [0.90, 1.04], "putri_kerudung": [0.88, 1.04], "guru_putra": [0.93, 1.0], "guru_putri": [0.92, 1.0]}

# warga yang kerudungnya dirapikan: badan dari assets/tokoh, tekstur dari assets/dunia/orang
const RAPI := ["ibu", "nenek", "bu_sayur", "bu_pasar"]

var nama := ""
var lihat: Node3D                 # yang ditatap bila dekat
var bicara := 0.0                 # sisa detik
var lambai := 0.0
var tunjuk := 0.0
var tendang := 0.0
var laju := 0.0                   # m/s: 0 diam, < 2,6 berjalan, selebihnya berlari
var arah := 0.0                   # hadap yang dituju (rad)
var udara := 0.0                  # 0 menapak .. 1 melayang (lompat)
var sepeda := false
var kayuh := 0.0                  # sudut engkol sepeda (rad)
var selalu := false               # pemain: selalu digerakkan penuh
var putar_sendiri := true         # false: hadap diatur pemilik
var kerangka: Skeleton3D
var rinci := 1.0                  # < 1: bentuk lebih sederhana (grafis Hemat)
var badan: MeshInstance3D
var bahan: StandardMaterial3D
var tinggi := 1.6
var _akar: Node3D
static var _shader_baju: Shader
var _warna: ShaderMaterial
var _i: Dictionary = {}
var _g: Dictionary = {}
var _r: Dictionary = {}
var _kini: Dictionary = {}
var _t := 0.0
var _langkah := 0.0
var _hitung := 0
var _lari := 0.0
var _gerak_w := 0.0
var _duduk := 0.0
var _y := 0.0
var _y_panggul := 0.0


static func ada(n: String) -> bool:
	return TOKOH.has(n) or ResourceLoader.exists(J + "model/orang_%s.res" % n)


func siapkan(n: String, arah_y: float) -> void:
	if not ada(n):
		push_warning("model tokoh tidak ada: %s (dipakai pemuda)" % n)
		n = "pemuda"
	nama = n
	var a: Node3D = (load(T + n + ".res" if TOKOH.has(n) or n in RAPI else J + "model/orang_%s.res" % n) as PackedScene).instantiate()
	_akar = a
	a.rotation.y = PI               # model menghadap +Z, dunia memakai -Z sebagai depan
	var sk: float = TOKOH[n][0] if TOKOH.has(n) else (0.90 if n.begins_with("anak") else 0.93)
	a.scale = Vector3.ONE * sk
	add_child(a)
	kerangka = a.find_children("*", "Skeleton3D", true, false)[0]
	badan = a.find_children("*", "MeshInstance3D", true, false)[0]
	tinggi = badan.mesh.get_aabb().end.y * sk
	bahan = StandardMaterial3D.new()
	bahan.albedo_texture = _tekstur(false)
	bahan.vertex_color_use_as_albedo = true
	bahan.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	bahan.alpha_scissor_threshold = 0.4
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.roughness = 0.78
	bahan.metallic_specular = 0.22
	badan.material_override = bahan
	badan.visibility_range_end = 75.0 if rinci >= 1.0 else 48.0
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
	if TOKOH.has(n) and _i.has("head"):
		kerangka.set_bone_pose_scale(_i.head, Vector3.ONE * float(TOKOH[n][1]))
	_y_panggul = kerangka.get_bone_global_rest(_i.pelvis).origin.y * sk
	arah = arah_y
	rotation.y = arah_y
	_t = float(hash(n + str(get_index())) % 1000) * 0.01
	_gerak(1.0)


func _tekstur(tajam: bool) -> Texture2D:
	return load((T + nama if TOKOH.has(nama) else J + "orang/" + nama) + ("" if tajam else "_k") + ".png")


## Warna atasan (hex) untuk remaja berseragam; "" = kemeja putih asli. Dasi, celana, rok, dan kerudung tidak berubah.
func warna_baju(hex: String) -> void:
	if hex == "" or not Color.html_is_valid(hex):
		_warna = null
		badan.material_override = bahan
		return
	if _warna == null:
		if _shader_baju == null:
			_shader_baju = Shader.new()
			_shader_baju.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D gambar : source_color, filter_linear_mipmap;
uniform vec3 baju : source_color = vec3(1.0);
void fragment() {
	vec4 c = texture(gambar, UV);
	float kain = step(0.5, UV.x) * step(UV.x, 0.8125) * step(UV.y, 0.625);
	kain *= smoothstep(0.18, 0.42, dot(c.rgb, vec3(0.3, 0.59, 0.11)));
	ALBEDO = c.rgb * COLOR.rgb * mix(vec3(1.0), baju * 1.2, kain);
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 0.78;
	SPECULAR = 0.22;
}"""
		_warna = ShaderMaterial.new()
		_warna.shader = _shader_baju
	_warna.set_shader_parameter("gambar", bahan.albedo_texture)
	_warna.set_shader_parameter("baju", Color(hex))
	badan.material_override = _warna


## Percakapan: pakai tekstur tajam.
func dari_dekat(v: bool) -> void:
	bahan.albedo_texture = _tekstur(v)
	badan.lod_bias = 2.0 if v else rinci
	if _warna != null:
		_warna.set_shader_parameter("gambar", bahan.albedo_texture)


func tulang_di(b: String) -> Vector3:
	return kerangka.global_transform * kerangka.get_bone_global_pose(_i[b]).origin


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
	# panjang langkah mengikuti laju supaya telapak kaki tidak tergelincir
	var lk := lerpf(1.30, 2.35, clampf((laju - 1.4) / 4.6, 0.0, 1.0))
	if laju > 0.1:
		_langkah = fmod(_langkah + dt * laju / lk * TAU, TAU)
	if selalu:
		_gerak(dt)
		return
	var k := get_viewport().get_camera_3d()
	var d := k.global_position.distance_to(global_position) if k != null else 0.0
	_hitung += 1
	if d > 70.0 or (d > 25.0 and _hitung % 3 != 0):
		return
	_gerak(dt * (3.0 if d > 25.0 else 1.0))


func _gerak(dt: float) -> void:
	var w := 1.0 - exp(-dt * 14.0)
	_lari = lerpf(_lari, clampf((laju - 2.4) / 2.2, 0.0, 1.0), 1.0 - exp(-dt * 7.0))
	_gerak_w = lerpf(_gerak_w, clampf(laju / 0.9, 0.0, 1.0), 1.0 - exp(-dt * 9.0))
	_duduk = lerpf(_duduk, 1.0 if sepeda else 0.0, 1.0 - exp(-dt * 10.0))
	var tuju := arah
	var toleh := sin(_t * 0.37) * 0.30 * (1.0 - _gerak_w)
	var tunduk := 0.0
	if lihat != null and is_instance_valid(lihat) and laju < 0.1:
		var o := lihat.global_position - global_position
		if o.length() < 9.0:
			var a := atan2(-o.x, -o.z)
			var beda := wrapf(a - rotation.y, -PI, PI)
			if bicara > 0.0 or (absf(beda) > 1.2 and o.length() < 4.0):
				tuju = a
			toleh = clampf(beda, -0.9, 0.9)
	if putar_sendiri:
		rotation.y = lerp_angle(rotation.y, tuju, 1.0 - exp(-dt * 5.0))
	var n := sin(_t * 1.6)
	# lengan turun dari sikap A ke samping badan
	var kl := Vector3(-0.04, 0, -0.70)
	var kr := Vector3(-0.04, 0, 0.70)
	var sl := Vector3(-0.22 - n * 0.02, 0, 0)
	var sr := sl
	var f := sin(_langkah)
	var cs := cos(_langkah)
	var g := _gerak_w
	var am := lerpf(0.44, 0.82, _lari) * g
	var pl := -f * am - 0.12 * _lari * g
	var pr := f * am - 0.12 * _lari * g
	# lutut menekuk saat kaki diayun ke depan
	var ll := (maxf(0.0, cs) * lerpf(0.85, 1.55, _lari) + lerpf(0.06, 0.22, _lari)) * g
	var lr := (maxf(0.0, -cs) * lerpf(0.85, 1.55, _lari) + lerpf(0.06, 0.22, _lari)) * g
	var tl := (-0.25 * maxf(0.0, -f) + 0.35 * maxf(0.0, f) * maxf(0.0, cs)) * g
	var tr := (-0.25 * maxf(0.0, f) + 0.35 * maxf(0.0, -f) * maxf(0.0, -cs)) * g
	kl.x += f * am * 0.85
	kr.x -= f * am * 0.85
	sl.x = lerpf(sl.x, lerpf(-0.38 - 0.18 * f, -1.40, _lari), g)
	sr.x = lerpf(sr.x, lerpf(-0.38 + 0.18 * f, -1.40, _lari), g)
	sl.y = -0.75 * _lari * g
	sr.y = 0.75 * _lari * g
	var condong := lerpf(0.01 * n, lerpf(0.035, 0.17, _lari), g)
	var naik := (absf(cs) - 0.6) * lerpf(0.018, 0.055, _lari) * g
	var pinggul := f * 0.10 * g
	if bicara > 0.0:
		var a := sin(_t * 2.6)
		var b := sin(_t * 1.7 + 1.0)
		kr = Vector3(-0.32 - 0.12 * a, 0, 0.46)
		sr = Vector3(-1.05 - 0.28 * b, 0.35 * a, 0)
		if sin(_t * 0.6) > 0.2:
			kl = Vector3(-0.28 - 0.1 * b, 0, -0.48)
			sl = Vector3(-0.95 + 0.25 * a, -0.3 * b, 0)
		tunduk = sin(_t * 3.1) * 0.05
	if tunjuk > 0.0:
		kr = Vector3(-0.75, 0, -0.35)
		sr = Vector3(-0.25, 0, 0)
	if lambai > 0.0:
		kr = Vector3(-0.25, 0, -1.75)
		sr = Vector3(0, 0, -0.65 + sin(_t * 9.0) * 0.35)
	if tendang > 0.0:
		var q := sin((0.5 - tendang) * TAU)
		pr = -q * 1.1
		lr = maxf(0.0, -q) * 1.2
	if udara > 0.01:      # melompat: lutut terangkat, lengan membuka
		pl = lerpf(pl, -0.75, udara)
		ll = lerpf(ll, 1.05, udara)
		pr = lerpf(pr, -0.10, udara)
		lr = lerpf(lr, 0.75, udara)
		kl = kl.lerp(Vector3(-0.45, 0, -0.12), udara)
		kr = kr.lerp(Vector3(-0.45, 0, 0.12), udara)
		sl.x = lerpf(sl.x, -0.8, udara)
		sr.x = lerpf(sr.x, -0.8, udara)
	if _duduk > 0.01:     # bersepeda: kaki mengikuti engkol (letak dihitung dari segitiga paha-betis)
		var a := _kaki(kayuh)
		var b := _kaki(kayuh + PI)
		pl = lerpf(pl, a.x, _duduk)
		ll = lerpf(ll, a.y, _duduk)
		pr = lerpf(pr, b.x, _duduk)
		lr = lerpf(lr, b.y, _duduk)
		tl = lerpf(tl, -(a.x + a.y) * 0.9, _duduk)
		tr = lerpf(tr, -(b.x + b.y) * 0.9, _duduk)
		condong = lerpf(condong, 0.34, _duduk)
		kl = kl.lerp(Vector3(-1.02, 0, -0.42), _duduk)
		kr = kr.lerp(Vector3(-1.02, 0, 0.42), _duduk)
		sl = sl.lerp(Vector3(-0.38, 0, 0), _duduk)
		sr = sr.lerp(Vector3(-0.38, 0, 0), _duduk)
		pinggul *= 1.0 - _duduk
		naik *= 1.0 - _duduk
	_putar("upperarm_l", kl.x, kl.y, kl.z, w)
	_putar("upperarm_r", kr.x, kr.y, kr.z, w)
	_putar("lowerarm_l", sl.x, sl.y, sl.z, w)
	_putar("lowerarm_r", sr.x, sr.y, sr.z, w)
	# sikap A: kaki dirapatkan sedikit
	_putar("thigh_l", pl, 0, -0.055, w)
	_putar("thigh_r", pr, 0, 0.055, w)
	_putar("calf_l", ll, 0, 0, w)
	_putar("calf_r", lr, 0, 0, w)
	_putar("foot_l", tl, 0, 0, w)
	_putar("foot_r", tr, 0, 0, w)
	_putar("pelvis", 0, pinggul, 0, w)
	_putar("spine_01", 0, -pinggul * 0.8, sin(_t * 0.45) * 0.03 * (1.0 - g), w)
	_putar("spine_02", condong + n * 0.008, 0, 0, w)
	_putar("spine_03", -n * 0.012, toleh * 0.2 - pinggul * 0.8, 0, w)
	_putar("neck_01", tunduk * 0.5, toleh * 0.35, 0, w)
	_putar("head", tunduk * 0.5 - condong * 0.8, toleh * 0.45 + pinggul * 0.5, sin(_t * 0.8) * 0.03, w)
	_y = lerpf(_y, naik, w)
	kerangka.position.y = _y


## Paha dan betis (rad) untuk pedal pada sudut engkol; ukuran relatif terhadap tinggi tokoh 1,6 m.
func _kaki(a: float) -> Vector2:
	var pd := Vector2(0.10 + cos(a) * 0.15, -0.66 + sin(a) * 0.15)      # (depan, atas) dari panggul, dalam m
	var p1 := 0.40
	var p2 := 0.41
	var d := clampf(pd.length(), 0.2, p1 + p2 - 0.01)
	var lt := acos(clampf((p1 * p1 + p2 * p2 - d * d) / (2.0 * p1 * p2), -1.0, 1.0))
	var pg := acos(clampf((p1 * p1 + d * d - p2 * p2) / (2.0 * p1 * d), -1.0, 1.0))
	var ke := atan2(pd.x, -pd.y)
	return Vector2(-(ke + pg), PI - lt)
