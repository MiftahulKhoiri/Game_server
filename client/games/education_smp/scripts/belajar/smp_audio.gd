extends Node
## Audio Petualangan Hidup SMP yang DIBUAT DENGAN KODE (tanpa berkas suara, tanpa masalah lisensi).
## Musik santai ala lo-fi ciptaan sendiri: akor piano listrik lembut, bas, ketukan pelan, melodi kalimba.
## Satu lagu per suasana (judul, desa, pantai, kota); bisa juga dikunci ke satu lagu di Setelan.
## Lagu dibangun di utas latar (WorkerThreadPool) supaya permainan tidak tersendat.
##
## Musik diulang dengan memutar ulang saat selesai, BUKAN loop bawaan AudioStreamWAV: di Samsung A18
## (Mali-G57, Android 16) loop WAV buatan kode pernah membuat aplikasi crash tepat di titik ulang.

const RATE := 22050
const PAD := 256  # sampel hening di ujung setiap suara

## melodi: [ketukan mulai, midi, lama ketukan]; akor: satu per birama (4 ketuk).
const LAGU := {
	"judul": {"nama": "Halaman Pertama", "bpm": 76, "akor": [[53, 57, 60, 64], [52, 55, 59, 62], [50, 53, 57, 60], [48, 52, 55, 59],
		[53, 57, 60, 64], [52, 55, 59, 62], [50, 53, 57, 60], [55, 57, 60, 65]], "ketuk": 1,
		"melodi": [[0, 76, 1.5], [1.5, 79, 0.5], [2, 81, 2], [5, 79, 1], [6, 76, 2], [8, 74, 1.5], [9.5, 76, 0.5], [10, 72, 2], [13, 71, 1], [14, 74, 2],
			[16, 76, 1.5], [17.5, 79, 0.5], [18, 84, 2], [21, 83, 1], [22, 79, 2], [24, 77, 1], [25, 76, 1], [26, 74, 2], [28, 72, 1], [29, 74, 3]]},
	"desa": {"nama": "Pematang Pagi", "bpm": 72, "akor": [[48, 52, 55, 62], [45, 52, 55, 60], [53, 57, 60, 67], [48, 52, 55, 64],
		[50, 53, 57, 60], [45, 52, 55, 60], [53, 57, 60, 65], [55, 59, 62, 65]], "ketuk": 1,
		"melodi": [[0, 72, 0.5], [0.5, 74, 0.5], [1, 79, 1.5], [3, 76, 1], [4.5, 74, 0.5], [5, 72, 1], [6, 69, 2], [8.5, 72, 0.5], [9, 74, 0.5], [9.5, 76, 1.5], [12, 79, 3],
			[16, 81, 1], [17, 79, 0.5], [17.5, 76, 1.5], [20, 74, 0.5], [20.5, 76, 0.5], [21, 72, 2], [24, 69, 1], [25, 72, 1], [26, 74, 2], [29, 71, 0.5], [29.5, 74, 2]]},
	"pantai": {"nama": "Angin Darat", "bpm": 84, "akor": [[50, 57, 61, 66], [55, 59, 62, 66], [52, 55, 59, 62], [57, 61, 64, 67],
		[50, 57, 61, 66], [47, 54, 57, 62], [55, 59, 62, 66], [57, 61, 64, 67]], "ketuk": 2,
		"melodi": [[0.5, 78, 0.5], [1, 81, 1], [2.5, 78, 0.5], [3, 76, 1], [4.5, 74, 1.5], [6.5, 76, 0.5], [7, 78, 1], [8.5, 79, 0.5], [9, 78, 1], [10.5, 74, 1.5], [13, 73, 1], [14, 76, 2],
			[16.5, 78, 0.5], [17, 81, 1], [18.5, 83, 0.5], [19, 81, 1], [20.5, 78, 1.5], [23, 76, 1], [24, 74, 1], [25, 71, 1], [26, 74, 2], [28.5, 73, 0.5], [29, 74, 3]]},
	"kota": {"nama": "Lampu Kota", "bpm": 88, "akor": [[45, 52, 55, 60], [50, 53, 57, 64], [55, 59, 62, 65], [48, 52, 55, 59],
		[53, 57, 60, 64], [50, 53, 57, 60], [52, 56, 59, 62], [45, 52, 55, 59]], "ketuk": 3,
		"melodi": [[0, 76, 0.5], [1, 79, 0.5], [1.5, 81, 1], [3.5, 79, 0.5], [4, 77, 1.5], [6, 76, 1], [8, 74, 0.5], [9, 77, 0.5], [9.5, 79, 1.5], [12, 76, 2],
			[16, 81, 0.5], [17, 79, 0.5], [17.5, 76, 1], [19.5, 72, 0.5], [20, 74, 2], [24, 71, 0.5], [24.5, 74, 0.5], [25, 76, 1], [26.5, 80, 1], [28, 81, 3]]},
}

var music_on := true
var sfx_on := true
var song := "acak"        # Setelan: "acak" = mengikuti suasana, atau id lagu
var suasana := "judul"
var current := ""
var sync_build := false   # uji headless: bangun langsung (tanpa utas)
var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _next := 0
var _amb_timer: Timer
var _built: Dictionary = {}
var _tasks: Dictionary = {}
var _want := ""


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.volume_db = -16.0
	_music.finished.connect(func() -> void:
		if music_on and is_inside_tree():
			_music.play())
	add_child(_music)
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = -7.0
		add_child(p)
		_sfx.append(p)


func apply(music: bool, sfx: bool) -> void:
	music_on = music
	sfx_on = sfx
	if music_on:
		_pilih()
	else:
		_want = ""
		current = ""
		_music.stop()


func songs() -> Array:
	return LAGU.keys().map(func(k): return [k, LAGU[k].nama])


func set_song(id: String) -> void:
	song = id if LAGU.has(id) else "acak"
	_pilih()


func atur_suasana(s: String) -> void:
	suasana = s if LAGU.has(s) else "judul"
	_pilih()


func _pilih() -> void:
	if not music_on or _music == null:
		return
	var id := suasana if song == "acak" else song
	if id == current and _music.playing:
		return
	if DisplayServer.get_name() == "headless" and not sync_build:
		return
	_play(id)


func _play(id: String) -> void:
	if not _built.has(id):
		if sync_build:
			_built[id] = _buat_lagu(id)
		else:
			_want = id
			if not _tasks.has(id):
				_tasks[id] = WorkerThreadPool.add_task(_bg.bind(id, _simpan), false, "lagu " + id)
			return
	_want = ""
	current = id
	_music.stream = _built[id]
	_music.play()


## Utas latar: hanya data lokal; hasil diserahkan ke utas utama (diabaikan bila node sudah dibebaskan).
static func _bg(id: String, done: Callable) -> void:
	var st := _buat_lagu(id)
	done.call_deferred(id, st)


func _simpan(id: String, st: AudioStreamWAV) -> void:
	if _tasks.has(id):
		WorkerThreadPool.wait_for_task_completion(_tasks[id])
		_tasks.erase(id)
	_built[id] = st
	if _want == id and music_on:
		_play(id)


func _exit_tree() -> void:
	for id in _tasks:
		WorkerThreadPool.wait_for_task_completion(_tasks[id])
	_tasks.clear()


static func _hz(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)


static func _nada(buf: PackedFloat32Array, mulai: float, midi: float, lama: float, vol: float, jenis: int) -> PackedFloat32Array:
	var i0 := int(mulai * RATE)
	var n := mini(int(lama * RATE), buf.size() - i0)
	var w := TAU * _hz(midi) / RATE
	for i in n:
		var t := float(i) / RATE
		var e := minf(1.0, i / 90.0) * minf(1.0, (n - i) / 500.0)
		var v := 0.0
		match jenis:
			0:  # piano listrik lembut
				v = (sin(w * i) + 0.28 * sin(2.0 * w * i) * exp(-t * 4.0)) * exp(-t * 1.1)
			1:  # kalimba
				v = sin(w * i) * exp(-t * 3.2) + 0.35 * sin(3.0 * w * i) * exp(-t * 11.0)
			2:  # bas
				v = (sin(w * i) + 0.2 * sin(2.0 * w * i)) * exp(-t * 0.8)
		buf[i0 + i] += v * vol * e
	return buf


static func _buat_lagu(id: String) -> AudioStreamWAV:
	var d: Dictionary = LAGU[id]
	var b := 60.0 / float(d.bpm)
	var birama: Array = d.akor
	var buf := PackedFloat32Array()
	buf.resize(int(RATE * b * 4.0 * birama.size() * 2))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	for putaran in 2:
		var t0: float = putaran * birama.size() * 4.0
		for i in birama.size():
			var t := t0 + i * 4.0
			var ak: Array = birama[i]
			for j in ak.size():
				buf = _nada(buf, (t + j * 0.04) * b, ak[j], b * 2.4, 0.075, 0)
				buf = _nada(buf, (t + 2.5 + j * 0.03) * b, ak[j], b * 1.5, 0.05, 0)
			buf = _nada(buf, t * b, int(ak[0]) - 12, b * 1.7, 0.2, 2)
			buf = _nada(buf, (t + 2.0) * b, int(ak[0]) - 12, b * 1.5, 0.15, 2)
			buf = _ketukan(buf, t, b, int(d.ketuk), rng)
		for m in d.melodi:
			var naik := 0 if putaran == 0 or rng.randf() < 0.8 else -12
			buf = _nada(buf, (t0 + float(m[0])) * b, int(m[1]) + naik, maxf(0.7, float(m[2]) * b + 0.4), 0.13, 1)
	var gema := int(RATE * b * 0.75)
	for i in range(gema, buf.size()):
		buf[i] += buf[i - gema] * 0.2
	return _wav(buf)


static func _ketukan(buf: PackedFloat32Array, t: float, b: float, tingkat: int, rng: RandomNumberGenerator) -> PackedFloat32Array:
	for k in ([0.0, 2.0] if tingkat < 3 else [0.0, 1.5, 2.0]):
		var i0 := int((t + k) * b * RATE)
		for i in mini(int(RATE * 0.16), buf.size() - i0):
			var s := float(i) / RATE
			buf[i0 + i] += 0.24 * sin(TAU * (48.0 * s + 2.2 * (1.0 - exp(-s * 28.0)))) * exp(-s * 20.0)
	for k in (4 if tingkat == 1 else 8):
		var pos := t + k * (1.0 if tingkat == 1 else 0.5) + (0.06 if k % 2 == 1 else 0.0)
		var i0 := int(pos * b * RATE)
		var vol := 0.022 if k % 2 == 0 else 0.032
		for i in mini(int(RATE * 0.045), buf.size() - i0):
			buf[i0 + i] += rng.randf_range(-1.0, 1.0) * vol * exp(-i / (RATE * 0.012))
	return buf


static func _wav(buf: PackedFloat32Array) -> AudioStreamWAV:
	var n := buf.size()
	var data := PackedByteArray()
	data.resize((n + PAD) * 2)
	for i in n:
		var v := buf[i] * minf(1.0, (n - i) / 900.0)
		data.encode_s16(i * 2, int(clampf(v / (1.0 + absf(v) * 0.4), -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s


## Kicau burung sesekali di dunia terbuka.
func ambient(on: bool) -> void:
	if _amb_timer == null:
		_amb_timer = Timer.new()
		_amb_timer.one_shot = true
		_amb_timer.timeout.connect(func() -> void:
			play("kicau")
			_amb_timer.start(randf_range(8.0, 18.0)))
		add_child(_amb_timer)
	if on:
		_amb_timer.start(randf_range(4.0, 9.0))
	else:
		_amb_timer.stop()


func stop_all() -> void:
	_want = ""
	_music.stop()
	for p in _sfx:
		p.stop()


## nama: klik, benar, salah, bintang, buka, geser, jatuh, mesin, uang, misi, pesan, kamera, kicau
func play(nama: String) -> void:
	if not sfx_on:
		return
	if not _cache.has(nama):
		_cache[nama] = _buat_sfx(nama)
	var p := _sfx[_next]
	_next = (_next + 1) % _sfx.size()
	p.stream = _cache[nama]
	p.play()


static func _buat_sfx(nama: String) -> AudioStreamWAV:
	var buf := PackedFloat32Array()
	buf.resize(int(RATE * 0.9))
	match nama:
		"benar":
			buf = _nada(buf, 0.0, 76, 0.35, 0.3, 1)
			buf = _nada(buf, 0.09, 83, 0.6, 0.3, 1)
		"salah":
			buf = _nada(buf, 0.0, 55, 0.25, 0.3, 0)
			buf = _nada(buf, 0.11, 52, 0.4, 0.26, 0)
		"bintang", "misi":
			for i in 4:
				buf = _nada(buf, i * 0.085, [67, 71, 74, 79][i], 0.55, 0.24, 1)
		"buka", "pesan":
			buf = _nada(buf, 0.0, 71, 0.25, 0.22, 1)
			buf = _nada(buf, 0.1, 78, 0.45, 0.22, 1)
		"uang":
			buf = _nada(buf, 0.0, 88, 0.3, 0.2, 1)
			buf = _nada(buf, 0.06, 93, 0.45, 0.2, 1)
		"kicau":
			var ph := 0.0
			for i in int(RATE * 0.36):
				var k := fmod(float(i) / RATE, 0.12) / 0.12
				ph += TAU * (2600.0 + 1400.0 * sin(k * PI)) / RATE
				buf[i] = 0.1 * sin(k * PI) * sin(ph)
		"kamera", "geser", "jatuh", "mesin":
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			var halus: float = {"kamera": 0.7, "geser": 0.25, "jatuh": 0.12, "mesin": 0.06}[nama]
			var lama: float = {"kamera": 0.09, "geser": 0.22, "jatuh": 0.3, "mesin": 0.8}[nama]
			var v := 0.0
			for i in int(RATE * lama):
				v += (rng.randf_range(-1.0, 1.0) - v) * halus
				var t := float(i) / RATE
				var e := sin(PI * t / lama) if nama in ["mesin", "geser"] else exp(-t * 14.0)
				buf[i] = v * e * (0.5 if nama == "kamera" else 1.1)
				if nama == "mesin":
					buf[i] += 0.14 * sin(TAU * 62.0 * t) * e
		_:
			buf = _nada(buf, 0.0, 74, 0.09, 0.2, 1)
			buf.resize(int(RATE * 0.12))
	return _wav(buf)
