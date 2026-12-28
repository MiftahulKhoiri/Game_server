extends RefCounted
## Foto HUD, menu, dan layar The Last Dragon (alat pengembang, tidak ikut paket). Dipakai lewat tld_foto.gd:
##   TLD_SCRIPT=<jalur>/client/tests/tld_layar.gd TLD_OUT=/tmp/x TLD_LANGKAH="dunia,x,z,yaw,jam,hujan;menu;setelan;profil;jurnal,0;dialog,<npc>;
##   adegan,<shop|train|recruit|inventory|atribut|battle|login>;tempa;bank;peta,<id>;jurus,<nama>;gulir,<piksel>;tutup" -> /tmp/x_<n>.png
## TANPA_HUD=1 menyembunyikan HUD; MUTU=0..2 memilih mutu.
const D := "res://games/the_last_dragon_2/scenes/"

func run(tree: SceneTree, w: Node, snap: Callable) -> void:
	var atmo = load("res://games/the_last_dragon_2/scripts/atmosphere.gd")
	var ses = tree.root.get_node("Session")
	var out := OS.get_environment("TLD_OUT")
	atmo.event_override = "none"
	atmo.weather_override = 0
	atmo.hour_override = 10.0
	ses.cam_follow = false
	if OS.get_environment("MUTU") != "":
		ses.quality = int(OS.get_environment("MUTU"))
		w._apply_quality()
		w._load_map(w._map_id)
	if OS.get_environment("TANPA_HUD") != "":
		for c in w.get_children():
			if c is CanvasLayer:
				c.visible = false
	var i := 0
	for langkah in OS.get_environment("TLD_LANGKAH").split(";", false):
		var a := langkah.split(",")
		var foto := true
		match a[0]:
			"peta":
				w._load_map(a[1])
				w._spawn_roamers(a[1])
				w._refresh_hutan()
				foto = false
			"dunia":
				var f := langkah.substr(6).split_floats(",")
				if f.size() > 3: atmo.hour_override = f[3]
				var hj := f.size() > 4 and f[4] > 0
				atmo.weather_override = 1 if hj else 0
				atmo.rain = 1.0 if hj else 0.0
				w._pos = Vector2(f[0], f[1])
				for _k in 2:
					w._yaw = deg_to_rad(f[2])
					w._cam_yaw = deg_to_rad(f[2]) + PI
					if OS.get_environment("PITCH") != "": w._cam_pitch = float(OS.get_environment("PITCH"))
					w._cam_ready = false
					w._cam_clear_d = 99.0
					w._apply_transform()
					await tree.create_timer(0.8).timeout
			"menu": w._toggle_menu()
			"setelan":
				w._menu.open()
				w._menu._show_settings() if w._menu.has_method("_show_settings") else null
			"tekan":
				for n in tree.root.find_children("*", "Button", true, false):
					if n.is_visible_in_tree() and n.text.strip_edges().begins_with(a[1]):
						n.pressed.emit()
						break
			"profil": w._open_profile()
			"jurnal": w._jurnal.open(int(a[1]) if a.size() > 1 else 0)
			"tempa": w._tempa.open()
			"bank": w.open_ekonomi(a[1])
			"kreator": w.open_kreator()
			"toast":
				w._show_toast(a[1])
				await tree.create_timer(0.1).timeout
			"jurus":
				w.call(a[1])
				await tree.create_timer(float(a[2]) if a.size() > 2 else 0.25).timeout
			"gulir":
				for n in tree.root.find_children("*", "ScrollContainer", true, false):
					if n.is_visible_in_tree(): n.scroll_vertical = int(a[1])
			"dialog":
				ses.talk_npc = a[1]
				tree.change_scene_to_file(D + "dialog.tscn")
				await tree.create_timer(1.5).timeout
			"adegan":
				tree.change_scene_to_file(D + a[1] + ".tscn")
				await tree.create_timer(2.0).timeout
			"prolog":
				var pr = load("res://games/the_last_dragon_2/scripts/prolog_adegan.gd").new()
				var lp := CanvasLayer.new()
				lp.layer = 50
				tree.root.add_child(lp)
				lp.add_child(pr)
				for q in 4:
					pr._go(q)
					await tree.create_timer(2.2).timeout
					await snap.call("%s_%d.png" % [out, i])
					i += 1
				pr.queue_free()
				foto = false
			"kepala":
				var kp = load("res://games/the_last_dragon_2/scripts/%s.gd" % a[1])
				foto = kp != null
			"isi":  # ransel berisi untuk memotret tas/toko/tempa
				var inv: Array = []
				for id in ["ramuan", "ramuan_kekuatan", "roti", "sup_ayam", "daging_bakar", "taring_goblin", "koin_kuno", "permata_merah", "berlian", "kayu", "bongkah_batu", "serat", "pedang_legenda", "kapak_besar", "helm_ksatria", "zirah_berat"]:
					inv.append({"id": id, "qty": 7})
				ses.player.state.inventory = inv
				ses.player.state.gold = 5000
				ses.player.state.equipment = {"weapon": "pedang_legenda", "armor": "zirah_berat", "helmet": "helm_ksatria"}
				foto = false
			"tunggu":
				await tree.create_timer(float(a[1])).timeout
				foto = false
		if foto:
			await snap.call("%s_%d.png" % [out, i])
			i += 1
