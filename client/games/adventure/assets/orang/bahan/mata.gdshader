shader_type spatial;
// Bola mata: putih mata hangat, selaput pelangi berwarna pilihan, pantulan cahaya tetap (titik kilau) supaya mata selalu hidup.
render_mode diffuse_burley;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;   // rgb = putih mata / pola pelangi, a = pelangi
uniform vec3 iris : source_color = vec3(0.25, 0.14, 0.08);
uniform float pendar = 0.0;
varying vec3 np;
void vertex() { np = NORMAL; }
void fragment() {
	vec4 t = texture(tex, UV);
	vec3 ir = iris * t.rgb * 1.75;
	vec3 c = mix(t.rgb * vec3(0.92, 0.88, 0.85), ir, t.a);
	ALBEDO = c * COLOR.g;
	ROUGHNESS = 0.07;
	SPECULAR = 0.6;
	vec3 r = reflect(-VIEW, NORMAL);
	float k = smoothstep(0.965, 0.985, dot(r, normalize(vec3(-0.35, 0.55, 0.76))));
	float k2 = smoothstep(0.985, 0.995, dot(r, normalize(vec3(0.5, -0.15, 0.85)))) * 0.25;
	EMISSION = vec3(1.0, 0.98, 0.94) * (k + k2) * 0.55 * COLOR.g + iris * t.a * pendar;
}
