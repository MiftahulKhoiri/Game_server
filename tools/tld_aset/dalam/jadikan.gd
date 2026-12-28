extends SceneTree
## /home/claude/kerja/bahan/dalam/keluar/<peta>.json + .bin (dasar.py) -> assets/dalam/peta/<peta>.scn. Pakai: PETA="ruang_takhta gua_goblin" godot --headless --path client -s <berkas ini>
const KE := "res://games/the_last_dragon_2/assets/dalam/peta/"

func _initialize() -> void:
	if OS.get_environment("PETA").begins_with("MESH"):
		_mesh("peti_mesh" if OS.get_environment("PETA") == "MESH_PETI" else "bongkah_mesh")
		quit()
		return
	for nama in OS.get_environment("PETA").split(" ", false):
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/home/claude/kerja/bahan/dalam/keluar/%s.json" % nama))
		var buf := FileAccess.get_file_as_bytes("/home/claude/kerja/bahan/dalam/keluar/%s.bin" % nama)
		var root := Node3D.new()
		root.name = nama
		var f := func(p: Array, w := 4) -> PackedByteArray: return buf.slice(int(p[0]), int(p[0]) + int(p[1]) * w)
		var no := 0
		for m: Dictionary in j.mesh:
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			var v: PackedFloat32Array = (f.call(m.v) as PackedByteArray).to_float32_array()
			var nr: PackedFloat32Array = (f.call(m.nr) as PackedByteArray).to_float32_array()
			var uv: PackedFloat32Array = (f.call(m.uv) as PackedByteArray).to_float32_array()
			var uv2: PackedFloat32Array = (f.call(m.uv2) as PackedByteArray).to_float32_array()
			var c: PackedFloat32Array = (f.call(m.c) as PackedByteArray).to_float32_array()
			var n := int(m.n)
			var pv := PackedVector3Array(); pv.resize(n)
			var pn := PackedVector3Array(); pn.resize(n)
			var pu := PackedVector2Array(); pu.resize(n)
			var pu2 := PackedVector2Array(); pu2.resize(n)
			var pc := PackedColorArray(); pc.resize(n)
			for i in n:
				pv[i] = Vector3(v[i * 3], v[i * 3 + 1], v[i * 3 + 2])
				pn[i] = Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2])
				pu[i] = Vector2(uv[i * 2], uv[i * 2 + 1])
				pu2[i] = Vector2(uv2[i * 2], uv2[i * 2 + 1])
				pc[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
			a[Mesh.ARRAY_VERTEX] = pv
			a[Mesh.ARRAY_NORMAL] = pn
			a[Mesh.ARRAY_TANGENT] = (f.call(m.t) as PackedByteArray).to_float32_array()
			a[Mesh.ARRAY_TEX_UV] = pu
			a[Mesh.ARRAY_TEX_UV2] = pu2
			a[Mesh.ARRAY_COLOR] = pc
			a[Mesh.ARRAY_INDEX] = (f.call(m.i) as PackedByteArray).to_int32_array()
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			var mi := MeshInstance3D.new()
			mi.name = "%s__%d" % [str(m.mat).replace("@", "_AT_"), no]
			no += 1
			mi.mesh = am
			root.add_child(mi)
			mi.owner = root
		for k in ["api", "halo", "lampu", "meta"]:
			root.set_meta(k, j[k])
		var ps := PackedScene.new()
		ps.pack(root)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(KE))
		print(nama, " simpan ", ResourceSaver.save(ps, KE + nama + ".scn", ResourceSaver.FLAG_COMPRESS), " potong ", no)
		root.free()
	quit()


## Mesh lepas (bongkah.py) -> assets/dalam/peta/<nama>.res
func _mesh(berkas: String) -> void:
	var d := "/home/claude/kerja/bahan/dalam/keluar/" + berkas
	var buf := FileAccess.get_file_as_bytes(d + ".bin")
	for m: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(d + ".json")):
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		var g := func(p: Array) -> PackedByteArray: return buf.slice(int(p[0]), int(p[0]) + int(p[1]) * 4)
		var v: PackedFloat32Array = (g.call(m.v) as PackedByteArray).to_float32_array()
		var nr: PackedFloat32Array = (g.call(m.nr) as PackedByteArray).to_float32_array()
		var uv: PackedFloat32Array = (g.call(m.uv) as PackedByteArray).to_float32_array()
		var pv := PackedVector3Array()
		var pn := PackedVector3Array()
		var pu := PackedVector2Array()
		for i in int(m.n):
			pv.append(Vector3(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]))
			pn.append(Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2]))
			pu.append(Vector2(uv[i * 2], uv[i * 2 + 1]))
		a[Mesh.ARRAY_VERTEX] = pv
		a[Mesh.ARRAY_NORMAL] = pn
		a[Mesh.ARRAY_TEX_UV] = pu
		a[Mesh.ARRAY_INDEX] = (g.call(m.i) as PackedByteArray).to_int32_array()
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		print(m.nama, " simpan ", ResourceSaver.save(am, KE + str(m.nama) + ".res", ResourceSaver.FLAG_COMPRESS))
