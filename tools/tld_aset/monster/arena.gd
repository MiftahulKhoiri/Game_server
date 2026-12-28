extends SceneTree
## Foto makhluk di arena pertarungan asli. IDS="goblin,goblin_penjaga" MAP=gua_goblin KLIP="attack:0.45,idle:0.3" OUT=... JARAK=1
const M := "res://games/the_last_dragon_2/scripts/visual/monster.gd"
const W := "res://games/the_last_dragon_2/scripts/world_build.gd"
func _initialize() -> void:
	var E := func(k: String, d: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else d
	await process_frame
	var Mo = load(M)
	var Wb = load(W)
	var peta := str(E.call("MAP", "gua_goblin"))
	var a := Node3D.new()
	root.add_child(a)
	var we := WorldEnvironment.new()
	we.environment = Wb.environment_for(peta)
	a.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = Wb.light_energy_for(peta) + 0.15
	sun.light_color = Wb.light_color_for(peta)
	sun.shadow_enabled = true
	a.add_child(sun)
	a.add_child(Wb.build_arena(peta))
	var ids := str(E.call("IDS", "goblin")).split(",")
	var kl := str(E.call("KLIP", "idle:0.2")).split(",")
	var lebar := float(E.call("LEBAR", "1.5"))
	for i in ids.size():
		var n: Node3D = Mo.buat(ids[i], peta)
		a.add_child(n)
		n.position = Vector3((i - (ids.size() - 1) * 0.5) * lebar, 0, float(E.call("Z", "0")))
		n.rotation_degrees.y = float(E.call("PUTAR", "0")) + (i - (ids.size() - 1) * 0.5) * -14.0
		n.set_process(false)
		var k := kl[i % kl.size()].split(":")
		n._ap.stop()
		n._ap.play(k[0], 0.0)
		n._ap.seek(n._ap.get_animation(k[0]).length * float(k[1]), true)
	var c := Camera3D.new()
	c.fov = 40
	a.add_child(c)
	c.current = true
	var j := float(E.call("JARAK", "4.2"))
	c.position = Vector3(0, 0.32 * j, j)
	c.look_at(Vector3(0, float(E.call("TINGGI", "0.55")), 0))
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(str(E.call("OUT", "/tmp/arena.jpg")), 0.9)
	quit()
