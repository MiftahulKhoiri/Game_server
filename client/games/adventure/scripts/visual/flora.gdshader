shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// Tumbuhan: kulit batang (lapis 0..2) dan kartu daun beralfa (lapis 3+), larik flora.webp. COLOR.rgb = rona x AO (0,5 = apa adanya), COLOR.a = goyangan.
uniform sampler2DArray gambar : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_l : filter_linear_mipmap, repeat_enable;
uniform float angin = 1.0;
uniform float basah = 0.0;
uniform float tembus = 0.35;
uniform float lembar = 1.0;             // 0 untuk rumput (kartu berdiri)
uniform float batas = 0.0;              // > 0: mengecil lalu hilang di jarak ini (rumput, pakis)
uniform float jarak_pahlawan = 0.0;     // > 0: bagian antara kamera dan pahlawan memudar
varying float lapis;
varying float jauh;
varying vec3 rona2;

void vertex() {
	lapis = UV2.x;
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	jauh = distance(o, CAMERA_POSITION_WORLD);
	if (batas > 0.0) {
		VERTEX *= 1.0 - smoothstep(batas * 0.72, batas, jauh);
	}
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME;
	float g = COLOR.a * (0.5 + 0.5 * angin);
	float besar = clamp(VERTEX.y * 0.35, 0.35, 1.4);
	vec3 ge = vec3(sin(t * 1.1 + o.x * 0.35 + o.z * 0.2) * 0.075 * besar + sin(t * 3.1 + w.z * 1.7 + w.y * 1.3) * 0.028, sin(t * 2.7 + w.x * 2.1) * 0.014, cos(t * 0.9 + o.z * 0.3) * 0.05 * besar + sin(t * 3.7 + w.x * 1.9) * 0.022) * g;
	VERTEX += (vec4(ge, 0.0) * MODEL_MATRIX).xyz / max(dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), 0.01);
	float r = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453);
	rona2 = COLOR.rgb * 2.0 * mix(vec3(0.86, 0.92, 0.86), vec3(1.14, 1.05, 0.95), r);
}

float titik(vec2 p) {
	return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715))));
}

void fragment() {
	if (jarak_pahlawan > 0.0) {
		float d = -VERTEX.z;
		float r = length(VERTEX.xy) / max(d, 0.05);
		float dn = step(2.5, lapis);   // daun disingkirkan lebih luas daripada batang
		float buka = (1.0 - smoothstep(jarak_pahlawan - 0.8, jarak_pahlawan - 0.35, d)) * (1.0 - smoothstep(mix(0.24, 0.80, dn), mix(0.40, 0.98, dn), r));
		buka = max(buka, 1.0 - smoothstep(mix(0.6, 2.2, dn), mix(1.3, 3.0, dn), d));
		if (buka * 0.97 > titik(FRAGCOORD.xy)) {
			discard;
		}
	}
	float l = floor(lapis + 0.5);
	vec4 c = texture(gambar, vec3(UV, l), l > 2.5 ? -0.8 : -0.3);
	if (l > 2.5) {
		// kartu yang dilihat hampir dari sisinya dihilangkan supaya tidak tampak sebagai lembaran
		float miring = abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), normalize(VERTEX)));
		float ambang = mix(0.42, 0.22, clamp(jauh * 0.035, 0.0, 1.0)) + (1.0 - smoothstep(0.10, 0.34, miring)) * lembar;
		if (c.a < ambang) {
			discard;
		}
		vec3 n = NORMAL;
		if (!FRONT_FACING) { n = -n; }                 // normal tajuk dipakai apa adanya di kedua sisi
		NORMAL = n;
		BACKLIGHT = c.rgb * tembus;
	} else {
		if (FRONT_FACING) {
			NORMAL_MAP = vec3(texture(rinci_l, vec3(UV, l + 16.0)).rg, 1.0);
		}
	}
	ALBEDO = c.rgb * rona2 * mix(1.0, 0.75, basah);
	ROUGHNESS = 0.95;
}
