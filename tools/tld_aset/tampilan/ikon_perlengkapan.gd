extends SceneTree
## Render ikon perlengkapan & kosmetik dari potongan 3D permainan (orang.gd/resep.gd) -> PNG transparan 512.
## xvfb-run godot --path client --rendering-driver opengl3 -s <berkas ini> ; KELUAR=/folder  HANYA=id,id (pilihan)
const V := "res://games/the_last_dragon_2/scripts/visual/"
const EQ := {"weapon": ["pedang_besi", "pedang_baja", "pedang_rune", "belati", "pedang_pendek", "pedang_panjang", "pedang_dua_tangan", "pedang_legenda", "kapak_tangan", "kapak_besar", "palu_perang", "tombak_besi", "tombak_naga", "tongkat_kayu", "tongkat_kristal", "busur_pendek", "busur_panjang", "pedang_naga_purba"],
	"offhand": ["perisai_kayu", "perisai_besi", "perisai_legenda"], "armor": ["baju_kulit", "zirah_besi", "zirah_berat", "zirah_legenda"], "helmet": ["helm_kulit", "helm_besi", "helm_baja", "helm_ksatria", "helm_legenda"],
	"boots": ["sepatu_biasa", "sepatu_petualang", "sepatu_kulit", "sepatu_besi", "sepatu_armor", "sepatu_legenda"]}
const LK := {"skin": ["skin_asli", "skin_merah", "skin_hijau", "skin_biru", "skin_salju", "skin_senja", "skin_emas", "skin_bayangan", "skin_naga"],
	"hair": ["rambut_pendek", "rambut_lurus", "rambut_panjang", "rambut_botak", "rambut_bergelombang", "rambut_ikal", "rambut_kepang", "rambut_kuncir", "rambut_jambul"],
	"clothes": ["baju_biasa", "baju_petualang", "jubah_petualang", "jubah_penyihir", "pakaian_bangsawan"], "pants": ["celana_kain", "celana_kulit", "celana_tempur"], "gloves": ["sarung_kulit", "sarung_besi", "sarung_naga"],
	"hat": ["topi_petualang", "tudung_kepala", "mahkota", "mahkota_naga"], "cape": ["jubah_merah", "jubah_biru", "jubah_bangsawan", "jubah_bintang"],
	"accessories": ["sabuk_kulit", "kalung_perak", "cincin_emas", "perisai_punggung", "ornamen_bahu", "kalung_permata", "sayap_malaikat", "sayap_naga"]}
const KAKI := ["sabaton", "sepatu", "sepatu_rendah", "sepatu_tinggi", "bot", "greave", "pelindung_kaki", "celana", "celana_bawah", "celana_luar"]
var vp: SubViewport
var cam: Camera3D

func _initialize() -> void:
	await process_frame
	var O = load(V + "orang.gd")
	var R = load(V + "resep.gd")
	vp = SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("aeb4c4"); e.ambient_light_energy = 0.75; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var sm := ProceduralSkyMaterial.new(); sm.sky_top_color = Color("6a7488"); sm.sky_horizon_color = Color("f0dcc0"); sm.ground_bottom_color = Color("2a2018"); sm.ground_horizon_color = Color("8a745a")
	var sk := Sky.new(); sk.sky_material = sm; e.sky = sk; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var we := WorldEnvironment.new(); we.environment = e; vp.add_child(we)
	for l: Array in [[-38, -35, "ffeacc", 1.7], [-15, 145, "9cc0ff", 1.4], [30, 60, "ffc890", 0.35]]:
		var d := DirectionalLight3D.new(); d.rotation = Vector3(deg_to_rad(l[0]), deg_to_rad(l[1]), 0); d.light_color = Color(l[2]); d.light_energy = l[3]; vp.add_child(d)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 0.01; vp.add_child(cam); cam.current = true
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://games/the_last_dragon_2/data/lokal/data.json"))
	for c: Dictionary in data.kosmetik: root.get_node("Session").cosmetics[str(c.id)] = c
	var hanya := OS.get_environment("HANYA").split(",", false)
	var dasar := {"made": true, "gender": "l"}
	for slot: String in EQ:
		for id: String in EQ[slot]:
			if not hanya.is_empty() and not hanya.has(id): continue
			var kls := "ksatria"
			if slot in ["weapon", "offhand"]: kls = "ksatria"
			var a: Dictionary = R.pahlawan(kls, 0, {slot: id}, {})
			var kosong: Dictionary = R.pahlawan(kls, 0, {}, {})
			var b: Array = a.busana
			if slot == "weapon": b = [b.filter(func(x): return x[0] not in ["perisai_layang", "perisai"] and R.W_SENJATA.has(x[0]))[-1]]
			elif slot == "offhand" or slot == "helmet": b = b.filter(func(x): return x[0] == id)
			elif slot == "boots": b = _beda(a.busana, kosong.busana)
			elif slot == "armor": b = b.filter(func(x): return x[0].begins_with("busana") or x[0].begins_with("zirah") or not kosong.busana.any(func(y): return y[0] == x[0]) or x[0] in ["sabuk"]).filter(func(x): return x[0] not in ["jubah", "sabaton", "sarung"] and not R.W_SENJATA.has(x[0]))
			a.busana = b
			await _foto(id, _jala(O, a), slot)
	for slot: String in LK:
		for id: String in LK[slot]:
			if not hanya.is_empty() and not hanya.has(id): continue
			var lk := dasar.duplicate(); lk[slot] = [id] if slot == "accessories" else id
			lk["tanpa_senjata"] = true
			var a: Dictionary = R.pahlawan("ksatria", 0, {}, lk)
			var kosong: Dictionary = R.pahlawan("ksatria", 0, {}, {"made": true, "gender": "l", "tanpa_senjata": true})
			if slot == "hair":
				var o: Node3D = O.rakit(a); vp.add_child(o)
				await _snap(id, AABB(Vector3(-0.17, 1.42, -0.16), Vector3(0.34, 0.42, 0.3)), 24.0, o); continue
			if id == "baju_biasa": a.busana = [["kemeja", "k_linen", Color("b0a48a")]]
			elif id == "celana_kain": a.busana = [["celana", "c_kain", Color("7a7466")]]
			elif slot != "skin": a.busana = _beda(a.busana, kosong.busana)
			else: a.busana = a.busana.filter(func(x): return x[0] not in ["sabaton", "sarung"])
			await _foto(id, _jala(O, a), slot)
	print("SELESAI"); quit()

func _beda(a: Array, k: Array) -> Array:
	return a.filter(func(x): return not k.any(func(y): return str(y) == str(x)))

func _jala(O, r: Dictionary) -> ArrayMesh:
	print("   ", r.busana.map(func(x): return x[0]))
	var t = O.Tumpukan.new(); O._tambah_busana(t, O.data(str(r.jk)), r, 0)
	var m := ArrayMesh.new(); O._permukaan(m, t, O.bahan_busana()); return m

func _foto(id: String, m: ArrayMesh, slot: String) -> void:
	if m.get_surface_count() == 0: print("KOSONG ", id); return
	var mi := MeshInstance3D.new(); mi.mesh = m; vp.add_child(mi)
	var bb := m.get_aabb(); mi.position = -bb.get_center(); var p := Node3D.new(); mi.reparent(p, false) if false else null
	vp.remove_child(mi); vp.add_child(p); p.add_child(mi)
	var yaw := 28.0
	if slot == "weapon" or slot == "offhand":
		# sumbu terpanjang tegak, lalu dimiringkan 40 derajat; sisi terlebar menghadap kamera
		var s := bb.size; var ur := [[s.x, Vector3.RIGHT], [s.y, Vector3.UP], [s.z, Vector3.BACK]]; ur.sort_custom(func(x, y): return x[0] > y[0])
		var y: Vector3 = ur[0][1]; var x: Vector3 = ur[1][1]; var z := x.cross(y)
		p.basis = Basis(x, y, z).inverse()
		if slot == "weapon":
			var atas := 0.0                                   # bilah ke atas: sisi yang lebih ringan titiknya di sisi atas
			for q in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: atas += signf((p.basis * (q - bb.get_center())).y)
			p.basis = Basis(Vector3.BACK, deg_to_rad(-42.0)) * Basis(Vector3.UP, deg_to_rad(18.0)) * p.basis
		else: p.basis = Basis(Vector3.UP, deg_to_rad(-22.0)) * p.basis
		yaw = 0.0
	_saring = slot
	if slot == "weapon":
		var tebal := 1.9 if id.begins_with("pedang") else 1.55
		p.basis = p.basis * Basis.from_scale(Vector3.ONE * tebal + _sumbu(bb.size) * (1.0 - tebal))
	await _snap(id, AABB(), yaw, p)

var _saring := ""

func _sumbu(s: Vector3) -> Vector3:
	return Vector3.RIGHT if s.x >= s.y and s.x >= s.z else (Vector3.UP if s.y >= s.z else Vector3.BACK)

func _pakai(q: Vector3, bb: AABB, id: String, w: Vector3) -> bool:
	var f := (q - bb.position) / bb.size
	match _saring:
		"gloves": return q.x > 0.0
		"armor", "clothes", "skin": return f.y > 0.46 and absf(f.x - 0.5) < 0.36
		"cape": return f.y > 0.25
		"weapon":
			if id.begins_with("tombak") or id.begins_with("tongkat"): return w.y > 0.12
			if id.begins_with("kapak") or id.begins_with("palu"): return w.y > -0.12
	if id == "ornamen_bahu": return q.x > 0.0
	return true

func _snap(id: String, kotak: AABB, yaw: float, n: Node3D) -> void:
	var a := deg_to_rad(yaw); var arah := Vector3(sin(a), 0.22 if yaw != 0.0 else 0.0, cos(a)).normalized()
	if kotak.has_volume():
		cam.size = 0.46; cam.position = kotak.get_center() + arah * 3.0; cam.look_at(kotak.get_center())
	else:
		cam.position = arah * 4.0; cam.look_at(Vector3.ZERO)
		var mi := n.get_child(0) as MeshInstance3D; var lo := Vector2.INF; var hi := -Vector2.INF
		for q in mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var w: Vector3 = cam.global_transform.affine_inverse() * (n.basis * (q + mi.position))
			if not _pakai(q, mi.mesh.get_aabb(), id, w): continue
			lo = lo.min(Vector2(w.x, w.y)); hi = hi.max(Vector2(w.x, w.y))
		var c := (lo + hi) * 0.5; cam.position += cam.basis.x * c.x + cam.basis.y * c.y; cam.size = maxf(hi.x - lo.x, hi.y - lo.y) * 1.06
	cam.far = 12.0
	for k in 3: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("KELUAR") + "/" + id + ".png"); print("OK ", id)
	n.queue_free()
