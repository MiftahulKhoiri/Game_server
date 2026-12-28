shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Selubung tenaga: bola pelindung (tirai = 0) atau tirai cahaya tegak (tirai = 1). ada 0..1 = kuat.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec4 warna : source_color = vec4(0.35, 0.65, 1.0, 0.3);
uniform float tirai = 0.0;
uniform float ada = 1.0;
void fragment() {
	float f = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
	float a;
	if (tirai < 0.5) {
		vec2 q = vec2(UV.x * 16.0, UV.y * 9.0);
		q.x += mod(floor(q.y), 2.0) * 0.5;
		vec2 g = abs(fract(q) - 0.5);
		float sel = smoothstep(0.40, 0.49, max(g.x, g.y));
		float n = texture(derau, vec2(UV.x * 1.0, UV.y * 0.7 - TIME * 0.12)).r;
		float sapu = exp(-pow((fract(UV.y - TIME * 0.45) - 0.5) * 7.0, 2.0));
		a = f * 0.95 + sel * (0.10 + 0.40 * sapu) * (0.4 + n) + 0.03;
		a *= warna.a * 3.0;
	} else {
		float n = texture(derau, vec2(UV.x * 2.0, UV.y * 0.18 - TIME * 0.10)).r;
		float m = texture(derau, vec2(UV.x * 3.0 + 0.4, UV.y * 0.10 + TIME * 0.05)).g;
		float lipat = smoothstep(0.35, 0.72, n * 0.55 + m * 0.55);
		a = (0.16 + 0.95 * lipat) * smoothstep(0.0, 0.55, UV.y) * (1.0 - smoothstep(0.96, 1.0, UV.y)) + smoothstep(0.93, 0.985, UV.y) * 0.8;
		a *= warna.a;
	}
	ALBEDO = mix(warna.rgb, vec3(1.0), clamp(f * 0.25, 0.0, 0.4));
	ALPHA = clamp(a * ada, 0.0, 0.95);
}
