extends Node
## Isian tetap terlihat saat papan ketik HP terbuka (0.88.1). Dipakai semua layar berisian:
##   KeyboardScroll.attach(scroll, kolom)   # kolom = VBox isi scroll; ruang kosong ditambahkan di dasarnya
##
## Kenapa tidak menghitung dari tinggi papan ketik: Godot (4.7.2, Godot.kt) hanya memperbarui
## virtual_keyboard_get_height() dari animasi munculnya papan ketik. Bila papan ketik meninggi tanpa animasi (baris
## saran, isi otomatis, angka), angkanya basi dan terlalu kecil: di 0.88.0 layar bergulir terlalu sedikit dan isian
## tertutup. Di sini baris isian yang diketik digulir ke TEPI ATAS, jadi ruang di bawahnya selalu sebesar mungkin
## berapa pun tinggi sebenarnya; tinggi hanya dipakai untuk tahu papan ketik terbuka atau tertutup.
##
## Geseran pemain dihormati: setelah pemain menggeser sendiri, posisi tidak diubah lagi sampai isian lain diketuk.

const TOP_MARGIN := 12.0
## Leluhur isian setinggi ini masih dianggap satu baris (judul isian + isian + tombol di sampingnya).
const ROW_MAX := 170.0
## Posisi diulang selama ini setelah fokus/tinggi berubah (tata letak dan animasi butuh beberapa frame).
const SETTLE := 0.6
## Papan ketik diminta tampil tetapi tingginya tetap 0 selama ini -> dianggap terbuka setinggi ESTIMATE.
const ZERO_WAIT := 0.5
const ESTIMATE := 0.6
const CLOSE_WAIT := 0.2

var scroll: ScrollContainer
var column: Container
## Uji: tinggi papan ketik (satuan viewport); < 0 = baca dari perangkat.
var sim := -1.0
var is_open := false

var _spacer: Control
var _edit: LineEdit
var _height := 0.0
var _wait := 0.0       # lama isian terfokus dengan tinggi 0
var _seen := false     # tinggi > 0 pernah terlihat sejak isian ini diketuk
var _settle := 0.0
var _closing := 0.0
var _manual := false
var _saved := 0


static func attach(p_scroll: ScrollContainer, p_column: Container) -> Node:
	var k: Node = new()
	k.name = "KeyboardScroll"
	k.scroll = p_scroll
	k.column = p_column
	p_scroll.add_child(k, false, Node.INTERNAL_MODE_BACK)
	return k


func _ready() -> void:
	_spacer = Control.new()
	_spacer.name = "RuangPapanKetik"
	_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spacer.visible = false
	column.add_child(_spacer)
	scroll.scroll_started.connect(func() -> void: _manual = true)


## Tinggi papan ketik dalam satuan viewport menurut perangkat (bisa 0 atau terlalu kecil, lihat atas).
func _reported() -> float:
	if sim >= 0.0:
		return sim
	var kb := DisplayServer.virtual_keyboard_get_height()
	if kb <= 0:
		return 0.0
	var view := get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	return kb / maxf(0.01, minf(win.x / view.x, win.y / view.y))


func _process(delta: float) -> void:
	if sim < 0.0 and not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return
	var f := get_viewport().gui_get_focus_owner()
	var e: LineEdit = f if f is LineEdit and scroll.is_ancestor_of(f) and f.is_visible_in_tree() else null
	if e != _edit:
		_set_edit(e)
	var view_h := get_viewport().get_visible_rect().size.y
	var h := _reported()
	if _edit != null and h <= 0.0 and not _seen:
		_wait += delta
		if _wait >= ZERO_WAIT and not (sim < 0.0 and DisplayServer.has_hardware_keyboard()):
			h = view_h * ESTIMATE
	elif h > 0.0:
		_seen = true
	if _edit == null or h <= 0.0:
		_closing += delta
		if is_open and _closing >= CLOSE_WAIT:  # jeda: pindah isian sempat melaporkan 0
			_close()
		return
	_closing = 0.0
	if absf(h - _height) > 1.0:
		_height = h
		_settle = 0.0
	if not is_open:
		is_open = true
		_saved = scroll.scroll_vertical
		column.move_child(_spacer, -1)
		_spacer.visible = true
	if _settle < SETTLE:
		_settle += delta
		_align(view_h)


func _set_edit(e: LineEdit) -> void:
	if is_instance_valid(_edit) and _edit.gui_input.is_connected(_on_edit_input):
		_edit.gui_input.disconnect(_on_edit_input)
	_edit = e
	if e != null:
		e.gui_input.connect(_on_edit_input)
	_restart()


## Isian yang sama diketuk lagi (papan ketik tadi ditutup, atau layar digeser): atur ulang posisinya.
func _on_edit_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_restart()


func _restart() -> void:
	_manual = false
	_seen = false
	_wait = 0.0
	_settle = 0.0


func _align(view_h: float) -> void:
	var row := _row()
	var top := row.get_global_rect().position.y
	var end := _spacer.get_global_rect().position.y
	var box := scroll.get_global_rect()
	# Cukup ruang supaya baris ini bisa sampai ke atas DAN semua isi bisa digeser ke atas papan ketik.
	_spacer.custom_minimum_size.y = maxf(maxf(0.0, _height - (view_h - box.end.y)), box.size.y - (end - top))
	if _manual:
		return
	var d := int(round(top - box.position.y - TOP_MARGIN))
	if d != 0:
		scroll.scroll_vertical += d


## Baris isian: leluhur terbesar yang masih setinggi satu baris.
func _row() -> Control:
	var row: Control = _edit
	var p := _edit.get_parent()
	while p is Control and p != column and (p as Control).size.y <= ROW_MAX:
		row = p
		p = p.get_parent()
	return row


func _close() -> void:
	is_open = false
	_height = 0.0
	_spacer.custom_minimum_size.y = 0.0
	_spacer.visible = false
	scroll.scroll_vertical = _saved
