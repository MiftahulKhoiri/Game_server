shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 warna : source_color = vec3(0.085, 0.115, 0.075);
uniform vec2 arus = vec2(0.0, 0.03);
uniform float hujan = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	float e = 0.35;
	vec2 a = p * 0.11 + arus * t, b = p.yx * 0.23 - arus.yx * t * 1.6;
	float h0 = texture(derau, a).g + texture(derau, b).b * 0.6;
	float hx = texture(derau, a + vec2(e, 0.0) * 0.11).g + texture(derau, b + vec2(0.0, e) * 0.23).b * 0.6;
	float hz = texture(derau, a + vec2(0.0, e) * 0.11).g + texture(derau, b + vec2(e, 0.0) * 0.23).b * 0.6;
	float k = 0.35 + hujan * 0.6;
	vec3 nw = normalize(vec3((h0 - hx) * k, 1.0, (h0 - hz) * k));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	ALBEDO = warna;
	METALLIC = 0.0;
	SPECULAR = 0.75;
	ROUGHNESS = 0.06 + hujan * 0.12;
}
