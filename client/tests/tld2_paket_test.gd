extends SceneTree
## Menguji paket .pck sungguhan di proyek launcher TANPA folder games/: semua berkas dapat dimuat dan tidak ada
## rujukan ke game pertama. TLD2_PCK=/jalur/paket.pck godot --headless --path <salinan client tanpa games> -s res://tests/tld2_paket_test.gd
const AKAR := "res://games/the_last_dragon_2"
var gagal := 0
var jumlah := 0


func _initialize() -> void:
	await process_frame
	if DirAccess.dir_exists_absolute("res://games/adventure") or not ProjectSettings.load_resource_pack(OS.get_environment("TLD2_PCK")):
		print("GAGAL: games/adventure ada atau paket tidak termuat")
		quit(1)
		return
	_telusuri(AKAR)
	print("sumber daya dimuat: %d, gagal: %d" % [jumlah, gagal])
	for m in ["login", "world3d"]:
		var n: Node = load(AKAR + "/scenes/%s.tscn" % m).instantiate()
		root.add_child(n)
		for i in 30:
			await process_frame
		print("adegan %s hidup, anak %d" % [m, n.get_child_count()])
		n.queue_free()
		await process_frame
	print("LULUS" if gagal == 0 else "GAGAL")
	quit(0 if gagal == 0 else 1)


func _telusuri(d: String) -> void:
	for f in DirAccess.get_files_at(d):
		var p := d + "/" + f.trim_suffix(".remap").trim_suffix(".import")
		if p.get_extension() in ["gd", "gdc", "tscn", "scn", "res", "tres", "png", "jpg", "ogg", "wav", "mp3", "glb", "gltf", "ttf", "otf", "gdshader", "exr", "hdr"]:
			p = p.replace(".gdc", ".gd")
			jumlah += 1
			var r := ResourceLoader.load(p)
			if r == null:
				gagal += 1
				print("  GAGAL ", p)
			for q in ResourceLoader.get_dependencies(p):
				if q.contains("games/adventure"):
					gagal += 1
					print("  RUJUKAN LAMA ", p, " -> ", q)
	for s in DirAccess.get_directories_at(d):
		_telusuri(d + "/" + s)
