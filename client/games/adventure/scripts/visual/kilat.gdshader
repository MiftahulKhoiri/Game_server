shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
// Pita kilat/sinar menghadap kamera. VERTEX = titik, NORMAL = arah pita, UV = (sisi 0..1, panjang), UV2.x = separuh lebar.
uniform vec3 warna : source_color = vec3(0.45, 0.7, 1.0);
uniform float ada = 1.0;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 a = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 k = normalize(cross(a, w - CAMERA_POSITION_WORLD) + vec3(0.0001));
	w += k * (UV.x * 2.0 - 1.0) * UV2.x;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float inti = 1.0 - smoothstep(0.08, 0.20, x);
	float halo = pow(1.0 - x, 2.6);
	ALBEDO = mix(warna, vec3(1.0), inti);
	ALPHA = clamp(inti + halo * 0.65, 0.0, 1.0) * ada * COLOR.a;
}
