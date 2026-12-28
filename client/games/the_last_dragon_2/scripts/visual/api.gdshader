shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled;
// Nyala api: papan menghadap kamera, lidah api dari derau yang naik.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 inti : source_color = vec3(1.0, 0.72, 0.28);
uniform vec3 tepi : source_color = vec3(1.0, 0.22, 0.03);

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 kn = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	UV = vec2(VERTEX.x + 0.5, VERTEX.y);
	VERTEX = o + kn * VERTEX.x * length(MODEL_MATRIX[0].xyz) + vec3(0.0, VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.0);
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float n = texture(derau, vec2(UV.x * 0.55, UV.y * 0.45 - TIME * 0.62)).r * 0.6 + texture(derau, vec2(UV.x * 1.3 + 0.3, UV.y * 0.9 - TIME * 1.1)).g * 0.4;
	float b = 1.0 - smoothstep(0.0, 1.0, x / max(1.05 - UV.y * 0.95, 0.05)) - UV.y * 0.55;
	float f = smoothstep(0.05, 0.55, b + (n - 0.42) * 1.5);
	f *= smoothstep(0.0, 0.10, UV.y);
	ALBEDO = mix(tepi, inti, smoothstep(0.35, 1.0, f)) * f * 0.95;
}
