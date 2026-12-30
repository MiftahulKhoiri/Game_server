shader_type spatial;
// Ban, pelek, bumper, lampu, bendera, dan corong klakson buatan sendiri (scripts/variasi.gd), satu bahan untuk semuanya.
// COLOR = warna; UV2 = (logam, kasar); UV.x: 0 biasa, 1 lampu yang ikut lampu depan, 2 lampu hias; UV.y = letak 0..1.
uniform float depan = 0.0;
uniform float gelap = 0.0;
uniform int gaya = 0;      // lampu hias: 0 tetap, 1 kedip pelan (2 detik sekali), 2 berjalan

void fragment() {
	vec3 w = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = w;
	METALLIC = UV2.x;
	ROUGHNESS = UV2.y;
	if (UV.x > 1.5) {      // perubahan selalu halus dan lambat (paling cepat 1 kali per detik), tidak pernah strobo
		float n = 1.0;
		if (gaya == 1) {
			n = 0.60 + 0.40 * sin(TIME * 3.14159);
		} else if (gaya == 2) {
			n = 0.45 + 0.55 * smoothstep(-0.4, 1.0, sin((UV.y * 2.0 - TIME * 0.5) * 6.28318));
		}
		EMISSION = w * n * mix(0.6, 0.95, gelap);
	} else if (UV.x > 0.5) {
		EMISSION = w * (0.12 + 1.35 * depan);
	}
}
