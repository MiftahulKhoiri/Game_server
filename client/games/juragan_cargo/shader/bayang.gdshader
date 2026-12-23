shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
// Bayangan kontak lembut di bawah kendaraan (tetap ada walau bayangan matahari dimatikan).
uniform float kuat = 0.62;

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float a = (1.0 - smoothstep(0.45, 1.0, p.x)) * (1.0 - smoothstep(0.70, 1.0, p.y));
	ALBEDO = vec3(0.0);
	ALPHA = a * a * kuat;
}
