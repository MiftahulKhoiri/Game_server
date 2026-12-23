extends Control
## Gambar tetap untuk lembar HUD (dirender sekali ke SubViewport): setir, panel, titik peta, panah pemain, titik tujuan.
## Dengan lembar ini seluruh tombol dan peta kecil cukup beberapa draw call.

const PetaMini := preload("res://games/juragan_cargo/scripts/peta_mini.gd")
const PANEL := Rect2(320, 8, 64, 64)
const TUJUAN := Rect2(400, 8, 48, 48)
const PEMAIN := Rect2(460, 8, 48, 48)
const LAIN := Rect2(520, 8, 24, 24)
const SELA := 34.0

var r_setir := 146.0


static func letak_jenis() -> Dictionary:
	var o := {}
	var i := 0
	for j in PetaMini.WARNA_JENIS:
		o[j] = Rect2(320 + (i % 12) * SELA, 90 + (i / 12) * SELA, 30, 30)
		i += 1
	return o


func _draw() -> void:
	var r := r_setir
	var c := Vector2(r + 4, r + 4)
	draw_circle(c, r, Color(0.03, 0.045, 0.065, 0.32), true, -1.0, true)
	draw_arc(c, r - 12, 0, TAU, 72, Color(0.1, 0.11, 0.13, 0.9), 24, true)
	draw_arc(c, r - 12, 0, TAU, 72, Color(1, 1, 1, 0.28), 3, true)
	for a in [0.0, PI * 0.5, PI]:
		draw_line(c, c + Vector2(cos(a), sin(a)) * (r - 20), Color(0.16, 0.17, 0.2, 0.95), 20, true)
	draw_circle(c, r * 0.36, Color(0.16, 0.17, 0.2, 1), true, -1.0, true)
	draw_line(c + Vector2(0, -r + 2), c + Vector2(0, -r + 24), Color("ffb020"), 9, true)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.045, 0.065, 0.74)
	s.set_corner_radius_all(18)
	draw_style_box(s, PANEL)
	var t := TUJUAN.get_center()
	draw_circle(t, 22, Color(0, 0, 0, 0.75), true, -1.0, true)
	draw_circle(t, 18.5, Color("ffd400"), true, -1.0, true)
	draw_circle(t, 7.5, Color("d8280c"), true, -1.0, true)
	var o := PackedVector2Array()
	for q: Vector2 in [Vector2(0, -20), Vector2(13, 15), Vector2(0, 7), Vector2(-13, 15)]:
		o.append(PEMAIN.get_center() + q)
	draw_colored_polygon(o, Color("ffd028"))
	o.append(o[0])
	draw_polyline(o, Color(0, 0, 0, 0.85), 3.0, true)
	draw_circle(LAIN.get_center(), 8, Color("5ab8ff"), true, -1.0, true)
	var f := get_theme_default_font()
	var l := letak_jenis()
	for j in l:
		var p: Vector2 = l[j].get_center()
		draw_circle(p, 14, Color(0, 0, 0, 0.75), true, -1.0, true)
		draw_circle(p, 11.5, PetaMini.WARNA_JENIS[j], true, -1.0, true)
		var h: String = PetaMini.HURUF[j]
		draw_string(f, p + Vector2(-f.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x * 0.5, 6), h, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.06, 0.06, 0.08))
