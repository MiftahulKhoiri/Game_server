extends Control
## Jam di tengah atas layar (antara nama pemain dan tombol Menu): lencana logam gelap bertepi emas berisi ikon
## matahari (siang), bulan (malam), atau gua, lalu tulisan waktu, mis. "Siang 13:37".
## Lebarnya menyesuaikan tulisan dan tetap berpusat di `center_x`.
const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")

const H := 36.0
const PAD := 13.0
const ICON_W := 31.0
const FONT_SIZE := 20
const MAX_TEXT_W := 190.0

var FONT_JAM: Font = Tema.huruf_tebal()
var center_x := 440.0
var _kind := "sun"
var _text := ""
var _fs := FONT_SIZE


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(150.0, H)


## kind: "sun" | "moon" | "cave".
func set_info(kind: String, text: String) -> void:
	if kind == _kind and text == _text:
		return
	_kind = kind
	_text = text
	# Tulisan panjang (mis. "Malam 22:17, hujan") diperkecil supaya tidak menabrak tombol Menu.
	_fs = FONT_SIZE
	var w := FONT_JAM.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs).x
	while w > MAX_TEXT_W and _fs > 16:
		_fs -= 2
		w = FONT_JAM.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs).x
	size = Vector2(PAD + ICON_W + w + PAD, H)
	position.x = center_x - size.x / 2.0
	queue_redraw()


func _draw() -> void:
	draw_style_box(Tema.kotak("panel_kecil"), Rect2(Vector2.ZERO, size))
	var g: String = {"moon": "bulan", "cave": "gua"}.get(_kind, "surya")
	draw_texture_rect(Tema.ikon(g), Rect2(PAD - 2.0, (H - 26.0) * 0.5, 26.0, 26.0), false)
	Tema.tulis(self, FONT_JAM, Vector2(PAD + ICON_W, H * 0.5 + float(_fs) * 0.34), _text, _fs, Tema.EMAS_TERANG, 3)
