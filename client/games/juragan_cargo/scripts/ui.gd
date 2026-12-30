extends RefCounted
## Gaya tampilan bersama: tema gelap hangat, tombol besar untuk HP kecil.

const ORANYE := Color("d9731a")
const HIJAU := Color("2f8f45")
const ABU := Color("2a323d")
const KABUR := Color(0.06, 0.08, 0.11, 0.86)
const PUDAR := Color("b4bfcb")

static var _tema: Theme


static func kotak(w: Color, r := 18, pad := 18, tepi := 0, wt := Color(1, 1, 1, 0.18)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = w
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	if tepi > 0:
		s.set_border_width_all(tepi)
		s.border_color = wt
	return s


static func tema() -> Theme:
	if _tema != null:
		return _tema
	var t := Theme.new()
	var f := FontVariation.new()
	f.base_font = ThemeDB.fallback_font
	f.variation_embolden = 0.35
	t.default_font = f
	t.default_font_size = 28
	for k in [["normal", ABU], ["hover", Color("34404e")], ["pressed", Color("4a5868")], ["disabled", Color("1d232b")]]:
		t.set_stylebox(k[0], "Button", kotak(k[1], 20, 14, 2, Color(1, 1, 1, 0.14)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.35))
	t.set_stylebox("panel", "PanelContainer", kotak(KABUR, 24, 22, 2))
	t.set_color("font_color", "Label", Color.WHITE)
	for n in ["VScrollBar", "HScrollBar"]:      # batang geser cukup tebal untuk jari
		t.set_stylebox("scroll", n, kotak(Color(1, 1, 1, 0.08), 8, 8))
		for k in [["grabber", 0.42], ["grabber_highlight", 0.55], ["grabber_pressed", 0.8]]:
			t.set_stylebox(k[0], n, kotak(Color(1, 1, 1, k[1]), 8, 8))
	_tema = t
	return t


static func label(t: String, uk := 28, w := Color.WHITE, tengah := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", uk)
	l.add_theme_color_override("font_color", w)
	if tengah:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func tombol(t: String, cb: Callable, w := ABU, tinggi := 84, uk := 30) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(120, tinggi)
	b.add_theme_font_size_override("font_size", uk)
	b.focus_mode = Control.FOCUS_NONE
	if w != ABU:
		var wt := Color(1, 1, 1, 0.25)
		b.add_theme_stylebox_override("normal", kotak(w, 20, 14, 2, wt))
		b.add_theme_stylebox_override("hover", kotak(w.lightened(0.08), 20, 14, 2, wt))
		b.add_theme_stylebox_override("pressed", kotak(w.darkened(0.2), 20, 14, 2, wt))
	b.pressed.connect(func() -> void:
		var s = b.get_tree().get_first_node_in_group("jc_suara") if b.is_inside_tree() else null
		if s != null:
			s.sekali("klik")
		cb.call())
	return b


static func penuh(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## Batas aman (poni kamera HP) dalam koordinat kanvas: [kiri, atas, kanan, bawah].
static func aman(c: CanvasItem) -> Array:
	var v := c.get_viewport_rect().size
	var o := [18.0, 14.0, 18.0, 14.0]
	if OS.has_feature("mobile"):
		var s := DisplayServer.get_display_safe_area()
		var j := Vector2(DisplayServer.window_get_size())
		if j.x > 0 and s.size.x > 0:
			var k := v / j
			o[0] = maxf(o[0], s.position.x * k.x + 8)
			o[1] = maxf(o[1], s.position.y * k.y + 6)
			o[2] = maxf(o[2], (j.x - s.end.x) * k.x + 8)
			o[3] = maxf(o[3], (j.y - s.end.y) * k.y + 6)
	return o


static func bersihkan(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


## Kolom tombol untuk peta penuh: tutup, perbesar, perkecil, dan aksi utama (opsional).
static func kolom_peta(p: Control, tutup: Callable, utama := "", cb := Callable()) -> Control:
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	v.offset_left = -278
	v.offset_right = -24
	v.offset_top = 18
	v.offset_bottom = -18
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 14)
	v.add_child(tombol("Tutup peta", tutup, ABU, 80, 28))
	v.add_child(tombol("+", func() -> void: p.besarkan(1.3), ABU, 84, 46))
	v.add_child(tombol("-", func() -> void: p.besarkan(0.77), ABU, 84, 46))
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(s)
	if utama != "":
		v.add_child(tombol(utama, cb, HIJAU, 92, 32))
	return v
