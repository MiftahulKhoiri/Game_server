shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D gambar : source_color, filter_linear_mipmap;
varying vec3 rona;
void vertex() { rona = COLOR.rgb; }
void fragment() {
	vec2 p = UV - 0.5; float r = length(p) * 2.0; float a = TIME * (r > 0.8 ? 0.06 : -0.09); a = (r > 0.8 || r < 0.77) ? a : 0.0;
	mat2 m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	float t = texture(gambar, m * p + 0.5).r;
	ALBEDO = rona * t * (0.85 + 0.25 * sin(TIME * 1.6 - r * 5.0));
}
