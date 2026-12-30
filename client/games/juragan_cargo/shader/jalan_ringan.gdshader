shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Aspal versi hemat: 3 tekstur, tanpa peta normal; marka tetap digambar tajam.
uniform sampler2D aspal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tanah_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float setengah = 3.7;
uniform float basah = 0.0;

vec3 pudar(vec3 c) {      // tanah merah dibuat lebih cokelat
	return mix(c, vec3(dot(c, vec3(0.4, 0.5, 0.1))), 0.34) * 1.12;
}

void fragment() {
	vec2 u = UV;
	float ax = abs(u.x);
	vec3 n = texture(derau, u * 0.06).rgb;
	vec3 c = texture(aspal_d, u * 0.28).rgb * mix(0.82, 1.16, n.r);
	float jejak = max(0.0, 1.0 - abs(abs(ax - setengah * 0.5) - 0.8) * 1.9);
	c *= 1.0 - 0.13 * jejak;
	float aa = fwidth(u.x);
	float cat_l = (1.0 - smoothstep(0.065, 0.065 + aa, ax)) * step(fract(u.y / 8.0), 0.45) + 1.0 - smoothstep(0.05, 0.05 + aa, abs(ax - (setengah - 0.45)));
	c = mix(c, vec3(0.60, 0.60, 0.57), clamp(cat_l, 0.0, 1.0) * 0.8 * smoothstep(0.2, 0.4, n.g));
	float tepi = smoothstep(-0.12, 0.12, ax - setengah + 0.10 + (n.b - 0.5) * 1.0);
	c = mix(c, pudar(texture(tanah_d, u * 0.25).rgb) * 0.76, tepi);
	ALBEDO = c * mix(1.0, 0.62, basah);
	ROUGHNESS = mix(0.95, mix(0.14, 0.6, tepi), basah * smoothstep(0.35, 0.65, n.b + 0.1 * jejak));
	SPECULAR = 0.4;
}
