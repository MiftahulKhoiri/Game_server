shader_type canvas_item;
// Peta kecil di Jurnal: petak warna digambar seperti lukisan tangan di atas perkamen (tepi petak bergelombang, tinta di batas wilayah).
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec2 petak = vec2(80.0, 40.0);
void fragment() {
	vec2 g = (vec2(texture(derau, UV * 3.1).r, texture(derau, UV.yx * 2.7 + 0.3).r) - 0.5) * 1.3 / petak;
	vec2 u = clamp(UV + g, vec2(0.0), vec2(0.999));
	vec4 c = texture(TEXTURE, u);
	vec2 e = 0.35 / petak;
	float b = distance(c.rgb, texture(TEXTURE, u + vec2(e.x, 0.0)).rgb) + distance(c.rgb, texture(TEXTURE, u + vec2(0.0, e.y)).rgb);
	float n = texture(derau, UV * 6.0).g;
	vec3 w = c.rgb * (0.88 + 0.24 * n);
	w = mix(w, vec3(0.20, 0.12, 0.06), clamp(b * 1.3, 0.0, 0.42));
	vec2 t = min(UV, 1.0 - UV);
	w *= 0.72 + 0.28 * smoothstep(0.0, 0.10, min(t.x, t.y));
	COLOR = vec4(w, 1.0);
}
