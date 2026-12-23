shader_type spatial;
render_mode specular_schlick_ggx, diffuse_lambert;
// Laut murah: dua pengambilan derau untuk riak, warna menurut kedalaman (COLOR.r x 4 m), buih di garis pantai.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 dangkal : source_color = vec3(0.10, 0.46, 0.47);
uniform vec3 dalam : source_color = vec3(0.022, 0.15, 0.27);
uniform vec3 pasir : source_color = vec3(0.44, 0.41, 0.33);
uniform float hujan = 0.0;
varying vec3 wp;

void vertex() {
	VERTEX.y += (sin(TIME * 0.7 + VERTEX.x * 0.045) + sin(TIME * 0.47 - VERTEX.x * 0.021)) * 0.05;
	wp = VERTEX;
}

void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	vec3 a = texture(derau, p * 0.045 + vec2(0.012, -0.020) * t).rgb;
	vec3 b = texture(derau, p.yx * 0.017 + vec2(-0.008, 0.006) * t).rgb;
	float jauh = clamp(-VERTEX.z / 260.0, 0.0, 1.0);
	vec2 g = (a.rg - 0.5) * 0.30 + (b.gb - 0.5) * 0.36;
	g *= mix(1.0, 0.45, jauh) * (0.8 + hujan * 0.6);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(g.x, 1.0, g.y)), 0.0)).xyz);
	float d = COLOR.r;
	vec3 c = mix(dangkal, dalam, smoothstep(0.04, 0.75, d + (b.r - 0.5) * 0.15));
	c = mix(pasir, c, smoothstep(0.0, 0.10, d));
	float f = fract(d * 5.0 + t * 0.085 + (a.b - 0.5) * 0.30 + b.r * 0.5);
	float buih = smoothstep(0.70, 0.92, f) * (1.0 - smoothstep(0.97, 1.0, f)) * (1.0 - smoothstep(0.10, 0.42, d)) * smoothstep(0.18, 0.50, a.g);
	buih = max(buih, (1.0 - smoothstep(0.010, 0.050, d)) * smoothstep(0.22, 0.48, a.r));
	c = mix(c, vec3(0.92, 0.95, 0.95), clamp(buih, 0.0, 1.0) * 0.85);
	ALBEDO = c * mix(1.0, 0.75, hujan);
	SPECULAR = mix(0.5, 0.12, sqrt(jauh));
	ROUGHNESS = mix(0.10, 0.30, jauh) + buih * 0.5 + hujan * 0.12;
}
