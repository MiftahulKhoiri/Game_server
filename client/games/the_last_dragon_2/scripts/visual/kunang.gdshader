shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled;
// Kunang-kunang: titik cahaya kuning-hijau yang melayang dan berkedip di sekitar kamera.
varying float kd;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float f = fract(o.x * 7.13 + o.z * 3.7);
	float t = TIME * (0.25 + 0.2 * f);
	o += vec3(sin(t * 2.1 + f * 40.0) * 0.8, sin(t * 3.0 + f * 17.0) * 0.25, cos(t * 1.7 + f * 29.0) * 0.8);
	vec2 ps = CAMERA_POSITION_WORLD.xz - normalize(INV_VIEW_MATRIX[2].xz) * 7.0;
	o.xz += floor((ps - o.xz) / 18.0 + 0.5) * 18.0;
	kd = pow(max(sin(TIME * (0.9 + f) + f * 60.0), 0.0), 3.0);
	VERTEX = o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float a = pow(max(1.0 - r, 0.0), 2.5) + (1.0 - smoothstep(0.12, 0.28, r));
	ALBEDO = vec3(0.85, 1.0, 0.32) * a * kd * 1.3;
}
