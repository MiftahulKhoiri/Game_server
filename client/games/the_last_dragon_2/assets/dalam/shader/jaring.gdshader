shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Jaring laba-laba sudut: benang radial + spiral, prosedural.
varying vec3 rona;
void vertex() { rona = COLOR.rgb; }
void fragment() {
	vec2 p = vec2(UV.x, UV.y); float r = length(p); float a = atan(p.y, p.x) / 1.5708 * 7.0;
	float w = fwidth(r) + 0.003;
	float rad = 1.0 - smoothstep(0.0, 0.03 / max(r, 0.08) + fwidth(a), abs(fract(a + 0.5) - 0.5));
	float lk = r * 9.0 + 0.55 * pow(abs(fract(a) - 0.5) * 2.0, 2.0);
	float sp = 1.0 - smoothstep(0.0, fwidth(lk) + 0.05, abs(fract(lk) - 0.5));
	ALBEDO = rona * max(rad, sp * 0.7) * smoothstep(1.0, 0.75, r) * 0.9;
}
