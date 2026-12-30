shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Aspal: UV.x = jarak dari tengah (m), UV.y = jarak sepanjang jalan (m). Marka digambar di sini supaya tajam.
uniform sampler2D aspal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D aspal_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tanah_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float setengah = 3.7;
uniform float basah : hint_range(0.0, 1.0) = 0.0;
uniform float marka = 1.0;

vec3 pudar(vec3 c) {      // tanah merah dibuat lebih cokelat
	return mix(c, vec3(dot(c, vec3(0.4, 0.5, 0.1))), 0.34) * 1.12;
}

void fragment() {
	vec2 u = UV;
	float ax = abs(u.x);
	vec3 n1 = texture(derau, u * 0.021).rgb;
	vec3 n2 = texture(derau, u * 0.17).rgb;
	vec3 asp = texture(aspal_d, u * 0.28).rgb * mix(0.80, 1.18, n1.r);
	// jejak roda sedikit lebih halus dan gelap; tambalan
	float jejak = smoothstep(0.55, 0.0, abs(ax - setengah * 0.5 + 0.8)) + smoothstep(0.55, 0.0, abs(ax - setengah * 0.5 - 0.8));
	asp *= 1.0 - 0.13 * jejak;
	float tambal = smoothstep(0.80, 0.83, texture(derau, u * vec2(0.05, 0.011) + 0.37).g);
	asp *= mix(1.0, 0.72, tambal);
	vec3 tnh = pudar(texture(tanah_d, u * 0.25).rgb) * mix(vec3(0.60, 0.64, 0.66), vec3(0.86, 0.88, 0.88), n1.g);
	// tepi aspal terkikis menjadi bahu tanah
	float tepi = smoothstep(-0.10, 0.10, ax - setengah + 0.10 + (n2.r - 0.5) * 0.7 + (n1.b - 0.5) * 0.9);
	float cat_l = 0.0;
	float aus = smoothstep(0.22, 0.42, n2.g);
	float lw = 0.065;
	float aa = fwidth(u.x);
	cat_l += (1.0 - smoothstep(lw, lw + aa, ax)) * step(fract(u.y / 8.0), 0.45);
	cat_l += 1.0 - smoothstep(0.05, 0.05 + aa, abs(ax - (setengah - 0.38)));
	cat_l = clamp(cat_l, 0.0, 1.0) * aus * marka;
	vec3 c = mix(asp, vec3(0.60, 0.60, 0.57), cat_l * 0.8);
	c = mix(c, tnh, tepi);
	float gen = basah * smoothstep(0.45, 0.75, n1.b * 0.6 + n1.r * 0.4 + jejak * 0.10) * (1.0 - tepi * 0.5);
	c *= mix(1.0, 0.62, basah);
	ALBEDO = c * COLOR.rgb;
	ROUGHNESS = mix(mix(0.88 - 0.1 * jejak, 1.0, tepi), 0.34, basah * 0.75);
	ROUGHNESS = mix(ROUGHNESS, 0.04, gen);
	SPECULAR = 0.5;
	NORMAL_MAP = mix(texture(aspal_n, u * 0.28).rgb, vec3(0.5, 0.5, 1.0), max(gen, 0.0));
	NORMAL_MAP_DEPTH = 0.8;
}
