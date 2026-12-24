shader_type spatial;
render_mode specular_schlick_ggx, blend_mix, depth_draw_always, cull_back;
// Air: riak dua lapis, dasar tampak di tepi dangkal, pantulan langit (tanpa tekstur pantul), buih tepi. COLOR.r = kedalaman 0..1.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 dalam_w : source_color = vec3(0.045, 0.085, 0.075);
uniform vec3 dangkal_w : source_color = vec3(0.16, 0.19, 0.13);
uniform vec3 langit : source_color = vec3(0.6, 0.72, 0.85);
uniform vec3 langit_atas : source_color = vec3(0.25, 0.42, 0.68);
uniform vec2 arus = vec2(0.02, 0.045);
uniform float hujan = 0.0;
varying vec3 wp;
varying float dlm;

void vertex() {
	wp = VERTEX;
	dlm = COLOR.r;
}

float riak(vec2 p, float t) {
	return texture(derau, p * 0.13 + arus * t).g + texture(derau, p.yx * 0.31 - arus.yx * t * 1.7).b * 0.55 + texture(derau, p * 1.1 + t * 0.21).r * (0.12 + hujan * 0.9);
}

void fragment() {
	float e = 0.12;
	float h0 = riak(wp.xz, TIME);
	vec3 nw = normalize(vec3((h0 - riak(wp.xz + vec2(e, 0.0), TIME)) * 0.55, 1.0, (h0 - riak(wp.xz + vec2(0.0, e), TIME)) * 0.55));
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float fr = 0.03 + 0.97 * pow(1.0 - clamp(dot(nw, v), 0.0, 1.0), 5.0);
	vec3 r = reflect(-v, nw);
	vec3 sk = mix(langit, langit_atas, clamp(r.y * 1.3, 0.0, 1.0)) * (0.82 + 0.36 * texture(derau, r.xz / (r.y + 0.25) * 0.12).r);
	float buih = (1.0 - smoothstep(0.0, 0.10, dlm + (h0 - 0.8) * 0.12)) * 0.35;
	ALBEDO = mix(mix(dangkal_w, dalam_w, smoothstep(0.05, 0.75, dlm)), vec3(0.62, 0.64, 0.58), buih);
	EMISSION = sk * fr * (1.0 - buih) * 0.85;
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	ROUGHNESS = 0.16 + buih;
	SPECULAR = 0.4;
	ALPHA = clamp(smoothstep(-0.01, 0.10, dlm) * (0.60 + 0.38 * smoothstep(0.1, 0.8, dlm)) + fr * 0.4, 0.0, 1.0);
}
