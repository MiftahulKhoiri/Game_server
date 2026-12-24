extends Node
## Penjaga mutu grafis The Last Dragon 3.0.0. Pilihan pemain (Session.quality: 0 Hemat, 1 Seimbang, 2 Tinggi; angka-angkanya di
## res://scripts/perf.gd) tidak pernah diubah; bila FPS rendah, beban diturunkan bertahap dan dinaikkan lagi saat HP sanggup:
##   tahap 1: resolusi 3D x0,88   2: x0,78 + bayangan lebih dekat   3: x0,70, tanpa bayangan, 2 lampu, pandangan lebih pendek
##   mulai tahap 3 peta berikutnya dibangun setingkat lebih ringan (lihat saat_bangun).
## Anggaran per pemandangan: Hemat <=120 rb segitiga/150 gambar, Seimbang <=250 rb/260, Tinggi <=450 rb/400.
## Dipasang world3d.gd sebagai anak "Mutu"; layar pertarungan memakai skala() saja.

const Perf = preload("res://scripts/perf.gd")
const BERKAS := "user://tld_mutu.cfg"
const SKALA := [1.0, 0.88, 0.78, 0.70]
const JENDELA := 4.0        # detik per pengukuran
const TUNDA := 7.0          # setelah masuk peta: tunggu pemuatan selesai
const RENDAH := 0.72        # di bawah bagian ini dari batas FPS = berat
const LEGA := 0.96
const NAIK_SETELAH := 8     # jendela lega berturut-turut sebelum naik satu tahap

static var tahap := 0
static var otomatis := true
static var _dimuat := false
static var _gagal := {}     # tahap yang pernah terbukti berat: jangan dinaiki lagi

var dunia = null
var _t := 0.0
var _bingkai := 0
var _tunda := TUNDA
var _berat := 0
var _lega := 0


static func muat() -> void:
	if _dimuat:
		return
	_dimuat = true
	var c := ConfigFile.new()
	if c.load(BERKAS) == OK:
		otomatis = bool(c.get_value("mutu", "otomatis", true))


static func atur_otomatis(ya: bool) -> void:
	muat()
	otomatis = ya
	if not ya:
		tahap = 0
	_gagal.clear()
	var c := ConfigFile.new()
	c.set_value("mutu", "otomatis", ya)
	c.save(BERKAS)


## Resolusi 3D yang berlaku sekarang (dunia dan layar pertarungan).
static func skala() -> float:
	return float(Perf.pick(Perf.SCALE_3D)) * float(SKALA[tahap])


static func jarak_bayang() -> float:
	return 0.0 if tahap >= 3 else float(Perf.pick(Perf.SHADOW_DIST)) * (0.65 if tahap == 2 else 1.0)


static func lampu() -> int:
	return mini(int(Perf.pick(Perf.LIGHTS)), 4 if tahap < 3 else 2)


static func jauh() -> float:
	return float(Perf.pick(Perf.CAMERA_FAR)) * (0.75 if tahap >= 3 else 1.0)


## Jalankan `isi` (pembangun peta) dengan mutu setingkat lebih rendah bila HP sudah terbukti kewalahan.
static func saat_bangun(isi: Callable) -> Variant:
	var q: int = Session.quality
	if tahap >= 3 and q > 0:
		Session.quality = q - 1
	var r: Variant = isi.call()
	Session.quality = q
	return r


func siapkan(w: Node) -> void:
	muat()
	dunia = w
	name = "Mutu"


## Peta baru dimuat atau pilihan mutu diganti pemain: mulai mengukur dari awal.
func ulang(dari_nol := false) -> void:
	_tunda = TUNDA
	_t = 0.0
	_bingkai = 0
	_berat = 0
	_lega = 0
	if dari_nol:
		tahap = 0
		_gagal.clear()


func _process(delta: float) -> void:
	if not otomatis or DisplayServer.get_name() == "headless" or get_viewport().disable_3d:
		return
	if _tunda > 0.0:
		_tunda -= minf(delta, 0.25)
		return
	_t += delta
	_bingkai += 1
	if _t >= JENDELA:
		nilai(float(_bingkai) / _t, float(Perf.pick(Perf.FPS_CAP)))
		_t = 0.0
		_bingkai = 0


## Menilai satu jendela pengukuran; mengembalikan true bila tahap berubah.
func nilai(fps: float, target: float) -> bool:
	if fps < target * RENDAH:
		_berat += 1
		_lega = 0
	elif fps > target * LEGA:
		_lega += 1
		_berat = 0
	else:
		_berat = 0
		_lega = 0
	if _berat >= 2 and tahap < SKALA.size() - 1:
		_gagal[tahap] = true
		tahap += 1
	elif _lega >= NAIK_SETELAH and tahap > 0 and not _gagal.has(tahap - 1):
		tahap -= 1
	elif _lega >= NAIK_SETELAH * 10 and tahap > 0:  # lama sekali lancar: beri kesempatan lagi (mis. HP sudah dingin)
		_gagal.erase(tahap - 1)
		tahap -= 1
	else:
		return false
	_berat = 0
	_lega = 0
	if dunia != null and is_instance_valid(dunia):
		dunia._apply_quality()
	return true
