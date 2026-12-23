shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Jalan tanah versi hemat: 3 tekstur, tanpa peta normal.
uniform sampler2D tanah_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rumput_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float setengah = 3.7;
uniform float basah = 0.0;

vec3 pudar(vec3 c) {      // tanah merah dibuat lebih cokelat
	return mix(c, vec3(dot(c, vec3(0.4, 0.5, 0.1))), 0.34) * 1.12;
}

void fragment() {
	vec2 u = UV;
	float ax = abs(u.x);
	vec3 n = texture(derau, u * vec2(0.11, 0.07)).rgb;
	vec3 c = pudar(texture(tanah_d, u * 0.24).rgb) * mix(vec3(0.54, 0.57, 0.58), vec3(0.86, 0.88, 0.88), n.r);
	float alur = smoothstep(0.62, 0.15, abs(ax - setengah * 0.5 + (n.g - 0.5) * 0.6));
	c *= mix(1.0, 0.80, alur);
	float hijau = smoothstep(setengah - 0.7, setengah + 0.5, ax + (n.b - 0.5) * 1.9);
	hijau = max(hijau, smoothstep(0.42, 0.0, ax + (n.g - 0.35) * 1.1) * 0.75);
	c = mix(c, texture(rumput_d, u * 0.2).rgb * vec3(0.62, 0.68, 0.50), clamp(hijau, 0.0, 1.0));
	ALBEDO = c * mix(1.0, 0.60, basah * (1.0 - hijau * 0.5));
	ROUGHNESS = mix(1.0, 0.15, basah * smoothstep(0.45, 0.7, n.b * 0.7 + alur * 0.25) * (1.0 - hijau));
	SPECULAR = 0.4;
}
