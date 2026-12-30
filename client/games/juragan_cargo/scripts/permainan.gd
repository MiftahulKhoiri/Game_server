extends Node3D
## Satu sesi bermain: dunia + kendaraan + muatan + lalu lintas + warga + misi + penunjuk arah + HUD.
## Keadaan misi: bebas -> ke_asal -> muat -> ke_tujuan -> bongkar -> (selesai) bebas.

signal jeda                         # minta layar jeda
signal misi_selesai(hasil: Dictionary)

const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const Dunia := preload("res://games/juragan_cargo/scripts/dunia.gd")
const Kendaraan := preload("res://games/juragan_cargo/scripts/kendaraan.gd")
const Tampilan := preload("res://games/juragan_cargo/scripts/tampilan_kendaraan.gd")
const Muatan := preload("res://games/juragan_cargo/scripts/muatan.gd")
const LampuLalin := preload("res://games/juragan_cargo/scripts/lampu_lalin.gd")
const LaluLintas := preload("res://games/juragan_cargo/scripts/lalu_lintas.gd")
const Kamera := preload("res://games/juragan_cargo/scripts/kamera.gd")
const Keramaian := preload("res://games/juragan_cargo/scripts/keramaian.gd")
const Hewan := preload("res://games/juragan_cargo/scripts/hewan.gd")
const Warga := preload("res://games/juragan_cargo/scripts/warga.gd")
const Hud := preload("res://games/juragan_cargo/scripts/hud.gd")
const Dialog := preload("res://games/juragan_cargo/scripts/dialog.gd")
const Petunjuk := preload("res://games/juragan_cargo/scripts/petunjuk.gd")
const Rute := preload("res://games/juragan_cargo/scripts/rute.gd")
const Penanda := preload("res://games/juragan_cargo/scripts/penanda.gd")
const PetaMini := preload("res://games/juragan_cargo/scripts/peta_mini.gd")
const UI := preload("res://games/juragan_cargo/scripts/ui.gd")

var sp                              # simpanan
var suara: Node
var radio: Node                     # radio.gd milik main.gd (boleh kosong)
var dunia: Node3D
var k: RigidBody3D
var tampilan: Node3D
var muatan: Node3D
var lalu: Node3D
var kamera: Camera3D
var hewan: Node3D
var lampu_lalin: Node3D             # hanya di peta kota
var _jalan_lalu: Array = []          # [jalan, s] pemeriksaan lampu merah terakhir
var _tegur := 0.0
var keramaian: Node3D
var lampu_wajah: OmniLight3D
var mutu := 0                        # tingkat grafis yang sedang dipakai
var hud: Control
var dialog: Control
var lapis: CanvasLayer
var warga: Dictionary = {}
var rute := Rute.new()
var pos_jalan: Array = []           # [indeks jalan, s, jarak] kendaraan sekarang
var penanda: Node3D
var peta_besar: Control

var keadaan := "bebas"
var misi: Dictionary = {}
var waktu := 0.0
var tertutup := false               # terpal hujan terpasang di bak
var waktu_tambah := 0.0             # kelonggaran batas waktu untuk menepi dan menutup muatan
var kena_hujan := false             # hujan turun selama antaran ini
var _ajak := 0                      # ajakan menutup terpal yang sudah diberikan
var _lama_hujan := 0.0
var _pasang := -1.0                 # detik animasi terpal hujan berjalan, -1 = tidak
var _buka_terpal := false           # animasi membuka (bukan memasang)
var _supir: Node3D
var _panel_terpal: Control
var _batang_terpal: ProgressBar
var _sein_lalu := 0
var _bunyi_terpal := 0.0
var pernah_jatuh := 0              # barang yang sempat jatuh sejak berangkat, juga yang sudah dimuat kembali
var basah_dtk := 0.0
var dibayar := false                # bayar tepat sekali per misi
var lampu := false
var sopir = null                    # pengemudi otomatis (uji)
var masukan := true                 # false: kendali dari luar (uji)
var terkunci := false               # dialog/animasi: kendaraan ditahan
var _tunda := ""                    # tempat yang tawarannya ditolak (sampai pergi)
var _t := 0.0
var _t_simpan := 0.0
var _anim := 0.0
var _anim_lalu := -1
var _jarak_lalu := 0.0
var _habis := false
var petunjuk: Control
var _gelap := -1.0
var _guling := 0.0                  # detik terbalik/miring parah
var _macet := 0.0                   # detik gas ditekan tetapi tidak bergerak
var _acak := RandomNumberGenerator.new()


func mulai(simpanan, id_peta: String, id_misi := "", snd: Node = null) -> void:
	sp = simpanan
	suara = snd
	_acak.randomize()
	dunia = Dunia.new()
	add_child(dunia)
	dunia.muat(id_peta)
	rute.atur(dunia)
	var d := Data.terpasang(Data.kendaraan(sp.dipakai), sp.tingkat_di(sp.dipakai), sp.kondisi_di(sp.dipakai))
	k = Kendaraan.new()
	k.siapkan(d)
	k.bensin = sp.bensin_di(d.id)
	add_child(k)
	tampilan = Tampilan.new()
	k.add_child(tampilan)
	tampilan.hemat = int(sp.atur.grafis) == 0 or (int(sp.atur.grafis) < 0 and int(sp.atur.mutu_auto) <= 0)
	tampilan.siapkan(d, Data.warna(sp.warna_di(d.id)))
	tampilan.gaya(sp.gaya_di(d.id))
	tampilan.terpal(sp.gaya_di(d.id))
	muatan = Muatan.new()
	k.add_child(muatan)
	muatan.jatuh.connect(_ada_jatuh)
	k.kena_benturan.connect(_benturan)
	var t: Transform3D = dunia.awal()
	t.origin += -t.basis.z * clampf(float(d.kamera.jauh) - 7.2, 0.0, 3.4)      # truk panjang lebih maju: kamera di belakangnya tidak di dalam garasi
	k.taruh(t.origin, t.basis)
	lalu = LaluLintas.new()
	add_child(lalu)
	lalu.pemain = k
	var ada_lalu: bool = sp.atur.lalu_lintas
	lalu.campur = dunia.info.get("campur", [])
	lalu.siapkan(dunia.jalur, (8 if lalu.campur.is_empty() else 10) if ada_lalu else 0, 7, dunia.lalu_lain(1.0 if not tampilan.hemat else 0.7) if ada_lalu else [])
	if dunia.info.has("lampu_lalin"):
		lampu_lalin = LampuLalin.new()
		add_child(lampu_lalin)
		lampu_lalin.siapkan(dunia)
		lalu.lampu = lampu_lalin
	for id in dunia.info.tempat:
		var q: Dictionary = dunia.info.tempat[id]
		if q.npc == "" or (q.npc_pos as Array).is_empty():
			continue
		var w := Warga.new()
		w.rinci = 0.3 if tampilan.hemat else 1.0
		add_child(w)
		w.siapkan(q.npc, atan2(-q.arah[0], -q.arah[1]))
		w.position = Vector3(q.npc_pos[0], q.npc_pos[1], q.npc_pos[2])
		w.lihat = k
		warga[id] = w
	hewan = Hewan.new()
	add_child(hewan)
	hewan.siapkan(dunia, k, lalu, 0 if int(sp.atur.grafis) == 0 or (int(sp.atur.grafis) < 0 and int(sp.atur.mutu_auto) <= 0) else 1)
	keramaian = Keramaian.new()
	add_child(keramaian)
	keramaian.siapkan(dunia, k, 0 if tampilan.hemat else 1)
	keramaian.npc = warga.values()
	hewan.bunyi.connect(func(j: String, p: Vector3) -> void:
		if suara != null:
			suara.sekali(j, clampf(9.0 / maxf(p.distance_to(k.global_position), 6.0), 0.05, 0.7), _acak.randf_range(0.9, 1.12)))
	lampu_wajah = OmniLight3D.new()
	lampu_wajah.light_color = Color("fff0dc")
	lampu_wajah.omni_range = 6.0
	lampu_wajah.omni_attenuation = 0.6
	lampu_wajah.visible = false
	add_child(lampu_wajah)
	penanda = Penanda.new()
	add_child(penanda)
	kamera = Kamera.new()
	add_child(kamera)
	kamera.pasang(k, d)
	kamera.ayun = tampilan.ayun
	kamera.current = true
	lapis = CanvasLayer.new()
	add_child(lapis)
	hud = Hud.new()
	lapis.add_child(hud)
	hud.siapkan(dunia.info)
	hud.maks_kmj = maxf(120.0, float(d.maks_kmj) + 10.0)
	hud.ketuk.connect(_ketuk)
	hud.usap.connect(func(g: Vector2) -> void: kamera.usap(g))
	dialog = Dialog.new()
	lapis.add_child(dialog)
	dialog.siapkan()
	terapkan_atur()
	if not sp.atur.petunjuk and masukan:
		petunjuk = Petunjuk.new()
		lapis.add_child(petunjuk)
		petunjuk.siapkan(hud, k)
		sp.atur.petunjuk = true          # tidak pernah muncul dua kali, walau aplikasi ditutup di tengah jalan
		petunjuk.selesai.connect(func() -> void:
			petunjuk = null
			simpan())
	if suara != null:
		suara.kendaraan = k
		suara.suasana = dunia.suasana
		suara.jenis_klakson = str(sp.gaya_di(d.id).get("klakson", ""))
		suara.telolet.connect(_telolet)
		suara.latar = {"pantai": "ombak", "kota": "ramai"}.get(dunia.id, "")
	if id_misi != "":
		pilih_misi(id_misi)
	else:
		hud.pesan("Jalan bebas. Berhenti di toko atau kebun untuk mengambil pesanan.", 5.0)


func terapkan_atur() -> void:
	var a: Dictionary = sp.atur
	k.manual = a.transmisi == "manual"
	k.peka = float(a.peka)
	k.tuas = masukan and a.tuas and not k.manual
	hud.atur_kontrol(a.kontrol, k.manual, a.penunjuk, a.tuas)
	dunia.suasana.terang_malam = float(a.terang_malam)
	mutu = maxi(0, int(a.grafis) if int(a.grafis) >= 0 else int(a.mutu_auto))
	dunia.grafis(mutu)
	tampilan.cat.set_shader_parameter("bening", 0.0 if mutu == 0 else 1.0)
	hud.tampil_fps = bool(a.fps)
	tampilan.oleng = float(a.oleng)
	hud.radio_nyala(bool(a.radio))
	dunia.suasana.cuaca_acak = a.cuaca == "acak"
	if a.cuaca == "cerah":
		dunia.suasana.hujan_tuju = 0.0
	elif a.cuaca == "hujan":
		dunia.suasana.hujan_tuju = 0.9


# --- Misi --------------------------------------------------------------------------------------------

func pilih_misi(id: String) -> bool:
	var m := Data.misi(id)
	if m.is_empty() or m.peta != dunia.id or Data.alasan_tidak_bisa(m, k.data) != "" or keadaan in ["muat", "ke_tujuan", "bongkar"]:
		return false
	misi = m
	dibayar = false
	keadaan = "ke_asal"
	_tunda = ""
	hud.pesan("Ambil %s di %s." % [Data.muatan(m.muatan).nama.to_lower(), dunia.tempat(m.dari).nama], 4.5)
	return true


func tujuan() -> String:
	return misi.dari if keadaan == "ke_asal" else (misi.ke if keadaan == "ke_tujuan" else "")


func di_lapak(id: String, longgar := 1.0) -> bool:
	var t: Dictionary = dunia.tempat(id)
	if t.is_empty():
		return false
	var o: Vector3 = k.global_position - dunia.pos_tempat(id)
	var a := Vector3(t.arah[0], 0, t.arah[1])
	var u := Vector3(-a.z, 0, a.x)
	return absf(o.dot(u)) < float(t.uk[0]) * 0.5 + longgar and absf(o.dot(a)) < float(t.uk[1]) * 0.5 + 2.0 + longgar and absf(o.y) < 3.0


func _variabel() -> Dictionary:
	var mu := Data.muatan(misi.muatan)
	return {"jumlah": int(misi.jumlah), "satuan": mu.satuan, "barang": mu.nama.to_lower(), "tujuan": dunia.tempat(misi.ke).nama, "berat": int(Data.berat(misi)), "kuat": int(k.data.muatan_maks)}


func _pilih(a: Array) -> String:
	return a[_acak.randi() % a.size()]


func _bicara(id: String, balon: Array, pilihan: Array) -> void:
	terkunci = true
	if radio != null:
		radio.bicara = true
	hud.aktif = false
	hud.lepas_semua()
	hud.visible = false
	var w: Node3D = warga.get(id)
	if w != null:
		w.bicara = 60.0
		kamera.set_process(false)
		_kamera_dialog(id, w)
	var t: Dictionary = dunia.tempat(id)
	dialog.buka(t.npc_nama, t.nama, balon, pilihan)


## Kamera percakapan: orangnya di depan, bangunan tempatnya dan kendaraan terlihat di belakang.
func _kamera_dialog(id: String, w: Node3D) -> void:
	var td: Dictionary = dunia.tempat(id)
	var a := Vector3(td.arah[0], 0, td.arah[1])                 # ke jalan
	var o: Vector3 = w.global_position
	var ke_pusat: Vector3 = a.cross(Vector3.UP)
	if ke_pusat.dot(dunia.pos_tempat(id) - o) < 0.0:
		ke_pusat = -ke_pusat
	var tg := 1.15 if w.nama.begins_with("anak") else (1.27 if w.nama == "nenek" else 1.5)
	var mata := Vector3.ZERO
	var pandang := Vector3.ZERO
	for q in [[1.0, 1.75, 0.95], [-1.0, 1.75, 0.95], [1.0, 1.1, 1.7], [-1.0, 1.1, 1.7], [1.0, 0.2, 2.0], [1.0, 1.2, 0.7]]:      # sudut pertama yang tidak terhalang
		var ke: Vector3 = ke_pusat * float(q[0])
		mata = o - ke * float(q[1]) + a * float(q[2]) + Vector3.UP * (tg + 0.08)
		pandang = o + ke * 2.6 - a * 0.75 + Vector3.UP * (tg - 0.95)
		var arah: Vector3 = mata - (o + Vector3.UP * tg)
		var bebas := true
		for tinggi in [tg, tg - 0.45]:      # bak mobil parkir yang rendah juga menghalangi
			var dari: Vector3 = o + Vector3.UP * tinggi
			bebas = bebas and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(dari, dari + arah * 1.35)).is_empty()
		if bebas:
			break
	kamera.look_at_from_position(mata, pandang)
	kamera.fov = 60.0
	w.lihat = kamera
	w.dari_dekat(true)
	w.tunjuk = 0.0
	lampu_wajah.global_position = mata + Vector3.UP * 0.5
	lampu_wajah.light_energy = 0.9 if not dunia.suasana.malam else 1.6
	lampu_wajah.visible = true


func _tutup_bicara(id: String) -> void:
	terkunci = false
	if radio != null:
		radio.bicara = false
	hud.visible = true
	hud.aktif = true
	kamera.set_process(true)
	kamera.kejut()
	if warga.has(id):
		warga[id].bicara = 0.0
		warga[id].lihat = k
		warga[id].dari_dekat(false)
	lampu_wajah.visible = false


func _tawarkan() -> void:
	var dd: Dictionary = Data.json("dialog")
	var asal: String = misi.dari
	if Data.alasan_tidak_bisa(misi, k.data) != "":
		_bicara(asal, [Data.isi_teks(_pilih(dd.terlalu_berat), _variabel())], [["Baik", func() -> void:
			_tutup_bicara(asal)
			_tunda = asal
			misi = {}
			keadaan = "bebas"]])
		return
	var b := [_pilih(dd.ambil[dunia.tempat(asal).jenis]), Data.isi_teks(_pilih(dd.pesan[misi.muatan]), _variabel())]
	_bicara(asal, b, [["Terima", _terima], ["Nanti dulu", _tolak]])


func _tolak() -> void:
	var asal: String = misi.dari
	_tutup_bicara(asal)
	hud.pesan(_pilih(Data.json("dialog").nanti), 3.0)
	_tunda = asal


func _terima() -> void:
	_tutup_bicara(misi.dari)
	if petunjuk != null:
		petunjuk._tamat()
	keadaan = "muat"
	terkunci = true
	muatan.isi(k, k.data.bak, misi.muatan, Data.muatan(misi.muatan), int(misi.jumlah), berterpal())
	tampilan.terpal({})      # dibuka selama memuat
	muatan.gerak = false
	muatan.tampil(0)
	_anim = 0.0
	_anim_lalu = 0


## Terpal terpasang di bak terbuka truk: muatan tertahan dan hampir tidak kena hujan.
func berterpal() -> bool:
	return k.data.kelas == "truk" and not k.data.bak.get("tertutup", false) and str(sp.gaya_di(sp.dipakai).get("terpal", "")) != ""


## Muatan tidak kena hujan: boks, terpal modifikasi, atau terpal hujan yang sudah dipasang.
func aman_hujan() -> bool:
	return k.data.bak.get("tertutup", false) or berterpal() or tertutup


const LAMA_PASANG := 10.0           # detik; sengaja agak lama supaya terasa
const LAMA_BUKA := 6.0
const BASAH_TENGGANG := 90.0        # detik kehujanan tanpa penutup sebelum barang peka air menjadi basah


## Ajakan ramah saat hujan turun di perjalanan; batas waktu dilonggarkan sekali supaya tidak perlu terburu-buru.
func _periksa_hujan(dt: float) -> void:
	if keadaan != "ke_tujuan" or dunia.suasana.hujan < 0.2:
		return
	kena_hujan = true
	_lama_hujan += dt
	if aman_hujan():
		if _ajak == 0:
			_ajak = 9
			hud.pesan("Hujan! Tenang, muatannya sudah tertutup rapat.", 4.0)
		return
	if _ajak == 0:
		_ajak = 1
		waktu_tambah += 60.0
		if not sp.atur.hujan_info:      # petunjuk lengkap hanya sekali
			sp.atur.hujan_info = true
			simpan()
			hud.pesan("Hujan! Menepi ke kiri dan berhenti dulu, lalu ketuk Tutup terpal. Santai saja, batas waktunya ditambah.", 9.0)
		else:
			hud.pesan("Hujan! Menepi dulu, tutup muatan dengan terpal.", 6.0)
	elif _ajak == 1 and _lama_hujan > 40.0:
		_ajak = 2
		hud.pesan("Masih hujan, Juragan. Menepi sebentar dan tutup muatannya, ya." if Data.muatan(misi.muatan).takut_hujan else "Muatan ini tahan air, tetapi tetap lebih rapi bila ditutup terpal.", 5.0)


func _aksi_terpal() -> String:
	if keadaan != "ke_tujuan" or _pasang >= 0.0 or k.kmj() > 8.0 or k.data.bak.get("tertutup", false) or berterpal():
		return ""
	if not tertutup and dunia.suasana.hujan > 0.12:
		return "Tutup terpal"
	return "Buka terpal" if tertutup and dunia.suasana.hujan < 0.05 else ""


## Boleh memasang hanya bila berhenti penuh di tepi kiri jalan atau di halaman, bukan di simpang.
func _tempat_aman() -> String:
	if k.kmj() > 0.8:
		return "Berhenti dulu sampai benar-benar diam, ya."
	var pj: Array = dunia.cari_jalan(k.global_position)
	var j = dunia.jalan[pj[0]]
	if j.jarak_ke(k.global_position, pj[1]) < j.lebar * 0.5 - 2.0:
		return "Menepi sedikit lagi ke kiri supaya aman, ya."
	return ""


func mulai_terpal() -> bool:
	var a := _aksi_terpal()
	if a == "":
		return false
	var halangan := _tempat_aman()
	if halangan != "":
		hud.pesan(halangan, 3.0)
		return false
	_buka_terpal = a == "Buka terpal"
	_pasang = 0.0
	_bunyi_terpal = 0.0
	terkunci = true
	_sein_lalu = tampilan.sein
	tampilan.sein = 2
	hud.lepas_semua()
	hud.aktif = false
	hud.visible = false
	if not _buka_terpal:
		var slot := []
		for q in muatan.barang:
			if q.ada:
				slot.append(q.slot)
		tampilan.terpal_hujan(sp.gaya_di(sp.dipakai), slot, muatan._ukuran)
		tampilan.majukan_terpal(0.0, 0.0)
	_supir = Warga.new()
	add_child(_supir)
	_supir.siapkan("pemuda", 0.0)
	_supir.position = _letak_supir(0.0)
	kamera.set_process(false)
	_panel_terpal = PanelContainer.new()
	_panel_terpal.theme = UI.tema()
	lapis.add_child(_panel_terpal)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel_terpal.add_child(v)
	v.add_child(UI.label("Membuka terpal..." if _buka_terpal else "Memasang terpal...", 32, Color("ffc04a"), true))
	_batang_terpal = ProgressBar.new()
	_batang_terpal.show_percentage = false
	_batang_terpal.max_value = 1.0
	_batang_terpal.step = 0.001
	_batang_terpal.custom_minimum_size = Vector2(620, 26)
	_batang_terpal.add_theme_stylebox_override("background", UI.kotak(Color(1, 1, 1, 0.16), 10, 0))
	_batang_terpal.add_theme_stylebox_override("fill", UI.kotak(UI.ORANYE, 10, 0))
	v.add_child(_batang_terpal)
	v.add_child(UI.label("Batas waktu berhenti dulu. Santai saja.", 22, UI.PUDAR, true))
	_panel_terpal.reset_size()
	var u := _panel_terpal.get_viewport_rect().size
	_panel_terpal.position = Vector2((u.x - _panel_terpal.size.x) * 0.5, u.y - _panel_terpal.size.y - 26.0)
	return true


## Sopir berjalan di sisi kiri truk (jauh dari lalu lintas): f 0 = pintu kabin, 1 = ujung belakang bak.
func _letak_supir(f: float) -> Vector3:
	var b: Dictionary = k.data.bak
	var x: float = maxf(float(k.data.ukuran[0]) * 0.5, float(b.get("luar", float(b.lebar) * 0.5 + 0.09))) + 0.62
	var p := k.to_global(Vector3(-x, 0.4, lerpf(float(b.depan) - 1.0, float(b.belakang) + 0.25, f)))
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p + Vector3.DOWN * 3.0, 1, [k.get_rid()]))
	if not r.is_empty():
		p.y = r.position.y
	return p


## Animasi terpal: sopir menarik kain dari depan ke belakang, lalu mengikat tali sambil kembali ke depan.
func _animasi_terpal(dt: float) -> void:
	_pasang += dt
	var lama := LAMA_BUKA if _buka_terpal else LAMA_PASANG
	var t := _pasang / lama
	var f: float
	if _buka_terpal:
		var u := smoothstep(0.08, 0.92, t)
		tampilan.majukan_terpal(1.0 - u, 0.0)
		f = 1.0 - u
	else:
		var kain := smoothstep(0.10, 0.60, t)
		var tali := smoothstep(0.64, 0.94, t)
		tampilan.majukan_terpal(kain, tali)
		f = kain if t < 0.62 else 1.0 - 0.85 * tali
		_bunyi_terpal -= dt
		if _bunyi_terpal <= 0.0 and t > 0.08 and t < 0.94:
			_bunyi_terpal = 0.95 if t < 0.60 else 0.62
			if suara != null:
				suara.sekali(("kain_1" if _acak.randf() < 0.5 else "kain_2") if t < 0.60 else "tali", 0.8, _acak.randf_range(0.9, 1.1))
	if _buka_terpal and _bunyi_terpal <= 0.0 and suara != null:
		_bunyi_terpal = 0.95
		suara.sekali("kain_2", 0.7, _acak.randf_range(0.85, 1.0))
	elif _buka_terpal:
		_bunyi_terpal -= dt
	var p := _letak_supir(f)
	var g := p - _supir.position
	g.y = 0.0
	_supir.laju = g.length() / maxf(dt, 0.001)
	_supir.position = p
	if _supir.laju > 0.15:
		_supir.arah = atan2(-g.x, -g.z)
	else:      # menghadap bak
		var h := k.global_transform.basis.x
		_supir.arah = atan2(-h.x, -h.z)
		_supir.laju = 0.0
	var pj: float = k.data.ukuran[2]
	var pusat := k.to_global(Vector3(0, float(k.data.bak.lantai) + 0.35, 0.7))
	var a := lerpf(0.30, 0.85, t)
	var ke: Vector3 = k.global_transform.basis * Vector3(-cos(a) * (pj * 0.62 + 2.6), pj * 0.24 + 0.9, sin(a) * (pj * 0.62 + 2.6))
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pusat + Vector3.UP * 0.8, pusat + ke, 1, [k.get_rid()]))
	kamera.look_at_from_position(pusat + (ke if r.is_empty() else (r.position - pusat) * 0.9), pusat + Vector3.DOWN * 0.75)
	kamera.fov = 56.0
	if _batang_terpal != null:
		_batang_terpal.value = t
	if t >= 1.0:
		_selesai_terpal()


func _selesai_terpal() -> void:
	_pasang = -1.0
	tertutup = not _buka_terpal
	if _buka_terpal:
		tampilan.terpal({})
	else:
		tampilan.majukan_terpal(1.0, 1.0)
	muatan._boks = tertutup or berterpal()
	_supir.queue_free()
	_supir = null
	_panel_terpal.queue_free()
	_panel_terpal = null
	_batang_terpal = null
	tampilan.sein = _sein_lalu
	terkunci = false
	hud.visible = true
	hud.aktif = true
	kamera.set_process(true)
	kamera.kejut()
	hud.pesan("Terpal terpasang rapi. Muatan aman dari hujan!" if tertutup else "Terpal dilipat lagi. Siap berangkat!", 4.0)
	if suara != null and tertutup:
		suara.sekali("berhasil", 0.6)


func _tutup_terpal() -> void:
	var slot := []
	for q in muatan.barang:
		slot.append(q.slot)
	tampilan.terpal(sp.gaya_di(sp.dipakai), slot, muatan._ukuran if not slot.is_empty() else Vector3.ZERO)


func _mulai_antar() -> void:
	_tutup_terpal()
	keadaan = "ke_tujuan"
	terkunci = false
	muatan.gerak = true
	waktu = 0.0
	pernah_jatuh = 0
	tertutup = false
	waktu_tambah = 0.0
	kena_hujan = false
	_ajak = 0
	_lama_hujan = 0.0
	basah_dtk = 0.0
	hud.pesan("Antar ke %s. Hati-hati di jalan!" % dunia.tempat(misi.ke).nama, 4.0)
	if suara != null:
		suara.sekali("berhasil", 0.6)


func hasil() -> Dictionary:
	return Data.bayaran(misi, muatan.utuh(), muatan.rusak(), waktu - waktu_tambah, basah_dtk > BASAH_TENGGANG, pernah_jatuh)


func _tiba() -> void:
	var h := hasil()
	var v := _variabel()
	v["hilang"] = h.hilang
	var b := ["Nah, ini dia %s dari %s. Sebentar, saya periksa dulu ya..." % [v.barang, dunia.tempat(misi.dari).nama],
		Data.isi_teks(_pilih(Data.json("dialog").tiba[dunia.tempat(misi.ke).jenis][h.keadaan]), v)]
	if kena_hujan and aman_hujan() and h.keadaan in ["senang", "utuh", "terlambat"]:
		b.append(_pilih(Data.json("dialog").kering["terpal" if not k.data.bak.get("tertutup", false) else "boks"]))
	var r := "Utuh %d dari %d %s.  Bayaran %s" % [muatan.utuh(), misi.jumlah, v.satuan, Data.rupiah(h.total)]
	if h.bonus > 0:
		r += "  (bonus rapi dan tepat waktu %s)" % Data.rupiah(h.bonus)
	elif h.potong > 0:
		r += "  (potongan %s)" % Data.rupiah(h.potong)
	b.append(r)
	_bicara(misi.ke, b, [["Bongkar dan terima uang", _bongkar]])
	dialog.syarat = [["Barang utuh", h.syarat.utuh], ["Tidak ada yang jatuh", h.syarat.tidak_jatuh], ["Tepat waktu", h.syarat.tepat]]


func _bongkar() -> void:
	if keadaan != "ke_tujuan":
		return
	_tutup_bicara(misi.ke)
	keadaan = "bongkar"
	tampilan.terpal({})
	terkunci = true
	muatan.gerak = false
	_anim = 0.0
	_anim_lalu = 0
	if warga.has(misi.ke):
		warga[misi.ke].lambai = 3.5


func _selesai() -> void:
	if dibayar or keadaan != "bongkar":
		return
	dibayar = true
	var h := hasil()
	sp.tambah_uang(h.total)
	sp.antaran += 1
	sp.selesai[misi.id] = int(sp.selesai.get(misi.id, 0)) + 1
	h["misi"] = misi.id
	muatan.kosongkan()
	muatan.gerak = true
	_tutup_terpal()
	terkunci = false
	keadaan = "bebas"
	_tunda = misi.ke
	misi = {}
	simpan()
	hud.pesan("Selesai! Uang masuk %s" % Data.rupiah(h.total), 5.0)
	if suara != null:
		suara.sekali("uang")
	misi_selesai.emit(h)


func batal_misi() -> void:
	if keadaan in ["ke_asal", "ke_tujuan"]:
		muatan.kosongkan()
		_tutup_terpal()
		misi = {}
		keadaan = "bebas"
		hud.pesan("Pesanan dibatalkan.", 3.0)


func _ada_jatuh(sisa: int) -> void:
	if keadaan == "ke_tujuan":
		pernah_jatuh += 1
	hud.pesan("Barang jatuh! Sisa %d di bak. Berhenti di dekatnya untuk memuat kembali." % sisa, 4.0)
	if suara != null:
		suara.sekali("benturan", 0.7, 1.3)


func _benturan(kuat: float) -> void:
	if kuat > 1.6:
		sp.aus(sp.dipakai, minf(kuat * 0.35, 4.0))
	if kuat > 1.6 and suara != null:
		suara.sekali("benturan", clampf(kuat / 7.0, 0.25, 1.0), 1.0)


# --- Bensin & pertolongan (tidak pernah buntu) ----------------------------------------------------------

func buka_pom() -> void:
	var tutup := func() -> void:
		_tutup_bicara("pom")
		_tunda = "pom"
	var penuh := int(ceil(float(k.data.tangki) - k.bensin))
	if penuh < 1:
		_bicara("pom", ["Tangkinya masih penuh, Juragan. Selamat jalan!"], [["Baik", tutup]])
		return
	var h: float = Data.json("misi").harga_bensin
	var biaya := int(penuh * h)
	var pl := [["Penuh %s" % Data.rupiah(biaya) if sp.uang >= biaya else "Seadanya %s" % Data.rupiah(sp.uang), isi_bensin.bind(float(penuh))]]
	if penuh > 12:
		pl.append(["10 liter %s" % Data.rupiah(int(10 * h)), isi_bensin.bind(10.0)])
	pl.append(["Tidak jadi", tutup])
	_bicara("pom", [_pilih(Data.json("dialog").pom)], pl)


## Isi bensin sebanyak uang yang ada; uang tidak pernah minus.
func isi_bensin(liter: float) -> float:
	var h: float = Data.json("misi").harga_bensin
	liter = minf(minf(liter, float(k.data.tangki) - k.bensin), sp.uang / h)
	if liter > 0.01 and sp.bayar(mini(int(ceil(liter * h)), sp.uang)):
		k.bensin += liter
		hud.pesan("Bensin terisi %.0f liter." % liter, 3.0)
		if suara != null:
			suara.sekali("taruh")
	else:
		hud.pesan("Uang belum cukup. Antar satu pesanan dulu, ya.", 3.5)
	_habis = k.bensin <= 0.0
	if terkunci:
		_tutup_bicara("pom")
	_tunda = "pom"
	simpan()
	return liter


## Bantuan darurat: jeriken 12 liter. Bayar Rp30.000 bila ada uang, gratis bila tidak.
func bantuan_bensin() -> void:
	var bayar: bool = sp.bayar(30000)
	k.bensin = maxf(k.bensin, 12.0)
	_habis = false
	hud.pesan("Bantuan datang membawa 12 liter bensin%s." % ("" if bayar else ". Kali ini gratis"), 4.5)
	simpan()


func ke_jalan() -> void:
	pos_jalan = dunia.cari_jalan(k.global_position)
	var j = dunia.jalan[pos_jalan[0]]
	var s: float = pos_jalan[1]
	var searah: int = 1 if (-k.global_transform.basis.z).dot(j.arah(s)) >= 0.0 else -1
	if rute.arah != 0 and not rute.ruas.is_empty() and rute.ruas[0][0] == pos_jalan[0]:
		searah = rute.arah
	for coba in 12:      # cari tempat kosong, jangan menimpa kendaraan lain
		var kosong := true
		for m in lalu.mobil:
			if m.badan.global_position.distance_to(j.lajur(s, searah)) < 9.0:
				kosong = false
		if kosong:
			break
		s += 6.0 * searah
	k.taruh(j.lajur(s, searah), j.basis_di(s, searah))
	kamera.kejut()
	hud.pesan("Kembali ke jalan.", 2.0)


# --- Peta besar ----------------------------------------------------------------------------------------

func buka_peta() -> void:
	if peta_besar != null or terkunci:
		return
	hud.lepas_semua()
	hud.aktif = false
	hud.visible = false
	peta_besar = Control.new()
	peta_besar.theme = UI.tema()
	peta_besar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lapis.add_child(peta_besar)
	UI.penuh(peta_besar)
	var p := PetaMini.new()
	p.penuh = true
	peta_besar.add_child(p)
	UI.penuh(p)
	p.pasang(dunia.info)
	p.size = peta_besar.get_viewport_rect().size
	p.paskan()
	p.skala *= 1.5
	p.tujuan = tujuan()
	p.rute = hud.peta.rute
	p.arah = hud.peta.arah
	p.posisi = hud.peta.posisi
	p.pusat = p.posisi
	p._jepit()
	peta_besar.add_child(UI.kolom_peta(p, tutup_peta))
	get_tree().paused = true
	peta_besar.process_mode = Node.PROCESS_MODE_ALWAYS


func tutup_peta() -> void:
	if peta_besar != null:
		peta_besar.queue_free()
		peta_besar = null
		get_tree().paused = false
		hud.visible = true
		hud.aktif = true


# --- Masukan ------------------------------------------------------------------------------------------

func _ketuk(n: String) -> void:
	match n:
		"kamera":
			hud.pesan("Kamera: " + Kamera.NAMA[kamera.ganti()], 1.2)
		"lampu":
			lampu = not lampu
			hud.nyala("lampu", lampu)
		"maju_mundur":
			k.mundur = not k.mundur
			hud.pesan("Mundur" if k.mundur else "Maju", 0.9)
		"sein_kiri":
			tampilan.sein = 0 if tampilan.sein == -1 else -1
		"sein_kanan":
			tampilan.sein = 0 if tampilan.sein == 1 else 1
		"hazard":
			tampilan.sein = 0 if tampilan.sein == 2 else 2
		"jeda":
			jeda.emit()
		"radio":
			_ketuk_radio()
		"kembali":
			ke_jalan()
		"peta":
			buka_peta()
		"naik":
			k.ganti_gigi(1)
		"turun":
			k.ganti_gigi(-1)
		"muat":
			if k.kmj() < 4.0:
				var j: int = muatan.muat_kembali()
				if j > 0:
					hud.pesan("%d barang dimuat kembali." % j, 2.5)
		"aksi":
			if _habis:
				bantuan_bensin()
			elif _tunda != "pom" and di_lapak("pom"):
				buka_pom()
			else:
				mulai_terpal()
	if suara != null and n in ["kamera", "lampu", "radio", "jeda", "kembali", "peta"]:
		suara.sekali("klik", 0.6)


## Telolet: hanya sambutan hangat dari orang di sekitar, tanpa uang atau poin.
func _telolet() -> void:
	keramaian.sambut()


## Tombol radio: nyalakan bila mati, selain itu lagu berikut. Judul tampil sebentar.
func _ketuk_radio() -> void:
	if radio == null:
		return
	if not sp.atur.radio:
		sp.atur.radio = true
		radio.atur(true, float(sp.atur.musik), sp.atur.radio_mode)
		hud.radio_nyala(true)
		hud.lagu(radio.judul())
	else:
		radio.berikut()


func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or terkunci:
		return
	var p := {KEY_C: "kamera", KEY_L: "lampu", KEY_Q: "sein_kiri", KEY_E: "sein_kanan", KEY_R: "kembali", KEY_F: "aksi", KEY_G: "muat", KEY_X: "naik", KEY_Z: "turun", KEY_M: "peta", KEY_T: "maju_mundur"}
	if p.has(e.keycode):
		_ketuk(p[e.keycode])


func _tuts(a: Key, b: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0


func _kemudi(dt: float) -> void:
	if terkunci:
		k.gas = 0.0
		k.rem = 0.0
		k.rem_tangan = true
		return
	if sopir != null:
		k.tuas = false
		k.rem_tangan = false
		sopir.langkah(k, dt)
		return
	if not masukan:
		return
	var t: Dictionary = hud.tekan
	k.gas = maxf(1.0 if t.has("gas") else 0.0, _tuts(KEY_W, KEY_UP))
	k.rem = maxf(1.0 if t.has("rem") else 0.0, _tuts(KEY_S, KEY_DOWN))
	k.rem_tangan = t.has("rem_tangan") or Input.is_physical_key_pressed(KEY_SPACE)
	var s: float = hud.setir() + _tuts(KEY_D, KEY_RIGHT) - _tuts(KEY_A, KEY_LEFT)
	if sp.atur.kontrol == "miring":
		var g := Input.get_gravity()
		if g.length() > 1.0:
			var m := (g.x / g.length()) * 2.4
			s += m if absf(m) > 0.06 else 0.0
	k.stir = clampf(s, -1.0, 1.0)
	var kl: bool = t.has("klakson") or Input.is_physical_key_pressed(KEY_H)
	if kl:
		lalu.klakson_pemain = 0.5
		hewan.klakson = 0.6
		keramaian.klakson = 0.6
	if suara != null:
		suara.klakson = kl
	if radio != null:
		radio.klakson = kl or (suara != null and suara.berbunyi())


func _physics_process(dt: float) -> void:
	if k == null:
		return
	_kemudi(dt)
	k.hujan = dunia.suasana.basah
	if keadaan == "ke_tujuan" and not terkunci:
		waktu += dt
		if dunia.suasana.hujan > 0.3 and not aman_hujan():
			basah_dtk += dt
	if _pasang >= 0.0:
		_animasi_terpal(dt)
	if keadaan in ["muat", "bongkar"]:
		_anim += dt
		var n: int = misi.jumlah
		var per := minf(0.32, 3.4 / n)
		var i := mini(int(_anim / per), n)
		if i != _anim_lalu:
			_anim_lalu = i
			muatan.tampil(i if keadaan == "muat" else n - i)
			if suara != null:
				suara.sekali("taruh", 0.7, _acak.randf_range(0.85, 1.2))
		if _anim > per * n + 0.5:
			if keadaan == "muat":
				_mulai_antar()
			else:
				_selesai()
	_t += dt
	if _t > 0.2:
		_periksa(_t)
		_t = 0.0


func _periksa(dt: float) -> void:
	sp.jarak_km += maxf(0.0, k.jarak_m - _jarak_lalu) / 1000.0
	sp.aus(sp.dipakai, maxf(0.0, k.jarak_m - _jarak_lalu) * 0.0008)
	_jarak_lalu = k.jarak_m
	_t_simpan += dt
	if _t_simpan > 30.0:
		simpan()
	if k.bensin <= 0.0 and not _habis:
		_habis = true
		hud.pesan("Bensin habis. Ketuk Panggil bantuan.", 6.0)
	if suara != null and suara.latar != "":      # ombak terdengar di dataran rendah dekat laut, pudar di bukit
		suara.kuat_latar = 0.45 * clampf(1.0 - (k.global_position.y - 4.0) / 13.0, 0.0, 1.0) if suara.latar == "ombak" else (0.34 if not dunia.suasana.malam else 0.18)
	_petunjuk()
	_ukur_tenang()
	if not terkunci:
		_periksa_hujan(dt)
	if terkunci:
		return
	_jaga_buntu(dt)
	_lampu_merah(dt)
	if _tunda != "" and not di_lapak(_tunda, 6.0):
		_tunda = ""
	var aksi := ""
	if _habis and k.kmj() < 6.0:
		aksi = "Panggil bantuan"
	elif _tunda != "pom" and k.kmj() < 6.0 and di_lapak("pom"):
		aksi = "Isi bensin"
	elif _aksi_terpal() != "":
		aksi = _aksi_terpal()
	hud.aksi(aksi)
	hud.tombol_muat(not muatan.terlepas.is_empty() and k.kmj() < 4.0 and muatan.dekat() > 0)
	if k.kmj() > 1.5 or k.gas > 0.05:
		return
	if keadaan == "ke_asal" and _tunda != misi.dari and di_lapak(misi.dari):
		_tawarkan()
	elif keadaan == "ke_tujuan" and di_lapak(misi.ke):
		_tiba()
	elif keadaan == "bebas":
		for id in dunia.info.tempat:
			if id == _tunda or id == "pom" or not di_lapak(id):
				continue
			var ada: Array = Data.misi_peta(dunia.id).filter(func(m: Dictionary) -> bool: return m.dari == id and Data.alasan_tidak_bisa(m, k.data) == "")
			if not ada.is_empty():
				misi = ada[_acak.randi() % ada.size()]
				dibayar = false
				keadaan = "ke_asal"
				_tawarkan()
			break


## Goyang oleng mengecil sendiri di dekat kendaraan lain, sekolah, pasar, masjid, dan lapangan: di sana kita menyetir tenang.
func _ukur_tenang() -> void:
	var dekat := false
	var o := k.global_position
	for m in lalu.mobil:
		if m.badan.global_position.distance_to(o) < 22.0:
			dekat = true
	for t: Dictionary in dunia.info.umum.values() + dunia.info.tempat.values():
		if t.jenis in ["sekolah", "pasar", "pasar_ikan", "pasar_induk", "masjid", "lapangan", "taman", "terminal_sayur"] and Vector2(t.pos[0] - o.x, t.pos[2] - o.z).length() < 55.0:
			dekat = true
	tampilan.tenang = move_toward(tampilan.tenang, 0.35 if dekat else 1.0, 0.12)


## Menerobos lampu merah: teguran ringan saja, tanpa denda.
func _lampu_merah(dt: float) -> void:
	_tegur = maxf(0.0, _tegur - dt)
	if lampu_lalin == null or pos_jalan.is_empty():
		return
	if not _jalan_lalu.is_empty() and _jalan_lalu[0] == pos_jalan[0] and _tegur <= 0.0 and k.kmj() > 6.0:
		if lampu_lalin.terobos(pos_jalan[0], _jalan_lalu[1], pos_jalan[1]) >= 0:
			_tegur = 8.0
			hud.pesan(_pilih(["Lampunya masih merah, Juragan. Lain kali berhenti dulu, ya.", "Ups, lampu merah! Tunggu hijau supaya semua aman, ya.", "Merah berarti berhenti, Juragan. Hati-hati, ya."]), 3.5)
	_jalan_lalu = [pos_jalan[0], pos_jalan[1]]


## Tidak pernah buntu: terbalik 3 detik atau jatuh keluar peta -> dikembalikan ke jalan; tersangkut -> diberi tahu.
func _jaga_buntu(dt: float) -> void:
	var tegak: float = k.global_transform.basis.y.y
	_guling = _guling + dt if tegak < 0.35 or (k.di_tanah == 0 and k.linear_velocity.length() < 0.5) else 0.0
	if _guling > 3.0 or k.global_position.y < -8.0:
		_guling = 0.0
		ke_jalan()
		hud.pesan("Mobil dikembalikan ke jalan.", 3.0)
		return
	var minta: bool = (k.gas > 0.5 or k.rem > 0.5) and absf(k.laju) < 0.25 and k.bensin > 0.0
	_macet = _macet + dt if minta else 0.0
	if _macet > 4.0:
		_macet = -4.0
		hud.pesan("Tersangkut? Ketuk tombol panah putar di kiri bawah.", 4.0)


func _process(dt: float) -> void:
	if k == null:
		return
	tampilan.perbarui(k, dt)
	muatan.transform = tampilan.ayun.transform
	tampilan.buka_pintu = keadaan in ["muat", "bongkar"]
	tampilan.pintu(dt)
	tampilan.wiper(dunia.suasana.hujan > 0.08, dt)
	var mengerem: bool = (k.rem > 0.05 and k.gigi >= 0) or (k.gas > 0.05 and k.gigi < 0) or k.rem_tangan
	if tampilan.lampu(lampu, mengerem, k.gigi < 0, dt) and suara != null:
		suara.sekali("sein", 0.35, 1.0 if tampilan.sein_menyala else 0.85)
	if suara != null:
		suara.di_kabin = kamera.mode == 1
	lalu.malam = dunia.suasana.gelap()
	var gl := 1.0 if dunia.suasana.gelap() else (0.5 if dunia.suasana.hujan > 0.4 else 0.0)
	if gl != _gelap:
		_gelap = gl
		tampilan.redup(gl)
	tampilan.cahaya_kabin.visible = kamera.mode == 1 and dunia.suasana.gelap()
	hud.mundur = k.mundur
	hud.sein = tampilan.sein
	hud.sein_nyala = tampilan.sein_menyala
	hud.kmj = k.kmj()
	hud.gigi = "R" if k.gigi < 0 else ("N" if k.gigi == 0 else (str(k.gigi) if k.manual else "D%d" % k.gigi))
	hud.bensin = clampf(k.bensin / float(k.data.tangki), 0, 1)
	hud.uang = sp.uang
	hud.jam = dunia.suasana.jam
	var b := k.global_transform.basis
	hud.peta.lain = lalu.mobil.map(func(m: Dictionary) -> Vector2: return Vector2(m.badan.position.x, m.badan.position.z))
	hud.peta.perbarui(k.global_position, atan2(b.z.x, b.z.z))


## Tujuan aktif, garis rute, petunjuk belok, dan penanda di dunia (5x per detik).
func _petunjuk() -> void:
	var id := tujuan()
	var bebas := id == ""
	if bebas:
		var dekat := INF
		for i in dunia.info.tempat:      # tunjuk pengirim terdekat
			if i != _tunda and dunia.info.tempat[i].jenis in Data.json("dialog").ambil:
				var d: float = dunia.pos_tempat(i).distance_to(k.global_position)
				if d < dekat:
					dekat = d
					id = i
		hud.info2 = "Jalan bebas: cari pesanan"
		hud.warna_info2 = UI.PUDAR
	elif keadaan == "ke_asal":
		hud.info2 = "Ambil %d %s %s" % [misi.jumlah, Data.muatan(misi.muatan).satuan, Data.muatan(misi.muatan).isi]
		hud.warna_info2 = UI.PUDAR
	else:
		var sisa := floori(misi.waktu + waktu_tambah - waktu)
		hud.info2 = "Muatan %d/%d   %s" % [muatan.di_bak(), misi.jumlah, "Batas %s" % Data.menit(sisa) if sisa >= 0 else "Lewat waktu"]
		hud.warna_info2 = Color("ff8a70") if sisa < 0 or muatan.di_bak() < int(misi.jumlah) else Color("8fe09a")
	var t: Dictionary = dunia.tempat(id)
	pos_jalan = dunia.cari_jalan(k.global_position, pos_jalan)
	if not rute.perbarui(id, t, pos_jalan):
		hud.tujuan_teks = ""
		penanda.sembunyi()
		return
	var p := rute.petunjuk(t, -k.global_transform.basis.z)
	hud.tujuan_teks = t.nama
	hud.tujuan_jarak = rute.jarak
	hud.belok_teks = p.teks
	hud.belok_sudut = p.sudut
	hud.peta.tujuan = id
	hud.peta.rute = rute.garis(t) if not bebas else PackedVector2Array()
	if sp.atur.penunjuk and not bebas:
		penanda.di(dunia.parkir(id))
	else:
		penanda.sembunyi()


func simpan() -> void:
	_t_simpan = 0.0
	if sp != null and k != null:
		sp.bensin[sp.dipakai] = snappedf(k.bensin, 0.1)
		sp.simpan()
