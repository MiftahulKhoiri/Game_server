shader_type sky;
render_mode use_half_res_pass;
// Langit siang-malam dengan awan. waktu diatur dari suasana.gd lewat warna dan arah matahari.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 atas : source_color = vec3(0.16, 0.34, 0.66);
uniform vec3 kaki : source_color = vec3(0.62, 0.74, 0.86);
uniform vec3 bawah : source_color = vec3(0.30, 0.33, 0.30);
uniform vec3 awan_terang : source_color = vec3(1.0);
uniform vec3 awan_gelap : source_color = vec3(0.6, 0.65, 0.72);
uniform vec3 matahari_warna : source_color = vec3(1.0, 0.93, 0.8);
uniform vec3 matahari_arah = vec3(0.3, 0.7, 0.4);
uniform float tutup = 0.45;      // tutupan awan
uniform float bintang = 0.0;
uniform float geser = 0.0;

void sky() {
	vec3 d = EYEDIR;
	float h = max(d.y, 0.0);
	vec3 c = mix(kaki, atas, pow(h, 0.48));
	float s = max(dot(d, normalize(matahari_arah)), 0.0);
	c += matahari_warna * (pow(s, 6.0) * 0.10 + pow(s, 60.0) * 0.22);
	if (d.y > 0.015) {
		vec2 p = d.xz / (d.y + 0.16);
		float n = texture(derau, p * 0.085 + geser).r * 0.62 + texture(derau, p * 0.26 + geser * 1.7).g * 0.26 + texture(derau, p * 0.75 + geser * 2.3).b * 0.12;
		float a = smoothstep(1.0 - tutup, 1.0 - tutup + 0.26, n);
		float tebal = smoothstep(1.0 - tutup + 0.05, 1.0 - tutup + 0.5, n);
		vec3 aw = mix(awan_terang, awan_gelap, tebal * 0.85) + matahari_warna * pow(s, 10.0) * 0.35 * (1.0 - tebal);
		c = mix(c, aw, a * smoothstep(0.015, 0.16, d.y) * 0.94);
		if (bintang > 0.01) {
			vec2 g = d.xz / (d.y + 0.35) * 60.0;
			vec2 id = floor(g);
			float r = fract(sin(dot(id, vec2(127.1, 311.7))) * 43758.5453);
			float b = smoothstep(0.12, 0.0, length(fract(g) - 0.5)) * step(0.965, r);
			c += vec3(b) * bintang * (1.0 - a);
		}
	}
	if (!AT_CUBEMAP_PASS) {
		c += matahari_warna * smoothstep(0.99955, 0.9998, s) * 6.0;
	}
	c = mix(c, bawah, smoothstep(0.0, -0.10, d.y));
	COLOR = c;
}
