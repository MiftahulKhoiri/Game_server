extends RefCounted
## Membuat data/muat.json: berkas yang dipakai tiap peta (lihat visual/muat.gd). Alat pengembang; jalankan lewat tld_foto.gd --headless
## sekali per peta: TLD_MAP=<peta> TLD_SCRIPT=<berkas ini> TLD_OUT=/tmp/muat/<peta>.txt ; lalu gabungkan dengan tools/tld_aset/tampilan/daftar_muat.sh
func run(tree: SceneTree, w: Node, _snap: Callable) -> void:
	await tree.create_timer(1.0).timeout
	var f := FileAccess.open(OS.get_environment("TLD_OUT"), FileAccess.WRITE)
	for d in ["assets", "scripts/visual"]:
		_telusuri("res://games/the_last_dragon_2/" + d, f)

func _telusuri(d: String, f: FileAccess) -> void:
	for s in DirAccess.get_directories_at(d):
		if s not in ["ui", "items", "fonts"]:
			_telusuri(d + "/" + s, f)
	for n in DirAccess.get_files_at(d):
		var p := d + "/" + n
		if n.get_extension() in ["res", "scn", "glb", "webp", "png", "jpg", "gdshader", "tres"] and ResourceLoader.has_cached(p):
			f.store_line(p.trim_prefix("res://games/the_last_dragon_2/"))
