shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
// Riak dan percikan tetes hujan di tanah. COLOR.r = umur partikel 0..1, UV2.x = beda fase, UV2.y = 1 untuk percikan tegak.
uniform float terang = 1.0;
varying float f;
varying float jauh;
varying float tegak;

void vertex() {
	f = fract(COLOR.r + UV2.x);
	tegak = UV2.y;
	vec3 c = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	jauh = 1.0 - smoothstep(9.0, 14.0, distance(c, CAMERA_POSITION_WORLD));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a;
	if (tegak > 0.5) {
		// mahkota kecil: tiga titik air yang terlontar lalu jatuh
		float g = clamp(f * 2.6, 0.0, 1.0);
		float t = 0.0;
		for (int i = -1; i <= 1; i++) {
			float s = float(i);
			vec2 q = p - vec2(s * 0.75 * g, 0.75 - 2.6 * g * (1.0 - g) * (1.35 - 0.3 * abs(s)));
			t += 1.0 - smoothstep(0.05, 0.16, length(q * vec2(1.0, 0.7)));
		}
		a = t * (1.0 - g) * 0.75;
	} else {
		float r = length(p);
		float c = 0.12 + f * 0.8;
		float w = 0.05 + 0.10 * f;
		a = (1.0 - smoothstep(0.0, w, abs(r - c))) * (1.0 - f) * (1.0 - f) * 0.42;
	}
	ALBEDO = vec3(0.80, 0.87, 0.94) * terang;
	ALPHA = clamp(a, 0.0, 1.0) * jauh;
}
