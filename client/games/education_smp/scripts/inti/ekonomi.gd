extends RefCounted
## Uang saku, XP & level, empat nilai hidup, toko, dan prestasi. Murni data. Uang tidak pernah hilang karena gagal.

const Simpan := preload("res://games/education_smp/scripts/inti/simpan.gd")
const Learning := preload("res://games/education_smp/scripts/belajar/learning_engine.gd")
const D := "res://games/education_smp/data/"
const GELAR := [[1, "Pendatang Baru"], [3, "Pencari Jejak"], [5, "Pembaca Peta"], [7, "Pemecah Masalah"], [10, "Penjelajah Senior"],
	[14, "Penerus Buku Hijau"], [18, "Penulis Halaman Baru"]]
const NAMA_NILAI := {"tabungan": "Tabungan", "energi": "Energi", "kepercayaan": "Kepercayaan", "wawasan": "Wawasan"}

var barang: Array = []
var daftar_prestasi: Array = []


func muat() -> bool:
	var a = JSON.parse_string(FileAccess.get_file_as_string(D + "toko.json"))
	var b = JSON.parse_string(FileAccess.get_file_as_string(D + "prestasi.json"))
	if typeof(a) != TYPE_DICTIONARY or typeof(b) != TYPE_DICTIONARY:
		return false
	barang = a.barang
	daftar_prestasi = b.prestasi
	return true


# --- Level ----------------------------------------------------------------------------------------------------------------

## XP total untuk mencapai level n: 60 × (n−1) × n / 2.
static func xp_untuk(n: int) -> int:
	return 30 * (n - 1) * n


static func level(xp: int) -> int:
	var n := 1
	while xp >= xp_untuk(n + 1):
		n += 1
	return n


static func gelar(lv: int) -> String:
	var g := ""
	for x in GELAR:
		if lv >= int(x[0]):
			g = str(x[1])
	return g


## [xp di level ini, xp yang dibutuhkan level ini]
static func kemajuan_level(xp: int) -> Array:
	var n := level(xp)
	return [xp - xp_untuk(n), xp_untuk(n + 1) - xp_untuk(n)]


# --- Hadiah & nilai -------------------------------------------------------------------------------------------------------

static func tambah(p: Dictionary, uang: int, xp: int) -> void:
	p.rpg.uang = int(p.rpg.uang) + maxi(0, uang)
	p.rpg.didapat = int(p.rpg.didapat) + maxi(0, uang)
	p.rpg.xp = int(p.rpg.xp) + maxi(0, xp)


static func ubah_nilai(p: Dictionary, akibat: Dictionary) -> void:
	for k in Simpan.NILAI:
		if akibat.has(k):
			p.nilai[k] = clampi(int(p.nilai[k]) + int(akibat[k]), 0, Simpan.NILAI_MAKS)


## Hadiah misi selesai: {uang, xp, jejak}.
func hadiah_misi(p: Dictionary, m: Dictionary) -> Dictionary:
	var h: Dictionary = m.hadiah
	var uang := int(h.get("uang", 0))
	if punya(p, "celengan"):
		uang = int(round(uang * 1.1))
	tambah(p, uang, int(h.get("xp", 0)))
	p.jejak = mini(10, int(p.jejak) + int(h.get("jejak", 0)))
	ubah_nilai(p, {"kepercayaan": 1})
	if str(m.jenis) == "utama" and punya(p, "termos"):
		ubah_nilai(p, {"energi": 1})
	return {"uang": uang, "xp": int(h.get("xp", 0)), "jejak": int(h.get("jejak", 0))}


## Proyek lulus: hadiah penuh pertama kali, kecil untuk ulangan dengan bintang lebih baik.
static func hadiah_proyek(p: Dictionary, hasil: Dictionary, tingkat: int) -> Dictionary:
	var id := str(hasil.get("id", ""))
	var r: Dictionary = p.proyek.get(id, {"bintang": 0, "main": 0, "tingkat": 0})
	r.main = int(r.main) + 1
	var bt := clampi(int(hasil.get("bintang", 1)), 1, 3) if bool(hasil.get("lulus", false)) else 0
	var baru := bt > int(r.bintang)
	var pertama := int(r.bintang) == 0 and bt > 0
	var xp := (30 * bt if pertama else (10 * (bt - int(r.bintang)) if baru else (5 if bt > 0 else 2)))
	var uang := 2000 * bt if pertama else 0
	r.bintang = maxi(int(r.bintang), bt)
	if bt > 0:
		r.tingkat = maxi(int(r.tingkat), tingkat)
	p.proyek[id] = r
	tambah(p, uang, xp)
	if pertama:
		ubah_nilai(p, {"wawasan": 1})
	return {"uang": uang, "xp": xp, "bintang": bt}


# --- Toko -------------------------------------------------------------------------------------------------------------------

func cari(id: String) -> Dictionary:
	for b in barang:
		if str(b.id) == id:
			return b
	return {}


static func punya(p: Dictionary, id: String) -> bool:
	return (p.rpg.punya as Array).has(id)


## "" bila berhasil, atau alasan.
func beli(p: Dictionary, id: String) -> String:
	var b := cari(id)
	if b.is_empty():
		return "Barang tidak ada."
	if punya(p, id):
		return "Sudah kamu punya."
	if int(p.rpg.uang) < int(b.harga):
		return "Uangmu kurang."
	p.rpg.uang = int(p.rpg.uang) - int(b.harga)
	(p.rpg.punya as Array).append(id)
	pakai(p, id)
	return ""


func pakai(p: Dictionary, id: String) -> void:
	var b := cari(id)
	if punya(p, id) and str(b.get("jenis", "")) in ["kostum", "sepeda"]:
		p.rpg.pakai[str(b.jenis)] = id


## Gaya untuk dunia 3D: {baju: hex atau "", sepeda: hex}.
func gaya(p: Dictionary) -> Dictionary:
	return {"baju": str(cari(str(p.rpg.pakai.kostum)).get("nilai", "")), "sepeda": str(cari(str(p.rpg.pakai.sepeda)).get("nilai", "30363c"))}


# --- Prestasi -----------------------------------------------------------------------------------------------------------------

func hitungan(p: Dictionary, misi: Dictionary) -> Dictionary:
	var h := {"misi": 0, "sampingan": 0, "proyek": 0, "proyek3": 0, "kartu": p.album.size(), "rahasia": p.rahasia.size(), "duel": int(p.duel.menang),
		"jawaban": int(p.learning.totals.answered), "runtun": int(p.learning.totals.best_streak), "kuasai": 0, "keputusan": p.keputusan.size(),
		"level": level(int(p.rpg.xp))}
	for id in p.cerita.misi:
		if str(p.cerita.misi[id].s) == "selesai" and misi.has(id):
			h.misi += 1
			if str(misi[id].jenis) == "sampingan":
				h.sampingan += 1
	for b in ["desa", "pantai", "kota"]:
		h["bab_" + b] = int(bool(p.cerita.bab.get(b, {}).get("tamat", false)))
	for x in p.proyek.values():
		h.proyek += int(int(x.bintang) > 0)
		h.proyek3 += int(int(x.bintang) >= 3)
	for k in p.learning.topics:
		var a := str(k).split("/")
		if a.size() == 2 and Learning.status(p, int(a[0]), a[1]) == "kuasai":
			h.kuasai += 1
	return h


## Catat prestasi yang baru tercapai; mengembalikan daftarnya.
func periksa_prestasi(p: Dictionary, misi: Dictionary) -> Array:
	var h := hitungan(p, misi)
	var baru: Array = []
	for x in daftar_prestasi:
		if not p.prestasi.has(str(x.id)) and int(h.get(str(x.kunci), 0)) >= int(x.n):
			p.prestasi[str(x.id)] = Time.get_date_string_from_system()
			tambah(p, 0, 25)
			baru.append(x)
	return baru
