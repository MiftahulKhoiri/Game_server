extends RefCounted
## Garis tengah satu jalan: titik tiap ±2 m (dibuat tools/bangun_peta.gd). s = jarak dalam meter dari titik awal.
## tutup = jalan melingkar; tidak tutup = jalan cabang buntu (s = 0 di simpang).

var titik := PackedVector3Array()
var jenis := PackedByteArray()      # 0 aspal, 1 tanah
var panjang := 0.0
var langkah := 2.0
var lebar := 7.4
var tutup := true
var simpang := 0.0                  # cabang: s jalan utama tempat bercabang
var tembus := false                  # kedua ujung cabang tersambung ke jalan lain
var bundar: Array = []              # s pusat bundaran yang dilewati jalan ini
const R_BUNDAR := 13.5              # jari-jari lajur di bundaran
const L_BUNDAR := 28.0              # lajur mulai melebar sejauh ini dari pusat bundaran


func muat(d: Dictionary) -> void:
	titik.clear()
	var a: Array = d.titik
	for i in range(0, a.size(), 3):
		titik.append(Vector3(a[i], a[i + 1], a[i + 2]))
	jenis = PackedByteArray(d.get("jenis", []))
	langkah = d.langkah
	lebar = d.lebar
	tutup = d.get("tutup", true)
	simpang = d.get("simpang", 0.0)
	bundar = d.get("bundar", [])
	tembus = d.get("tembus", false)
	panjang = (titik.size() if tutup else titik.size() - 1) * langkah


func di(s: float) -> Vector3:
	var n := titik.size()
	if not tutup:
		var g := clampf(s, 0.0, panjang) / langkah
		var k := mini(int(g), n - 2)
		return titik[k].lerp(titik[k + 1], g - k)
	var f := fposmod(s, panjang) / langkah
	var i := int(f)
	return titik[i % n].lerp(titik[(i + 1) % n], f - i)


func arah(s: float) -> Vector3:
	if not tutup:
		s = clampf(s, 1.5, panjang - 1.5)
	return (di(s + 1.5) - di(s - 1.5)).normalized()


## Titik lajur: geser ke kiri (lalu lintas Indonesia berjalan di kiri). searah: +1 mengikuti s, -1 berlawanan.
func lajur(s: float, searah: int, geser := -1.0) -> Vector3:
	var t := arah(s) * float(searah)
	var kiri := Vector3(t.z, 0, -t.x).normalized()
	var g := geser_lajur(s)
	return di(s) + kiri * (g if geser < 0.0 else geser + g - _dasar())


func _dasar() -> float:
	return lebar * (0.25 if tutup or lebar >= 6.5 else 0.12)


## Jarak pusat lajur kiri dari garis tengah; melebar mengelilingi bundaran.
func geser_lajur(s: float) -> float:
	var g := _dasar()
	for b: float in bundar:
		var d := absf(beda(s, b))
		if d < L_BUNDAR:
			g += (R_BUNDAR - g) * (0.5 + 0.5 * cos(PI * d / L_BUNDAR))
	return g


func basis_di(s: float, searah := 1) -> Basis:
	return Basis.looking_at(arah(s) * float(searah), Vector3.UP)


## s terdekat dari posisi. petunjuk >= 0: cari hanya ±40 m di sekitarnya (murah, dipakai tiap langkah).
func terdekat(p: Vector3, petunjuk := -1.0) -> float:
	var n := titik.size()
	var i0 := 0
	var jml := n
	if petunjuk >= 0.0:
		i0 = int((fposmod(petunjuk - 40.0, panjang) if tutup else maxf(petunjuk - 40.0, 0.0)) / langkah)
		jml = mini(int(80.0 / langkah), n)
	var best := INF
	var bi := 0
	for k in jml:
		var i := i0 + k
		if i >= n:
			if not tutup:
				break
			i -= n
		var q := titik[i]
		var d := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
		if d < best:
			best = d
			bi = i
	var a := titik[bi]
	var t := arah(bi * langkah)
	var s := bi * langkah + clampf((p - a).dot(t), -langkah, langkah)
	return fposmod(s, panjang) if tutup else clampf(s, 0.0, panjang)


## Selisih bertanda terpendek dari a ke b sepanjang jalan ini.
func beda(a: float, b: float) -> float:
	if not tutup:
		return b - a
	return fposmod(b - a + panjang * 0.5, panjang) - panjang * 0.5


func lengkung(s: float, depan := 8.0) -> float:
	return arah(s).angle_to(arah(s + depan)) / depan


## Jarak mendatar dari garis tengah.
func jarak_ke(p: Vector3, s: float) -> float:
	var q := di(s)
	return Vector2(q.x - p.x, q.z - p.z).length()
