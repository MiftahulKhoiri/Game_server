extends VBoxContainer
## Kartu peserta Duel Ilmu: potret besar yang bereaksi, titik skor, kombo, dan balon celetukan.

const UI := preload("res://games/education_smp/scripts/belajar/smp_ui.gd")
const Ikon := preload("res://games/education_smp/scripts/inti/ikon.gd")
const POTRET := "res://games/education_smp/assets/inti/potret/%s.png"

var skor := 0
var kombo := 0
var _warna: Color
var _bingkai: PanelContainer
var _potret: TextureRect
var _angka: Label
var _titik: Array[Control] = []
var _kombo_l: Label
var _balon: PanelContainer
var _balon_l: Label
var _n := 5


func siapkan(nama: String, model: String, warna: Color, n: int, cermin: bool) -> void:
	_warna = warna
	_n = n
	custom_minimum_size.x = 232
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bingkai = PanelContainer.new()
	_bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bingkai.clip_contents = true
	_bingkai.custom_minimum_size = Vector2(232, 262)
	_gaya(warna.darkened(0.45), 3)
	add_child(_bingkai)
	_potret = TextureRect.new()
	_potret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_potret.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_potret.flip_h = cermin
	if ResourceLoader.exists(POTRET % model):
		_potret.texture = load(POTRET % model)
	_bingkai.add_child(_potret)
	var h := UI.hbox(10)
	var l := UI.label(nama, 25, UI.INK, false)
	l.add_theme_font_override("font", UI.tebal())
	l.clip_text = true
	UI.expand(l)
	h.add_child(l)
	_angka = UI.label("0", 42, warna, false)
	h.add_child(_angka)
	add_child(h)
	var t := UI.hbox(8)
	for i in n:
		var x := Panel.new()
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		x.custom_minimum_size = Vector2(0, 14)
		UI.expand(x)
		x.add_theme_stylebox_override("panel", UI.box(UI.GELAP, 7))
		t.add_child(x)
		_titik.append(x)
	add_child(t)
	_kombo_l = UI.label(" ", 24, UI.KUNYIT, false)
	_kombo_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_kombo_l)
	_balon = UI.panel(Color("ece5d3"), 14)
	_balon_l = UI.label("", 22, UI.GELAP)
	_balon_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_balon.add_child(_balon_l)
	add_child(_balon)
	_balon.modulate.a = 0.0


func _gaya(isi: Color, tebal: int) -> void:
	var s := UI.box(isi, 18, _warna, tebal)
	s.set_content_margin_all(4)
	s.content_margin_top = 14
	_bingkai.add_theme_stylebox_override("panel", s)


func bilang(t: String) -> void:
	_balon_l.text = t
	_balon.modulate.a = 1.0 if t != "" else 0.0
	if t != "":
		UI.pop(_balon)


## Hasil soal ke-i. benar: melompat, titik terisi, "+1"; belum tepat: menggeleng pelan (tidak ada yang berkurang).
func hasil(i: int, benar: bool) -> void:
	_titik[i].add_theme_stylebox_override("panel", UI.box(_warna if benar else UI.GARIS, 7))
	kombo = kombo + 1 if benar else 0
	_kombo_l.text = "Kombo %d!" % kombo if kombo >= 2 else " "
	if not is_inside_tree():
		skor += int(benar)
		return
	_bingkai.pivot_offset = _bingkai.size * Vector2(0.5, 1.0)
	var tw := create_tween()
	if benar:
		skor += 1
		_angka.text = str(skor)
		UI.pop(_angka)
		_gaya(_warna.darkened(0.15), 6)
		tw.tween_property(_bingkai, "scale", Vector2(1.04, 0.94), 0.08)
		tw.tween_property(_bingkai, "scale", Vector2(0.97, 1.07), 0.12)
		tw.tween_property(_bingkai, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
		_melayang("+1")
		if kombo >= 2:
			UI.pop(_kombo_l)
	else:
		_gaya(_warna.darkened(0.6), 3)
		for r in [-0.035, 0.035, -0.02, 0.0]:
			tw.tween_property(_bingkai, "rotation", r, 0.08)


func tenang() -> void:
	_gaya(_warna.darkened(0.45), 3)


func rayakan() -> void:
	_bingkai.pivot_offset = _bingkai.size * Vector2(0.5, 1.0)
	_gaya(_warna.darkened(0.1), 7)
	var tw := create_tween().set_loops(3)
	tw.tween_property(_bingkai, "scale", Vector2(0.97, 1.06), 0.16)
	tw.tween_property(_bingkai, "scale", Vector2.ONE, 0.2)


func _melayang(t: String) -> void:
	var l := UI.label(t, 54, UI.KUNYIT, false)
	l.add_theme_color_override("font_outline_color", UI.GELAP)
	l.add_theme_constant_override("outline_size", 12)
	l.top_level = true
	add_child(l)
	l.global_position = _bingkai.global_position + Vector2(_bingkai.size.x * 0.5 - 34, 90)
	var tw := l.create_tween()
	tw.tween_property(l, "global_position:y", l.global_position.y - 80.0, 0.8).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.25)
	tw.tween_callback(l.queue_free)
