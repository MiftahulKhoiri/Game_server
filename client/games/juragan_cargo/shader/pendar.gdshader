shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Pendar lampu jalan di malam hari: papan kecil menghadap kamera, satu gambar untuk semua lampu.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float inti = smoothstep(0.20, 0.0, d);
	float halo = pow(max(0.0, 1.0 - d), 2.6);
	ALBEDO = vec3(1.0, 0.76, 0.42);
	ALPHA = clamp(inti + halo * 0.55, 0.0, 1.0);
}
