shader_type spatial;
render_mode alpha_to_coverage, cull_disabled, diffuse_lambert_wrap, specular_disabled;
// Versi Tinggi dari daun.gdshader: tepi daun dihaluskan MSAA (alpha to coverage).
// Daun/rumput (atlas flora): kartu beralfa, bergoyang angin. COLOR.rgb = rona x AO (dibagi 0.62), COLOR.a = goyangan.
// Pohon lebih jauh dari `batas` diganti papan (pohon_jauh.gdshader) dengan batas yang sama.
uniform sampler2D gambar : source_color, filter_linear_mipmap, repeat_disable;
uniform float angin = 1.0;
uniform float batas = 9999.0;
varying float jarak;
varying vec3 letak;
uniform vec3 pemain = vec3(0.0, -9999.0, 0.0);   // kepala pemain: daun di antara kamera dan pemain memudar

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME;
	float g = COLOR.a * angin * 1.43;
	VERTEX.x += (sin(t * 1.3 + w.x * 0.35 + w.z * 0.2) * 0.10 + sin(t * 3.9 + w.z * 1.7 + w.y) * 0.03) * g;
	VERTEX.z += (cos(t * 1.1 + w.z * 0.3) * 0.08 + sin(t * 4.3 + w.x * 1.9) * 0.03) * g;
	jarak = distance(w.xz, CAMERA_POSITION_WORLD.xz);
	letak = w;
}

void fragment() {
	if (jarak < 9.0) {
		vec3 ab = pemain - CAMERA_POSITION_WORLD;
		float f = clamp(dot(letak - CAMERA_POSITION_WORLD, ab) / max(dot(ab, ab), 0.01), 0.0, 0.86);
		float d = min(distance(letak, CAMERA_POSITION_WORLD + ab * f) - 0.55, distance(letak, CAMERA_POSITION_WORLD) - 1.5);
		float acak = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (d < acak * 0.9) {
			discard;
		}
	}
	vec4 c = texture(gambar, UV);
	if (jarak > batas) {
		discard;
	}
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = mix(0.44, 0.22, clamp(jarak * 0.014, 0.0, 1.0));
	ALPHA_ANTIALIASING_EDGE = ALPHA_SCISSOR_THRESHOLD + 0.12;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(gambar, 0));
	ALBEDO = c.rgb * COLOR.rgb * 1.61;
	ROUGHNESS = 0.9;
	BACKLIGHT = c.rgb * 0.30;
}
