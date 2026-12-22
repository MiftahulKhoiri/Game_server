extends "res://launcher/scripts/pengaturan/layar.gd"
## Alamat server game, berlaku untuk semua game (satu sumber: Api.base_url, lihat res://scripts/server_address.gd).

const FormServer := preload("res://launcher/scripts/pengaturan/form_server.gd")

var form: FormServer


func title() -> String:
	return "Alamat server"


func build() -> void:
	form = FormServer.new()
	form.saved.connect(func(_url: String) -> void: shell.server_changed())
	add_child(form)
	primary = form.btn_save
	var help := label(FormServer.help_text(), 26)
	help.modulate = DIM
	add_child(help)


func _process(_delta: float) -> void:
	busy = form.busy
