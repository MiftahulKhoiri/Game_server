shader_type spatial;
render_mode unshaded, shadows_disabled;
// Kristal menyala dari dalam: tepi terang, inti dalam, denyut pelan.
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float f = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float s = pow(clamp(dot(normalize(NORMAL), normalize(vec3(0.3, 0.8, 0.55))), 0.0, 1.0), 3.0);
	float d = 0.85 + 0.15 * sin(TIME * 1.3 + wp.x * 1.7 + wp.z);
	float g = 0.5 + 0.5 * sin(wp.y * 9.0 + wp.x * 5.0 + wp.z * 4.0);
	ALBEDO = COLOR.rgb * (0.30 + 0.75 * f * f + 0.18 * g) * d * 1.35 + mix(COLOR.rgb, vec3(1.0), 0.6) * (s * 0.45 + pow(f, 5.0) * 0.5);
}
