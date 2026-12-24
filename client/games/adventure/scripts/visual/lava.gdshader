shader_type spatial;
render_mode unshaded;
// Lava mengalir: kerak basal gelap yang pecah, celahnya menyala dan berdenyut pelan.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray warna_t : source_color, filter_linear_mipmap, repeat_enable;
uniform float kuat = 1.0;
varying vec3 wp;
varying float dlm;

void vertex() {
	wp = VERTEX;
	dlm = COLOR.r;
}

void fragment() {
	vec2 p = wp.xz;
	float t = TIME * 0.035;
	vec2 lk = (texture(derau, p * 0.09 + vec2(t * 0.5, t)).rg - 0.5) * 0.9;
	vec2 q = p + lk + vec2(0.0, t * 6.0);
	float a = texture(derau, q * 0.11).r;
	float b = texture(derau, q * 0.27 + 0.4).g;
	float celah = 1.0 - smoothstep(0.0, 0.13, abs(a - 0.5)) + (1.0 - smoothstep(0.0, 0.09, abs(b - 0.5))) * 0.6;
	float leleh = smoothstep(0.60, 0.82, texture(derau, q * 0.055 + 0.7).b);
	float panas = clamp(celah * 0.8 + leleh * 1.0 + (1.0 - smoothstep(0.0, 0.35, dlm)) * 0.35, 0.0, 1.5);
	vec3 kerak = texture(warna_t, vec3(q * 0.35, 9.0)).rgb * vec3(0.42, 0.34, 0.33);
	vec3 api = mix(vec3(0.42, 0.02, 0.0), vec3(1.0, 0.20, 0.015), smoothstep(0.1, 0.7, panas));
	api = mix(api, vec3(1.0, 0.50, 0.10), smoothstep(0.85, 1.45, panas));
	float d = 0.88 + 0.12 * sin(TIME * 0.9 + p.x * 0.6 + p.y * 0.4);
	ALBEDO = mix(kerak, api * 1.0 * d * kuat, smoothstep(0.12, 0.55, panas));
}
