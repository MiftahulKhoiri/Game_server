extends Control
## Petunjuk singkat saat pertama bermain: gas, setir, rem/mundur, ikuti garis. Tiap langkah selesai begitu dilakukan;
## bisa dilewati kapan saja dan hanya muncul sekali.

signal selesai

const UI := preload("res://games/juragan_cargo/scripts/ui.gd")

var hud: Control
var k: RigidBody3D
var langkah := 0
var _lama := 0.0
var _capai := 0.0
var _pesan: Label
var _t := 0.0


func siapkan(h: Control, kend: RigidBody3D) -> void:
	hud = h
	k = kend
	theme = UI.tema()
	UI.penuh(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pesan = UI.label("", 30, Color.WHITE, true)
	_pesan.add_theme_stylebox_override("normal", UI.kotak(Color(0.05, 0.07, 0.1, 0.90), 20, 18, 3, Color("ffb020")))
	_pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_pesan)
	var b := UI.tombol("Lewati petunjuk", func() -> void: _tamat(), UI.ABU, 66, 24)
	b.name = "lewati"
	add_child(b)
	_isi()


func _isi() -> void:
	var belok: String = {"setir": "Putar setir ke kiri atau kanan untuk belok.", "miring": "Miringkan HP untuk belok."}.get(hud.kontrol, "Tekan panah untuk belok.")
	var mundur := "Tekan REM untuk berhenti. Tahan terus untuk mundur." if not hud.tuas else "Tekan REM untuk berhenti. Pilih R untuk mundur."
	_pesan.text = ["Tahan tombol GAS untuk jalan.", belok, mundur, "Ikuti garis oranye di peta sampai titik kuning."][langkah]
	_lama = 0.0
	_capai = 0.0


func _tamat() -> void:
	if is_queued_for_deletion():
		return
	selesai.emit()
	queue_free()


func _process(dt: float) -> void:
	_t += dt
	visible = hud.visible
	if not visible:
		return
	var v := size
	_pesan.size = Vector2(minf(560.0, v.x - 780.0), 0)
	_pesan.position = Vector2(v.x * 0.5 - _pesan.size.x * 0.5, 148)
	var b: Button = get_node("lewati")
	b.position = Vector2(v.x * 0.5 - b.size.x * 0.5, 148 + _pesan.size.y + 10)
	_lama += dt
	hud._pesan.visible = false      # satu pesan saja di tengah layar
	var beres := false
	match langkah:
		0: beres = absf(k.laju) > 1.0
		1: beres = absf(k.stir) > 0.12 or absf(hud.setir()) > 0.12
		2: beres = k.rem > 0.1 or hud.tekan.has("rem")
		3: beres = _lama > 5.0
	if beres:
		_capai += dt
	if _capai > 0.3 or _lama > 12.0:
		langkah += 1
		if langkah > 3:
			_tamat()
			return
		_isi()
	queue_redraw()


func _draw() -> void:
	var n: String = ["gas", "setir", "rem", ""][langkah]
	var r: Rect2
	if n == "":
		if not hud.peta.visible:
			return
		r = Rect2(hud.peta.position, hud.peta.size)
	elif n == "setir" and hud.kontrol != "setir":
		if hud.kontrol != "tombol":
			return
		r = hud.kotak_tombol("kiri").merge(hud.kotak_tombol("kanan"))
	else:
		r = hud.kotak_tombol(n)
	var g := 8.0 + 6.0 * sin(_t * 5.0)
	if n in ["", "setir"] and (n == "" or hud.kontrol == "setir"):
		draw_arc(r.get_center(), r.size.x * 0.5 + g, 0, TAU, 48, Color("ffd400"), 7.0, true)
	else:
		draw_rect(r.grow(g), Color("ffd400"), false, 7.0)
