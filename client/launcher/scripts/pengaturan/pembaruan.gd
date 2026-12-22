extends "res://launcher/scripts/pengaturan/layar.gd"
## Pembaruan aplikasi (APK): versi terpasang, versi terbaru dari server, unduh & pasang.
## Unduhannya milik GameManager.updater, jadi tetap jalan bila layar ini ditinggal. Bukan Android / pemasangan
## gagal: buka halaman unduhan.

const Version := preload("res://scripts/version.gd")
const Updater := preload("res://scripts/updater.gd")

var version_label: Label
var btn_check: Button
var btn_update: Button
var progress: ProgressBar
var _open_web := false
var _result := ""
var _result_col := Color.WHITE


func title() -> String:
	return "Pembaruan aplikasi"


func build() -> void:
	version_label = label("Aplikasi terpasang: v%s" % Version.app_version(), 30)
	version_label.name = "AppVersion"
	add_child(version_label)
	add_msg()
	progress = ProgressBar.new()
	progress.custom_minimum_size = Vector2(0, 32)
	progress.visible = false
	add_child(progress)
	btn_check = action("Periksa pembaruan", func() -> void:
		_result = ""
		shell.check_update(), CARD, "CheckUpdate")
	btn_update = action("Unduh dan pasang", _on_update, GREEN, "DoUpdate")
	btn_update.visible = false
	primary = btn_update
	add_child(row([btn_check, btn_update]))
	var note := label("Game (mis. The Last Dragon) diperbarui dari halaman utama dengan tombol UPDATE, bukan dari sini.", 26)
	note.modulate = DIM
	add_child(note)
	GameManager.updater.screen_open = true
	GameManager.updater.changed.connect(refresh)
	GameManager.downloads.note_changed.connect(func(_id: String) -> void: refresh())
	GameManager.updater.progress.connect(func(_r: int, _t: int) -> void: refresh())


func _exit_tree() -> void:
	GameManager.updater.screen_open = false


func refresh() -> void:
	var up: Updater = GameManager.updater
	var p: Array = up.progress_now()
	progress.visible = not p.is_empty()
	btn_check.disabled = shell.checking_update or up.running
	btn_update.visible = up.running or (shell.update_available and shell.update_url != "")
	if up.running:
		btn_update.text = "Batalkan unduhan"
		btn_update.disabled = p.is_empty()
		if p.is_empty():
			say(up.message)
			return
		progress.value = 100.0 * p[0] / maxf(1.0, p[1])
		var note: String = GameManager.downloads.note_of(Updater.JOB_ID)
		say("Mengunduh %.1f / %.1f MB. %s" % [p[0] / 1048576.0, p[1] / 1048576.0,
			note if note != "" else "Boleh ditinggal, unduhan tetap jalan."], YELLOW if note != "" else Color.WHITE)
		return
	btn_update.disabled = false
	btn_update.text = "Buka halaman unduhan" if _open_web else (
		"Pasang %s" % up.ready_tag if up.ready_tag != "" else "Unduh dan pasang v%s" % shell.latest)
	if _result != "":
		say(_result, _result_col)
		return
	var col := OK_COL
	if shell.update_failed or shell.update_required:
		col = ERR_COL
	elif shell.update_available:
		col = YELLOW
	elif shell.checking_update:
		col = Color.WHITE
	say(shell.update_text(), col)


func _on_update() -> void:
	var up: Updater = GameManager.updater
	if up.running:
		up.cancel()
		return
	if shell.update_url == "":
		return
	if _open_web or not Updater.supported():
		OS.shell_open(shell.update_url)
		return
	_result = ""
	var res: Dictionary = await up.run(shell.update_url)
	_open_web = bool(res.get("web", false))
	_result = str(res.get("message", ""))
	_result_col = OK_COL if bool(res.get("ok", false)) else ERR_COL
	refresh()
