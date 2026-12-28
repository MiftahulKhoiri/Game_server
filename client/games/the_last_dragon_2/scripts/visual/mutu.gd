extends Node
## Penjaga kelancaran The Last Dragon 3.0.0. Pilihan pemain: Session.quality 0 Hemat, 1 Seimbang, 2 Tinggi (batas lain di
## res://scripts/perf.gd). Skala render 3D bawaan 0,70 / 0,85 / 1,00 (tulisan dan tombol selalu tajam).
##   FPS < 27        -> skala render turun sedikit demi sedikit sampai 0,60; rupa dunia tidak berubah
##   masih < 27      -> bayangan lebih dekat (hemat 1), lalu tanpa bayangan dan 2 lampu (hemat 2)
##   lancar lama     -> naik lagi setahap demi setahap
## Main pertama kali: mulai Seimbang, ukur 10 detik di Desa Awal; bila tersendat, pilihan diganti ke Hemat (sekali saja).

const Perf = preload("res://scripts/perf.gd")
const BERKAS := "user://tld2_mutu.cfg"
const DASAR := [0.70, 0.85, 1.0]
const TERENDAH := 0.60
const TURUN := 0.06
const NAIK := 0.05
const FPS_BERAT := 27.0
const JENDELA := 3.0        # detik per pengukuran
const TUNDA := 6.0          # setelah masuk peta: tunggu pemuatan dan pemanasan shader selesai
const NAIK_SETELAH := 6     # jendela lancar berturut-turut sebelum naik setahap
const UKUR_PERTAMA := 10.0

static var turun := 0.0     # pengurang skala render saat ini
static var hemat := 0       # 0..2 (bayangan, lampu)
static var otomatis := true
static var _dimuat := false
static var _diukur := false
static var _batas := 0      # tahap yang terbukti berat: jangan dinaiki lagi sampai lama sekali lancar

var dunia = null
var _t := 0.0
var _bingkai := 0
var _tunda := TUNDA
var _lega := 0
var _t1 := 0.0
var _n1 := 0


static func muat() -> void:
	if _dimuat:
		return
	_dimuat = true
	var c := ConfigFile.new()
	if c.load(BERKAS) == OK:
		otomatis = bool(c.get_value("mutu", "otomatis", true))
		_diukur = bool(c.get_value("mutu", "diukur", false))


static func _simpan() -> void:
	var c := ConfigFile.new()
	c.set_value("mutu", "otomatis", otomatis)
	c.set_value("mutu", "diukur", _diukur)
	c.save(BERKAS)


static func atur_otomatis(ya: bool) -> void:
	muat()
	otomatis = ya
	if not ya:
		turun = 0.0
		hemat = 0
	_batas = 0
	_simpan()


## Resolusi 3D yang berlaku sekarang (dunia dan layar pertarungan).
static func skala() -> float:
	return maxf(TERENDAH, float(DASAR[Perf.q()]) - turun)


static func jarak_bayang() -> float:
	return [1.0, 0.6, 0.0][hemat] * float(Perf.pick(Perf.SHADOW_DIST))


static func lampu() -> int:
	return mini(int(Perf.pick(Perf.LIGHTS)), 4 if hemat < 2 else 2)


static func jauh() -> float:
	return float(Perf.pick(Perf.CAMERA_FAR))


## Lepaskan bahan & jala simpanan peta lama supaya memori gambar tidak menumpuk saat berpindah peta (bukan saat kembali dari
## layar lain ke peta yang sama). `luar` = peta tujuan berlangit.
static func lepaskan(luar: bool) -> void:
	const V := "res://games/the_last_dragon_2/scripts/visual/"
	var kosongkan := func(berkas: String, nama: Array, nol: Array) -> void:
		var g: GDScript = load(V + berkas)
		for n: String in nama:
			(g.get(n) as Dictionary).clear()
		for n: String in nol:
			g.set(n, null)
	kosongkan.call("monster.gd", ["_bahan"], [])
	kosongkan.call("tanah.gd", ["_mats", "_padang", "_tinggi"], ["_air", "_lava"])
	if luar:
		kosongkan.call("dalam.gd", ["_bahan"], [])
	else:
		kosongkan.call("flora.gd", ["_mats", "_mesh"], [])
		kosongkan.call("luar.gd", ["_benda"], ["_jauh_mat"])
		kosongkan.call("bahan.gd", ["_mats"], ["_padat"])


func siapkan(w: Node) -> void:
	muat()
	dunia = w
	name = "Mutu"


## Peta baru dimuat, atau pilihan mutu diganti pemain (`dari_nol`): mulai mengukur dari awal.
func ulang(dari_nol := false) -> void:
	_tunda = TUNDA
	_t = 0.0
	_bingkai = 0
	_lega = 0
	_t1 = 0.0
	_n1 = 0
	if dari_nol:
		turun = 0.0
		hemat = 0
		_batas = 0
		if not _diukur:
			_diukur = true  # pemain sudah memilih sendiri
			_simpan()


func _process(delta: float) -> void:
	if not otomatis or DisplayServer.get_name() == "headless" or get_viewport().disable_3d or (dunia != null and dunia._locked):
		return
	if _tunda > 0.0:
		_tunda -= minf(delta, 0.25)
		return
	if not _diukur and dunia != null and dunia._map_id == "desa_awal":
		_t1 += delta
		_n1 += 1
		if _t1 >= UKUR_PERTAMA:
			pertama(float(_n1) / _t1)
		return
	_t += delta
	_bingkai += 1
	if _t >= JENDELA:
		nilai(float(_bingkai) / _t, float(Perf.pick(Perf.FPS_CAP)))
		_t = 0.0
		_bingkai = 0


## Hasil pengukuran pertama di Desa Awal.
func pertama(fps: float) -> void:
	_diukur = true
	_simpan()
	if fps < FPS_BERAT and Session.quality > 0:
		Session.quality = 0
		Session.apply_display()
		Session.save_config()
		if dunia != null and is_instance_valid(dunia):
			dunia._apply_quality()
			dunia._set_status("Grafis disetel ke Hemat supaya lancar. Bisa diubah di Menu > Pengaturan.")


## Menilai satu jendela pengukuran; mengembalikan true bila sesuatu disesuaikan.
func nilai(fps: float, target: float) -> bool:
	var tahap := _tahap()
	if fps < FPS_BERAT:
		_lega = 0
		if skala() > TERENDAH + 0.001:
			turun = float(DASAR[Perf.q()]) - maxf(TERENDAH, skala() - TURUN)
		elif hemat < 2 and Perf.q() > 0:
			hemat += 1
		else:
			return false
		_batas = _tahap()
	elif fps > minf(target * 0.93, 50.0) and tahap > 0:
		_lega += 1
		if _lega < (NAIK_SETELAH if tahap > _batas else NAIK_SETELAH * 10):
			return false
		_lega = 0
		if hemat > 0:
			hemat -= 1
		else:
			turun = maxf(0.0, turun - NAIK)
	else:
		_lega = 0
		return false
	if dunia != null and is_instance_valid(dunia):
		dunia._apply_quality()
	return true


static func _tahap() -> int:
	return hemat * 100 + roundi(turun * 100.0)
