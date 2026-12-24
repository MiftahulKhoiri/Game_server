extends Control
## Ikon vektor gambar sendiri (tanpa berkas gambar). Pakai: Ikon.new("peta", warna, ukuran).

var nama := ""
var warna := Color("f3f6f4")
var latar := Color(0, 0, 0, 0)
var dalam := Color("13262f")


func _init(n := "", w := Color("f3f6f4"), uk := 40.0, l := Color(0, 0, 0, 0)) -> void:
	nama = n
	warna = w
	latar = l
	custom_minimum_size = Vector2(uk, uk)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func atur(n: String) -> void:
	nama = n
	queue_redraw()


func _draw() -> void:
	var u := minf(size.x, size.y)
	var c := size * 0.5
	if latar.a > 0.0:
		var sb := StyleBoxFlat.new()
		sb.bg_color = latar
		sb.set_corner_radius_all(int(u * 0.26))
		draw_style_box(sb, Rect2(c - Vector2(u, u) * 0.5, Vector2(u, u)))
		u *= 0.62
	gambar(self, nama, c, u * 0.5, warna, latar if latar.a > 0.0 else dalam)


static func _p(k: CanvasItem, c: Vector2, r: float, a: Array, w: Color) -> void:
	var o := PackedVector2Array()
	for i in range(0, a.size(), 2):
		o.append(c + Vector2(a[i], a[i + 1]) * r)
	k.draw_colored_polygon(o, w)


static func _g(k: CanvasItem, c: Vector2, r: float, a: Array, w: Color, t := 0.16) -> void:
	var o := PackedVector2Array()
	for i in range(0, a.size(), 2):
		o.append(c + Vector2(a[i], a[i + 1]) * r)
	k.draw_polyline(o, w, r * t, true)


## g = warna bagian dalam (lubang) ikon; samakan dengan warna di belakangnya.
static func gambar(k: CanvasItem, n: String, c: Vector2, r: float, w: Color, g := Color("13262f")) -> void:
	match n:
		"misi":
			_p(k, c, r, [-0.62, -0.95, -0.42, -0.95, -0.42, 0.95, -0.62, 0.95], w)
			_p(k, c, r, [-0.42, -0.85, 0.75, -0.85, 0.42, -0.4, 0.75, 0.08, -0.42, 0.08], w)
		"peta":
			_p(k, c, r, [-0.95, -0.55, -0.35, -0.8, -0.35, 0.6, -0.95, 0.85], w)
			_p(k, c, r, [-0.27, -0.8, 0.27, -0.55, 0.27, 0.85, -0.27, 0.6], Color(w, 0.65))
			_p(k, c, r, [0.35, -0.55, 0.95, -0.8, 0.95, 0.6, 0.35, 0.85], w)
		"belajar":
			_p(k, c, r, [-0.95, -0.6, -0.5, -0.72, -0.06, -0.5, -0.06, 0.72, -0.5, 0.5, -0.95, 0.6], w)
			_p(k, c, r, [0.95, -0.6, 0.5, -0.72, 0.06, -0.5, 0.06, 0.72, 0.5, 0.5, 0.95, 0.6], w)
		"lab":
			_g(k, c, r, [-0.3, -0.85, 0.3, -0.85], w)
			_g(k, c, r, [-0.2, -0.85, -0.2, -0.25, -0.75, 0.8, 0.75, 0.8, 0.2, -0.25, 0.2, -0.85], w, 0.15)
			_p(k, c, r, [-0.42, 0.25, 0.42, 0.25, 0.68, 0.76, -0.68, 0.76], w)
		"album":
			_p(k, c, r, [-0.95, -0.45, -0.45, -0.45, -0.28, -0.75, 0.28, -0.75, 0.45, -0.45, 0.95, -0.45, 0.95, 0.75, -0.95, 0.75], w)
			k.draw_circle(c + Vector2(0, 0.12) * r, r * 0.42, g)
			k.draw_circle(c + Vector2(0, 0.12) * r, r * 0.24, w)
		"tas":
			k.draw_arc(c + Vector2(0, -0.55) * r, r * 0.32, PI, TAU, 16, w, r * 0.15, true)
			_p(k, c, r, [-0.6, -0.55, 0.6, -0.55, 0.78, -0.2, 0.78, 0.88, -0.78, 0.88, -0.78, -0.2], w)
			_p(k, c, r, [-0.45, 0.2, 0.45, 0.2, 0.45, 0.62, -0.45, 0.62], g)
		"laporan":
			_p(k, c, r, [-0.85, 0.1, -0.45, 0.1, -0.45, 0.85, -0.85, 0.85], w)
			_p(k, c, r, [-0.2, -0.35, 0.2, -0.35, 0.2, 0.85, -0.2, 0.85], w)
			_p(k, c, r, [0.45, -0.85, 0.85, -0.85, 0.85, 0.85, 0.45, 0.85], w)
		"setelan":
			for i in 3:
				var y := (-0.55 + i * 0.55) * r
				k.draw_line(c + Vector2(-0.85 * r, y), c + Vector2(0.85 * r, y), w, r * 0.14, true)
				k.draw_circle(c + Vector2([0.35, -0.35, 0.15][i] * r, y), r * 0.22, w)
		"uang", "tabungan":
			k.draw_circle(c, r * 0.88, w)
			k.draw_circle(c, r * 0.66, g)
			_p(k, c, r, [-0.12, -0.4, 0.12, -0.4, 0.12, 0.4, -0.12, 0.4], w)
			_p(k, c, r, [-0.3, -0.12, 0.3, -0.12, 0.3, 0.12, -0.3, 0.12], w)
		"bintang", "xp":
			var o := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + i * PI / 5
				o.append(c + Vector2(cos(a), sin(a)) * r * (0.95 if i % 2 == 0 else 0.42))
			k.draw_colored_polygon(o, w)
		"energi":
			_p(k, c, r, [0.2, -0.95, -0.6, 0.15, -0.05, 0.15, -0.2, 0.95, 0.6, -0.18, 0.06, -0.18], w)
		"kepercayaan":
			k.draw_circle(c + Vector2(-0.4, -0.25) * r, r * 0.44, w)
			k.draw_circle(c + Vector2(0.4, -0.25) * r, r * 0.44, w)
			_p(k, c, r, [-0.8, -0.05, 0.8, -0.05, 0.0, 0.9], w)
		"wawasan":
			k.draw_circle(c + Vector2(0, -0.25) * r, r * 0.62, w)
			_p(k, c, r, [-0.28, 0.42, 0.28, 0.42, 0.28, 0.62, -0.28, 0.62], w)
			_p(k, c, r, [-0.2, 0.7, 0.2, 0.7, 0.12, 0.92, -0.12, 0.92], w)
		"jejak":
			for s in [[-0.35, 0.3], [0.38, -0.3]]:
				var q := c + Vector2(s[0], s[1]) * r
				_elips(k, q, r * 0.25, r * 0.36, w)
				_elips(k, q + Vector2(0, 0.5) * r, r * 0.18, r * 0.15, w)
		"trofi":
			_p(k, c, r, [-0.5, -0.85, 0.5, -0.85, 0.4, 0.0, 0.12, 0.25, 0.12, 0.6, -0.12, 0.6, -0.12, 0.25, -0.4, 0.0], w)
			_p(k, c, r, [-0.45, 0.62, 0.45, 0.62, 0.45, 0.88, -0.45, 0.88], w)
			k.draw_arc(c + Vector2(-0.5, -0.5) * r, r * 0.28, PI * 0.5, PI * 1.5, 12, w, r * 0.12, true)
			k.draw_arc(c + Vector2(0.5, -0.5) * r, r * 0.28, -PI * 0.5, PI * 0.5, 12, w, r * 0.12, true)
		"duel":
			_p(k, c, r, [-0.95, -0.8, -0.05, -0.8, -0.05, -0.1, -0.5, -0.1, -0.75, 0.2, -0.75, -0.1, -0.95, -0.1], w)
			_p(k, c, r, [0.95, -0.15, 0.05, -0.15, 0.05, 0.55, 0.5, 0.55, 0.75, 0.88, 0.75, 0.55, 0.95, 0.55], Color(w, 0.75))
		"toko":
			_p(k, c, r, [-0.8, -0.8, 0.8, -0.8, 0.95, -0.2, -0.95, -0.2], w)
			_p(k, c, r, [-0.78, -0.08, 0.78, -0.08, 0.78, 0.85, -0.78, 0.85], w)
			_p(k, c, r, [-0.2, 0.25, 0.25, 0.25, 0.25, 0.85, -0.2, 0.85], g)
		"kunci":
			k.draw_arc(c + Vector2(0, -0.25) * r, r * 0.38, PI, TAU, 16, w, r * 0.16, true)
			_p(k, c, r, [-0.62, -0.2, 0.62, -0.2, 0.62, 0.8, -0.62, 0.8], w)
		"centang":
			_g(k, c, r, [-0.7, 0.05, -0.2, 0.55, 0.75, -0.5], w, 0.26)
		"ponsel":
			_p(k, c, r, [-0.52, -0.95, 0.52, -0.95, 0.52, 0.95, -0.52, 0.95], w)
			_p(k, c, r, [-0.38, -0.7, 0.38, -0.7, 0.38, 0.6, -0.38, 0.6], g)
			k.draw_circle(c + Vector2(0, 0.78) * r, r * 0.09, g)
		"kembali":
			_g(k, c, r, [0.35, -0.7, -0.4, 0.0, 0.35, 0.7], w, 0.24)
		"tutup":
			_g(k, c, r, [-0.6, -0.6, 0.6, 0.6], w, 0.22)
			_g(k, c, r, [0.6, -0.6, -0.6, 0.6], w, 0.22)
		"putri", "putra", "orang":
			k.draw_circle(c + Vector2(0, -0.4) * r, r * 0.42, w)
			_elips(k, c + Vector2(0, 0.75) * r, r * 0.8, r * 0.55, w)
		"kaos":
			_p(k, c, r, [-0.4, -0.8, 0.4, -0.8, 0.95, -0.4, 0.7, 0.0, 0.5, -0.12, 0.5, 0.85, -0.5, 0.85, -0.5, -0.12, -0.7, 0.0, -0.95, -0.4], w)
		"sepeda":
			for x in [-0.55, 0.55]:
				k.draw_arc(c + Vector2(x, 0.3) * r, r * 0.36, 0, TAU, 24, w, r * 0.11, true)
			_g(k, c, r, [-0.55, 0.3, -0.2, -0.3, 0.32, -0.3, 0.0, 0.3, -0.55, 0.3], w, 0.11)
			_g(k, c, r, [0.55, 0.3, 0.25, -0.6, 0.5, -0.6], w, 0.11)
			_g(k, c, r, [-0.4, -0.45, -0.08, -0.45], w, 0.14)
		"flora":
			_p(k, c, r, [0.0, 0.9, -0.75, 0.2, -0.6, -0.55, 0.0, -0.95, 0.6, -0.55, 0.75, 0.2], w)
			_g(k, c, r, [0.0, 0.85, 0.0, -0.55], g, 0.09)
			_g(k, c, r, [-0.4, -0.1, 0.0, 0.25, 0.4, -0.1], g, 0.08)
		"fauna":
			_elips(k, c + Vector2(0, 0.35) * r, r * 0.45, r * 0.38, w)
			for s in [[-0.65, -0.1], [-0.25, -0.55], [0.25, -0.55], [0.65, -0.1]]:
				_elips(k, c + Vector2(s[0], s[1]) * r, r * 0.18, r * 0.24, w)
		"budaya":
			_p(k, c, r, [0.0, -0.95, 0.95, -0.1, -0.95, -0.1], w)
			_p(k, c, r, [-0.65, 0.0, -0.45, 0.0, -0.45, 0.85, -0.65, 0.85], w)
			_p(k, c, r, [0.45, 0.0, 0.65, 0.0, 0.65, 0.85, 0.45, 0.85], w)
			_p(k, c, r, [-0.3, 0.15, 0.3, 0.15, 0.3, 0.85, -0.3, 0.85], Color(w, 0.7))
		"matematika":
			_g(k, c, r, [-0.8, 0.75, 0.75, 0.75, -0.8, -0.75, -0.8, 0.75], w, 0.17)
			_g(k, c, r, [-0.8, 0.4, -0.45, 0.4, -0.45, 0.75], w, 0.11)
		"ipa":
			k.draw_circle(c, r * 0.18, w)
			for a in [0.0, PI / 3, -PI / 3]:
				var o := PackedVector2Array()
				for i in 33:
					var t := TAU * i / 32.0
					o.append(c + Vector2(cos(t) * 0.9, sin(t) * 0.34).rotated(a) * r)
				k.draw_polyline(o, w, r * 0.1, true)
		"ips":
			k.draw_arc(c, r * 0.8, 0, TAU, 32, w, r * 0.14, true)
			_g(k, c, r, [-0.8, 0.0, 0.8, 0.0], w, 0.1)
			var o := PackedVector2Array()
			for i in 25:
				var t := TAU * i / 24.0
				o.append(c + Vector2(cos(t) * 0.36, sin(t) * 0.8) * r)
			k.draw_polyline(o, w, r * 0.1, true)
		"bahasa":
			_p(k, c, r, [-0.95, -0.75, 0.95, -0.75, 0.95, 0.4, 0.0, 0.4, -0.45, 0.85, -0.45, 0.4, -0.95, 0.4], w)
			_g(k, c, r, [-0.6, -0.38, 0.6, -0.38], g, 0.12)
			_g(k, c, r, [-0.6, 0.0, 0.25, 0.0], g, 0.12)
		"inggris":
			_g(k, c, r, [-0.85, 0.7, -0.35, -0.7, 0.15, 0.7], w, 0.17)
			_g(k, c, r, [-0.65, 0.2, -0.05, 0.2], w, 0.13)
			k.draw_arc(c + Vector2(0.55, 0.38) * r, r * 0.28, 0, TAU, 20, w, r * 0.14, true)
			_g(k, c, r, [0.86, 0.05, 0.86, 0.72], w, 0.14)
		"informatika":
			_p(k, c, r, [-0.95, -0.7, 0.95, -0.7, 0.95, 0.45, -0.95, 0.45], w)
			_p(k, c, r, [-0.8, -0.55, 0.8, -0.55, 0.8, 0.3, -0.8, 0.3], g)
			_p(k, c, r, [-0.5, 0.65, 0.5, 0.65, 0.5, 0.85, -0.5, 0.85], w)
			_g(k, c, r, [-0.45, -0.35, -0.2, -0.12, -0.45, 0.1], w, 0.11)
		"pancasila":
			_p(k, c, r, [-0.8, -0.8, 0.8, -0.8, 0.8, 0.15, 0.0, 0.95, -0.8, 0.15], w)
			_g(k, c, r, [-0.72, -0.12, 0.72, -0.12], g, 0.1)
			_g(k, c, r, [0.0, -0.75, 0.0, 0.85], g, 0.1)
		_:
			k.draw_circle(c, r * 0.5, w)


static func _elips(k: CanvasItem, c: Vector2, rx: float, ry: float, w: Color) -> void:
	var o := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		o.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	k.draw_colored_polygon(o, w)
