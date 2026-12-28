shader_type spatial;
#define PANTUL
// Barang dari atlas Poly Haven; daun memakai alpha scissor.
#include "res://games/the_last_dragon_2/assets/dalam/shader/dalam.gdshaderinc"
uniform sampler2D warna_l : source_color, filter_linear_mipmap;
uniform sampler2D rinci_l : filter_linear_mipmap;

varying vec3 cah;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wt = normalize((MODEL_MATRIX * vec4(TANGENT, 0.0)).xyz);
	wb = normalize((MODEL_MATRIX * vec4(BINORMAL, 0.0)).xyz);
	larah = buka_okta(UV2);

	cah = COLOR.rgb * COLOR.rgb * 4.0;
}

void fragment() {
#ifdef PUDAR
	if (pudar(wpos, CAMERA_POSITION_WORLD, CAMERA_DIRECTION_WORLD, FRAGCOORD.xy)) discard;
#endif
	vec4 t = texture(warna_l, UV);
	vec3 alb = t.rgb;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	vec3 r = texture(rinci_l, UV).rgb;
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wpos);
	ALBEDO = alb;
	EMISSION = cahayai(alb, r.xy, r.z, cah, normalize(larah), vw, TIME);
	ROUGHNESS = 1.0;
}
