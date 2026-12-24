shader_type spatial;
render_mode unshaded, shadows_disabled;
// Kristal: tiap faset berbeda terang, urat cahaya di dalam (paralaks), inti menyala, kilau di tepi dan puncak.
varying vec3 wp; varying vec3 nw;
float h3(vec3 p) { return fract(sin(dot(p, vec3(41.3, 289.1, 97.7))) * 43758.5); }
float n3(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 n = normalize(nw);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float nv = abs(dot(n, v));
	float faset = 0.45 + 0.75 * max(dot(n, normalize(vec3(0.45, 0.65, 0.6))), 0.0) + 0.25 * h3(floor(n * 7.0));
	vec3 r = refract(-v, n, 0.65);
	vec3 p = (wp + r * 0.16) * vec3(9.0, 4.0, 9.0);
	float urat = 1.0 - abs(n3(p) * 2.0 - 1.0);
	float inti = pow(n3((wp + r * 0.30) * vec3(4.0, 2.5, 4.0) + vec3(0.0, -TIME * 0.12, 0.0)), 2.0);
	float d = 0.88 + 0.12 * sin(TIME * 1.3 + wp.x * 1.7 + wp.z);
	float kilau = pow(max(dot(reflect(-v, n), normalize(vec3(0.35, 0.8, 0.45))), 0.0), 24.0);
	vec3 terang = mix(COLOR.rgb, vec3(1.0), 0.55);
	ALBEDO = COLOR.rgb * COLOR.rgb * 0.55 * faset + COLOR.rgb * inti * 1.5 * d + terang * pow(urat, 9.0) * 0.55 * d + terang * pow(1.0 - nv, 3.0) * 0.55 + vec3(1.0, 0.97, 1.0) * kilau * 0.9;
}
