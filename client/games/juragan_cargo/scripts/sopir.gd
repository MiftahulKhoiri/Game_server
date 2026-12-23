extends RefCounted
## Pengemudi otomatis: mengikuti lajur jalan melingkar (mulai) atau rute lengkap dengan simpang (ikuti).
## Dipakai uji otomatis dan bisa untuk peragaan.

var jalur
var s := 0.0
var searah := 1
var maks := 14.0          # m/s
var tersangkut := 0.0
var berhenti_di := -1.0   # s tujuan (berhenti), -1 = terus
var lintasan := PackedVector3Array()
var ke := 0               # titik lintasan terdekat
var simpangan := 0.0      # jarak terjauh dari lintasan
var sampai := false


func mulai(j, posisi: Vector3, arah: int) -> void:
	jalur = j
	searah = arah
	s = j.terdekat(posisi)


## titik: PackedVector3Array dari rute.titik(2.0, geser)
func ikuti(titik: PackedVector3Array) -> void:
	lintasan = titik
	ke = 0
	sampai = false


func langkah(k: RigidBody3D, dt: float) -> void:
	if not lintasan.is_empty():
		_langkah_rute(k, dt)
		return
	s = jalur.terdekat(k.global_position, s)
	var v: float = k.laju
	var depan := clampf(5.0 + v * 0.55, 5.0, 16.0)
	_setir(k, jalur.lajur(s + depan * searah, searah), v)
	# laju aman menurut lengkung di depan
	var aman := maks
	for d in [6.0, 14.0, 24.0, 36.0]:
		var c: float = jalur.lengkung(s + d * searah, 6.0)
		aman = minf(aman, sqrt(3.2 / maxf(c, 0.004)) + d * 0.10)
	for b: float in jalur.bundar:      # bundaran: pelan seperti lalu lintas lain
		var d: float = absf(jalur.beda(s, b))
		if d < 60.0:
			aman = minf(aman, 5.5 + maxf(d - 30.0, 0.0) * 0.25)
	if berhenti_di >= 0.0:
		var sisa: float = jalur.beda(s, berhenti_di) * searah
		if sisa < 60.0 and sisa > -8.0:
			aman = minf(aman, sqrt(maxf(sisa - 1.5, 0.0) * 5.0))
	_pedal(k, aman, v, dt)


func _setir(k: RigidBody3D, t: Vector3, v: float) -> void:
	var l: Vector3 = k.to_local(t)
	k.stir = clampf(atan2(l.x, -l.z) * 2.2 / (0.5 + v * 0.035), -1.0, 1.0)


func _pedal(k: RigidBody3D, aman: float, v: float, dt: float) -> void:
	var e := aman - v
	k.gas = clampf(e * 0.45, 0.0, 1.0)
	k.rem = clampf(-e * 0.30 - 0.05, 0.0, 1.0)
	if k.gigi < 0:
		k.rem = 0.0
	tersangkut = tersangkut + dt if v < 0.5 and aman > 2.0 else 0.0


func _langkah_rute(k: RigidBody3D, dt: float) -> void:
	var n := lintasan.size()
	var p := k.global_position
	var best := INF
	for i in range(maxi(ke - 2, 0), mini(ke + 12, n)):
		var d := Vector2(lintasan[i].x - p.x, lintasan[i].z - p.z).length()
		if d < best:
			best = d
			ke = i
	simpangan = maxf(simpangan, best)
	var v: float = k.laju
	var st := maxf(lintasan[0].distance_to(lintasan[mini(1, n - 1)]), 0.5)
	var pjg: float = k.data.ukuran[2]        # kendaraan panjang melihat lebih jauh dan menikung lebih pelan
	_setir(k, lintasan[mini(ke + int(ceil(clampf(4.0 + v * 0.5, maxf(4.0, pjg * 0.8), 14.0) / st)), n - 1)], v)
	var aman := maks
	for d in [-3, -1, 1, 3, 5, 8, 12, 16]:       # lengkung dari tiga titik lintasan
		var i := maxi(0, ke + int(d * 2.0 / st))
		var q := int(ceil(4.0 / st))
		if i + 2 * q < n:
			var a := lintasan[i + q] - lintasan[i]
			var b := lintasan[i + 2 * q] - lintasan[i + q]
			var c := Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z)) / maxf(a.length(), 0.5)
			aman = minf(aman, sqrt(2.6 * minf(1.0, 4.6 / pjg) / maxf(absf(c), 0.004)) + maxf(d, 0) * 0.2)
	aman = minf(aman, sqrt(maxf((n - 1 - ke) * st - 2.0, 0.0) * 4.0))
	if ke >= n - 3:
		sampai = true
		aman = 0.0
	_pedal(k, aman, v, dt)
