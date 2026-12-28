extends SceneTree
## Lembar foto makhluk dalam cahaya game. ID="goblin,..." KLIP="idle:0.2,attack:0.45" SUDUT="35,90,215" MAP=hutan_lebat OUT=/tmp/x.png UK=360
const M := "res://games/the_last_dragon_2/scripts/visual/monster.gd"
func _initialize() -> void:
	var E := func(k: String, d: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else d
	var uk := int(E.call("UK", "360"))
	var Mo = load(M)
	var baris: Array = []
	for id: String in str(E.call("ID", "goblin")).split(","):
		var kol: Array = []
		for s: String in str(E.call("SUDUT", "35,90,215")).split(","):
			kol.append([id, float(s), "idle", 0.2])
		for k: String in str(E.call("KLIP", "attack:0.42")).split(",", false):
			kol.append([id, float(E.call("SK", "50")), k.split(":")[0], float(k.split(":")[1])])
		baris.append(kol)
	var lebar := 0
	for b: Array in baris: lebar = maxi(lebar, b.size())
	var hasil := Image.create(uk * lebar, uk * baris.size(), false, Image.FORMAT_RGB8)
	var vp := SubViewport.new()
	vp.size = Vector2i(uk, uk)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(E.call("LATAR", "4a5560"))
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color("b8c4d8")
	en.ambient_light_energy = float(E.call("AMB", "0.38"))
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = en
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_color = Color("ffe6c4")
	sun.light_energy = float(E.call("SURYA", "0.85"))
	sun.shadow_enabled = true
	vp.add_child(sun)
	var lt := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("4c4a3e")
	pm.material = gm
	lt.mesh = pm
	vp.add_child(lt)
	var cam := Camera3D.new()
	cam.fov = 30
	vp.add_child(cam)
	cam.current = true
	for i in 8: await process_frame
	for y in baris.size():
		for x in baris[y].size():
			var k: Array = baris[y][x]
			var n: Node3D = Mo.buat(k[0], str(E.call("MAP", "")))
			if n == null:
				print("TIDAK ADA ", k[0])
				continue
			vp.add_child(n)
			n.set_process(false)
			var bos: bool = n.bos
			var ap: AnimationPlayer = n._ap
			if ap.has_animation(k[2]):
				ap.stop()
				ap.play(k[2], 0.0)
				ap.speed_scale = 1.0
				ap.seek(ap.get_animation(k[2]).length * float(k[3]), true)
				ap.advance(0)
			var mt: Dictionary = Mo.meta(str(Mo._resep(k[0], str(E.call("MAP", ""))).jala))
			var s: float = n.besar
			var h: float = float(mt.tinggi) * s
			var R: float = maxf(h, maxf(float(mt.panjang), float(mt.lebar)) * s * 0.80)
			var a := deg_to_rad(float(k[1]))
			var bb := AABB()
			var pt := true
			for sk in n.find_children("*", "Skeleton3D", true, false):
				for bi in sk.get_bone_count():
					var gp: Vector3 = (sk.global_transform * sk.get_bone_global_pose(bi)).origin
					if sk.get_bone_name(bi) == "akar": continue
					bb = AABB(gp, Vector3.ZERO) if pt else bb.expand(gp)
					pt = false
			var pus := bb.get_center()
			var zm := float(E.call("ZOOM", "1"))
			var tj := pus + Vector3(0, h * float(E.call("NAIK", "0")), 0)
			if str(E.call("FOKUS", "")) != "":
				var sk0: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
				tj = (sk0.global_transform * sk0.get_bone_global_pose(sk0.find_bone(str(E.call("FOKUS", ""))))).origin + Vector3(sin(0.0), 0, 0.1 * h)
			cam.position = tj + Vector3(sin(a), 0.22, cos(a)) * R * 2.35 / zm
			cam.look_at(tj)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			hasil.blit_rect(im, Rect2i(0, 0, uk, uk), Vector2i(x * uk, y * uk))
			n.free()
	hasil.save_png(str(E.call("OUT", "/tmp/lembar.png")))
	quit()
