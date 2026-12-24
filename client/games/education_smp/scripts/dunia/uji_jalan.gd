extends RefCounted
## Penjelajah otomatis untuk uji: menyusuri rute.gd, tiap ruas dicari lintasannya dengan A* petak 0,5 m yang memeriksa
## tabrakan nyata, lalu menggerakkan pemain lewat `arahan` seperti joystick (tidak pernah memindahkan pemain).

const SEL := 0.5

var dunia: Node3D
var tujuan: Vector3
var selesai := false
var sampai := false
var alasan := ""
var lari := true
var batas_sel := 9000
var macet := 0                      # berapa kali harus mencari ulang
var _ruas := PackedVector3Array()
var _i := 1
var _lintas := PackedVector3Array()
var _k := 0
var _waktu := 0.0
var _batas := 300.0
var _t_diam := 0.0
var _acuan := Vector3.ZERO
var _bentuk := CapsuleShape3D.new()


func siapkan(d: Node3D, p: Vector3, batas: float) -> void:
	dunia = d
	tujuan = p
	_batas = batas
	_bentuk.radius = 0.33
	_bentuk.height = 1.4
	_rencana()


func _rencana() -> void:
	var g: PackedVector3Array = dunia.rute.cari(dunia.posisi_pemain(), tujuan)
	_ruas = PackedVector3Array([g[0]])
	for i in range(1, g.size()):         # tiap ruas paling jauh ±18 m
		if i == g.size() - 1 or _ruas[-1].distance_to(g[i]) > 14.0:
			_ruas.append(g[i])
	_i = 1
	_lintas = PackedVector3Array()


func langkah(dt: float) -> void:
	if selesai:
		return
	_waktu += dt
	var p: Vector3 = dunia.posisi_pemain()
	if Vector2(p.x - tujuan.x, p.z - tujuan.z).length() < 0.7 and absf(p.y - tujuan.y) < 2.0:
		_akhir(true, "")
		return
	if _waktu > _batas:
		_akhir(false, "waktu habis di %s, sisa %.1f m" % [p.round(), p.distance_to(tujuan)])
		return
	if _k >= _lintas.size():
		if _lintas.size() > 0 and _i < _ruas.size() - 1:
			_i += 1
			batas_sel = 9000
		_lintas = _cari(p, _ruas[_i], _i < _ruas.size() - 1)
		if _lintas.is_empty() and batas_sel < 60000:      # cari lebih luas dulu (memutar)
			batas_sel = 60000
			_lintas = _cari(p, _ruas[_i], _i < _ruas.size() - 1)
		if _lintas.is_empty() and _i < _ruas.size() - 1:      # titik ruas terhalang: coba berikutnya
			_i += 1
			_lintas = _cari(p, _ruas[_i], _i < _ruas.size() - 1)
		_k = 0
		if _lintas.is_empty():
			macet += 1
			if macet > 4:
				_akhir(false, "tidak ada lintasan dari %s ke %s" % [p.round(), _ruas[_i].round()])
			return
	var q := _lintas[_k]
	var d := Vector2(q.x - p.x, q.z - p.z)
	# titik dianggap lewat bila titik berikutnya sudah lebih dekat (jangan mengitari titik saat berlari)
	if d.length() < 0.45 or (_k + 1 < _lintas.size() and Vector2(_lintas[_k + 1].x - p.x, _lintas[_k + 1].z - p.z).length() < d.length() + 0.12 and d.length() < 1.4):
		_k += 1
		return
	var yaw: float = dunia.pemain.yaw_kamera
	var v := Vector3(d.x, 0, d.y).normalized()
	var l := Basis(Vector3.UP, yaw).inverse() * v
	dunia.pemain.arahan = Vector2(l.x, -l.z)
	dunia.pemain.lari = lari and Vector2(p.x - tujuan.x, p.z - tujuan.z).length() > 3.5
	_t_diam += dt
	if _t_diam > 2.0:
		if _acuan.distance_to(p) < 0.5:
			macet += 1
			_lintas = PackedVector3Array()
			_k = 0
			if macet > 8:
				_akhir(false, "tersangkut di %s" % p)
		_acuan = p
		_t_diam = 0.0


func _akhir(ok: bool, sebab: String) -> void:
	selesai = true
	sampai = ok
	alasan = sebab
	dunia.pemain.arahan = Vector2.ZERO


## A* di petak; tinggi tiap sel dari sinar, sel terpakai bila kapsul bebas dan beda tinggi dapat dinaiki.
func _cari(a: Vector3, b: Vector3, longgar: bool) -> PackedVector3Array:
	var ruang := dunia.get_world_3d().direct_space_state
	var air: float = dunia.pemain.air
	# sel = (x, z, lapis): lapis 1 untuk lantai di atas lantai lain (jembatan di atas tepian)
	var awal := Vector3i.ZERO
	var y := {awal: a.y}
	var g := {awal: 0.0}
	var asal := {}
	var tutup := {}
	var buka := [[a.distance_to(b), awal]]
	var tj := Vector2(b.x - a.x, b.z - a.z) / SEL
	var dekat := 2.6 / SEL if longgar else 1.1
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _bentuk
	q.collision_mask = 1 | 8 | (2 if macet > 0 else 0)      # kendaraan yang sedang menunggu ikut dihindari
	var n := 0
	while not buka.is_empty() and n < batas_sel:
		var e: Array = _ambil(buka)
		var c: Vector3i = e[1]
		if tutup.has(c):
			continue
		tutup[c] = true
		n += 1
		if (Vector2(c.x, c.y) - tj).length() < dekat and absf(y[c] - b.y) < 1.2:
			var o := PackedVector3Array()
			while asal.has(c):
				o.append(Vector3(a.x + c.x * SEL, y[c], a.z + c.y * SEL))
				c = asal[c]
			o.reverse()
			if o.is_empty():
				o.append(b)
			return o
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				if dx == 0 and dz == 0:
					continue
				var o := Vector3(a.x + (c.x + dx) * SEL, y[c], a.z + (c.y + dz) * SEL)
				var t := Vector3i(c.x + dx, c.y + dz, 0)
				if y.has(t) and absf(y[t] - y[c]) > 1.4:
					t.z = 1
				if tutup.has(t):
					continue
				if not y.has(t):
					var h := ruang.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 0.9, o + Vector3.DOWN * 1.6, 1))
					if h.is_empty() or absf(h.position.y - y[c]) > 0.40 or h.normal.y < 0.66 or h.position.y < air - 0.36:
						continue
					q.transform = Transform3D(Basis.IDENTITY, h.position + Vector3.UP * 1.12)
					y[t] = h.position.y
					if not ruang.intersect_shape(q, 1).is_empty():
						tutup[t] = true
						continue
				elif absf(y[t] - y[c]) > 0.40:
					continue
				var bi: float = g[c] + (1.0 if dx == 0 or dz == 0 else 1.414)
				if bi < g.get(t, INF):
					g[t] = bi
					asal[t] = c
					_sisip(buka, [bi + (Vector2(t.x, t.y) - tj).length() * 1.15, t])
	return PackedVector3Array()


func _sisip(h: Array, e: Array) -> void:
	h.append(e)
	var i := h.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if h[p][0] <= h[i][0]:
			break
		var t = h[p]
		h[p] = h[i]
		h[i] = t
		i = p


func _ambil(h: Array) -> Array:
	var o: Array = h[0]
	var e = h.pop_back()
	if h.is_empty():
		return o
	h[0] = e
	var i := 0
	while true:
		var k := i * 2 + 1
		if k >= h.size():
			break
		if k + 1 < h.size() and h[k + 1][0] < h[k][0]:
			k += 1
		if h[i][0] <= h[k][0]:
			break
		var t = h[k]
		h[k] = h[i]
		h[i] = t
		i = k
	return o
