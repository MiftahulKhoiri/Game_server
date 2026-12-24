shader_type spatial;
// Tokoh utuh bertekstur sendiri (Ametis): warna asli, normal panggang, ORM = (pendar kristal, kasar, logam).
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D tex_a : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap;
uniform sampler2D tex_o : filter_linear_mipmap;
uniform vec3 pendar : source_color = vec3(0.62, 0.30, 1.0);
void fragment() {
	vec3 c = texture(tex_a, UV).rgb;
	vec3 o = texture(tex_o, UV).rgb;
	vec3 n = texture(tex_n, UV).xyz;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.9;
	vec3 nn = normalize(mat3(TANGENT, BINORMAL, NORMAL) * vec3(n.xy * 2.0 - 1.0, 1.0));
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, nn), 0.0)).xyz;
	float ck = smoothstep(-0.25, 0.10, rw.y) * (1.0 - 0.45 * smoothstep(0.15, 0.9, rw.y));
	ALBEDO = c * mix(1.0, mix(0.55, 1.28, ck), o.b * 0.8);
	METALLIC = o.b * 0.3;
	ROUGHNESS = o.g;
	SPECULAR = mix(0.38, 0.7, o.b);
	EMISSION = c * pendar * o.r * 0.55 * (0.8 + 0.2 * sin(TIME * 1.7));
}
