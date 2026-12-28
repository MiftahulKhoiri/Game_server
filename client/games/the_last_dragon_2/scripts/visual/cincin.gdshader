shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Bidang di tanah: jenis 0 = gelombang kejut melebar, 1 = lingkaran mantra berukir, 2 = tanda bahaya mengisi.
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec3 warna : source_color = vec3(1.0, 0.8, 0.4);
uniform float maju = 0.5;
uniform int jenis = 0;
float garis(float r, float c, float w) { return 1.0 - smoothstep(0.0, w, abs(r - c)); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float s = atan(p.y, p.x);
	float n = texture(derau, vec2(s * 0.955, r * 0.6 - maju * 0.5) * 0.5).r;
	float a = 0.0;
	if (jenis == 0) {
		float k = 1.0 - pow(1.0 - maju, 2.2);
		float c = k * 0.88;
		float w = mix(0.22, 0.07, k);
		a = garis(r, c, w * 0.45) * 0.9 + smoothstep(c - 0.55 * k - 0.05, c, r) * (1.0 - smoothstep(c, c + 0.03, r)) * (0.15 + 0.75 * smoothstep(0.4, 0.75, n));
		a *= pow(1.0 - maju, 1.3) * 1.15;
	} else if (jenis == 1) {
		float t = TIME * 0.8;
		float sg = 6.2831853;
		a = garis(r, 0.94, 0.018) + garis(r, 0.80, 0.010) + garis(r, 0.46, 0.012);
		float k1 = fract((s + t) / sg * 24.0);                          // takik rune di antara dua lingkaran
		float h = fract(sin(floor((s + t) / sg * 24.0) * 78.233) * 43758.5);
		a += step(0.825, r) * step(r, 0.915) * step(0.25, k1) * step(k1, 0.25 + 0.5 * h) * (0.5 + 0.5 * h);
		for (int i = 0; i < 2; i++) {                                    // dua segitiga berputar
			float q = float(i) * 3.14159 / 3.0 - t * 0.6;
			float m = 9.0;
			for (int j = 0; j < 3; j++) {
				float u = q + float(j) * 2.0943951;
				m = min(m, 0.395 - dot(p, vec2(cos(u), sin(u))));
			}
			a += (1.0 - smoothstep(0.0, 0.014, abs(m))) * step(r, 0.81);
		}
		a += (1.0 - smoothstep(0.0, 0.95, r)) * 0.16;
		a *= smoothstep(0.0, 0.2, maju) * (1.0 - smoothstep(0.65, 1.0, maju)) * 0.95;
	} else {
		a = garis(r, 0.95, 0.03) + step(r, 0.95) * (0.10 + 0.28 * smoothstep(maju * 0.95 + 0.02, maju * 0.95 - 0.12, r)) + garis(r, maju * 0.95, 0.03) * 0.6;
		a *= 0.8 + 0.2 * sin(TIME * 18.0);
	}
	ALBEDO = mix(warna, vec3(1.0), clamp(a - 0.75, 0.0, 0.6));
	ALPHA = clamp(a, 0.0, 1.0) * (1.0 - smoothstep(0.97, 1.0, r));
}
