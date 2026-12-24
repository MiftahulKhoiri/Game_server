shader_type spatial;
// Alis dan bulu mata: kartu alfa lembut.
render_mode cull_disabled, depth_draw_never, specular_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 warna : source_color = vec3(0.15, 0.1, 0.07);
uniform float kuat = 1.0;
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = warna * (0.5 + t.g);
	ALPHA = clamp(t.a * kuat, 0.0, 1.0);
}
