// Dasar shader dunia-dalam: cahaya panggang (COLOR.rgb = akar(cahaya/4), COLOR.a = lapis) + arah cahaya (UV2 oktahedron)
// + normal map + kilap + pantulan panorama. Cahaya nyata (matahari) ditambahkan Godot seperti biasa.
render_mode ambient_light_disabled, specular_disabled;
uniform sampler2D pano : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 kotak_a = vec3(0.0);
uniform vec3 kotak_b = vec3(20.0, 7.0, 20.0);
uniform vec3 pusat = vec3(10.0, 1.0, 10.0);
uniform float kilap = 1.0;       // kekuatan kilap cahaya panggang
uniform float pantul = 1.0;      // kekuatan pantulan panorama
uniform float terang = 1.0;
uniform float denyut = 1.0;      // denyut cahaya hangat
uniform vec3 dasar : source_color = vec3(0.0);  // cahaya paling redup supaya tidak ada hitam pekat
varying vec3 wpos;
varying vec3 larah;
varying vec3 wt;
varying vec3 wn;
varying vec3 wb;

vec3 buka_okta(vec2 e) {
	vec3 v = vec3(e.x, 1.0 - abs(e.x) - abs(e.y), e.y);
	if (v.y < 0.0) v.xz = (1.0 - abs(v.zx)) * vec2(v.x >= 0.0 ? 1.0 : -1.0, v.z >= 0.0 ? 1.0 : -1.0);
	return normalize(v);
}

float goyang_api(vec3 p, float t) {
	float f = p.x * 0.35 + p.z * 0.27;
	return 1.0 + 0.055 * sin(t * 7.3 + f) + 0.04 * sin(t * 11.9 + f * 2.3) + 0.03 * sin(t * 3.1 + f * 0.7);
}

// Dinding di antara kamera dan pahlawan memudar (titik-titik halus). Pahlawan selalu di tengah pandangan.
uniform float pudar_aktif = 0.0;
bool pudar(vec3 p, vec3 cam, vec3 maju, vec2 frag) {
	float jauh = (0.8 - cam.y) / min(maju.y, -0.05);
	vec3 q = p - cam;
	float s = dot(q, maju);
	float r = length(q - maju * s);
	float lubang = mix(0.25, 1.15, clamp(s / jauh, 0.0, 1.0));
	float k = (1.0 - smoothstep(lubang, lubang + 0.45, r)) * (1.0 - smoothstep(jauh - 1.1, jauh - 0.55, s)) * step(0.35, p.y);
	k = max(k, 1.0 - smoothstep(0.45, 0.95, length(q)));  // terlalu dekat kamera
	float b = fract(52.9829189 * fract(dot(frag, vec2(0.06711056, 0.00583715))));
	return k > 0.0 && k > b * 0.97;
}

vec3 baca_pano(vec3 p, vec3 r, float lod) {
	// pantulan dikoreksi terhadap kotak ruangan
	vec3 ir = 1.0 / (abs(r) + 1e-4) * sign(r + 1e-5);
	vec3 a = (kotak_a - p) * ir;
	vec3 b = (kotak_b - p) * ir;
	vec3 m = max(a, b);
	float d = max(min(min(m.x, m.y), m.z), 0.0);
	vec3 q = normalize(p + r * d - pusat);
	vec2 uv = vec2(0.5 + atan(q.x, -q.z) * 0.15915494, acos(clamp(q.y, -1.0, 1.0)) * 0.31830989);
	return textureLod(pano, uv, lod).rgb * 2.0;
}

vec3 cahayai(vec3 alb, vec2 nxy, float rough, vec3 cah, vec3 arah, vec3 view_w, float tm) {
	vec3 N0 = normalize(wn);
	vec2 k = nxy * 2.0 - 1.0;
	vec3 N = normalize(wt * k.x + wb * k.y + N0 * sqrt(max(0.05, 1.0 - dot(k, k))));
	float g = max(dot(N0, arah), 0.0);
	float d = max(dot(N, arah), 0.0);
	float sh = (d + 0.28) / (g + 0.28);
	float hangat = clamp((cah.r - cah.b) / (cah.r + 0.02), 0.0, 1.0);
	cah *= mix(1.0, goyang_api(wpos, tm), hangat * denyut);
	vec3 c = alb * (cah * sh + dasar);
	vec3 h = normalize(arah + view_w);
	float halus = 1.0 - rough;
	float sp = pow(max(dot(N, h), 0.0), mix(6.0, 90.0, halus * halus)) * halus * halus * 2.2 * kilap;
	c += cah * sp * mix(vec3(0.35), alb * 2.0 + 0.1, 0.5);
#if defined(PANTUL) && !defined(HEMAT)
	vec3 r = reflect(-view_w, N);
	float fr = 0.05 + 0.75 * pow(1.0 - max(dot(N, view_w), 0.0), 4.0);
	c += baca_pano(wpos, r, rough * 6.0) * mix(vec3(1.0), alb * 3.0, 0.35) * fr * halus * halus * pantul * 1.6;
#endif
	return c * terang;
}
