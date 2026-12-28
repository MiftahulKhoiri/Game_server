extends SceneTree
## Gabungkan tanah/air/lava (.bin dari tanah.py) + benda diam (luar.gd statik) -> assets/alam/peta/<peta>.res (MeshLibrary). MASUK=folder bin/peta
func _initialize() -> void:
	await process_frame
	var L: GDScript = load("res://games/the_last_dragon_2/scripts/visual/luar.gd")
	var dari := OS.get_environment("MASUK")
	for map_id: String in ["desa_awal", "perbatasan", "hutan_lebat", "gunung_batu"]:
		if OS.get_environment("PETA") != "" and not OS.get_environment("PETA").contains(map_id): continue
		var lib := MeshLibrary.new()
		var n := 0
		for f in DirAccess.get_files_at(dari):
			if not f.begins_with(map_id + "__"): continue
			var h := FileAccess.open(dari.path_join(f), FileAccess.READ); h.get_buffer(4)
			var nv := h.get_32(); var ni := h.get_32(); var x := h.get_buffer(nv * 72).to_float32_array(); var idx := h.get_buffer(ni * 4).to_int32_array()
			var v := PackedVector3Array(); var nr := PackedVector3Array(); var c := PackedColorArray(); var cair := not f.contains("tanah")
			for i in nv: v.append(Vector3(x[i * 18], x[i * 18 + 1], x[i * 18 + 2])); nr.append(Vector3(x[i * 18 + 3], x[i * 18 + 4], x[i * 18 + 5])); c.append(Color(x[i * 18 + 14], 0, 0))
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nr; a[Mesh.ARRAY_INDEX] = idx
			if cair: a[Mesh.ARRAY_COLOR] = c
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			if not cair:
				var ig := ImporterMesh.new(); ig.add_surface(Mesh.PRIMITIVE_TRIANGLES, a); ig.generate_lods(60.0, 25.0, []); m = ig.get_mesh()
			lib.create_item(n); lib.set_item_name(n, f.get_basename().split("__")[1]); lib.set_item_mesh(n, m); n += 1
		var st: Array = L.statik(map_id)
		var g: Dictionary = L.gabung(st)
		var seg := 0
		for k: Vector2i in g:
			var src: ArrayMesh = g[k]; var im := ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(0), [], {}, null, "", Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			im.generate_lods(60.0, 25.0, []); seg += im.get_surface_arrays(0)[Mesh.ARRAY_INDEX].size() / 3
			lib.create_item(n); lib.set_item_name(n, "statik_%d_%d" % [k.x, k.y]); lib.set_item_mesh(n, im.get_mesh()); n += 1
		lib.set_meta("sidik", L.sidik(map_id)); lib.set_meta("benda", st.size())
		ResourceSaver.save(lib, "res://games/the_last_dragon_2/assets/alam/peta/%s.res" % map_id, ResourceSaver.FLAG_COMPRESS)
		print("PANGGANG ", map_id, " mesh ", n, " benda diam ", st.size(), " segitiga ", seg)
	quit()
