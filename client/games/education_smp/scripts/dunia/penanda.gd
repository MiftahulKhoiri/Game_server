extends Node3D
## Penanda di dunia: tanda "!"/"?" dan nama di atas tokoh, barang berkilau, jejak kaki penunjuk arah, dan tiang cahaya tujuan.

const KUNING := Color("ffc928")
const BIRU := Color("4ab8ff")

static var _bahan_kilau: ShaderMaterial
static var _bahan_jejak: ShaderMaterial
static var _bahan_tiang: ShaderMaterial

var tujuan := Vector3.INF
var _jejak: MultiMeshInstance3D
var _tiang: MeshInstance3D
var _lantai: MeshInstance3D
var _huruf: Font


func _ready() -> void:
	_huruf = ThemeDB.fallback_font
	_jejak = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := PlaneMesh.new()
	q.size = Vector2(0.40, 0.62)
	mm.mesh = q
	mm.instance_count = 14
	mm.visible_instance_count = 0
	_jejak.multimesh = mm
	_jejak.material_override = _jejak_bahan()
	_jejak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_jejak.custom_aabb = AABB(Vector3(-600, -60, -600), Vector3(1200, 240, 1200))
	add_child(_jejak)
	_tiang = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.9
	c.bottom_radius = 0.9
	c.height = 14.0
	c.radial_segments = 20
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	_tiang.mesh = c
	_tiang.material_override = _tiang_bahan()
	_tiang.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tiang.visible = false
	add_child(_tiang)


func _sh(kode: String) -> ShaderMaterial:
	var s := Shader.new()
	s.code = kode
	var m := ShaderMaterial.new()
	m.shader = s
	return m


func _jejak_bahan() -> ShaderMaterial:
	if _bahan_jejak == null:
		_bahan_jejak = _sh("""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
varying flat vec4 d;
float lj(vec2 p, vec2 c, vec2 r) { return 1.0 - smoothstep(0.82, 1.0, length((p - c) / r)); }
void vertex() { d = INSTANCE_CUSTOM; }
void fragment() {
	vec2 p = UV * vec2(1.0, 1.55);
	p.x = d.y > 0.5 ? 1.0 - p.x : p.x;
	float a = max(lj(p, vec2(0.50, 0.56), vec2(0.25, 0.38)), lj(p, vec2(0.47, 1.22), vec2(0.19, 0.22)));
	float g = 0.55 + 0.45 * sin(TIME * 4.0 - d.x * 0.9);
	ALBEDO = mix(vec3(1.0, 0.62, 0.10), vec3(1.0, 0.92, 0.55), g);
	ALPHA = a * d.z * (0.45 + 0.45 * g);
}""")
	return _bahan_jejak


func _tiang_bahan() -> ShaderMaterial:
	if _bahan_tiang == null:
		_bahan_tiang = _sh("""shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
uniform float kuat = 1.0;
void fragment() {
	float h = 1.0 - UV.y;
	float a = pow(1.0 - clamp(h, 0.0, 1.0), 2.2) * (0.75 + 0.25 * sin(UV.x * 38.0 + TIME * 0.8));
	ALBEDO = vec3(1.0, 0.74, 0.25);
	ALPHA = a * 0.42 * kuat;
}""")
	return _bahan_tiang


static func kilau_bahan() -> ShaderMaterial:
	if _bahan_kilau == null:
		var s := Shader.new()
		s.code = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
uniform vec3 rona : source_color = vec3(1.0, 0.85, 0.35);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = TIME * 0.9;
	vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
	float r = length(p);
	float b = max(0.0, 1.0 - abs(q.x * q.y) * 26.0) * (1.0 - smoothstep(0.2, 1.0, r));
	float g = exp(-r * 4.0);
	ALBEDO = rona;
	ALPHA = (b * 0.55 + g * 0.65) * (0.75 + 0.25 * sin(TIME * 3.0)) * step(r, 1.0);
}"""
		_bahan_kilau = ShaderMaterial.new()
		_bahan_kilau.shader = s
	return _bahan_kilau


## Label 3D yang selalu menghadap kamera.
func tulis(induk: Node3D, teks: String, y: float, uk: int, piksel: float, w: Color, jauh: float) -> Label3D:
	var l := Label3D.new()
	l.font = _huruf
	l.text = teks
	l.font_size = uk
	l.outline_size = int(uk * 0.28)
	l.pixel_size = piksel
	l.modulate = w
	l.outline_modulate = Color(0.05, 0.07, 0.10, 0.92)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.position.y = y
	l.visibility_range_end = jauh
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	induk.add_child(l)
	return l


func tanda(induk: Node3D, t: String, y: float) -> Label3D:
	var l := tulis(induk, t, y, 128, 0.0042, KUNING if t == "!" else BIRU, 90.0)
	l.outline_size = 34
	l.no_depth_test = false
	return l


## Benda kecil berkilau. Bentuk menurut jenis: foto (bingkai), rahasia (peti), lainnya (bingkisan/benda).
func barang(jenis: String, label: String) -> Node3D:
	const B := preload("res://games/education_smp/scripts/dunia/bahan.gd")
	var o := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := 0.0
	if jenis == "foto":        # bingkai kamera melayang
		y = 1.25
		for s in [-1.0, 1.0]:
			for t in [-1.0, 1.0]:
				_kotak(st, Vector3(s * 0.30, t * 0.21, 0), Vector3(0.14, 0.035, 0.035), Color("f6f2e6"))
				_kotak(st, Vector3(s * 0.352, t * 0.158, 0), Vector3(0.035, 0.14, 0.035), Color("f6f2e6"))
	elif jenis == "rahasia":   # peti kayu kecil
		_kotak(st, Vector3(0, 0.13, 0), Vector3(0.46, 0.26, 0.30), Color("7a4a22"))
		_kotak(st, Vector3(0, 0.30, 0), Vector3(0.48, 0.09, 0.32), Color("96602e"))
		for x in [-0.16, 0.16]:
			_kotak(st, Vector3(x, 0.175, 0), Vector3(0.045, 0.36, 0.335), Color("c8a040"))
		_kotak(st, Vector3(0, 0.24, 0.165), Vector3(0.07, 0.09, 0.03), Color("e8c860"))
	else:                      # bungkusan kertas bertali
		_kotak(st, Vector3(0, 0.12, 0), Vector3(0.30, 0.22, 0.24), Color("c89a62"))
		_kotak(st, Vector3(0, 0.125, 0), Vector3(0.045, 0.235, 0.255), Color("b83a2a"))
		_kotak(st, Vector3(0, 0.125, 0), Vector3(0.315, 0.235, 0.045), Color("b83a2a"))
		_kotak(st, Vector3(0, 0.26, 0), Vector3(0.12, 0.04, 0.05), Color("d85a40"))
	st.index()
	var m := st.commit()
	m.surface_set_material(0, B.warna(0.6))
	var mi := MeshInstance3D.new()
	mi.name = "Benda"
	mi.mesh = m
	mi.position.y = y
	mi.visibility_range_end = 60.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.add_child(mi)
	var k := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (1.1 if jenis != "rahasia" else 1.5)
	k.mesh = q
	k.position.y = y + 0.25
	k.material_override = kilau_bahan()
	k.visibility_range_end = 70.0
	k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.add_child(k)
	if label != "":
		tulis(o, label, y + 0.72, 40, 0.0040, Color("fff4d0"), 9.0)
	return o


func _kotak(st: SurfaceTool, p: Vector3, uk: Vector3, c: Color) -> void:
	var b := BoxMesh.new()
	b.size = uk
	var a := b.surface_get_arrays(0)
	st.set_color(c)
	for i in a[Mesh.ARRAY_INDEX]:
		st.set_normal(a[Mesh.ARRAY_NORMAL][i])
		st.add_vertex(a[Mesh.ARRAY_VERTEX][i] + p)


func atur_tujuan(p: Vector3) -> void:
	tujuan = p
	_tiang.visible = p != Vector3.INF
	if _tiang.visible:
		_tiang.global_position = p + Vector3.UP * 6.9
	else:
		_jejak.multimesh.visible_instance_count = 0


## Jejak kaki sepanjang rute, 14 langkah di depan pemain, menempel di tanah.
func perbarui(pemain: Vector3, garis: PackedVector3Array) -> void:
	if tujuan == Vector3.INF:
		return
	var mm := _jejak.multimesh
	var d := pemain.distance_to(tujuan)
	_bahan_tiang.set_shader_parameter("kuat", clampf((d - 3.0) / 8.0, 0.0, 1.0))
	if garis.size() < 2 or d < 3.0:
		mm.visible_instance_count = 0
		return
	var ruang := get_world_3d().direct_space_state
	var jarak := 1.7
	var i := 0
	var sisa := jarak
	var n := 0
	while i < garis.size() - 1 and n < mm.instance_count:
		var a := garis[i]
		var b := garis[i + 1]
		var l := Vector2(b.x - a.x, b.z - a.z).length()
		if sisa > l:
			sisa -= l
			i += 1
			continue
		var p := a.lerp(b, sisa / maxf(l, 0.01))
		var t := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
		var kn := t.cross(Vector3.UP)
		p += kn * (0.15 if n % 2 == 0 else -0.15)
		p.y = maxf(p.y, pemain.y if i == 0 else p.y)
		var h := ruang.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.2, p + Vector3.DOWN * 9.0, 1))
		if not h.is_empty():
			var y: Vector3 = h.normal
			var z := -(t - y * t.dot(y)).normalized()
			mm.set_instance_transform(n, Transform3D(Basis(y.cross(z).normalized(), y, z), h.position + y * 0.045))
			mm.set_instance_custom_data(n, Color(float(n), float(n % 2), smoothstep(0.0, 2.0, float(n) + 0.8) * (1.0 - smoothstep(9.0, 14.0, float(n))), 0))
			n += 1
		sisa += 1.05
	mm.visible_instance_count = n
