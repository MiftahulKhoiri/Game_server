shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Jejak tebasan bercahaya. UV.x = sepanjang busur, UV.y = 0 dalam .. 1 tepi mata pedang. maju 0..1 = perjalanan tebasan.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 warna : source_color = vec3(1.0, 0.85, 0.5);
uniform float maju = 0.5;
uniform float kuat = 1.0;
void fragment() {
	float kepala = maju * 1.75;
	float d = kepala - UV.x;                                         // jarak di belakang mata pedang
	float ekor = smoothstep(0.0, 0.03, d) * (1.0 - smoothstep(0.10, 0.85, d));
	float n = texture(derau, vec2(UV.x * 0.6 - maju * 0.4, UV.y * 1.7)).r;
	float n2 = texture(derau, vec2(UV.x * 0.25, UV.y * 3.1 + 0.3)).g;
	float bilah = smoothstep(0.0, 0.75, UV.y - 0.55 * smoothstep(0.0, 0.9, d)) * (1.0 - smoothstep(0.965, 1.0, UV.y));
	float inti = smoothstep(0.80, 0.97, UV.y) * (1.0 - smoothstep(0.965, 1.0, UV.y)) * (1.0 - smoothstep(0.0, 0.5, d));
	float ujung = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.90, 1.0, UV.x));
	float a = bilah * (0.35 + 1.0 * smoothstep(0.35, 0.75, n * 0.6 + n2 * 0.5)) * 0.75 + inti * 1.3;
	ALBEDO = mix(warna, vec3(1.0, 0.98, 0.92), clamp(inti * 0.9 + 0.12, 0.0, 1.0));
	ALPHA = clamp(a * ekor * ujung * kuat, 0.0, 1.0);
}
