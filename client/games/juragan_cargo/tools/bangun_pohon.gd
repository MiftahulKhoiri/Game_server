extends SceneTree
## Potret pohon untuk versi jauh: tiap jenis dipotret dari samping -> assets/tekstur/pohon_jauh.png (8 kolom 256x512).
## Perlu tampilan/Xvfb. Setelahnya jalankan `python3 tools/tekstur.py ... jauh` (mengisi warna tepi) lalu impor ulang.

const D := "res://games/juragan_cargo/"
const Tumbuh := preload("res://games/juragan_cargo/tools/tumbuhan.gd")


func _initialize() -> void:
	var tb := Tumbuh.new()
	var hasil := Image.create(2048, 512, false, Image.FORMAT_RGBA8)
	var sh := Shader.new()
	sh.code = (load(D + "shader/daun.gdshader") as Shader).code.replace("render_mode ", "render_mode unshaded, ").replace("BACKLIGHT", "//")
	var mt := ShaderMaterial.new()
	mt.shader = sh
	mt.set_shader_parameter("gambar", load(D + "assets/tekstur/flora.png"))
	mt.set_shader_parameter("angin", 0.0)
	for j: String in Tumbuh.JAUH:
		var u: Array = Tumbuh.JAUH[j]
		var sv := SubViewport.new()
		sv.size = Vector2i(1024, 2048)
		sv.transparent_bg = true
		sv.own_world_3d = true
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		var mi := MeshInstance3D.new()
		mi.mesh = tb.bentuk(j)
		mi.material_override = mt
		sv.add_child(mi)
		var k := Camera3D.new()
		k.projection = Camera3D.PROJECTION_ORTHOGONAL
		k.keep_aspect = Camera3D.KEEP_HEIGHT
		k.size = u[2]
		k.position = Vector3(0.5 if j == "kelapa" else 0.0, u[2] * 0.5, 40)
		sv.add_child(k)
		k.current = true
		for i in 4:
			await process_frame
		RenderingServer.force_draw()
		var im := sv.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		# papan lebih lebar/sempit dari 1:2 -> potong/regang supaya mengisi petak
		var w := int(2048.0 * float(u[1]) / float(u[2]))
		if w > 1024:
			sv.size = Vector2i(w, 2048)
			for i in 3:
				await process_frame
			RenderingServer.force_draw()
			im = sv.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
		else:
			im = im.get_region(Rect2i((1024 - w) / 2, 0, w, 2048))
		im.resize(256, 512, Image.INTERPOLATE_LANCZOS)
		hasil.blit_rect(im, Rect2i(0, 0, 256, 512), Vector2i(int(u[0]) * 256, 0))
		sv.queue_free()
		print(j, " ", mi.mesh.get_faces().size() / 3)
	hasil.save_png(D + "assets/tekstur/pohon_jauh.png")
	quit()
