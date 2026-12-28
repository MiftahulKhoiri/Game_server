shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Pendar lembut di sekitar nyala.
varying vec3 rona; varying float fase;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	fase = MODEL_MATRIX[3].x * 3.7 + MODEL_MATRIX[3].z;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[1].xyz * s, 0.0), vec4(INV_VIEW_MATRIX[2].xyz, 0.0), MODEL_MATRIX[3]);
	rona = COLOR.rgb;
}
void fragment() {
	float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
	ALBEDO = rona * d * d * (0.92 + 0.08 * sin(TIME * 8.0 + fase));
}
