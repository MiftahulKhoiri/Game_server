extends Control
## Peta: mode mini (bulat, berputar mengikuti kendaraan) dan mode penuh (geser + perbesar, utara di atas).
## Garis rute oranye mengikuti jalan dari kendaraan ke tujuan (lihat rute.gd).

const WARNA_JENIS := {
	"garasi": Color("f08a1c"), "pom": Color("e0503a"), "toko_kelontong": Color("e8b83a"), "toko_sayur": Color("6cc04a"), "pasar": Color("2fb8a8"),
	"toko_bangunan": Color("5a8ae0"), "gudang": Color("b0b8c4"), "depot_air": Color("4ab4e8"), "rumah_warga": Color("d8a07a"), "rumah_dibangun": Color("c88a3a"),
	"penggergajian": Color("a8743c"), "pabrik_bata": Color("c0603a"), "kebun_apel": Color("e04848"), "kebun_sayur": Color("4a9a34"),
	"tpi": Color("3a9ad8"), "pasar_ikan": Color("2fb8a8"), "toko_alat": Color("5a8ae0"), "rumah_makan": Color("e8783a"), "pelabuhan": Color("4a78c8"), "gudang_ikan": Color("a8c8d8"),
	"tambak_garam": Color("e8ecec"), "koperasi": Color("4ab890"), "kebun_kelapa": Color("8aa83a"), "rumput_laut": Color("a85a5a"), "mercusuar": Color("e85040"), "rumah_nelayan": Color("d8a07a"),
	"toko_mebel": Color("b8804a"), "toko_elektronik": Color("4a7ae8"), "kantor_paket": Color("f0701c"), "pabrik_minuman": Color("30a878"), "terminal_sayur": Color("5aa838"), "pasar_induk": Color("2fb8a8"),
	"swalayan": Color("e84848"), "apotek": Color("40c890"), "sekolah": Color("6a9ae0"), "kebun_teh": Color("3aa860"), "pabrik_teh": Color("88b848"), "peternakan": Color("c86a4a"), "kios_tani": Color("a8c83a"),
}
const HURUF := {"garasi": "G", "pom": "B", "toko_kelontong": "K", "toko_sayur": "S", "pasar": "P", "toko_bangunan": "T", "gudang": "U", "depot_air": "A",
	"rumah_warga": "R", "rumah_dibangun": "D", "penggergajian": "W", "pabrik_bata": "M", "kebun_apel": "L", "kebun_sayur": "Y",
	"tpi": "I", "pasar_ikan": "P", "toko_alat": "J", "rumah_makan": "N", "pelabuhan": "H", "gudang_ikan": "U", "tambak_garam": "M", "koperasi": "O", "kebun_kelapa": "K", "rumput_laut": "L",
	"mercusuar": "C", "rumah_nelayan": "R",
	"toko_mebel": "M", "toko_elektronik": "E", "kantor_paket": "Q", "pabrik_minuman": "F", "terminal_sayur": "Y", "pasar_induk": "P", "swalayan": "S", "apotek": "+", "sekolah": "Z", "kebun_teh": "E", "pabrik_teh": "F", "peternakan": "C", "kios_tani": "V"}

var info: Dictionary
var garis: Array = []          # [PackedVector2Array, PackedByteArray, lebar jalan]
var penuh := false
var pusat := Vector2.ZERO
var skala := 0.55              # piksel per meter
var arah := 0.0
var posisi := Vector2.ZERO
var tujuan := ""
var rute := PackedVector2Array()
var gambar: Texture2D
var lain: Array = []           # kendaraan lalu lintas (Vector2)
var tampil_pemain := true
var _jari: Dictionary = {}
var lembar: Texture2D          # lembar HUD (scripts/cap_hud.gd); null = gambar biasa
var letak_cap: Dictionary = {}
var geser_cap := Vector2.ZERO
var px := 1.0
var _mesh_jalan: ArrayMesh


func pasang(i: Dictionary) -> void:
	info = i
	garis.clear()
	for c: Dictionary in i.get("cabang", []) + [i]:
		var titik := PackedVector2Array()
		var jenis := PackedByteArray()
		var a: Array = c.titik
		var utama: bool = c.has("jenis")
		for k in range(0, a.size(), 9):
			titik.append(Vector2(a[k], a[k + 2]))
			jenis.append(int(c.jenis[k / 3]) if utama else (0 if c.get("aspal", false) else 1))
		titik.append(titik[0] if utama or c.get("tutup", false) else Vector2(a[-3], a[-1]))
		jenis.append(jenis[0])
		garis.append([titik, jenis, c.lebar])
	var g := "res://games/juragan_cargo/assets/peta/%s_atas.jpg" % i.id
	if ResourceLoader.exists(g):
		gambar = load(g)
	clip_contents = true
	queue_redraw()


func _ke(p: Vector2) -> Vector2:
	var d := (p - pusat) * skala
	return size * 0.5 + (d if penuh else d.rotated(arah))


func perbarui(p: Vector3, yaw: float) -> void:
	posisi = Vector2(p.x, p.z)
	arah = yaw
	if not penuh:
		pusat = posisi
	queue_redraw()


## Semua jalan menjadi satu mesh 2D (pinggir gelap + isi) supaya sekali gambar.
func _buat_mesh() -> void:
	var v := PackedVector2Array()
	var c := PackedColorArray()
	for lapis in 2:
		for e in garis:
			var t: PackedVector2Array = e[0]
			for i in t.size() - 1:
				var a := t[i]
				var b := t[i + 1]
				var n := (b - a).orthogonal().normalized() * (float(e[2]) * 0.62 + (4.6 if lapis == 0 else 0.0))
				var d := (b - a).normalized() * 1.2
				a -= d
				b += d
				var w := Color(0, 0, 0, 0.55) if lapis == 0 else (Color("e8e4da") if e[1][i] == 0 else Color("c08a52"))
				for q in [a - n, b - n, b + n, a - n, b + n, a + n]:
					v.append(q)
					c.append(w)
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = v
	ar[Mesh.ARRAY_COLOR] = c
	_mesh_jalan = ArrayMesh.new()
	_mesh_jalan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)


func _cap(r: Rect2, c: Vector2, uk: float, sudut := 0.0) -> void:
	draw_set_transform(c, sudut)
	draw_texture_rect_region(lembar, Rect2(Vector2.ONE * -uk * 0.5, Vector2.ONE * uk), Rect2((r.position + geser_cap) * px, r.size * px))


func _draw_mini() -> void:
	const C := preload("res://games/juragan_cargo/scripts/cap_hud.gd")
	var r := size.x * 0.5
	var tg := size * 0.5
	if material == null:
		material = ShaderMaterial.new()
		material.shader = load("res://games/juragan_cargo/shader/peta_mini.gdshader")
		_buat_mesh()
	material.set_shader_parameter("jari", r)
	material.set_shader_parameter("pusat", global_position + tg)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.11, 0.09, 0.80))
	draw_mesh(_mesh_jalan, null, Transform2D(arah, Vector2.ONE * skala, 0.0, tg) * Transform2D(0.0, -pusat))
	if rute.size() > 1:
		var o := PackedVector2Array()
		var dalam := false
		for p in rute:
			var q := _ke(p)
			if q.distance_to(tg) < r + 30.0:
				o.append(q)
				dalam = true
			elif dalam:
				break
		if o.size() > 1:
			draw_polyline(o, Color("ff7a18"), maxf(5.0, 6.4 * skala))
	for q: Vector2 in lain:
		if _ke(q).distance_to(tg) < r:
			_cap(C.LAIN, _ke(q), 13.0)
	for id in info.tempat:
		var t: Dictionary = info.tempat[id]
		var c := _ke(Vector2(t.pos[0], t.pos[2]))
		if c.distance_to(tg) < r and id != tujuan:
			_cap(letak_cap[t.jenis], c, 24.0)
	if tujuan != "" and info.tempat.has(tujuan):
		var t: Dictionary = info.tempat[tujuan]
		_cap(C.TUJUAN, tg + (_ke(Vector2(t.pos[0], t.pos[2])) - tg).limit_length(r - 17), 36.0 * (1.0 + 0.14 * sin(Time.get_ticks_msec() * 0.006)))
	_cap(C.PEMAIN, tg, 34.0)
	draw_set_transform(Vector2.ZERO)
	draw_arc(tg, r - 3, 0, TAU, 48, Color(1, 1, 1, 0.55), 4.0)


func _draw() -> void:
	if info.is_empty():
		return
	if not penuh and lembar != null:
		_draw_mini()
		return
	var r := size.x * 0.5
	var tg := size * 0.5
	if penuh:
		draw_rect(Rect2(Vector2.ZERO, size), Color("1c2a22"))
		if gambar != null:
			var b: Array = info.batas
			draw_texture_rect(gambar, Rect2(_ke(Vector2(b[0], b[1])), Vector2(b[2] - b[0], b[3] - b[1]) * skala), false)
	else:
		draw_circle(tg, r, Color(0.07, 0.11, 0.09, 0.78), true, -1.0, true)
	var lb := maxf(4.0, float(info.get("lebar", 9.4)) * skala)
	for lapis_g in 2:
		for e in garis:
			_gambar_jalan(e, lapis_g, r, tg)
	for i in rute.size() - 1:
		var a := _ke(rute[i])
		var b := _ke(rute[i + 1])
		if penuh or (a.distance_to(tg) < r - 6 and b.distance_to(tg) < r - 6):
			draw_line(a, b, Color("ff7a18"), lb * 0.85 + 1.0, true)
	for q: Vector2 in lain:
		var c := _ke(q)
		if penuh or c.distance_to(tg) < r - 8:
			draw_circle(c, 4.0, Color("5ab8ff"), true, -1.0, true)
	var f := get_theme_default_font()
	var urut: Array = info.tempat.keys()
	urut.sort_custom(func(x: String, y: String) -> bool: return _utama(x) > _utama(y))
	var kotak: Array[Rect2] = []
	for id in urut:      # titik dulu, supaya tulisan tidak menimpa titik lain
		var t: Dictionary = info.tempat[id]
		var c := _ke(Vector2(t.pos[0], t.pos[2]))
		if not penuh and c.distance_to(tg) > r - 10:
			continue
		var rr := (15.0 if skala > 0.7 else 12.0) if penuh else 9.0
		draw_circle(c, rr + 2, Color(0, 0, 0, 0.75), true, -1.0, true)
		draw_circle(c, rr, WARNA_JENIS.get(t.jenis, Color.WHITE), true, -1.0, true)
		var h: String = HURUF.get(t.jenis, "?")
		var hs := int(rr * 1.35)
		draw_string(f, c + Vector2(-f.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x * 0.5, hs * 0.36), h, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, Color(0.06, 0.06, 0.08))
		kotak.append(Rect2(c - Vector2(rr, rr), Vector2(rr, rr) * 2.0))
	if penuh:
		for id in urut:
			var t: Dictionary = info.tempat[id]
			var c := _ke(Vector2(t.pos[0], t.pos[2]))
			var s := 21
			var tw := f.get_string_size(t.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
			for o: Vector2 in [Vector2(-tw * 0.5, -22), Vector2(-tw * 0.5, 40), Vector2(24, 8), Vector2(-tw - 24, 8), Vector2(24, -26), Vector2(-tw - 24, -26), Vector2(24, 42), Vector2(-tw - 24, 42)]:
				var k := Rect2(c + o + Vector2(-6, -s + 1), Vector2(tw + 12, s + 7))
				if kotak.any(func(q: Rect2) -> bool: return q.intersects(k)):
					continue
				kotak.append(k)
				draw_rect(k, Color(0, 0, 0, 0.70))
				draw_string(f, c + o, t.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color("ffe08a") if id == tujuan else Color.WHITE)
				break      # tidak ada tempat kosong: namanya muncul setelah peta diperbesar
	if tujuan != "" and info.tempat.has(tujuan):
		var t: Dictionary = info.tempat[tujuan]
		var c := _ke(Vector2(t.pos[0], t.pos[2]))
		if not penuh:
			c = tg + (c - tg).limit_length(r - 14)
		var k := 1.0 + 0.16 * sin(Time.get_ticks_msec() * 0.006)
		var bs := 1.5 if penuh else 1.0
		draw_circle(c, 15.0 * k * bs, Color(0, 0, 0, 0.75), true, -1.0, true)
		draw_circle(c, 12.5 * k * bs, Color("ffd400"), true, -1.0, true)
		draw_circle(c, 5.0 * bs, Color("d8280c"), true, -1.0, true)
	if tampil_pemain:
		var c := _ke(posisi)
		var o := PackedVector2Array()
		for q: Vector2 in [Vector2(0, -15), Vector2(10, 11), Vector2(0, 5), Vector2(-10, 11)]:
			o.append(c + q.rotated(-arah if penuh else 0.0))
		draw_colored_polygon(o, Color("ffd028"))
		o.append(o[0])
		draw_polyline(o, Color(0, 0, 0, 0.85), 2.5, true)
	if not penuh:
		draw_arc(tg, r - 2, 0, TAU, 64, Color(1, 1, 1, 0.5), 4.0, true)


func _gambar_jalan(e: Array, lapis: int, r: float, tg: Vector2) -> void:
	var titik: PackedVector2Array = e[0]
	var lb := maxf(3.2, float(e[2]) * skala)
	for i in titik.size() - 1:
		var a := _ke(titik[i])
		var b := _ke(titik[i + 1])
		if not penuh and (a.distance_to(tg) > r - 6 or b.distance_to(tg) > r - 6):
			continue
		if lapis == 0:
			draw_line(a, b, Color(0, 0, 0, 0.6), lb + 5.0, true)
		else:
			draw_line(a, b, Color("e8e4da") if e[1][i] == 0 else Color("c08a52"), lb, true)


func _process(_dt: float) -> void:
	if penuh and is_visible_in_tree():
		queue_redraw()


func _utama(id: String) -> int:
	return 9 if id == tujuan else (5 if info.tempat[id].jenis in ["garasi", "pasar", "pom", "gudang"] else 1)


func paskan() -> void:
	var b: Array = info.batas
	pusat = Vector2((b[0] + b[2]) * 0.5, (b[1] + b[3]) * 0.5)
	skala = minf(size.x / (b[2] - b[0]), size.y / (b[3] - b[1])) * 1.06


func besarkan(f: float) -> void:
	skala = clampf(skala * f, 0.4, 3.5)
	_jepit()


func _jepit() -> void:
	var b: Array = info.batas
	pusat = pusat.clamp(Vector2(b[0], b[1]), Vector2(b[2], b[3]))


func _gui_input(e: InputEvent) -> void:
	if not penuh:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_jari[e.index] = e.position
		else:
			_jari.erase(e.index)
	elif e is InputEventScreenDrag:
		if _jari.size() >= 2:
			var k := _jari.keys()
			var l: float = _jari[k[0]].distance_to(_jari[k[1]])
			_jari[e.index] = e.position
			besarkan(clampf(_jari[k[0]].distance_to(_jari[k[1]]) / maxf(l, 1.0), 0.8, 1.25))
		else:
			pusat -= e.relative / skala
			_jepit()
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		pusat -= e.relative / skala
		_jepit()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			besarkan(1.12)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			besarkan(0.89)
