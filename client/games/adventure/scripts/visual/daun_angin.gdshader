shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Daun kecil yang terbawa angin sambil berputar. Bentuk daun dari UV; COLOR = warna x umur.
uniform float terang = 1.0;
varying float sisi;

void vertex() {
	float id = float(INSTANCE_ID);
	float a = TIME * (2.2 + fract(id * 0.37) * 2.4) + id * 1.7;
	float b = TIME * (1.4 + fract(id * 0.61) * 1.6) + id * 2.3;
	vec3 p = VERTEX;
	p.z = p.x * p.x * 5.0 - 0.006;                        // sedikit melengkung
	p.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.xy;
	p.yz = mat2(vec2(cos(b), sin(b)), vec2(-sin(b), cos(b))) * p.yz;
	VERTEX = p;
	sisi = 0.72 + 0.28 * sin(b);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float tepi = (1.0 - p.y * p.y) * (0.62 - 0.18 * p.y);
	if (abs(p.x) > tepi) { discard; }
	float urat = 1.0 - 0.35 * (1.0 - smoothstep(0.0, 0.10, abs(p.x)));
	ALBEDO = COLOR.rgb * urat * sisi * terang;
	ALPHA = COLOR.a;
}
