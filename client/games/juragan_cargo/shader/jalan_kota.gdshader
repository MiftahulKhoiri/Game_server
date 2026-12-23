shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Jalan kota: UV = (jarak dari tengah, jarak sepanjang jalan) m, UV2.x = setengah lebar.
// COLOR.r = cat putih penuh (zebra, garis henti), COLOR.g = 1 bila memakai marka lajur, COLOR.b = gelap (AO).
uniform sampler2D aspal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float basah = 0.0;
varying vec2 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 u = UV;
	float ax = abs(u.x);
	vec3 n = texture(derau, wp * 0.021).rgb;
	vec3 c = texture(aspal_d, wp * 0.28).rgb * mix(0.86, 1.16, n.r) * 1.05;
	float w = UV2.x;
	float jejak = (smoothstep(0.6, 0.0, abs(ax - w * 0.5 - 0.8)) + smoothstep(0.6, 0.0, abs(ax - w * 0.5 + 0.8))) * COLOR.g;
	c *= 1.0 - 0.10 * jejak;
	c *= mix(1.0, 0.74, smoothstep(0.80, 0.83, texture(derau, wp * vec2(0.013, 0.031) + 0.37).g));
	float aa = fwidth(u.x) + 0.001;
	float m = (1.0 - smoothstep(0.07, 0.07 + aa, ax)) * step(fract(u.y / 6.0), 0.5);
	m += 1.0 - smoothstep(0.06, 0.06 + aa, abs(ax - (w - 0.32)));
	m = clamp(m * COLOR.g + COLOR.r, 0.0, 1.0) * smoothstep(0.12, 0.36, n.g + 0.12);
	c = mix(c, vec3(0.62, 0.62, 0.59), m * 0.85);
	float gen = basah * smoothstep(0.45, 0.75, n.b * 0.6 + n.r * 0.4);
	ALBEDO = c * COLOR.b * mix(1.0, 0.64, basah);
	ROUGHNESS = mix(mix(0.9, 0.36, basah * 0.75), 0.05, gen);
	SPECULAR = 0.5;
}
