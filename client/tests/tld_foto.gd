extends SceneTree
## Foto The Last Dragon (alat pengembang, tidak ikut paket), memakai mesin lokal tanpa jaringan.
## TLD_MAP=desa_awal TLD_VIEWS="x,z,yaw;..." (petak, derajat) TLD_JAM=9.0 TLD_OUT=/tmp/tld  -> /tmp/tld_0.png ...
## TLD_HERO=ksatria TLD_SCRIPT=/path.gd: func run(tree, dunia, snap) milikmu sendiri.
const S := "res://games/the_last_dragon_2/scripts/lokal/"

func snap(path: String) -> void:
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	print("RINFO %s draw=%d prim=%d vmem=%dMB mem=%dMB" % [path, RenderingServer.get_rendering_info(1 + 1), RenderingServer.get_rendering_info(1), RenderingServer.get_rendering_info(5) / 1048576, OS.get_static_memory_usage() / 1048576])
	root.get_texture().get_image().save_png(path)

func _initialize() -> void:
	await process_frame
	var api = root.get_node("Api")
	api.base_url = "http://127.0.0.1:9"
	api.token = ""
	var sb = load(S + "sambung.gd").pastikan()
	var s: String = sb.buat_slot("tamu", "Foto")
	var p: Dictionary = sb.pemain_baru("Foto")
	var v := OS.get_environment("TLD_VIEWS").split(";", false)
	var a0 := v[0].split_floats(",") if v.size() > 0 else PackedFloat64Array([22, 22, 0])
	var m := OS.get_environment("TLD_MAP") if OS.get_environment("TLD_MAP") != "" else "desa_awal"
	p.state.merge({"map": m, "x": int(a0[0]), "y": int(a0[1]), "fx": a0[0], "fz": a0[1], "story": 9, "look": {"made": true}, "level": 40, "max_hp": 300, "hp": 300}, true)
	if OS.get_environment("TLD_HERO") != "": p.state.hero = OS.get_environment("TLD_HERO")
	print(sb.isi_slot(s, {"player": p, "battle": null, "waktu": null}, "baru"), sb.buka(s))
	root.get_node("Session").set("story_popups", false)
	change_scene_to_file("res://games/the_last_dragon_2/scenes/world3d.tscn")
	await create_timer(3.0).timeout
	var w = current_scene
	for n in w.find_children("*", "", true, false):
		if n is Button and n.text == "Lewati" and n.is_visible_in_tree(): n.pressed.emit()
	await create_timer(1.5).timeout
	var out := OS.get_environment("TLD_OUT") if OS.get_environment("TLD_OUT") != "" else "/tmp/tld"
	var sc := OS.get_environment("TLD_SCRIPT")
	if sc != "":
		var g := GDScript.new()
		g.source_code = FileAccess.get_file_as_string(sc)
		g.reload()
		await g.new().run(self, w, snap)
	else:
		await snap(out + "_0.png")
	quit()
