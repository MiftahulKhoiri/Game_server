shader_type spatial;
// Sungai bawah tanah: gelap, memantulkan obor (panorama), riak mengalir ke timur, kilau hijau-biru redup.
#define PANTUL
#include "res://games/adventure/assets/dalam/shader/dalam.gdshaderinc"
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float nz(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = vec3(0.0, 1.0, 0.0); wt = vec3(1.0, 0.0, 0.0); wb = vec3(0.0, 0.0, -1.0);
}
void fragment() {
	vec2 p = wpos.xz * vec2(1.4, 2.6) - vec2(TIME * 0.55, 0.0);
	float a = nz(p) + 0.5 * nz(p * 2.3 + 5.0); float b = nz(p + vec2(0.15, 0.0)) + 0.5 * nz(p * 2.3 + 5.0 + vec2(0.15, 0.0)); float c = nz(p + vec2(0.0, 0.15)) + 0.5 * nz(p * 2.3 + 5.0 + vec2(0.0, 0.15));
	vec2 n = vec2(b - a, c - a) * 0.55;
	vec3 N = normalize(vec3(-n.x, 1.0, -n.y));
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wpos);
	float fr = 0.06 + 0.8 * pow(1.0 - max(dot(N, vw), 0.0), 4.0);
	vec3 col = mix(vec3(0.010, 0.040, 0.045), vec3(0.03, 0.11, 0.11), clamp(a - 0.4, 0.0, 1.0));
#ifndef HEMAT
	col += baca_pano(wpos, reflect(-vw, N), 1.0) * fr * 2.2;
#endif
	float tepi = smoothstep(0.80, 0.98, abs(wpos.z - 35.0));
	col += vec3(0.20, 0.24, 0.23) * tepi * smoothstep(0.75, 1.05, a) * 0.6;
	ALBEDO = vec3(0.0); EMISSION = col;
}
