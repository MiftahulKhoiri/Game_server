extends SceneTree
## Atlas pohon jauh (4x4, 512 px per sel) dari mesh dekat, tanpa cahaya. Keluar: assets/alam/pohon_jauh.webp + ukuran papan dicetak untuk luar.gd
const JENIS := ["ek_tua", "ek_tua_b", "ek_sedang", "rimbun", "birch", "birch_b", "cemara", "cemara_b", "pinus", "ek_muda", "cemara_muda", "semak", "semak_b"]
func _initialize() -> void:
	await process_frame
	var F = load("res://games/the_last_dragon_2/scripts/visual/flora.gd")
	var vp := SubViewport.new()
	vp.size = Vector2i(1024, 1024); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 1.0
	var we := WorldEnvironment.new(); we.environment = e; vp.add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam)
	var mi := MeshInstance3D.new(); mi.material_override = F.bahan().duplicate(); mi.material_override.set_shader_parameter("angin", -1.0); mi.material_override.set_shader_parameter("tembus", 0.0); vp.add_child(mi)
	var W := Image.create(2048, 2048, false, Image.FORMAT_RGBA8)
	var baris := []
	for i in JENIS.size():
		mi.mesh = F.mesh(JENIS[i]); var b: AABB = mi.mesh.get_aabb(); var h := b.end.y + 0.05; var lb := maxf(absf(b.position.x), absf(b.end.x)) * 2.0 + 0.1
		var s := maxf(h, lb); cam.size = s; cam.position = Vector3(0, s * 0.5 - 0.0, 30); cam.near = 0.1; cam.far = 80
		for k in 4: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8)
		im.fix_alpha_edges(); im.resize(512, 512, Image.INTERPOLATE_LANCZOS); W.blit_rect(im, Rect2i(0, 0, 512, 512), Vector2i((i % 4) * 512, (i / 4) * 512)); baris.append('"%s": %.2f' % [JENIS[i], s])
	W.fix_alpha_edges()
	W.save_webp(ProjectSettings.globalize_path("res://games/the_last_dragon_2/assets/alam/pohon_jauh.webp"), false)
	print("JAUH {", ", ".join(baris), "}")
	quit()
