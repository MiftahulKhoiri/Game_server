shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Tanah: COLOR.r = tanah/kerikil, g = batu, b = lantai hutan, sisa = rumput. a = AO.
uniform sampler2D rumput_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rumput_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tanah_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D batu_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D hutan_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 rona_rumput = vec3(1.0);
uniform vec3 rona_tanah = vec3(1.0);
uniform float basah : hint_range(0.0, 1.0) = 0.0;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}

void fragment() {
	vec2 p = wp.xz;
	vec3 n1 = texture(derau, p * 0.0065).rgb;
	vec3 n2 = texture(derau, p * 0.045).rgb;
	vec3 w = COLOR.rgb;
	w += (n2 - 0.5) * 0.55 * smoothstep(0.02, 0.25, w) * (1.0 - smoothstep(0.8, 1.0, w));
	w = clamp(smoothstep(0.30, 0.70, w), 0.0, 1.0);
	vec3 r1 = texture(rumput_d, p * 0.16).rgb;
	vec3 r2 = texture(rumput_d, p.yx * 0.031 + 0.3).rgb;
	vec3 rum = mix(r1, r2, 0.40);
	rum *= mix(vec3(0.46, 0.56, 0.44), vec3(0.80, 0.80, 0.58), n1.r);
	rum = mix(rum, rum * vec3(1.15, 0.98, 0.68), smoothstep(0.6, 0.9, n2.g) * 0.6);
	rum = mix(vec3(dot(rum, vec3(0.3, 0.6, 0.1))), rum, 0.84);
	vec3 c = rum * rona_rumput;
	c = mix(c, texture(hutan_d, p * 0.21).rgb * mix(0.7, 1.15, n1.g), w.b);
	vec3 tn = texture(tanah_d, p * 0.19).rgb;
	tn = mix(tn, vec3(dot(tn, vec3(0.4, 0.5, 0.1))), 0.38) * mix(vec3(0.86, 0.86, 0.80), vec3(1.22, 1.18, 1.06), n1.b);
	c = mix(c, tn * rona_tanah, w.r);
	vec2 q = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy;
	c = mix(c, texture(batu_d, q * 0.12).rgb * 0.75, w.g);
	ALBEDO = c * COLOR.a * mix(1.0, 0.66, basah);
	NORMAL_MAP = texture(rumput_n, p * 0.16).rgb;
	NORMAL_MAP_DEPTH = 0.8 * (1.0 - w.r * 0.5);
	ROUGHNESS = mix(1.0, 0.6, basah);
}
