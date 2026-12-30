shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// Cahaya hias lembut di tanah, di bawah kendaraan.
uniform vec3 warna : source_color = vec3(1.0, 0.7, 0.2);
uniform float gelap = 0.0;
uniform int gaya = 0;

void fragment() {
	vec2 q = abs(UV * 2.0 - 1.0);
	float a = (1.0 - smoothstep(0.25, 1.0, q.x)) * (1.0 - smoothstep(0.55, 1.0, q.y));
	float n = gaya == 1 ? 0.60 + 0.40 * sin(TIME * 3.14159) : (gaya == 2 ? 0.55 + 0.45 * sin((UV.y - TIME * 0.5) * 6.28318) : 1.0);
	ALBEDO = warna * a * n * mix(0.10, 0.75, gelap);
}
