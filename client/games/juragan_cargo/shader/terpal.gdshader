shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
// Kain terpal truk: UV = (sepanjang bak, melintang dari tepi ke tepi) dalam meter. COLOR.r = teduh di lipatan.
uniform vec3 warna : source_color = vec3(0.1, 0.33, 0.58);
uniform vec3 warna2 : source_color = vec3(0.92, 0.88, 0.76);
uniform int motif = 0;          // 0 polos, 1 garis memanjang, 2 garis tegak, 3 wajik
uniform float basah = 0.0;
uniform vec2 ujung = vec2(0.0, 1.0);   // z depan dan belakang bak
uniform float buka = 1.0;              // < 1: kain baru ditarik sampai bagian ini, tepinya bergelombang
uniform bool tali = false;
varying float maju;

void vertex() {
	maju = (VERTEX.z - ujung.x) / max(ujung.y - ujung.x, 0.1);
	if (buka < 0.995 && !tali) {
		float d = max(buka - maju, 0.0) * (ujung.y - ujung.x);
		VERTEX.y += 0.30 * exp(-d * 2.6) * (0.75 + 0.25 * sin(TIME * 5.0 + VERTEX.x * 4.0));
	}
}

float pita(float x, float a, float b) {
	float w = fwidth(x) * 0.8 + 0.001;
	return smoothstep(a - w, a + w, x) * (1.0 - smoothstep(b - w, b + w, x));
}

void fragment() {
	if (buka < 0.999 && maju > buka) {
		discard;
	}
	vec2 u = UV;
	float m = 0.0;
	float ay = abs(u.y);
	if (motif == 1) {
		m = pita(ay, 0.55, 0.80) + pita(ay, 0.90, 0.96);
	} else if (motif == 2) {
		m = pita(fract(u.x / 0.9), 0.30, 0.62);
	} else if (motif == 3) {
		vec2 q = abs(fract(vec2(u.x, ay) / 0.42) - 0.5);
		float s = q.x + q.y;
		m = (1.0 - smoothstep(0.30, 0.33, s)) * smoothstep(0.13, 0.16, s) * step(0.42, ay) * step(ay, 1.26);
	}
	// anyaman halus dan sambungan kain tiap 1,5 m
	float anyam = 0.96 + 0.04 * sin(u.x * 420.0) * sin(u.y * 420.0);
	float jahit = pita(abs(fract(u.x / 1.5) - 0.5), 0.0, 0.008);
	float noda = 0.93 + 0.07 * sin(u.x * 3.1 + sin(u.y * 2.3) * 1.7) * sin(u.y * 4.7 + 1.0);
	ALBEDO = mix(warna, warna2, clamp(m, 0.0, 1.0)) * anyam * noda * (1.0 - 0.28 * jahit) * COLOR.r;
	if (!FRONT_FACING) {
		ALBEDO *= 0.42;
	}
	if (tali) {
		ALBEDO = pow(COLOR.rgb, vec3(2.2));
	}
	ROUGHNESS = mix(0.74, 0.35, basah);
	SPECULAR = 0.35;
}
