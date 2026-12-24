shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Asap cerobong / uap kawah: pita tegak menghadap kamera dengan derau naik. INSTANCE_CUSTOM.r = fase, .g = gelap.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 warna : source_color = vec3(0.62, 0.62, 0.62);
uniform float angin = 1.0;
varying float fs;
varying float gl;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 sk = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	vec3 kn = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	fs = INSTANCE_CUSTOM.r;
	gl = INSTANCE_CUSTOM.g;
	float y = VERTEX.y;
	vec3 v = o + kn * VERTEX.x * sk.x * (0.25 + 1.1 * y) + vec3(0.0, y * sk.y, 0.0);
	v.x += y * y * sk.y * (0.28 + 0.22 * angin) + sin(TIME * 0.6 + y * 4.0 + fs * 9.0) * 0.10 * y * sk.x;
	VERTEX = v;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	UV = vec2(VERTEX.x, y);
	UV = vec2(COLOR.r, y);
}

void fragment() {
	vec2 u = vec2(UV.x, UV.y);
	float n = texture(derau, vec2(u.x * 0.35 + fs, u.y * 0.55 - TIME * 0.075 + fs)).r * 0.65 + texture(derau, vec2(u.x * 0.9 + fs * 2.0, u.y * 1.3 - TIME * 0.16)).g * 0.35;
	float a = smoothstep(0.36, 0.72, n + 0.12 - abs(u.x - 0.5) * 0.9) * smoothstep(0.0, 0.08, u.y) * (1.0 - smoothstep(0.35, 1.0, u.y));
	ALBEDO = warna * mix(1.0, 0.35, gl) * (0.75 + 0.5 * n);
	ALPHA = a * 0.62;
}
