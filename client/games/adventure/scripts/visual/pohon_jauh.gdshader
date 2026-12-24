shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Tumbuhan jauh: papan menghadap kamera. INSTANCE_CUSTOM = (kolom, baris, lebar, tinggi).
uniform sampler2D gambar : source_color, filter_linear_mipmap, repeat_disable;
uniform float basah = 0.0;
varying vec3 rona;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float s = length(MODEL_MATRIX[1].xyz);
	float sx = length(MODEL_MATRIX[0].xyz);
	vec3 kn = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 hd = normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z));
	float bl = fract(o.x * 0.37 + o.z * 0.71) > 0.5 ? 1.0 : -1.0;
	vec3 v = o + kn * VERTEX.x * INSTANCE_CUSTOM.z * sx * bl + vec3(0.0, (VERTEX.y - 0.03) * INSTANCE_CUSTOM.w * s, 0.0);
	if (s < 0.01) { v = vec3(0.0, -60.0, 0.0); }
	NORMAL = normalize(vec3(0.0, 0.75, 0.0) + hd * 0.6 + kn * VERTEX.x * bl);
	UV = (vec2(VERTEX.x + 0.5, 1.0 - VERTEX.y) * 0.992 + 0.004 + INSTANCE_CUSTOM.xy) * 0.25;
	VERTEX = v;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
	float r = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453);
	rona = mix(vec3(0.86, 0.92, 0.86), vec3(1.14, 1.05, 0.95), r);
}

void fragment() {
	vec4 c = texture(gambar, UV);
	if (c.a < 0.40) { discard; }
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ALBEDO = c.rgb * rona * mix(1.0, 0.75, basah);
	ROUGHNESS = 1.0;
}
