shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Cat kendaraan: lapisan bening mengilap + corak orisinal yang dihitung dari letak di badan (tanpa tekstur).
uniform vec3 warna : source_color = vec3(0.6, 0.05, 0.04);
uniform vec3 warna2 : source_color = vec3(0.92, 0.92, 0.9);
uniform int corak = 0;           // 0 polos, 1 garis kap, 2 garis samping, 3 dua nada, 4 kawung, 5 ombak, 6 kotak
uniform float pinggang = 0.95;   // tinggi garis samping (m)
uniform float bening = 1.0;      // 0 = tanpa lapisan bening (profil Hemat)
varying vec3 lp;
varying vec3 ln;

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
}

float pita(float x, float a, float b) {
	float w = fwidth(x) * 0.75;
	return smoothstep(a - w, a + w, x) * (1.0 - smoothstep(b - w, b + w, x));
}

void fragment() {
	float m = 0.0;
	float sisi = step(0.55, abs(ln.x));
	float y = lp.y - pinggang;
	if (corak == 1) {
		float ax = abs(lp.x);
		m = (pita(ax, 0.10, 0.30) + pita(ax, 0.345, 0.37)) * step(0.25, ln.y);
	} else if (corak == 2) {
		m = (pita(y, -0.13, -0.02) + pita(y, 0.01, 0.035)) * sisi;
	} else if (corak == 3) {
		m = 1.0 - smoothstep(-0.05 - fwidth(y), -0.05 + fwidth(y), y);
	} else if (corak == 4) {
		vec2 q = vec2(lp.z, y + 0.10) / 0.20;
		vec2 f = abs(fract(q) - 0.5) - 0.25;
		float d = length(f);
		float w = fwidth(q.x);
		m = (1.0 - smoothstep(0.20 - w, 0.20 + w, d)) * smoothstep(0.05, 0.05 + w, d) * step(abs(y), 0.20) * sisi;
		m += pita(abs(y), 0.205, 0.225) * sisi;
	} else if (corak == 5) {
		float g = y + 0.10 + 0.09 * sin(lp.z * 3.1) + 0.03 * sin(lp.z * 7.3 + 1.0);
		m = (pita(g, -0.10, 0.0) + pita(g, 0.035, 0.06)) * sisi;
	} else if (corak == 6) {
		vec2 q = floor(vec2(lp.z, y) / 0.085);
		m = mod(q.x + q.y, 2.0) * step(abs(y), 0.085) * sisi;
	}
	ALBEDO = mix(warna, warna2, clamp(m, 0.0, 1.0)) * COLOR.rgb;
	METALLIC = 0.12;
	SPECULAR = 0.6;
	ROUGHNESS = mix(0.24, 0.40, bening);
	CLEARCOAT = bening;
	CLEARCOAT_ROUGHNESS = 0.04;
}
