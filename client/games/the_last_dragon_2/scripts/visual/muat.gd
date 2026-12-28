extends CanvasLayer
## Layar muat The Last Dragon 3.0.0: berkas peta dimuat di utas lain sambil bilah kemajuan bergerak, supaya HP tidak "tidak
## merespons" saat masuk game, pindah peta, atau kembali dari toko/pertarungan.
##   Muat.ke_dunia(get_tree())            mengganti change_scene_to_file(world3d)
##   await Muat.siapkan_peta(tree, peta)  dipakai world3d saat pindah peta; kembalian = layar yang harus ditutup()
## Daftar berkas tiap peta: data/muat.json (dibuat client/tests/tld_daftar_muat.gd). Di uji (headless) semuanya langsung.

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const DUNIA := "res://games/the_last_dragon_2/scenes/world3d.tscn"
const DAFTAR := "res://games/the_last_dragon_2/data/muat.json"
const SEKALIGUS := 5
const PETUNJUK := [
	"Ketuk Perisai dua kali dengan cepat untuk menghindar.",
	"Lompat lalu tekan Tangan: Tinju Meteor. Lompat lalu Kaki: Tendangan Terbang.",
	"Pukul pohon, batu, dan rumput untuk mengumpulkan bahan tempa.",
	"Lingkaran merah di tanah menandai serangan besar. Bertahan atau menghindarlah.",
	"Ketuk papan tujuan di kanan atas untuk mengecilkannya.",
	"Isi Boost dengan memukul, lalu panggil Sambaran Petir.",
	"Musuh lebih kuat di malam hari, tetapi pengalamannya lebih banyak.",
	"Makanan dan ramuan bisa dipakai lewat Menu, Ransel.",
]

static var _daftar := {}
static var _pegang: Array = []      # berkas peta sekarang, tetap di ingatan selama layar lain dibuka
static var _pegang_peta := ""
static var _hangat := false

var _isi: Control
var _bilah: ProgressBar


func _init() -> void:
	layer = 90


func _ready() -> void:
	_isi = Control.new()
	_isi.theme = Tema.tema()
	add_child(_isi)
	_isi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Tema.latar(_isi)


func _tulisan(peta: String) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_isi.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var maps: GDScript = load("res://games/the_last_dragon_2/scripts/maps.gd")
	var j := Label.new()
	j.text = str(maps.NAMES.get(peta, "The Last Dragon 2"))
	j.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Tema.judul(j)
	j.add_theme_font_size_override("font_size", 44)
	v.add_child(j)
	v.add_child(Tema.hiasan())
	_bilah = ProgressBar.new()
	_bilah.show_percentage = false
	_bilah.max_value = 1.0
	_bilah.custom_minimum_size = Vector2(460, 22)
	_bilah.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_bilah)
	var p := Label.new()
	p.text = PETUNJUK[randi() % PETUNJUK.size()]
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_theme_font_size_override("font_size", 22)
	p.add_theme_color_override("font_color", Tema.REDUP)
	v.add_child(p)


func tutup() -> void:
	var tw := create_tween()
	tw.tween_property(_isi, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)


static func berkas(peta: String) -> Array:
	if _daftar.is_empty() and FileAccess.file_exists(DAFTAR):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DAFTAR))
		if j is Dictionary:
			_daftar = j
	var o: Array = []
	for p: String in (_daftar.get("semua", []) as Array) + (_daftar.get(peta, []) as Array):
		o.append("res://games/the_last_dragon_2/" + p)
	return o


## Tampilkan layar muat dan muat berkas `peta` di utas lain. Bahan peta lama dilepas lebih dulu bila petanya berbeda.
static func siapkan_peta(tree: SceneTree, peta: String, lepas := Callable()) -> CanvasLayer:
	var l: CanvasLayer = load("res://games/the_last_dragon_2/scripts/visual/muat.gd").new()
	tree.root.add_child(l)
	l._tulisan(peta)
	await tree.process_frame
	await tree.process_frame
	if lepas.is_valid():
		lepas.call()
		await tree.process_frame
	if peta != _pegang_peta:
		_pegang.clear()
		_pegang_peta = peta
		if peta != "":
			load("res://games/the_last_dragon_2/scripts/visual/mutu.gd").lepaskan(load("res://games/the_last_dragon_2/scripts/atmosphere.gd").langit_terbuka(peta))
	else:
		return l  # berkasnya masih di ingatan
	var antre: Array = berkas(peta).filter(func(p: String) -> bool: return ResourceLoader.exists(p))
	var total := maxi(1, antre.size())
	var jalan: Array = []
	var t0 := Time.get_ticks_msec()
	while not antre.is_empty() or not jalan.is_empty():
		while jalan.size() < SEKALIGUS and not antre.is_empty():
			var p: String = antre.pop_front()
			if ResourceLoader.has_cached(p):
				_pegang.append(load(p))
			elif ResourceLoader.load_threaded_request(p) == OK:
				jalan.append(p)
		for p: String in jalan.duplicate():
			var s := ResourceLoader.load_threaded_get_status(p)
			if s == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				continue
			jalan.erase(p)
			if s == ResourceLoader.THREAD_LOAD_LOADED:
				_pegang.append(ResourceLoader.load_threaded_get(p))
		l._bilah.value = 0.92 * float(total - antre.size() - jalan.size()) / total
		if Time.get_ticks_msec() - t0 > 60000:
			break  # jaga-jaga: sisanya dimuat biasa saat peta dibangun
		await tree.process_frame
	await _rakit_tokoh(tree, peta, l)
	return l


## Tokoh dan musuh peta dirakit satu per bingkai supaya jalanya sudah tersimpan saat peta dibangun.
static func _rakit_tokoh(tree: SceneTree, peta: String, l: CanvasLayer) -> void:
	var maps: GDScript = load("res://games/the_last_dragon_2/scripts/maps.gd")
	var models: GDScript = load("res://games/the_last_dragon_2/scripts/models.gd")
	var daftar: Array = []
	for d: Dictionary in maps.WARGA:
		if str(d.get("map", maps.DEFAULT_MAP)) == peta:
			daftar.append(d)
	for k: Dictionary in (maps.ROAMERS.get(peta, {}) as Dictionary).get("kinds", []):
		daftar.append(models.skin(str(k.id), peta))
	for i in daftar.size():
		var n: Node = models.create_warga(daftar[i]) if daftar[i] is Dictionary else models.create(daftar[i])
		if n != null:
			n.free()
		l._bilah.value = 0.92 + 0.07 * float(i) / daftar.size()
		await tree.process_frame


## Ke dunia permainan dari layar mana pun, lewat layar muat.
static func ke_dunia(tree: SceneTree) -> void:
	if DisplayServer.get_name() == "headless":
		tree.change_scene_to_file(DUNIA)
		return
	var peta := str((Session.player.get("state", {}) as Dictionary).get("map", ""))
	var l: CanvasLayer = await siapkan_peta(tree, peta)
	tree.change_scene_to_file(DUNIA)
	await selesai(tree, l)


## Tunggu dunia tergambar, panaskan shader efek sekali, lalu tutup layar muat.
static func selesai(tree: SceneTree, l: CanvasLayer) -> void:
	for i in 3:
		await tree.process_frame
	var w: Node = tree.current_scene
	if not _hangat and w != null and w.get("_camera") is Camera3D:
		_hangat = true
		_panaskan(w)
		await tree.create_timer(0.35).timeout
	if is_instance_valid(l):
		if l._bilah != null:
			l._bilah.value = 1.0
		l.tutup()


## Efek pertarungan dan cuaca digambar sekali di belakang layar muat: shadernya siap, tidak tersendat saat pertama dipakai.
static func _panaskan(w: Node) -> void:
	var fx: GDScript = load("res://games/the_last_dragon_2/scripts/hero_fx.gd")
	var cam: Camera3D = w._camera
	var at: Vector3 = cam.global_position - cam.global_basis.z * 3.0
	fx.burst(w, at, Color("ffb347"), 4, 0.3)
	fx.burst(w, at, Color("7a6a58"), 4, 0.3)
	fx.swoosh(w, at, 0.0, 1.0, Color("ffe0a0"), 0.6)
	fx.swoosh(w, at, 0.0, 1.0, Color("ffe0a0"))
	fx.ring(w, Vector3(at.x, 0.05, at.z), Color("ffe0a0"), 1.0, 0.4)
	fx.kubah(w, at, Color("8fc4ff"), 0.4, 0.4)
	fx.pecahan(w, at, fx.UNGU, 3, 0.2)
