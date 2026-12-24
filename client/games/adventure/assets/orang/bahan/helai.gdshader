shader_type spatial;
// Helai tipis garis rambut (alfa lembut). Rambut kartu: warna pilihan x serat, tepi alfa tajam, dua pita kilap sepanjang helai.
render_mode cull_disabled, diffuse_burley, depth_draw_never, shadows_disabled;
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
	float acak = fract(sin(floor(UV.x * 46.0) * 12.9898) * 43758.5453);          // tiap untai sedikit beda rona
	g *= 0.86 + 0.28 * acak;
	vec3 dasar = mix(vec3(dot(COLOR.rgb, vec3(0.3, 0.59, 0.11))), COLOR.rgb, 0.86) + vec3(0.035, 0.022, 0.014);
	ALBEDO = dasar * mix(0.66, 1.0, g) * g * 0.80 * mix(0.72, 1.0, COLOR.a);
	ALPHA = smoothstep(0.05, 0.75, t.a) * 0.92;
	ROUGHNESS = 0.55;
	SPECULAR = 0.35;
	AO = COLOR.a;
}
void light() {
	float bay = mix(ATTENUATION, 1.0, 0.45);          // rambut tembus cahaya: bayangan antar helai lembut
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += clamp(nl * 0.8 + 0.2, 0.0, 1.0) * bay * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float th = dot(helai, h);
	float s = sqrt(max(0.0, 1.0 - th * th));
	SPECULAR_LIGHT += (pow(s, 110.0) * 0.010 + pow(s, 24.0) * 0.012 * ALBEDO / max(0.05, max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b)))) * kilap * clamp(nl + 0.25, 0.0, 1.0) * bay * LIGHT_COLOR;
}
