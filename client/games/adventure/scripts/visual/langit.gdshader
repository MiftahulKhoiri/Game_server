shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Kubah langit: awan berlapis, matahari/bulan, bintang, dan pegunungan berlapis di cakrawala. Warna dari langit.gd (selaras atmosphere.gd).
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 atas : source_color = vec3(0.16, 0.34, 0.66);
uniform vec3 kaki : source_color = vec3(0.72, 0.80, 0.86);
uniform vec3 awan_terang : source_color = vec3(1.0, 0.98, 0.95);
uniform vec3 awan_gelap : source_color = vec3(0.55, 0.60, 0.68);
uniform vec3 surya : source_color = vec3(1.0, 0.92, 0.78);
uniform vec3 arah = vec3(0.3, 0.6, 0.4);
uniform vec3 gunung_w : source_color = vec3(0.30, 0.38, 0.42);
uniform float tutup = 0.42;
uniform float bintang = 0.0;
uniform float gunung = 1.0;       // tinggi pegunungan
uniform float asap = 0.0;         // 1: langit berabu gunung berapi
varying vec3 dw;

void vertex() {
	dw = VERTEX;
	vec4 p = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX * 10.0, 1.0);
	p.z = -p.w * 0.99999;   // sejauh mungkin (kedalaman terbalik, renderer Compatibility)
	POSITION = p;
}

float punggung(float a, float s, float o) {
	return texture(derau, vec2(a * s + o, o * 1.7)).r * 0.70 + texture(derau, vec2(a * s * 2.0 + o, 0.3 + o)).g * 0.24 + texture(derau, vec2(a * s * 5.0, 0.7 + o)).b * 0.06;
}

void fragment() {
	vec3 d = normalize(dw);
	float h = max(d.y, 0.0);
	vec3 c = mix(kaki, atas, 1.0 - exp(-h * 2.4));
	vec3 mh = normalize(arah);
	float s = max(dot(d, mh), 0.0);
	c += surya * (pow(s, 5.0) * 0.14 + pow(s, 48.0) * 0.30);
	if (d.y > 0.01) {
		vec2 p = d.xz / (d.y + 0.18);
		float gs = TIME * 0.0016;
		float n = texture(derau, p * 0.055 + gs).r * 0.60 + texture(derau, p * 0.17 + gs * 1.8).g * 0.28 + texture(derau, p * 0.52 + gs * 2.6).b * 0.12;
		float n2 = texture(derau, (p + mh.xz * 0.35) * 0.055 + gs).r * 0.60 + texture(derau, (p + mh.xz * 0.12) * 0.17 + gs * 1.8).g * 0.28 + 0.06;
		float a = smoothstep(0.86 - tutup, 1.06 - tutup, n + 0.22);
		float bayang = clamp((n2 - n) * 3.2 + 0.42 + (n - 0.5) * 1.3, 0.0, 1.0);
		vec3 aw = mix(awan_terang, awan_gelap, bayang) + surya * pow(s, 8.0) * 0.45 * (1.0 - bayang);
		c = mix(c, aw, a * smoothstep(0.01, 0.20, d.y) * 0.95);
		vec2 g = d.xz / (d.y + 0.4) * 70.0;
		float r = fract(sin(dot(floor(g), vec2(127.1, 311.7))) * 43758.5453);
		c += vec3((1.0 - smoothstep(0.0, 0.16, length(fract(g) - 0.5))) * step(0.972, r)) * bintang * (1.0 - a) * (0.6 + 0.4 * sin(TIME * 2.0 + r * 90.0));
		c += surya * smoothstep(0.99935, 0.9997, s) * 4.0 * (1.0 - a * 0.9);
	}
	float az = atan(d.x, d.z) / 6.28318;
	for (int i = 0; i < 3; i++) {
		float f = float(i);
		float t = (punggung(az, 1.0 + f, 0.13 + f * 0.31) - 0.28) * (0.30 - f * 0.075) * gunung;
		float m = (1.0 - smoothstep(t - 0.002, t + 0.002, d.y));
		vec3 gw = mix(kaki, gunung_w, 0.42 + f * 0.20) * (0.88 + 0.24 * punggung(az + d.y * 0.4, 4.0, 0.5 + f));
		c = mix(c, mix(gw, kaki, (1.0 - smoothstep(-0.01, 0.06, d.y)) * 0.75), m);
	}
	c = mix(c, kaki, (1.0 - smoothstep(-0.03, 0.02, d.y)));
	ALBEDO = c;
}
