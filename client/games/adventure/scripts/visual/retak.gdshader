shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Retakan bara: garis bercabang dari derau, tepi hangus.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
varying vec2 o;

void vertex() { o = MODEL_MATRIX[3].xz; }

void fragment() {
	vec2 p = UV - 0.5;
	vec2 q = p * 0.42 + fract(o * 0.137);
	vec2 lk = (texture(derau, q * 1.7).rg - 0.5) * 0.16;
	float a = abs(texture(derau, q + lk).b - 0.5);
	float r = (1.0 - smoothstep(0.12, 0.5, length(p)));
	float g = (1.0 - smoothstep(0.0, 0.016 + 0.014 * r, a)) * r;
	float hangus = (1.0 - smoothstep(0.0, 0.09, a)) * r;
	float d = 0.75 + 0.25 * sin(TIME * 1.1 + o.x * 2.0);
	ALBEDO = mix(vec3(0.02, 0.012, 0.01), mix(vec3(0.9, 0.12, 0.01), vec3(1.0, 0.55, 0.14), g) * 1.4 * d, smoothstep(0.1, 0.6, g));
	ALPHA = clamp(g * 1.4 + hangus * 0.55, 0.0, 0.95);
}
