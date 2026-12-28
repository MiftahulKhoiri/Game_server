shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, shadows_disabled, fog_disabled;
// Garis hujan tipis yang selalu menghadap kamera. VERTEX = pusat garis, UV = (sisi, panjang), UV2.x = acak.
uniform float terang = 1.0;
uniform vec3 arah = vec3(0.10, -1.0, 0.03);
varying float pudar;

void vertex() {
	vec3 c = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 ke = c - CAMERA_POSITION_WORLD;
	float d = length(ke);
	vec3 a = normalize(arah);
	vec3 s = normalize(cross(a, ke));
	float lebar = max(0.0035, d * 0.00135) * (0.8 + 0.5 * UV2.x);
	float panjang = mix(0.28, 0.55, UV2.x);
	vec3 w = c + s * (UV.x - 0.5) * lebar * 2.0 + a * (UV.y - 0.5) * panjang;
	pudar = smoothstep(1.6, 3.6, d) * (1.0 - smoothstep(13.0, 19.0, d)) * (0.55 + 0.45 * UV2.x) * smoothstep(-0.05, 0.25, w.y);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	ALBEDO = vec3(0.78, 0.85, 0.92) * terang;
	ALPHA = (1.0 - x * x) * smoothstep(0.0, 0.55, UV.y) * (1.0 - smoothstep(0.92, 1.0, UV.y)) * pudar * 0.55;
}
