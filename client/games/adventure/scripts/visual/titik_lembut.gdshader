shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled, blend_add;
// Titik bulat lembut menghadap kamera: debu melayang (pijar = 0) dan bara berpijar (pijar = 1). COLOR = warna x umur.
uniform float terang = 1.0;
uniform float pijar = 0.0;
varying float kedip;

void vertex() {
	vec4 c = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float s = length(MODEL_MATRIX[0].xyz);
	float id = float(INSTANCE_ID);
	kedip = mix(1.0, 0.55 + 0.45 * sin(TIME * (7.0 + fract(id * 0.77) * 9.0) + id * 3.1), pijar);
	kedip *= smoothstep(0.5, 1.8, -c.z);
	VERTEX = c.xyz + vec3((UV.x - 0.5) * s, (0.5 - UV.y) * s, 0.0) * 2.0 * abs(VERTEX.x);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float inti = 1.0 - smoothstep(0.10, 0.34, r);
	float halo = pow(max(1.0 - r, 0.0), 2.4);
	vec3 w = COLOR.rgb;
	ALBEDO = mix(w, mix(w * 1.1, vec3(1.0, 0.93, 0.70), inti * 0.7), pijar) * terang;
	ALPHA = COLOR.a * kedip * mix(halo, clamp(inti + halo * 0.45, 0.0, 1.0), pijar);
}
