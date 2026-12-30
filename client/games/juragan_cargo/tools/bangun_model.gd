extends SceneTree
## Ubah GLB mentah (tools/glb) menjadi mesh siap pakai: permukaan digabung + LOD -> assets/model/*.res
## Pakai: godot --path client --rendering-driver opengl3 -s res://games/juragan_cargo/tools/bangun_model.gd
## (perlu tampilan/Xvfb seperti bangun_peta.gd)

const J := "res://games/juragan_cargo/"
const Gabung := preload("res://games/juragan_cargo/scripts/gabung.gd")
const Bahan := preload("res://games/juragan_cargo/scripts/bahan.gd")
const KEND := ["badak", "tupai", "kerbau", "banteng", "gajah", "kudanil", "rusa"]
const LALU := ["hatch", "minibus", "truk", "sepedamotor"]


func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(J + "assets/model"))
	var pilih := OS.get_cmdline_user_args()      # nama model tertentu saja; kosong = semua
	for f in DirAccess.get_files_at(ProjectSettings.globalize_path(J + "tools/glb")):
		var nm := f.get_basename()
		if not f.ends_with(".glb") or not pilih.is_empty() and pilih[0] != "x" and not nm in pilih:
			continue
		if nm in KEND or nm in LALU:
			_kendaraan(nm)
		elif nm.begins_with("hewan_"):
			_simpan(nm, _satu(nm, false))
		elif nm.begins_with("orang_"):
			_bagian(nm)
		elif nm.begins_with("muatan_"):
			_simpan(nm, _satu(nm, false))
	quit()


func _buka(nm: String) -> Node:
	var d := GLTFDocument.new()
	var s := GLTFState.new()
	d.append_from_file(ProjectSettings.globalize_path(J + "tools/glb/%s.glb" % nm), s)
	return d.generate_scene(s)


func _simpan(nm: String, r: Resource) -> void:
	var e := ResourceSaver.save(r, J + "assets/model/%s.res" % nm, ResourceSaver.FLAG_COMPRESS)
	if e != OK:
		print("GAGAL simpan ", nm, " ", error_string(e))
	elif r is ArrayMesh:
		print(nm, ": ", r.get_faces().size() / 3, " segitiga, ", r.get_surface_count(), " permukaan")


func _satu(nm: String, mobil: bool) -> ArrayMesh:
	var g := Gabung.new()
	var n := _buka(nm)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		g.tambah(mi.mesh, Transform3D.IDENTITY, "", mobil)
	n.free()
	return g.jadi({}, null, true)


## Kendaraan: bodi (permukaan: gabung, cat, kaca, panel, pelat), setir, roda, wiper + letaknya.
func _kendaraan(nm: String) -> void:
	Gabung.lalu_lintas = nm in LALU
	var n := _buka(nm)
	var letak := {}
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var g := Gabung.new()
		g.tambah(mi.mesh, Transform3D.IDENTITY, "", true)
		var nama := str(mi.name)
		var utuh := g.jadi({}, null, true)
		if nm in LALU:
			utuh = Gabung.ringkas(utuh, 0.5 if nama == "bodi" else 0.6)
		_simpan("%s_%s" % [nm, nama], utuh)
		if nm in KEND and nama in ["bodi", "roda"]:      # versi grafis Hemat
			_simpan("%s_%s_h" % [nm, nama], Gabung.ringkas(utuh, 0.42 if nama == "bodi" else 0.34))
		if nama != "bodi" and nama != "roda":
			letak[nama] = mi.transform
	n.free()
	if not letak.is_empty():
		var f := FileAccess.open(J + "assets/model/%s_letak.json" % nm, FileAccess.WRITE)
		var o := {}
		for k in letak:
			var t: Transform3D = letak[k]
			o[k] = [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]
		f.store_string(JSON.stringify(o))


## Orang: rangka + satu mesh berbobot tulang (LOD), bahan dipasang saat bermain (scripts/warga.gd).
func _bagian(nm: String) -> void:
	var n := _buka(nm)
	var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = n.find_children("*", "MeshInstance3D", true, false)[0]
	var akar := Node3D.new()
	akar.name = nm
	var t := sk.global_transform if sk.is_inside_tree() else sk.transform
	sk.get_parent().remove_child(sk)
	akar.add_child(sk)
	sk.transform = t
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, mi.mesh.surface_get_arrays(0))
	im.generate_lods(25.0, 60.0, [])
	mi.mesh = im.get_mesh()
	mi.set_surface_override_material(0, null)
	for q in akar.find_children("*", "", true, false):
		q.owner = akar
	var ps := PackedScene.new()
	ps.pack(akar)
	_simpan(nm, ps)
	print(nm, " ", mi.mesh.get_faces().size() / 3, " segitiga, ", sk.get_bone_count(), " tulang")
	akar.free()
	n.free()
