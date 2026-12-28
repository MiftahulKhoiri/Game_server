extends RefCounted
## Alat ukur kinerja The Last Dragon (alat pengembang, tidak ikut paket). Lewat tld_foto.gd dengan TLD_SCRIPT:
## MUTU="0,1,2" TITIK="peta,x,z,yaw,jam;..." RINCI=1 (sumbangan tiap kelompok) TEKSTUR=20 (tekstur terbesar) TLD_OUT= (foto, boleh kosong)
var tree: SceneTree
var w: Node

func _angka() -> Array:
	for i in 3: await tree.process_frame
	await RenderingServer.frame_post_draw
	var v := tree.root.get_viewport_rid()
	var o := []
	for jenis in [0, 1]:  # terlihat, bayangan
		for info in [1, 2]:  # segitiga, gambar
			o.append(RenderingServer.viewport_get_render_info(v, jenis, info))
	o.append(RenderingServer.viewport_get_render_info(v, 2, 2))  # kanvas
	return o

func run(t: SceneTree, dunia: Node, _snap: Callable) -> void:
	tree = t
	w = dunia
	var ses = t.root.get_node("Session")
	var atmo = load("res://games/the_last_dragon_2/scripts/atmosphere.gd")
	atmo.event_override = "none"
	atmo.weather_override = 0
	ses.cam_follow = false
	load("res://games/the_last_dragon_2/scripts/visual/mutu.gd").otomatis = false
	var n := 0
	for q in OS.get_environment("MUTU").split(",", false):
		ses.quality = int(q)
		w._apply_quality()
		var peta := ""
		for p in OS.get_environment("TITIK").split(";", false):
			var a := p.split(",")
			atmo.hour_override = float(a[4])
			atmo.rain = 0.0
			var ms := 0
			w._pos = Vector2(float(a[1]), float(a[2]))
			if a[0] != peta:
				peta = a[0]
				var t0 := Time.get_ticks_msec()
				w._load_map(peta)
				w._spawn_roamers(peta)
				w._refresh_hutan()
				ms = Time.get_ticks_msec() - t0
			w._pos = Vector2(float(a[1]), float(a[2]))
			w._yaw = deg_to_rad(float(a[3]))
			w._cam_yaw = w._yaw + PI
			w._cam_ready = false
			w._apply_transform()
			await t.create_timer(1.2).timeout
			w.set_process(false)
			var r: Array = await _angka()
			print("UKUR mutu=%s %s tri=%d+%d gambar=%d+%d hud=%d total_tri=%d total_gambar=%d tekstur=%dMB vram=%dMB muat=%dms" % [q, p, r[0], r[2], r[1], r[3], r[4], r[0] + r[2], r[1] + r[3], RenderingServer.get_rendering_info(3) / 1048576, RenderingServer.get_rendering_info(5) / 1048576, ms])
			if OS.get_environment("TLD_OUT") != "":
				t.root.get_texture().get_image().save_png("%s_%s_%d.png" % [OS.get_environment("TLD_OUT"), q, n])
			n += 1
			if OS.get_environment("RINCI") != "":
				await _rinci(r)
			w.set_process(true)

func _rinci(r: Array) -> void:
	var kel := []
	for akar in [w._terrain, w._npc_root, w]:
		var per := {}
		for c in akar.get_children():
			if not (c is Node3D) or not c.visible or c == w._terrain or c == w._npc_root or c is Camera3D: continue
			var k := str(c.name).rstrip("0123456789").trim_prefix("@")
			if not per.has(k): per[k] = []
			per[k].append(c)
		for k in per: kel.append([akar.name, k, per[k]])
	var hasil := []
	for k in kel:
		for c in k[2]: c.visible = false
		var s: Array = await _angka()
		for c in k[2]: c.visible = true
		hasil.append([r[1] + r[3] - s[1] - s[3], "%s/%s x%d: gambar %d+%d tri %d+%d" % [k[0], k[1], k[2].size(), r[1] - s[1], r[3] - s[3], r[0] - s[0], r[2] - s[2]]])
	hasil.sort_custom(func(x, y): return x[0] > y[0])
	for h in hasil.slice(0, 16): print("   ", h[1])
