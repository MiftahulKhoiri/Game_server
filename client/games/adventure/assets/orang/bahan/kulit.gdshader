shader_type spatial;
// Kulit manusia: warna pilihan pemain x tekstur kulit ternormalisasi, cahaya membaur kemerahan di batas bayangan, kilap halus.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap, repeat_disable;
uniform vec3 kulit : source_color = vec3(0.85, 0.64, 0.47);
uniform vec3 bibir : source_color = vec3(0.70, 0.30, 0.28);
uniform float bibir_kuat = 0.0;
uniform vec3 jenggot : source_color = vec3(0.2, 0.14, 0.1);
uniform float jenggot_kuat = 0.0;
uniform vec3 rambut : source_color = vec3(0.17, 0.11, 0.07);
uniform float kulit_kepala = 0.0;         // pangkal rambut mewarnai kulit kepala (0 = botak)
uniform float terang = 1.0;                // muka di bawah helm sedikit diterangkan
uniform float kasar = 0.52;
uniform float relief = 0.8;
void fragment() {
	vec3 t = texture(tex, UV).rgb * 2.0;
	vec3 c = kulit * t * 0.82 * terang;
	c = mix(c, bibir * (0.55 + 0.45 * t), COLOR.r * bibir_kuat);
	c = mix(c, jenggot * (0.6 + 0.4 * t.g), COLOR.b * jenggot_kuat);
	c = mix(c, rambut * (0.55 + 0.45 * t.g), COLOR.a * kulit_kepala);
	float ao = COLOR.g;
	ALBEDO = c * mix(vec3(0.62, 0.42, 0.36), vec3(1.0), ao);
	NORMAL_MAP = texture(tex_n, UV).xyz;
	NORMAL_MAP_DEPTH = relief;
	ROUGHNESS = mix(kasar, 0.34, COLOR.r * 0.8);
	SPECULAR = 0.42;
	AO = ao;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	vec3 w = vec3(0.24, 0.10, 0.06);           // merah menembus lebih jauh
	vec3 d = clamp((nl + w) / ((1.0 + w) * (1.0 + w)), 0.0, 1.0);
	DIFFUSE_LIGHT += d * mix(ATTENUATION, 1.0, LIGHT_IS_DIRECTIONAL ? 0.25 : 0.0) * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float nh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float a = ROUGHNESS * ROUGHNESS;
	float dn = nh * nh * (a * a - 1.0) + 1.0;
	float f = 0.04 + 0.96 * pow(1.0 - clamp(dot(VIEW, h), 0.0, 1.0), 5.0);
	SPECULAR_LIGHT += a * a / (dn * dn) * f * clamp(nl, 0.0, 1.0) * 0.075 * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT;
}
