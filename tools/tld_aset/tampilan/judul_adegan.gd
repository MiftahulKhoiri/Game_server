extends RefCounted
func run(tree, w, _snap):
	var V := "res://games/the_last_dragon_2/scripts/"
	var Atmo = load(V+"atmosphere.gd"); var WB = load(V+"world_build.gd"); var Mo = load(V+"models.gd"); var FX = load(V+"hero_fx.gd")
	load(V+"visual/mutu.gd").otomatis = false
	var S = tree.root.get_node("Session"); S.quality = 2; w._apply_quality()
	Atmo.event_override = "none"; Atmo.weather_override = 0; Atmo.rain = 0.0; Atmo.hour_override = 18.45
	w._load_map("desa_awal"); w._pos = Vector2(22.5, 27.0); w._yaw = PI; w._cam_yaw = 0.0; w._apply_transform()
	await tree.create_timer(1.0).timeout
	w.set_process(false)
	for c in w.get_children():
		if c is CanvasLayer: c.visible = false
	for c in w._npc_root.get_children(): c.visible = false
	for c in w.find_children("*","CanvasLayer",true,false): c.visible = false
	w._player.visible = false
	tree.root.scaling_3d_scale = 1.0; tree.root.mesh_lod_threshold = 0.3; tree.root.msaa_3d = Viewport.MSAA_4X
	RenderingServer.directional_shadow_atlas_set_size(4096, false); w._sun.directional_shadow_max_distance = 40.0
	Atmo.apply(w._env.environment, w._sun, w._atmo_base, "desa_awal"); WB.set_night(w._terrain, 0.75)
	w._env.environment.fog_density *= 0.6; w._env.environment.ambient_light_energy *= 1.1
	var g := Node3D.new(); w.add_child(g)
	var naga = Mo.create("aldragor"); naga.scale *= float(OS.get_environment("NS")) if OS.get_environment("NS") != "" else 1.7; naga.position = Vector3(23.7, 0.0, 15.6); naga.rotation.y = 0.12; g.add_child(naga)
	var ks = Mo.create("ksatria"); ks.position = Vector3(20.85, 0, 25.1); ks.rotation.y = PI - 0.35; g.add_child(ks)
	var am = Mo.create("ametis"); am.position = Vector3(19.85, 0, 24.3); am.rotation.y = 1.15; g.add_child(am)
	for r in [ks, am]:
		if r.has_method("set_pose"): r.set("siaga", true)
	for l in [[Vector3(23.0, 5.5, 11.0), Color("ff8a3a"), 7.0, 14.0], [Vector3(20.6, 2.4, 27.2), Color("fff2e4"), 1.5, 4.6], [Vector3(21.2, 7.2, 17.4), Color("c8a0ff"), 7.0, 6.0], [Vector3(25.6, 6.6, 20.0), Color("ffb070"), 5.0, 6.0], [Vector3(22.6, 3.2, 20.2), Color("ff9a60"), 2.0, 5.0], [Vector3(27.5, 4.0, 19.0), Color("8a5cff"), 5.0, 10.0], [Vector3(20.0, 1.7, 22.6), Color("ff9a50"), 2.2, 4.5]]:
		var o := OmniLight3D.new(); o.position = l[0]; o.light_color = l[1]; o.light_energy = l[2]; o.omni_range = l[3]; w.add_child(o)
	var P = load(V+"prolog_adegan.gd").new(); P._world = g
	for f in [Vector3(29, 2.2, 2), Vector3(17, 2.2, 2), Vector3(31.5, 2.0, 19.8), Vector3(13.0, 2.2, 19.8)]: P._fire(f)
	var em = Atmo.make_embers(Vector3(8, 3.0, 8), 260); em.position = Vector3(22, 2.5, 19); w.add_child(em); em.emitting = true
	var kn = w._terrain.find_child('Kunang', true, false)
	if kn: kn.visible = false
	var cam: Camera3D = w._camera; cam.fov = 44.0
	cam.look_at_from_position(Vector3(21.55, 0.85, 28.2), Vector3(22.15, 2.5, 17.0))
	load(V+"visual/luar.gd").fokus(0.0)
	if naga.has_method("play_roar"): naga.play_roar()
	await tree.create_timer(float(OS.get_environment("TU")) if OS.get_environment("TU") != "" else 1.1).timeout
	if OS.get_environment("API") != "":
		FX.fire_breath(w, Vector3(22.7, 4.6, 18.0), Vector3(20.5, 1.0, 22.5)); await tree.create_timer(0.35).timeout
	if OS.get_environment("KEPALA") != "":
		g.position = Vector3.ZERO; naga.position.y = 0.0
		var k := OS.get_environment("KEPALA").split_floats(","); cam.fov = 30.0
		cam.look_at_from_position(Vector3(k[0], k[1], k[2]), Vector3(k[3], k[4], k[5]))
		await tree.process_frame; await tree.process_frame
	await RenderingServer.frame_post_draw
	tree.root.get_texture().get_image().save_png(OS.get_environment("TLD_OUT")); print("RINFO ok"); P.free()
