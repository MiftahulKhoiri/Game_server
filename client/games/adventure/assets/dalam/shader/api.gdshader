shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Lidah api: papan menghadap kamera (sumbu tegak), bentuk dari derau. INSTANCE_CUSTOM.a = fase.
varying vec3 rona; varying float fase;
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float nz(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	fase = MODEL_MATRIX[3].x * 3.7 + MODEL_MATRIX[3].z * 5.1;
	vec3 u = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.5));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(r * s.x, 0.0), vec4(u * s.y, 0.0), vec4(cross(r, u), 0.0), MODEL_MATRIX[3]);
	rona = COLOR.rgb;
}
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float t = TIME * 1.9 + fase;
	float n = nz(vec2(p.x * 2.2 + fase, p.y * 2.6 - t * 1.6)) * 0.65 + nz(vec2(p.x * 5.0, p.y * 5.5 - t * 2.9)) * 0.35;
	float x = p.x + (n - 0.5) * 0.85 * p.y;
	float w = 0.62 * sqrt(max(p.y, 0.0) * 2.6) * pow(max(1.0 - p.y, 0.0), 0.85) + 0.02;
	float b = clamp(1.0 - abs(x) / w, 0.0, 1.0) * smoothstep(0.0, 0.08, p.y);
	b *= clamp(1.25 - p.y * (0.5 + n), 0.0, 1.0);
	float inti = smoothstep(0.35, 0.95, b);
	ALBEDO = rona * smoothstep(0.02, 0.5, b) * 1.15 + mix(rona, vec3(1.0, 0.95, 0.85), 0.75) * inti * 0.95;
}
