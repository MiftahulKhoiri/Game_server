shader_type canvas_item;
// Peta kecil: semua gambar dipotong lingkaran di sini, tekstur lembar HUD beralfa pra-kali dikembalikan ke lurus.
uniform float jari = 100.0;
uniform vec2 pusat = vec2(100.0);
varying vec2 p;
varying vec4 w;

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	w = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	t.rgb /= max(t.a, 0.001);
	COLOR = t * w;
	COLOR.a *= 1.0 - smoothstep(jari - 1.0, jari, distance(p, pusat));
}
