extends "res://launcher/scripts/pengaturan/layar.gd"
## Tambah / ubah satu alamat server: nama (boleh kosong), alamat, Tes, Simpan.

const FormServer := preload("res://launcher/scripts/pengaturan/form_server.gd")

var form: FormServer


func title() -> String:
	return "Ubah alamat" if shell.edit_url != "" else "Tambah alamat"


func build() -> void:
	form = FormServer.new(true, shell.edit_url)
	form.saved.connect(_on_saved)
	add_child(form)
	primary = form.btn_save
	var help := label(FormServer.help_text(), 26)
	help.modulate = DIM
	add_child(help)


func _process(_delta: float) -> void:
	busy = form.busy


func _on_saved(url: String) -> void:
	busy = false
	var moved: bool = shell.edit_url != "" and url == Api.base_url
	shell.server_note = "Alamat disimpan." if moved else "Alamat disimpan. Ketuk %s untuk memakainya." % Api.book.label(url)
	shell.back()
	if moved:
		shell.server_changed()
