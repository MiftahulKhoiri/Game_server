extends RefCounted
## Gaya tampilan Petualangan Hidup SMP: dasar gelap kebiruan, aksen kunyit, tombol besar rata untuk HP.
## Dipakai semua layar inti dan layar belajar.

const LATAR := Color("13262f")
const KARTU := Color("1d3844")
const KARTU2 := Color("274755")
const GARIS := Color("35596a")
const KUNYIT := Color("f2b33d")
const DAUN := Color("4fb286")
const BATA := Color("e0694a")
const LANGIT := Color("5aa9e6")
const GELAP := Color("0f1d24")

# Nama umum yang dipakai layar belajar.
const BG := LATAR
const INK := Color("f3f6f4")
const SOFT := Color("a9c0c6")
const PRIMARY := LANGIT
const GOOD := DAUN
const SOFT_BAD := Color("f0906f")
const GOLD := KUNYIT
const CARD := KARTU

## Pengaman sentuhan (HP): tombol tidak bereaksi bila jari baru saja menggeser layar (menggulir),
## atau sesaat setelah layar baru dibangun (sentuhan "nyasar" dari layar sebelumnya).
const DRAG_CANCEL_PX := 24.0
static var guard_until_ms := 0
static var touch_dragged := false
## Dipanggil setiap tombol benar-benar ditekan (main.gd mencatat jejak diagnosis dan membunyikan klik).
static var on_press := Callable()
## 1.0 normal, 1.15 besar, 1.3 sangat besar (Setelan > Ukuran teks).
static var skala := 1.0
static var _tema: Theme
static var _tebal: FontVariation


static func guard(ms: int) -> void:
	guard_until_ms = Time.get_ticks_msec() + ms


static func can_press() -> bool:
	return not touch_dragged and Time.get_ticks_msec() >= guard_until_ms


static func fs(size: int) -> int:
	return int(round(size * skala))


static func tebal() -> Font:
	if _tebal == null:
		_tebal = FontVariation.new()
		_tebal.base_font = ThemeDB.fallback_font
		_tebal.variation_embolden = 0.7
	return _tebal


static func tema() -> Theme:
	if _tema != null:
		return _tema
	var t := Theme.new()
	t.default_font_size = 24
	t.set_color("font_color", "Label", INK)
	t.set_stylebox("panel", "PanelContainer", box(KARTU, 16))
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(k, "VScrollBar", _polos(Color(1, 1, 1, 0.28), 4))
	t.set_stylebox("scroll", "VScrollBar", _polos(Color(0, 0, 0, 0.0), 4))
	_tema = t
	return t


static func _polos(c: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.content_margin_left = 4
	s.content_margin_right = 4
	return s


static func box(c: Color, radius := 16, border := Color(0, 0, 0, 0), bw := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	if bw > 0:
		s.border_color = border
		s.set_border_width_all(bw)
	return s


static func label(text: String, size := 24, color := INK, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs(maxi(size, 22)))
	l.add_theme_color_override("font_color", color)
	if size >= 28:
		l.add_theme_font_override("font", tebal())
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Gaya satu warna tombol: rata dengan bibir bawah lebih gelap supaya terasa bisa ditekan.
static func gaya_tombol(b: Button, color: Color) -> void:
	var fg := INK if color.get_luminance() < 0.34 else GELAP
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(st, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.5))
	for k in [["normal", color], ["hover", color.lightened(0.05)], ["pressed", color.darkened(0.15)], ["disabled", color.lerp(LATAR, 0.55)]]:
		var s := box(k[1], 14)
		s.border_color = (k[1] as Color).darkened(0.28)
		s.border_width_bottom = 4
		s.content_margin_top = 8
		s.content_margin_bottom = 10
		b.add_theme_stylebox_override(k[0], s)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


static func button(text: String, cb: Callable, color := KARTU2, size := 24, min_h := 64) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs(maxi(size, 21)))
	b.add_theme_font_override("font", tebal())
	b.custom_minimum_size = Vector2(0, maxi(56, min_h))
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	gaya_tombol(b, color)
	if cb.is_valid():
		b.pressed.connect(func() -> void:
			if can_press():
				if on_press.is_valid():
					on_press.call(b.text if b.text != "" else str(b.name))
				cb.call())
	return b


static func panel(color := CARD, radius := 16) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color, radius))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


static func hbox(sep := 14) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	return h


static func vbox(sep := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	return v


static func grid(cols: int, sep := 14) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	return g


static func expand(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func penuh(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


static func gulir() -> ScrollContainer:
	var s := ScrollContainer.new()
	s.name = "Scroll"
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = int(DRAG_CANCEL_PX)
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


static func bersihkan(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


## Batas aman (poni kamera HP) dalam koordinat kanvas: [kiri, atas, kanan, bawah].
static func aman(c: CanvasItem) -> Array:
	var v := c.get_viewport_rect().size
	var o := [20.0, 14.0, 20.0, 14.0]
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


## Animasi ringan: membesar sebentar (tanpa partikel berat).
static func pop(node: Control) -> void:
	if not node.is_inside_tree():
		return
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.05, 1.05), 0.09)
	tw.tween_property(node, "scale", Vector2.ONE, 0.12)


static func shake(node: Control) -> void:
	if not node.is_inside_tree():
		return
	var x := node.position.x
	var tw := node.create_tween()
	for d in [6.0, -6.0, 4.0, 0.0]:
		tw.tween_property(node, "position:x", x + d, 0.05)


static func fade_in(node: Control) -> void:
	if not node.is_inside_tree():
		return
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, 0.2)


static func progress(value: float, max_value: float, color := GOOD, h := 12) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.max_value = maxf(1.0, max_value)
	pb.value = value
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, h)
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["background", GELAP], ["fill", color]]:
		var s := StyleBoxFlat.new()
		s.bg_color = k[1]
		s.set_corner_radius_all(h / 2)
		pb.add_theme_stylebox_override(k[0], s)
	return pb


static func line_edit(text: String, placeholder: String, size := 28) -> LineEdit:
	var e := LineEdit.new()
	e.text = text
	e.placeholder_text = placeholder
	e.max_length = 16
	e.add_theme_font_size_override("font_size", fs(size))
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(SOFT, 0.7))
	e.add_theme_color_override("caret_color", KUNYIT)
	e.add_theme_stylebox_override("normal", box(GELAP, 14, GARIS, 2))
	e.add_theme_stylebox_override("focus", box(GELAP, 14, KUNYIT, 2))
	e.custom_minimum_size = Vector2(0, 68)
	return e


static func shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = arr[i]
		arr[i] = arr[j]
		arr[j] = t


## Rp12.500 (titik ribuan gaya Indonesia).
static func rupiah(v: int) -> String:
	var s := str(absi(v))
	var o := ""
	while s.length() > 3:
		o = "." + s.right(3) + o
		s = s.left(s.length() - 3)
	return ("-" if v < 0 else "") + "Rp" + s + o


class SpeakerIcon extends Control:
	func _draw() -> void:
		var ink := Color("f3f6f4")
		draw_rect(Rect2(2, 9, 7, 10), ink)
		draw_colored_polygon(PackedVector2Array([Vector2(9, 9), Vector2(17, 3), Vector2(17, 25), Vector2(9, 19)]), ink)
		draw_arc(Vector2(18, 14), 6.0, -0.9, 0.9, 8, ink, 2.5)
		draw_arc(Vector2(18, 14), 11.0, -0.9, 0.9, 10, ink, 2.5)


## Tombol "Dengar" (ikon pengeras suara): membacakan teks dengan suara pembaca.
static func listen_button(cb: Callable, size := 20, min_h := 56) -> Button:
	var b := button("       Dengar", cb, KARTU2, size, min_h)
	b.name = "Listen"
	var ic := SpeakerIcon.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size = Vector2(30, 28)
	ic.position = Vector2(14, (min_h - 30) / 2.0)
	b.add_child(ic)
	return b
