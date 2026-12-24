shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment() { ALBEDO = COLOR.rgb * (1.25 + 0.12 * sin(TIME * 6.0 + UV.x * 5.0)); }
