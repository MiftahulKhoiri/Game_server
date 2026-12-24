extends SceneTree
## Alat pengembang (tidak ikut paket): memotret potret tokoh, tubuh penuh remaja, latar tiga bab, dan ikon game dari
## dunia 3D game sendiri -> client/games/education_smp/assets/inti/. Butuh layar:
##   xvfb-run -a -s "-screen 0 1600x900x24 +extension GLX" $GODOT --path client --rendering-driver opengl3 --audio-driver Dummy \
##     --resolution 1600x900 -s ../tools/gamepack/smp_gambar.gd -- [potret] [latar]
const Warga := preload("res://games/education_smp/scripts/dunia/warga.gd")
const OUT := "res://games/education_smp/assets/inti/"


func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args()
	if a.is_empty() or a.has("potret"):
		await _potret()
	if a.is_empty() or a.has("latar"):
		await _latar()
	quit()


func _potret() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://games/education_smp/data/tokoh.json"))
	var model := {"putra": 1, "putri": 1, "putri_kerudung": 1}
	for x in t.tokoh.values():
		model[str(x.model)] = 1
	for peta in t.tempat.values():
		for x in peta.values():
			if str(x.model) != "":
				model[str(x.model)] = 1
	var vp := SubViewport.new()
	vp.size = Vector2i(736, 928)
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0, 0, 0, 0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("cfe0ea")
	env.environment.ambient_light_energy = 0.75
	vp.add_child(env)
	for l in [[Vector3(-32, 28, 0), Color("fff0d8"), 1.15], [Vector3(-15, 200, 0), Color("8fd0ff"), 0.7]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_color = l[1]
		d.light_energy = l[2]
		vp.add_child(d)
	var k := Camera3D.new()
	k.fov = 26
	vp.add_child(k)
	for m in model:
		var w := Warga.new()
		vp.add_child(w)
		w.siapkan(m, PI + 0.32)
		w.dari_dekat(true)
		w.putar_sendiri = false
		w.selalu = true
		for i in 30:
			await process_frame
		var kep: Vector3 = w.tulang_di("head")
		k.position = kep + Vector3(0, 0.0, 1.38)
		k.look_at(kep + Vector3(0, -0.07, 0))
		await _jepret(vp, "potret/%s.png" % m, Vector2i(230, 290))
		if m in ["putra", "putri", "putri_kerudung"]:
			k.position = Vector3(0, w.tinggi * 0.52, 3.75)
			k.look_at(Vector3(0, w.tinggi * 0.5, 0))
			await _jepret(vp, "potret/%s_penuh.png" % m, Vector2i(368, 464))
		w.free()
	vp.queue_free()


func _jepret(vp: SubViewport, nama: String, uk: Vector2i) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var g := vp.get_texture().get_image()
	if nama.ends_with("_penuh.png"):      # potong pas badan
		g = g.get_region(g.get_used_rect().grow(6).intersection(Rect2i(Vector2i.ZERO, g.get_size())))
		uk = Vector2i(int(uk.y * float(g.get_width()) / g.get_height()), uk.y)
	g.resize(uk.x, uk.y, Image.INTERPOLATE_LANCZOS)
	g.save_png(OUT + nama)


func _latar() -> void:
	# [peta, tempat, jam, putar pandangan (derajat dari hadap tempat), geser ke depan, tinggi titik pandang]
	var set := OS.get_environment("LATAR")
	var daftar: Array = JSON.parse_string(set) if set != "" else [["desa", "sawah", 9.0, 0, 0, 1.6], ["pantai", "dermaga", 16.0, 48, 0, 1.6], ["kota", "taman", 9.5, 0, 0, 2.6]]
	for x in daftar:
		var d = load("res://games/education_smp/scripts/dunia/dunia_main.gd").new()
		root.add_child(d)
		d.bangun(x[0], {"hero": "putra", "mutu": 2, "jam": x[2], "sepeda": true})
		for i in 5:
			await process_frame
		var b := Basis(Vector3.UP, d.pemain.hadap())
		d.pindah(x[1])
		for i in 5:
			await process_frame
		b = Basis(Vector3.UP, d._tempat[x[1]].hadap + deg_to_rad(float(x[3])))
		var p: Vector3 = d.pos_tempat(x[1]) + b * Vector3(0, 0, -float(x[4]))
		var maju := b * Vector3(0, 0, -1)
		for t in d._tokoh.keys():
			d.buang_tokoh(t)
		for t in [["raka", 1.9, 0.5, "lambai"], ["naya", 0.2, -0.2, ""], ["bima", 3.1, -0.3, "tunjuk"]]:
			var q: Vector3 = p + b * Vector3(t[1], 0, t[2])
			d.tambah_tokoh("x_" + t[0], {"nama": "", "model": t[0], "pos": q, "arah": rad_to_deg(atan2(-maju.x, -maju.z))})
			d._tokoh["x_" + t[0]].node.lihat = null
		d.pemain.taruh(p + b * Vector3(1.05, 0, 0.1), atan2(-maju.x, -maju.z))
		var kam := Camera3D.new()
		kam.fov = 50
		kam.far = 1500
		root.add_child(kam)
		for i in 20:
			await process_frame
		for t in ["raka", "bima"]:
			d.gerak_tokoh("x_" + t, "lambai" if t == "raka" else "tunjuk", 9.0)
		d.penanda.visible = false
		for l in d.find_children("*", "Label3D", true, false):
			l.visible = false
		p.y = d.posisi_pemain().y
		kam.position = p + b * Vector3(-0.7, 2.0, 5.0)
		kam.look_at(p + b * Vector3(-0.9, float(x[5]), -6))
		kam.make_current()
		for i in 25:
			await process_frame
		await RenderingServer.frame_post_draw
		var g := root.get_texture().get_image()
		g.resize(1600, 900, Image.INTERPOLATE_LANCZOS)
		g.save_jpg(ProjectSettings.globalize_path(OUT + (x[6] if x.size() > 6 else "latar_%s.jpg" % x[0])), 0.88)
		kam.queue_free()
		d.queue_free()
		await process_frame
