shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Bahan padat bersama (batu, kayu, jerami, besi, kain, kulit pohon): satu bahan untuk semua benda dunia.
// UV2.x = lapis larik (Bahan.LAPIS), UV2.y = nyala: 0 tidak, 1 jendela/lampu yang menyala menurut `malam`, 2 selalu menyala (bara, kristal).
// COLOR.rgb = rona x AO (0,5 = apa adanya), COLOR.a = lumut di sisi atas.
uniform sampler2DArray warna_l : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_l : filter_linear_mipmap, repeat_enable;
uniform float malam : hint_range(0.0, 1.0) = 0.0;
uniform float basah : hint_range(0.0, 1.0) = 0.0;
uniform vec3 nyala : source_color = vec3(1.0, 0.62, 0.25);
uniform float jarak_pahlawan = 0.0;   // > 0: bagian antara kamera dan pahlawan memudar (pola titik)
varying float lapis;
varying float api;
uniform vec3 langit_kaca : source_color = vec3(0.55, 0.66, 0.76);
uniform vec3 pijar_bawah = vec3(0.0);   // gunung berapi: cahaya lava dari bawah
varying float atas;
varying float ty;

void vertex() {
	lapis = UV2.x;
	api = UV2.y;
	ty = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	atas = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
}

float titik(vec2 p) {
	return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715))));
}

void fragment() {
	if (jarak_pahlawan > 0.0 && PROJECTION_MATRIX[3][3] < 0.5) {
		float d = -VERTEX.z;
		float r = length(VERTEX.xy) / max(d, 0.05);
		float buka = (1.0 - smoothstep(jarak_pahlawan - 1.1, jarak_pahlawan - 0.5, d)) * (1.0 - smoothstep(0.20, 0.42, r));
		buka = max(buka, 1.0 - smoothstep(1.5, 2.3, d));      // dinding tenda/rumah yang menempel kamera
		if (buka > 0.97 || buka * 0.96 > titik(FRAGCOORD.xy)) {
			discard;
		}
	}
	float l = floor(lapis + 0.5);
	vec3 c = texture(warna_l, vec3(UV, l)).rgb;
	vec3 q = texture(rinci_l, vec3(UV, l)).rgb;
	vec3 rona = COLOR.rgb * 2.0;
	float lm = COLOR.a * smoothstep(0.35, 0.85, atas + (c.g - 0.15) * 0.8);
	c = mix(c * rona, vec3(0.055, 0.078, 0.022) * (0.55 + 3.0 * c.g) * min(rona.g, 1.0), lm);
	float nyl = max(api - 1.0, 0.0) + min(api, 1.0) * step(api, 1.5) * malam;
	ALBEDO = c * mix(1.0, 0.62, basah);
	NORMAL_MAP = vec3(q.rg, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = mix(mix(q.b, 1.0, lm), 0.35, basah * max(atas, 0.25));
	SPECULAR = 0.35;
	float urat = l == 22.0 ? 1.0 : 0.12 + 1.7 * smoothstep(0.10, 0.34, c.g / max(rona.g * 1.0, 0.05));
	EMISSION = (api > 1.5 ? nyala * COLOR.rgb * 3.2 * urat : nyala * (0.55 + 0.6 * q.g) * 1.5) * nyl;
	if (api > 0.5 && api < 1.5 && COLOR.b >= COLOR.r) {      // kaca jendela: pantulan langit dan awan, padam saat malam
		vec3 vd = normalize(VIEW);
		vec3 pr = (INV_VIEW_MATRIX * vec4(reflect(-vd, normalize(NORMAL)), 0.0)).xyz;
		float fk = 0.55 + 0.45 * pow(1.0 - clamp(dot(vd, NORMAL), 0.0, 1.0), 3.0);
		float aw = smoothstep(-0.25, 0.6, pr.y + 0.35 * sin(pr.x * 5.0 + ty * 2.3) * sin(pr.z * 4.0 + ty * 3.1));
		EMISSION += langit_kaca * mix(0.35, 1.0, aw) * fk * (1.0 - malam);
		ROUGHNESS = 0.12;
	}
	EMISSION += c * pijar_bawah * (1.0 - smoothstep(-0.35, 0.45, atas)) * exp(-max(ty, 0.0) * 1.1) * 1.1;
}
