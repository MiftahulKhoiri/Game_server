extends Node
## Radio mobil: satu pemutar saja untuk menu dan jalan. Lagu dibuka satu per satu saat akan diputar.
## Daftar lagu di data/radio.json. Volume sendiri, mengecil saat percakapan, klakson, menu, dan jeda.

signal ganti(judul: String)

const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const J := "res://games/juragan_cargo/assets/musik/"
const PUDAR_AKHIR := 2.2              # detik terakhir lagu memudar sebelum lagu berikut
const HUJAN := "hujan"

var nyala := true
var vol := 0.4
var mode := "urut"                    # urut | acak | ulang
var bicara := false                   # sedang percakapan
var klakson := false
var pelan := true                     # menu atau jeda: musik lembut
var id := ""                          # lagu yang sedang diputar
var lagu: Array = []
var _p: AudioStreamPlayer
var _nanti := ""                      # lagu yang menunggu lagu sekarang memudar
var _kuat := 0.0
var _pudar := 0.0                     # 0..1, naik saat lagu mulai, turun saat berganti
var _tumpuk: Array = []               # sisa urutan acak
var _acak := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("jc_radio")
	_acak.randomize()
	lagu = Data.json("radio").lagu
	_p = AudioStreamPlayer.new()
	_p.volume_db = -80.0
	_p.finished.connect(_habis)
	add_child(_p)


func atur(on: bool, v: float, m: String) -> void:
	vol = v
	if m != mode:
		mode = m
		_tumpuk.clear()
	if _p.stream != null:
		_p.stream.loop = mode == "ulang"
	if nyala != on:
		nyala = on
		if not on:
			_nanti = ""


func data_lagu(i: String) -> Dictionary:
	for q in lagu:
		if q.id == i:
			return q
	return {}


func judul() -> String:
	return data_lagu(id if _nanti == "" else _nanti).get("judul", "")


## Lagu pembuka: pilihan pemain, atau yang cocok dengan hujan dan peta.
func pembuka(peta: String, hujan: bool, pilihan := "") -> String:
	if not data_lagu(pilihan).is_empty():
		return pilihan
	if hujan:
		return HUJAN
	for q in lagu:
		if q.cocok == peta:
			return q.id
	return lagu[0].id


## Ganti ke lagu ini; lagu yang sama dibiarkan berjalan.
func putar(i: String) -> void:
	if data_lagu(i).is_empty() or (i == id and _nanti == "" and _p.playing):
		return
	if i == id and _p.playing:
		_nanti = ""
	else:
		_nanti = i
	if nyala:
		ganti.emit(judul())


func berikut() -> void:
	putar(_sesudah(id if _nanti == "" else _nanti))


func _sesudah(i: String) -> String:
	if mode == "acak":
		if _tumpuk.is_empty():
			for q in lagu:
				_tumpuk.append(q.id)
			for n in range(_tumpuk.size() - 1, 0, -1):
				var k := _acak.randi_range(0, n)
				var s = _tumpuk[n]
				_tumpuk[n] = _tumpuk[k]
				_tumpuk[k] = s
		_tumpuk.erase(i)              # lagu yang baru terdengar tidak langsung diulang
		return _tumpuk.pop_back() if not _tumpuk.is_empty() else _sesudah(i)
	for n in lagu.size():
		if lagu[n].id == i:
			return lagu[(n + 1) % lagu.size()].id
	return lagu[0].id


## Berhenti seketika (keluar ke launcher).
func berhenti() -> void:
	_p.stop()
	_p.stream = null
	id = ""
	_nanti = ""
	_kuat = 0.0
	_pudar = 0.0


## Aplikasi ditinggal: lagu berhenti di tempat dan dilanjutkan saat kembali.
func tahan(v: bool) -> void:
	_p.stream_paused = v


func bermain() -> bool:
	return _p.playing


func _habis() -> void:
	if nyala and _nanti == "":
		berikut()


func _mulai(i: String) -> void:
	_nanti = ""
	id = i
	var s: AudioStreamOggVorbis = load(J + i + ".ogg")
	s.loop = mode == "ulang"
	_p.stream = s
	_pudar = 0.0
	_p.volume_db = -80.0
	_p.play()


func target() -> float:
	return vol * (0.3 if bicara else 1.0) * (0.4 if klakson else 1.0) * (0.7 if pelan else 1.0)


func _process(dt: float) -> void:
	if _p.stream_paused:
		return
	var t := target()
	_kuat = lerpf(_kuat, t, 1.0 - exp(-dt * (9.0 if t < _kuat else 2.2)))
	var turun := _nanti != "" or not nyala
	if _p.playing and not turun and mode != "ulang" and _p.stream.get_length() - _p.get_playback_position() < PUDAR_AKHIR:
		_nanti = _sesudah(id)
		ganti.emit(judul())
		turun = true
	_pudar = move_toward(_pudar, 0.0 if turun else 1.0, dt / (0.5 if _dekat_akhir() == false else PUDAR_AKHIR))
	if turun and (_pudar <= 0.0 or not _p.playing):
		if _p.playing:
			_p.stop()
		if nyala and _nanti != "":
			_mulai(_nanti)
		return
	if nyala and not _p.playing and id != "":      # radio dinyalakan lagi
		_mulai(id)
	_p.volume_db = linear_to_db(maxf(_kuat * _pudar, 0.0001))


func _dekat_akhir() -> bool:
	return _p.playing and _p.stream != null and _p.stream.get_length() - _p.get_playback_position() < PUDAR_AKHIR
