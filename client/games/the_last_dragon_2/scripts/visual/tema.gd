extends RefCounted
## Tema antarmuka The Last Dragon 3.0.0: logam tempa gelap berbingkai emas tua dan perkamen (gambar dari tools/tld_aset/tampilan/ui.py).
##   Tema.pasang(node)          -> semua Control teratas di bawah `node` memakai tema ini
##   Tema.latar(control)        -> latar layar penuh (dinding batu temaram)
##   Tema.judul(label)          -> tulisan judul (Cinzel, emas)      Tema.baris(isi) -> baris daftar berbingkai
##   Tema.kotak("panel")        -> StyleBox bernama                  Tema.ikon("tas") -> gambar ikon timbul emas

const UI := "res://games/the_last_dragon_2/assets/ui/"
const HURUF := "res://games/the_last_dragon_2/assets/fonts/"
const EMAS := Color("e8c983")
const EMAS_TERANG := Color("fbe7b4")
const GADING := Color("ece0c8")
const REDUP := Color("b3a58c")
const TINTA := Color("2e1c0e")

static var _tema: Theme
static var _kotak := {}
static var _gambar := {}
static var _judul: FontFile
static var _isi: FontFile
static var _tebal: FontFile


static func huruf_judul() -> Font:
	if _judul == null:
		_judul = load(HURUF + "Cinzel.ttf")
	return _judul


static func huruf() -> Font:
	if _isi == null:
		_isi = load(HURUF + "AlegreyaSans-Medium.ttf")
	return _isi


static func huruf_tebal() -> Font:
	if _tebal == null:
		_tebal = load(HURUF + "AlegreyaSans-Bold.ttf")
	return _tebal


static func gambar(nama: String) -> Texture2D:
	if not _gambar.has(nama):  # disimpan: gambar yang hanya dipakai _draw() tidak boleh lepas dari ingatan
		_gambar[nama] = load(UI + nama + ".png")
	return _gambar[nama]


static func ikon(nama: String) -> Texture2D:
	return gambar("ikon/" + nama)


## [berkas, tepi gambar, luber keluar, jarak isi x, jarak isi y]
const KOTAK := {
	"panel": ["panel", 52, 8, 34, 28],
	"panel_kecil": ["panel_kecil", 22, 4, 12, 7],
	"baris": ["panel_baris", 20, 2, 14, 8],
	"perkamen": ["perkamen", 46, 8, 40, 30],
	"tombol": ["tombol", 24, 3, 18, 8],
	"tombol_tekan": ["tombol_tekan", 24, 3, 18, 8],
	"tombol_pilih": ["tombol_pilih", 24, 3, 18, 8],
	"tombol_mati": ["tombol_mati", 24, 3, 18, 8],
	"bar_bingkai": ["bar_bingkai", 13, 1, 0, 0],
	"bar_isi": ["bar_isi", 9, 0, 0, 0],
}


static func kotak(nama: String) -> StyleBoxTexture:
	if _kotak.has(nama):
		return _kotak[nama]
	var d: Array = KOTAK[nama]
	var sb := StyleBoxTexture.new()
	sb.texture = gambar(d[0])
	sb.set_texture_margin_all(float(d[1]))
	sb.set_expand_margin_all(float(d[2]))
	sb.content_margin_left = float(d[3])
	sb.content_margin_right = float(d[3])
	sb.content_margin_top = float(d[4])
	sb.content_margin_bottom = float(d[4])
	_kotak[nama] = sb
	return sb


static func tema() -> Theme:
	if _tema != null:
		return _tema
	var t := Theme.new()
	t.default_font = huruf()
	t.default_font_size = 22
	t.set_color("font_color", "Label", GADING)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.55))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_constant("line_spacing", "Label", 0)
	var kosong := StyleBoxEmpty.new()
	for jenis: String in ["Button", "OptionButton", "MenuButton"]:
		t.set_font("font", jenis, huruf_tebal())
		for pasangan: Array in [["normal", "tombol"], ["hover", "tombol"], ["pressed", "tombol_tekan"], ["hover_pressed", "tombol_tekan"], ["disabled", "tombol_mati"]]:
			t.set_stylebox(pasangan[0], jenis, kotak(pasangan[1]))
		t.set_stylebox("focus", jenis, kosong)
		t.set_color("font_color", jenis, GADING)
		t.set_color("font_hover_color", jenis, GADING)
		t.set_color("font_focus_color", jenis, GADING)
		t.set_color("font_pressed_color", jenis, EMAS_TERANG)
		t.set_color("font_hover_pressed_color", jenis, EMAS_TERANG)
		t.set_color("font_disabled_color", jenis, Color(REDUP, 0.55))
		t.set_color("font_outline_color", jenis, Color(0, 0, 0, 0.75))
		t.set_constant("outline_size", jenis, 4)
		t.set_constant("h_separation", jenis, 10)
		t.set_constant("icon_max_width", jenis, 40)
		t.set_color("icon_disabled_color", jenis, Color(1, 1, 1, 0.4))
	for s: String in ["CheckButton", "CheckBox"]:
		for n: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			t.set_stylebox(n, s, kosong)
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			t.set_color(c, s, GADING)
		t.set_icon("checked", s, gambar("saklar_ya"))
		t.set_icon("unchecked", s, gambar("saklar_tidak"))
		t.set_icon("checked_disabled", s, gambar("saklar_ya"))
		t.set_icon("unchecked_disabled", s, gambar("saklar_tidak"))
	var alur := StyleBoxFlat.new()
	alur.bg_color = Color(0.05, 0.04, 0.035, 0.9)
	alur.border_color = Color("6b4f24")
	alur.set_border_width_all(1)
	alur.set_corner_radius_all(4)
	alur.content_margin_top = 5
	alur.content_margin_bottom = 5
	var terisi := alur.duplicate() as StyleBoxFlat
	terisi.bg_color = Color("a87a33")
	t.set_stylebox("slider", "HSlider", alur)
	t.set_stylebox("grabber_area", "HSlider", terisi)
	t.set_stylebox("grabber_area_highlight", "HSlider", terisi)
	for n: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(n, "HSlider", gambar("geser"))
	t.set_stylebox("panel", "PanelContainer", kotak("panel"))
	t.set_stylebox("panel", "Panel", kotak("panel"))
	t.set_stylebox("panel", "PopupMenu", kotak("panel_kecil"))
	t.set_stylebox("panel", "PopupPanel", kotak("panel_kecil"))
	var isian := StyleBoxFlat.new()
	isian.bg_color = Color(0.06, 0.05, 0.045, 0.92)
	isian.border_color = Color("8a6a34")
	isian.set_border_width_all(2)
	isian.set_corner_radius_all(5)
	isian.set_content_margin_all(12)
	var isian_f := isian.duplicate() as StyleBoxFlat
	isian_f.border_color = EMAS
	for j: String in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", j, isian)
		t.set_stylebox("focus", j, isian_f)
		t.set_stylebox("read_only", j, isian)
		t.set_color("font_color", j, GADING)
		t.set_color("font_placeholder_color", j, Color(REDUP, 0.7))
		t.set_color("caret_color", j, EMAS)
	var rel := StyleBoxFlat.new()
	rel.bg_color = Color(0, 0, 0, 0.35)
	rel.set_corner_radius_all(4)
	rel.content_margin_left = 5
	rel.content_margin_right = 5
	var pegangan := StyleBoxFlat.new()
	pegangan.bg_color = Color("8f6c35")
	pegangan.set_corner_radius_all(4)
	for sb: String in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sb, rel)
		for n: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(n, sb, pegangan)
	t.set_stylebox("background", "ProgressBar", kotak("bar_bingkai"))
	var isi := kotak("bar_isi").duplicate() as StyleBoxTexture
	isi.modulate_color = Color("c9962f")
	isi.set_expand_margin_all(-3.0)
	t.set_stylebox("fill", "ProgressBar", isi)
	for n: String in ["tab_selected"]:
		t.set_stylebox(n, "TabContainer", kotak("tombol_pilih"))
		t.set_stylebox(n, "TabBar", kotak("tombol_pilih"))
	for n: String in ["tab_unselected", "tab_hovered"]:
		t.set_stylebox(n, "TabContainer", kotak("tombol"))
		t.set_stylebox(n, "TabBar", kotak("tombol"))
	t.set_color("default_color", "RichTextLabel", GADING)
	t.set_font("bold_font", "RichTextLabel", huruf_tebal())
	_tema = t
	return t


## Pasang tema pada semua Control teratas (tema menurun ke anak-anaknya, tetapi tidak melewati CanvasLayer/Node).
static func pasang(n: Node) -> void:
	if n is Control:
		if (n as Control).theme == null:
			(n as Control).theme = tema()
		return
	for c in n.get_children():
		pasang(c)


## Latar layar penuh: dinding batu temaram. Dipakai mengganti latar polos.
static func latar(ke: Node) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load(UI + "latar.jpg") as Texture2D
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	ke.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return r


static func judul(l: Label, warna := EMAS) -> Label:
	l.add_theme_font_override("font", huruf_judul())
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 5)
	return l


## Garis hias di bawah judul.
static func hiasan(lebar := 420.0) -> TextureRect:
	var r := TextureRect.new()
	r.texture = gambar("hiasan")
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(lebar, 20)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Bungkus satu baris daftar dengan bingkai tipis.
static func baris(isi: Control) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", kotak("baris"))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_child(isi)
	return p


## Tombol yang sedang terpilih (merah tua) atau tombol utama.
static func utama(b: Button, ya := true) -> void:
	for n: String in ["normal", "hover"]:
		if ya:
			b.add_theme_stylebox_override(n, kotak("tombol_pilih"))
		else:
			b.remove_theme_stylebox_override(n)


## Tulisan di gambar ulang (HUD): tepi gelap tipis lalu isi.
static func tulis(c: CanvasItem, f: Font, di: Vector2, teks: String, ukuran: int, warna: Color, tepi := 4) -> void:
	if tepi > 0:
		c.draw_string_outline(f, di, teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, tepi, Color(0.04, 0.02, 0.01, 0.85))
	c.draw_string(f, di, teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, warna)


static func lebar(f: Font, teks: String, ukuran: int) -> float:
	return f.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran).x


## Panggung pratinjau 3D (profil, atribut, rekrut, latihan, dialog): dinding batu temaram, cahaya utama hangat, cahaya tepi dingin,
## dan alas batu bundar bila `alas`.
static func panggung(vp: SubViewport, alas := true, dinding := true) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR if dinding else Environment.BG_CLEAR_COLOR
	env.background_color = Color("17110d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9b3c4")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var utama_l := DirectionalLight3D.new()
	utama_l.rotation = Vector3(deg_to_rad(-30), deg_to_rad(-38), 0)
	utama_l.light_color = Color("ffe0b4")
	utama_l.light_energy = 1.05
	utama_l.shadow_enabled = _mutu() >= 1 and dinding
	utama_l.directional_shadow_max_distance = 6.0
	vp.add_child(utama_l)
	var tepi := DirectionalLight3D.new()
	tepi.rotation = Vector3(deg_to_rad(-20), deg_to_rad(150), 0)
	tepi.light_color = Color("8fb0e8")
	tepi.light_energy = 0.95
	vp.add_child(tepi)
	if dinding:
		var d := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(6.4, 3.6)
		d.mesh = q
		var dm := StandardMaterial3D.new()
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.albedo_texture = load(UI + "latar.jpg")
		dm.albedo_color = Color(1.5, 1.4, 1.3)
		d.material_override = dm
		d.position = Vector3(0, 0.8, -1.7)
		vp.add_child(d)
	if alas:
		var a := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.62
		c.bottom_radius = 0.70
		c.height = 0.12
		c.radial_segments = 40
		a.mesh = c
		var am := StandardMaterial3D.new()
		am.albedo_texture = load("res://games/the_last_dragon_2/assets/bahan/lantai_batu_d.jpg")
		am.normal_enabled = true
		am.normal_texture = load("res://games/the_last_dragon_2/assets/bahan/lantai_batu_n.jpg")
		am.uv1_triplanar = true
		am.uv1_scale = Vector3(0.9, 0.9, 0.9)
		a.material_override = am
		a.position.y = -0.06
		vp.add_child(a)


## Mutu grafis pilihan pemain. Session diambil lewat pohon adegan: berkas ini juga dimuat uji sebelum autoload tersedia.
static func _mutu() -> int:
	var t := Engine.get_main_loop() as SceneTree
	var ses: Node = t.root.get_node_or_null("Session") if t != null else null
	return int(ses.get("quality")) if ses != null else 1
