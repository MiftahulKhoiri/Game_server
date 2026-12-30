extends VBoxContainer
## Dasar semua layar Pengaturan launcher (0.88.0): satu tujuan = satu layar penuh, supaya terbaca di HP kecil.
## Bilah atas (Kembali + judul) selalu ada; isi di bawahnya. Ukuran sentuh: tinggi isian/tombol 84+, huruf 28+.
## Kerangka (launcher_settings.gd) membuat layar baru setiap dibuka, jadi kata sandi tidak pernah terbawa.

const ACCENT := Color("f0b429")
const OK_COL := Color("5ccf7a")
const ERR_COL := Color("ff7b6b")
const YELLOW := Color("f0d040")
const DIM := Color(1, 1, 1, 0.7)
const CARD := Color("263142")
const CARD_ON := Color("33507a")
const GREEN := Color("2f7d46")
const RED := Color("7d3434")
const MIN_PASSWORD := 8
const TINGGI := 84.0

## Kerangka Pengaturan: navigasi, sesi, dan info pembaruan bersama.
var shell: Control
## Sedang menunggu server: tombol dimatikan dan tombol kembali ditahan.
var busy := false
var msg: Label
## Tombol utama layar; ditaruh sedekat mungkin dengan isian terakhir (papan ketik menutup separuh layar).
var primary: Button
var _locks: Array[Button] = []


func title() -> String:
	return ""


## Isi layar (diisi tiap layar).
func build() -> void:
	pass


## Dipanggil kerangka bila data sesi / info pembaruan berubah saat layar ini tampil.
func refresh() -> void:
	pass


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 16)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 24)
	var back := button("Kembali", 28)
	back.name = "Back"
	back.custom_minimum_size = Vector2(190, TINGGI)
	back.pressed.connect(func() -> void: shell.back())
	head.add_child(back)
	var t := label(title(), 40)
	t.name = "Title"
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	t.add_theme_color_override("font_color", ACCENT)
	head.add_child(t)
	add_child(head)
	build()
	refresh()


# --- Bagian tampilan ----------------------------------------------------------------------

static func label(text: String, size := 28) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func box(c: Color, pad := 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(14)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


static func button(text: String, size := 30, color := CARD) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS  # geseran daftar boleh dimulai di atas tombol
	b.custom_minimum_size = Vector2(0, TINGGI)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", box(color))
	b.add_theme_stylebox_override("hover", box(color.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", box(color.lightened(0.18)))
	b.add_theme_stylebox_override("disabled", box(color.darkened(0.35)))
	return b


## Tombol yang ikut dimatikan selama menunggu server.
func action(text: String, cb: Callable, color := CARD, node_name := "") -> Button:
	var b := button(text, 30, color)
	if node_name != "":
		b.name = node_name
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	_locks.append(b)
	return b


static func edit(placeholder: String, node_name := "") -> LineEdit:
	var e := LineEdit.new()
	if node_name != "":
		e.name = node_name
	e.placeholder_text = placeholder
	e.max_length = 128
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.custom_minimum_size = Vector2(0, TINGGI)
	e.add_theme_font_size_override("font_size", 30)
	e.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.5))
	for st: String in ["normal", "focus"]:  # kotak isian jelas terlihat di layar kecil
		var s := box(Color("0c1119"))
		s.border_color = ACCENT if st == "focus" else Color("5a6b84")
		s.set_border_width_all(3)
		e.add_theme_stylebox_override(st, s)
	return e


## Isian dengan judul di atasnya.
static func field(text: String, input: Control) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	var l := label(text, 28)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(l)
	v.add_child(input)
	return v


## Isian kata sandi dengan tombol Lihat/Tutup di kanannya. `also` = isian lain yang ikut dibuka.
static func secret(e: LineEdit, also: Array = []) -> HBoxContainer:
	e.secret = true
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 8)
	h.add_child(e)
	var b := button("Lihat", 28)
	b.custom_minimum_size = Vector2(120, TINGGI)
	b.pressed.connect(func() -> void:
		e.secret = not e.secret
		for o: LineEdit in also:
			o.secret = e.secret
		b.text = "Lihat" if e.secret else "Tutup")
	h.add_child(b)
	return h


static func row(items: Array, gap := 20) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	for i: Control in items:
		h.add_child(i)
	return h


func add_msg() -> Label:
	msg = label("", 28)
	msg.name = "Msg"
	msg.visible = false
	add_child(msg)
	return msg


func say(text: String, c := Color.WHITE) -> void:
	msg.text = text
	msg.visible = text != ""
	msg.add_theme_color_override("font_color", c)


func set_busy(on: bool, text := "") -> void:
	busy = on
	for b: Button in _locks:
		b.disabled = on
	if on:
		var f := get_viewport().gui_get_focus_owner()
		if f is LineEdit:
			f.release_focus()  # papan ketik ditutup supaya hasilnya terlihat
	say(text)


## Tombol "Enter" papan ketik: pindah ke isian berikutnya; di isian terakhir = kirim.
func chain(edits: Array, submit: Callable) -> void:
	for i in edits.size():
		var e: LineEdit = edits[i]
		if i + 1 < edits.size():
			var next: LineEdit = edits[i + 1]
			e.text_submitted.connect(func(_t: String) -> void: next.grab_focus())
		else:
			e.text_submitted.connect(func(_t: String) -> void:
				e.release_focus()
				submit.call())


## Pemeriksaan ringan sebelum dikirim (server tetap penentu). "" = sah.
static func check_name(n: String) -> String:
	if RegEx.create_from_string("^[A-Za-z0-9_]{3,20}$").search(n) == null:
		return "Nama 3-20 karakter: huruf, angka, atau _ (tanpa spasi)."
	return ""


static func check_email(e: String) -> String:
	if RegEx.create_from_string("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$").search(e) == null:
		return "Isi email yang benar, mis. nama@contoh.com."
	return ""


static func check_new_password(a: String, b: String) -> String:
	if a.length() < MIN_PASSWORD:
		return "Kata sandi minimal %d karakter." % MIN_PASSWORD
	if a != b:
		return "Kata sandi dan ulangannya tidak sama."
	return ""
