shader_type spatial;
render_mode depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
void fragment() { vec4 t = texture(tex, UV); ALBEDO = t.rgb; ALPHA = t.a; ROUGHNESS = 0.6; }
