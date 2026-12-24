extends SceneTree
## Tangkapan layar game SMP (alat pengembang, tidak ikut paket).
## FOTO_GAME=education_smp FOTO_ISLAND=pulau1 FOTO_VIEWS="x,z,yaw,pitch,dist;..." FOTO_OUT=/tmp/foto  -> /tmp/foto_0.png ...
## FOTO_SCRIPT=/path/skrip.gd: jalankan func run(tree, app, snap: Callable) milikmu sendiri.
const SaveManager := preload("res://core/save_manager.gd")

func snap(path: String) -> void:
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	print("RINFO %s draw=%d prim=%d mem=%dMB" % [path, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), OS.get_static_memory_usage() / 1048576])
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	await process_frame
	var g := OS.get_environment("FOTO_GAME") if OS.get_environment("FOTO_GAME") != "" else "education_smp"
	var out := OS.get_environment("FOTO_OUT") if OS.get_environment("FOTO_OUT") != "" else "/tmp/foto"
	for f in ["save.json", "save.json.bak"]:
		DirAccess.remove_absolute(SaveManager.dir_for(g) + "/" + f)
	change_scene_to_file("res://games/%s/main.tscn" % g)
	for i in 20:
		await process_frame
	var app = current_scene
	var sc := OS.get_environment("FOTO_SCRIPT")
	if sc != "":
		var s := GDScript.new()
		s.source_code = FileAccess.get_file_as_string(sc)
		s.reload()
		await s.new().run(self, app, snap)
		quit()
		return
	app.set_profile({"name": "Ana", "grade": 6 if g == "education_sd" else 9, "hero": "perempuan", "outfit": "warna_biru"})
	app.close_modal()
	app.foes_calm = 9999.0
	if OS.get_environment("FOTO_GFX") != "":
		app.p.settings.gfx = OS.get_environment("FOTO_GFX")
	var isl := OS.get_environment("FOTO_ISLAND")
	app.arrive(isl if isl != "" else "pulau1")
	for i in 20:
		await physics_frame
	var n := 0
	for v in OS.get_environment("FOTO_VIEWS").split(";", false):
		var a := v.split_floats(",")
		var w = app.world
		w.player.place(Vector3(a[0], w.ground_y(a[0], a[1]) + 0.3, a[1]), deg_to_rad(a[2]))
		if a.size() > 3: w.player.pitch = deg_to_rad(a[3])
		if a.size() > 4: w.player.distance = a[4]
		for i in 30:
			await physics_frame
		await snap("%s_%d.png" % [out, n])
		n += 1
	quit()
