shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Tanah dunia luar: campuran 6 lapis larik tanah dari peta campuran (tanah.py). s1 = jalan, hutan, A, B; s2 = teduh, genangan, jejak, C.
uniform sampler2DArray warna_t : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D s1 : filter_linear, repeat_disable;
uniform sampler2D s2 : filter_linear, repeat_disable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec2 ukuran = vec2(100.0, 74.0);
uniform float pinggir = 12.0;
uniform vec4 lapis = vec4(0.0, 1.0, 4.0, 7.0);   // dasar, jalan, hutan, A
uniform vec2 lapis2 = vec2(10.0, 8.0);           // B, C
uniform vec3 rona_dasar = vec3(1.0);
uniform vec3 rona_jalan = vec3(1.0);
uniform vec3 rona_b = vec3(1.0);
uniform vec3 rona_a = vec3(1.0);
uniform vec3 langit : source_color = vec3(0.6, 0.7, 0.8);
uniform float basah : hint_range(0.0, 1.0) = 0.0;
uniform float bara = 0.0;          // gunung: tanah dekat lava memerah (lapis B)
uniform float cadas = 0.0;         // 1: lapis hutan = tebing (dipetakan dari samping di lereng)
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = VERTEX;
	wn = NORMAL;
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, -1.0);
}

void fragment() {
	vec2 p = wp.xz;
	vec3 n1 = texture(derau, p * 0.021).rgb;
	vec3 n2 = texture(derau, p * 0.17).rgb;
	vec2 uvp = (p + pinggir + (n2.rg - 0.5) * 0.55) / ukuran;
	vec4 a = texture(s1, uvp);
	vec4 b = texture(s2, (p + pinggir) / ukuran);
	float g = (n2.b - 0.5) * 0.5 + (n1.g - 0.5) * 0.25;
	// dasar: dua skala dicampur supaya pengulangan hilang
	vec3 c0 = texture(warna_t, vec3(p * 0.42, lapis.x)).rgb;
	vec3 c1 = texture(warna_t, vec3(p.yx * 0.117 + 0.31, lapis.x)).rgb;
	vec3 dasar = mix(c0, c1, 0.42) * mix(vec3(0.74, 0.84, 0.72), vec3(1.26, 1.14, 0.98), smoothstep(0.25, 0.75, n1.r)) * rona_dasar;
	float bilah = texture(derau, vec2(p.x * 1.9 + p.y * 0.4, p.y * 0.75)).r * 0.6 + texture(derau, vec2(p.y * 2.7 - p.x * 0.5, p.x * 1.1)).g * 0.4;
	dasar *= mix(0.78, 1.16, smoothstep(0.25, 0.75, bilah)) * mix(0.86, 1.08, n2.b);
	dasar = mix(vec3(dot(dasar, vec3(0.35, 0.55, 0.10))), dasar, 0.72) * vec3(1.06, 0.97, 0.98);
	vec4 nr = texture(rinci_t, vec3(p * 0.42, lapis.x));
	vec3 c = dasar;
	float kasar = 0.95;
	float tinggi = nr.b;
	float w;
	// lantai hutan / tebing
	w = smoothstep(0.30, 0.62, a.g + g * 0.7);
	if (w > 0.01) {
		vec2 q = p;
		if (cadas > 0.5 && abs(wn.y) < 0.80) {
			q = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy;
		}
		vec4 r = texture(rinci_t, vec3(q * 0.5, lapis.z));
		w = clamp(w + (r.b - tinggi) * 0.6 * w * (1.0 - w) * 4.0, 0.0, 1.0);
		vec3 h0 = texture(warna_t, vec3(q * 0.5, lapis.z)).rgb;
		vec3 h1 = texture(warna_t, vec3(q.yx * 0.16 + 0.2, lapis.z)).rgb;
		c = mix(c, mix(h0, h1, 0.35) * mix(0.72, 1.35, n1.b), w);
		nr = mix(nr, r, w);
	}
	// C: ladang atau lumut
	w = smoothstep(0.35, 0.60, b.a + g * 0.5);
	if (w > 0.01) {
		c = mix(c, texture(warna_t, vec3(p * 0.45, lapis2.y)).rgb * mix(0.8, 1.25, n1.r), w);
		nr = mix(nr, texture(rinci_t, vec3(p * 0.45, lapis2.y)), w);
	}
	// A: pasir / lumpur / kerikil
	w = smoothstep(0.32, 0.62, a.b + g * 0.55);
	if (w > 0.01) {
		vec4 r = texture(rinci_t, vec3(p * 0.48, lapis.w));
		w = clamp(w + (r.b - 0.5) * w * (1.0 - w) * 2.0, 0.0, 1.0);
		c = mix(c, texture(warna_t, vec3(p * 0.48, lapis.w)).rgb * mix(0.82, 1.15, n1.g) * rona_a, w);
		nr = mix(nr, r, w);
	}
	// jalan tanah: tepi berumput tak rata, batu kecil muncul dari kerikil
	w = smoothstep(0.38, 0.60, a.r + g * 0.75);
	if (w > 0.01) {
		vec4 r = texture(rinci_t, vec3(p * 0.40, lapis.y));
		vec3 j0 = texture(warna_t, vec3(p * 0.40, lapis.y)).rgb;
		vec3 j1 = texture(warna_t, vec3(p.yx * 0.31 + 0.4, 3.0)).rgb;
		vec3 jl = mix(j0, j1, smoothstep(0.42, 0.62, n1.b + (n2.g - 0.5) * 0.7) * 0.75) * mix(0.78, 1.18, n1.g) * rona_jalan;
		jl *= 1.0 - 0.30 * b.b;                                   // jejak roda
		c = mix(c * mix(1.0, 0.72, w * (1.0 - w) * 4.0), jl, w);
		nr = mix(nr, r, w);
	}
	// B: kobel, kerikil, atau tanah terpanggang
	w = smoothstep(0.26, 0.78, a.a + g * 0.85);
	if (w > 0.01 && bara < 0.5) {
		vec4 r = texture(rinci_t, vec3(p * 0.55, lapis2.x));
		w = clamp(w + (r.b - 0.55) * w * (1.0 - w) * 2.6, 0.0, 1.0);
		c = mix(c, texture(warna_t, vec3(p * 0.55, lapis2.x)).rgb * mix(0.8, 1.15, n1.b) * rona_b, w);
		nr = mix(nr, r, w);
	}
	float teduh = b.r;
	c *= mix(1.0, teduh, 0.85);
	vec3 nm = vec3(nr.rg, 1.0);
	float dalam = 1.0;
	// genangan
	float gn = smoothstep(0.38, 0.72, b.g * (0.40 + 1.35 * basah) + (0.5 - nr.b) * 0.35 + (n2.r - 0.5) * 0.3) * step(0.02, b.g);
	float lembap = max(basah * 0.8, smoothstep(0.05, 0.35, b.g) * (0.35 + 0.65 * basah));
	c *= mix(1.0, 0.58, lembap);
	kasar = mix(kasar, 0.55, lembap * 0.7);
	if (gn > 0.01) {
		vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
		float fr = 0.22 + 0.7 * pow(1.0 - clamp(v.y, 0.0, 1.0), 4.0);
		c = mix(c, c * 0.45, gn);
		EMISSION = langit * fr * gn * (0.45 + 0.9 * texture(derau, p * 0.09 + v.xz * 0.3).g);
		nm = mix(nm, vec3(0.5 + (texture(derau, p * 0.6 + TIME * 0.05).r - 0.5) * 0.12 * (0.3 + basah), 0.5, 1.0), gn);
		kasar = mix(kasar, 0.06, gn);
	}
	if (bara > 0.5) {
		float br = smoothstep(0.45, 1.0, a.a) * (1.0 - smoothstep(0.30, 0.62, nr.b + (n2.r - 0.5) * 0.5));
		c = mix(c, c * vec3(0.55, 0.42, 0.40), smoothstep(0.1, 0.7, a.a));
		EMISSION += vec3(1.0, 0.20, 0.02) * br * (0.8 + 0.3 * sin(TIME * 1.3 + p.x + p.y));
	}
	ALBEDO = c;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = dalam;
	ROUGHNESS = kasar;
	SPECULAR = 0.3;
}
