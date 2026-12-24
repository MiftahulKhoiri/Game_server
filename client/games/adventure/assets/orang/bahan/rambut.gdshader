shader_type spatial;
// Rambut kartu: warna pilihan x serat, tepi alfa tajam, dua pita kilap sepanjang helai.
render_mode cull_disabled, diffuse_burley;
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;  // rgb serat, a alfa
uniform float potong = 0.38;
uniform float kilap = 1.0;
varying vec3 helai;
varying flat float lapis;
void vertex() { lapis = UV2.x; }
void fragment() {
	helai = normalize(BINORMAL);
	vec4 t = texture(tex, vec3(UV, floor(lapis + 0.5)));
	float g = t.g * 2.0;
	ALBEDO = COLOR.rgb * mix(0.45, 1.0, g) * g * 0.82 * mix(0.45, 1.0, COLOR.a);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = potong;
	ROUGHNESS = 0.55;
	SPECULAR = 0.35;
	AO = COLOR.a;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += clamp(nl * 0.8 + 0.2, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float th = dot(helai, h);
	float s = sqrt(max(0.0, 1.0 - th * th));
	SPECULAR_LIGHT += (pow(s, 110.0) * 0.014 + pow(s, 24.0) * 0.020 * ALBEDO / max(0.05, max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b)))) * kilap * clamp(nl + 0.25, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR;
}
