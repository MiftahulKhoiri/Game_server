shader_type spatial;
// Semua busana, zirah, dan senjata: satu bahan untuk semua orang. Lapisan tekstur = UV2.x, warna = COLOR.rgb (hanya bagian bertopeng),
// pendar = COLOR.a. Kilau logam memakai pantulan langit tiruan + lampu sungguhan supaya baja tetap terbaca di renderer Compatibility.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2DArray tex_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray tex_t : filter_linear_mipmap, repeat_enable;   // topeng warna (dulu alfa tex_a; dipisah supaya hemat memori)
uniform sampler2DArray tex_n : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray tex_o : filter_linear_mipmap, repeat_enable;
uniform vec3 pendar : source_color = vec3(1.0, 0.75, 0.3);
uniform float pendar_kuat = 1.0;
varying flat float lapis;
varying flat float mode;      // UV2.y: 0 = topeng abu biasa, 1 = warna asli konsep, >= 2 = warna konsep diganti (penguat = nilai - 2)
void vertex() { lapis = UV2.x; mode = UV2.y; }
void fragment() {
	vec3 uv = vec3(UV, floor(lapis + 0.5));
	vec4 a = vec4(texture(tex_a, uv).rgb, texture(tex_t, uv).r);
	vec3 o = texture(tex_o, uv).rgb;
	vec3 dasar = a.rgb;
	float tp = a.a;
	if (mode > 1.5) dasar = vec3(clamp(dot(a.rgb, vec3(0.3, 0.59, 0.11)) * (mode - 2.0), 0.0, 1.0));
	else if (mode > 0.5) tp = 0.0;
	vec3 c = mix(a.rgb, dasar * 2.0 * COLOR.rgb, tp);
	vec3 n = texture(tex_n, uv).xyz;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.0;
	float m = o.b;
	vec3 nn = normalize(mat3(TANGENT, BINORMAL, NORMAL) * vec3((n.xy * 2.0 - 1.0) * vec2(1.0, 1.0), 1.0));
	vec3 r = reflect(-VIEW, nn);
	vec3 rw = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
	// pantulan langit tiruan: cakrawala terang, tanah gelap; dikali AMBIENT lewat ALBEDO (bukan EMISSION) supaya malam tetap gelap
	float ck = smoothstep(-0.25, 0.10, rw.y) * (1.0 - 0.45 * smoothstep(0.15, 0.9, rw.y));
	float pita = exp(-pow((rw.y - 0.12) * 4.5, 2.0));
	float env = mix(0.58, 1.10, ck) + pita * 0.42 * (1.0 - o.g);
	c *= mix(1.0, env, m);
	ALBEDO = c;
	METALLIC = m * 0.35;
	ROUGHNESS = o.g;
	SPECULAR = mix(0.35, 0.75, m);
	AO = o.r;
	AO_LIGHT_AFFECT = 0.35;
	EMISSION = COLOR.rgb * a.a * COLOR.a * (0.35 + 0.65 * a.g) * pendar_kuat;
}

void light() {
	// cahaya membaur lembut (tokoh tidak menghitam di sisi teduh) + kilau GGX sederhana
	float nl = dot(NORMAL, LIGHT);
	float bay = mix(ATTENUATION, 1.0, LIGHT_IS_DIRECTIONAL ? 0.22 : 0.0);
	DIFFUSE_LIGHT += clamp((nl + 0.30) / 1.30, 0.0, 1.0) * bay * LIGHT_COLOR / PI * (1.0 - METALLIC);
	vec3 h = normalize(VIEW + LIGHT);
	float a = max(ROUGHNESS * ROUGHNESS, 0.03);
	float nh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float dn = nh * nh * (a * a - 1.0) + 1.0;
	float f = mix(0.05, 0.62, METALLIC * 2.8);
	SPECULAR_LIGHT += min(a * a / (dn * dn), 6.0) * f * clamp(nl, 0.0, 1.0) * 0.10 * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT;
}
