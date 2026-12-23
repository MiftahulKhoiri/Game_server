shader_type spatial;
render_mode diffuse_lambert, specular_disabled, blend_mix, depth_draw_opaque;
// Tanah halaman garasi di bawah kendaraan pamer; memudar ke tanah di foto panorama.
uniform sampler2D tanah_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 p;

void vertex() {
	p = VERTEX.xz;
}

void fragment() {
	vec3 t = texture(tanah_d, p * 0.19).rgb;
	t = mix(t, vec3(dot(t, vec3(0.4, 0.5, 0.1))), 0.38) * 1.02;
	ALBEDO = t;
	ALPHA = 1.0 - smoothstep(4.5, 11.0, length(p));
	ROUGHNESS = 1.0;
}
