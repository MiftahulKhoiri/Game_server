shader_type spatial;
render_mode unshaded, shadows_disabled;
// Lava: kerak basal retak yang hanyut, celah menyala. (warna panas: vec3(1.0, 0.62, 0.12))
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float nz(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz * 1.7 + vec2(0.0, TIME * 0.10);
	vec2 w = vec2(nz(p * 1.3 + 7.0), nz(p * 1.3 - 3.0 + TIME * 0.05)) * 1.3;
	vec2 q = p + w; vec2 i = floor(q); vec2 f = fract(q);
	float a = 9.0; float b = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)); vec2 o = vec2(h2(i + g), h2(i + g + 17.0)); float d = length(g + o - f);
		if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	}
	float retak = 1.0 - smoothstep(0.02, 0.32, b - a);
	float n = nz(p * 5.0 + w * 3.0);
	float den = 0.75 + 0.25 * sin(TIME * 0.8 + wp.x + wp.z * 0.7);
	float panas = clamp(retak * (0.75 + 0.5 * n) * den + smoothstep(0.55, 0.9, nz(p * 0.6 + TIME * 0.06)) * 0.55, 0.0, 1.0);
	vec3 kerak = mix(vec3(0.05, 0.018, 0.012), vec3(0.20, 0.04, 0.015), n);
	ALBEDO = mix(kerak, mix(vec3(0.95, 0.13, 0.02), vec3(1.0, 0.62, 0.12), panas * panas), smoothstep(0.12, 0.62, panas)) * (1.0 + 0.5 * panas);
}
