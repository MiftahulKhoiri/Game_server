extends SceneTree
## Uji Juragan Cargo (headless). Jalankan: GODOT=... scripts/juragan-test.sh   (atau make juragan-test)
## JC_UJI=fisika,misi,... membatasi bagian; kosong = semua.

const J := "res://games/juragan_cargo/"
const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const Simpanan := preload("res://games/juragan_cargo/scripts/simpanan.gd")
const Kendaraan := preload("res://games/juragan_cargo/scripts/kendaraan.gd")
const Sopir := preload("res://games/juragan_cargo/scripts/sopir.gd")
const Dunia := preload("res://games/juragan_cargo/scripts/dunia.gd")
const LaluLintas := preload("res://games/juragan_cargo/scripts/lalu_lintas.gd")
const Rute := preload("res://games/juragan_cargo/scripts/rute.gd")
const Hud := preload("res://games/juragan_cargo/scripts/hud.gd")
const SaveManager := preload("res://core/save_manager.gd")
## Bagian ini dijalankan untuk tiap peta (JC_PETA=pantai membatasi).
const PER_PETA := ["rute", "cabang", "fisika", "lalu", "misipeta", "awalpeta"]
const UJI := {
	"desa": {"pusat": "pasar", "cabang": [["kelontong", "proyek_bagas"], ["pom", "gudang"], ["bata_gito", "gergaji"], ["warung_puncak", "kebun_apel"], ["proyek_asih", "kebun_sayur"]], "penuh": ["sembako_1", "bambu_1"]},
	"pantai": {"pusat": "pasar_ikan", "cabang": [["kelontong_pesisir", "tpi"], ["pom", "pelabuhan"], ["rm_laut", "mercusuar"], ["koperasi", "tambak_garam"], ["rumah_ningsih", "kebun_kelapa"]], "penuh": ["ikan_1", "kelapa_1", "barang_2"]},
	"kota": {"pusat": "pasar_induk", "cabang": [["swalayan", "kantor_paket"], ["pom", "elektronik"], ["mebel", "rumah_griya2"], ["rm_kota", "pabrik_minuman"], ["terminal_sayur", "gudang_kota"]], "penuh": ["paket_2", "minuman_1", "sayur_k1", "perabot_1"]},
}
const BAGIAN := ["data", "bayaran", "beli", "simpan", "rute", "sentuh", "cabang", "fisika", "muatan", "misi", "bensin", "lalu", "hewan", "modif", "mutu", "awal", "misipeta", "awalpeta", "tegur", "gantipeta", "halus", "platform"]

var _gagal := 0
var _jumlah := 0
var pt := "desa"                 # peta yang sedang diuji


## Pengganti GameManager: memakai SaveManager asli + mencatat pengiriman.
class GmUji extends Node:
	var kirim := 0
	func save_progress(id: String, d: Dictionary, s: int) -> bool:
		kirim += 1
		return SaveManager.save(id, d, s)
	func load_progress(id: String, s: int, m: Dictionary = {}) -> Dictionary:
		return SaveManager.load_progress(id, s, m)


func _initialize() -> void:
	await process_frame
	_hapus_simpanan()
	var pilih := OS.get_environment("JC_UJI").split(",", false)
	for b in BAGIAN:
		if pilih.is_empty() or b in pilih:
			var pilih_peta := OS.get_environment("JC_PETA").split(",", false)
			for p: String in UJI if b in PER_PETA else ["desa"]:
				if b in PER_PETA and not pilih_peta.is_empty() and not p in pilih_peta:
					continue
				pt = p
				print("== ", b, " ", p if b in PER_PETA else "")
				await call("_" + b)
			pt = "desa"
	_hapus_simpanan()
	print("JURAGAN: %d pemeriksaan, %d gagal" % [_jumlah, _gagal])
	print("HASIL: " + ("GAGAL" if _gagal > 0 else "LULUS"))
	quit(1 if _gagal > 0 else 0)


func _hapus_simpanan() -> void:
	for f in ["save.json", "save.json.bak", "tombol.json"]:
		DirAccess.remove_absolute(SaveManager.dir_for("juragan_cargo") + "/" + f)


func _cek(ok: bool, label: String) -> void:
	_jumlah += 1
	print(("  ok   " if ok else "  GAGAL ") + label)
	if not ok:
		_gagal += 1


func _fisik(n: int) -> void:
	for i in n:
		await physics_frame


# --- Data ----------------------------------------------------------------------------------------------

func _data() -> void:
	var mi: Dictionary = Data.json("misi")
	var dl: Dictionary = Data.json("dialog")
	var infs := {}
	for p: Dictionary in Data.json("peta").peta:
		infs[p.id] = JSON.parse_string(FileAccess.get_file_as_string(J + "peta/%s/jalur.json" % p.id))
		_cek(p.tersedia and not p.konsep and ResourceLoader.exists(J + "assets/peta/%s.jpg" % p.gambar) and ResourceLoader.exists(J + "assets/peta/%s_atas.jpg" % p.id), "peta %s terbuka, bergambar tangkapan layar asli" % p.nama)
		var ms := Data.misi_peta(p.id)
		_cek(ms.size() >= 15 and ms.any(func(q: Dictionary) -> bool: return "pickup" in q.kelas) and UJI.has(p.id), "%s: %d misi" % [p.nama, ms.size()])
		var asing := []
		for id in infs[p.id].tempat:
			var jn: String = infs[p.id].tempat[id].jenis
			if not load(J + "scripts/peta_mini.gd").WARNA_JENIS.has(jn) or not load(J + "scripts/peta_mini.gd").HURUF.has(jn):
				asing.append(jn)
		_cek(asing.is_empty() and infs[p.id].tempat.has("garasi") and infs[p.id].tempat.has("pom"), "%s: garasi, POM, dan ikon semua tempat ada %s" % [p.nama, asing])
	_cek(mi.misi.size() >= 12 and mi.muatan.size() >= 5, "%d misi, %d jenis muatan" % [mi.misi.size(), mi.muatan.size()])
	var buruk := []
	var dipakai := {}
	for m: Dictionary in mi.misi:
		dipakai[m.muatan] = true
		var inf: Dictionary = infs[m.peta]
		if m.bayar < 80000 or m.waktu < 90:
			buruk.append(m.id + ": bayaran/waktu belum diisi")
		if not inf.tempat.has(m.dari) or not inf.tempat.has(m.ke):
			buruk.append(m.id + ": tempat tidak ada")
			continue
		if not inf.tempat[m.dari].jenis in mi.asal[m.muatan] or not inf.tempat[m.ke].jenis in mi.tujuan[m.muatan]:
			buruk.append(m.id + ": tempat tidak cocok dengan barang")
		if inf.tempat[m.ke].npc == "" or inf.tempat[m.dari].npc == "":
			buruk.append(m.id + ": tanpa warga")
	_cek(buruk.is_empty(), "tiap misi punya pasangan tempat yang masuk akal %s" % [buruk])
	_cek(dipakai.size() == mi.muatan.size(), "semua jenis muatan punya misi (%s)" % ", ".join(dipakai.keys()))
	var kurang := []
	for w in mi.muatan:
		if dl.pesan.get(w, []).size() < 3:
			kurang.append("pesan " + w)
		for t in mi.asal[w]:
			if dl.ambil.get(t, []).size() < 3:
				kurang.append("ambil " + t)
		for t in mi.tujuan[w]:
			for k in ["senang", "utuh", "kurang", "terlambat", "basah"]:
				if dl.tiba.get(t, {}).get(k, []).size() < 3:
					kurang.append("tiba %s %s" % [t, k])
	_cek(kurang.is_empty(), "dialog lengkap, minimal 3 variasi per keadaan %s" % [kurang])
	var v := {"jumlah": 1, "satuan": "x", "tujuan": "x", "hilang": 1, "barang": "x", "berat": 1, "kuat": 1}
	var sisa := []
	var panjang := 0
	for t in _semua_teks(dl):
		panjang = maxi(panjang, t.length())
		if "{" in Data.isi_teks(t, v):
			sisa.append(t)
	_cek(sisa.is_empty() and panjang <= 130, "teks dialog terisi semua dan singkat (terpanjang %d huruf)" % panjang)
	var Mu = load(J + "scripts/muatan.gd")
	for k: Dictionary in Data.json("kendaraan").kendaraan:
		var isi := []
		for w in mi.muatan:
			var u: Array = mi.muatan[w].ukuran
			var a: Array = Mu.susun(k.bak, Vector3(u[0], u[1], u[2]), 6)
			if a.size() != 6 or a[5][0].y > float(k.bak.lantai) + 1.3:
				isi.append(w)
		_cek(isi.is_empty() and k.gandar.size() >= 2 and k.has("kelas"), "%s: semua muatan bisa disusun di bak %s" % [k.nama, isi])


func _semua_teks(d) -> Array:
	var o := []
	if d is String:
		o.append(d)
	elif d is Array:
		for x in d:
			o += _semua_teks(x)
	elif d is Dictionary:
		for x in d:
			o += _semua_teks(d[x])
	return o


func _bayaran() -> void:
	var m := Data.misi("apel_1")      # 10 peti, 230.000, 220 dtk, rapuh
	_cek(Data.bayaran(m, 10, 0, 100.0, false).total == 276000, "utuh dan cepat: bonus 20 persen")
	_cek(Data.bayaran(m, 10, 0, 100.0, false).keadaan == "senang", "keadaan senang")
	_cek(Data.bayaran(m, 7, 0, 100.0, false).total == 161000, "3 dari 10 hilang: dibayar 70 persen tanpa bonus")
	_cek(Data.bayaran(m, 7, 2, 100.0, false).total == 184000 and Data.bayaran(m, 7, 2, 100.0, false).hilang == 3, "barang rusak dibayar separuh")
	_cek(Data.bayaran(m, 10, 0, 500.0, false).total == 184000 and Data.bayaran(m, 10, 0, 500.0, false).keadaan == "terlambat", "terlambat: potong 20 persen")
	_cek(Data.bayaran(m, 0, 0, 100.0, false).total == 0, "semua hilang: nol, tidak minus")
	var s := Data.misi("sembako_1")
	_cek(Data.bayaran(s, 8, 0, 60.0, true).total == 127500 and Data.bayaran(s, 8, 0, 60.0, true).keadaan == "basah", "sembako basah: potong 15 persen")
	_cek(Data.bayaran(m, 10, 0, 100.0, true).keadaan == "senang", "apel tidak terpengaruh hujan")
	_cek(Data.alasan_tidak_bisa(Data.misi("bata_berat"), Data.kendaraan("tupai")) != "" and Data.alasan_tidak_bisa(Data.misi("bata_berat"), Data.kendaraan("kerbau")) == "", "syarat kapasitas misi berat")
	_cek(Data.rupiah(1234500) == "Rp1.234.500", "format rupiah")


func _beli() -> void:
	var gm := GmUji.new()
	var sp := Simpanan.new(gm)
	_cek(sp.milik == ["badak"] and Data.kendaraan("badak").harga == 0, "awal: Badak gratis")
	sp.uang = 500000
	_cek(sp.beli("tupai") != "" and sp.uang == 500000 and not "tupai" in sp.milik, "uang kurang ditolak, uang tetap")
	sp.uang = 1000000
	_cek(sp.beli("tupai") == "" and sp.uang == 100000 and "tupai" in sp.milik, "beli mengurangi uang tepat sekali")
	_cek(sp.beli("tupai") != "" and sp.uang == 100000 and sp.milik.count("tupai") == 1, "beli ulang ditolak, uang tetap")
	_cek(not sp.bayar(200000) and sp.uang == 100000 and not sp.bayar(-5), "uang tidak bisa minus")
	_cek(sp.beli("tidak_ada") != "", "kendaraan tak dikenal ditolak")
	var t := 0.0
	var n := 0
	for m: Dictionary in Data.json("misi").misi:
		if Data.alasan_tidak_bisa(m, Data.kendaraan("badak")) == "":
			t += m.bayar
			n += 1
	var rata := t / n
	var n1: float = (float(Data.kendaraan("tupai").harga) - float(Data.json("misi").modal_awal)) / rata
	var n2: float = float(Data.kendaraan("kerbau").harga) / rata
	_cek(n1 >= 3.0 and n1 <= 6.5 and n2 >= 8.0 and n2 <= 13.0, "harga tercapai: kendaraan ke-2 setelah %.1f antaran, ke-3 %.1f antaran berikutnya" % [n1, n2])
	gm.free()


func _simpan() -> void:
	_hapus_simpanan()
	var gm := GmUji.new()
	var a := Simpanan.new(gm)
	_cek(not a.muat(), "belum ada simpanan")
	a.uang = 777000
	a.milik = ["badak", "tupai"]
	a.dipakai = "tupai"
	a.warna["tupai"] = "toska"
	a.bensin["tupai"] = 12.5
	a.antaran = 9
	a.atur.kontrol = "miring"
	a.atur.grafis = 0
	_cek(a.simpan() and gm.kirim == 1, "simpan lewat GameManager.save_progress (ikut antrean sinkron)")
	var b := Simpanan.new(gm)
	_cek(b.muat() and b.uang == 777000 and b.milik == ["badak", "tupai"] and b.dipakai == "tupai" and b.warna_di("tupai") == "toska"
		and is_equal_approx(b.bensin_di("tupai"), 12.5) and b.antaran == 9 and b.atur.kontrol == "miring" and b.atur.grafis == 0, "muat kembali sama persis")
	_cek(SaveManager.load_progress("juragan_cargo", 1).schema_version == 1, "skema 1")
	b.dari_kamus({"uang": -50, "milik": ["tupai", "hantu", "tupai"], "dipakai": "hantu"})
	_cek(b.uang == 0 and b.milik == ["badak", "tupai"] and b.dipakai == "badak", "data rusak dibersihkan")
	gm.free()
	_hapus_simpanan()


# --- Penunjuk arah ----------------------------------------------------------------------------------------

func _rute() -> void:
	var w := Dunia.new()
	root.add_child(w)
	w.muat(pt)
	var inf: Dictionary = w.info
	var j = w.jalur
	var gagal := []
	var jml := 0
	var lewat_cabang := 0
	for a in inf.tempat:
		for b in inf.tempat:
			if a == b:
				continue
			jml += 1
			var ta: Dictionary = inf.tempat[a]
			var tb: Dictionary = inf.tempat[b]
			var r := Rute.new()
			r.atur(w)
			r.perbarui(b, tb, [int(ta.jalan), float(ta.s), 0.0])
			var g := r.garis(tb)
			var lompat := 0.0
			for i in g.size() - 2:
				lompat = maxf(lompat, g[i].distance_to(g[i + 1]))
			# jarak terpendek dihitung ulang dengan cara lain: cabang + sisi lingkaran terpendek + cabang
			var ideal := absf(float(ta.s) - float(tb.s))
			if ta.jalan != tb.jalan or int(ta.jalan) == 0:
				var m0: float = w.jalan[int(ta.jalan)].simpang if ta.jalan > 0 else float(ta.s)
				var m1: float = w.jalan[int(tb.jalan)].simpang if tb.jalan > 0 else float(tb.s)
				var d: float = fposmod(m1 - m0, j.panjang)
				ideal = minf(d, j.panjang - d) + (float(ta.s) if ta.jalan > 0 else 0.0) + (float(tb.s) if tb.jalan > 0 else 0.0)
			if inf.has("simpul"):
				ideal = _jarak_jaringan(w, [int(ta.jalan), float(ta.s)], [int(tb.jalan), float(tb.s)])
			if int(ta.jalan) > 0 or int(tb.jalan) > 0:
				lewat_cabang += 1
			if g.size() < 2 or g[-1].distance_to(Vector2(tb.pos[0], tb.pos[2])) > 0.5 or absf(r.jarak - ideal) > 1.0 or lompat > 12.0:
				gagal.append("%s>%s %.0f/%.0f lompat %.0f" % [a, b, r.jarak, ideal, lompat])
	_cek(gagal.is_empty() and lewat_cabang > 50, "rute ada, menyambung, dan terpendek untuk %d pasangan tempat (%d lewat jalan cabang) %s" % [jml, lewat_cabang, gagal.slice(0, 4)])
	var r := Rute.new()
	r.atur(w)
	var t: Dictionary = inf.tempat[UJI[pt].pusat]
	var s: float = float(t.s) - 300.0
	r.perbarui(UJI[pt].pusat, t, [0, s, 0.0])
	var a0 := r.arah
	while s > float(t.s) - j.panjang * 0.5 - 120.0:      # sengaja salah arah
		s -= 5.0
		r.perbarui(UJI[pt].pusat, t, [0, fposmod(s, j.panjang), 0.0])
	if inf.has("simpul"):      # jaringan: rute boleh berganti di tiap simpang, tetapi sedikit dan selalu yang terpendek
		var id0 := _jarak_jaringan(w, [0, fposmod(s, j.panjang)], [int(t.jalan), float(t.s)])
		_cek(r.hitung_ulang >= 1 and r.hitung_ulang <= 6 and absf(r.jarak - id0) < 71.0, "salah jalan jauh: rute dihitung ulang (%d kali), sisa %.0f m, terpendek %.0f m" % [r.hitung_ulang, r.jarak, id0])
	else:
		_cek(r.arah == -a0 and r.hitung_ulang == 1, "salah jalan jauh: rute dihitung ulang sekali ke arah lain")
	var maju: Vector3 = j.arah(t.s - 80.0)
	r.perbarui(UJI[pt].pusat, t, [0, t.s - 80.0, 0.0])
	var p := r.petunjuk(t, maju)
	_cek(p.teks == "Tujuan di %s 80 m" % ("kanan" if t.sisi > 0 else "kiri"), "petunjuk tujuan: " + p.teks)
	_cek(r.petunjuk(t, -maju).teks == "Putar balik", "hadap terbalik: Putar balik")
	# simpang: petunjuk belok harus cocok dengan arah cabang yang sesungguhnya
	var salah := []
	if inf.has("simpul"):
		await _rute_jaringan(w)
		return
	for i in range(1, w.jalan.size()):
		var c = w.jalan[i]
		var tj := ""
		for id in inf.tempat:
			if int(inf.tempat[id].jalan) == i:
				tj = id
		for sisi in [1.0, -1.0]:
			var q := Rute.new()
			q.atur(w)
			var s0: float = c.simpang - 60.0 * sisi
			q.perbarui(tj, inf.tempat[tj], [0, fposmod(s0, j.panjang), 0.0])
			var ar: Vector3 = j.arah(s0) * sisi
			var ke: Vector3 = c.di(20.0) - c.di(0.0)
			var kn: bool = ar.x * ke.z - ar.z * ke.x > 0.0
			var h := q.petunjuk(inf.tempat[tj], ar)
			if not str(h.teks).begins_with("Belok %s ke " % ("kanan" if kn else "kiri")):
				salah.append("%s %s: %s" % [tj, sisi, h.teks])
	_cek(salah.is_empty(), "petunjuk belok di %d simpang dari dua arah benar %s" % [w.jalan.size() - 1, salah])
	# keluar jalur di cabang yang salah: rute diarahkan kembali
	r = Rute.new()
	r.atur(w)
	r.perbarui(UJI[pt].pusat, t, [2, 50.0, 0.0])
	_cek(r.ruas.size() == 2 and r.ruas[0][0] == 2 and r.ruas[0][3] == -1 and r.ruas[1][0] == 0, "tersesat di cabang lain: rute keluar dulu ke jalan utama")
	w.queue_free()
	await process_frame


# --- Sentuhan ---------------------------------------------------------------------------------------------

## Jarak terpendek di jaringan kota, dihitung dengan cara lain (Floyd-Warshall antar simpul).
func _jarak_jaringan(w: Node3D, a: Array, b: Array) -> float:
	var sp: Array = w.info.simpul
	var n := sp.size()
	if not w.has_meta("floyd"):
		var m := []
		for i in n:
			var br := []
			for k in n:
				var best := 0.0 if i == k else 1e9
				for x: Array in sp[i]:
					for y: Array in sp[k]:
						if int(x[0]) == int(y[0]):
							best = minf(best, _di_jalan(w, int(x[0]), x[1], y[1]))
				br.append(best)
			m.append(br)
		for k in n:
			for i in n:
				for j in n:
					m[i][j] = minf(m[i][j], m[i][k] + m[k][j])
		w.set_meta("floyd", m)
	var f: Array = w.get_meta("floyd")
	var hasil := _di_jalan(w, a[0], a[1], b[1]) if a[0] == b[0] else 1e9
	for i in n:
		for x: Array in sp[i]:
			if int(x[0]) != a[0]:
				continue
			for k in n:
				for y: Array in sp[k]:
					if int(y[0]) == b[0]:
						hasil = minf(hasil, _di_jalan(w, a[0], a[1], x[1]) + f[i][k] + _di_jalan(w, b[0], y[1], b[1]))
	return hasil


func _di_jalan(w: Node3D, j: int, a: float, b: float) -> float:
	var d := absf(a - b)
	return minf(d, w.jalan[j].panjang - d) if w.jalan[j].tutup else d


## Kota: petunjuk belok di tiap simpang dari semua arah cocok dengan arah jalan sesungguhnya; bundaran disebut.
func _rute_jaringan(w: Node3D) -> void:
	var salah := []
	var n := 0
	for e: Array in w.info.simpul:
		for ar in 2:
			var a: Array = e[ar]
			var b: Array = e[1 - ar]
			var ja = w.jalan[int(a[0])]
			var jb = w.jalan[int(b[0])]
			for da in [1.0, -1.0]:
				for db in [1.0, -1.0]:
					var s0: float = a[1] - 35.0 * da
					var s1: float = b[1] + 30.0 * db
					if (not ja.tutup and (s0 < 0.0 or s0 > ja.panjang)) or (not jb.tutup and (s1 < 0.0 or s1 > jb.panjang)):
						continue
					if ja.tutup:
						s0 = fposmod(s0, ja.panjang)
					if jb.tutup:
						s1 = fposmod(s1, jb.panjang)
					var q := Rute.new()
					q.atur(w)
					var tj := {"s": s1, "jalan": int(b[0]), "sisi": 1, "pos": [0, 0, 0], "arah": [1, 0], "uk": [1, 1]}
					q.perbarui("x", tj, [int(a[0]), s0, 0.0])
					if q.ruas.size() != 2 or absf(q.jarak - 65.0) > 1.0:
						salah.append("rute %s" % [q.ruas])
						continue
					n += 1
					var h: Vector3 = ja.arah(s0) * da
					var k: Vector3 = jb.arah(b[1] + 8.0 * db) * db
					var kata := "Belok %s" % ("kanan" if h.x * k.z - h.z * k.x > 0.0 else "kiri")
					if not ja.bundar.is_empty() and absf(ja.beda(a[1], ja.bundar[0])) < 1.0:
						kata = "Bundaran"
					var t: String = q.petunjuk(tj, h).teks
					if not t.begins_with(kata):
						salah.append("%s, harusnya %s" % [t, kata])
	_cek(salah.is_empty() and n > 40, "petunjuk belok di %d simpang, %d gerakan, benar %s" % [w.info.simpul.size(), n, salah.slice(0, 4)])
	var lompat := 0.0
	for a in w.info.tempat:      # garis lajur menerus dan mengelilingi bundaran, tidak menembusnya
		for b in w.info.tempat:
			if a == b:
				continue
			var ta: Dictionary = w.info.tempat[a]
			var q := Rute.new()
			q.atur(w)
			q.perbarui(b, w.info.tempat[b], [int(ta.jalan), float(ta.s), 0.0])
			var t := q.titik(2.0, 1.4)
			for i in t.size():
				if i > 0:
					lompat = maxf(lompat, t[i].distance_to(t[i - 1]))
				for bd: float in w.jalur.bundar:
					if t[i].distance_to(w.jalur.di(bd)) < 9.5:
						salah.append("%s>%s menembus bundaran" % [a, b])
	_cek(salah.is_empty() and lompat < 4.0, "garis lajur menerus (celah terbesar %.1f m) dan mengelilingi bundaran %s" % [lompat, salah.slice(0, 3)])
	w.queue_free()
	await process_frame


func _tekan(h: Control, i: int, p: Vector2, turun: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = turun
	h._input(e)


func _seret(h: Control, i: int, p: Vector2, r: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	e.relative = r
	h._input(e)


func _sentuh() -> void:
	DirAccess.remove_absolute(Hud.BERKAS)
	var lp := CanvasLayer.new()
	root.add_child(lp)
	var h := Hud.new()
	lp.add_child(h)
	h.siapkan(JSON.parse_string(FileAccess.get_file_as_string(J + "peta/desa/jalur.json")))
	h.size = Vector2(1280, 720)
	h.atur_kontrol("tombol", false)
	var t := func(n: String) -> Vector2: return h.kotak_tombol(n).get_center()
	_tekan(h, 0, t.call("kiri"), true)
	_tekan(h, 1, t.call("gas"), true)
	_tekan(h, 2, t.call("klakson"), true)
	_cek(h.tekan.has("kiri") and h.tekan.has("gas") and h.tekan.has("klakson") and h.setir() == -1.0, "tiga jari: belok + gas + klakson bersamaan")
	_tekan(h, 1, t.call("gas"), false)
	_cek(h.tekan.has("kiri") and not h.tekan.has("gas") and h.tekan.has("klakson"), "lepas gas, jari lain tetap")
	_tekan(h, 1, t.call("gas"), true)
	_seret(h, 1, t.call("rem"), t.call("rem") - t.call("gas"))
	_cek(h.tekan.has("rem") and not h.tekan.has("gas"), "jari bergeser dari gas ke rem")
	h.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_cek(h.tekan.is_empty() and h._jari.is_empty(), "aplikasi ditinggal: tidak ada tombol macet")
	_tekan(h, 1, t.call("rem"), false)
	_cek(h.tekan.is_empty(), "jari diangkat setelah kembali: tetap bersih")
	h.atur_kontrol("setir", false)
	var c: Vector2 = t.call("setir")
	var r0: float = h.kotak_tombol("setir").size.x * 0.42
	_tekan(h, 0, c + Vector2(0, -r0), true)
	_tekan(h, 1, t.call("gas"), true)
	_tekan(h, 2, t.call("klakson"), true)
	for i in 8:
		_seret(h, 0, c + Vector2.from_angle(-PI * 0.5 + (i + 1) * 0.15) * r0, Vector2.ZERO)
	_cek(h.setir() > 0.4 and h.tekan.has("gas") and h.tekan.has("klakson"), "setir putar ke kanan (%.2f) + gas + klakson tengah setir" % h.setir())
	h.lepas_semua()
	for i in 90:
		h._process(1.0 / 60.0)
	_cek(absf(h.setir()) < 0.01, "setir kembali lurus setelah dilepas")
	for u in [Vector2(1280, 720), Vector2(1560, 720), Vector2(1600, 720), Vector2(1280, 960)]:
		for k in ["tombol", "setir"]:
			h.size = u
			h.atur_kontrol(k, false, true, true)
			var bt := []
			var daftar := []
			for n in h.letak:
				if (n == "setir" and k == "setir") or (n != "setir" and n != "muat" and h._t[n].visible and not (k == "setir" and n == "klakson")):
					daftar.append(n)
			for i in daftar.size():
				if not Rect2(Vector2.ZERO, u).encloses(h.kotak_tombol(daftar[i])):
					bt.append(daftar[i] + " keluar")
				for q in range(i + 1, daftar.size()):
					if h.kotak_tombol(daftar[i]).grow(-2).intersects(h.kotak_tombol(daftar[q]).grow(-2)):
						bt.append(daftar[i] + "+" + daftar[q])
			_cek(bt.is_empty(), "tombol tidak bertumpuk %dx%d %s %s" % [u.x, u.y, k, bt])
	h.size = Vector2(1280, 720)
	h.atur_kontrol("tombol", false)
	h.ubah = true
	var g0: Rect2 = h.kotak_tombol("gas")
	_tekan(h, 0, g0.get_center(), true)
	_seret(h, 0, g0.get_center() + Vector2(-60, -40), Vector2(-60, -40))
	h.ubah_ukuran(1.2)
	h.simpan_letak()
	var h2 := Hud.new()
	lp.add_child(h2)
	h2.siapkan(h.peta.info)
	h2.size = Vector2(1280, 720)
	h2.atur_kontrol("tombol", false)
	var r1: Rect2 = h2.kotak_tombol("gas")
	_cek(r1.size.x > g0.size.x * 1.15 and r1.get_center().distance_to(g0.get_center() + Vector2(-60, -40)) < 2.0, "letak dan ukuran tombol tersimpan di HP")
	h2.letak_awal()
	_cek(h2.kotak_tombol("gas") == g0, "kembalikan semula")
	DirAccess.remove_absolute(Hud.BERKAS)
	lp.queue_free()
	await process_frame


# --- Menyetir ---------------------------------------------------------------------------------------------

func _mobil(d: Dictionary, induk: Node, t: Transform3D) -> RigidBody3D:
	var k := Kendaraan.new()
	k.siapkan(d)
	induk.add_child(k)
	k.taruh(t.origin, t.basis)
	return k


## Sopir otomatis menempuh rute lengkap dengan simpang, tiap kendaraan ke cabang berbeda, bermuatan penuh.
func _cabang() -> void:
	var w := Dunia.new()
	root.add_child(w)
	w.muat(pt)
	var n := 0
	for d: Dictionary in Data.json("kendaraan").kendaraan:
		var c: Array = UJI[pt].cabang[n]
		n += 1
		for arah in [c, [c[1], c[0]]]:
			var ta: Dictionary = w.tempat(arah[0])
			var tb: Dictionary = w.tempat(arah[1])
			var r := Rute.new()
			r.atur(w)
			r.perbarui(arah[1], tb, [int(ta.jalan), float(ta.s), 0.0])
			var ja = w.jalan[int(ta.jalan)]
			var k := _mobil(d, w, Transform3D(ja.basis_di(ta.s, r.ruas[0][3]), ja.lajur(ta.s, r.ruas[0][3])))
			var bak: Dictionary = d.bak
			k.atur_muatan(d.muatan_maks, Vector3(0, bak.lantai + 0.35, (bak.depan + bak.belakang) * 0.5))
			await _fisik(60)
			var sp := Sopir.new()
			sp.ikuti(r.titik(2.0, 1.3))
			var dt := 0.0
			var miring := 0.0
			var keluar := -9.0           # seberapa jauh pusat kendaraan melewati tepi perkerasan
			while not sp.sampai and dt < 200.0 and sp.tersangkut < 6.0:
				sp.langkah(k, 1.0 / 60.0)
				await physics_frame
				dt += 1.0 / 60.0
				miring = maxf(miring, rad_to_deg(k.global_transform.basis.y.angle_to(Vector3.UP)))
				var best := 99.0
				for q in w.jalan:
					best = minf(best, q.jarak_ke(k.global_position, q.terdekat(k.global_position)) - q.lebar * 0.5)
				for e: Array in w.info.get("simpul", []):      # muka simpang dan bundaran juga jalan
					var o: Vector3 = w.jalan[int(e[0][0])].di(e[0][1])
					var bd: bool = not w.jalan[int(e[0][0])].bundar.is_empty() and absf(w.jalan[int(e[0][0])].beda(e[0][1], w.jalan[int(e[0][0])].bundar[0])) < 1.0
					if Vector2(o.x - k.global_position.x, o.z - k.global_position.z).length() < (20.0 if bd else 11.0):
						best = minf(best, 0.0)
				keluar = maxf(keluar, best)
			_cek(sp.sampai and sp.simpangan < 3.0 and keluar < 0.8 and miring < 25.0, "%s penuh: %s ke %s, %.0f m dalam %.0f dtk, menyimpang %.1f m, tepi %.1f m, miring %.0f derajat" % [d.nama, arah[0], arah[1], r.jarak, dt, sp.simpangan, keluar, miring])
			if not sp.sampai:
				print("    berhenti di ", k.global_position, " titik ke ", sp.ke, "/", sp.lintasan.size(), " ", sp.lintasan[sp.ke])
			k.queue_free()
			await process_frame
	w.queue_free()
	await process_frame


func _fisika() -> void:
	var w := Dunia.new()
	root.add_child(w)
	w.muat(pt)
	var j = w.jalur
	var puncak := 0.0
	for q: Vector3 in j.titik:
		puncak = maxf(puncak, q.y)
	for d: Dictionary in Data.json("kendaraan").kendaraan:
		for muatan in [0.0, float(d.muatan_maks)]:
			var tag := "%s %s" % [d.nama, "muatan penuh" if muatan > 0 else "kosong"]
			var k := _mobil(d, w, Transform3D(j.basis_di(60.0), j.lajur(60.0, 1)))
			var bak: Dictionary = d.bak
			k.atur_muatan(muatan, Vector3(0, bak.lantai + 0.35, (bak.depan + bak.belakang) * 0.5))
			await _fisik(90)
			_cek(k.di_tanah == k.roda.size() and k.linear_velocity.length() < 0.08, "%s: diam stabil di jalan (v=%.3f)" % [tag, k.linear_velocity.length()])
			var sp := Sopir.new()
			sp.mulai(j, k.global_position, 1)
			sp.maks = 15.0
			var tempuh := 0.0
			var lalu: float = sp.s
			var detik := 0.0
			var miring := 0.0
			var lepas := 0.0
			var tinggi := -99.0
			var macet := 0.0
			var vmaks := 0.0
			while tempuh < j.panjang and detik < 420.0 and macet < 8.0:
				sp.langkah(k, 1.0 / 60.0)
				await physics_frame
				detik += 1.0 / 60.0
				tempuh += j.beda(lalu, sp.s)
				lalu = sp.s
				macet = maxf(macet, sp.tersangkut)
				miring = maxf(miring, rad_to_deg(k.global_transform.basis.y.angle_to(Vector3.UP)))
				var c: Vector3 = j.di(sp.s)
				# di bundaran lajurnya memang melebar mengelilingi pulau; yang dihitung simpangan dari lajur itu
				lepas = maxf(lepas, absf(Vector2(k.global_position.x - c.x, k.global_position.z - c.z).length() - (j.geser_lajur(sp.s) - j.lebar * 0.25)))
				tinggi = maxf(tinggi, k.global_position.y)
				vmaks = maxf(vmaks, k.laju)
			_cek(tempuh >= j.panjang, "%s: satu putaran %.0f m dalam %.0f dtk (macet terlama %.1f dtk, laju maks %.0f km/j)" % [tag, tempuh, detik, macet, vmaks * 3.6])
			_cek(tinggi > puncak - 2.0 and lepas < j.lebar * 0.5 + 1.0 and miring < 25.0, "%s: sampai puncak y=%.0f, tetap di jalan (%.1f m), miring maks %.1f derajat, bensin %.1f L" % [tag, tinggi, lepas, miring, d.tangki - k.bensin])
			k.taruh(j.lajur(300.0, 1), j.basis_di(300.0))
			k.gas = 0.0
			k.rem = 0.0
			k.stir = 0.0
			await _fisik(30)
			k.linear_velocity = -k.global_transform.basis.z * 13.9
			k.gigi = 3
			await _fisik(2)
			var v0: float = k.laju
			var p0 := k.global_position
			k.rem = 1.0
			var n := 0
			while k.laju > 0.3 and n < 600:
				await physics_frame
				n += 1
			var jr := k.global_position.distance_to(p0)
			_cek(v0 > 13.0 and jr > 5.0 and jr < 22.0, "%s: berhenti dari %.0f km/j dalam %.1f m, %.1f dtk" % [tag, v0 * 3.6, jr, n / 60.0])
			await _fisik(150)
			_cek(k.gigi == -1 and k.laju < -1.0, "%s: tahan rem saat berhenti = mundur (%.1f km/j)" % [tag, k.laju * 3.6])
			k.rem = 0.0
			k.taruh(j.lajur(300.0, 1), j.basis_di(300.0))
			k.tuas = true
			await _fisik(30)
			k.rem = 1.0
			await _fisik(90)
			var diam: bool = absf(k.laju) < 0.1
			k.rem = 0.0
			k.mundur = true
			k.gas = 1.0
			await _fisik(120)
			_cek(diam and k.gigi == -1 and k.laju < -1.5, "%s: pemilih R + gas = mundur (%.1f km/j), rem saja tetap diam" % [tag, k.laju * 3.6])
			k.mundur = false
			await _fisik(150)
			_cek(k.gigi >= 1 and k.laju > 1.0, "%s: pemilih D + gas = maju lagi (%.1f km/j)" % [tag, k.laju * 3.6])
			k.gas = 0.0
			k.tuas = false
			var sn := 0.0
			for q in range(0, int(j.panjang), 10):
				if absf(j.arah(q).y) > absf(j.arah(sn).y):
					sn = q
			k.taruh(j.lajur(sn, 1), j.basis_di(sn))
			await _fisik(60)
			p0 = k.global_position
			await _fisik(300)
			_cek(k.global_position.distance_to(p0) < 0.25, "%s: diam di tanjakan %.0f%% tanpa rem (geser %.2f m/5 dtk)" % [tag, absf(j.arah(sn).y) * 100, k.global_position.distance_to(p0)])
			k.queue_free()
			await process_frame
	w.queue_free()
	await process_frame


# --- Sesi bermain --------------------------------------------------------------------------------------------

func _sesi(uang := 100000, kend := "badak", lalin := false) -> Node3D:
	var sp := Simpanan.new(null)
	sp.uang = uang
	if not kend in sp.milik:
		sp.milik.append(kend)
	sp.dipakai = kend
	sp.atur.lalu_lintas = lalin
	sp.atur.cuaca = "cerah"
	var g = load(J + "scripts/permainan.gd").new()
	root.add_child(g)
	g.mulai(sp, pt, "", null)
	g.masukan = false
	g.k.tuas = false
	g.dunia.suasana.cuaca_acak = false
	return g


func _tutup(g: Node) -> void:
	g.queue_free()
	await process_frame
	await process_frame


func _parkir(g: Node, id: String) -> void:
	var t: Transform3D = g.dunia.parkir(id)
	g.sopir = null
	g.k.gas = 0.0
	g.k.rem = 0.0
	g.k.taruh(t.origin, t.basis)


func _sampai(syarat: Callable, detik := 12.0) -> bool:
	for i in int(detik * 60):
		if syarat.call():
			return true
		await physics_frame
	return syarat.call()


func _muatan() -> void:
	var g := _sesi()
	g.pilih_misi("sayur_2")
	g.k.taruh(g.dunia.jalur.lajur(300.0, 1), g.dunia.jalur.basis_di(300.0))
	g.muatan.isi(g.k, g.k.data.bak, "sayur", Data.muatan("sayur"), 12)
	await _fisik(120)
	_cek(g.muatan.di_bak() == 12 and is_equal_approx(g.k.massa_muatan, 216.0), "12 keranjang diam di bak, massa kendaraan bertambah 216 kg")
	var sp := Sopir.new()
	sp.mulai(g.dunia.jalur, g.k.global_position, 1)
	sp.maks = 11.0
	g.sopir = sp
	var kendur := false
	for i in 60 * 25:
		await physics_frame
		kendur = kendur or g.muatan.longgar > 0.0
	_cek(g.muatan.di_bak() == 12 and not kendur, "menyetir wajar 25 dtk: tali tidak kendur, tidak ada yang jatuh")
	g.sopir = null
	g.k.taruh(g.dunia.jalur.lajur(300.0, 1), g.dunia.jalur.basis_di(300.0))
	await _fisik(20)
	for i in 14:      # guncangan keras kiri-kanan
		g.k.linear_velocity = g.k.linear_velocity.normalized() * 6.0 + g.k.global_transform.basis.x * (15.0 if i % 2 == 0 else -15.0) + Vector3.UP * 2.0
		await _fisik(14)
	await _fisik(30)
	var sisa: int = g.muatan.di_bak()
	_cek(sisa < 12, "guncangan keras: muatan berjatuhan (sisa %d dari 12)" % sisa)
	_cek(g.muatan.terlepas.size() == 12 - sisa and g.k.massa_muatan < 216.0, "barang jatuh menjadi benda di jalan, massa berkurang")
	g.k.taruh(g.k.global_position + Vector3.UP * 0.2, g.k.global_transform.basis)
	await _fisik(60)
	var dekat: int = g.muatan.dekat(200.0)
	_cek(g.muatan.muat_kembali(200.0) == dekat and g.muatan.di_bak() == sisa + dekat, "muat kembali %d barang" % dekat)
	await _tutup(g)
	# bambu panjang menjulur dari bak pickup tetapi muat seluruhnya di truk besar
	for q in [["badak", true], ["gajah", false]]:
		var bak: Dictionary = Data.kendaraan(q[0]).bak
		var uk: Array = Data.muatan("bambu").ukuran
		var s: Array = load(J + "scripts/muatan.gd").susun(bak, Vector3(uk[0], uk[1], uk[2]), 4)
		var ujung := 0.0
		var depan := 99.0
		for e in s:
			ujung = maxf(ujung, e[0].z + float(uk[2]) * 0.5)
			depan = minf(depan, e[0].z - float(uk[2]) * 0.5)
		_cek((ujung > float(bak.belakang) + 0.3) == q[1] and depan >= float(bak.depan) - 0.02, "bambu di %s: %s, tidak menembus kabin" % [q[0], "menjulur %.1f m" % (ujung - float(bak.belakang)) if q[1] else "muat di bak"])


func _misi() -> void:
	# misi penuh: sopir otomatis menempuh rute sungguhan dari garasi ke pengirim lalu ke penerima
	var g := _sesi()
	var uang0: int = g.sp.uang
	var hasil := []
	g.misi_selesai.connect(func(h: Dictionary) -> void: hasil.append(h))
	_cek(g.pilih_misi("galon_1") and g.keadaan == "ke_asal", "misi dipilih, menuju pengirim")
	for tahap in ["ambil", "antar"]:
		var id: String = g.tujuan()
		await _fisik(30)
		var pj: Array = g.dunia.cari_jalan(g.k.global_position)
		g.k.taruh(g.dunia.jalan[pj[0]].lajur(pj[1], g.rute.arah), g.dunia.jalan[pj[0]].basis_di(pj[1], g.rute.arah))
		await _fisik(15)
		var sp := Sopir.new()
		sp.ikuti(g.rute.titik(2.0, 1.4))
		g.sopir = sp
		var ok: bool = await _sampai(func() -> bool: return g.di_lapak(id, 3.0) or (g.rute.jarak < 8.0 and g.k.kmj() < 2.0), 200.0)
		_cek(ok and g.muatan.di_bak() == (8 if tahap == "antar" else 0), "%s: sopir otomatis mengikuti rute sampai %s, muatan %d" % [tahap, g.dunia.tempat(id).nama, g.muatan.di_bak()])
		_parkir(g, id)
		_cek(await _sampai(func() -> bool: return g.dialog.visible), "%s: dialog muncul saat berhenti di lapak (%s)" % [tahap, g.dialog._nama.text])
		_cek(g.terkunci and not g.hud.visible, "%s: kendaraan ditahan selama dialog" % tahap)
		g.dialog.lewati()
		if tahap == "ambil":
			g.dialog.pilih(1)
			await _fisik(90)
			_cek(g.keadaan == "ke_asal" and not g.dialog.visible, "Nanti dulu: misi tetap menunggu, dialog tidak berulang")
			g.k.taruh(g.dunia.jalur.lajur(1200.0, 1), g.dunia.jalur.basis_di(1200.0))
			await _fisik(40)
			_parkir(g, id)
			await _sampai(func() -> bool: return g.dialog.visible)
			g.dialog.pilih(0)
			_cek(await _sampai(func() -> bool: return g.keadaan == "ke_tujuan"), "Terima: animasi muat lalu berangkat")
			_cek(g.muatan.di_bak() == 8 and not g.terkunci, "8 galon di bak")
		else:
			g.dialog.pilih(0)
			g.dialog.pilih(0)
			g._bongkar()
			_cek(await _sampai(func() -> bool: return g.keadaan == "bebas"), "bongkar selesai")
			g._selesai()
			g._bongkar()
	_cek(hasil.size() == 1 and g.sp.uang == uang0 + int(hasil[0].total) and g.sp.antaran == 1, "dibayar tepat sekali: %s (%s)" % [Data.rupiah(hasil[0].total), hasil[0].keadaan])
	_cek(hasil[0].total == Data.bayaran(Data.misi("galon_1"), 8, 0, 60.0, false).total, "bayaran sesuai aturan (utuh + cepat)")
	_cek(g.muatan.di_bak() == 0 and g.k.massa_muatan == 0.0, "bak kosong lagi")
	uang0 = g.sp.uang
	g.pilih_misi("apel_1")
	_parkir(g, "kebun_apel")
	await _sampai(func() -> bool: return g.dialog.visible)
	g.dialog.pilih(0)
	await _sampai(func() -> bool: return g.keadaan == "ke_tujuan")
	g.muatan.jatuhkan(3)
	_cek(g.muatan.di_bak() == 7, "3 peti apel jatuh")
	_parkir(g, "pasar")
	await _sampai(func() -> bool: return g.dialog.visible)
	_cek("3 peti" in str(g.dialog._balon[1]), "penerima menyebut jumlah yang hilang: " + str(g.dialog._balon[1]))
	g.dialog.pilih(0)
	await _sampai(func() -> bool: return g.keadaan == "bebas")
	_cek(g.sp.uang == uang0 + 161000, "muatan jatuh mengurangi bayaran: 230.000 menjadi %s" % Data.rupiah(g.sp.uang - uang0))
	await _tutup(g)
	g = _sesi(0, "tupai")
	_cek(not g.pilih_misi("bata_berat"), "misi 1.300 kg ditolak untuk Tupai")
	await _tutup(g)


## Misi contoh tiap peta ditempuh sopir otomatis sampai dibayar, semua misi peta itu punya rute dan dialog.
func _misipeta() -> void:
	var g := _sesi()
	var buruk := []
	for m: Dictionary in Data.misi_peta(pt):
		var ru := Rute.new()
		ru.atur(g.dunia)
		var ta: Dictionary = g.dunia.tempat(m.dari)
		if not ru.perbarui(m.ke, g.dunia.tempat(m.ke), [int(ta.jalan), float(ta.s), 0.0]) or ru.jarak < 40.0 or ru.jarak / float(m.waktu) > 9.5:
			buruk.append("%s %.0f m %d dtk" % [m.id, ru.jarak, m.waktu])
	_cek(buruk.is_empty(), "rute semua %d misi ada dan waktunya cukup %s" % [Data.misi_peta(pt).size(), buruk])
	for id: String in UJI[pt].penuh:
		var uang0: int = g.sp.uang
		var m := Data.misi(id)
		var ok: bool = g.pilih_misi(id)
		for tahap in ["ambil", "antar"]:
			var tj: String = g.tujuan()
			await _fisik(30)
			var pj: Array = g.dunia.cari_jalan(g.k.global_position)
			g.k.taruh(g.dunia.jalan[pj[0]].lajur(pj[1], g.rute.arah), g.dunia.jalan[pj[0]].basis_di(pj[1], g.rute.arah))
			await _fisik(15)
			var sp := Sopir.new()
			sp.ikuti(g.rute.titik(2.0, 1.4))
			g.sopir = sp
			ok = ok and await _sampai(func() -> bool: return g.di_lapak(tj, 3.0) or (g.rute.jarak < 8.0 and g.k.kmj() < 2.0), 260.0)
			if not ok:
				print("    berhenti di ", g.k.global_position, " rute ", g.rute.ruas, " sisa ", g.rute.jarak, " menyimpang ", sp.simpangan, " tahap ", tahap)
			_parkir(g, tj)
			ok = ok and await _sampai(func() -> bool: return g.dialog.visible)
			g.dialog.lewati()
			g.dialog.pilih(0)
			ok = ok and await _sampai(func() -> bool: return g.keadaan == ("ke_tujuan" if tahap == "ambil" else "bebas"))
		_cek(ok and g.sp.uang == uang0 + Data.bayaran(m, m.jumlah, 0, 10.0, false).total, "%s: %s ke %s selesai, dibayar %s" % [id, g.dunia.tempat(m.dari).nama, g.dunia.tempat(m.ke).nama, Data.rupiah(g.sp.uang - uang0)])
	_cek(not g.pilih_misi("sayur_1" if pt != "desa" else "ikan_1"), "misi peta lain ditolak")
	await _tutup(g)


## Menerobos lampu merah hanya ditegur, tidak didenda.
func _tegur() -> void:
	pt = "kota"
	var g := _sesi()
	await _fisik(30)
	var lp: Node3D = g.lampu_lalin
	var p: Dictionary = lp.simpang[0]
	var j = g.dunia.jalan[int(p.j[0])]
	var s0: float = p.s[0] - float(p.muka[0]) - 9.0
	var uang: int = g.sp.uang
	for merah in [true, false]:
		for i in 4000:      # tunggu keadaan yang diinginkan
			if (lp.keadaan(0, 0) == 0) == merah and lp.keadaan(0, 0) != 1 and (merah or lp.keadaan(0, 0) == 2):
				break
			await physics_frame
		g._tegur = 0.0
		g._jalan_lalu = []
		g.k.taruh(j.lajur(s0, 1), j.basis_di(s0))
		await _fisik(15)
		g.k.linear_velocity = -g.k.global_transform.basis.z * 9.0
		g.k.gas = 0.6
		var kena := false
		for i in 150:
			await physics_frame
			kena = kena or g._tegur > 0.0
		g.k.gas = 0.0
		_cek(kena == merah and g.sp.uang == uang, "lewat saat %s: %s, uang tetap" % ["merah" if merah else "hijau", "ditegur" if merah else "tidak ditegur"])
	await _tutup(g)
	pt = "desa"


## Titik mulai tiap peta: di garasi, kosong, menghadap jalan.
func _awalpeta() -> void:
	var g := _sesi(100000, "gajah", true)
	await _fisik(60)
	var gr: Dictionary = g.dunia.tempat("garasi")
	var hdp: Vector3 = -g.k.global_transform.basis.z
	_cek(gr.nama == "Garasi Juragan Cargo" and g.di_lapak("garasi", 0.0) and hdp.dot(Vector3(gr.arah[0], 0, gr.arah[1])) > 0.98 and g.k.linear_velocity.length() < 0.1, "mulai terparkir di Garasi Juragan Cargo, menghadap jalan (kendaraan terbesar)")
	var tubuh := []
	for e: Dictionary in g.k.get_world_3d().direct_space_state.intersect_shape(_kotak_uji(g.k), 8):
		tubuh.append(e.collider.get_meta("permukaan", "?"))
	_cek(tubuh.is_empty(), "titik mulai kosong dari bangunan dan kendaraan %s" % [tubuh])
	var q := PhysicsRayQueryParameters3D.create(g.k.global_position + Vector3.UP * 0.9 + hdp * 5.0, g.k.global_position + Vector3.UP * 0.9 + hdp * 11.0)
	_cek(g.k.get_world_3d().direct_space_state.intersect_ray(q).is_empty(), "jalan keluar garasi tidak terhalang")
	# semua titik parkir kosong dan datar
	var buruk := []
	for id in g.dunia.info.tempat:
		_parkir(g, id)
		await _fisik(50)
		if g.k.global_transform.basis.y.y < 0.985 or not g.di_lapak(id) or not g.k.get_world_3d().direct_space_state.intersect_shape(_kotak_uji(g.k), 2).is_empty():
			buruk.append(id)
	_cek(buruk.is_empty(), "semua lapak kosong dan datar untuk kendaraan terbesar %s" % [buruk])
	await _tutup(g)


## Ganti peta berulang: hanya peta terpilih di memori, tidak ada yang tertinggal.
func _gantipeta() -> void:
	var catat := []
	var simpul := []
	for putar in 4:
		for p: String in UJI:
			pt = p
			var g := _sesi(100000, "badak", true)
			await _fisik(20)
			await _tutup(g)
			await _fisik(3)
		catat.append(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
		simpul.append(Performance.get_monitor(Performance.OBJECT_COUNT))
	pt = "desa"
	_cek(catat[3] - catat[1] < 4.0 and simpul[3] - simpul[1] < 60, "ganti peta 4 putaran: memori tetap (%.0f, %.0f, %.0f, %.0f MB; objek %d ke %d)" % [catat[0], catat[1], catat[2], catat[3], simpul[1], simpul[3]])
	var lain := 0
	for p: String in UJI:
		if ResourceLoader.has_cached(J + "peta/%s/dunia.scn" % p):
			lain += 1
	_cek(lain == 0, "peta yang ditinggalkan sudah dilepas dari memori")


func _bensin() -> void:
	var g := _sesi(0)
	g.k.taruh(g.dunia.jalur.lajur(900.0, 1), g.dunia.jalur.basis_di(900.0))
	g.k.bensin = 0.0
	g.k.gas = 1.0
	await _fisik(200)
	_cek(g.k.kmj() < 3.0 and g._habis and g.hud._aksi.visible and g.hud._aksi.text == "Panggil bantuan", "bensin habis: mesin mati, tombol bantuan muncul")
	g._ketuk("aksi")
	_cek(g.k.bensin >= 12.0 and g.sp.uang == 0, "uang nol: bantuan gratis, tidak buntu")
	await _fisik(200)
	_cek(g.k.kmj() > 8.0, "jalan lagi (%.0f km/j)" % g.k.kmj())
	g.sp.uang = 60000
	_parkir(g, "pom")
	_cek(await _sampai(func() -> bool: return g.hud._aksi.visible and g.hud._aksi.text == "Isi bensin"), "di pom: tombol isi bensin")
	g.k.bensin = 20.0
	g._ketuk("aksi")
	_cek(g.dialog.visible, "dialog penjaga pom")
	g.dialog.pilih(0)
	_cek(g.sp.uang == 0 and absf(g.k.bensin - 30.0) < 0.05, "uang 60.000 membeli 10 L, uang tidak minus (%d)" % g.sp.uang)
	g.sp.uang = 50000
	g.k.bensin = 0.0
	g._habis = true
	g._ketuk("aksi")
	_cek(g.sp.uang == 20000 and g.k.bensin >= 12.0, "punya uang: bantuan Rp30.000")
	await _tutup(g)


func _lalu() -> void:
	var w := Dunia.new()
	root.add_child(w)
	w.muat(pt)
	var l := LaluLintas.new()
	w.add_child(l)
	var k := _mobil(Data.kendaraan("kerbau"), w, Transform3D(w.jalur.basis_di(500.0), w.jalur.lajur(500.0, 1)))
	l.pemain = k
	l.campur = w.info.get("campur", [])
	l.siapkan(w.jalur, 8 if l.campur.is_empty() else 10, 7, w.lalu_lain(1.0))
	var lampu: Node3D = null
	if w.info.has("lampu_lalin"):
		lampu = load(J + "scripts/lampu_lalin.gd").new()
		w.add_child(lampu)
		lampu.siapkan(w)
		l.lampu = lampu
	var terobos := 0
	var lewat := 0
	var s_lalu := {}
	var diam := {}
	var diam_maks := 0.0
	var tabrak := 0
	var macet := 0.0
	var macet_maks := 0.0
	for i in 60 * 300:
		await physics_frame
		if i == 60 * 100:      # pemain pindah dan berhenti di lajur lain
			k.taruh(w.jalur.lajur(1400.0, -1), w.jalur.basis_di(1400.0, -1))
		if lampu != null and i % 6 == 0:      # kendaraan tidak masuk simpang saat merah
			for a in l.mobil.size():
				var m: Dictionary = l.mobil[a]
				var hd: float = m.s + m.arah * m.d.depan
				if s_lalu.has(a):
					terobos += 1 if lampu.terobos(m.nj, s_lalu[a], hd) >= 0 else 0
				s_lalu[a] = hd
			for a in l.mobil.size():      # dua kendaraan dari jalan berbeda tidak bertemu di dalam simpang
				for b in range(a + 1, l.mobil.size()):
					if l.mobil[a].nj != l.mobil[b].nj and l.mobil[a].badan.global_position.distance_to(l.mobil[b].badan.global_position) < 2.4:
						lewat += 1
		if i % 30 != 0:
			continue
		var jalan := 0
		for a in l.mobil.size():
			var m: Dictionary = l.mobil[a]
			if m.v > 0.5:
				jalan += 1
				diam[a] = 0.0
			else:
				diam[a] = float(diam.get(a, 0.0)) + 0.5
				diam_maks = maxf(diam_maks, diam[a])
			for b in range(a + 1, l.mobil.size()):
				if m.badan.global_position.distance_to(l.mobil[b].badan.global_position) < 1.6:
					tabrak += 1
		macet = macet + 0.5 if jalan == 0 else 0.0
		macet_maks = maxf(macet_maks, macet)
	if lampu != null:
		_cek(terobos == 0 and lewat == 0, "lampu merah dipatuhi (%d terobosan), tidak ada tabrakan silang di simpang (%d)" % [terobos, lewat])
	var min_tempuh := 1e9
	for m in l.mobil:
		min_tempuh = minf(min_tempuh, m.tempuh)
	_cek(macet_maks < 2.0, "5 menit: tidak pernah macet total (terlama %.1f dtk)" % macet_maks)
	_cek(min_tempuh > 1200.0, "tiap kendaraan menempuh minimal %.0f m dalam 5 menit" % min_tempuh)
	_cek(diam_maks < (45.0 if lampu == null else 75.0), "berhenti terlama satu kendaraan %.0f dtk walau pemain parkir di lajurnya" % diam_maks)
	_cek(tabrak == 0, "kendaraan lalu lintas tidak saling bertabrakan (%d)" % tabrak)
	var geser: float = k.global_position.distance_to(w.jalur.lajur(1400.0, -1))
	_cek(geser < 4.0, "pemain yang parkir tidak terdorong (%.1f m)" % geser)
	w.queue_free()
	await process_frame


# --- Kontrak platform ---------------------------------------------------------------------------------------

## Hewan: menyeberang tanpa menahan lalu lintas lama, menghindari kendaraan, tidak pernah tertabrak.
func _hewan() -> void:
	var g := _sesi(100000, "badak", true)
	var j = g.dunia.jalur
	var k: Dictionary = g.hewan.kawanan[0]
	g.k.taruh(j.lajur(k.s - 70.0, 1), j.basis_di(k.s))
	k.tunggu = 0.0
	var mulai: bool = await _sampai(func() -> bool: return k.jalan, 40.0)
	var ada := false
	var lama := 0.0
	while k.jalan and lama < 40.0:
		await physics_frame
		lama += 1.0 / 60.0
		ada = ada or not g.lalu.rintangan.is_empty()
	_cek(mulai and ada and lama < 25.0, "kawanan menyeberang lalu jalan kosong lagi dalam %.0f dtk" % lama)
	# pemain melaju menembus kawanan: semua hewan harus sudah menyingkir
	k.tunggu = 0.0
	await _sampai(func() -> bool: return k.jalan, 40.0)
	await _fisik(120)
	g.k.taruh(j.lajur(k.s - 45.0, 1), j.basis_di(k.s - 45.0))
	var sp := Sopir.new()
	sp.mulai(j, g.k.global_position, 1)
	sp.maks = 16.0
	g.sopir = sp
	var kena := 0
	for i in 60 * 9:
		await physics_frame
		for e in g.hewan.ekor:
			var l: Vector3 = g.k.global_transform.affine_inverse() * (e.p as Vector3)
			if absf(l.x) < g.k.data.ukuran[0] * 0.5 and absf(l.z) < g.k.data.ukuran[2] * 0.5 and absf(l.y) < 1.5:
				kena += 1
	_cek(kena == 0, "melaju lewat kawanan 57 km/j: hewan selalu menghindar (%d tabrakan)" % kena)
	var maks := 0.0
	for m in g.lalu.mobil:
		maks = maxf(maks, m.tunggu)
	_cek(maks < 8.0, "lalu lintas tidak macet karena hewan")
	await _tutup(g)


func _modif() -> void:
	var sp := Simpanan.new(null)
	sp.uang = 500000
	_cek(sp.beli_barang("badak", "corak_4", 150000) == "" and sp.uang == 350000 and sp.punya("badak", "corak_4"), "corak dibeli sekali, uang berkurang tepat")
	_cek(sp.beli_barang("badak", "corak_4", 150000) != "" and sp.uang == 350000, "beli dua kali ditolak, uang tetap")
	_cek(sp.beli_barang("gajah", "bendera", 40000) != "" and sp.uang == 350000, "modifikasi kendaraan yang belum dimiliki ditolak")
	sp.pasang("badak", {"corak": 4, "stiker": "ANAK DESA"})
	_cek(sp.gaya_di("badak").corak == 4 and sp.punya("badak", "corak_4"), "corak terpasang")
	var d := Data.kendaraan("badak")
	_cek(sp.naik_tingkat("badak", "bak") == "" and sp.uang == 200000, "peningkatan bak: %s" % Data.rupiah(Data.harga_tingkat(d, 0)))
	var b := Data.terpasang(d, sp.tingkat_di("badak"), 100.0)
	_cek(b.muatan_maks == int(float(d.muatan_maks) * 1.12) and b.mesin.torsi == d.mesin.torsi and d.muatan_maks == Data.kendaraan("badak").muatan_maks, "daya angkut %d menjadi %d kg, data asli tidak berubah" % [d.muatan_maks, b.muatan_maks])
	_cek(sp.naik_tingkat("badak", "bak") != "" and sp.uang == 200000 and sp.tingkat_di("badak").bak == 1, "uang kurang: tingkat dan uang tetap")
	sp.uang = 99000000
	for i in 5:
		sp.naik_tingkat("badak", "mesin")
	_cek(sp.tingkat_di("badak").mesin == 3, "tingkat paling tinggi 3")
	sp.aus("badak", 45.0)
	var lemah := Data.terpasang(d, {}, 30.0)
	_cek(is_equal_approx(sp.kondisi_di("badak"), 55.0) and lemah.mesin.torsi < d.mesin.torsi and lemah.mesin.torsi > d.mesin.torsi * 0.84, "kondisi turun: tenaga berkurang paling banyak 15%")
	var u: int = sp.uang
	var biaya: int = sp.biaya_servis("badak")
	_cek(biaya == 45 * 2500 and sp.servis("badak") == "" and sp.uang == u - biaya and sp.kondisi_di("badak") == 100.0 and sp.biaya_servis("badak") == 0, "servis %s mengembalikan kondisi 100%%" % Data.rupiah(biaya))
	u = sp.uang
	var h: int = sp.ambil_hadiah("2026-12-22")
	_cek(h == 20000 and sp.uang == u + h and sp.ambil_hadiah("2026-12-22") == 0 and sp.ambil_hadiah("2026-12-20") == 0, "hadiah sekali sehari; jam dimundurkan tidak memberi lagi")
	for i in 7:
		sp.ambil_hadiah("2026-12-%d" % (23 + i))
	_cek(sp.hadiah.ke == 1, "hadiah berputar setelah 7 hari")
	var s2 := Simpanan.new(null)
	s2.dari_kamus(JSON.parse_string(JSON.stringify(sp.ke_kamus())))
	_cek(s2.gaya_di("badak").stiker == "ANAK DESA" and int(s2.tingkat_di("badak").mesin) == 3 and s2.hadiah.hari == "2026-12-29", "modifikasi, tingkat, dan hadiah ikut tersimpan")


## Keputusan mutu grafis otomatis dengan angka FPS buatan.
func _mutu() -> void:
	var m = load(J + "main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	var a: Dictionary = m.sp.atur
	m._t_main = 10.0
	m.putuskan_mutu(38.0)
	_cek(m.mutu() == 0 and a.mutu_auto == 0, "HP lemah (38 FPS di Hemat): tetap Hemat")
	for i in 3:
		m.putuskan_mutu(50.0)
	_cek(m.mutu() == 1, "HP cukup (50 FPS di Hemat): naik ke Seimbang")
	for i in 6:
		m.putuskan_mutu(50.0)
	_cek(m.mutu() == 1, "50 FPS di Seimbang: tetap, tidak dipaksa Tinggi")
	for i in 3:
		m.putuskan_mutu(60.0)
	_cek(m.mutu() == 2, "HP kuat (60 FPS di Seimbang): naik ke Tinggi")
	m.putuskan_mutu(31.0)
	for i in 8:
		m.putuskan_mutu(60.0)
	_cek(m.mutu() == 1, "Tinggi tidak sanggup: turun ke Seimbang dan tidak bolak-balik")
	m.putuskan_mutu(25.0)
	_cek(m.mutu() == 0, "Seimbang tidak sanggup: turun ke Hemat")
	for i in 12:
		m.putuskan_mutu(20.0)
	_cek(is_equal_approx(a.skala_auto, 0.6), "FPS rendah: resolusi 3D turun sampai batas 60%")
	for i in 14:
		m.putuskan_mutu(58.0)
	_cek(is_equal_approx(a.skala_auto, 1.0), "FPS lega: resolusi naik lagi")
	a.grafis = 2
	_cek(m.mutu() == 2, "pilihan pemain (Tinggi) dihormati")
	m.queue_free()
	await process_frame


func _kotak_uji(k: RigidBody3D) -> PhysicsShapeQueryParameters3D:
	var b := BoxShape3D.new()
	b.size = Vector3(k.data.ukuran[0], 1.2, k.data.ukuran[2])
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = b
	q.transform = Transform3D(k.global_transform.basis, k.to_global(Vector3(0, 1.3, k.data.kotak_pusat[2])))
	q.collision_mask = 1 | 2 | 4
	q.exclude = [k.get_rid()]
	return q


## Sepuluh menit pertama: petunjuk, tidak pernah buntu, simpanan rusak tidak menghapus progres.
func _awal() -> void:
	var sp := Simpanan.new(null)
	sp.atur.cuaca = "cerah"
	var g = load(J + "scripts/permainan.gd").new()
	root.add_child(g)
	g.mulai(sp, "desa", "galon_1", null)
	_cek(g.petunjuk != null and "GAS" in g.petunjuk._pesan.text, "pertama main: petunjuk gas muncul")
	_cek(g.dunia.pos_tempat("depot_air").distance_to(g.k.global_position) < 200.0, "pesanan pertama dekat garasi (%.0f m)" % g.dunia.pos_tempat("depot_air").distance_to(g.k.global_position))
	# titik mulai: di halaman garasi, menghadap jalan keluar, tidak menimpa apa pun
	var gr: Dictionary = g.dunia.tempat("garasi")
	await _fisik(60)
	var hdp: Vector3 = -g.k.global_transform.basis.z
	_cek(gr.nama == "Garasi Juragan Cargo" and g.di_lapak("garasi", 0.0) and hdp.dot(Vector3(gr.arah[0], 0, gr.arah[1])) > 0.98 and g.k.linear_velocity.length() < 0.1, "mulai terparkir di Garasi Juragan Cargo, menghadap jalan")
	var tubuh := []
	for e: Dictionary in g.k.get_world_3d().direct_space_state.intersect_shape(_kotak_uji(g.k), 8):
		tubuh.append(e.collider.get_meta("permukaan", "?"))
	_cek(tubuh.is_empty(), "titik mulai kosong dari bangunan dan kendaraan %s" % [tubuh])
	var q := PhysicsRayQueryParameters3D.create(g.k.global_position + Vector3.UP * 0.9 + hdp * 3.0, g.k.global_position + Vector3.UP * 0.9 + hdp * 11.0)
	_cek(g.k.get_world_3d().direct_space_state.intersect_ray(q).is_empty(), "jalan keluar garasi tidak terhalang")
	g._petunjuk()
	_cek(g.rute.arah != 0 and g.rute.titik(4.0)[0].distance_to(g.k.global_position) < 20.0, "garis rute berawal di depan garasi (%.0f m)" % g.rute.titik(4.0)[0].distance_to(g.k.global_position))
	var pt: Control = g.petunjuk
	g.masukan = false
	g.k.gas = 1.0
	await _sampai(func() -> bool: return pt.langkah == 1, 8.0)
	g.k.gas = 0.0
	g.k.stir = 1.0
	await _sampai(func() -> bool: return pt.langkah == 2, 8.0)
	g.k.stir = 0.0
	g.k.rem = 1.0
	await _sampai(func() -> bool: return pt.langkah == 3, 8.0)
	g.k.rem = 0.0
	_cek(await _sampai(func() -> bool: return g.petunjuk == null, 12.0) and sp.atur.petunjuk, "gas, setir, rem dilakukan: petunjuk selesai dan tidak muncul lagi")
	# terbalik
	var t: Transform3D = Transform3D(Basis(Vector3.FORWARD, PI), g.dunia.jalur.di(420.0) + Vector3.UP * 1.8)
	g.k.taruh(t.origin, t.basis)
	_cek(await _sampai(func() -> bool: return g.k.global_transform.basis.y.y > 0.95 and g.k.di_tanah >= 3, 12.0), "mobil terbalik: kembali tegak di jalan sendiri")
	# jatuh keluar peta
	g.k.taruh(Vector3(0, -30, 0), Basis.IDENTITY)
	_cek(await _sampai(func() -> bool: return g.k.global_position.y > 0.0 and g.dunia.cari_jalan(g.k.global_position)[2] < 5.0, 8.0), "keluar dari peta: dikembalikan ke jalan")
	# masuk telaga
	var tl: Array = [55.0, 62.0]
	g.k.taruh(Vector3(tl[0], 3.0, tl[1]), Basis.IDENTITY)
	await _fisik(240)
	g._ketuk("kembali")
	await _fisik(40)
	_cek(g.dunia.cari_jalan(g.k.global_position)[2] < 5.0 and g.k.di_tanah >= 3, "masuk telaga: tombol kembali membawa ke jalan")
	# uang dan bensin nol sekaligus
	sp.uang = 0
	g.k.bensin = 0.0
	await _fisik(60)
	g._ketuk("aksi")
	_cek(g.k.bensin > 5.0 and sp.uang == 0, "uang dan bensin habis: bantuan gratis")
	await _tutup(g)
	# simpanan rusak: cadangan dipakai
	var gm := GmUji.new()
	root.add_child(gm)
	_hapus_simpanan()
	var s := Simpanan.new(gm)
	s.uang = 777000
	s.simpan()
	s.uang = 888000
	s.simpan()
	var f := FileAccess.open(SaveManager.dir_for("juragan_cargo") + "/save.json", FileAccess.WRITE)
	f.store_string("{rusak")
	f.close()
	var s2 := Simpanan.new(gm)
	_cek(s2.muat() and s2.uang >= 777000, "berkas simpanan rusak: progres dipulihkan dari cadangan (%s)" % Data.rupiah(s2.uang))
	s2 = Simpanan.new(null)
	s2.dari_kamus({"uang": "aneh", "milik": [5, null, "badak"], "atur": {"grafis": "x"}, "hadiah": {}})
	_cek(s2.dipakai == "badak" and s2.uang >= 0 and s2.atur.grafis is int, "isi simpanan aneh tidak membuat galat")
	gm.queue_free()
	_hapus_simpanan()


## Mutu menyetir: tidak tersentak di sambungan jalan/jembatan/simpang, kamera tidak di dalam bangunan.
func _halus() -> void:
	var g := _sesi()
	var j = g.dunia.jalur
	var sp := Sopir.new()
	g.k.taruh(j.lajur(20.0, 1), j.basis_di(20.0))
	sp.mulai(j, g.k.global_position, 1)
	sp.maks = 14.0
	g.sopir = sp
	var maks := 0.0
	var di := 0.0
	var angguk := 0.0
	var tembus := 0
	var n := 0
	var kam: Camera3D = g.kamera
	var ruang: PhysicsDirectSpaceState3D = g.k.get_world_3d().direct_space_state
	var dekat := 99.0
	while n < 60 * 175:
		await physics_frame
		n += 1
		if n < 120:
			continue
		var v: float = absf(g.k.percepatan.y)
		if g.k.permukaan == "aspal" and v > maks:
			maks = v
			di = sp.s
		angguk = maxf(angguk, absf(g.k.angular_velocity.x))
		if n % 10 == 0:
			var o: Vector3 = g.k.global_position + Vector3.UP * 1.6
			dekat = minf(dekat, kam.global_position.distance_to(o))
			var q := PhysicsRayQueryParameters3D.create(o, kam.global_position, 1, [g.k.get_rid()])
			if not ruang.intersect_ray(q).is_empty():
				tembus += 1
	_cek(maks < 6.0, "satu putaran 50 km/j: guncangan tegak terbesar di aspal %.1f m/s2 (s=%.0f)" % [maks, di])
	_cek(tembus < 8, "kamera tidak terhalang bangunan/tanah (%d dari %d sampel), jarak terdekat %.1f m" % [tembus, n / 10, dekat])
	await _tutup(g)


func _platform() -> void:
	var cn := []
	for f in DirAccess.get_files_at(J + "scripts"):
		if f.ends_with(".gd") and FileAccess.get_file_as_string(J + "scripts/" + f).contains("\nclass_name"):
			cn.append(f)
	_cek(cn.is_empty(), "tanpa class_name %s" % [cn])
	var gj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(J + "game.json"))
	_cek(gj.id == "juragan_cargo" and ResourceLoader.exists(gj.entry_scene) and ResourceLoader.exists(gj.icon), "game.json, entry scene, dan ikon ada")
	var m = load(gj.entry_scene).instantiate()
	root.add_child(m)
	current_scene = m
	await process_frame
	await process_frame
	_cek(m.layar.kini == "menu", "game terbuka di menu")
	for n in ["toko", "garasi", "modifikasi", "servis", "hadiah", "peta", "lihat_peta", "pesanan", "atur", "tombol"]:
		m.layar.buka(n)
		await process_frame
		_cek(m.layar.kini == n and m.layar._isi.get_child_count() > 0, "layar " + n)
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_cek(m.layar.kini == "atur", "tombol kembali Android: atur tombol ke pengaturan")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_cek(m.layar.kini == "menu", "tombol kembali: pengaturan ke menu")
	await m.mulai("desa", "sayur_1")
	await process_frame
	_cek(m.main_kini != null and not m.layar.visible and m.main_kini.keadaan == "ke_asal", "sesi mulai dengan pesanan")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_cek(m.layar.kini == "jeda" and paused, "tombol kembali saat bermain: jeda")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_cek(not paused and not m.layar.visible, "tombol kembali saat jeda: lanjut")
	m.main_kini._ketuk("peta")
	_cek(m.main_kini.peta_besar != null and paused, "ketuk minimap: peta penuh")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_cek(m.main_kini.peta_besar == null and not paused, "peta penuh ditutup")
	m.main_kini.hud.tekan["gas"] = true
	m.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_cek(paused and m.layar.kini == "jeda" and m.main_kini.hud.tekan.is_empty(), "aplikasi ditinggal: jeda otomatis, tombol lepas")
	m.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_cek(not AudioServer.is_bus_mute(0), "suara kembali setelah aplikasi dibuka")
	m.ke_menu()
	await process_frame
	await process_frame
	_cek(m.main_kini == null and m.layar.kini == "menu" and not paused, "selesai bermain: kembali ke menu")
	m.platform_before_exit()
	_cek(root.scaling_3d_scale == m._skala_lama and not paused, "keluar: skala render dipulihkan")
	m.queue_free()
	await process_frame
