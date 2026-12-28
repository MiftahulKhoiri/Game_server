extends Control
## Tombol aksi bulat di dunia 3D (Tangan, Kaki, Perisai, Boost, Lompat). 3.0.0: cakram logam berbingkai emas dengan ikon timbul.
## Memakai sentuhan mentah seperti joystick, jadi bisa ditekan sambil jari lain menggerakkan joystick.
## `pressed` saat disentuh, `released(held)` saat dilepas (held = lama ditahan, detik).

signal pressed
signal released(held: float)

enum Icon { TANGAN, KAKI, PERISAI, BOOST, LOMPAT }

var icon := Icon.TANGAN
var title := ""
var tint := Color("ffd25a")
var cooldown := 0.0   # 0..1: sisa isi ulang (1 = baru dipakai)
var charge := 0.0     # 0..1: isi (tenaga Boost, atau lama menahan)
var glow := false     # menyala saat siap dipakai (Boost penuh)
var active := false   # sedang berlaku (bertahan, mode Boost)

var _finger := -1  # -1 tidak ada, -2 mouse
var _held := 0.0

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const GAMBAR := ["tangan", "kaki", "perisai", "boost", "lompat"]   # menurut urutan enum Icon


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_held() -> bool:
	return _finger != -1


func held_time() -> float:
	return _held


func _center() -> Vector2:
	return size / 2.0


func _radius() -> float:
	return minf(size.x, size.y) / 2.0


func _hit(p: Vector2) -> bool:
	return is_visible_in_tree() and (p - (global_position + _center())).length() <= _radius() + 6.0


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed and _finger == -1 and _hit(te.position):
			_begin(te.index)
		elif not te.pressed and te.index == _finger:
			_end()
	elif event is InputEventMouseButton:
		var me := event as InputEventMouseButton
		if me.button_index == MOUSE_BUTTON_LEFT:
			if me.pressed and _finger == -1 and _hit(me.position):
				_begin(-2)
			elif not me.pressed and _finger == -2:
				_end()


func _begin(index: int) -> void:
	_finger = index
	_held = 0.0
	queue_redraw()
	pressed.emit()


func _end() -> void:
	var h := _held
	_finger = -1
	_held = 0.0
	queue_redraw()
	released.emit(h)


func _process(delta: float) -> void:
	if _finger != -1:
		_held += delta
		queue_redraw()
	elif cooldown > 0.0 or glow or active:
		queue_redraw()


func _draw() -> void:
	var c := _center()
	var r := _radius()
	var down := _finger != -1
	var nyala := down or active
	if glow or active:
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 200.0)
		for k in 3:
			draw_arc(c, r + 1.0 + k * 2.5, 0.0, TAU, 56, Color(tint, (0.34 - 0.1 * k) * (0.45 + 0.55 * pulse)), 3.0, true)
	var luas := Rect2(c - Vector2.ONE * r * 1.09, Vector2.ONE * r * 2.18)
	draw_texture_rect(Tema.gambar("bulat_tekan" if nyala else "bulat"), luas, false, Color(1, 1, 1, 1.0 if nyala else 0.9))
	if charge > 0.0 and charge < 1.0:
		draw_arc(c, r - 8.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 48, Color(tint, 0.85), 4.0, true)
	var k2 := r * (0.60 if not down else 0.56)
	var pudar := 0.45 if cooldown > 0.0 else 1.0
	draw_texture_rect(Tema.ikon(GAMBAR[icon]), Rect2(c + Vector2(-k2, -k2 - r * 0.10), Vector2.ONE * k2 * 2.0), false, Color(1, 1, 1, pudar))
	var f := Tema.huruf_tebal()
	var fs := int(clampf(r * 0.31, 17.0, 21.0))
	Tema.tulis(self, f, c + Vector2(-Tema.lebar(f, title, fs) * 0.5, r * 0.74), title, fs, Tema.EMAS_TERANG if nyala else Tema.GADING, 5)
	if cooldown > 0.0:  # sektor gelap yang menyusut searah jarum jam, berujung garis emas
		var pts := PackedVector2Array([c])
		var a0 := -PI / 2.0
		var a1 := a0 + TAU * cooldown
		var n := maxi(3, int(40.0 * cooldown))
		for i in n + 1:
			var a := lerpf(a0, a1, float(i) / float(n))
			pts.append(c + Vector2(cos(a), sin(a)) * (r - 5.0))
		draw_colored_polygon(pts, Color(0.03, 0.02, 0.015, 0.55))
		draw_line(c, c + Vector2(cos(a1), sin(a1)) * (r - 5.0), Color(Tema.EMAS, 0.7), 1.5, true)
