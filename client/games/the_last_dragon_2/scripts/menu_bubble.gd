extends Button
## Tombol Menu di kanan atas (3.0.0: pelat logam bertepi emas, tiga garis tempa, tulisan "Menu"). Tetap sebuah Button biasa (sinyal pressed).

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const LABEL := "Menu"


func _init() -> void:
	text = ""
	flat = true
	focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())


func _draw() -> void:
	var down := get_draw_mode() == BaseButton.DRAW_PRESSED or get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED
	draw_style_box(Tema.kotak("tombol_tekan" if down else "tombol"), Rect2(Vector2.ZERO, size))
	var cy := size.y * 0.5 + (1.0 if down else 0.0)
	for k: int in [-1, 0, 1]:
		var y := cy + k * 7.0
		draw_line(Vector2(20, y + 1.5), Vector2(38, y + 1.5), Color(0, 0, 0, 0.7), 3.0)
		draw_line(Vector2(20, y), Vector2(38, y), Tema.EMAS, 2.6)
	var f := Tema.huruf_judul()
	Tema.tulis(self, f, Vector2(48, cy + 7.5), LABEL, 21, Tema.EMAS_TERANG if down else Tema.EMAS, 4)
