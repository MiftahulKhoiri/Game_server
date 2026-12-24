shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Langit Istana Kegelapan: awan badai ungu bergerak, bulan pucat, kilat jauh sesekali. UV.x = keliling, UV.y = 1 cakrawala .. 0 puncak.
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float nz(vec2 p, float k) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 a = vec2(mod(i.x, k), i.y); vec2 b = vec2(mod(i.x + 1.0, k), i.y); return mix(mix(h2(a), h2(b), f.x), mix(h2(a + vec2(0, 1)), h2(b + vec2(0, 1)), f.x), f.y); }
void fragment() {
	vec2 p = vec2(UV.x * 8.0, UV.y * 5.0);
	float t = TIME * 0.02;
	float n = nz(p + vec2(0.0, t), 8.0) * 0.5 + nz(p * 2.0 + vec2(0.0, t * 2.0), 16.0) * 0.28 + nz(p * 4.0 - vec2(0.0, t), 32.0) * 0.15 + nz(p * 8.0, 64.0) * 0.07;
	float tinggi = 1.0 - UV.y;
	vec3 bawah = vec3(0.34, 0.13, 0.36); vec3 atas = vec3(0.022, 0.016, 0.055);
	vec3 c = mix(bawah, atas, smoothstep(0.0, 0.55, tinggi));
	float awan = smoothstep(0.42, 0.72, n);
	c = mix(c, vec3(0.055, 0.035, 0.085), awan * 0.8);
	c += vec3(0.35, 0.20, 0.45) * smoothstep(0.40, 0.5, n) * smoothstep(0.62, 0.5, n) * 0.35;
	vec2 b = (UV - vec2(0.46, 0.80)) * vec2(6.283, 1.6);
	float d = length(b);
	c += vec3(0.75, 0.70, 0.95) * (smoothstep(0.115, 0.105, d) * (0.75 + 0.35 * nz(UV * 160.0, 999.0)) + 0.10 * exp(-d * 5.0)) * (1.0 - awan * 0.75);
	float k = step(0.985, h2(vec2(floor(TIME * 7.0), 3.0))) * step(0.72, h2(vec2(floor(TIME * 0.25), 9.0)));
	c += vec3(0.35, 0.28, 0.6) * k * smoothstep(0.35, 0.7, n) * exp(-3.0 * abs(UV.x - h2(vec2(floor(TIME * 0.25), 5.0))));
	ALBEDO = c;
}
