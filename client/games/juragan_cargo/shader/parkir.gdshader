shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// Kotak parkir: garis tepi putus-putus dan isian lembut berdenyut.

void fragment() {
	vec2 m = UV * vec2(3.6, 7.4);
	vec2 d = min(m, vec2(3.6, 7.4) - m);
	float e = min(d.x, d.y);
	float garis = 1.0 - smoothstep(0.13, 0.17, e);
	float sudut = step(d.x, 1.0) * step(d.y, 1.6);
	float denyut = 0.65 + 0.35 * sin(TIME * 3.5);
	ALBEDO = vec3(1.0, 0.60, 0.10);
	ALPHA = garis * mix(0.35, 0.95, sudut) + (1.0 - garis) * 0.13 * denyut;
}
