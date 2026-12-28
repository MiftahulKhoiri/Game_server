extends SceneTree
## Berkas antara (jadikan.py) -> assets/orang/data_{m,f,a,b}.res: kamus larik mesh siap rakit. godot --headless --path client -s <berkas ini>
func _initialize() -> void:
	var a := "/tmp/k/antara/"
	for jk in ["m", "f", "a", "b", "ametis"]:
		if not FileAccess.file_exists(a + jk + ".json"): continue
		var ix: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a + jk + ".json"))
		var b := FileAccess.get_file_as_bytes(a + jk + ".bin")
		var pot := {}
		for n: String in ix.pot:
			var l := []
			for q in ix.pot[n]:
				if q == null:
					l.append(null)
					continue
				var d := {}
				for k: String in ["P", "N", "T", "U", "W", "B", "I", "C"]:
					if not q.has(k): continue
					var s := b.slice(int(q[k][0]), int(q[k][0]) + int(q[k][1]))
					match k:
						"P", "N": d[k] = s.to_vector3_array()
						"U": d[k] = s.to_vector2_array()
						"T", "W": d[k] = s.to_float32_array()
						"C": d[k] = s.to_color_array()
						_: d[k] = s.to_int32_array()
				var m := {}
				for x: String in q.M: m[x] = b.slice(int(q.M[x][0]), int(q.M[x][0]) + int(q.M[x][1])).to_vector3_array()
				d["M"] = m
				l.append(d)
			pot[n] = l
		var r := Resource.new()
		r.set_meta("d", {"rangka": ix.rangka, "pot": pot, "lapis": ix.lapis, "rambut": ix.rambut})
		var p := "res://games/the_last_dragon_2/assets/orang/data_%s.res" % jk
		print("RINFO ", jk, " ", ResourceSaver.save(r, p, ResourceSaver.FLAG_COMPRESS), " ", FileAccess.open(p, FileAccess.READ).get_length() / 1024, " KB")
	quit()
