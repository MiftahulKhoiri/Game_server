extends Node
## Suara: mesin tiga lapis mengikuti RPM, ban, selip, hujan, alam, klakson, dan efek sekali bunyi.

const J := "res://games/juragan_cargo/assets/suara/"
const DASAR := {"mesin_rendah": 850.0, "mesin_sedang": 2000.0, "mesin_tinggi": 3600.0}

var kendaraan: RigidBody3D
var suasana: Node3D
var vol := 0.8
var vol_mesin := 0.8
var di_kabin := false
var klakson := false
var latar := ""                 # suara khas peta: ombak (pantai) atau ramai (kota)
var kuat_latar := 0.0
var _p: Dictionary = {}
var _efek: Array[AudioStreamPlayer] = []


func _ready() -> void:
	add_to_group("jc_suara")
	for n in ["mesin_rendah", "mesin_sedang", "mesin_tinggi", "ban_jalan", "ban_selip", "hujan", "angin", "siang", "malam", "klakson", "ombak", "ramai"]:
		var a := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load(J + n + ".ogg").duplicate()
		s.loop = true
		if n == "klakson":
			s.loop_offset = 0.1
		a.stream = s
		a.volume_db = -80.0
		add_child(a)
		_p[n] = a
	for i in 4:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_efek.append(a)


func sekali(n: String, v := 1.0, nada := 1.0) -> void:
	if vol <= 0.01:
		return
	for a in _efek:
		if not a.playing:
			a.stream = load(J + n + ".ogg")
			a.volume_db = linear_to_db(clampf(v * vol, 0.0001, 1.0))
			a.pitch_scale = nada
			a.play()
			return


func _atur(n: String, v: float, nada := 1.0) -> void:
	var a: AudioStreamPlayer = _p[n]
	v = clampf(v * vol, 0.0, 1.0)
	if v < 0.004:
		if a.playing:
			a.stop()
		return
	a.volume_db = linear_to_db(v)
	a.pitch_scale = clampf(nada, 0.3, 3.0)
	if not a.playing:
		a.play()


func _process(_dt: float) -> void:
	var k := kendaraan
	if k == null or not is_instance_valid(k) or k.data.is_empty():
		for n in ["mesin_rendah", "mesin_sedang", "mesin_tinggi", "ban_jalan", "ban_selip", "klakson", "angin"]:
			_atur(n, 0.0)
	else:
		var hidup: bool = k.mesin_hidup and k.bensin > 0.0 and k.rpm > 200.0
		var r: float = k.rpm
		var beban := 0.35 + 0.65 * maxf(k.gas, k.rem if k.gigi < 0 else 0.0)
		var m := (vol_mesin * (0.55 if di_kabin else 0.8)) if hidup else 0.0
		_atur("mesin_rendah", m * clampf(1.0 - (r - 1000.0) / 1100.0, 0.0, 1.0) * lerpf(0.6, 0.9, beban), r / 850.0)
		_atur("mesin_sedang", m * clampf((r - 950.0) / 900.0, 0.0, 1.0) * clampf(1.0 - (r - 2500.0) / 1200.0, 0.0, 1.0) * lerpf(0.5, 0.95, beban), r / 2000.0)
		_atur("mesin_tinggi", m * clampf((r - 2400.0) / 1200.0, 0.0, 1.0) * lerpf(0.45, 0.9, beban), r / 3600.0)
		var v: float = absf(k.laju)
		var kasar := 1.0 if k.permukaan == "aspal" else 1.7
		_atur("ban_jalan", clampf(v / 26.0, 0.0, 1.0) * 0.42 * kasar if k.di_tanah > 0 else 0.0, 0.7 + v / 40.0)
		_atur("ban_selip", clampf((k.selip - 0.12) * 1.3, 0.0, 0.55) if k.di_tanah > 1 and v > 2.0 else 0.0, 0.9 if k.permukaan == "aspal" else 0.55)
		_atur("angin", clampf((v - 12.0) / 30.0, 0.0, 0.4))
		_atur("klakson", 0.75 if klakson else 0.0, 1.15 if k.data.id == "tupai" else (0.82 if k.data.id == "kerbau" else 1.0))
	if suasana != null and is_instance_valid(suasana):
		var h: float = suasana.hujan
		_atur("hujan", h * (0.45 if di_kabin else 0.6))
		_atur("siang", (0.0 if suasana.malam else 0.30) * (1.0 - h))
		_atur("malam", (0.30 if suasana.malam else 0.0) * (1.0 - h))
		for n in ["ombak", "ramai"]:
			_atur(n, kuat_latar * (1.0 - h * 0.5) if n == latar else 0.0)
	else:
		for n in ["hujan", "siang", "malam", "ombak", "ramai"]:
			_atur(n, 0.0)


func diam() -> void:
	kendaraan = null
	suasana = null
	klakson = false
	latar = ""
	for n in _p:
		_p[n].stop()
