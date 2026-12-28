shader_type spatial;
#define PANTUL
// Lantai: cahaya dari tekstur planar (xz), dengan pantulan panorama.
#include "res://games/the_last_dragon_2/assets/dalam/shader/dalam.gdshaderinc"
uniform sampler2DArray warna_l : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray rinci_l : filter_linear_mipmap, repeat_enable;
varying flat float lapis;
uniform sampler2D terang_l : filter_linear, repeat_disable;
uniform vec4 bidang = vec4(0.0, 0.0, 20.0, 20.0);
uniform sampler2D campur_l : filter_linear, repeat_disable;  // R basah, G jalan tanah, B kerikil
uniform float kuat_genang = 1.0;
uniform float lapis_kerikil = 9.0;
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
#ifdef CAMPUR
	vec3 m = texture(campur_l, (wpos.xz - bidang.xy) / bidang.zw).rgb;
	float hh = dot(alb, vec3(0.7));
	vec3 alb2 = texture(warna_l, vec3(UV * 0.62 + 0.3, lapis_kerikil)).rgb;
	float kb = smoothstep(0.35, 0.65, (1.0 - m.b) * 1.1 + (0.35 - hh) * 0.5 - m.g * 0.7);
	alb = mix(alb, alb2 * 0.92, kb);
	r = mix(r, texture(rinci_l, vec3(UV * 0.62 + 0.3, lapis_kerikil)).rgb, kb);
	alb = mix(alb, alb * vec3(1.22, 1.05, 0.86) + 0.012, m.g);
	float basah = smoothstep(0.12, 0.55, m.r);
	float genang = smoothstep(0.62, 0.86, m.r + (0.35 - hh) * 0.2 + 0.03);
	alb *= mix(mix(1.0, 0.55, basah), 0.22, genang);
	r.z = mix(mix(r.z, 0.26, basah), 0.04, genang);
	vec2 riak = vec2(sin(wpos.x * 9.0 + TIME * 1.3 + wpos.z * 4.0), cos(wpos.z * 8.0 - TIME * 1.1 + wpos.x * 3.0)) * 0.012 + 0.5;
	r.xy = mix(r.xy, riak, genang * 0.94);
#endif
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wpos);
	ALBEDO = alb;
#ifdef CAMPUR
	ALBEDO = mix(alb, vec3(0.085, 0.10, 0.11), genang);
#endif
	EMISSION = cahayai(alb, r.xy, r.z, cah, normalize(larah), vw, TIME);
#ifdef CAMPUR
	float kilat = pow(1.0 - max(vw.y, 0.0), 2.0);  // genangan memantulkan cahaya sekitar
	EMISSION += kuat_genang * genang * cah * (0.25 + 2.4 * kilat) * (0.75 + 0.35 * sin(wpos.x * 5.0 + sin(wpos.z * 3.0) + TIME * 0.8) * sin(wpos.z * 7.0 - TIME * 0.6)) * vec3(0.55, 0.60, 0.62) * terang;
#endif
	ROUGHNESS = 1.0;
}
