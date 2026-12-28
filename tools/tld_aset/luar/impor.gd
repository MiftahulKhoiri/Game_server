extends SceneTree
## .bin (bentuk.py) -> .res ArrayMesh mampat. Lingkungan: MASUK=folder, KELUAR=res://...
func _initialize() -> void:
	var dari := OS.get_environment("MASUK")
	var ke := OS.get_environment("KELUAR")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ke))
	for f in DirAccess.get_files_at(dari):
		if not f.ends_with(".bin"): continue
		var h := FileAccess.open(dari.path_join(f), FileAccess.READ)
		h.get_buffer(4)
		var n := h.get_32()
		var ni := h.get_32()
		var x := h.get_buffer(n * 72).to_float32_array()
		var idx := h.get_buffer(ni * 4).to_int32_array()
		var v := PackedVector3Array(); var nr := PackedVector3Array(); var t := PackedFloat32Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var c := PackedColorArray()
		for i in n:
			var o := i * 18
			v.append(Vector3(x[o], x[o + 1], x[o + 2])); nr.append(Vector3(x[o + 3], x[o + 4], x[o + 5]))
			t.append_array([x[o + 6], x[o + 7], x[o + 8], x[o + 9]]); u.append(Vector2(x[o + 10], x[o + 11])); u2.append(Vector2(x[o + 12], x[o + 13]))
			c.append(Color(x[o + 14], x[o + 15], x[o + 16], x[o + 17]))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nr; a[Mesh.ARRAY_TANGENT] = t; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = u2; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		if OS.get_environment("LOD") != "" and ni > 900:
			var im := ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			im.generate_lods(60.0, 25.0, [])
			m = im.get_mesh()
			print(f, " ", ni / 3, " lod ", range(im.get_surface_lod_count(0)).map(func(k): return im.get_surface_lod_indices(0, k).size() / 3))
		else:
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		ResourceSaver.save(m, ke.path_join(f.get_basename() + ".res"), ResourceSaver.FLAG_COMPRESS)
	print("impor selesai ", ke)
	quit()
