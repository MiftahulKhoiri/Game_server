extends SkeletonModifier3D
## Lapisan gerak manusia (3.0): aksi sekali jalan (serang, tangkis, tendang, bicara, ambil, ...) dibaurkan di atas klip dasar
## AnimationPlayer (diam/jalan/lari/duduk), jubah & rambut panjang berayun, kedip, dan gerak bibir. Antarmuka sama dengan
## hero_actions.gd: play / stop / current / pose / lean.

const Orang = preload("res://games/the_last_dragon_2/scripts/visual/orang.gd")

## nama aksi -> per gaya senjata [klip, lama (dt), lengkung waktu [[detik aksi, detik klip], ...]]; "" = semua gaya.
## Titik lengkung menempatkan saat pukulan klip tepat pada `hits` di world3d.gd.
const ACTIONS := {
	"tinju": {"": ["tinju", 0.85, [[0, 0.03], [0.14, 0.14], [0.46, 0.77], [0.85, 1.25]]]},
	"tebas": {"": ["tebas", 1.0, [[0, 0.02], [0.27, 0.22], [0.6, 0.77], [1.0, 1.35]]],
		"kapak": ["putar_tombak", 1.05, [[0, 0.0], [0.3, 0.37], [0.68, 0.72], [1.05, 1.1]]], "tombak": ["putar_tombak", 0.95, [[0, 0.0], [0.3, 0.37], [0.95, 1.1]]]},
	"tusuk": {"": ["tusuk_satu", 0.72, [[0, 0.0], [0.27, 0.24], [0.72, 0.95]]], "tombak": ["tusuk", 0.66, [[0, 0.0], [0.27, 0.22], [0.66, 0.9]]], "kapak": ["tusuk", 0.7, [[0, 0.0], [0.27, 0.22], [0.7, 0.9]]]},
	"hantam": {"": ["tebas_cepat", 0.95, [[0, 0.0], [0.42, 0.21], [0.95, 1.0]]], "kapak": ["hantam", 1.05, [[0, 0.0], [0.42, 0.52], [1.05, 1.13]]], "tombak": ["hantam", 1.0, [[0, 0.0], [0.42, 0.52], [1.0, 1.13]]]},
	"bidik": {"": ["bidik", 0.95, [[0, 0.20], [0.10, 0.55], [0.22, 0.84], [0.95, 1.38]]]},
	"rapal": {"": ["rapal_tongkat", 0.85, [[0, 0.0], [0.33, 0.20], [0.85, 0.75]]]},
	"rapal_angkat": {"": ["rapal_angkat", 1.4, []]},
	"tendang": {"": ["tendang", 0.62, [[0, 0.02], [0.15, 0.22], [0.62, 0.7]]]},
	"tendang2": {"": ["tendang", 1.05, [[0, 0.02], [0.14, 0.22], [0.40, 0.52], [0.46, 0.05], [0.62, 0.24], [1.05, 0.7]]]},
	"lompat": {"": ["lompat", 0.85, [[0, 0.10], [0.2, 0.36], [0.85, 1.0]]]},
	"ambil": {"": ["ambil", 0.95, []]},
	"bicara": {"": ["bicara", 2.6, []]},
	"palu": {"": ["palu", 0.95, []]},
	"cangkul": {"": ["tebang", 1.15, []]},
	"tangkis": {"": ["tangkis", 1.3, []], "perisai": ["tangkis_perisai", 1.6, []]},
	"hantam_perisai": {"": ["hantam_perisai", 0.8, []]},
	"menang": {"": ["menang", 1.67, []]},
	"minum": {"": ["minum", 1.33, []]},
	"kena": {"": ["kena", 0.34, []]},
}
const POSES := {"duduk": "duduk", "tidur": "tidur"}
## Tulang bagian atas: aksi saat berjalan hanya menggerakkan bagian ini, kaki tetap melangkah.
const KAKI := ["hips", "upperleg.l", "upperleg.r", "lowerleg.l", "lowerleg.r", "foot.l", "foot.r", "toes.l", "toes.r"]

var pose := ""
var lean := 0.0
var gaya := ""
var perisai := false
## Laju gerak (petak/dt) dan apakah sedang berjalan; diisi model_rig.
var laju := 0.0
var jalan := false
var berjubah := false
var siaga := false
var _klip_pegang := ""
var _pegang := 1.0
var _trek_pegang: Array = []
var berambut := false

var _name := ""
var _klip := ""
var _t := 0.0
var _dur := 1.0
var _peta: Array = []
var _trek: Array = []      # [indeks tulang, indeks trek, kaki?]
var _anim: Animation = null
var _bobot := 0.0
var _sudut := 0.0
var _sudut_v := 0.0
var _miring := 0.0
var _arah0 := 0.0
var _waktu := 0.0
var _induk: Node3D = null

static var _simpan_trek: Dictionary = {}


func atur(g: String, ada_perisai: bool, resep: Dictionary) -> void:
	gaya = g
	perisai = ada_perisai
	berjubah = (resep.get("busana", []) as Array).any(func(x: Array) -> bool: return x[0] in ["jubah", "sayap_malaikat", "sayap_naga"])
	_klip_pegang = ""
	_trek_pegang = []
	for x: Array in resep.get("busana", []):
		var nm := str(x[0])
		if nm.begins_with("tongkat") or nm.begins_with("tombak"):
			_klip_pegang = "pegang_tongkat"
		elif nm in ["kapak_besar", "palu_perang", "pedang_dua_tangan"]:
			_klip_pegang = "pegang_pundak"
	berambut = str(resep.get("rambut", "")) in ["panjang", "kepang", "kuncir"]
	_segarkan()


func _segarkan() -> void:
	active = _klip_pegang != "" or _name != "" or berjubah or berambut or _bobot > 0.0


func play(action: String) -> bool:
	if not ACTIONS.has(action):
		return false
	var a: Dictionary = ACTIONS[action]
	var k := gaya
	if action == "tangkis" and perisai:
		k = "perisai"
	var isi: Array = a.get(k, a[""])
	_name = action
	_klip = isi[0]
	_dur = float(isi[1])
	_peta = isi[2]
	_t = 0.0
	_anim = Orang.gerak().get_animation(_klip)
	_trek = _trek_klip(_klip)
	active = true
	return true


func _trek_klip(k: String) -> Array:
	if not _simpan_trek.has(k):
		var sk := get_parent() as Skeleton3D      # juga sebelum masuk pohon adegan
		var l := []
		for i in _anim.get_track_count():
			var b := str(_anim.track_get_path(i).get_concatenated_subnames())
			var bi := sk.find_bone(b)
			if bi >= 0:
				l.append([bi, i, b in KAKI, _anim.track_get_type(i) == Animation.TYPE_POSITION_3D])
		_simpan_trek[k] = l
	return _simpan_trek[k]


func stop() -> void:
	_name = ""
	_bobot = 0.0
	_segarkan()


func current() -> String:
	return _name


func _process(delta: float) -> void:
	_waktu += delta
	if _name != "":
		_t += delta
		_bobot = minf(1.0, _bobot + delta / 0.07)
		if _t >= _dur - 0.14:
			_bobot = clampf((_dur - _t) / 0.14, 0.0, 1.0)
		if _t >= _dur:
			stop()
	if (berjubah or berambut) and is_inside_tree():
		if _induk == null:
			_induk = get_skeleton().get_parent().get_parent() as Node3D if get_skeleton() != null else null
		var ay := _induk.global_rotation.y if _induk != null else 0.0
		var putar := wrapf(ay - _arah0, -PI, PI) / maxf(delta, 0.001)
		_arah0 = ay
		var tuju := clampf(laju * 0.20, 0.0, 0.85) if jalan else 0.0
		_sudut_v += ((tuju - _sudut) * 42.0 - _sudut_v * 8.5) * delta
		_sudut = clampf(_sudut + _sudut_v * delta, -0.15, 1.1)
		_miring = lerpf(_miring, clampf(putar * 0.05, -0.35, 0.35), minf(1.0, delta * 5.0))


func _waktu_klip() -> float:
	if _peta.is_empty():
		return clampf(_t / _dur, 0.0, 1.0) * _anim.length
	for i in range(1, _peta.size()):
		if _t <= float(_peta[i][0]):
			var a: Array = _peta[i - 1]
			var b: Array = _peta[i]
			return lerpf(float(a[1]), float(b[1]), (_t - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0])))
	return float(_peta[_peta.size() - 1][1])


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	if _name != "" and _anim != null and _bobot > 0.0:
		var tk := _waktu_klip()
		for x: Array in _trek:
			if x[2] and (jalan or pose != ""):
				continue
			var bi: int = x[0]
			if x[3]:
				sk.set_bone_pose_position(bi, sk.get_bone_pose_position(bi).lerp(_anim.position_track_interpolate(x[1], tk) * sk.motion_scale, _bobot))
			else:
				sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(_anim.rotation_track_interpolate(x[1], tk), _bobot))
	# senjata panjang dipegang tegak di sisi (tongkat, tombak) atau dipanggul (kapak) selama tidak bertarung
	_pegang = move_toward(_pegang, 1.0 if _klip_pegang != "" and _name == "" and pose == "" and not siaga else 0.0, 0.07)
	if _pegang > 0.01 and _klip_pegang != "":
		var ak := Orang.gerak().get_animation(_klip_pegang)
		if _trek_pegang.is_empty():
			for i in ak.get_track_count():
				var nb := str(ak.track_get_path(i).get_concatenated_subnames())
				if nb in ["clavicle.r", "upperarm.r", "lowerarm.r", "hand.r", "index1.r", "index2.r", "mid1.r", "mid2.r", "thumb1.r", "thumb2.r"]:
					_trek_pegang.append([sk.find_bone(nb), i])
		var bw := smoothstep(0.0, 1.0, _pegang)
		for x: Array in _trek_pegang:
			sk.set_bone_pose_rotation(x[0], sk.get_bone_pose_rotation(x[0]).slerp(ak.rotation_track_interpolate(x[1], 0.0), bw * (0.9 if jalan else 1.0)))
	if berjubah:
		_gantung(sk, "jubah", ["l", "m", "r"], "chest", 1.0)
	if berambut:
		_gantung(sk, "rambut", [""], "head", 0.55)


## Rantai jubah/rambut: selalu jatuh ke bawah menurut gravitasi, terdorong ke belakang saat bergerak, melambai pelan.
func _gantung(sk: Skeleton3D, awal: String, lajur: Array, induk: String, k: float) -> void:
	var gi := sk.get_bone_global_pose(sk.find_bone(induk)).basis.orthonormalized().get_rotation_quaternion()
	var maju := gi * Vector3(0, 0, 1)
	var yaw := Quaternion(Vector3.UP, atan2(maju.x, maju.z))
	for li in lajur.size():
		var par := gi
		for r in range(1, 4):
			var bi := sk.find_bone("%s%d%s" % [awal, r, ("." + str(lajur[li])) if str(lajur[li]) != "" else ""])
			if bi < 0:
				return
			var fr := float(r - 1) / 2.0
			var angin := sin(_waktu * (1.5 + 2.6 * minf(laju, 3.0) * float(jalan)) - r * 0.9 + li * 0.7) * (0.025 + 0.07 * clampf(_sudut, 0.0, 1.0)) * k
			var a := (_sudut * (0.55 + 0.45 * fr) + 0.10 * (1.0 if awal == "jubah" else 0.0) + angin) * k
			var dasar := sk.get_bone_global_rest(bi).basis.get_rotation_quaternion()   # jubah: lurus ke bawah; pita Ametis: miring ke luar
			var tuju := yaw * Quaternion(Vector3(1, 0, 0), a) * Quaternion(Vector3(0, 0, 1), _miring * (0.4 + 0.6 * fr)) * dasar
			sk.set_bone_pose_rotation(bi, par.inverse() * tuju)
			par = tuju
