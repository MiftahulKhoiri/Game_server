shader_type spatial;
render_mode unshaded, shadows_disabled;
// Jendela desa: kaca belah ketupat buram dengan langit siang di baliknya. COLOR = terang.
varying vec3 rona;
void vertex() { rona = COLOR.rgb; }
void fragment() {
	vec2 p = vec2(UV.x * 5.0, UV.y * 5.4);
	vec2 q = vec2(p.x + p.y, p.x - p.y);
	vec2 g = abs(fract(q) - 0.5);
	float timah = smoothstep(0.44, 0.47, max(g.x, g.y));
	vec2 i = floor(q);
	float h = fract(sin(dot(i, vec2(12.9898, 78.233))) * 43758.5);
	vec3 langit = mix(vec3(0.62, 0.74, 0.52), vec3(0.80, 0.92, 1.05), smoothstep(0.15, 0.55, UV.y + (h - 0.5) * 0.12));
	vec3 c = rona * langit * (0.95 + 0.25 * h) * 1.15;
	ALBEDO = mix(c, vec3(0.05, 0.045, 0.04), timah);
}
