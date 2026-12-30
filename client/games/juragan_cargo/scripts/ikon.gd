extends Control
## Ikon vektor (digambar sendiri) + tombol bulat HUD.

var nama := ""
var warna := Color(1, 1, 1, 0.95)
var dasar := Color(0.04, 0.06, 0.09, 0.50)
var aktif := false:
	set(v):
		if v != aktif:
			aktif = v
			queue_redraw()
var ditekan := false:
	set(v):
		if v != ditekan:
			ditekan = v
			queue_redraw()
var kotak := false         # pedal: persegi membulat
var teks := ""


func atur(n: String, uk: Vector2, w := Color(1, 1, 1, 0.95)) -> Control:
	nama = n
	custom_minimum_size = uk
	size = uk
	warna = w
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	var d := dasar
	if aktif:
		d = Color(0.10, 0.72, 0.22, 0.92) if nama in ["kiri", "kanan"] else Color(0.95, 0.55, 0.08, 0.80)
	if ditekan:
		d = Color(d.r + 0.25, d.g + 0.25, d.b + 0.25, minf(1.0, d.a + 0.2))
	if d.a > 0.0:
		if kotak:
			var sb := StyleBoxFlat.new()
			sb.bg_color = d
			sb.set_corner_radius_all(26)
			sb.set_border_width_all(3)
			sb.border_color = Color(1, 1, 1, 0.35)
			draw_style_box(sb, Rect2(Vector2.ZERO, size))
		else:
			draw_circle(c, r, d, true, -1.0, true)
			draw_arc(c, r - 2, 0, TAU, 48, Color(1, 1, 1, 0.35), 3.0, true)
	if kotak and teks != "":      # beri jarak antara tulisan dan tepi tombol
		c.y -= size.y * 0.10
		r *= 0.86
	gambar(self, nama, c, r * 0.55 if d.a > 0.0 else r * 0.9, warna, teks)


static func _poli(k: CanvasItem, c: Vector2, u: float, p: Array, w: Color) -> void:
	var o := PackedVector2Array()
	for q in p:
		o.append(c + Vector2(q[0], q[1]) * u)
	k.draw_colored_polygon(o, w)


static func _garis(k: CanvasItem, c: Vector2, u: float, p: Array, w: Color, t := 0.16) -> void:
	var o := PackedVector2Array()
	for q in p:
		o.append(c + Vector2(q[0], q[1]) * u)
	k.draw_polyline(o, w, maxf(2.0, u * t), true)


static func gambar(k: CanvasItem, n: String, c: Vector2, u: float, w: Color, teks := "") -> void:
	var lubang := Color(0.06, 0.08, 0.1, 1)
	match n:
		"kiri":
			_poli(k, c, u, [[-0.9, 0], [0.15, -0.95], [0.15, -0.35], [0.9, -0.35], [0.9, 0.35], [0.15, 0.35], [0.15, 0.95]], w)
		"kanan":
			_poli(k, c, u, [[0.9, 0], [-0.15, 0.95], [-0.15, 0.35], [-0.9, 0.35], [-0.9, -0.35], [-0.15, -0.35], [-0.15, -0.95]], w)
		"gas", "rem":
			for i in 5:
				k.draw_rect(Rect2(c + Vector2(-0.62, -0.95 + i * 0.45) * u, Vector2(1.24, 0.22) * u), w)
		"rem_tangan":
			k.draw_arc(c, u * 0.72, 0, TAU, 32, w, u * 0.15, true)
			k.draw_string(ThemeDB.fallback_font, c + Vector2(-0.33, 0.38) * u, "P", HORIZONTAL_ALIGNMENT_LEFT, -1, int(u * 1.05), w)
		"lampu":
			_poli(k, c, u, [[-0.1, -0.7], [-0.75, -0.55], [-0.98, 0], [-0.75, 0.55], [-0.1, 0.7]], w)
			for i in 4:
				_garis(k, c, u, [[0.15, -0.55 + i * 0.37], [0.95, -0.41 + i * 0.37]], w, 0.14)
		"klakson":
			_poli(k, c, u, [[-0.95, -0.25], [-0.45, -0.25], [0.3, -0.75], [0.3, 0.75], [-0.45, 0.25], [-0.95, 0.25]], w)
			k.draw_arc(c + Vector2(0.25, 0) * u, u * 0.45, -0.8, 0.8, 12, w, u * 0.13, true)
			k.draw_arc(c + Vector2(0.25, 0) * u, u * 0.78, -0.8, 0.8, 14, w, u * 0.13, true)
		"kamera":
			k.draw_rect(Rect2(c + Vector2(-0.95, -0.5) * u, Vector2(1.9, 1.2) * u), w)
			k.draw_rect(Rect2(c + Vector2(-0.35, -0.78) * u, Vector2(0.7, 0.35) * u), w)
			k.draw_circle(c + Vector2(0, 0.1) * u, u * 0.42, lubang, true, -1.0, true)
			k.draw_circle(c + Vector2(0, 0.1) * u, u * 0.26, w, true, -1.0, true)
		"jeda":
			k.draw_rect(Rect2(c + Vector2(-0.6, -0.75) * u, Vector2(0.42, 1.5) * u), w)
			k.draw_rect(Rect2(c + Vector2(0.18, -0.75) * u, Vector2(0.42, 1.5) * u), w)
		"radio":
			_poli(k, c, u, [[-0.42, -0.72], [0.82, -0.95], [0.82, -0.55], [-0.42, -0.32]], w)
			_garis(k, c, u, [[-0.34, -0.6], [-0.34, 0.55]], w, 0.17)
			_garis(k, c, u, [[0.74, -0.8], [0.74, 0.35]], w, 0.17)
			k.draw_circle(c + Vector2(-0.6, 0.58) * u, u * 0.33, w, true, -1.0, true)
			k.draw_circle(c + Vector2(0.48, 0.38) * u, u * 0.33, w, true, -1.0, true)
		"kembali":
			_poli(k, c, u, [[-0.95, -0.05], [-0.2, -0.75], [-0.2, 0.65]], w)
			k.draw_arc(c + Vector2(0.05, 0.25) * u, u * 0.62, -1.6, 1.3, 16, w, u * 0.24, true)
		"muat":
			k.draw_rect(Rect2(c + Vector2(-0.7, 0.05) * u, Vector2(1.4, 0.75) * u), w, false, u * 0.15)
			_poli(k, c, u, [[0, -0.95], [0.5, -0.4], [0.18, -0.4], [0.18, 0.35], [-0.18, 0.35], [-0.18, -0.4], [-0.5, -0.4]], w)
		"bensin":
			k.draw_rect(Rect2(c + Vector2(-0.7, -0.85) * u, Vector2(0.95, 1.7) * u), w)
			k.draw_rect(Rect2(c + Vector2(-0.52, -0.65) * u, Vector2(0.6, 0.5) * u), lubang)
			_garis(k, c, u, [[0.25, -0.5], [0.62, -0.2], [0.62, 0.55], [0.42, 0.7], [0.25, 0.4]], w, 0.13)
		"kunci":
			k.draw_arc(c + Vector2(0, -0.25) * u, u * 0.42, PI, TAU, 16, w, u * 0.18, true)
			k.draw_rect(Rect2(c + Vector2(-0.62, -0.2) * u, Vector2(1.24, 1.0) * u), w)
		"hazard":
			_garis(k, c, u, [[0, -0.85], [0.95, 0.75], [-0.95, 0.75], [0, -0.85], [0.95, 0.75]], w, 0.17)
			_garis(k, c, u, [[0, -0.22], [0.36, 0.42], [-0.36, 0.42], [0, -0.22], [0.36, 0.42]], w, 0.12)
		"sembunyi":
			var o1 := PackedVector2Array()
			for i in 13:
				var a := PI * i / 12.0
				o1.append(c + Vector2(cos(a), -sin(a) * 0.55) * u)
			for i in 13:
				var a := PI + PI * i / 12.0
				o1.append(c + Vector2(cos(a), -sin(a) * 0.55) * u)
			k.draw_polyline(o1, w, u * 0.17, true)
			k.draw_circle(c, u * 0.3, w, true, -1.0, true)
			_garis(k, c, u, [[-0.85, 0.75], [0.85, -0.75]], w, 0.15)
		"maju_mundur":
			var f0 := ThemeDB.fallback_font
			for q in [["D", -0.62], ["R", 0.62]]:
				var hid: bool = (q[0] == "R") == (k.get("aktif") == true)
				var cc := c + Vector2(0, q[1] * 1.15) * u
				if hid:
					k.draw_circle(cc, u * 0.62, Color(1, 1, 1, 0.95), true, -1.0, true)
				var s0 := int(u * 0.85)
				var w0 := f0.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s0).x
				k.draw_string(f0, cc + Vector2(-w0 * 0.5, s0 * 0.36), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s0, Color(0.05, 0.06, 0.08) if hid else w)
		"naik":
			_poli(k, c, u, [[0, -0.8], [0.85, 0.5], [-0.85, 0.5]], w)
		"turun":
			_poli(k, c, u, [[0, 0.8], [-0.85, -0.5], [0.85, -0.5]], w)
	if teks != "":
		var f := ThemeDB.fallback_font
		var s := int(u * 0.62)
		var tw := f.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		k.draw_string(f, c + Vector2(-tw * 0.5, u * 1.62), teks, HORIZONTAL_ALIGNMENT_LEFT, -1, s, w)
