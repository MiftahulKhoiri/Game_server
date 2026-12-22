extends "res://launcher/scripts/pengaturan/layar.gd"
## Pilih avatar profil (0.88.0). Gambar buatan sendiri, satu berkas per avatar: res://assets/avatars/<id>.png
## (cara mengganti/menambah: tools/avatar/gen_avatar.py). Server hanya menyimpan ID-nya (POST
## /v1/players/me/avatar, tanpa kata sandi); ID yang tidak dikenal tampil sebagai gambar bawaan.

## Sama dengan game.Avatars di server (internal/game/avatar.go).
const DAFTAR := [
	["ksatria", "Ksatria"], ["pemanah", "Pemanah"], ["penyihir", "Penyihir"], ["putri", "Putri"],
	["sopir_cargo", "Sopir cargo"], ["penjelajah", "Penjelajah"], ["astronot", "Astronot"], ["naga", "Naga"],
	["kucing", "Kucing"], ["burung_hantu", "Burung hantu"], ["robot", "Robot"], ["rubah", "Rubah"],
]
const DIR := "res://assets/avatars/"

var tiles := {}  # id -> Button


func title() -> String:
	return "Pilih avatar"


static func texture(id: String) -> Texture2D:
	var known := DAFTAR.any(func(d: Array) -> bool: return d[0] == id)
	return load(DIR + (id if known else "bawaan") + ".png") as Texture2D


## Gambar avatar berukuran `px`.
static func picture(id: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = texture(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.custom_minimum_size = Vector2(px, px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func build() -> void:
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	for d: Array in DAFTAR:
		var b := button("", 28)
		b.name = str(d[0])
		b.custom_minimum_size = Vector2(170, 226)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(choose.bind(str(d[0])))
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		var p := picture(str(d[0]), 160)
		v.add_child(p)
		var l := label(str(d[1]), 26)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		grid.add_child(b)
		tiles[d[0]] = b
		_locks.append(b)
	add_child(grid)
	add_msg()


func refresh() -> void:
	for id: String in tiles:
		var on: bool = id == shell.avatar()
		var s := box(CARD_ON if on else CARD, 6)
		if on:
			s.border_color = ACCENT
			s.set_border_width_all(5)
		(tiles[id] as Button).add_theme_stylebox_override("normal", s)
		(tiles[id] as Button).add_theme_stylebox_override("disabled", s)


func choose(id: String) -> void:
	if busy:
		return
	set_busy(true, "Menyimpan...")
	var res: Dictionary = await Api.set_avatar(id)
	set_busy(false)
	if res.ok:
		shell.set_account(res.data)
		shell.profile_note = "Avatar diganti."
		shell.back_to("profile")
	elif int(res.status) == 401:
		shell.expire_session()
	elif int(res.status) == 404:
		say("Server ini belum mendukung avatar. Server perlu diperbarui dulu.", ERR_COL)
	else:
		say(str(res.error), ERR_COL)
