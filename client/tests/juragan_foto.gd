extends SceneTree
## Tangkapan layar Juragan Cargo (alat pengembang, perlu tampilan/Xvfb).
## JC_FOTO=studio|peta|kartu|ikon|layar|main  JC_OUT=/folder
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
	for id in ["badak", "tupai", "kerbau", "banteng", "gajah"]:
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
	for n in OS.get_environment("JC_T").split(",") if OS.get_environment("JC_T") != "" else PackedStringArray(["toko", "garasi", "modifikasi", "servis", "hadiah", "peta", "lihat_peta", "pesanan", "atur", "tombol"]):
		m.layar.lihat = "banteng" if n == "toko" else "badak"
		m.layar.kelas = "truk" if n == "toko" else "pickup"
		m.layar.tab_modif = "corak"
		m.layar.buka(n)
		m.pamer._yaw = 2.6 if n == "modifikasi" else 0.55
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
func _ukur() -> void:
	var m := _pasang_main()
	m.sp.dipakai = OS.get_environment("JC_K") if OS.get_environment("JC_K") != "" else "badak"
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
		for i in 40:
			await physics_frame
			tm.perbarui(k, 0.05)
		var a := Vector3(w.tempat(q[1]).arah[0], 0, w.tempat(q[1]).arah[1])
		var o: Vector3 = k.global_position
		var bl: Vector3 = k.global_transform.basis.z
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
	g.k.taruh(jl.lajur(float(ls[1]), 1), jl.basis_di(float(ls[1])))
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
		await simpan("indah_" + q[0], 14 if pt == "desa" else 40)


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
