extends Control
## Kendali sentuh: joystick mengambang di kiri, usap di mana saja untuk memutar kamera, tombol besar di kanan bawah.
## Papan ketik/tetikus hanya untuk uji di komputer (WASD, Shift, Spasi, E, B, C, tahan klik kiri untuk memutar).

signal aksi
signal lompat
signal sepeda
signal kamera
signal usap(d: Vector2)

const R_JOY := 92.0

var arahan := Vector2.ZERO
var lari := false
var boleh_sepeda := true
var bersepeda := false
var teks_aksi := ""                  # "" = tombol AKSI redup
var jenis_aksi := ""
var aktif := true: set = _set_aktif
var _joy := -1
var _pusat := Vector2.ZERO
var _ujung := Vector2.ZERO
var _cam := -1
var _tekan: Dictionary = {}          # jari -> nama tombol
var _t := 0.0
var _kunci := Vector2.ZERO
var _pudar := 0.0
var _latar: ColorRect                # semua lingkaran tombol digambar satu shader (hemat draw call)


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	_latar = ColorRect.new()
	_latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_latar.show_behind_parent = true
	var s := Shader.new()
	s.code = """shader_type canvas_item;
uniform vec2 uk = vec2(1280.0, 720.0);
uniform vec4 bulat[8];      // x, y, jari-jari, tebal garis
uniform vec4 isi[8];
uniform vec4 tepi[8];
uniform int jumlah = 0;
void fragment() {
	vec2 p = UV * uk;
	vec4 o = vec4(0.0);
	for (int i = 0; i < jumlah; i++) {
		float d = distance(p, bulat[i].xy) - bulat[i].z;
		if (d > 14.0) { continue; }
		float a = isi[i].a * (1.0 - smoothstep(-1.0, 0.6, d));
		vec3 c = isi[i].rgb;
		float g = tepi[i].a * (1.0 - smoothstep(bulat[i].w * 0.5, bulat[i].w * 0.5 + 1.2, abs(d + bulat[i].w * 0.5)));
		c = mix(c, tepi[i].rgb, g);
		a = max(a, g);
		o.rgb = mix(o.rgb, c, a);
		o.a = a + o.a * (1.0 - a);
	}
	COLOR = o;
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	_latar.material = m
	add_child(_latar)


func _set_aktif(v: bool) -> void:
	aktif = v
	visible = v
	if not v:
		lepas()


func lepas() -> void:
	_joy = -1
	_cam = -1
	_tekan.clear()
	arahan = Vector2.ZERO
	_kunci = Vector2.ZERO


func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		lepas()


## nama -> [pusat, jari-jari]
func tombol() -> Dictionary:
	var s := size
	var aman := 26.0
	var o := {
		"aksi": [Vector2(s.x - aman - 74, s.y - aman - 76), 70.0],
		"lompat": [Vector2(s.x - aman - 212, s.y - aman - 56), 50.0],
		"lari": [Vector2(s.x - aman - 196, s.y - aman - 172), 50.0],
		"kamera": [Vector2(s.x - aman - 46, s.y - aman - 330), 40.0],
	}
	if boleh_sepeda:
		o["sepeda"] = [Vector2(s.x - aman - 84, s.y - aman - 216), 46.0]
	return o


func _kena(p: Vector2) -> String:
	var t := tombol()
	var best := ""
	var bd := INF
	for n: String in t:
		var d: float = p.distance_to(t[n][0]) - float(t[n][1])
		if d < 12.0 and d < bd:
			bd = d
			best = n
	return best


func _mulai(i: int, p: Vector2) -> void:
	var n := _kena(p)
	if n != "":
		_tekan[i] = n
		match n:
			"aksi": aksi.emit()
			"lompat": lompat.emit()
			"lari": lari = not lari
			"sepeda": sepeda.emit()
			"kamera": kamera.emit()
	elif p.x < size.x * 0.42 and p.y > size.y * 0.30 and _joy < 0:
		_joy = i
		_pusat = Vector2(clampf(p.x, R_JOY + 14, size.x * 0.42), clampf(p.y, R_JOY + 14, size.y - R_JOY - 14))
		_ujung = p
		_joystick()
	elif _cam < 0:
		_cam = i


func _joystick() -> void:
	var d := (_ujung - _pusat) / R_JOY
	if d.length() > 1.35:        # pusat ikut bergeser supaya ibu jari tidak "keluar"
		_pusat += (d.length() - 1.35) * d.normalized() * R_JOY
		d = d.normalized() * 1.35
	var l := clampf((d.length() - 0.12) / 0.80, 0.0, 1.0)
	arahan = Vector2(d.x, -d.y).normalized() * l


func _selesai(i: int) -> void:
	_tekan.erase(i)
	if i == _joy:
		_joy = -1
		arahan = Vector2.ZERO
	if i == _cam:
		_cam = -1


func _gui_input(e: InputEvent) -> void:
	if not aktif:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_mulai(e.index, e.position)
		else:
			_selesai(e.index)
		accept_event()
	elif e is InputEventScreenDrag:
		_geser(e.index, e.position, e.relative)
		accept_event()
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_mulai(99, e.position)
		else:
			_selesai(99)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_geser(99, e.position, e.relative)


## Jari dilepas di luar Control (mis. di atas tombol lain) tetap harus menghentikan gerak.
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed:
		_selesai(e.index)


func _geser(i: int, p: Vector2, rel: Vector2) -> void:
	if i == _joy:
		_ujung = p
		_joystick()
	elif i == _cam:
		usap.emit(rel)


func _unhandled_key_input(e: InputEvent) -> void:
	if not aktif or e.is_echo():
		return
	var v: float = 1.0 if e.pressed else 0.0
	match (e as InputEventKey).keycode:
		KEY_W, KEY_UP: _kunci.y = v
		KEY_S, KEY_DOWN: _kunci.y = -v
		KEY_A, KEY_LEFT: _kunci.x = -v
		KEY_D, KEY_RIGHT: _kunci.x = v
		KEY_SHIFT: lari = e.pressed
		KEY_SPACE:
			if e.pressed: lompat.emit()
		KEY_E:
			if e.pressed: aksi.emit()
		KEY_B:
			if e.pressed: sepeda.emit()
		KEY_C:
			if e.pressed: kamera.emit()
		_: return
	if _joy < 0:
		arahan = _kunci.limit_length(1.0)


func _process(dt: float) -> void:
	_t += dt
	_pudar = move_toward(_pudar, 1.0 if _joy >= 0 else 0.0, dt * 5.0)
	queue_redraw()


func _draw() -> void:
	var b := PackedVector4Array()
	var ci := PackedVector4Array()
	var ct := PackedVector4Array()
	var pakai := func(p: Vector2, r: float, w: Color, g: Color, tebal: float) -> void:
		b.append(Vector4(p.x, p.y, r, tebal))
		ci.append(Vector4(w.r, w.g, w.b, w.a))
		ct.append(Vector4(g.r, g.g, g.b, g.a))
	# joystick
	var istirahat := Vector2(150, size.y - 150)
	var c := _pusat if _joy >= 0 else istirahat
	var kn := c + Vector2(arahan.x, -arahan.y) * R_JOY * 0.72
	pakai.call(c, R_JOY, Color(0.04, 0.10, 0.13, 0.22 + 0.14 * _pudar), Color(1, 1, 1, 0.36 + 0.3 * _pudar), 3.0)
	pakai.call(kn, 38.0, Color(1, 1, 1, 0.42 + 0.35 * _pudar), Color(1, 1, 1, 0.8), 2.0)
	# tombol
	var f := get_theme_default_font()
	var t := tombol()
	for n: String in t:
		var p: Vector2 = t[n][0]
		var r: float = t[n][1]
		var ditekan := _tekan.values().has(n)
		var nyala: bool = (n == "lari" and lari) or (n == "sepeda" and bersepeda)
		var redup: bool = n == "aksi" and teks_aksi == ""
		var dasar := Color(0.04, 0.10, 0.13, 0.52)
		var garis := Color(1, 1, 1, 0.55)
		if n == "aksi" and not redup:
			dasar = Color(0.93, 0.52, 0.08, 0.94)
			garis = Color(1, 0.95, 0.8, 0.95)
			var g := 0.5 + 0.5 * sin(_t * 4.0)
			pakai.call(p, r + 6 + g * 5.0, Color(1, 0.8, 0.35, 0.0), Color(1, 0.8, 0.35, 0.5 * (1.0 - g * 0.6)), 4.0)
		elif nyala:
			dasar = Color(0.10, 0.50, 0.52, 0.88)
		if redup:
			garis.a = 0.28
			dasar.a = 0.34
		if ditekan:
			r *= 0.93
			dasar = dasar.lightened(0.15)
		pakai.call(p, r, dasar, garis, 3.0)
		var w := Color(1, 1, 1, 0.45 if redup else 0.97)
		var tulis: String = {"aksi": "AKSI", "lompat": "LOMPAT", "lari": "LARI", "sepeda": "TURUN" if bersepeda else "SEPEDA", "kamera": "FOTO"}[n]
		if n == "aksi" and not redup:
			tulis = {"npc": "BICARA", "barang": "AMBIL", "foto": "FOTO", "rahasia": "BUKA", "tempat": "LIHAT", "keluar": "NAIK"}.get(jenis_aksi, "AKSI")
		var uk := 22 if n == "aksi" else (17 if n != "kamera" else 16)
		_ikon(jenis_aksi if n == "aksi" and jenis_aksi != "" else n, p + Vector2(0, -r * 0.20), r * 0.42, w)
		var l := f.get_string_size(tulis, HORIZONTAL_ALIGNMENT_LEFT, -1, uk).x
		draw_string(f, p + Vector2(-l * 0.5, r * 0.62), tulis, HORIZONTAL_ALIGNMENT_LEFT, -1, uk, w)


	var m := _latar.material as ShaderMaterial
	m.set_shader_parameter("uk", size)
	m.set_shader_parameter("jumlah", b.size())
	while b.size() < 8:
		b.append(Vector4.ZERO)
		ci.append(Vector4.ZERO)
		ct.append(Vector4.ZERO)
	m.set_shader_parameter("bulat", b)
	m.set_shader_parameter("isi", ci)
	m.set_shader_parameter("tepi", ct)


func _ikon(n: String, p: Vector2, s: float, w: Color) -> void:
	match n:
		"npc":      # gelembung bicara
			var k := Rect2(p - Vector2(s, s * 0.72), Vector2(s * 2.0, s * 1.3))
			var sb := StyleBoxFlat.new()
			sb.bg_color = w
			sb.set_corner_radius_all(int(s * 0.45))
			draw_style_box(sb, k)
			draw_colored_polygon([p + Vector2(-s * 0.45, s * 0.5), p + Vector2(0.05 * s, s * 0.5), p + Vector2(-s * 0.55, s * 1.0)], w)
			for i in 3:
				draw_circle(p + Vector2((i - 1) * s * 0.5, -s * 0.07), s * 0.13, Color(0.75, 0.38, 0.05), true, -1.0, true)
		"foto", "kamera":
			var sb := StyleBoxFlat.new()
			sb.bg_color = w
			sb.set_corner_radius_all(int(s * 0.25))
			draw_style_box(sb, Rect2(p - Vector2(s, s * 0.6), Vector2(s * 2.0, s * 1.35)))
			draw_rect(Rect2(p + Vector2(-s * 0.35, -s * 0.85), Vector2(s * 0.7, s * 0.35)), w)
			draw_circle(p + Vector2(0, s * 0.08), s * 0.46, Color(0.05, 0.12, 0.16), true, -1.0, true)
			draw_circle(p + Vector2(0, s * 0.08), s * 0.27, w, true, -1.0, true)
		"lompat":
			draw_colored_polygon([p + Vector2(0, -s), p + Vector2(s * 0.8, 0), p + Vector2(s * 0.32, 0), p + Vector2(s * 0.32, s * 0.7), p + Vector2(-s * 0.32, s * 0.7), p + Vector2(-s * 0.32, 0), p + Vector2(-s * 0.8, 0)], w)
		"lari":
			for i in 2:
				var o := p + Vector2((i - 0.5) * s * 0.9, 0)
				draw_polyline([o + Vector2(-s * 0.35, -s * 0.7), o + Vector2(s * 0.35, 0), o + Vector2(-s * 0.35, s * 0.7)], w, s * 0.26, true)
		"sepeda", "keluar":
			for x in [-0.72, 0.72]:
				draw_arc(p + Vector2(x * s, s * 0.35), s * 0.46, 0, TAU, 24, w, s * 0.13, true)
			draw_polyline([p + Vector2(-s * 0.72, s * 0.35), p + Vector2(-s * 0.25, -s * 0.35), p + Vector2(s * 0.45, -s * 0.35), p + Vector2(0, s * 0.35), p + Vector2(-s * 0.72, s * 0.35)], w, s * 0.12, true)
			draw_polyline([p + Vector2(s * 0.72, s * 0.35), p + Vector2(s * 0.40, -s * 0.62), p + Vector2(s * 0.70, -s * 0.66)], w, s * 0.12, true)
			draw_line(p + Vector2(-s * 0.48, -s * 0.52), p + Vector2(-s * 0.08, -s * 0.52), w, s * 0.15, true)
		"barang", "rahasia":
			draw_rect(Rect2(p + Vector2(-s * 0.8, -s * 0.25), Vector2(s * 1.6, s)), w)
			draw_rect(Rect2(p + Vector2(-s * 0.92, -s * 0.62), Vector2(s * 1.84, s * 0.3)), w)
		_:          # tangan/telunjuk sederhana: lingkaran target
			draw_arc(p, s * 0.72, 0, TAU, 32, w, s * 0.17, true)
			draw_circle(p, s * 0.28, w, true, -1.0, true)
