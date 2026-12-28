shader_type spatial;
// Semua bahan bangunan dalam (Texture2DArray). Cahaya per titik.
#include "res://games/the_last_dragon_2/assets/dalam/shader/dalam.gdshaderinc"
uniform sampler2DArray warna_l : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_l : filter_linear_mipmap, repeat_enable;
varying flat float lapis;
varying vec3 cah;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wt = normalize((MODEL_MATRIX * vec4(TANGENT, 0.0)).xyz);
	wb = normalize((MODEL_MATRIX * vec4(BINORMAL, 0.0)).xyz);
	larah = buka_okta(UV2);
	lapis = floor(COLOR.a * 255.0 / 8.0);
	cah = COLOR.rgb * COLOR.rgb * 4.0;
}

void fragment() {
#ifdef PUDAR
	if (pudar(wpos, CAMERA_POSITION_WORLD, CAMERA_DIRECTION_WORLD, FRAGCOORD.xy)) discard;
#endif
	vec3 alb = texture(warna_l, vec3(UV, lapis)).rgb;
	vec3 r = texture(rinci_l, vec3(UV, lapis)).rgb;
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wpos);
	ALBEDO = alb;
	EMISSION = cahayai(alb, r.xy, r.z, cah, normalize(larah), vw, TIME);
	ROUGHNESS = 1.0;
}
