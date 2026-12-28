shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Rumput/pakis rapat di sekitar kamera: satu MultiMesh tetap yang dibungkus mengikuti kamera; petak yang boleh ditumbuhi dibaca dari peta campuran.
uniform sampler2DArray gambar : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D s1 : filter_linear, repeat_disable;
uniform sampler2D s2 : filter_linear, repeat_disable;
uniform sampler2D tinggi_t : filter_nearest, repeat_disable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec2 ukuran = vec2(100.0, 74.0);
uniform float pinggir = 12.0;
uniform float sisi = 22.0;
uniform float angin = 1.0;
uniform float hutan = 0.0;       // 0 rumput padang, 1 pakis & semanggi lantai hutan
uniform vec3 rona_a = vec3(0.92, 1.0, 0.82);
uniform vec3 rona_b = vec3(1.20, 1.12, 0.86);
uniform float basah = 0.0;
varying float lapis;
varying vec3 rona;

float tg(vec2 uv) {
	vec2 q = texture(tinggi_t, uv).rg * 255.0;
	return (q.x * 256.0 + q.y) / 65535.0 * 16.0 - 2.0;
}

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 cam = CAMERA_POSITION_WORLD;
	vec2 dp = -INV_VIEW_MATRIX[2].xz;
	vec2 ps = cam.xz + dp / max(length(dp), 0.001) * sisi * 0.42;
	vec2 w = o.xz + floor((ps - o.xz) / sisi + 0.5) * sisi;
	vec2 uv = (w + pinggir) / ukuran;
	vec4 a = textureLod(s1, uv, 0.0);
	vec4 b = textureLod(s2, uv, 0.0);
	vec3 n = textureLod(derau, w * 0.045, 0.0).rgb;
	float ac = fract(sin(dot(floor(w * 7.0), vec2(12.9898, 78.233))) * 43758.5453);
	float ac2 = fract(ac * 91.7);
	float kosong = max(max(a.r * 1.25, a.b * 0.95), a.a);
	float k;
	if (hutan < 0.5) {
		k = (1.0 - smoothstep(0.18, 0.52, kosong + ac * 0.2)) * (1.0 - smoothstep(0.25, 0.75, a.g)) * (1.0 - step(0.4, b.a)) * (0.55 + 0.75 * smoothstep(0.25, 0.7, n.r));
	} else {
		k = (1.0 - smoothstep(0.12, 0.35, kosong)) * smoothstep(0.12, 0.45, a.g) * step(ac, 0.35 + n.g * 0.8);
	}
	k *= b.r * 0.35 + 0.65;
	float d = distance(w, cam.xz);
	k *= 1.0 - smoothstep(sisi * 0.62, sisi * 0.88, d);
	k *= smoothstep(0.7, 1.6, d);
	vec3 v = mat3(MODEL_MATRIX) * VERTEX;
	float hy = v.y;
	lapis = UV2.x;
	if (lapis > 50.0) {
		v.y *= 0.75 + 0.7 * smoothstep(0.3, 0.7, n.b);
	} else if (hutan < 0.5) {
		if (ac2 > 0.955 && n.b > 0.42) {         // bunga berkelompok
			lapis = 13.0;
			vec2 q = n.g > 0.52 ? vec2(0.0, 0.0) : (n.g > 0.42 ? vec2(0.5, 0.0) : vec2(0.0, 0.5));
			UV = vec2((UV.x - 0.12) / 0.76, (UV.y - 0.547) / 0.453) * 0.5 + q;
			v.xz *= 0.55;
			v.y *= 1.15;
		} else {                   // rumput tinggi berbulir
			UV.y = (UV.y - 0.547) / 0.453 * 0.54;
			v.y *= 1.45;
		}
	} else if (ac2 > 0.62) {
		lapis = 13.0;
		UV = vec2(UV.x * 0.5, (UV.y - 0.42) / 0.58 * 0.5 + 0.5);
		v.xz *= 0.6;
		v.y *= 0.75;
	}
	v *= k * (0.8 + 0.45 * ac);
	float t = TIME;
	float g = COLOR.a * (0.6 + 0.5 * angin) * hy;
	v.x += (sin(t * 1.5 + w.x * 0.45 + w.y * 0.3) * 0.13 + sin(t * 4.1 + w.x * 2.0) * 0.04) * g;
	v.z += cos(t * 1.2 + w.y * 0.5) * 0.07 * g;
	VERTEX = vec3(w.x, tg(uv), w.y) + v;
	NORMAL = normalize(vec3(v.x * 0.6, 1.0, v.z * 0.6));
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
	rona = COLOR.rgb * 2.0 * mix(rona_a, rona_b, smoothstep(0.25, 0.75, textureLod(derau, w * 0.021, 0.0).r)) * (0.85 + 0.3 * ac) * mix(1.0, b.r, 0.7);
	if (k < 0.05) {
		VERTEX = vec3(0.0, -50.0, 0.0);
	}
}

void fragment() {
	vec4 c = vec4(0.36, 0.40, 0.30, 1.0);
	if (lapis < 50.0) {
		c = texture(gambar, vec3(UV, floor(lapis + 0.5)), -0.5);
		if (c.a < 0.35) {
			discard;
		}
	}
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec3 al = c.rgb * rona;
	al = mix(vec3(dot(al, vec3(0.35, 0.55, 0.10))), al, 0.72) * vec3(1.06, 0.96, 0.98);
	ALBEDO = al * mix(1.0, 0.72, basah);
	BACKLIGHT = c.rgb * 0.18;
	ROUGHNESS = 1.0;
}
