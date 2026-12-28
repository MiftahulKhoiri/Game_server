extends SceneTree
## Uji dunia-dalam 3.0.0: tiap peta/ruangan/arena termuat, sesuai petak maps.gd, benda hidup dan anggaran.
var gagal := 0

func cek(ok: bool, t: String) -> void:
	print(("  ok   " if ok else "  GAGAL ") + t)
	if not ok:
		gagal += 1

func _initialize() -> void:
	await process_frame
	var D = load("res://games/the_last_dragon_2/scripts/visual/dalam.gd")
	var WB = load("res://games/the_last_dragon_2/scripts/world_build.gd")
	var Maps = load("res://games/the_last_dragon_2/scripts/maps.gd")
	var S = root.get_node("Session")
	for m: String in [Maps.GUA_GOBLIN, Maps.GUA, Maps.ISTANA, Maps.TAKHTA] + Maps.INTERIORS:
		cek(D.ada(m), "peta %s ada" % m)
		var t: Node3D = WB.build(m)
		cek(t.name == "Medan" and t.has_meta("breakables"), "%s dibangun lewat WorldBuild" % m)
		# Lantai menutup semua petak yang bisa dilewati (sinar turun ke segitiga bahan "lantai").
		var tri := PackedVector3Array()
		var semua := 0
		for mi: MeshInstance3D in t.find_children("*", "MeshInstance3D", true, false):
			var f := mi.mesh.get_faces()
			semua += f.size() / 3
			if str(mi.name).begins_with("lantai"):
				tri.append_array(f)
		var lubang := 0
		var rows: Array[String] = Maps.rows(m)
		for z in rows.size():
			for x in rows[z].length():
				var ch := rows[z][x]
				var lantai: bool = (ch in "=xRSFLPQ") if Maps.is_interior(m) else (Maps.WALKABLE.contains(ch) and ch != "B")
				if lantai and not _tertutup(tri, Vector2(x + 0.473, z + 0.611)):
					lubang += 1
		cek(lubang == 0, "%s: lantai utuh di semua petak (%d berlubang)" % [m, lubang])
		cek(semua > 8000, "%s: %d segitiga" % [m, semua])
		cek(t.find_children("*", "OmniLight3D", true, false).size() >= 2, "%s punya lampu untuk tokoh" % m)
		for b: Dictionary in t.get_meta("breakables"):
			var o: Vector3 = b.xf.origin
			if rows[int(o.z)][int(o.x)] != "R":
				cek(false, "%s: batu hancur di petak bukan R (%s)" % [m, o])
				break
		cek((t.get_node_or_null("KunciGerbang") != null) == Maps.TRIALS.has(m), "%s: palang gerbang sesuai" % m)
		cek(WB.environment_for(m) != null and WB.light_energy_for(m) > 0.0, "%s: suasana" % m)
		t.free()
	var gb: Node3D = WB.build(Maps.GUA_GOBLIN)
	cek((gb.get_meta("breakables") as Array).size() > 600, "batu gua bisa dihancurkan (%d)" % (gb.get_meta("breakables") as Array).size())
	gb.free()
	for st in [9, 10]:
		S.player = {"state": {"story": st}}
		var tk: Node3D = WB.build(Maps.TAKHTA)
		cek((tk.find_child("SangkarElara", true, false) != null) == (st == 10), "sangkar Elara pada langkah cerita %d" % st)
		tk.free()
	for m2: String in [Maps.GUA_GOBLIN, Maps.GUA, Maps.ISTANA, Maps.TAKHTA]:
		cek(D.ada_arena(m2), "arena %s ada" % m2)
		var ar: Node3D = WB.build_arena(m2)
		cek(ar.get_child_count() > 6, "arena %s dibangun" % m2)
		ar.free()
	var pt = load("res://games/the_last_dragon_2/scripts/chest.gd").new()
	root.add_child(pt)
	pt.build("uji", 4)
	pt.set_open(true, false)
	cek(pt.is_open and pt._treasure.visible and pt._lid.rotation.x < -1.5, "peti terbuka: tutup berputar, emas terlihat")
	pt.set_open(false, false)
	cek(not pt._treasure.visible and pt._lid.rotation.x == 0.0, "peti tertutup lagi")
	print("SEMUA LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(1 if gagal > 0 else 0)

func _tertutup(tri: PackedVector3Array, p: Vector2) -> bool:
	for i in range(0, tri.size(), 3):
		var a := Vector2(tri[i].x, tri[i].z)
		var b := Vector2(tri[i + 1].x, tri[i + 1].z)
		var c := Vector2(tri[i + 2].x, tri[i + 2].z)
		if Geometry2D.point_is_inside_triangle(p, a, b, c):
			return true
	return false
