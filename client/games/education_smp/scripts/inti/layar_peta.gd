extends "res://games/education_smp/scripts/belajar/layar_dasar.gd"
## Peta penuh + pindah cepat. Ketuk nama tempat di peta atau di daftar, lalu "Pergi ke sini".

var app
var peta: Control
var pilih := ""
var _daftar: VBoxContainer
var _info: Label
var _pergi: Button


func setup(utama) -> void:
	app = utama
	audio = app.audio
	bangun_dasar()
	_clear("peta")
	var id := str(app.p.cerita.peta)
	_head(str(app.cerita.bab[id].nama), app.tutup_atas)
	_gulir.queue_free()
	var h := UI.hbox(16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_kolom.add_child(h)
	var bingkai := UI.panel(UI.GELAP, 14)
	UI.expand(bingkai)
	bingkai.clip_contents = true
	h.add_child(bingkai)
	if app.dunia.get("PetaMini") != null:
		peta = app.dunia.PetaMini.new()
		peta.penuh = true
		bingkai.add_child(peta)
		peta.pilih.connect(_pilih)
	var kn := UI.vbox(10)
	kn.custom_minimum_size.x = 400
	h.add_child(kn)
	_info = UI.label("Pilih tempat tujuan.", 22, UI.INK)
	_info.custom_minimum_size.y = 58
	kn.add_child(_info)
	_pergi = UI.button("Pergi ke sini", func() -> void: app.pergi_cepat(pilih, ""), UI.KUNYIT, 24, 66)
	_pergi.name = "Pergi"
	_pergi.disabled = true
	kn.add_child(_pergi)
	var s := UI.gulir()
	kn.add_child(s)
	_daftar = UI.vbox(8)
	UI.expand(_daftar)
	s.add_child(_daftar)
	var tj := ""
	var lk: String = app.cerita.lacak(app.p, id)
	if lk != "":
		tj = app.cerita.tujuan(app.p, lk)
	var ids: Array = app.cerita.tempat[id].keys()
	if tj != "":
		ids.erase(tj)
		ids.push_front(tj)
	for t in ids:
		var b := UI.button(app.cerita.nama_tempat(t, id), _pilih.bind(t), UI.KARTU2, 20, 56)
		b.name = "Tempat_" + str(t)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		_daftar.add_child(b)
	if peta != null:
		_pasang.call_deferred()


func _pasang() -> void:
	await get_tree().process_frame
	if app.dunia == null or not is_inside_tree():
		return
	peta.pasang(app.dunia.info, app.dunia.daftar_tempat())
	peta.perbarui(app.dunia.posisi_pemain(), app.dunia.pemain.hadap(), 0.0)
	peta.tujuan = app.dunia.peta_mini.tujuan
	peta.garis = app.dunia.peta_mini.garis
	peta.titik_lain = app.dunia.peta_mini.titik_lain
	peta.paskan()


func _pilih(t: String) -> void:
	pilih = t
	_pergi.disabled = false
	var id := str(app.p.cerita.peta)
	var w := str(app.cerita.tempat[id].get(t, {}).get("warga", ""))
	_info.text = app.cerita.nama_tempat(t, id) + ("" if w == "" else "\nDi sini ada %s." % w)
	for b in _daftar.get_children():
		UI.gaya_tombol(b, UI.LANGIT if b.name == "Tempat_" + t else UI.KARTU2)
