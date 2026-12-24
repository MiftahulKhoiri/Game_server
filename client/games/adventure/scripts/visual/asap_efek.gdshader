shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;
// Kepulan debu/asap lembut menghadap kamera. COLOR = warna x umur.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
varying float id;
void vertex() {
	id = float(INSTANCE_ID);
	vec4 c = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float s = length(MODEL_MATRIX[0].xyz) * abs(VERTEX.x) * 2.0;
	float p = id * 2.4 + TIME * 0.25;
	vec2 q = mat2(vec2(cos(p), sin(p)), vec2(-sin(p), cos(p))) * (UV - 0.5);
	VERTEX = c.xyz + vec3(q * s, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float n = texture(derau, UV * 0.35 + vec2(id * 0.13, id * 0.37)).r;
	float a = smoothstep(1.0, 0.1, r + (n - 0.5) * 0.9);
	ALBEDO = COLOR.rgb * (0.78 + 0.4 * n);
	ALPHA = a * COLOR.a;
}
