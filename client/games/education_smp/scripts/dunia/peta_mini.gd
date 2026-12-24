extends Control
## Peta: bulat kecil yang berputar mengikuti kamera, atau penuh (`penuh = true`: geser, cubit, ketuk tempat). Memakai foto udara peta.

signal ditekan                       # peta kecil disentuh
signal pilih(id: String)             # nama tempat pada peta penuh diketuk

const D := "res://games/education_smp/assets/dunia/peta/"
const WARNA := {"garasi": "f0a02c", "sekolah": "5a9af0", "masjid": "46c48a", "pasar": "f07a3a", "pasar_ikan": "f07a3a", "pasar_induk": "f07a3a", "lapangan": "8ac84a", "taman": "8ac84a", "sawah": "b8c83a",
	"telaga": "4ab4e8", "dermaga": "4ab4e8", "jembatan": "c8b090", "mercusuar": "e85a48", "rumah_warga": "e0b088", "rumah_nelayan": "e0b088"}

var info: Dictionary
var batas: Array
var tempat: Array = []               # daftar_tempat()
var penuh := false
var pusat := Vector2.ZERO
var skala := 0.9                     # piksel per meter
var posisi := Vector2.ZERO
var hadap := 0.0
var putar := 0.0                     # yaw kamera (peta kecil)
var tujuan := Vector2.INF
var garis := PackedVector2Array()
var titik_lain: Array = []           # [[Vector2, Color], ...] tokoh penting
var _gambar: Texture2D
var _jari: Dictionary = {}
var _geser := 0.0
var _jalan: Array = []
var _bulat: ShaderMaterial


func _init() -> void:
	custom_minimum_size = Vector2(176, 176)
	size = Vector2(176, 176)
	clip_contents = true


func pasang(i: Dictionary, daftar: Array) -> void:
	info = i
	batas = i.batas
	tempat = daftar
	_gambar = load(D + "%s_atas.jpg" % i.id)
	_jalan.clear()
	for c: Dictionary in i.get("cabang", []) + [i]:
		var t := PackedVector2Array()
		var a: Array = c.titik
		for k in range(0, a.size(), 9):
			t.append(Vector2(a[k], a[k + 2]))
		if c.get("tutup", true):
			t.append(t[0])
		_jalan.append([t, c.lebar])
	queue_redraw()


func perbarui(p: Vector3, yaw: float, yaw_kamera: float) -> void:
	posisi = Vector2(p.x, p.z)
	hadap = yaw
	putar = yaw_kamera
	if not penuh:
		pusat = posisi
	queue_redraw()


func paskan() -> void:
	pusat = posisi
	skala = clampf(minf(size.x, size.y) / 330.0, 1.0, 3.0)


func _ke(p: Vector2) -> Vector2:
	var d := (p - pusat) * skala
	return size * 0.5 + (d if penuh else d.rotated(putar))


func _draw() -> void:
	if info.is_empty():
		return
	var tg := size * 0.5
	var r := size.x * 0.5
	if not penuh:
		if _bulat == null:
			_bulat = ShaderMaterial.new()
			var s := Shader.new()
			s.code = """shader_type canvas_item;
uniform vec2 pusat = vec2(88.0);
uniform float jari = 88.0;
varying vec2 dunia;
void vertex() { dunia = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() { COLOR.a *= 1.0 - smoothstep(jari - 1.5, jari, distance(dunia, pusat)); }"""
			_bulat.shader = s
			material = _bulat
		var gt := get_global_transform()
		_bulat.set_shader_parameter("pusat", gt * tg)
		_bulat.set_shader_parameter("jari", r * gt.get_scale().x)
		draw_circle(tg, r, Color("26352c"))
		draw_set_transform(tg, putar, Vector2.ONE * skala)
		draw_texture_rect(_gambar, Rect2(Vector2(batas[0], batas[1]) - pusat, Vector2(batas[2] - batas[0], batas[3] - batas[1])), false, Color(0.92, 0.95, 0.92))
		draw_set_transform(Vector2.ZERO)
	else:
		material = null
		draw_rect(Rect2(Vector2.ZERO, size), Color("1c2a22"))
		draw_texture_rect(_gambar, Rect2(_ke(Vector2(batas[0], batas[1])), Vector2(batas[2] - batas[0], batas[3] - batas[1]) * skala), false)
	for lapis in (2 if penuh else 0):       # peta kecil: jalan sudah tampak di foto udara
		for e in _jalan:
			var o := PackedVector2Array()
			for p: Vector2 in e[0]:
				var q := _ke(p)
				if penuh or q.distance_to(tg) < r + 60.0:
					o.append(q)
				else:
					if o.size() > 1:
						_garis_jalan(o, e[1], lapis)
					o = PackedVector2Array()
			if o.size() > 1:
				_garis_jalan(o, e[1], lapis)
	if garis.size() > 1:
		var o := PackedVector2Array()
		for p in garis:
			o.append(_ke(p))
		draw_polyline(o, Color(0.25, 0.12, 0.0, 0.7), 9.0 if penuh else 7.0, true)
		draw_polyline(o, Color("ffb020"), 5.0 if penuh else 4.0, true)
	var f := get_theme_default_font()
	var kotak: Array[Rect2] = []
	for t: Dictionary in tempat:
		var c := _ke(Vector2(t.pos.x, t.pos.z))
		if not penuh and c.distance_to(tg) > r - 6:
			continue
		var w := Color(WARNA.get(t.jenis, "d8dcd4"))
		draw_circle(c, 9.0 if penuh else 6.0, Color(0, 0, 0, 0.7), true, -1.0, true)
		draw_circle(c, 6.5 if penuh else 4.2, w, true, -1.0, true)
		kotak.append(Rect2(c - Vector2(9, 9), Vector2(18, 18)))
	if penuh:
		for t: Dictionary in tempat:
			var c := _ke(Vector2(t.pos.x, t.pos.z))
			if not Rect2(Vector2.ZERO, size).grow(60).has_point(c):
				continue
			var uk := 20
			var tw := f.get_string_size(t.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, uk).x
			for g: Vector2 in [Vector2(-tw * 0.5, -16), Vector2(-tw * 0.5, 32), Vector2(16, 7), Vector2(-tw - 16, 7)]:
				var k := Rect2(c + g + Vector2(-5, -uk), Vector2(tw + 10, uk + 7))
				var bebas := true
				for q in kotak:
					if q.intersects(k):
						bebas = false
						break
				if bebas:
					kotak.append(k)
					draw_rect(k, Color(0.04, 0.08, 0.08, 0.74))
					draw_string(f, c + g, t.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, uk, Color.WHITE)
					break
	for q in titik_lain:
		var c := _ke(q[0])
		if penuh or c.distance_to(tg) < r - 8:
			draw_circle(c, 7.0, Color(0, 0, 0, 0.8), true, -1.0, true)
			draw_circle(c, 5.0, q[1], true, -1.0, true)
	if tujuan != Vector2.INF:
		var c := _ke(tujuan)
		if not penuh:
			c = tg + (c - tg).limit_length(r - 15)
		var g := 1.0 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
		draw_circle(c, 11.0 * g, Color(0, 0, 0, 0.8), true, -1.0, true)
		draw_circle(c, 9.0 * g, Color("ffb020"), true, -1.0, true)
		draw_circle(c, 4.0, Color("5a2a00"), true, -1.0, true)
	var pp := _ke(posisi)
	var sd := -hadap if penuh else putar - hadap
	var m := Transform2D(sd, pp)
	draw_colored_polygon(m * PackedVector2Array([Vector2(0, -16), Vector2(12, 12), Vector2(0, 6), Vector2(-12, 12)]), Color(0.05, 0.1, 0.15))
	draw_colored_polygon(m * PackedVector2Array([Vector2(0, -12), Vector2(8.5, 9), Vector2(0, 4), Vector2(-8.5, 9)]), Color.WHITE)
	if not penuh:
		draw_arc(tg, r - 3, 0, TAU, 64, Color(0.03, 0.08, 0.10, 0.9), 5.0, true)
		draw_arc(tg, r - 5, 0, TAU, 64, Color(1, 1, 1, 0.75), 2.0, true)
		var u := tg + Vector2(0, -(r - 17)).rotated(putar)
		draw_circle(u, 10, Color(0.75, 0.16, 0.12), true, -1.0, true)
		draw_string(f, u + Vector2(-5, 5), "U", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


func _garis_jalan(o: PackedVector2Array, lebar: float, lapis: int) -> void:
	var w := maxf(3.0, lebar * skala * 0.8)
	draw_polyline(o, Color(0, 0, 0, 0.35) if lapis == 0 else Color(0.96, 0.94, 0.88, 0.62), w + (3.0 if lapis == 0 else 0.0), true)


func besarkan(f: float) -> void:
	skala = clampf(skala * f, 0.6, 5.0)
	_jepit()


func _jepit() -> void:
	pusat = pusat.clamp(Vector2(batas[0], batas[1]), Vector2(batas[2], batas[3]))


func _gui_input(e: InputEvent) -> void:
	if not penuh:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			ditekan.emit()
			accept_event()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_jari[e.index] = e.position
			_geser = 0.0
		else:
			_jari.erase(e.index)
	elif e is InputEventScreenDrag:
		if _jari.size() >= 2:
			var k := _jari.keys()
			var l: float = _jari[k[0]].distance_to(_jari[k[1]])
			_jari[e.index] = e.position
			besarkan(clampf(_jari[k[0]].distance_to(_jari[k[1]]) / maxf(l, 1.0), 0.8, 1.25))
			_geser = 99.0
		else:
			_tarik(e.relative)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_tarik(e.relative)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			besarkan(1.12)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			besarkan(0.89)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_geser = 0.0
			elif _geser < 14.0:
				var best := 38.0
				var id := ""
				for t: Dictionary in tempat:
					var d := _ke(Vector2(t.pos.x, t.pos.z)).distance_to(e.position)
					if d < best:
						best = d
						id = t.id
				if id != "":
					pilih.emit(id)
	queue_redraw()


func _tarik(d: Vector2) -> void:
	_geser += d.length()
	pusat -= d / skala
	_jepit()


func _process(_dt: float) -> void:
	if is_visible_in_tree() and (penuh or tujuan != Vector2.INF):
		queue_redraw()
