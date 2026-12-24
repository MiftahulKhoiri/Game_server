shader_type spatial;
#define PANTUL
// Lantai: cahaya dari tekstur planar (xz), dengan pantulan panorama.
#include "res://games/adventure/assets/dalam/shader/dalam.gdshaderinc"
uniform sampler2DArray warna_l : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_l : filter_linear_mipmap, repeat_enable;
varying flat float lapis;
uniform sampler2D terang_l : filter_linear, repeat_disable;
uniform vec4 bidang = vec4(0.0, 0.0, 20.0, 20.0);
varying vec3 rona;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wt = normalize((MODEL_MATRIX * vec4(TANGENT, 0.0)).xyz);
	wb = normalize((MODEL_MATRIX * vec4(BINORMAL, 0.0)).xyz);
	larah = buka_okta(UV2);
	lapis = floor(COLOR.a * 255.0 / 8.0);
	rona = COLOR.rgb;
}

void fragment() {
	vec3 alb = texture(warna_l, vec3(UV, lapis)).rgb * rona;
	vec3 cah = texture(terang_l, (wpos.xz - bidang.xy) / bidang.zw).rgb;
	cah = cah * cah * 4.0;
	vec3 r = texture(rinci_l, vec3(UV, lapis)).rgb;
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wpos);
	ALBEDO = alb;
	EMISSION = cahayai(alb, r.xy, r.z, cah, normalize(larah), vw, TIME);
	ROUGHNESS = 1.0;
}
