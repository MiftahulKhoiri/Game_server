extends RefCounted
## Gambar vektor makhluk hidup untuk proyek ekosistem & klasifikasi. p = tengah, s = 1 kira-kira selebar 100 px.

const G := preload("res://games/education_smp/scripts/proyek/gambar.gd")


static func gambar(c: CanvasItem, id: String, p: Vector2, s := 1.0, t := 0.0) -> void:
	c.draw_set_transform(p, 0.0, Vector2(s, s))
	match id:
		"tikus": _tikus(c, t)
		"ular": _ular(c, t)
		"elang": _elang(c, t)
		"katak": _katak(c)
		"ikan": _ikan(c, t)
		"kupu": _kupu(c, t)
		"laba": _laba(c)
		"siput": _siput(c)
		"kelelawar": _kelelawar(c, t)
		"ayam": _ayam(c)
		"cacing": _cacing(c, t)
		"belalang": _belalang(c)
		"penyu": _penyu(c)
		"padi": _padi(c, t)
		"paku": _paku(c)
		"jamur": _jamur(c)
	c.draw_set_transform(Vector2.ZERO)


static func _mata(c: CanvasItem, p: Vector2, r := 3.5) -> void:
	G.bulat(c, p, r, Color("1c1a1a"))
	G.bulat(c, p + Vector2(r * 0.3, -r * 0.35), r * 0.35, Color.WHITE)


static func _tikus(c: CanvasItem, t: float) -> void:
	var w := Color("8c8078")
	G.jalur(c, G.kurva(Vector2(-30, 10), Vector2(-58, 14 + sin(t * 5) * 4), Vector2(-52, -14), 10), Color("c99a8f"), 3.5)
	G.elips(c, Vector2(-8, 2), 30, 18, w)
	G.elips(c, Vector2(24, -2), 17, 12, w.lightened(0.06), 0.15)
	G.poli(c, PackedVector2Array([Vector2(30, -11), Vector2(46, 2), Vector2(30, 9)]), w.lightened(0.06))
	G.bulat(c, Vector2(16, -14), 8, w.darkened(0.1))
	G.bulat(c, Vector2(16, -14), 5, Color("d8a69c"))
	G.bulat(c, Vector2(46, 2), 3, Color("5b3d3a"))
	_mata(c, Vector2(29, -5), 2.8)
	for i in 2:
		G.garis(c, Vector2(40, 4), Vector2(54, 1 + i * 7), Color(0.2, 0.2, 0.2, 0.6), 1)
	for x in [-20, 2, 16]:
		G.garis(c, Vector2(x, 14), Vector2(x + 5, 20), Color("c99a8f"), 4, true)


static func _ular(c: CanvasItem, t: float) -> void:
	var a := PackedVector2Array()
	for i in 25:
		var x := -46.0 + i * 3.4
		a.append(Vector2(x, 8 + sin(i * 0.62 + t * 2.0) * 9.0 * (1.0 - i / 40.0)))
	var ujung := a[24]
	a.append(ujung + Vector2(8, -10))
	G.jalur(c, a, Color("4d6b2f"), 11)
	G.jalur(c, a, Color("83a24a"), 6)
	for i in range(2, 24, 3):
		G.bulat(c, a[i], 2.2, Color("31461f"))
	var k := ujung + Vector2(12, -14)
	G.elips(c, k, 11, 7.5, Color("5d7d38"), -0.2)
	_mata(c, k + Vector2(3, -3), 2.4)
	G.garis(c, k + Vector2(10, 0), k + Vector2(19, -1 + sin(t * 9) * 1.5), Color("d0433b"), 1.6)


static func _elang(c: CanvasItem, t: float) -> void:
	var g := sin(t * 3.0) * 12.0
	var w := Color("6e4a2f")
	for k in [-1.0, 1.0]:
		G.poli(c, PackedVector2Array([Vector2(k * 5, -6), Vector2(k * 26, -17 - g * 0.6), Vector2(k * 54, -10 - g), Vector2(k * 46, -3 - g * 0.8), Vector2(k * 42, 2 - g * 0.7), Vector2(k * 32, 4 - g * 0.5), Vector2(k * 18, 6), Vector2(k * 5, 8)]), w if k < 0 else w.lightened(0.07))
		G.poli(c, PackedVector2Array([Vector2(k * 40, -10 - g * 0.85), Vector2(k * 58, -10 - g), Vector2(k * 50, -4 - g * 0.9), Vector2(k * 42, -2 - g * 0.8)]), w.darkened(0.3))
	G.poli(c, PackedVector2Array([Vector2(-5, 12), Vector2(-12, 32), Vector2(0, 28), Vector2(12, 32), Vector2(5, 12)]), Color("d8c4a0"))
	G.elips(c, Vector2(0, 4), 8, 17, w.lightened(0.1))
	G.bulat(c, Vector2(0, -14), 7.5, Color("f0e6d2"))
	G.poli(c, PackedVector2Array([Vector2(-3, -20), Vector2(3, -20), Vector2(0, -27)]), Color("f0b13a"))
	_mata(c, Vector2(-3.5, -16), 1.6)
	_mata(c, Vector2(3.5, -16), 1.6)


static func _katak(c: CanvasItem) -> void:
	var w := Color("5f9e3f")
	for k in [-1.0, 1.0]:
		G.elips(c, Vector2(k * 27, 14), 17, 10, w.darkened(0.15), k * 0.5)
		G.garis(c, Vector2(k * 32, 22), Vector2(k * 44, 25), w.darkened(0.15), 6, true)
		G.garis(c, Vector2(k * 14, 14), Vector2(k * 16, 26), w.darkened(0.08), 6, true)
	G.elips(c, Vector2(0, 4), 28, 22, w)
	G.elips(c, Vector2(0, 13), 20, 12, Color("dfe8b0"))
	for k in [-1.0, 1.0]:
		G.bulat(c, Vector2(k * 14, -17), 9, w)
		G.bulat(c, Vector2(k * 14, -17), 6.5, Color("f5dc79"))
		_mata(c, Vector2(k * 14, -17), 3.6)
	G.jalur(c, G.kurva(Vector2(-18, -1), Vector2(0, 9), Vector2(18, -1), 10), Color("2f5a22"), 2)


static func _ikan(c: CanvasItem, t: float) -> void:
	var e := sin(t * 4) * 4
	var w := Color("e58a3a")
	G.poli(c, PackedVector2Array([Vector2(-26, 0), Vector2(-50, -17 + e), Vector2(-43, 0), Vector2(-50, 17 + e)]), w.darkened(0.12))
	G.poli(c, PackedVector2Array([Vector2(-12, -14), Vector2(2, -30), Vector2(20, -14)]), w.darkened(0.12))
	G.elips(c, Vector2(4, 0), 36, 18, w)
	G.elips(c, Vector2(8, 7), 26, 9, w.lightened(0.35))
	for i in 3:
		for j in 3:
			G.jalur(c, G.titik_elips(Vector2(-16 + i * 11, -6 + j * 7), 5, 4, -1.3, 1.3, 6), w.darkened(0.2), 1.3)
	G.jalur(c, G.titik_elips(Vector2(16, 0), 6, 12, -1.3, 1.3, 8), w.darkened(0.3), 2)
	G.poli(c, PackedVector2Array([Vector2(6, 6), Vector2(-6, 18), Vector2(10, 14)]), w.darkened(0.15))
	_mata(c, Vector2(28, -4), 3.6)


static func _kupu(c: CanvasItem, t: float) -> void:
	var l := 0.82 + 0.18 * sin(t * 6)
	for k in [-1.0, 1.0]:
		G.elips(c, Vector2(k * 23 * l, -13), 23 * l, 17, Color("e0694a"), k * -0.5)
		G.elips(c, Vector2(k * 18 * l, 15), 16 * l, 13, Color("f2b33d"), k * 0.6)
		G.elips(c, Vector2(k * 26 * l, -15), 11 * l, 8, Color("ffe1a8"), k * -0.5)
		G.bulat(c, Vector2(k * 19 * l, 15), 4.5, Color("7a3329"))
		G.jalur(c, G.kurva(Vector2(k * 2, -20), Vector2(k * 5, -33), Vector2(k * 13, -36), 6), Color("33251f"), 2)
		G.bulat(c, Vector2(k * 13, -36), 2, Color("33251f"))
	G.elips(c, Vector2(0, 2), 4, 21, Color("33251f"))
	G.bulat(c, Vector2(0, -20), 5, Color("33251f"))


static func _laba(c: CanvasItem) -> void:
	var w := Color("5a4436")
	for k in [-1.0, 1.0]:
		for i in 4:
			var a := Vector2(k * 7, -6 + i * 3.5)
			var lt := Vector2(k * (27 + (i % 3) * 3), -26 + i * 13)
			var uj := Vector2(k * (43 - absf(i - 1.5) * 4), -12 + i * 14)
			G.jalur(c, PackedVector2Array([a, lt, uj]), w.darkened(0.15), 3.2)
	G.elips(c, Vector2(0, 14), 16, 18, w)
	for i in 3:
		G.elips(c, Vector2(0, 6 + i * 7), 9 - i * 2, 2, Color("d9b36a"))
	G.bulat(c, Vector2(0, -8), 11, w.lightened(0.1))
	for x in [-5.0, -1.8, 1.8, 5.0]:
		G.bulat(c, Vector2(x, -13), 1.8, Color("171211"))


static func _siput(c: CanvasItem) -> void:
	var w := Color("d3b98c")
	G.poli(c, PackedVector2Array([Vector2(-42, 24), Vector2(-20, 14), Vector2(18, 14), Vector2(27, -4), Vector2(38, -6), Vector2(43, 4), Vector2(36, 24)]), w)
	G.garis(c, Vector2(33, -4), Vector2(31, -21), w, 3, true)
	G.garis(c, Vector2(39, -3), Vector2(43, -19), w, 3, true)
	_mata(c, Vector2(31, -22), 2.6)
	_mata(c, Vector2(43, -20), 2.6)
	G.bulat(c, Vector2(-6, -4), 24, Color("9a6236"))
	var sp := PackedVector2Array()
	for i in 40:
		sp.append(Vector2(-6, -4) + Vector2(22 - i * 0.54, 0).rotated(0.9 - i * 0.38))
	G.jalur(c, sp, Color("e3ba7e"), 4)


static func _kelelawar(c: CanvasItem, t: float) -> void:
	var g := sin(t * 5.0) * 5
	var w := Color("4f4048")
	for k in [-1.0, 1.0]:
		G.poli(c, PackedVector2Array([Vector2(k * 6, -6), Vector2(k * 26, -24 - g), Vector2(k * 54, -8 - g), Vector2(k * 46, 6), Vector2(k * 35, 0), Vector2(k * 27, 12), Vector2(k * 17, 5), Vector2(k * 7, 16)]), w)
		for u in [Vector2(k * 46, 6), Vector2(k * 27, 12)]:
			G.garis(c, Vector2(k * 26, -23 - g), u, w.lightened(0.2), 1.6)
		G.poli(c, PackedVector2Array([Vector2(k * 2, -18), Vector2(k * 11, -34), Vector2(k * 12, -14)]), Color("6f5743"))
	G.elips(c, Vector2(0, 5), 10, 17, Color("7f6550"))
	G.bulat(c, Vector2(0, -13), 11, Color("8f7259"))
	G.elips(c, Vector2(0, -8), 5, 3.5, Color("c59c80"))
	_mata(c, Vector2(-4.5, -15), 2.2)
	_mata(c, Vector2(4.5, -15), 2.2)


static func _ayam(c: CanvasItem) -> void:
	for i in 4:
		G.jalur(c, G.kurva(Vector2(-22, 2), Vector2(-42, -30 + i * 6), Vector2(-50, -10 + i * 9), 8), [Color("22463c"), Color("2f6b58"), Color("173129"), Color("3a7d65")][i], 6)
	G.elips(c, Vector2(-4, 6), 26, 18, Color("b5502c"))
	G.poli(c, PackedVector2Array([Vector2(2, 2), Vector2(14, -28), Vector2(27, -26), Vector2(23, 8)]), Color("e39a3b"))
	G.elips(c, Vector2(-9, 5), 16, 10, Color("7e331d"), 0.2)
	G.bulat(c, Vector2(21, -28), 9, Color("e39a3b"))
	for i in 3:
		G.bulat(c, Vector2(14 + i * 6, -38 - (i % 2) * 2), 4.5, Color("d6322c"))
	G.elips(c, Vector2(26, -17), 3.5, 6, Color("d6322c"))
	G.poli(c, PackedVector2Array([Vector2(28, -31), Vector2(39, -26), Vector2(28, -23)]), Color("f2c14e"))
	_mata(c, Vector2(23, -29), 2.4)
	for x in [-8, 6]:
		G.garis(c, Vector2(x, 20), Vector2(x + 1, 36), Color("e0a93a"), 3)
		for k in [-6, 0, 7]:
			G.garis(c, Vector2(x + 1, 36), Vector2(x + 1 + k, 39), Color("e0a93a"), 2.4)


static func _cacing(c: CanvasItem, t: float) -> void:
	var a := PackedVector2Array()
	for i in 24:
		a.append(Vector2(-42 + i * 3.6, sin(i * 0.42 + t) * 14))
	G.jalur(c, a, Color("b9695b"), 13)
	G.bulat(c, a[0], 6.4, Color("b9695b"))
	G.bulat(c, a[23], 6.4, Color("b9695b"))
	for i in range(1, 23):
		if i < 14 or i > 17:
			var d := (a[i + 1] - a[i - 1]).normalized().orthogonal() * 6
			c.draw_line(a[i] - d, a[i] + d, Color("94493f"), 1.2, true)
	G.jalur(c, a.slice(14, 18), Color("dd9384"), 14)


static func _belalang(c: CanvasItem) -> void:
	var w := Color("6faa3c")
	G.jalur(c, PackedVector2Array([Vector2(-4, 6), Vector2(-24, -24), Vector2(-38, 24), Vector2(-45, 25)]), w.darkened(0.15), 4.5)
	for x in [4, 17]:
		G.jalur(c, PackedVector2Array([Vector2(x, 8), Vector2(x + 7, 16), Vector2(x + 5, 25)]), w.darkened(0.2), 3)
	G.poli(c, PackedVector2Array([Vector2(-44, 4), Vector2(18, -9), Vector2(27, 4), Vector2(16, 11), Vector2(-30, 9)]), w)
	G.poli(c, PackedVector2Array([Vector2(-47, -1), Vector2(14, -11), Vector2(12, 0)]), Color("a6c95f"))
	G.elips(c, Vector2(29, -5), 9, 11, w.lightened(0.08), -0.2)
	_mata(c, Vector2(31, -9), 3)
	G.jalur(c, G.kurva(Vector2(32, -14), Vector2(38, -34), Vector2(50, -34), 8), w.darkened(0.3), 1.8)
	G.jalur(c, G.kurva(Vector2(30, -15), Vector2(30, -36), Vector2(40, -42), 8), w.darkened(0.3), 1.8)


static func _penyu(c: CanvasItem) -> void:
	var w := Color("8fb08a")
	G.elips(c, Vector2(24, 12), 9, 21, w, -0.7)
	G.elips(c, Vector2(-28, 12), 6, 13, w, 0.7)
	G.elips(c, Vector2(40, -8), 12, 9, w)
	_mata(c, Vector2(44, -10), 2.6)
	G.poli(c, G.titik_elips(Vector2(-2, 6), 37, 28, PI, TAU, 18), Color("5f6f3a"))
	G.elips(c, Vector2(-2, 6), 37, 6, Color("d7cf9a"))
	for x in [-22, -2, 18]:
		G.jalur(c, PackedVector2Array([Vector2(x - 8, -1), Vector2(x - 5, -12), Vector2(x + 5, -12), Vector2(x + 8, -1), Vector2(x - 8, -1)]), Color("36431f"), 2)


static func _padi(c: CanvasItem, t: float) -> void:
	for i in 6:
		var k := (i - 2.5) * 8.0
		var g := sin(t * 1.4 + i) * 2
		var a := G.kurva(Vector2(k * 0.2, 38), Vector2(k * 0.5, -8), Vector2(k * 1.9 + g, -22 - (i % 2) * 8), 12)
		G.jalur(c, a, Color("5f9f42"), 3.2)
		if i % 2 == 0:
			var u := a[12]
			for j in 6:
				G.elips(c, u + Vector2(signf(k) * j * 2.6 + g * 0.3, j * 4.6), 2.6, 4.2, Color("e2b740"), signf(k) * -0.4)
	for k in [-1.0, 1.0]:
		for i in 3:
			G.garis(c, Vector2(0, 38), Vector2(k * (5 + i * 5), 46 - i * 2), Color("a98a5a"), 1.6)


static func _paku(c: CanvasItem) -> void:
	for i in 5:
		var ax := (i - 2) * 19.0
		var tl := G.kurva(Vector2(0, 40), Vector2(ax * 0.5, -14), Vector2(ax * 2.0, -20 + absf(i - 2.0) * 10), 11)
		G.jalur(c, tl, Color("356b36"), 2.4)
		for j in range(3, 12):
			var arah := (tl[j] - tl[j - 1]).normalized()
			for k in [-1.0, 1.0]:
				G.garis(c, tl[j], tl[j] + (arah * 0.5 + arah.orthogonal() * k).normalized() * (13 - j), Color("4f9348"), 3.2)
	G.jalur(c, PackedVector2Array([Vector2(8, 38), Vector2(13, 14), Vector2(19, 9), Vector2(23, 14), Vector2(18, 18)]), Color("6fae58"), 3.4)


static func _jamur(c: CanvasItem) -> void:
	for d in [[Vector2(-20, 12), 0.62], [Vector2(8, 0), 1.0]]:
		var p: Vector2 = d[0]
		var s: float = d[1]
		G.poli(c, PackedVector2Array([p + Vector2(-7, -8) * s, p + Vector2(7, -8) * s, p + Vector2(10, 38) * s, p + Vector2(-10, 38) * s]), Color("f0e4cc"))
		G.poli(c, G.titik_elips(p + Vector2(0, -2) * s, 33 * s, 32 * s, PI, TAU, 18), Color("b9663c"))
		G.elips(c, p + Vector2(0, -2) * s, 33 * s, 6 * s, Color("e8c9a0"))
		for q in [Vector2(-14, -14), Vector2(4, -23), Vector2(17, -11)]:
			G.elips(c, p + q * s, 5 * s, 3.6 * s, Color("f2dcb8"))
