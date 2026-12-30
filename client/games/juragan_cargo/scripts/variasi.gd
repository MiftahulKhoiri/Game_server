extends RefCounted
## Variasi kendaraan yang dibuat saat bermain dari ukuran tiap kendaraan, jadi selalu pas: ban, pelek, bumper depan,
## lampu hias, bendera, dan corong klakson. Semua rancangan sendiri. Satu roda = satu mesh; semua hiasan badan = satu mesh.

const BAN := ["", "raya", "tanah", "lebar"]
const PELEK := ["", "bintang", "bunga", "jaring", "krom", "kipas"]
const BUMPER := ["", "tanduk", "krom", "lampu", "ceria"]
const LAMPU := ["lampu_atap", "lampu_kabut", "lampu_samping", "lampu_bawah"]
const KLAKSON := ["", "truk", "telolet_1", "telolet_2", "telolet_3"]

const KARET := Color("191a1c")
const BESI := Color("b9bec4")
const GELAP := Color("222428")

var st: SurfaceTool
var _warna := Color.WHITE
var _uv := Vector2.ZERO          # jenis lampu, letak
var _bahan := Vector2(0, 0.8)    # logam, kasar


func mulai() -> void:
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)


func pakai(w: Color, logam := 0.0, kasar := 0.8, lampu := 0.0, letak := 0.0) -> void:
	_warna = w
	_bahan = Vector2(logam, kasar)
	_uv = Vector2(lampu, letak)


func _titik(v: Vector3, n: Vector3) -> void:
	st.set_color(_warna)
	st.set_uv(_uv)
	st.set_uv2(_bahan)
	st.set_normal(n)
	st.add_vertex(v)


## Segi empat a-b-c-d; urutan dibalik sendiri bila tidak searah normal.
func _muka(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	var u := [a, b, c, a, c, d] if (b - a).cross(c - a).dot(n) < 0.0 else [a, c, b, a, d, c]
	for v: Vector3 in u:
		_titik(v, n)


func balok(t: Transform3D, uk: Vector3) -> void:
	var h := uk * 0.5
	for s in 3:
		for a: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[s] = a
			var p := Vector3.ZERO
			p[(s + 1) % 3] = h[(s + 1) % 3]
			var q := Vector3.ZERO
			q[(s + 2) % 3] = h[(s + 2) % 3]
			var o := n * h[s]
			_muka(t * (o + p + q), t * (o - p + q), t * (o - p - q), t * (o + p - q), (t.basis * n).normalized())


## Benda putar di sumbu X: profil [[jari, x], ...].
func putar(profil: Array, ruas: int, t := Transform3D.IDENTITY) -> void:
	for i in profil.size() - 1:
		var a: Array = profil[i]
		var b: Array = profil[i + 1]
		var d := Vector2(b[0] - a[0], b[1] - a[1])
		if d.length() < 0.0001:
			continue
		var nn := Vector2(d.y, -d.x).normalized()      # (jari, x): keluar dari benda bila profil berjalan ke +x di sisi luar
		for k in ruas:
			var p := TAU * k / ruas
			var q := TAU * (k + 1) / ruas
			var ep := Vector3(0, cos(p), sin(p))
			var eq := Vector3(0, cos(q), sin(q))
			var np := t.basis * (ep * nn.x + Vector3.RIGHT * nn.y)
			var nq := t.basis * (eq * nn.x + Vector3.RIGHT * nn.y)
			var v: Array[Vector3] = [t * (ep * a[0] + Vector3.RIGHT * a[1]), t * (ep * b[0] + Vector3.RIGHT * b[1]), t * (eq * b[0] + Vector3.RIGHT * b[1]), t * (eq * a[0] + Vector3.RIGHT * a[1])]
			var ns: Array[Vector3] = [np, np, nq, nq]
			var muka := np + nq
			var pakai_v := v[2] if v[1].distance_squared_to(v[2]) > 0.0000001 else v[3]
			var urut := [0, 1, 2, 0, 2, 3] if (v[1] - v[0]).cross(pakai_v - v[0]).dot(muka) < 0.0 else [0, 2, 1, 0, 3, 2]
			for j: int in urut:
				_titik(v[j], ns[j])


func pipa(p: Array, r: float, ruas := 8) -> void:
	for i in p.size() - 1:
		var a: Vector3 = p[i]
		var b: Vector3 = p[i + 1]
		var x := (b - a).normalized()
		var y := x.cross(Vector3.UP if absf(x.y) < 0.9 else Vector3.BACK).normalized()
		var j := a.distance_to(b)
		putar([[0.0, -r * 0.4], [r, 0.0], [r, j], [0.0, j + r * 0.4]], ruas, Transform3D(Basis(x, y, x.cross(y)), a))


func selesai() -> ArrayMesh:
	st.index()
	return st.commit()


# --- Roda ---------------------------------------------------------------------------------------------------

## r = jari-jari luar, l = lebar ban. Sisi luar roda = +X. Roda tidak pernah lebih besar dari aslinya; ban lebar hanya
## bertambah 7% ke tiap sisi supaya tetap di dalam spatbor.
func roda(ban: String, pelek: String, r: float, l: float, hemat: bool) -> ArrayMesh:
	mulai()
	var n := 16 if hemat else 28
	if ban == "lebar":
		l *= 1.14
	var h := l * 0.5
	var rp := r * (0.66 if ban == "lebar" else 0.60)      # jari-jari pelek
	var dasar := r - (0.030 if ban == "tanah" else 0.0)
	pakai(KARET, 0.0, 0.92)
	var tapak := [[dasar, -h * 0.80], [dasar, h * 0.80]]
	if ban == "raya" and not hemat:      # alur memanjang
		tapak = [[dasar, -h * 0.80]]
		for g: float in [-0.42, 0.0, 0.42]:
			tapak += [[dasar, (g - 0.09) * h], [dasar - 0.014, (g - 0.06) * h], [dasar - 0.014, (g + 0.06) * h], [dasar, (g + 0.09) * h]]
		tapak.append([dasar, h * 0.80])
	putar([[rp, -h * 0.86], [lerpf(rp, dasar, 0.55), -h]] + tapak + [[lerpf(rp, dasar, 0.55), h], [rp, h * 0.86]], n)
	if ban == "tanah":      # tahu besar berselang-seling
		var nt := 12 if hemat else 18
		for i in nt:
			for s: float in [-1.0, 1.0]:
				var a := TAU * (i + (0.5 if s > 0.0 else 0.0)) / nt
				var b := Basis(Vector3.RIGHT, a)
				balok(Transform3D(b * Basis(Vector3.UP, s * 0.35), b * Vector3(s * h * 0.46, r - 0.020, 0)), Vector3(h * 0.80, 0.036, TAU * r / nt * 0.52))
	if ban == "lebar":
		pakai(Color("e9e6dc"), 0.0, 0.7)
		var rg := lerpf(rp, dasar, 0.40)
		putar([[rg + 0.014, h * 1.004], [rg - 0.014, h * 0.985]], n)
	if ban == "raya":
		pakai(Color("4a4d52"), 0.0, 0.8)
		putar([[rp + 0.034, h * 0.960], [rp + 0.012, h * 0.915]], n)
	_pelek(pelek, rp, h, n)
	return selesai()


func _pelek(m: String, r: float, h: float, n: int) -> void:
	var x := h * 0.80
	pakai(Color("8d9298"), 0.7, 0.35)
	putar([[r * 0.90, -h * 0.80], [r, -h * 0.86]], n)      # bibir dalam
	pakai(GELAP, 0.2, 0.7)
	putar([[0.0, -h * 0.5], [r * 0.92, -h * 0.5]], n)      # piringan rem, dilihat dari dalam
	putar([[r * 0.90, x * 0.12], [0.0, x * 0.12]], n)
	pakai(BESI if m != "krom" else Color("e4e7ea"), 0.85, 0.22)
	putar([[r * 0.90, x], [r * 0.88, x * 0.1]], n)          # dinding dalam pelek
	putar([[r, h * 0.88], [r * 0.90, x]], n)                 # bibir luar
	match m:
		"bintang":
			pakai(Color("d9dde1"), 0.8, 0.25)
			for i in 5:
				var b := Basis(Vector3.RIGHT, TAU * i / 5.0)
				for s: float in [-1.0, 1.0]:
					balok(Transform3D(b * Basis(Vector3.RIGHT, s * 0.17), b * Vector3(x * 0.72, r * 0.50, s * r * 0.045)), Vector3(h * 0.22, r * 0.86, r * 0.14))
			putar([[r * 0.27, x * 0.5], [r * 0.25, x * 0.98], [0.0, x * 1.02]], 12)
			pakai(Color("d9731a"), 0.2, 0.4)
			putar([[r * 0.12, x * 1.0], [r * 0.10, x * 1.08], [0.0, x * 1.08]], 10)
		"bunga":
			for i in 8:
				var a := TAU * i / 8.0
				pakai(Color("f4f1e6") if i % 2 == 0 else Color("f0b428"), 0.15, 0.35)
				putar([[r * 0.20, x * 0.4], [r * 0.19, x * 0.80], [r * 0.10, x * 0.90], [0.0, x * 0.92]], 10, Transform3D(Basis.IDENTITY, Vector3(0, cos(a), sin(a)) * r * 0.62))
			pakai(Color("c23a2a"), 0.2, 0.35)
			putar([[r * 0.34, x * 0.4], [r * 0.32, x * 0.86], [r * 0.18, x * 1.02], [0.0, x * 1.06]], 14)
		"jaring":
			pakai(Color("c9a24a"), 0.85, 0.28)
			for i in 10:
				for s: float in [-1.0, 1.0]:
					var b := Basis(Vector3.RIGHT, TAU * i / 10.0)
					balok(Transform3D(b * Basis(Vector3.RIGHT, s * 0.42), b * Vector3(x * (0.70 + s * 0.04), r * 0.56, 0)), Vector3(h * 0.10, r * 0.80, r * 0.055))
			putar([[r * 0.24, x * 0.4], [r * 0.22, x * 0.92], [0.0, x * 0.98]], 12)
		"krom":      # tutup penuh bertingkat
			pakai(Color("eef1f4"), 0.95, 0.10)
			putar([[r * 0.90, x * 0.70], [r * 0.80, x * 0.90], [r * 0.62, x * 0.78], [r * 0.56, x * 0.98], [r * 0.34, x * 0.90], [r * 0.30, x * 1.12], [r * 0.16, x * 1.22], [0.0, x * 1.24]], n)
		"kipas":
			for i in 10:      # bilah melengkung dua warna, rapat seperti kincir
				pakai([Color("2f7fc2"), Color("f2f0e8")][i % 2], 0.1, 0.32)
				for q in 6:
					var ra := r * (0.18 + 0.12 * q)
					var rb := r * (0.18 + 0.12 * (q + 1))
					var a := TAU * i / 10.0 + q * 0.13
					var b := a + 0.13
					var u := TAU / 10.0 * 0.94
					var tk := func(j: float, sd: float, dx: float) -> Vector3: return Vector3(x * (0.80 + dx), cos(sd) * j, sin(sd) * j)
					_muka(tk.call(ra, a, 0.10), tk.call(rb, b, 0.10), tk.call(rb, b + u, -0.10), tk.call(ra, a + u, -0.10), Vector3(1, 0, 0))
			pakai(BESI, 0.85, 0.25)
			putar([[r * 0.24, x * 0.4], [r * 0.22, x * 0.96], [0.0, x * 1.02]], 12)
		_:      # pelek baja standar: piringan berlubang
			pakai(Color("c3c7cc"), 0.55, 0.42)
			putar([[r * 0.89, x * 0.45], [r * 0.66, x * 0.62], [r * 0.40, x * 0.55], [r * 0.30, x * 0.86], [0.0, x * 0.90]], n)
			pakai(GELAP, 0.1, 0.8)
			for i in 8:
				var a := TAU * i / 8.0
				putar([[r * 0.085, x * 0.62], [0.0, x * 0.655]], 8, Transform3D(Basis.IDENTITY, Vector3(0, cos(a), sin(a)) * r * 0.70))
	if m != "krom" and m != "kipas":      # baut roda
		pakai(Color("85898e"), 0.8, 0.4)
		for i in 6:
			var a := TAU * i / 6.0
			putar([[r * 0.035, x * 0.80], [r * 0.035, x * 1.02], [0.0, x * 1.03]], 6, Transform3D(Basis.IDENTITY, Vector3(0, cos(a), sin(a)) * r * 0.20))


# --- Badan: bumper, lampu, bendera, corong klakson ------------------------------------------------------------

## Semua hiasan badan menurut pilihan pemain dalam satu mesh (null bila tidak ada).
func badan(d: Dictionary, g: Dictionary, hemat := false) -> ArrayMesh:
	mulai()
	var ada := false
	if str(g.get("bumper", "")) in BUMPER and str(g.get("bumper", "")) != "":
		bumper(d.depan, g.bumper)
		ada = true
	if g.get("bendera", false):
		_bendera(d)
		ada = true
	if g.get("lampu_atap", false):
		_lampu_atap(Vector3(d.aksesori.atap[0], d.aksesori.atap[1], d.aksesori.atap[2]))
		ada = true
	if g.get("lampu_kabut", false):
		_lampu_kabut(d.depan)
		ada = true
	if g.get("lampu_samping", false):
		_lampu_samping(d, str(g.get("lampu_warna", "kuning")), hemat)
		ada = true
	if str(g.get("klakson", "")) in KLAKSON and str(g.get("klakson", "")) != "":
		var u: Array = d.aksesori.atap
		var c: Array = d.aksesori.corong      # [mundur dari lampu, tinggi atap di dudukan, tinggi corong dari atap]
		corong(Vector3(u[0], float(c[1]) + float(c[2]), float(u[2]) + float(c[0])), g.klakson, 1.0, float(c[1]))
		ada = true
	return selesai() if ada else null


func _bulat_lampu(p: Vector3, r: float, w: Color, t := 0.05) -> void:
	var b := Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), p)      # menghadap ke depan (-Z)
	pakai(Color("2a2c30"), 0.5, 0.4)
	putar([[r * 0.7, -t], [r * 1.12, -t * 0.2], [r * 1.12, t * 0.6], [r, t * 0.62]], 14, b)
	pakai(w, 0.0, 0.2, 1.0)
	putar([[r, t * 0.55], [r * 0.6, t * 0.85], [0.0, t * 0.95]], 14, b)


## u = [tinggi tengah bumper, z paling depan, setengah lebar]
func bumper(u: Array, m: String) -> void:
	var y: float = u[0]
	var z: float = u[1]
	var w: float = u[2]
	match m:
		"tanduk":      # pipa besi: palang bawah, dua tegak, lengkung atas
			pakai(Color("33363b"), 0.6, 0.38)
			var a := z - 0.10
			pipa([Vector3(-w * 0.98, y - 0.02, z + 0.16), Vector3(-w * 0.86, y - 0.02, a), Vector3(w * 0.86, y - 0.02, a), Vector3(w * 0.98, y - 0.02, z + 0.16)], 0.055, 10)
			pipa([Vector3(-w * 0.80, y - 0.17, a + 0.02), Vector3(w * 0.80, y - 0.17, a + 0.02)], 0.035, 8)
			pakai(BESI, 0.85, 0.22)
			var t := y + 0.36
			pipa([Vector3(-w * 0.52, y - 0.02, a), Vector3(-w * 0.50, t - 0.08, a - 0.01), Vector3(-w * 0.42, t, a - 0.01), Vector3(w * 0.42, t, a - 0.01), Vector3(w * 0.50, t - 0.08, a - 0.01), Vector3(w * 0.52, y - 0.02, a)], 0.038, 10)
			pipa([Vector3(-w * 0.50, y + 0.16, a), Vector3(w * 0.50, y + 0.16, a)], 0.024, 8)
			for s: float in [-1.0, 1.0]:
				pipa([Vector3(s * w * 0.18, y - 0.02, a), Vector3(s * w * 0.18, t, a - 0.01)], 0.024, 8)
		"krom":
			pakai(Color("c4cad1"), 0.75, 0.16)
			var lk: Array[Vector3] = []
			for i in 9:      # melengkung ke belakang di ujung
				var x := -1.0 + i * 0.25
				lk.append(Vector3(x * w * 1.02, 0, z - 0.10 + 0.20 * pow(absf(x), 4.0)))
			for i in 8:
				var p := lk[i]
				var q := lk[i + 1]
				var ax := (q - p).normalized()
				var b := Basis(ax, Vector3.UP, ax.cross(Vector3.UP))
				var j := p.distance_to(q) + 0.012
				balok(Transform3D(b, (p + q) * 0.5 + Vector3.UP * y), Vector3(j, 0.15, 0.06))
				balok(Transform3D(b, (p + q) * 0.5 + Vector3(0, y + 0.10, 0.02)), Vector3(j, 0.035, 0.05))
				balok(Transform3D(b, (p + q) * 0.5 + Vector3(0, y - 0.10, 0.02)), Vector3(j, 0.035, 0.05))
			for s: float in [-1.0, 1.0]:
				putar([[0.0, -0.13], [0.045, -0.10], [0.055, 0.0], [0.045, 0.10], [0.0, 0.13]], 12, Transform3D(Basis(Vector3.UP, Vector3.RIGHT, Vector3.FORWARD), Vector3(s * w * 0.42, y, z - 0.15)))
		"lampu":
			pakai(Color("26292e"), 0.35, 0.5)
			balok(Transform3D(Basis.IDENTITY, Vector3(0, y, z - 0.05)), Vector3(w * 1.90, 0.20, 0.12))
			for s: float in [-1.0, 1.0]:
				balok(Transform3D(Basis(Vector3.UP, -s * 0.55), Vector3(s * w * 0.95, y, z + 0.03)), Vector3(w * 0.22, 0.20, 0.10))
			pakai(Color("d9731a"), 0.2, 0.4)
			balok(Transform3D(Basis.IDENTITY, Vector3(0, y - 0.115, z - 0.06)), Vector3(w * 1.70, 0.03, 0.12))
			for x: float in [-0.72, -0.44, 0.44, 0.72]:
				_bulat_lampu(Vector3(x * w, y + 0.015, z - 0.13), 0.068, Color("fff0c0"))
		"ceria":      # balok berwarna-warni
			var wr := [Color("e0452f"), Color("f2b01e"), Color("2f9e57"), Color("2f7fc2")]
			for i in 12:
				var x := (i - 5.5) / 6.0
				pakai(wr[i % 4], 0.1, 0.35)
				balok(Transform3D(Basis(Vector3.UP, -signf(x) * smoothstep(0.6, 0.95, absf(x)) * 0.5), Vector3(x * w * 0.98, y, z - 0.06 + 0.10 * pow(absf(x), 6.0))), Vector3(w * 0.170, 0.16, 0.09))
			pakai(Color("f4f1e8"), 0.1, 0.35)
			for q: float in [0.095, -0.095]:
				balok(Transform3D(Basis.IDENTITY, Vector3(0, y + q, z - 0.055)), Vector3(w * 1.80, 0.03, 0.10))


func _bendera(d: Dictionary) -> void:
	var u: Array = d.aksesori.bendera
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * float(u[0]), u[1], u[2])
		pakai(Color("c8ccd0"), 0.6, 0.4)
		balok(Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.28), Vector3(0.012, 0.56, 0.012))
		pakai(Color("c01018"))
		balok(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.50, 0.13)), Vector3(0.006, 0.08, 0.25))
		pakai(Color("f2f2ee"))
		balok(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.42, 0.13)), Vector3(0.006, 0.08, 0.25))


func _lampu_atap(p: Vector3) -> void:
	# p = permukaan atap; rel bertumpu pada empat kaki yang tertanam ke atap
	pakai(Color("16171a"), 0.3, 0.5)
	for x: float in [-0.46, -0.17, 0.17, 0.46]:
		balok(Transform3D(Basis.IDENTITY, p + Vector3(x, -0.010, 0.0)), Vector3(0.05, 0.13, 0.08))
	p.y += 0.055
	balok(Transform3D(Basis.IDENTITY, p), Vector3(1.15, 0.05, 0.09))
	for i in 6:
		var x := -0.46 + i * 0.184
		pakai(Color("202226"), 0.3, 0.5)
		balok(Transform3D(Basis.IDENTITY, p + Vector3(x, 0.055, 0)), Vector3(0.155, 0.10, 0.08))
		pakai(Color("fff2cc"), 0.0, 0.2, 1.0)
		balok(Transform3D(Basis.IDENTITY, p + Vector3(x, 0.055, -0.045)), Vector3(0.135, 0.08, 0.012))


func _lampu_kabut(u: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * float(u[2]) * 0.62, float(u[0]) - 0.21, float(u[1]) - 0.02)
		pakai(Color("2a2c30"), 0.4, 0.5)
		balok(Transform3D(Basis.IDENTITY, p + Vector3(0, 0.09, 0.05)), Vector3(0.04, 0.10, 0.06))
		_bulat_lampu(p, 0.072, Color("ffc83a"), 0.06)


static func warna_hias(n: String) -> Array:
	return {"kuning": [Color("ffb52e")], "hijau": [Color("3fd06a")], "biru": [Color("4aa8ff")], "ungu": [Color("b06cff")], "putih": [Color("fff4dc")],
		"pelangi": [Color("ff8a5a"), Color("ffc93a"), Color("66d47a"), Color("5ab4ff"), Color("b98cff")]}.get(n, [Color("ffb52e")])


## Deret lampu kecil di sepanjang sisi: di bawah bak truk, atau di antara roda pickup.
func _lampu_samping(d: Dictionary, wn: String, hemat: bool) -> void:
	var w := warna_hias(wn)
	var truk: bool = d.kelas == "truk"
	var x: float = float(d.bak.get("luar", float(d.bak.lebar) * 0.5 + 0.09)) + 0.012 if truk else float(d.gandar[0].x) + 0.115
	var y: float = float(d.bak.lantai) - 0.03 if truk else float(d.gandar[0].jari) + 0.02
	var z0: float = float(d.bak.depan) + 0.12 if truk else float(d.gandar[0].z) + float(d.gandar[0].jari) + 0.22
	var z1: float = float(d.bak.belakang) - 0.12 if truk else float(d.gandar[1].z) - float(d.gandar[1].jari) - 0.22
	var n := clampi(int((z1 - z0) / 0.36), 4, 8 if hemat else 12)
	for s: float in [-1.0, 1.0]:
		pakai(Color("2a2c30"), 0.4, 0.5)
		balok(Transform3D(Basis.IDENTITY, Vector3(s * x, y, (z0 + z1) * 0.5)), Vector3(0.022, 0.030, z1 - z0 + 0.12))
		for i in n:
			var f := i / float(n - 1)
			pakai(w[i % w.size()], 0.0, 0.25, 2.0, f)
			balok(Transform3D(Basis.IDENTITY, Vector3(s * (x + 0.020), y, lerpf(z0, z1, f))), Vector3(0.034, 0.062, 0.105))


## Corong klakson angin di atas kabin: satu besar (truk) atau tiga sampai lima berjajar (telolet).
func corong(p: Vector3, m: String, skala := 1.0, atap := -1.0) -> void:
	var isi: Array = {"truk": [[0.0, 1.25]], "telolet_1": [[-0.17, 0.8], [0.0, 1.0], [0.17, 1.2]], "telolet_2": [[-0.24, 0.7], [-0.08, 0.85], [0.08, 1.0], [0.24, 1.15]],
		"telolet_3": [[-0.32, 0.65], [-0.16, 0.8], [0.0, 0.95], [0.16, 1.1], [0.32, 1.25]]}.get(m, [[0.0, 0.6]])
	var w: Color = {"truk": Color("d5dade"), "telolet_1": Color("e8b53a"), "telolet_2": Color("e0573a"), "telolet_3": Color("3f9ad0")}.get(m, Color("b9bec4"))
	pakai(Color("2a2c30"), 0.4, 0.5)
	balok(Transform3D(Basis.IDENTITY, p + Vector3(0, -0.034, 0.10) * skala), Vector3(0.12 + 0.17 * isi.size(), 0.05, 0.05) * skala)
	if atap > 0.0:      # kaki penyangga dari palang ke atap
		var lb: float = 0.045 + 0.085 * isi.size()
		for x: float in [-lb, lb]:
			var t0 := p + Vector3(x, -0.034, 0.10)      # palang menjepit pangkal corong
			balok(Transform3D(Basis.IDENTITY, Vector3(t0.x, (t0.y + atap - 0.07) * 0.5, t0.z)), Vector3(0.035, t0.y - atap + 0.07, 0.05))
			balok(Transform3D(Basis.IDENTITY, Vector3(t0.x, atap - 0.005, t0.z)), Vector3(0.09, 0.03, 0.11))
	for q: Array in isi:
		var l: float = 0.36 * float(q[1]) * skala
		pakai(w, 0.35, 0.28)
		var b := Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), p + Vector3(float(q[0]) * skala, 0, 0.14 * skala))
		var r := 0.072 * skala
		putar([[0.0, -0.06 * skala], [r * 0.45, -0.05 * skala], [r * 0.45, 0.0], [r * 0.24, 0.02 * skala], [r * 0.34, l * 0.62], [r * 0.62, l * 0.86], [r, l]], 14, b)
		pakai(w.darkened(0.28), 0.1, 0.6)
		putar([[r, l], [r * 0.55, l * 0.86], [0.0, l * 0.70]], 14, b)


static func bahan() -> ShaderMaterial:
	var b := ShaderMaterial.new()
	b.shader = load("res://games/juragan_cargo/shader/variasi.gdshader")
	return b
