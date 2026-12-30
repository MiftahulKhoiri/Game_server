shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Air terjun: UV.x melintang, UV.y dari bibir (0) ke kolam (1). Garis air jatuh, tepi memudar, buih di bawah.
uniform float terang = 1.0;     // diredupkan saat malam (scripts/dunia.gd)
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;

void fragment() {
	float t = TIME;
	float a = texture(derau, vec2(UV.x * 0.9 + 0.13, UV.y * 0.55 - t * 0.42)).g;
	float b = texture(derau, vec2(UV.x * 2.3, UV.y * 0.9 - t * 0.66)).b;
	float g = smoothstep(0.25, 0.85, a * 0.6 + b * 0.5);
	float tepi = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);
	float buih = smoothstep(0.72, 1.0, UV.y);
	ALBEDO = mix(vec3(0.62, 0.74, 0.78), vec3(0.95, 0.98, 1.0), g) * terang;
	ALPHA = clamp((0.42 + 0.55 * g + buih * 0.4) * tepi * smoothstep(0.0, 0.05, UV.y) * COLOR.a, 0.0, 0.96);
}
