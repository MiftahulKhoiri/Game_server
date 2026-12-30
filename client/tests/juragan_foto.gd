extends SceneTree
## Tangkapan layar Juragan Cargo (alat pengembang, perlu tampilan/Xvfb).
## JC_FOTO=studio|peta|kartu|ikon|layar|main|radio  JC_OUT=/folder
## Contoh: godot --path client --rendering-driver opengl3 -s res://tests/juragan_foto.gd

const J := "res://games/juragan_cargo/"
var out := ""
var pt := OS.get_environment("JC_P") if OS.get_environment("JC_P") != "" else "desa"      # peta yang difoto


func _initialize() -> void:
	out = OS.get_environment("JC_OUT")
	await process_frame
	await call("_" + OS.get_environment("JC_FOTO"))
	quit()


func tunggu(n: int) -> void:
	for i in n:
		await process_frame


func ambil() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func simpan(nama: String, n := 6) -> void:
	await tunggu(n)
	(await ambil()).save_png("%s/%s.png" % [out, nama])
	print("foto ", nama, " draw=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tri=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))


func _dunia(jam := 8.6) -> Node3D:
	var w = load(J + "scripts/dunia.gd").new()
	root.add_child(w)
	w.muat(pt)
	w.suasana.jalan = false
	w.suasana.jam = jam
	w.suasana.terapkan()
	w.grafis(int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 1)
	return w


func _kam(fov := 62.0) -> Camera3D:
	var k := Camera3D.new()
	root.add_child(k)
	k.current = true
	k.near = 0.1
	k.far = 1500
	k.fov = fov
	return k


func _studio() -> void:
	var p = load(J + "scripts/pamer.gd").new()
	root.add_child(p)
	for id in OS.get_environment("JC_K").split(",") if OS.get_environment("JC_K") != "" else PackedStringArray(["badak", "tupai", "kerbau", "banteng", "gajah", "rusa", "kudanil"]):
		p.tampil(id, load(J + "scripts/data.gd").kendaraan(id).warna, 0.5)
		p._diam = -99.0
		await simpan(id + "_pamer", 30)


## Kendaraan di latar tembus pandang untuk ikon.
func _ikon() -> void:
	root.transparent_bg = true
	var t = load(J + "scripts/tampilan_kendaraan.gd").new()
	root.add_child(t)
	var D = load(J + "scripts/data.gd")
	t.siapkan(D.kendaraan("badak"), D.warna("merah"), false)
	t.bayangan.visible = false
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-42, 152, 0)
	l.light_energy = 1.5
	l.shadow_enabled = true
	root.add_child(l)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0, 0, 0, 0)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("c8d4e4")
	e.environment.ambient_light_energy = 0.9
	root.add_child(e)
	var k := _kam(34)
	k.look_at_from_position(Vector3(4.4, 1.5, -6.4), Vector3(0, 0.98, 0))
	await simpan("ikon_kendaraan", 8)


## Gambar kartu dan gambar atas untuk layar pilih peta (ikut paket).
func _kartu() -> void:
	var w = _dunia(7.6)
	var k := _kam(60)
	var s := float(OS.get_environment("JC_S")) if OS.get_environment("JC_S") != "" else 1010.0
	var b: Basis = w.jalur.basis_di(s)
	k.global_transform = Transform3D(b * Basis(Vector3.RIGHT, -0.12), w.jalur.lajur(s, 1) + Vector3.UP * 5.5)
	await tunggu(12)
	var im: Image = await ambil()
	im.save_jpg(ProjectSettings.globalize_path(J + "assets/peta/%s_kartu.jpg" % pt), 0.88)
	im.save_png(out + "/kartu.png")
	w.suasana.jam = 11.8
	w.suasana.env.fog_enabled = false
	w.suasana.terapkan()
	w.suasana.matahari.shadow_enabled = false
	for mi: GeometryInstance3D in w.peta.find_children("*", "GeometryInstance3D", true, false):
		var begin := mi.visibility_range_begin
		mi.visibility_range_begin = 0.0
		mi.visibility_range_end = 0.0
		if begin > 0.0:
			mi.visible = false
	var bt: Array = w.info.batas
	k.projection = Camera3D.PROJECTION_ORTHOGONAL
	k.far = 900
	# tiga petak digabung supaya tajam
	var lx: float = bt[2] - bt[0]
	var lz: float = bt[3] - bt[1]
	var px := 1536
	var pz := int(px * lz / lx)
	var hasil := Image.create(px, pz, false, Image.FORMAT_RGB8)
	var vs := Vector2(root.size)
	var n := 2
	k.size = lz / n
	var satu_x := lz / n * vs.x / vs.y
	var x: float = bt[0]
	while x < bt[2]:
		for j in n:
			k.look_at_from_position(Vector3(x + satu_x * 0.5, 420, bt[1] + (j + 0.5) * lz / n), Vector3(x + satu_x * 0.5, 0, bt[1] + (j + 0.5) * lz / n), Vector3.FORWARD)
			await tunggu(4)
			var q: Image = await ambil()
			q.convert(Image.FORMAT_RGB8)
			q.resize(int(round(satu_x / lx * px)), int(ceil(float(pz) / n)), Image.INTERPOLATE_LANCZOS)
			hasil.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(int(round((x - bt[0]) / lx * px)), int(j * pz / float(n))))
		x += satu_x
	hasil.save_jpg(ProjectSettings.globalize_path(J + "assets/peta/%s_atas.jpg" % pt), 0.86)
	hasil.save_png(out + "/atas.png")


func _peta() -> void:
	var w = _dunia()
	var kam := _kam()
	var pilih := OS.get_environment("JC_S").split(",", false)
	if pilih.is_empty():
		pilih = PackedStringArray(["30", "140", "330", "420", "560", "700", "820", "1000", "1150", "1400", "1650", "1850", "2050"])
	for t in pilih:
		var s := float(t)
		if t.contains(":"):      # cabang:s
			var j = w.jalan[int(t.split(":")[0])]
			s = float(t.split(":")[1])
			kam.global_transform = Transform3D(j.basis_di(s) * Basis(Vector3.RIGHT, -0.10), j.di(s) + Vector3.UP * 2.9)
			await simpan("peta_%s" % t.replace(":", "_"), 10)
			continue
		kam.global_transform = Transform3D(w.jalur.basis_di(s) * Basis(Vector3.RIGHT, -0.10), w.jalur.lajur(s, 1) + Vector3.UP * 2.9)
		await simpan("peta_%s" % t, 10)
	var tp: Dictionary = w.info.tempat.duplicate()
	tp.merge(w.info.umum)
	for t in OS.get_environment("JC_T").split(",", false):
		var q: Dictionary = tp[t]
		var p := Vector3(q.pos[0], q.pos[1], q.pos[2])
		var a := Vector3(q.arah[0], 0, q.arah[1])
		kam.look_at_from_position(p + a * (float(q.uk[1]) * 0.5 + 7) + a.cross(Vector3.UP) * 9 + Vector3.UP * 5, p + Vector3.UP * 1.2)
		await simpan("tempat_%s" % t, 8)


func _pasang_main() -> Node:
	var m = load(J + "main.tscn").instantiate()
	root.add_child(m)
	m.sp.gm = null
	m.sp.uang = 1450000
	root.msaa_3d = Viewport.MSAA_DISABLED
	return m


func _layar() -> void:
	var m := _pasang_main()
	await tunggu(3)
	m.layar.buka("menu")
	m.pamer._diam = -99.0
	await simpan("layar_1menu", 9)
	m.sp.pasang("badak", {"corak": 4, "warna2": "e6e6e2", "stiker": "REZEKI LANCAR", "bendera": true, "lampu_atap": true})
	m.sp.kondisi["badak"] = 57.0
	for n in OS.get_environment("JC_T").split(",") if OS.get_environment("JC_T") != "" else PackedStringArray(["toko", "garasi", "modifikasi", "servis", "hadiah", "peta", "lihat_peta", "pesanan", "radio", "atur", "tombol"]):
		m.layar.lihat = "banteng" if n == "toko" else "badak"
		m.layar.kelas = "truk" if n == "toko" else "pickup"
		m.layar.tab_modif = "corak"
		if n.begins_with("m_"):      # tiap tab modifikasi, dengan variasi terpasang
			m.sp.milik = ["badak", "rusa", "banteng", "gajah"]
			m.layar.lihat = {"m_ban": "badak", "m_bumper": "gajah", "m_lampu": "rusa", "m_terpal": "rusa"}.get(n, "banteng")
			m.sp.pasang(m.layar.lihat, {"ban": "tanah", "pelek": "bunga", "bumper": "tanduk", "lampu_samping": true, "lampu_bawah": true, "lampu_warna": "pelangi", "lampu_kabut": true, "klakson": "telolet_1", "punya": ["ban_tanah", "pelek_bunga", "bumper_tanduk", "lampu_samping", "lampu_bawah", "lampu_kabut", "klakson_telolet_1", "terpal_ikat"]})
			m.layar.tab_modif = n.substr(2)
			m.layar.buka("modifikasi")
			if OS.get_environment("JC_INFO") == "1":
				m.sp.atur.oleng_info = false
				m.layar._pilih_oleng(0.5)
				m.layar._info_oleng()
			for i in 14:
				m.pamer._process(0.15)
			await simpan("layar_" + n, 4)
			continue
		if n.begins_with("atur_"):      # tiap kelompok pengaturan
			m.layar.tab_atur = n.substr(5)
			m.layar.buka("atur")
			await simpan("layar_" + n, 6)
			continue
		if n in ["terpal", "toko_rusa", "toko_kudanil"]:      # layar dengan truk baru
			m.layar.lihat = "kudanil" if n == "toko_kudanil" else "rusa"
			m.layar.kelas = "truk"
			if n == "terpal" and not "rusa" in m.sp.milik:
				m.sp.milik.append("rusa")
			m.layar.tab_modif = "terpal"
			m.layar.buka("modifikasi" if n == "terpal" else "toko")
		else:
			m.layar.buka(n)
		m.pamer._yaw = 2.6 if n in ["modifikasi", "terpal"] else 0.55
		await simpan("layar_2" + n, 9)


func _taruh_dekat(g: Node, id: String, jauh: float) -> void:
	var tt: Dictionary = g.dunia.tempat(id)
	var j = g.dunia.jalan[int(tt.jalan)]
	var s: float = tt.s - jauh * g.rute.ruas[-1][3]
	g.k.taruh(j.lajur(s, g.rute.ruas[-1][3]), j.basis_di(s, g.rute.ruas[-1][3]))


func _tunggu_dialog(g: Node) -> void:
	for i in 300:
		await process_frame
		if g.dialog.visible:
			return


## Bermain sungguhan: sopir otomatis menyelesaikan satu misi, dialog dan HUD difoto. JC_M = misi.
func _main() -> void:
	var m := _pasang_main()
	m.sp.dipakai = OS.get_environment("JC_K") if OS.get_environment("JC_K") != "" else "badak"
	m.sp.atur.cuaca = "cerah"
	m.sp.atur.grafis = int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 0
	m.terapkan()
	root.scaling_3d_scale = 1.0
	await tunggu(2)
	await m.mulai(pt, OS.get_environment("JC_M") if OS.get_environment("JC_M") != "" else "galon_1")
	root.scaling_3d_scale = 1.0
	var g = m.main_kini
	g.dunia.suasana.jam = 8.4
	await simpan("main_1awal", 20)
	var S = load(J + "scripts/sopir.gd")
	for bagian in ["ambil", "antar"]:
		var id: String = g.tujuan()
		await tunggu(20)
		_taruh_dekat(g, id, 45.0)
		await tunggu(20)
		var sp = S.new()
		sp.ikuti(g.rute.titik(2.0, 1.4))
		g.sopir = sp
		await tunggu(50)
		await simpan("main_2%s_jalan" % bagian)
		if bagian == "antar" and OS.get_environment("JC_T") == "":
			g._ketuk("kamera")
			await simpan("main_2kabin", 20)
			g._ketuk("kamera")
			g._ketuk("kamera")
		g.sopir = null
		g.masukan = false
		var t: Transform3D = g.dunia.parkir(id)
		g.k.gas = 0.0
		g.k.taruh(t.origin, t.basis)
		await _tunggu_dialog(g)
		await simpan("main_3%s_dialog" % bagian, 60)
		g.dialog.lewati()
		await tunggu(10)
		g.dialog.pilih(0)
		await simpan("main_4%s" % bagian, 60)
		for i in 600:
			await process_frame
			if g.keadaan in ["ke_tujuan", "bebas"]:
				break
	if OS.get_environment("JC_T") != "":
		return
	await simpan("main_5selesai", 20)
	g.buka_peta()
	await simpan("main_6peta", 10)
	g.tutup_peta()
	g.dunia.suasana.jam = 19.2
	g.lampu = true
	g.dunia.suasana.atur_hujan(0.0, true)
	g.ke_jalan()
	await simpan("main_8malam", 60)
	g.dunia.suasana.jam = 15.0
	g.dunia.suasana.atur_hujan(1.0, true)
	await simpan("main_9hujan", 60)


## Ukur draw call dan segitiga saat bermain (HUD, kendaraan, lalu lintas, hewan) di banyak tempat, dua mutu.
## Radio: tombol + judul saat bermain, jeda, layar Radio, dan Atur tombol.
func _radio() -> void:
	var m := _pasang_main()
	m.sp.atur.cuaca = "cerah"
	m.sp.atur.grafis = int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 0
	m.terapkan()
	root.scaling_3d_scale = 1.0
	await tunggu(2)
	await m.mulai(pt, "galon_1")
	root.scaling_3d_scale = 1.0
	await tunggu(30)
	m.main_kini._ketuk("radio")
	m.main_kini.hud.lagu("Berangkat Antar Barang", 60.0)
	await simpan("radio_1main", 9)
	m.jeda()
	await simpan("radio_2jeda", 9)
	m.layar._buka_radio()
	await simpan("radio_3layar", 9)
	m.layar.buka("tombol")
	await simpan("radio_4tombol", 9)


func _ukur() -> void:
	var m := _pasang_main()
	m.sp.dipakai = OS.get_environment("JC_K") if OS.get_environment("JC_K") != "" else "badak"
	if OS.get_environment("JC_V") == "semua":      # semua variasi yang bisa dipakai bersamaan
		m.sp.pasang(m.sp.dipakai, {"ban": "tanah", "pelek": "jaring", "bumper": "lampu", "bendera": true, "stiker": "ANAK DESA", "corak": 4, "lampu_atap": true, "lampu_kabut": true, "lampu_samping": true, "lampu_bawah": true, "lampu_warna": "pelangi", "lampu_gaya": 2, "klakson": "telolet_3", "terpal": "segitiga"})
	m.sp.atur.grafis = 0
	m.terapkan()
	await tunggu(2)
	await m.mulai(pt, load(J + "scripts/data.gd").misi_peta(pt)[0].id)
	var g = m.main_kini
	g.dunia.suasana.jam = 9.0
	g.masukan = false
	for mt in [0, 1] if OS.get_environment("JC_G") == "" else [int(OS.get_environment("JC_G"))]:
		m.sp.atur.grafis = mt
		m.terapkan()
		root.scaling_3d_scale = 1.0
		await tunggu(5)
		var semua := {}
		var titik := [["desa barat", 0, 30.0], ["desa ramai", 0, 160.0], ["depan pasar", 0, 245.0], ["jembatan", 0, 380.0], ["tikungan bukit", 0, 720.0], ["puncak", 0, 1150.0], ["turunan", 0, 1500.0], ["desa timur", 0, 2060.0], ["dusun", 1, 30.0], ["lapangan", 1, 110.0], ["kebun apel", 4, 40.0], ["kebun sayur", 5, 40.0]]
		if pt != "desa":
			titik = []
			for x in range(20, int(g.dunia.jalur.panjang), 170):
				titik.append(["utama %d" % x, 0, float(x)])
			for x in range(1, g.dunia.jalan.size()):
				titik.append(["cabang %d" % x, x, g.dunia.jalan[x].panjang * 0.5])
		for q in titik:
			var hasil := [0, 0]
			for arah in [1, -1]:
				g.k.taruh(g.dunia.jalan[q[1]].lajur(q[2], arah), g.dunia.jalan[q[1]].basis_di(q[2], arah))
				g.kamera.kejut()
				await tunggu(12)
				await RenderingServer.frame_post_draw
				hasil[0] = maxi(hasil[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				hasil[1] = maxi(hasil[1], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			print("ukur %s %s: draw %d, segitiga %d" % [["Hemat", "Seimbang"][mt], q[0], hasil[0], hasil[1]])
			if mt == 0:
				await simpan("ukur_" + q[0].replace(" ", "_"), 1)


## Kartu pesanan: kendaraan bermuatan di tempat pengambilannya -> assets/kartu/<muatan>.jpg
func _kartumisi() -> void:
	var D = load(J + "scripts/data.gd")
	var w = _dunia(9.4)
	w.grafis(2)
	var kam := _kam(40)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(J + "assets/kartu"))
	var daftar := {"pantai": [["ikan", "tpi", "badak", 12, "biru"], ["garam", "tambak_garam", "kerbau", 16, "merah"], ["kelapa", "kebun_kelapa", "badak", 10, "kuning"], ["rumput_laut", "rumput_laut", "tupai", 10, "putih"], ["barang", "pelabuhan", "banteng", 14, "merah"], ["jaring", "toko_alat", "tupai", 10, "hijau"]],
		"gunung": [["kol", "kebun_kol", "rusa", 60, "merah"], ["kentang", "kebun_kentang", "badak", 12, "hijau"], ["teh", "pabrik_teh", "kudanil", 60, "toska"], ["susu", "peternakan", "kerbau", 12, "putih"], ["pupuk", "kios_tani", "tupai", 12, "kuning"]],
		"kota": [["perabot", "mebel", "kerbau", 8, "putih"], ["elektronik", "elektronik", "tupai", 9, "biru"], ["paket", "kantor_paket", "tupai", 16, "oranye"], ["minuman", "pabrik_minuman", "banteng", 40, "merah"]]}
	for q in daftar[pt] if daftar.has(pt) else [["sayur", "kebun_sayur", "badak", 12, "hijau"], ["apel", "kebun_apel", "kerbau", 24, "merah"], ["galon", "depot_air", "tupai", 12, "biru"], ["kayu", "gergaji", "badak", 6, "oranye"], ["bata", "bata_gito", "kerbau", 24, "putih"],
			["sembako", "gudang", "kerbau", 16, "kuning"], ["semen", "toko_bangunan", "banteng", 30, "hijau"], ["bambu", "gergaji", "badak", 5, "merah"]]:
		var k = load(J + "scripts/kendaraan.gd").new()
		var d: Dictionary = D.kendaraan(q[2])
		k.siapkan(d)
		root.add_child(k)
		var tm = load(J + "scripts/tampilan_kendaraan.gd").new()
		k.add_child(tm)
		tm.siapkan(d, D.warna(q[4]))
		var mu = load(J + "scripts/muatan.gd").new()
		k.add_child(mu)
		mu.isi(k, d.bak, q[0], D.muatan(q[0]), q[3])
		var t: Transform3D = w.parkir(q[1])
		k.taruh(t.origin, t.basis)
		tm.buka_pintu = true
		for i in 40:
			await physics_frame
			tm.perbarui(k, 0.05)
			tm.pintu(0.05)
		var a := Vector3(w.tempat(q[1]).arah[0], 0, w.tempat(q[1]).arah[1])
		var o: Vector3 = k.global_position
		var bl: Vector3 = k.global_transform.basis.z
		if q[0] in ["teh", "susu", "pupuk"]:      # umbul di depan: ambil dari sisi bangunan
			a = -a * 0.75
		kam.look_at_from_position(o + bl * (d.ukuran[2] * 0.95 + 1.6) + a * (d.ukuran[2] * 0.62 + 1.0) + Vector3.UP * 2.9, o + bl * 0.4 + Vector3.UP * 1.0)
		await tunggu(6)
		var im: Image = await ambil()
		im.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		im.save_jpg(ProjectSettings.globalize_path(J + "assets/kartu/%s.jpg" % q[0]), 0.88)
		im.save_png(out + "/kartu_%s.png" % q[0])
		k.queue_free()
		await tunggu(2)


## Rincian draw call per bagian di desa ramai.
func _rinci() -> void:
	var m := _pasang_main()
	m.sp.atur.grafis = 0
	m.terapkan()
	await tunggu(2)
	await m.mulai(pt, load(J + "scripts/data.gd").misi_peta(pt)[0].id)
	var g = m.main_kini
	g.dunia.suasana.jam = 9.0
	g.masukan = false
	var ls := OS.get_environment("JC_S").split(":") if ":" in OS.get_environment("JC_S") else PackedStringArray(["0", "160"])
	var jl = g.dunia.jalan[int(ls[0])]
	var ar := -1 if OS.get_environment("JC_ARAH") == "-1" else 1
	g.k.taruh(jl.lajur(float(ls[1]), ar), jl.basis_di(float(ls[1]), ar))
	g.kamera.kejut()
	await tunggu(30)
	await _catat("semua")
	for q in [["hud", g.hud], ["peta mini", g.hud.peta], ["lalu lintas", g.lalu], ["kendaraan", g.tampilan], ["hewan", g.hewan], ["warga", g.keramaian], ["penanda", g.penanda], ["dunia", g.dunia.peta]]:
		q[1].visible = false
		await _catat("tanpa " + q[0])
		q[1].visible = true
	for n in ["Medan", "Jalan", "Besar", "Kecil", "Rumah", "Rumahj", "Dekat", "Rendah", "Jauh", "Teras", "Gunung", "Air", "AirSawah", "KakiLangit"]:
		var q: Node3D = g.dunia.peta.find_child(n, false, false)
		if q == null:
			print("tidak ada ", n)
			continue
		q.visible = false
		await _catat("tanpa " + n)
		q.visible = true


func _catat(n: String) -> void:
	await tunggu(3)
	await RenderingServer.frame_post_draw
	print("rinci ", n, " draw=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tri=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))


## Barisan semua warga, lalu hewan di padang.
func _orang() -> void:
	var w := _dunia(9.0)
	var kam := _kam(38)
	var o: Vector3 = w.pos_tempat("pasar") + Vector3(0, 0, 0)
	var t: Dictionary = w.tempat("pasar")
	var a := Vector3(t.arah[0], 0, t.arah[1])
	var kn := a.cross(Vector3.UP)
	var n := ["bapak", "bapak_b", "bapak_c", "ibu", "ibu_b", "nenek", "bu_sayur", "bu_pasar", "pemuda", "petugas", "penjaga", "tukang", "tukang_b", "petani", "petani_b", "mandor", "mandor_b", "anak_a", "anak_b", "anak_c"]
	var W = load(J + "scripts/warga.gd")
	for i in n.size():
		var q = W.new()
		root.add_child(q)
		q.siapkan(n[i], atan2(-a.x, -a.z))
		q.position = o + a * 6.0 + kn * ((i % 7) * 0.85 - 2.55) + a * -1.0 * 0.0 + Vector3.UP * 0.0
		q.set_meta("b", i / 7)
		q.dari_dekat(true)
		if i % 7 == 2:
			q.bicara = 99.0
		if i % 7 == 5:
			q.lambai = 99.0
	for b in 3:
		for c in root.get_children():
			if c.has_meta("b"):
				c.visible = c.get_meta("b") == b
		kam.look_at_from_position(o + a * 12.4 + Vector3.UP * 1.45, o + a * 6.0 + Vector3.UP * 0.95)
		await simpan("orang_%d" % b, 40)


func _hewan() -> void:
	var w := _dunia(9.0)
	w.grafis(0)
	var kam := _kam(45)
	var h = load(J + "scripts/hewan.gd").new()
	root.add_child(h)
	h.siapkan(w, null, null, 1)
	for i in w.info.gembala.size():
		var g: Array = w.info.gembala[i]
		var o := Vector3(g[0], g[1], g[2])
		var e: Dictionary = h.ekor[i * 6]
		kam.look_at_from_position(e.p + Vector3(5.5, 2.0, 4.5), e.p + Vector3(0, 0.6, 0))
		await simpan("hewan_%d" % i, 40)
		kam.look_at_from_position(e.p + Vector3(5.5, 2.0, 4.5), e.p + Vector3(0, 0.6, 0))
		await simpan("hewan_%d" % i, 2)
	for e: Dictionary in h.ekor:
		if e.jenis == "ayam":
			kam.look_at_from_position(e.p + Vector3(1.6, 0.8, 1.4), e.p + Vector3(0, 0.2, 0))
			await simpan("hewan_ayam", 20)
			break
	kam.look_at_from_position(h.burung[1].p + Vector3(3, -1, 3), h.burung[1].p)
	await simpan("hewan_burung", 2)
	var kd: Dictionary = w.info.umum.kandang
	var ps := Vector3(kd.pos[0], kd.pos[1], kd.pos[2])
	var a := Vector3(kd.arah[0], 0, kd.arah[1])
	kam.look_at_from_position(ps + a * 11.0 + a.cross(Vector3.UP) * 5.0 + Vector3.UP * 3.0, ps + Vector3.UP * 0.8)
	await simpan("hewan_kandang", 20)


func _malam() -> void:
	var m := _pasang_main()
	for mt in [0, 1]:
		m.sp.atur.grafis = mt
		m.sp.atur.cuaca = "cerah"
		m.terapkan()
		if m.main_kini == null:
			await tunggu(2)
			await m.mulai(pt, load(J + "scripts/data.gd").misi_peta(pt)[0].id)
		root.scaling_3d_scale = 1.0
		var g = m.main_kini
		g.masukan = false
		g.dunia.suasana.jam = 19.3
		g.lampu = true
		g.k.taruh(g.dunia.jalur.lajur(160.0, 1), g.dunia.jalur.basis_di(160.0))
		g.kamera.kejut()
		await simpan("malam_%d" % mt, 50)
		print("sorot ", g.tampilan.sorot.visible, " ", g.tampilan.sorot.global_position, " ", g.k.global_position, " bola ", g.dunia._bola.size())
		g.k.taruh(g.dunia.jalur.lajur(1300.0, 1), g.dunia.jalur.basis_di(1300.0))
		g.kamera.kejut()
		await simpan("malam_%d_bukit" % mt, 30)
		if mt == 0:
			g.kamera.ganti()
			await simpan("malam_%d_kabin" % mt, 20)
			g.kamera.ganti()
			g.kamera.ganti()
			g.dunia.suasana.jam = 14.0
			g.lampu = false
			g.dunia.suasana.atur_hujan(1.0, true)
			g.k.taruh(g.dunia.jalur.lajur(160.0, 1), g.dunia.jalur.basis_di(160.0))
			g.kamera.kejut()
			await simpan("malam_hujan", 40)
			g.dunia.suasana.atur_hujan(0.0, true)


## Foto indah: beberapa waktu dan tempat, mutu JC_G (bawaan Tinggi), tanpa HUD bila JC_T=1.
func _indah() -> void:
	var m := _pasang_main()
	m.sp.atur.grafis = int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 2
	m.sp.atur.cuaca = "cerah"
	m.sp.atur.petunjuk = true
	await tunggu(2)
	await m.mulai(pt, load(J + "scripts/data.gd").misi_peta(pt)[0].id)
	m.terapkan()
	root.scaling_3d_scale = 1.0
	var g = m.main_kini
	g.masukan = false
	var daftar: Array = {"desa": [["dusun", 15.0, 1, 30.0, 1], ["malam", 20.0, 0, 130.0, 1], ["hujan", 14.0, 0, 330.0, 1], ["bukit", 16.6, 0, 1420.0, 1]],
		"pantai": [["pesisir", 9.0, 0, 1850.0, 1], ["jembatan", 16.8, 0, 1975.0, 1], ["mercusuar", 10.5, 3, 40.0, 1], ["pelabuhan", 15.0, 2, 70.0, 1], ["malam", 20.0, 0, 215.0, 1], ["nelayan", 7.2, 1, 40.0, 1]],
		"gunung": [["kota_kecil", 8.4, 0, 60.0, 1], ["tanjakan", 9.0, 0, 760.0, 1], ["teh", 7.0, 3, 60.0, 1], ["jembatan", 15.8, 0, 1720.0, 1], ["teras", 9.6, 2, 60.0, 1], ["malam", 19.8, 0, 180.0, 1], ["hujan", 14.0, 0, 2300.0, 1], ["kabut", 6.6, 0, 1500.0, 1]],
		"kota": [["simpang", 9.5, 0, 118.0, 1], ["bundaran", 10.5, 0, 395.0, 1], ["layang", 15.5, 0, 1015.0, 1], ["bawah_layang", 9.0, 2, 470.0, 1], ["malam", 19.6, 1, 180.0, 1], ["hujan", 14.0, 2, 120.0, 1]]}[pt]
	for q in daftar:
		g.dunia.suasana.jam = q[1]
		g.dunia.suasana.jalan = false
		g.lampu = q[1] > 18.0
		g.dunia.suasana.atur_hujan(1.0 if q[0] == "hujan" else 0.0, true)
		g.k.taruh(g.dunia.jalan[q[2]].lajur(q[3], q[4]), g.dunia.jalan[q[2]].basis_di(q[3], q[4]))
		g.kamera.kejut()
		g.kamera.geser = Vector2(0.45, 0.0)
		g.hud.visible = OS.get_environment("JC_T") != "1"
		g.hud._pesan.visible = false
		await simpan("indah_" + q[0], 14 if pt in ["desa", "gunung"] else 40)


## Enam sisi kubus dari halaman garasi, sore hari, untuk latar ruang pamer. Jalankan dengan jendela persegi 1024x1024.
func _panorama() -> void:
	var w := _dunia(16.0)
	w.grafis(2)
	root.msaa_3d = Viewport.MSAA_4X
	var t: Dictionary = w.tempat("garasi")
	var b := Basis.looking_at(Vector3(t.arah[0], 0, t.arah[1]), Vector3.UP)      # -Z = ke jalan
	w.suasana.set_process(false)      # matahari dari depan supaya muka garasi dan papannya terang
	w.suasana.matahari.look_at_from_position(Vector3.ZERO, b * Vector3(0.60, -0.52, 0.61), Vector3.UP)
	w.suasana.matahari.light_color = Color("ffd49a")
	w.suasana.matahari.light_energy = 1.7
	var o: Vector3 = w.pos_tempat("garasi") + b * Vector3(0.0, 1.45, -13.0)
	var k := _kam(90)
	for q in [["depan", 0.0, 0.0], ["kanan", -PI * 0.5, 0.0], ["belakang", PI, 0.0], ["kiri", PI * 0.5, 0.0], ["atas", 0.0, PI * 0.5], ["bawah", 0.0, -PI * 0.5]]:
		k.global_transform = Transform3D(b * Basis(Vector3.UP, q[1]) * Basis(Vector3.RIGHT, q[2]), o)
		await simpan("pano_" + q[0], 8)


## Peta dari udara (JC_U="x,y,z,tx,ty,tz;..."), kabut dimatikan.
func _udara() -> void:
	var w := _dunia(10.0)
	w.suasana.jarak_kabut = 0.25
	w.suasana.terapkan()
	for mi: GeometryInstance3D in w.peta.find_children("*", "GeometryInstance3D", true, false):
		var b := mi.visibility_range_begin
		mi.visibility_range_begin = 0.0
		mi.visibility_range_end = 0.0
		if b > 0.0:
			mi.visible = false
	var k := _kam(55)
	k.far = 3000
	var i := 0
	for u in OS.get_environment("JC_U").split(";", false):
		var q := u.split_floats(",")
		k.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
		await simpan("udara_%d" % i, 8)
		i += 1


## Lebar jalan: dua truk Gajah berpapasan di titik tetap (sama sebelum dan sesudah pelebaran). JC_NAMA = awalan berkas.
func _lebar() -> void:
	var w := _dunia(9.4)
	var k := _kam(50)
	var D = load(J + "scripts/data.gd")
	var truk := []
	for i in 2:
		var t = load(J + "scripts/tampilan_kendaraan.gd").new()
		root.add_child(t)
		t.siapkan(D.kendaraan("gajah"), D.warna(["oranye", "biru"][i]), false)
		truk.append(t)
	for q in {"desa": [[0, 160.0], [0, 720.0], [1, 70.0], [0, 330.0]], "pantai": [[0, 215.0], [0, 1960.0], [1, 60.0], [0, 700.0]], "kota": [[0, 60.0], [1, 200.0], [2, 300.0], [3, 60.0]], "gunung": [[0, 160.0], [0, 700.0], [0, 1300.0], [1, 70.0]]}[pt]:
		var j = w.jalan[q[0]]
		var s: float = q[1]
		for i in 2:
			var ar := 1 if i == 0 else -1
			truk[i].transform = Transform3D(j.basis_di(s, ar), j.lajur(s, ar, float(j.lebar) * 0.25) + Vector3.UP * 0.03)
		k.look_at_from_position(j.di(s - 15.0) + Vector3.UP * 5.2, j.di(s) + Vector3.UP * 0.8)
		await simpan("%s_%s_%d_%d" % [OS.get_environment("JC_NAMA"), pt, q[0], int(s)], 10)


## Ukuran sesungguhnya tiap kendaraan (termasuk spion).
func _ukuran() -> void:
	for d: Dictionary in load(J + "scripts/data.gd").json("kendaraan").kendaraan:
		var a: AABB = load(J + "assets/model/%s_bodi.res" % d.id).get_aabb()
		print("ukuran %s: lebar bodi %.2f, dengan spion %.2f, tinggi %.2f, panjang %.2f" % [d.id, d.ukuran[0], a.size.x, a.end.y, a.size.z])


## Satu kendaraan dari semua sisi di halaman garasi: depan, samping, belakang, kabin, malam, pintu boks. JC_K = kendaraan.
func _sisi() -> void:
	var w := _dunia(9.2)
	w.grafis(1)
	var kam := _kam(42)
	var D = load(J + "scripts/data.gd")
	for id in OS.get_environment("JC_K").split(","):
		var d: Dictionary = D.kendaraan(id)
		var k = load(J + "scripts/kendaraan.gd").new()
		k.siapkan(d)
		root.add_child(k)
		var t = load(J + "scripts/tampilan_kendaraan.gd").new()
		k.add_child(t)
		t.siapkan(d, D.warna(d.warna))
		var mu = load(J + "scripts/muatan.gd").new()
		k.add_child(mu)
		var isi_ := OS.get_environment("JC_M") if OS.get_environment("JC_M") != "" else "sayur"
		var jml := int(OS.get_environment("JC_J")) if OS.get_environment("JC_J") != "" else 60
		var tp := OS.get_environment("JC_TP")
		mu.isi(k, d.bak, isi_, D.muatan(isi_), jml, tp != "")
		t.terpal({"terpal": tp, "terpal_warna": OS.get_environment("JC_TW") if OS.get_environment("JC_TW") != "" else "1c5796", "terpal_motif": int(OS.get_environment("JC_TM"))}, mu.barang.map(func(q: Dictionary) -> Vector3: return q.slot), mu._ukuran)
		var tt: Transform3D = w.parkir("lapangan") if false else w.parkir("kebun_sayur")
		k.taruh(tt.origin, tt.basis)
		for i in 60:
			await physics_frame
			t.perbarui(k, 0.05)
		var o: Vector3 = k.global_position + Vector3.UP * 1.45
		var b: Basis = k.global_transform.basis
		for q in [["depan", Vector3(4.6, 0.9, -8.6)], ["samping", Vector3(10.6, 0.7, 0)], ["belakang", Vector3(-5.4, 1.6, 9.0)]]:
			kam.look_at_from_position(o + b * q[1], o)
			await simpan("sisi_%s%s_%s" % [id, OS.get_environment("JC_TP"), q[0]], 6)
		t.buka_pintu = true
		t.sein = 2
		for i in 40:
			t.pintu(0.05)
		t.lampu(true, true, false, 0.05)
		kam.look_at_from_position(o + b * Vector3(-1.8, 0.9, 8.4), o + b * Vector3(0, 0.1, 1.0))
		await simpan("sisi_%s%s_buka" % [id, OS.get_environment("JC_TP")], 6)
		t.buka_pintu = false
		var m: Array = d.kamera.mata
		kam.fov = 77.0
		kam.global_transform = Transform3D(b * Basis(Vector3.RIGHT, -0.13), k.to_global(Vector3(m[0] * 0.86, m[1] + 0.035, m[2] + 0.10)))
		await simpan("sisi_%s%s_kabin" % [id, OS.get_environment("JC_TP")], 6)
		kam.fov = 42.0
		k.queue_free()
		await tunggu(2)


## Truk oleng sungguhan: disetir bergantian kiri-kanan, difoto saat badan miring. JC_OL = 0.5 (Sedang) atau 1 (Kuat).
func _oleng() -> void:
	var w := _dunia(9.0)
	w.grafis(1)
	var kam := _kam(44)
	var D = load(J + "scripts/data.gd")
	var d: Dictionary = D.kendaraan("rusa")
	var kuat := float(OS.get_environment("JC_OL")) if OS.get_environment("JC_OL") != "" else 1.0
	var tp := OS.get_environment("JC_TP") if OS.get_environment("JC_TP") != "" else "segitiga"
	var k = load(J + "scripts/kendaraan.gd").new()
	k.siapkan(d)
	root.add_child(k)
	var t = load(J + "scripts/tampilan_kendaraan.gd").new()
	k.add_child(t)
	t.siapkan(d, D.warna(d.warna))
	var mu = load(J + "scripts/muatan.gd").new()
	k.add_child(mu)
	mu.isi(k, d.bak, "kol", D.muatan("kol"), 60, tp != "tanpa")
	t.terpal({"terpal": tp, "terpal_warna": "1c5796", "terpal_motif": 1}, mu.barang.map(func(q: Dictionary) -> Vector3: return q.slot), mu._ukuran)
	t.oleng = kuat
	var j = w.jalur
	var nomor := 0
	for arah in ["belakang", "depan"]:
		k.taruh(j.di(160.0), j.basis_di(160.0))
		for i in 30:
			await physics_frame
		k.linear_velocity = -k.global_transform.basis.z * 10.0
		k.gigi = 3
		var jam := 0.0
		while jam < 8.0:
			await physics_frame
			jam += 1.0 / 60.0
			k.gas = 0.35
			k.stir = 0.42 * signf(cos(jam * TAU / 2.4))
			t.perbarui(k, 1.0 / 60.0)
			mu.transform = t.ayun.transform
			var o: Vector3 = k.global_position + Vector3.UP * 1.5
			var b := Basis.looking_at(-k.global_transform.basis.z * Vector3(1, 0, 1), Vector3.UP)
			kam.look_at_from_position(o + b * (Vector3(-2.2, 1.0, 10.5) if arah == "belakang" else Vector3(2.4, 0.4, -10.5)), o)
			if jam > 1.3 and absf(t._miring) > deg_to_rad(1.0 + 6.0 * (kuat - 0.4)):
				print("oleng %s %.1f derajat" % [arah, rad_to_deg(t._miring)])
				k.freeze = true
				await simpan("oleng_%s_%s" % [str(kuat).replace(".", ""), arah], 4)
				k.freeze = false
				break


## Kamera percakapan di semua tempat satu peta (memeriksa halangan). Hasil: dialog_<tempat>.png
func _dialogsemua() -> void:
	var m := _pasang_main()
	m.sp.dipakai = "rusa"
	m.sp.atur.cuaca = "cerah"
	m.sp.atur.grafis = 0
	m.terapkan()
	await tunggu(2)
	await m.mulai(pt, "")
	var g = m.main_kini
	g.dunia.suasana.jam = 9.4
	for id: String in g.dunia.info.tempat:
		if not g.warga.has(id) or id in ["garasi"]:
			continue
		var t: Transform3D = g.dunia.parkir(id)
		g.k.taruh(t.origin, t.basis)
		await tunggu(3)
		if g.dialog.visible:
			g.dialog.visible = false
		g._bicara(id, [id], [["Baik", func() -> void: pass]])
		if id == "pasar":
			g.dialog.syarat = [["Barang utuh", true], ["Tidak ada yang jatuh", true], ["Tepat waktu", false]]
		await simpan("dialog_" + id, 5)
		g._tutup_bicara(id)


## Pratinjau variasi tiap kendaraan: JC_K daftar kendaraan, JC_V daftar gaya "ban=raya+pelek=bintang;bumper=krom". JC_JAM jam.
func _variasi() -> void:
	var w := _dunia(float(OS.get_environment("JC_JAM")) if OS.get_environment("JC_JAM") != "" else 9.2)
	w.grafis(int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 1)
	var kam := _kam(34)
	var D = load(J + "scripts/data.gd")
	var nomor := 0
	for id in OS.get_environment("JC_K").split(","):
		var d: Dictionary = D.kendaraan(id)
		for v in OS.get_environment("JC_V").split(";"):
			var g := {}
			for q in v.split("+", false):
				var e := q.split("=")
				g[e[0]] = true if e.size() == 1 else (int(e[1]) if e[1].is_valid_int() else e[1])
			var k = load(J + "scripts/kendaraan.gd").new()
			k.siapkan(d)
			root.add_child(k)
			var t = load(J + "scripts/tampilan_kendaraan.gd").new()
			k.add_child(t)
			t.hemat = OS.get_environment("JC_G") == "0"
			t.siapkan(d, D.warna(d.warna))
			t.gaya(g)
			t.redup(1.0 if w.suasana.gelap() else 0.0)
			var tt: Transform3D = w.parkir("kebun_sayur")
			k.taruh(tt.origin, tt.basis)
			for i in 40:
				await physics_frame
				t.perbarui(k, 0.05)
			t.lampu(w.suasana.gelap(), false, false, 0.05)
			var o: Vector3 = k.global_position + Vector3.UP * 0.95
			var b: Basis = k.global_transform.basis
			var pj: float = d.ukuran[2]
			kam.look_at_from_position(o + b * Vector3(pj * 0.85 + 1.0, 0.35, -pj * 0.95 - 1.2), o + b * Vector3(0, 0.1, -0.3))
			await simpan("var_%s_%d" % [id, nomor], 5)
			nomor += 1
			k.queue_free()
			await tunggu(1)


## Gambar kecil tiap pilihan modifikasi dari model aslinya -> assets/ikon/var/<id>.png (latar bening).
## Yang sudah ada dilewati; JC_ULANG=1 atau JC_T=id,id untuk membuat ulang.
func _ikonvar() -> void:
	var D = load(J + "scripts/data.gd")
	var V = load(J + "scripts/variasi.gd")
	var T = load(J + "scripts/tampilan_kendaraan.gd")
	var f := ProjectSettings.globalize_path(J + "assets/ikon/var/")
	var vp := SubViewport.new()
	vp.size = Vector2i(480, 352)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.62, 0.70)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.90, 1.0)
	env.ambient_light_energy = 0.75
	var sk := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load(J + "assets/peta/pamer.jpg")
	sk.sky_material = pm
	env.sky = sk
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var kam := Camera3D.new()
	kam.environment = env
	kam.fov = 30.0
	vp.add_child(kam)
	kam.current = true
	var mh := DirectionalLight3D.new()
	mh.light_energy = 1.7
	mh.rotation_degrees = Vector3(-42, 200, 0)
	vp.add_child(mh)
	var isi := Node3D.new()
	vp.add_child(isi)
	var m: Dictionary = D.json("modif")
	var daftar := []
	for q in m.ban + m.pelek + m.bumper + m.lampu + m.klakson + m.terpal + m.corak + m.aksesori:
		daftar.append(q)
	var pilih := OS.get_environment("JC_T").split(",", false)
	for q: Dictionary in daftar:
		var id: String = q.id
		if FileAccess.file_exists(f + id + ".png") and OS.get_environment("JC_ULANG") != "1" and not id in pilih or not pilih.is_empty() and not id in pilih:
			continue
		for c in isi.get_children():
			isi.remove_child(c)
			c.queue_free()
		var jenis := id.get_slice("_", 0)
		mh.light_energy = 2.3
		env.ambient_light_energy = 1.25
		vp.transparent_bg = id != "lampu_bawah"
		env.background_color = Color(0.10, 0.12, 0.15)
		kam.fov = {"corak": 25.0, "terpal": 24.0, "klakson": 21.0, "pelek": 26.0, "ban": 26.0}.get(jenis, 30.0)
		if jenis in ["ban", "pelek", "klakson"]:
			var mi := MeshInstance3D.new()
			if jenis == "klakson":
				var v = V.new()
				v.mulai()
				v.corong(Vector3.ZERO, q.jenis)
				mi.mesh = v.selesai()
				mi.material_override = V.bahan()
				kam.look_at_from_position(Vector3(0.80, 0.34, -1.30) * {"": 0.42, "truk": 0.74, "telolet_1": 0.76, "telolet_2": 0.92, "telolet_3": 1.10}[q.jenis], Vector3(0.02, -0.01, -0.06))
				mh.light_energy = 2.0
				env.ambient_light_energy = 2.4
			else:
				if q.jenis == "":
					mi.mesh = load(J + "assets/model/kerbau_roda.res")
					mi.set_surface_override_material(0, load(J + "scripts/gabung.gd").baru())
				else:
					mi.mesh = V.new().roda(q.jenis if jenis == "ban" else "raya", q.jenis if jenis == "pelek" else "", 0.38, 0.235, false)
					mi.material_override = V.bahan()
				kam.look_at_from_position(Vector3(1.55, 0.30, -1.15) if jenis == "ban" else Vector3(1.85, 0.12, -0.38), Vector3(0.02, 0, 0))
			isi.add_child(mi)
		else:
			var kd := "banteng" if jenis == "bumper" else ("rusa" if jenis == "terpal" else "kerbau")
			var d: Dictionary = D.kendaraan(kd)
			var t = T.new()
			isi.add_child(t)
			t.siapkan(d, D.warna("biru" if jenis == "bumper" else d.warna), false)
			t.bayangan.visible = false
			var g := {}
			if jenis == "bumper":
				g = {"bumper": q.jenis}
				kam.look_at_from_position(Vector3(1.75, 1.05, -5.4), Vector3(0.12, 0.66, -2.5))
			elif jenis == "lampu":
				g = {id: true, "lampu_warna": "kuning" if id != "lampu_bawah" else "biru"}
				mh.light_energy = 0.7
				env.ambient_light_energy = 0.55
				var a := {"lampu_atap": [Vector3(1.6, 2.6, -4.2), Vector3(0, 1.95, -1.3)], "lampu_kabut": [Vector3(1.2, 0.75, -5.0), Vector3(0.05, 0.55, -2.8)],
					"lampu_samping": [Vector3(4.8, 1.5, 3.9), Vector3(0.6, 0.85, 1.2)], "lampu_bawah": [Vector3(7.6, 2.3, -6.4), Vector3(0, 0.75, 0)]}
				kam.look_at_from_position(a[id][0], a[id][1])
			elif jenis == "terpal":
				var uk: Array = D.muatan("sayur").ukuran
				var s: Array = load(J + "scripts/muatan.gd").susun(d.bak, Vector3(uk[0], uk[1], uk[2]), 96)
				t.terpal({"terpal": q.jenis}, s.map(func(e: Array) -> Vector3: return e[0]), Vector3(uk[0], uk[1], uk[2]))
				kam.look_at_from_position(Vector3(8.2, 4.4, 9.6), Vector3(0, 1.45, 0.55))
			elif jenis == "corak":
				g = {"corak": q.nomor, "warna2": "e6e6e2"}
				kam.look_at_from_position(Vector3(6.6, 2.1, -6.6), Vector3(0, 0.95, -0.15))
			elif jenis == "stiker":
				g = {"stiker": q.teks}
				kam.look_at_from_position(Vector3(0.7, 1.55, 5.6), Vector3(0, 1.1, 2.6))
			else:
				g = {id: true}
				kam.look_at_from_position(Vector3(1.9, 1.9, -5.4), Vector3(0.1, 1.35, -2.4))
			t.gaya(g)
			t.redup(1.0 if jenis == "lampu" else 0.0)
			t.lampu(jenis == "lampu" and id != "lampu_samping", false, false, 0.05)
		await tunggu(4)
		await RenderingServer.frame_post_draw
		var im: Image = vp.get_texture().get_image()
		im.resize(240, 176, Image.INTERPOLATE_LANCZOS)
		im.save_png(f + id + ".png")
		print("ikon ", id)


## Urutan pemasangan terpal hujan di permainan sungguhan. JC_K kendaraan, JC_M misi.
func _terpalhujan() -> void:
	var m := _pasang_main()
	m.sp.milik = ["badak", "banteng", "rusa", "tupai", "kerbau", "gajah"]
	m.sp.dipakai = OS.get_environment("JC_K") if OS.get_environment("JC_K") != "" else "banteng"
	m.sp.atur.cuaca = "cerah"
	m.sp.atur.grafis = int(OS.get_environment("JC_G")) if OS.get_environment("JC_G") != "" else 0
	m.sp.atur.petunjuk = true
	m.terapkan()
	await tunggu(2)
	await m.mulai(pt, OS.get_environment("JC_M") if OS.get_environment("JC_M") != "" else "sembako_1")
	root.scaling_3d_scale = 1.0
	var g = m.main_kini
	g.dunia.suasana.jam = 9.5
	var t: Transform3D = g.dunia.parkir(g.tujuan())
	g.k.taruh(t.origin, t.basis)
	await _tunggu_dialog(g)
	g.dialog.lewati()
	g.dialog.pilih(0)
	for i in 900:
		await process_frame
		if g.keadaan == "ke_tujuan":
			break
	var j = g.dunia.jalur
	var s := float(OS.get_environment("JC_S")) if OS.get_environment("JC_S") != "" else 300.0
	g.k.taruh(j.lajur(s, 1, j.lebar * 0.5 - 0.4), j.basis_di(s))
	g.dunia.suasana.atur_hujan(0.9, true)
	for i in 25:
		await process_frame
	await simpan("hujan_1ajakan", 4)
	g._ketuk("aksi")
	var tahap := [0.12, 0.33, 0.52, 0.80, 0.93]
	var n := 2
	while g._pasang >= 0.0 and n < 7:
		await process_frame
		if g._pasang / g.LAMA_PASANG >= tahap[n - 2]:
			var simp: float = g._pasang
			await simpan("hujan_%d" % n, 1)
			g._pasang = maxf(simp, 0.0)
			n += 1
	g._pasang = g.LAMA_PASANG
	for i in 12:
		await process_frame
	await simpan("hujan_7jalan", 4)
	t = g.dunia.parkir(g.tujuan())
	g.k.taruh(t.origin, t.basis)
	await _tunggu_dialog(g)
	g.dialog.lanjut()
	g.dialog.lanjut()
	g.dialog.lanjut()
	g.dialog.lanjut()
	await simpan("hujan_8dipuji", 60)
	g.dialog.lewati()
	await simpan("hujan_9hasil", 30)


## Atap dari dekat, dari samping: lampu atap dan corong klakson di ketujuh kendaraan. JC_V jenis klakson.
func _atap() -> void:
	var w := _dunia(9.6)
	w.grafis(1)
	var kam := _kam(30)
	var D = load(J + "scripts/data.gd")
	for d: Dictionary in D.json("kendaraan").kendaraan:
		var k = load(J + "scripts/kendaraan.gd").new()
		k.siapkan(d)
		root.add_child(k)
		var t = load(J + "scripts/tampilan_kendaraan.gd").new()
		k.add_child(t)
		t.siapkan(d, D.warna(d.warna))
		t.gaya({"lampu_atap": true, "klakson": OS.get_environment("JC_V") if OS.get_environment("JC_V") != "" else "telolet_1"})
		var tt: Transform3D = w.parkir("kebun_sayur")
		k.taruh(tt.origin, tt.basis)
		for i in 40:
			await physics_frame
			t.perbarui(k, 0.05)
		var a: Array = d.aksesori.atap
		for q in [["samping", Vector3(3.6, 0.12, 0.1)], ["serong", Vector3(2.5, 0.55, -2.6)]]:
			var o: Vector3 = k.to_global(Vector3(0, float(a[1]) + 0.02, float(a[2]) + 0.22))
			kam.look_at_from_position(o + k.global_transform.basis * q[1], o)
			await simpan("atap_%s_%s" % [d.id, q[0]], 5)
		k.queue_free()
		await tunggu(1)
