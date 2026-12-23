shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Tanah versi hemat: 4 pengambilan tekstur, tanpa peta normal. Arti COLOR sama dengan medan.gdshader.
uniform sampler2D rumput_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tanah_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D batu_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 rona_rumput = vec3(1.0);
uniform vec3 rona_tanah = vec3(1.0);
uniform float basah = 0.0;
varying vec2 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec3 n = texture(derau, wp * 0.011).rgb;
	vec3 w = clamp((COLOR.rgb + (n.gbr - 0.5) * 0.35 * step(0.03, COLOR.rgb) - 0.30) * 2.5, 0.0, 1.0);
	vec3 c = texture(rumput_d, wp * 0.13).rgb * mix(vec3(0.46, 0.56, 0.42), vec3(0.84, 0.82, 0.56), n.r);
	c *= mix(1.0, 0.72, w.b) * rona_rumput;
	vec3 tn = texture(tanah_d, wp * 0.19).rgb;
	tn = mix(tn, vec3(dot(tn, vec3(0.4, 0.5, 0.1))), 0.38) * mix(vec3(0.86, 0.86, 0.80), vec3(1.22, 1.18, 1.06), n.b);
	c = mix(c, tn * rona_tanah, w.r);
	c = mix(c, texture(batu_d, wp * 0.10).rgb * 0.75, w.g);
	ALBEDO = c * COLOR.a * mix(1.0, 0.66, basah);
	ROUGHNESS = 1.0;
}
