shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Pohon jauh: satu papan per pohon yang selalu menghadap kamera. VERTEX = pangkal, UV2 = geser (kanan, naik) meter.
uniform sampler2D gambar : source_color, filter_linear_mipmap, repeat_disable;
uniform float batas = 80.0;

void vertex() {
	float d = distance(VERTEX.xz, CAMERA_POSITION_WORLD.xz);
	vec3 kn = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	VERTEX += (kn * UV2.x + vec3(0.0, UV2.y, 0.0)) * step(batas - 1.0, d);
	NORMAL = normalize(vec3(INV_VIEW_MATRIX[2].x, 1.1, INV_VIEW_MATRIX[2].z) + kn * UV2.x * 0.12);
}

void fragment() {
	vec4 c = texture(gambar, UV);
	if (c.a < 0.36) {
		discard;
	}
	ALBEDO = c.rgb * COLOR.rgb * 1.61;
	ROUGHNESS = 1.0;
}
