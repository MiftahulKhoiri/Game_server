extends SceneTree
## Menurunkan dunia Petualangan Hidup SMP dari aset Juragan Cargo (dipanggil scripts/smp-peta.sh).
## Menyalin HANYA yang dipakai ke client/games/education_smp/assets/dunia/ dan mengganti semua rujukan
## (berkas biner .scn/.res diurai lalu disusun ulang), sehingga hasilnya tidak bergantung pada juragan_cargo.
## Pakai: godot --headless --path <proyek kosong> -s smp_peta.gd -- <folder client> <folder alat> [paksa]

const LAMA := "res://games/juragan_cargo/"
const BARU := "res://games/education_smp/assets/dunia/"
const VERSI := 8                 # naikkan bila cara mengolah berubah
const PETA := ["desa", "pantai", "kota"]
const SHADER := ["langit", "hujan", "hewan", "bayang", "pendar", "gabung", "medan", "medan_ringan", "jalan", "jalan_ringan", "jalan_tanah", "jalan_tanah_ringan", "daun", "air", "laut"]
const TEKSTUR := ["derau.png", "susun_d.jpg"]
const ORANG := ["anak_a", "anak_b", "anak_c", "bapak", "bapak_b", "bapak_c", "bu_pasar", "bu_sayur", "ibu", "ibu_b", "mandor", "mandor_b", "nenek", "pemuda", "penjaga", "petani", "petani_b", "petugas", "tukang", "tukang_b"]
const MODEL := ["hatch_bodi", "hatch_roda", "minibus_bodi", "minibus_roda", "truk_bodi", "truk_roda", "sepedamotor_bodi", "sepedamotor_roda",
	"hewan_ayam", "hewan_burung", "hewan_camar", "hewan_kambing_a", "hewan_kambing_b", "hewan_kucing", "hewan_sapi_a", "hewan_sapi_b"]
const SUARA := ["angin", "ayam", "camar", "hujan", "kambing", "klakson", "kucing", "malam", "ombak", "ramai", "sapi", "siang"]
# papan yang diganti: [lapisan susun_d, nomor kotak (2 kolom x 8 baris), baris pada smp_peta.papan.png]
const PAPAN := [[15, 14, 0], [15, 9, 1], [0, 10, 2], [16, 14, 3], [16, 11, 4], [17, 10, 5], [17, 12, 6], [18, 14, 7], [18, 11, 8], [18, 9, 9], [19, 10, 10], [19, 12, 11], [19, 13, 12]]

var asal: String
var tuju: String
var alat: String
var perlu: Dictionary = {}       # rujukan yang ditemukan di berkas biner -> true
var catat: Dictionary = {}       # tujuan -> sidik sumber
var lama_catat: Dictionary = {}
var galat := 0
var disalin := 0
var dilewati := 0


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	asal = a[0].path_join("games/juragan_cargo") + "/"
	tuju = a[0].path_join("games/education_smp/assets/dunia") + "/"
	alat = a[1] + "/"
	var paksa: bool = a.size() > 2 and a[2] == "paksa"
	DirAccess.make_dir_recursive_absolute(tuju)
	if FileAccess.file_exists(tuju + ".asal") and not paksa:
		var j = JSON.parse_string(FileAccess.get_file_as_string(tuju + ".asal"))
		if j is Dictionary and int(j.get("versi", 0)) == VERSI:
			lama_catat = j.berkas
			for k: String in j.get("rujuk", []):
				perlu[k] = true
	for id: String in PETA:
		_biner("peta/%s/dunia.scn" % id, "peta/%s/dunia.scn" % id)
		_salin("peta/%s/jalur.json" % id, "peta/%s/jalur.json" % id)
		_salin("assets/peta/%s_atas.jpg" % id, "peta/%s_atas.jpg" % id)
	for n: String in MODEL:
		_biner("assets/model/%s.res" % n, "model/%s.res" % n)
	for n: String in ORANG:
		_biner("assets/model/orang_%s.res" % n, "model/orang_%s.res" % n)
		_salin("assets/orang/%s.png" % n, "orang/%s.png" % n, 1024)
		_salin("assets/orang/%s_k.png" % n, "orang/%s_k.png" % n)
	for n: String in SUARA:
		_salin("assets/suara/%s.ogg" % n, "suara/%s.ogg" % n)
	for n: String in SHADER:
		perlu["shader/%s.gdshader" % n] = true
	for n: String in TEKSTUR:
		perlu["assets/tekstur/" + n] = true
	for k: String in perlu.keys():
		_salin(k, _letak(k))
	# buang sisa yang tidak dipakai lagi
	for k: String in lama_catat:
		if not catat.has(k):
			DirAccess.remove_absolute(tuju + k)
			DirAccess.remove_absolute(tuju + k + ".import")
	if galat == 0:
		var f := FileAccess.open(tuju + ".asal", FileAccess.WRITE)
		f.store_string(JSON.stringify({"versi": VERSI, "berkas": catat, "rujuk": perlu.keys()}, "", true))
		f.close()
	print("dunia SMP: %d berkas diolah, %d sudah cocok, %d galat" % [disalin, dilewati, galat])
	quit(1 if galat > 0 else 0)


## Jalur sumber (relatif juragan_cargo) -> jalur hasil (relatif assets/dunia).
func _letak(p: String) -> String:
	return p.trim_prefix("assets/")


func _cocok(dari: String, ke: String) -> bool:
	if not FileAccess.file_exists(asal + dari):
		printerr("TIDAK ADA: " + asal + dari)
		galat += 1
		return true
	var s := FileAccess.get_md5(asal + dari)
	if dari.ends_with("susun_d.jpg"):
		s += FileAccess.get_md5(alat + "smp_peta.papan.png")
	catat[ke] = s
	if lama_catat.get(ke, "") == s and FileAccess.file_exists(tuju + ke):
		dilewati += 1
		return true
	disalin += 1
	DirAccess.make_dir_recursive_absolute((tuju + ke).get_base_dir())
	return false


func _tulis(ke: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(tuju + ke, FileAccess.WRITE)
	if f == null:
		printerr("Tidak bisa menulis " + ke)
		galat += 1
		return
	f.store_buffer(b)
	f.close()


func _salin(dari: String, ke: String, batas := 0) -> void:
	if _cocok(dari, ke):
		return
	if dari.ends_with("susun_d.jpg"):
		_papan(dari, ke)
	else:
		_tulis(ke, FileAccess.get_file_as_bytes(asal + dari))
	if FileAccess.file_exists(asal + dari + ".import"):
		_impor(dari, ke, batas)


## Pengaturan impor disalin tanpa UID dan jalur hasil impor; Godot mengisinya kembali.
func _impor(dari: String, ke: String, batas: int) -> void:
	var c := ConfigFile.new()
	c.load(asal + dari + ".import")
	var o := ConfigFile.new()
	o.set_value("remap", "importer", c.get_value("remap", "importer"))
	o.set_value("remap", "type", c.get_value("remap", "type"))
	o.set_value("deps", "source_file", BARU + ke)
	for k in c.get_section_keys("params"):
		o.set_value("params", k, c.get_value("params", k))
	if batas > 0:
		o.set_value("params", "process/size_limit", batas)
	o.save(tuju + ke + ".import")


## Papan "Juragan Cargo" dan nama sekolah pada atlas diganti.
func _papan(dari: String, ke: String) -> void:
	var im := Image.load_from_file(asal + dari)
	var p := Image.load_from_file(alat + "smp_peta.papan.png")
	p.convert(im.get_format())
	for q: Array in PAPAN:
		im.blit_rect(p, Rect2i(0, int(q[2]) * 128, 512, 128), Vector2i(int(q[0]) % 4 * 1024 + int(q[1]) % 2 * 512, int(q[0]) / 4 * 1024 + int(q[1]) / 2 * 128))
	# iklan cat di dinding samping ruko (lapisan 23) tercermin di separuh gedung: lantai atas diganti salinan lantai tengah
	im.blit_rect(im.get_region(Rect2i(3 * 1024, 5 * 1024 + 341, 1024, 341)), Rect2i(0, 0, 1024, 341), Vector2i(3 * 1024, 5 * 1024))
	if im.save_jpg(tuju + ke, 0.92) != OK:
		galat += 1


# ---- berkas biner Godot (RSRC / RSCC) ----

func _biner(dari: String, ke: String) -> void:
	if _cocok(dari, ke):
		return
	var mentah := FileAccess.get_file_as_bytes(asal + dari)
	var padat := mentah.slice(0, 4).get_string_from_ascii() == "RSCC"
	var b := _buka(mentah) if padat else mentah
	var o := 0 if padat else 4       # di dalam berkas padat tanda "RSRC" tidak ada
	if (not padat and b.slice(0, 4).get_string_from_ascii() != "RSRC") or b.decode_u32(o) != 0 or b.decode_u32(o + 8) != 4:
		printerr("Bentuk berkas tidak dikenal: " + dari)
		galat += 1
		return
	b = _ganti(b, dari, o)
	_tulis(ke, _tutup(b) if padat else b)


func _buka(m: PackedByteArray) -> PackedByteArray:
	var ragam := m.decode_u32(4)
	var blok := m.decode_u32(8)
	var total := m.decode_u32(12)
	var n := total / blok + 1
	var o := 16 + n * 4
	var h := PackedByteArray()
	for i in n:
		var uk := m.decode_u32(16 + i * 4)
		var isi := blok if i < n - 1 else total % blok
		if isi > 0:
			h.append_array(m.slice(o, o + uk).decompress(isi, ragam))
		o += uk
	return h


func _tutup(b: PackedByteArray) -> PackedByteArray:
	const BLOK := 65536              # sedikit lebih besar dari bawaan (4096): berkas lebih kecil
	var n := b.size() / BLOK + 1
	var kepala := PackedByteArray()
	kepala.append_array("RSCC".to_ascii_buffer())
	kepala.resize(16 + n * 4)
	kepala.encode_u32(4, FileAccess.COMPRESSION_ZSTD)
	kepala.encode_u32(8, BLOK)
	kepala.encode_u32(12, b.size())
	var isi := PackedByteArray()
	for i in n:
		var q := b.slice(i * BLOK, mini((i + 1) * BLOK, b.size())).compress(FileAccess.COMPRESSION_ZSTD)
		kepala.encode_u32(16 + i * 4, q.size())
		isi.append_array(q)
	kepala.append_array(isi)
	kepala.append_array("RSCC".to_ascii_buffer())
	return kepala


## Tulis ulang tabel rujukan luar (jalur baru, UID dikosongkan) lalu geser alamat sumber daya di dalamnya.
func _ganti(b: PackedByteArray, dari: String, o: int) -> PackedByteArray:
	var p := o + 20                   # setelah endian, real64, mayor, minor, format
	p += 4 + b.decode_u32(p)          # jenis
	var p_meta := p
	p += 8
	var bendera := b.decode_u32(p)
	p += 4
	for i in 8:                       # UID berkas ini dikosongkan supaya tidak bentrok dengan aslinya
		b[p + i] = 0xFF
	p += 8
	if bendera & 8:
		p += 4 + b.decode_u32(p)
	p += 11 * 4
	var ns := b.decode_u32(p)
	p += 4
	for i in ns:
		p += 4 + b.decode_u32(p)
	var awal := p
	var ne := b.decode_u32(p)
	p += 4
	var luar := PackedByteArray()
	luar.resize(4)
	luar.encode_u32(0, ne)
	for i in ne:
		var lt := b.decode_u32(p)
		luar.append_array(b.slice(p, p + 4 + lt))
		p += 4 + lt
		var lj := b.decode_u32(p)
		var jl := b.slice(p + 4, p + 4 + lj).get_string_from_utf8()
		p += 4 + lj
		if not jl.begins_with(LAMA):
			printerr("Rujukan tak terduga di %s: %s" % [dari, jl])
			galat += 1
		var r := jl.trim_prefix(LAMA)
		perlu[r] = true
		var u := (BARU + _letak(r)).to_utf8_buffer()
		u.append(0)
		var k := PackedByteArray()
		k.resize(4)
		k.encode_u32(0, u.size())
		luar.append_array(k)
		luar.append_array(u)
		if bendera & 2:
			for q in 8:
				luar.append(0xFF)
			p += 8
	var selisih := luar.size() - (p - awal)
	var ni := b.decode_u32(p)
	var pi := p + 4
	for i in ni:
		pi += 4 + b.decode_u32(pi)
		b.encode_u64(pi, b.decode_u64(pi) + selisih)
		pi += 8
	if b.decode_u64(p_meta) != 0:
		b.encode_u64(p_meta, b.decode_u64(p_meta) + selisih)
	var h := b.slice(0, awal)
	h.append_array(luar)
	h.append_array(b.slice(p))
	return h
