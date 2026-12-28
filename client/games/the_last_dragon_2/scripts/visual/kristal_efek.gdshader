shader_type spatial;
render_mode specular_schlick_ggx, shadows_disabled;
// Kristal sihir / bongkah es: muka-muka tajam, tembus cahaya semu, tepi berpijar.
uniform vec3 warna : source_color = vec3(0.55, 0.25, 0.95);
uniform float pijar = 1.0;
varying float t;
void vertex() { t = UV.y; }
void fragment() {
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = warna * 0.55;
	ROUGHNESS = 0.12;
	SPECULAR = 0.8;
	EMISSION = (warna * (0.35 + 0.8 * (1.0 - t)) + mix(warna, vec3(1.0), 0.6) * f * 1.1) * pijar;
}
