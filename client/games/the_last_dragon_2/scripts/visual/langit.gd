extends RefCounted
## Kubah langit (langit.gdshader): awan, matahari/bulan, bintang, pegunungan berlapis. Warnanya diambil dari Environment yang diatur
## atmosphere.gd (warna kabut = kaki langit, warna atas = langit prosedural), jadi selalu selaras siang, senja, malam, dan hujan.
##   Langit.pasang(root, map_id)                 -> menambah node "Langit"
##   Langit.perbarui(node, env, matahari, malam, hujan)   dipanggil WorldBuild.set_night

const SH := "res://games/the_last_dragon_2/scripts/visual/langit.gdshader"


static func pasang(root: Node3D, map_id: String) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load(SH)
	m.set_shader_parameter("derau", load("res://games/the_last_dragon_2/assets/alam/derau.png"))
	m.render_priority = -100
	if map_id == "gunung_batu":
		m.set_shader_parameter("asap", 1.0)
		m.set_shader_parameter("tutup", 0.62)
		m.set_shader_parameter("gunung", 1.5)
	elif map_id == "hutan_lebat":
		m.set_shader_parameter("gunung", 0.7)
	var b := SphereMesh.new()
	b.radius = 1.0
	b.height = 2.0
	b.radial_segments = 24
	b.rings = 12
	var mi := MeshInstance3D.new()
	mi.name = "Langit"
	mi.mesh = b
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-5000, -5000, -5000), Vector3(10000, 10000, 10000))
	mi.set_meta("tutup", float(m.get_shader_parameter("tutup")) if m.get_shader_parameter("tutup") != null else 0.42)
	mi.set_meta("gunung_api", map_id == "gunung_batu")
	root.add_child(mi)
	return mi


## `malam` 0..1, `hujan` 0..1. Mengembalikan [warna kaki langit, warna atas] untuk pantulan air.
static func perbarui(mi: MeshInstance3D, env: Environment, sun_arah: Vector3, sun_warna: Color, malam: float, hujan: float) -> Array:
	var m := mi.material_override as ShaderMaterial
	var kaki := env.fog_light_color
	var atas := kaki.darkened(0.45)
	if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
		atas = (env.sky.sky_material as ProceduralSkyMaterial).sky_top_color
	var siang := 1.0 - malam
	var api := bool(mi.get_meta("gunung_api", false))
	m.set_shader_parameter("kaki", kaki)
	m.set_shader_parameter("atas", atas)
	m.set_shader_parameter("awan_terang", kaki.lerp(Color(1.0, 0.98, 0.94) if not api else Color(0.62, 0.40, 0.32), 0.65 * siang))
	m.set_shader_parameter("awan_gelap", atas.lerp(kaki, 0.55).darkened(0.18 + 0.2 * hujan) if not api else Color(0.16, 0.11, 0.11).lerp(kaki, 0.15))
	m.set_shader_parameter("surya", sun_warna * (0.25 + 0.75 * siang) * (1.0 - 0.8 * hujan) * (0.5 if api else 1.0))
	m.set_shader_parameter("arah", sun_arah)
	m.set_shader_parameter("gunung_w", atas.lerp(Color(0.20, 0.24, 0.22) if not api else Color(0.12, 0.08, 0.08), 0.62).darkened(0.35 * malam))
	m.set_shader_parameter("tutup", lerpf(float(mi.get_meta("tutup", 0.42)), 0.95, hujan))
	m.set_shader_parameter("bintang", smoothstep(0.6, 1.0, malam) * (1.0 - hujan))
	return [kaki, atas]
