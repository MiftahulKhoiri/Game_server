extends RefCounted
## Bahan bersama buatan kode: kendaraan lalu lintas (shader gabung) dan bahan sederhana untuk benda kecil.

const D := "res://games/education_smp/assets/dunia/"
const LAMPU := ["fff1d0", "fff6e0", "ff1a10", "ff8a10", "ff8a10", "ffffff"]


static func gabung() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(D + "shader/gabung.gdshader")
	m.set_shader_parameter("tekstur", load(D + "tekstur/susun_d.jpg"))
	var wr := PackedColorArray()
	for l: String in LAMPU:
		wr.append(Color(l))
	m.set_shader_parameter("lampu_warna", wr)
	m.set_shader_parameter("lampu", PackedFloat32Array([0, 0, 0, 0, 0, 0]))
	return m


static func warna(kasar := 0.55, logam := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = kasar
	m.metallic = logam
	return m


## Bayangan bulat lembut di bawah orang (murah, dipakai bila bayangan matahari mati).
static func noda(r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(r, r) * 2.0
	mi.mesh = q
	var g := GradientTexture2D.new()
	g.width = 64
	g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0, 0, 0, 0.55))
	g.gradient.set_color(1, Color(0, 0, 0, 0.0))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = g
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 45.0
	return mi
