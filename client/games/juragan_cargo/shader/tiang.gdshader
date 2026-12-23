shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float kuat = 1.0;

void fragment() {
	float tepi = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.7);
	float naik = pow(UV.y, 1.6);
	float pita = 0.85 + 0.15 * sin(UV.y * 40.0 + TIME * 3.0);
	ALBEDO = vec3(1.0, 0.52, 0.10);
	ALPHA = tepi * naik * pita * 0.42 * kuat;
}
