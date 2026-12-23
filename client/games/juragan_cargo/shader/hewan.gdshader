shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Gerak hewan di GPU. UV.x = bagian (1-4 kaki, 5 kepala, 6 ekor, 7/8 sayap), UV.y = tinggi poros.
// INSTANCE_CUSTOM: x fase langkah, y laju 0..1.4 (burung: kepak), z menunduk 0..1, w nomor.
uniform float leher = -0.7;

void vertex() {
	float k = UV.x;
	float p = UV.y;
	vec4 c = INSTANCE_CUSTOM;
	float g = VERTEX.y - p;
	if (k > 0.5 && k < 4.5) {
		float f = c.x + ((k > 1.5 && k < 3.5) ? 3.1416 : 0.0);
		VERTEX.z += sin(f) * 0.42 * min(c.y, 1.0) * g;
		VERTEX.y += max(0.0, cos(f)) * 0.10 * min(c.y, 1.0) * p * step(g, -p * 0.4);
	} else if (k > 4.5 && k < 5.5) {
		float a = -c.z * 1.05 + sin(TIME * 1.3 + c.w) * 0.05;
		vec2 q = vec2(VERTEX.z - leher, g);
		float s = sin(a);
		float o = cos(a);
		VERTEX.z = leher + q.x * o + q.y * s;
		VERTEX.y = p - c.z * p * 0.22 + (-q.x * s + q.y * o);
	} else if (k > 5.5 && k < 6.5) {
		VERTEX.x += sin(TIME * 2.3 + c.w * 1.7) * 0.22 * g;
	} else if (k > 6.5) {
		float w = sin(TIME * 13.0 + c.x * 3.0) * c.y;
		VERTEX.y += abs(VERTEX.x) * w * 0.9;
		VERTEX.x *= mix(0.25, 1.0, step(0.05, c.y)) * (1.0 - 0.15 * abs(w));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
}
