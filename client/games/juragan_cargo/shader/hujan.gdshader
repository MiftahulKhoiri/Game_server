shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix, fog_disabled;
// Hujan murah: tiga lapis garis jatuh di dinding silinder mengelilingi kamera.
uniform float kuat = 0.0;

float h1(float n) {
	return fract(sin(n * 91.345) * 47453.545);
}

void vertex() {
	VERTEX *= vec3(3.2, 9.0, 3.2);
}

float lapis(vec2 u, float kol, float cepat, float pj) {
	float x = u.x * kol;
	float id = floor(x);
	float r = h1(id);
	float y = u.y * (2.0 + r) - TIME * cepat * (0.8 + 0.4 * r) + r * 17.0;
	float f = fract(y);
	float ada = step(1.0 - 0.75 * kuat, h1(id + floor(y) * 7.3));
	return smoothstep(0.20, 0.0, abs(fract(x) - 0.5)) * smoothstep(0.0, pj, f) * smoothstep(pj * 1.35, pj, f) * ada;
}

void fragment() {
	vec2 u = vec2(UV.x, -UV.y);
	float a = lapis(u, 190.0, 4.4, 0.11) * 0.60 + lapis(u + 0.31, 330.0, 3.3, 0.08) * 0.45 + lapis(u + 0.73, 520.0, 2.6, 0.06) * 0.32;
	ALBEDO = vec3(0.78, 0.83, 0.90);
	ALPHA = clamp(a * kuat * 0.55, 0.0, 0.6);
}
