shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Satu bahan untuk semua bangunan, benda, dan bagian kendaraan: draw call jauh lebih sedikit.
// UV = koordinat tekstur, UV2.x = lapisan tekstur (atau 100+n = lampu ke-n), UV2.y = kasar (0..1; >=2 = jendela
// yang menyala malam), COLOR.rgb = warna x AO, COLOR.a = 1 - logam.
uniform sampler2DArray tekstur : source_color, filter_linear_mipmap, repeat_enable;
uniform float malam = 0.0;
uniform float basah = 0.0;
uniform float lampu[6];
uniform vec3 lampu_warna[6] : source_color;
uniform vec3 cat : source_color = vec3(0.8);   // lapisan 90: cat kendaraan lalu lintas
varying flat vec2 kode;

void vertex() {
	kode = UV2;
}

void fragment() {
	float lap = kode.x;
	vec3 c = COLOR.rgb;
	float kasar = kode.y;
	float logam = 1.0 - COLOR.a;
	if (lap > 99.5) {
		int i = clamp(int(lap - 99.5), 0, 5);
		EMISSION = lampu_warna[i] * lampu[i];
		c *= 0.5;                // lampu mati tampak redup
		kasar = 0.12;
		logam = 0.0;
	} else if (lap > 89.5) {
		c *= cat;
	} else if (lap > 79.5) {
		c *= texture(tekstur, vec3(UV, 0.0)).rgb;      // lapisan 0 = atlas rambu
	} else if (lap > 0.5) {
		c *= texture(tekstur, vec3(UV, lap)).rgb;
		float seng = step(abs(lap - 6.0), 0.5);
		c *= 1.0 + 0.30 * step(lap, 1.5) + 0.85 * seng + 0.12 * step(22.5, lap);      // plester dan seng lebih terang
		logam *= 1.0 - 0.6 * seng;
	}
	if (kasar > 1.5) {
		kasar = 0.12;
		EMISSION = vec3(1.0, 0.72, 0.38) * malam * 1.5;
	}
	ALBEDO = c * mix(1.0, 0.78, basah * step(0.5, lap) * step(lap, 50.0));
	ROUGHNESS = mix(kasar, kasar * 0.55, basah);
	METALLIC = logam;
	SPECULAR = 0.45;
}
