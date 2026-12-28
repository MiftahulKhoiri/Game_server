shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
// Percikan pijar memanjang menurut arah terbangnya (sumbu Y partikel). COLOR = warna x umur.
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	float s = length(MODEL_MATRIX[1].xyz);
	vec3 a = MODEL_MATRIX[1].xyz / max(s, 0.001);
	vec3 k = normalize(cross(a, c - CAMERA_POSITION_WORLD));
	vec3 w = c + k * (UV.x - 0.5) * abs(VERTEX.x) * 2.0 * s + a * (0.5 - UV.y) * abs(VERTEX.y) * 2.0 * s;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float y = UV.y;
	float b = (1.0 - x) * smoothstep(0.0, 0.18, y) * (1.0 - smoothstep(0.25, 1.0, y));
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.97, 0.88), smoothstep(0.55, 1.0, b));
	ALPHA = clamp(b * 1.6, 0.0, 1.0) * COLOR.a;
}
