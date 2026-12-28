shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
varying vec3 rona; varying vec3 wp;
void vertex() { rona = COLOR.rgb; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float tepi = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.6, UV.x);
	float jarak = (1.0 - UV.y) * smoothstep(0.0, 0.05, UV.y);
	float hadap = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float debu = 0.8 + 0.2 * sin(UV.x * 23.0 + TIME * 0.25) * sin(UV.x * 11.0 - TIME * 0.17);
	float dekat = smoothstep(0.8, 2.5, length(wp - CAMERA_POSITION_WORLD));
	ALBEDO = rona * tepi * jarak * debu * hadap * dekat * 0.30;
}
