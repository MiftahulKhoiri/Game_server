extends SceneTree
## Uji dunia Petualangan Hidup SMP (headless): ketiga peta dibangun, pemain BERJALAN (fisika penuh) ke semua tempat,
## sinyal, sepeda, lalu lintas mengalah, air, pemulihan, mutu, dan kebersihan saat dibuang.
## Pakai: godot --headless --path client --fixed-fps 60 -s res://tests/smp_dunia_test.gd [-- desa|pantai|kota]   (perlu scripts/smp-peta.sh)

const JALUR := "res://games/education_smp/scripts/dunia/dunia_main.gd"
var gagal := 0
var lulus := 0
var D: Node3D
var catat: Array = []
var pulih := 0
var tabrak := 0
var dekat_min := INF
var y_min := INF
var _pantau := false


func ok(syarat: bool, teks: String) -> void:
	if syarat:
		lulus += 1
		print("  ok ", teks)
	else:
		gagal += 1
		print("  GAGAL ", teks)


func bingkai(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	physics_frame.connect(_tiap)
	await process_frame
	var pilih := OS.get_cmdline_user_args()
	ok(ResourceLoader.exists("res://games/education_smp/assets/dunia/peta/desa/dunia.scn"), "aset dunia tersedia (scripts/smp-peta.sh)")
	_rujukan()
	for id in ["desa", "pantai", "kota"]:
		if pilih.is_empty() or id in pilih:
			await _peta(id)
	if pilih.is_empty() or "desa" in pilih:
		await _fitur()
	print("SMP DUNIA: %d ok, %d gagal" % [lulus, gagal])
	print("HASIL: ", "LULUS" if gagal == 0 else "GAGAL")
	quit(0 if gagal == 0 else 1)


## Tidak ada rujukan ke paket game lain pada skrip maupun sumber daya dunia.
func _rujukan() -> void:
	var buruk := []
	for f in DirAccess.get_files_at("res://games/education_smp/scripts/dunia"):
		if f.ends_with(".gd") and ("games/juragan" in FileAccess.get_file_as_string("res://games/education_smp/scripts/dunia/" + f) or "games/education_sd" in FileAccess.get_file_as_string("res://games/education_smp/scripts/dunia/" + f)):
			buruk.append(f)
	var antre := []
	for id in ["desa", "pantai", "kota"]:
		antre.append("res://games/education_smp/assets/dunia/peta/%s/dunia.scn" % id)
	for dir in ["res://games/education_smp/assets/dunia/model/", "res://games/education_smp/assets/tokoh/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".res"):
				antre.append(dir + f)
	var n := 0
	for p: String in antre:
		for q in ResourceLoader.get_dependencies(p):
			n += 1
			if not "games/education_smp/" in q or not ResourceLoader.exists(q.get_slice("::", 2) if "::" in q else q):
				buruk.append(p + " -> " + q)
	ok(buruk.is_empty(), "semua rujukan di dalam education_smp (%d rujukan, %d berkas) %s" % [n, antre.size(), str(buruk.slice(0, 3)) if not buruk.is_empty() else ""])


func _baru(id: String, ctx: Dictionary) -> int:
	D = load(JALUR).new()
	root.add_child(D)
	catat.clear()
	D.interaksi.connect(func(j: String, k: String) -> void: catat.append([j, k]))
	D.tempat_masuk.connect(func(k: String) -> void: catat.append(["masuk", k]))
	D.fokus.connect(func(t: String) -> void: catat.append(["fokus", t]))
	D.pemain_pulih.connect(func(_s: String) -> void: pulih += 1)
	var t := Time.get_ticks_msec()
	D.bangun(id, ctx)
	return Time.get_ticks_msec() - t


func _buang() -> void:
	_pantau = false
	D.queue_free()
	D = null
	await bingkai(4)


## Dipantau tiap langkah fisika: kendaraan yang bergerak tidak boleh menyentuh pemain; pemain tidak jatuh/tenggelam.
func _tiap() -> void:
	if not _pantau or D == null or D.pemain == null:
		return
	var p: Vector3 = D.posisi_pemain()
	y_min = minf(y_min, p.y)
	for m: Dictionary in D.lalu.mobil:
		var l: Vector3 = m.badan.global_transform.affine_inverse() * p
		if absf(l.y) > 2.0:
			continue
		var dx: float = maxf(absf(l.x) - m.d.lebar * 0.5, 0.0)
		var dz: float = maxf(maxf(-l.z - m.d.depan, l.z - m.d.belakang), 0.0)
		var d := Vector2(dx, dz).length()
		if m.v > 0.4:
			dekat_min = minf(dekat_min, d)
			if d < 0.20:
				tabrak += 1


func _peta(id: String) -> void:
	print("== peta ", id)
	var ms := _baru(id, {"hero": "putra", "mutu": 1, "jam": 9.0, "sepeda": true})
	ok(ms < 6000, "dibangun %d ms" % ms)
	await bingkai(20)
	var daftar: Array = D.daftar_tempat()
	ok(daftar.size() >= 18, "%d tempat" % daftar.size())
	var buruk := []
	for t: Dictionary in daftar:
		if not D._bebas(t.pos) or t.pos.y < D.pemain.air - 0.13:
			buruk.append(t.id)
		if t.npc != "" and not D.ada_tokoh(t.id):
			buruk.append(t.id + " tanpa warga")
		if t.npc != "" and t.pos.distance_to(t.npc_pos) > 3.6:
			buruk.append("%s jauh dari warga %.1f" % [t.id, t.pos.distance_to(t.npc_pos)])
	ok(buruk.is_empty(), "titik tempat bebas & warga ada %s" % str(buruk))
	# keliling: tempat terdekat berikutnya, benar-benar berjalan
	var sisa := daftar.duplicate()
	pulih = 0
	tabrak = 0
	dekat_min = INF
	y_min = INF
	_pantau = true
	var jarak := 0.0
	var waktu := 0.0
	var gagal_ke := []
	var masuk := {}
	for e in catat:
		if e[0] == "masuk":
			masuk[e[1]] = true
	var bicara_ok := 0
	var warga := 0
	while not sisa.is_empty():
		var p: Vector3 = D.posisi_pemain()
		sisa.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(p) < b.pos.distance_squared_to(p))
		var t: Dictionary = sisa.pop_front()
		var t0 := Engine.get_physics_frames()
		D.atur_tujuan(t.pos)
		catat.clear()
		if not await D.uji_jalan_ke(t.pos, 420.0):
			gagal_ke.append("%s: %s" % [t.id, D.uji_alasan])
			D.pindah(t.id)
		jarak += p.distance_to(D.posisi_pemain())
		waktu += (Engine.get_physics_frames() - t0) / 60.0
		await bingkai(12)
		await process_frame
		for e in catat:
			if e[0] == "masuk":
				masuk[e[1]] = true
		if t.npc != "":
			warga += 1
			catat.clear()
			D.aksi()
			for e in catat:
				if e[0] == "npc" and e[1] == t.id:
					bicara_ok += 1
			if catat.is_empty() or catat[-1] != ["npc", t.id]:
				print("     fokus lain di %s: %s %s" % [t.id, str(catat), D._teks])
	_pantau = false
	ok(gagal_ke.is_empty(), "berjalan ke semua %d tempat (±%d m lurus, %d detik main) %s" % [daftar.size(), jarak, waktu, str(gagal_ke) if not gagal_ke.is_empty() else ""])
	ok(masuk.size() == daftar.size(), "tempat_masuk %d/%d %s" % [masuk.size(), daftar.size(), str(daftar.filter(func(t: Dictionary) -> bool: return not masuk.has(t.id)).map(func(t: Dictionary) -> String: return t.id))])
	ok(bicara_ok == warga, "AKSI di tempat -> warga setempat %d/%d" % [bicara_ok, warga])
	ok(pulih == 0, "tanpa pemulihan darurat selama berjalan (%d)" % pulih)
	ok(tabrak == 0, "kendaraan bergerak tidak pernah menyentuh pemain (jarak terdekat %.2f m)" % dekat_min)
	ok(y_min > D.pemain.air - 0.6 and y_min > -3.0, "tidak jatuh/tenggelam (y terendah %.2f)" % y_min)
	await _di_tengah_jalan()
	await _buang()


## Pemain berdiri di tengah jalan lalu mondar-mandir: semua kendaraan harus berhenti, tidak menabrak.
func _di_tengah_jalan() -> void:
	tabrak = 0
	dekat_min = INF
	# kendaraan yang jalurnya bebas lampu merah sejauh 55 m
	var m: Dictionary = D.lalu.mobil[0]
	for q: Dictionary in D.lalu.mobil:
		if q.nj == 0 and q.v > 3.0 and (D.lalu.lampu == null or D.lalu.lampu.simpang.all(func(e: Dictionary) -> bool: return (int(e.j[0]) != 0 or not _di_depan(q, e.s[0])) and (int(e.j[1]) != 0 or not _di_depan(q, e.s[1])))):
			m = q
			break
	var s: float = m.s + 32.0 * m.arah
	D.pemain.taruh(D.jalur.lajur(s, m.arah) + Vector3.UP * 0.2)
	_pantau = true
	var berhenti := false
	for i in 1500:
		await physics_frame
		if i > 700 and i % 240 > 120:      # menyeberang bolak-balik mendadak
			D.pemain.yaw_kamera = 0.0
			var a: Vector3 = D.jalur.arah(s).cross(Vector3.UP) * (1.0 if (i / 240) % 2 == 0 else -1.0)
			D.kendali.arahan = Vector2(a.x, -a.z).rotated(-D.kamera.yaw)
		else:
			D.kendali.arahan = Vector2.ZERO
		for q: Dictionary in D.lalu.mobil:
			if q.v < 0.3 and i > 60 and q.badan.global_position.distance_to(D.posisi_pemain()) < 14.0:
				berhenti = true
	D.kendali.arahan = Vector2.ZERO
	_pantau = false
	if not berhenti:
		print("     kendaraan: v %.2f jarak %.1f; pemain %s" % [m.v, m.badan.global_position.distance_to(D.posisi_pemain()), D.posisi_pemain()])
	ok(berhenti and tabrak == 0, "kendaraan berhenti untuk pemain di jalan, tidak menabrak (terdekat saat bergerak %.2f m)" % dekat_min)


func _di_depan(m: Dictionary, s: float) -> bool:
	var g: float = D.jalur.beda(m.s, s) * m.arah
	return g > -5.0 and g < 50.0


func _fitur() -> void:
	print("== fitur")
	_baru("desa", {"hero": "putri", "mutu": 0, "jam": 16.0, "sepeda": true, "gaya": {"baju": "2f8f6b", "sepeda": "c23b2e"}})
	await bingkai(10)
	# lari, lompat, sepeda lewat kendali
	D.kendali.arahan = Vector2(0, 1)
	var a: Vector3 = D.posisi_pemain()
	await bingkai(60)
	var jalan := a.distance_to(D.posisi_pemain())
	D.kendali.lari = true
	a = D.posisi_pemain()
	await bingkai(60)
	var lari := a.distance_to(D.posisi_pemain())
	ok(jalan > 2.0 and lari > jalan * 1.4, "jalan %.1f m/dtk, lari %.1f m/dtk" % [jalan, lari])
	D.kendali.lari = false
	D.kendali.arahan = Vector2.ZERO
	await bingkai(30)
	var y0: float = D.posisi_pemain().y
	var y1 := y0
	D.kendali.lompat.emit()
	for i in 40:
		await physics_frame
		y1 = maxf(y1, D.posisi_pemain().y)
	ok(y1 - y0 > 0.7 and y1 - y0 < 1.6, "lompat %.2f m" % (y1 - y0))
	D.pindah("pasar")
	D.pemain.taruh(D.jalur.lajur(D.jalur.terdekat(D.posisi_pemain()), 1, 2.8), atan2(-D.jalur.arah(259.0).x, -D.jalur.arah(259.0).z))
	D.kamera.langsung()
	D.kendali.sepeda.emit()
	D.kendali.arahan = Vector2(0, 1)
	var cepat := 0.0
	for i in 200:
		await physics_frame
		cepat = maxf(cepat, D.pemain.laju())
	ok(D.pemain.bersepeda and cepat > 5.0, "bersepeda %.1f m/dtk" % cepat)
	D.kendali.arahan = Vector2.ZERO
	D.kendali.sepeda.emit()
	ok(not D.pemain.bersepeda, "turun dari sepeda")
	# tokoh & barang
	D.pindah("garasi")
	for k in ["raka", "naya", "bima", "putra", "putri", "putri_kerudung"]:
		D.tambah_tokoh(k, {"nama": k.capitalize(), "model": k, "tempat": "garasi", "tanda": "!"})
	var rapat := INF
	var hadap := true
	var pt: Vector3 = D.pos_tempat("garasi")
	for k in ["raka", "naya", "bima", "putra", "putri", "putri_kerudung"]:
		var w: Node3D = D._tokoh[k].node
		var h: Vector3 = (pt - w.global_position).normalized()
		hadap = hadap and h.dot(Vector3(-sin(w.arah), 0, -cos(w.arah))) > 0.8
		for q in ["raka", "naya", "bima", "putra", "putri", "putri_kerudung"]:
			if q != k:
				rapat = minf(rapat, w.global_position.distance_to(D._tokoh[q].node.global_position))
	ok(rapat > 1.1 and hadap, "6 tokoh menyebar (terdekat %.2f m) dan menghadap titik tempat" % rapat)
	D.atur_tanda("raka", "?")
	D.atur_tanda("naya", "")
	ok(D._tokoh.raka.tanda.text == "?" and D._tokoh.naya.tanda == null, "atur_tanda")
	D.bicara("raka", true)
	D.kendali.arahan = Vector2(0, 1)
	a = D.posisi_pemain()
	await bingkai(50)
	ok(a.distance_to(D.posisi_pemain()) < 0.3 and D.kamera._w > 0.9, "bicara: pemain diam, kamera membingkai")
	D.bicara("raka", false)
	D.kendali.arahan = Vector2.ZERO
	for i in 6:
		D.tambah_barang("b%d" % i, {"jenis": ["foto", "rahasia", "surat"][i % 3], "tempat": "sekolah", "label": "Benda %d" % i})
	var bagus := 0
	rapat = INF
	for i in 6:
		D.pemain.taruh(D._barang["b%d" % i].pos + Vector3.UP * 0.05)
		await bingkai(16)
		await process_frame
		catat.clear()
		D.aksi()
		var harap: String = ["foto", "rahasia", "barang"][i % 3]
		if catat.any(func(e: Array) -> bool: return e[0] == harap and e[1].begins_with("b")):
			bagus += 1
		for q in 6:
			if q != i:
				rapat = minf(rapat, D._barang["b%d" % i].pos.distance_to(D._barang["b%d" % q].pos))
	ok(bagus == 6 and rapat > 2.0, "barang/foto/rahasia bisa diambil %d/6, tersebar %.1f m" % [bagus, rapat])
	catat.clear()
	D.kendali.kamera.emit()
	ok(catat.size() == 1 and catat[0][0] == "foto", "tombol kamera -> foto")
	D.buang_barang("b0")
	D.buang_tokoh("bima")
	await bingkai(30)
	ok(not D.ada_barang("b0") and not D.ada_tokoh("bima"), "buang barang & tokoh")
	# ojek
	D.pemain.taruh(D._titik_bebas(D._tokoh.ojek.node.global_position + Vector3(0.9, 0, 0.9)))
	await bingkai(16)
	await process_frame
	catat.clear()
	D.aksi()
	ok(catat.any(func(e: Array) -> bool: return e == ["keluar", "ojek"]), "ojek -> keluar %s" % str(catat))
	# tujuan
	D.atur_tujuan(D.pos_tempat("pasar"))
	await bingkai(30)
	ok(D.jarak_tujuan() > 150.0 and D.peta_mini.garis.size() > 5 and D.penanda._jejak.multimesh.visible_instance_count > 5, "jejak & rute ke pasar %.0f m" % D.jarak_tujuan())
	D.atur_tujuan(null)
	ok(D.jarak_tujuan() < 0.0, "tujuan dihapus")
	# air: berjalan ke telaga tidak tenggelam
	D.pindah("telaga")
	pulih = 0
	y_min = INF
	_pantau = true
	for i in 500:
		var d: Vector3 = Vector3(55, 0, 62) - D.posisi_pemain()
		D.kendali.arahan = Vector2(d.x, -d.z).normalized().rotated(-D.kamera.yaw)
		await physics_frame
	_pantau = false
	D.kendali.arahan = Vector2.ZERO
	ok(y_min > 1.9, "tertahan di tepi telaga (kaki terendah %.2f, muka air 2,60)" % y_min)
	# pemulihan: dijatuhkan ke dalam air dan ke bawah peta
	D.pindah("telaga")
	await bingkai(60)
	D.pemain.global_position = Vector3(55, 0.5, 62)
	await bingkai(60)
	ok(D.posisi_pemain().y > 2.2, "keluar dari air dalam otomatis")
	D.pemain.global_position = Vector3(-100, -60, 200)
	await bingkai(120)
	ok(D.posisi_pemain().y > 1.0, "kembali dari bawah peta (y %.1f)" % D.posisi_pemain().y)
	# waktu, hujan, mutu, jeda
	D.atur_jam(19.0)
	D.atur_hujan(1.0, true)
	await bingkai(5)
	ok(D.suasana.malam and D._pendar != null and D.suasana.hujan > 0.9, "malam + lampu + hujan")
	for m in [2, 1, 0]:
		D.atur_mutu(m)
		await bingkai(3)
	ok(D.mutu == 0, "ganti mutu saat bermain")
	D.jeda(true)
	D.kendali.arahan = Vector2(0, 1)
	a = D.posisi_pemain()
	await bingkai(30)
	ok(a.distance_to(D.posisi_pemain()) < 0.01, "jeda")
	D.jeda(false)
	D.kendali.arahan = Vector2.ZERO
	# bangun ulang & bersih
	D.bangun("pantai", {"hero": "putri_kerudung", "mutu": 0})
	await bingkai(20)
	ok(D.id == "pantai" and D.ada_tempat("mercusuar"), "bangun ulang peta lain pada simpul yang sama")
	await _buang()
	await bingkai(5)
	var awal := [Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]
	for i in 2:
		_baru("kota", {"mutu": 0})
		await bingkai(6)
		await _buang()
	await bingkai(6)
	var akhir := [Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]
	ok(akhir[0] <= awal[0] and akhir[1] <= awal[1], "bersih saat dibuang (simpul %d -> %d, yatim %d -> %d)" % [awal[0], akhir[0], awal[1], akhir[1]])
