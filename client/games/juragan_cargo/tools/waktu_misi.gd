extends SceneTree
## Mengisi kolom "waktu" (batas tepat waktu) semua misi dari panjang rute sungguhan: Rute.waktu_santai().
## Nilai lama yang sudah lebih longgar tidak dikurangi. Jalankan setelah peta atau misi berubah:
##   godot --headless --path client -s res://games/juragan_cargo/tools/waktu_misi.gd

const J := "res://games/juragan_cargo/"


func _initialize() -> void:
	await process_frame
	var D = load(J + "scripts/data.gd")
	var f := J + "data/misi.json"
	var teks := FileAccess.get_file_as_string(f)
	for p: Dictionary in D.json("peta").peta:
		var w = load(J + "scripts/dunia.gd").new()
		root.add_child(w)
		w.muat(p.id)
		for m: Dictionary in D.misi_peta(p.id):
			var r = load(J + "scripts/rute.gd").new()
			r.atur(w)
			var a: Dictionary = w.tempat(m.dari)
			r.perbarui(m.ke, w.tempat(m.ke), [int(a.jalan), float(a.s), 0.0])
			var baru := maxi(int(m.waktu), int(r.waktu_santai(w.info)))
			print("MISI %s %s %.0f m, lampu %d, lama %d, baru %d, rata-rata perlu %.0f km/jam" % [p.id, m.id, r.jarak, r.lampu_dilewati(w.info), m.waktu, baru, r.jarak / baru * 3.6])
			var x := RegEx.create_from_string('(\\{"id": "%s"[^{}]*"waktu": )\\d+' % m.id)
			teks = x.sub(teks, "${1}%d" % baru)
		w.queue_free()
		await process_frame
	FileAccess.open(f, FileAccess.WRITE).store_string(teks)
	quit()
