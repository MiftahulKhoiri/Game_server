extends RefCounted
## Foto layar pertarungan dan efek jurus The Last Dragon (alat pengembang, tidak ikut paket). Lewat tld_foto.gd dengan TLD_SCRIPT:
## TARUNG="musuh,peta,pahlawan,siapa,kejadian,detik[,taktik];..." mis. "aldragor,istana_kegelapan,ksatria,player,skill1,0.3"; TLD_OUT=/tmp/x
## Waktu diperlambat supaya efek sekejap tertangkap di mesin lambat.
func run(tree: SceneTree, _w: Node, snap: Callable) -> void:
	var ses = tree.root.get_node("Session")
	var atmo = load("res://games/the_last_dragon_2/scripts/atmosphere.gd")
	atmo.hour_override = 10.0
	atmo.weather_override = 0
	atmo.rain = 0.0
	tree.change_scene_to_packed(PackedScene.new()) if false else null
	_w.queue_free()
	var i := 0
	var lama := ""
	var s: Control = null
	for t in OS.get_environment("TARUNG").split(";", false):
		var a := t.split(",")
		if ",".join(a.slice(0, 3)) != lama:
			lama = ",".join(a.slice(0, 3))
			if s != null:
				s.queue_free()
			ses.player.state.map = a[1]
			ses.player.state.hero = a[2]
			ses.player.state.party = ["ametis", "pemanah"] if a[2] != "ametis" else ["ksatria"]
			ses.battle = {"enemy_id": a[0], "enemy_name": a[0].replace("_", " ").capitalize(), "enemy_hp": 640, "enemy_max_hp": 900, "enemy_next_ms": 60000, "enemy_interval_ms": 90000}
			s = load("res://games/the_last_dragon_2/scenes/battle.tscn").instantiate()
			tree.root.add_child(s)
			await tree.create_timer(1.5).timeout
			s._busy = true
			s._next_ask = 999999999
			ses.battle = {"enemy_name": a[0].replace("_", " ").capitalize(), "enemy_hp": 640, "enemy_max_hp": 900}
			var baris: Array[String] = ["%s muncul!" % ses.battle.enemy_name, "Kamu menyerang: 48 kerusakan."]
			s._lines = baris
			s._add_lines([] as Array[String])
			s._refresh()
		Engine.time_scale = 0.12
		if a.size() > 4 and a[4] != "":
			var e := {"who": a[3], "kind": a[4], "dmg": 128, "heal": 40 if a[4] in ["skill2", "potion"] else 0, "hero": "ametis"}
			if a.size() > 6: e.tactic = a[6]
			s._play_event(e)
		await tree.create_timer(float(a[5]) if a.size() > 5 else 0.3).timeout
		await RenderingServer.frame_post_draw
		tree.root.get_texture().get_image().save_png("%s_%d.png" % [OS.get_environment("TLD_OUT"), i])
		print("RINFO ", i)
		i += 1
		await tree.create_timer(0.5).timeout
		Engine.time_scale = 1.0
