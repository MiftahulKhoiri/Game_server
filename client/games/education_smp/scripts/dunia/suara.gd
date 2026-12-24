extends Node
## Suara lingkungan: siang/malam, ombak (dekat laut) atau keramaian kota, hujan, hewan, langkah kaki, dan rantai sepeda.

const S := "res://games/education_smp/assets/dunia/suara/"

var suasana: Node3D
var latar := ""
var kuat_latar := 0.0
var vol := 0.8
var _p: Dictionary = {}
var _efek: Array[AudioStreamPlayer] = []
var _kaki: AudioStreamWAV


func _ready() -> void:
	for n in ["siang", "malam", "hujan", "ombak", "ramai", "angin"]:
		var a := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load(S + n + ".ogg").duplicate()
		s.loop = true
		a.stream = s
		a.volume_db = -80.0
		add_child(a)
		_p[n] = a
	for i in 4:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_efek.append(a)
	_kaki = _buat_kaki()


## Bunyi telapak kaki: derau pendek yang meluruh (dibuat sendiri).
func _buat_kaki() -> AudioStreamWAV:
	var n := 1800
	var d := PackedByteArray()
	d.resize(n * 2)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var l := 0.0
	for i in n:
		l = lerpf(l, r.randf_range(-1, 1), 0.22)
		d.encode_s16(i * 2, int(clampf(l * exp(-i / 260.0) * minf(i / 30.0, 1.0) * 2.2, -1, 1) * 22000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = d
	return w


func _main(s: AudioStream, v: float, nada: float) -> void:
	if vol <= 0.01 or v < 0.01:
		return
	for a in _efek:
		if not a.playing:
			a.stream = s
			a.volume_db = linear_to_db(clampf(v * vol, 0.0001, 1.0))
			a.pitch_scale = nada
			a.play()
			return


func langkah(lari: bool) -> void:
	_main(_kaki, 0.22 if lari else 0.12, randf_range(0.85, 1.15))


func di(n: String, jarak: float, v := 0.5) -> void:
	if ResourceLoader.exists(S + n + ".ogg"):
		_main(load(S + n + ".ogg"), v * clampf(1.0 - jarak / 60.0, 0.0, 1.0), randf_range(0.93, 1.07))


func _atur(n: String, v: float, nada := 1.0) -> void:
	var a: AudioStreamPlayer = _p[n]
	v = clampf(v * vol, 0.0, 1.0)
	if v < 0.004:
		if a.playing:
			a.stop()
		return
	a.volume_db = linear_to_db(v)
	a.pitch_scale = nada
	if not a.playing:
		a.play()


func perbarui(laju_sepeda: float) -> void:
	if suasana == null:
		return
	var h: float = suasana.hujan
	_atur("hujan", h * 0.6)
	_atur("siang", (0.0 if suasana.malam else 0.32) * (1.0 - h))
	_atur("malam", (0.30 if suasana.malam else 0.0) * (1.0 - h))
	_atur("angin", clampf((laju_sepeda - 4.0) / 16.0, 0.0, 0.25))
	for n in ["ombak", "ramai"]:
		_atur(n, kuat_latar * (1.0 - h * 0.5) if n == latar else 0.0)


func diam() -> void:
	for n in _p:
		_p[n].stop()
	for a in _efek:
		a.stop()
