shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Jalan tanah: dua alur roda, rumput di tengah dan tepi, becek saat hujan.
uniform sampler2D tanah_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tanah_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rumput_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float setengah = 3.7;
uniform float basah : hint_range(0.0, 1.0) = 0.0;

vec3 pudar(vec3 c) {      // tanah merah dibuat lebih cokelat
	return mix(c, vec3(dot(c, vec3(0.4, 0.5, 0.1))), 0.34) * 1.12;
}

void fragment() {
	vec2 u = UV;
	float ax = abs(u.x);
	vec3 n1 = texture(derau, u * vec2(0.03, 0.02)).rgb;
	vec3 n2 = texture(derau, u * 0.15).rgb;
	vec3 t = pudar(texture(tanah_d, u * 0.24).rgb) * mix(vec3(0.52, 0.56, 0.58), vec3(0.86, 0.88, 0.88), n1.r);
	float alur = smoothstep(0.62, 0.15, abs(ax - setengah * 0.5 + (n1.g - 0.5) * 0.7));
	t *= mix(1.0, 0.80, alur);
	float kerikil = smoothstep(0.62, 0.9, n2.b) * (1.0 - alur);
	t = mix(t, t * 1.28, kerikil);
	float hijau = smoothstep(setengah - 0.7, setengah + 0.5, ax + (n2.r - 0.5) * 1.9);
	hijau = max(hijau, smoothstep(0.42, 0.0, ax + (n2.g - 0.35) * 1.1) * 0.75);
	vec3 r = texture(rumput_d, u * 0.2).rgb * mix(0.5, 0.75, n1.b);
	vec3 c = mix(t, r, clamp(hijau, 0.0, 1.0));
	float gen = basah * smoothstep(0.50, 0.72, n1.b * 0.55 + n1.r * 0.25 + alur * 0.28) * (1.0 - hijau);
	c *= mix(1.0, 0.58, basah * (1.0 - hijau * 0.5));
	ALBEDO = c * COLOR.rgb;
	ROUGHNESS = mix(mix(1.0, 0.45, basah), 0.05, gen);
	SPECULAR = 0.45;
	NORMAL_MAP = mix(texture(tanah_n, u * 0.24).rgb, vec3(0.5, 0.5, 1.0), gen);
	NORMAL_MAP_DEPTH = 1.1;
}
