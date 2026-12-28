shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_schlick_ggx;
// Genangan hujan: tepi tak beraturan, air gelap memantulkan langit, riak tetes yang melebar.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float kuat : hint_range(0.0, 1.0) = 0.0;
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float cincin(vec2 p, float t) {
	vec2 k = floor(p);
	float h = fract(sin(dot(k, vec2(127.1, 311.7))) * 43758.5);
	float f = fract(t * (0.9 + 0.5 * h) + h);
	vec2 c = vec2(0.3 + 0.4 * fract(h * 17.3), 0.3 + 0.4 * fract(h * 31.7));
	float r = length(fract(p) - c);
	return (1.0 - smoothstep(0.0, 0.05, abs(r - f * 0.42))) * (1.0 - f) * (1.0 - smoothstep(0.35, 0.45, r));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = texture(derau, w.xz * 0.21).r + 0.5 * texture(derau, w.zx * 0.55).g;
	float a = smoothstep(0.0, 0.10, 0.92 - length(p) - (n - 0.6) * 0.95);
	float ri = cincin(w.xz * 3.3, TIME) + cincin(w.zx * 4.7 + 3.0, TIME);
	ALBEDO = vec3(0.030, 0.034, 0.034) + ri * 0.10;
	NORMAL = normalize((VIEW_MATRIX * vec4(ri * 0.25, 1.0, ri * 0.2, 0.0)).xyz);
	ROUGHNESS = 0.05;
	METALLIC = 0.0;
	SPECULAR = 0.9;
	ALPHA = a * kuat * 0.82;
}
