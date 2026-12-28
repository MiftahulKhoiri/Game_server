shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// Batu yang bisa dihancurkan (MultiMesh). COLOR = cahaya panggang (akar/2) di kaki dinding, INSTANCE_CUSTOM.xyz = arah cahaya.
uniform sampler2D warna_l : source_color, filter_linear_mipmap;
uniform sampler2D rinci_l : filter_linear_mipmap;
uniform vec3 rona : source_color = vec3(0.8, 0.8, 0.82);
varying vec3 cah; varying vec3 arah; varying vec3 wn; varying float ty;
void vertex() {
	cah = COLOR.rgb * COLOR.rgb * 4.0; arah = INSTANCE_CUSTOM.xyz * 2.0 - 1.0;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); ty = VERTEX.y;
}
void fragment() {
	vec3 a = texture(warna_l, UV).rgb; float g = dot(a, vec3(0.333)); a = mix(vec3(g), a, 0.45) * rona;
	vec3 r = texture(rinci_l, UV).rgb;
	float d = max(dot(normalize(wn), normalize(arah)), 0.0) * 1.15 + 0.32 + (r.x - 0.5) * 0.6;
	ALBEDO = a; ROUGHNESS = 1.0;
	EMISSION = a * cah * d * mix(0.45, 1.0, smoothstep(0.0, 0.3, ty)) + a * 0.01;
}
