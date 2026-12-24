shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D gambar : source_color, filter_linear_mipmap;
uniform float terang = 1.9;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(gambar, UV).rgb;
	float g = 0.85 + 0.15 * sin(TIME * 0.6 + wp.z * 0.5 + wp.x) + 0.35 * exp(-3.0 * length(UV - vec2(0.5, 0.35)));
	ALBEDO = c * terang * g;
}
