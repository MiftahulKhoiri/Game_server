extends RefCounted
## Mesin cerita & misi. Murni data (bisa diuji tanpa layar).
## Data: data/misi_<peta>.json, tokoh.json, album.json, rahasia.json, keputusan.json (dibuat perakit di tools/gamepack).
##
## Simpanan di p.cerita.misi[id] = {s: "aktif"|"selesai", i: langkah ke-, ambil: [indeks titik yang sudah diambil]}.
## Misi utama berantai: yang berikutnya aktif sendiri. Misi sampingan ditawarkan tokoh "beri" (tanda "!").
## Tidak ada keadaan gagal: setiap langkah bisa dicoba lagi, dan rujukan yang hilang dilewati, bukan membuat buntu.

const D := "res://games/education_smp/data/"
const PETA := ["desa", "pantai", "kota"]
const KELAS := {"desa": 7, "pantai": 8, "kota": 9}
const TIM := ["raka", "naya", "bima"]

var bab: Dictionary = {}        # peta -> dokumen bab
var misi: Dictionary = {}       # id -> misi (+ "peta")
var urut: Dictionary = {}       # peta -> [id utama]
var tokoh: Dictionary = {}
var tempat: Dictionary = {}     # peta -> id -> {nama, warga, model, jauh}
var kartu: Dictionary = {}
var rahasia: Dictionary = {}
var keputusan: Dictionary = {}  # id -> item
var jejak: Array = []           # kutipan "Jejak 1".."Jejak 9" dari dialog (urut)
var errors: Array[String] = []


func muat() -> bool:
	errors.clear()
	var t = _json("tokoh.json")
	tokoh = t.get("tokoh", {})
	tempat = t.get("tempat", {})
	for k in _json("album.json").get("kartu", []):
		kartu[str(k.id)] = k
	for r in _json("rahasia.json").get("rahasia", []):
		rahasia[str(r.id)] = r
	if FileAccess.file_exists(D + "keputusan.json"):
		for k in _json("keputusan.json").get("items", []):
			keputusan[str(k.id)] = k
	jejak = []
	var re := RegEx.create_from_string("^(?:Dan surat\\. )?\"Jejak (\\d+)\\. (.+)\"$")
	for peta in PETA:
		var b = _json("misi_%s.json" % peta)
		bab[peta] = b
		urut[peta] = []
		for m in b.get("misi", []):
			m["peta"] = peta
			misi[str(m.id)] = m
			if str(m.jenis) == "utama":
				urut[peta].append(str(m.id))
			for l in m.langkah:
				for x in l.get("d", []):
					var c := re.search(str(x[1])) if typeof(x) == TYPE_ARRAY else null
					if c != null:
						jejak.append(c.get_string(2))
	return errors.is_empty()


func _json(nama: String) -> Dictionary:
	var v = JSON.parse_string(FileAccess.get_file_as_string(D + nama)) if FileAccess.file_exists(D + nama) else null
	if typeof(v) != TYPE_DICTIONARY:
		errors.append("data/%s tidak bisa dibaca" % nama)
		return {}
	return v


# --- Nama -------------------------------------------------------------------------------------------------------------

func nama_tokoh(id: String, peta: String, nama_pemain := "Kamu") -> String:
	if id == "aku":
		return nama_pemain
	if id == "-":
		return ""
	if tokoh.has(id):
		return str(tokoh[id].nama)
	return str(tempat.get(peta, {}).get(id, {}).get("warga", id))


func nama_tempat(id: String, peta: String) -> String:
	return str(tempat.get(peta, {}).get(id, {}).get("nama", id))


# --- Bab --------------------------------------------------------------------------------------------------------------

func bab_tamat(p: Dictionary, peta: String) -> bool:
	return bool(p.cerita.bab.get(peta, {}).get("tamat", false))


## Bab ≤ kelas pemain langsung terbuka; berikutnya terbuka bila bab sebelumnya tamat.
func bab_terbuka(p: Dictionary, peta: String) -> bool:
	var i := PETA.find(peta)
	return int(KELAS[peta]) <= int(p.profile.grade) or i <= 0 or bab_tamat(p, PETA[i - 1]) or p.cerita.bab.has(peta)


func semua_tamat(p: Dictionary) -> bool:
	return PETA.all(func(x): return bab_tamat(p, x))


## Dipanggil saat masuk bab: pastikan ada misi utama yang aktif.
func masuk(p: Dictionary, peta: String) -> void:
	p.cerita.peta = peta
	if not p.cerita.bab.has(peta):
		p.cerita.bab[peta] = {"tamat": false}
	_lanjut_utama(p, peta)
	if str(lacak(p, peta)) == "":
		_pilih_lacak(p, peta)


func _lanjut_utama(p: Dictionary, peta: String) -> void:
	for id in urut.get(peta, []):
		var s := status(p, id)
		if s == "aktif":
			return
		if s == "tersedia":
			_aktifkan(p, id)
			return


func _aktifkan(p: Dictionary, id: String) -> void:
	p.cerita.misi[id] = {"s": "aktif", "i": 0, "ambil": []}


## Ulangi cerita satu bab dari awal (semua hadiah, album, dan catatan belajar tetap ada).
func ulang_bab(p: Dictionary, peta: String) -> void:
	for id in misi:
		if str(misi[id].peta) == peta:
			p.cerita.misi.erase(id)
	p.cerita.lacak.erase(peta)
	p.cerita.bab[peta]["ulang"] = int(p.cerita.bab[peta].get("ulang", 0)) + 1
	masuk(p, peta)


# --- Status misi ------------------------------------------------------------------------------------------------------

func status(p: Dictionary, id: String) -> String:
	var r: Dictionary = p.cerita.misi.get(id, {})
	if not r.is_empty():
		return str(r.s)
	for s in misi[id].get("syarat", []):
		if str(p.cerita.misi.get(s, {}).get("s", "")) != "selesai":
			return "kunci"
	return "tersedia"


func daftar(p: Dictionary, peta: String, jenis: String, st: String) -> Array:
	return bab[peta].misi.filter(func(m): return (jenis == "" or str(m.jenis) == jenis) and status(p, str(m.id)) == st)


func langkah(p: Dictionary, id: String) -> Dictionary:
	if status(p, id) != "aktif":
		return {}
	var l: Array = misi[id].langkah
	var i := int(p.cerita.misi[id].i)
	return l[i] if i < l.size() else {}


func ambil_sudah(p: Dictionary, id: String) -> Array:
	return (p.cerita.misi[id].get("ambil", []) as Array).map(func(x): return int(x))


## Teks tujuan untuk HUD, mis. "Kumpulkan 3 bukti (1/3)".
func teks_langkah(p: Dictionary, id: String) -> String:
	var l := langkah(p, id)
	if l.is_empty():
		return ""
	if str(l.j) == "ambil":
		return "%s (%d/%d)" % [str(l.teks), ambil_sudah(p, id).size(), int(l.n)]
	return str(l.teks)


## Id tempat tujuan langkah sekarang; "" bila langkah bisa dikerjakan di mana saja.
func tujuan(p: Dictionary, id: String) -> String:
	var l := langkah(p, id)
	if l.is_empty():
		return ""
	if str(l.j) == "ambil":
		var sudah := ambil_sudah(p, id)
		for i in (l.titik as Array).size():
			if not sudah.has(i):
				return str(l.titik[i])
	return str(l.get("di", ""))


## Langkah yang langsung dibuka layarnya (tidak perlu berjalan).
static func langsung(l: Dictionary) -> bool:
	return str(l.get("j", "")) in ["proyek", "soal", "keputusan", "dialog", "tunggu", "duel"]


# --- Lacak ------------------------------------------------------------------------------------------------------------

func lacak(p: Dictionary, peta: String) -> String:
	var id := str(p.cerita.lacak.get(peta, ""))
	return id if misi.has(id) and status(p, id) == "aktif" else ""


func atur_lacak(p: Dictionary, id: String) -> void:
	if misi.has(id) and status(p, id) == "aktif":
		p.cerita.lacak[str(misi[id].peta)] = id


func _pilih_lacak(p: Dictionary, peta: String) -> void:
	p.cerita.lacak.erase(peta)
	for jenis in ["utama", "sampingan"]:
		for m in daftar(p, peta, jenis, "aktif"):
			p.cerita.lacak[peta] = str(m.id)
			return


# --- Yang perlu ada di dunia -------------------------------------------------------------------------------------------

## Tokoh tambahan yang harus berdiri di dunia sekarang: {id: tempat}. Tim menunggu di markas, atau ikut ke lokasi
## langkah berikutnya bila mereka bicara di sana.
func tokoh_hadir(p: Dictionary, peta: String) -> Dictionary:
	var out := {"raka": "garasi", "naya": "garasi"}
	if peta == "kota":
		out["bima"] = "garasi"
	var jalan: Array = daftar(p, peta, "sampingan", "aktif")
	jalan.append_array(daftar(p, peta, "utama", "aktif"))
	for m in jalan:
		var l := langkah(p, str(m.id))
		var i := int(p.cerita.misi[str(m.id)].i)
		var di := str(l.get("di", ""))
		if langsung(l) or di == "":
			di = tempat_kini(p, str(m.id))
			if langsung(l) and i + 1 < (m.langkah as Array).size() and di == "":
				di = str(m.langkah[i + 1].get("di", ""))
		if str(l.get("j", "")) == "ambil":
			continue
		var bicara := {}
		for k in range(i, (m.langkah as Array).size()):
			var x: Dictionary = m.langkah[k]
			if k > i and not langsung(x) and str(x.get("di", "")) != di:
				break
			for t in _pembicara(x.get("d", [])):
				bicara[t] = true
			if str(x.j) == "bicara":
				bicara[str(x.ke)] = true
			if str(x.j) == "duel":
				bicara[str(x.lawan)] = true
		for t in bicara:
			if tokoh.has(t) and di != "":
				out[t] = di
	for m in daftar(p, peta, "sampingan", "tersedia"):
		var b := str(m.beri)
		if tokoh.has(b) and not out.has(b):
			out[b] = str(m.get("beri_di", "garasi"))
	return out


## Lokasi terakhir yang disebut misi itu sampai langkah sekarang.
func tempat_kini(p: Dictionary, id: String) -> String:
	var l: Array = misi[id].langkah
	for k in range(mini(int(p.cerita.misi[id].i), l.size() - 1), -1, -1):
		if str(l[k].get("di", "")) != "":
			return str(l[k].di)
		if str(l[k].j) == "ambil":
			return str((l[k].titik as Array)[-1])
	return ""


static func _pembicara(d: Array) -> Array:
	var out: Array = []
	for b in d:
		if typeof(b) == TYPE_DICTIONARY:
			for o in b.p:
				out.append_array(_pembicara(o[1]))
		else:
			out.append(str(b[0]))
	return out


## Barang & titik foto misi yang harus ada di dunia: [{uid, jenis, tempat, label}].
func barang(p: Dictionary, peta: String) -> Array:
	var out: Array = []
	var foto := {}
	for m in daftar(p, peta, "", "aktif"):
		var id := str(m.id)
		var l := langkah(p, id)
		if str(l.get("j", "")) == "ambil":
			var sudah := ambil_sudah(p, id)
			for i in (l.titik as Array).size():
				if not sudah.has(i):
					out.append({"uid": "m|%s|%d" % [id, i], "jenis": "barang", "tempat": str(l.titik[i]), "label": str(l.label)})
		elif str(l.get("j", "")) == "foto":
			foto[str(l.kartu)] = true
	for k in kartu.values():
		if str(k.peta) == peta and (foto.has(str(k.id)) or not p.album.has(str(k.id))):
			out.append({"uid": "f|" + str(k.id), "jenis": "foto", "tempat": str(k.tempat), "label": str(k.nama)})
	for r in rahasia.values():
		if str(r.peta) == peta and not p.rahasia.has(str(r.id)):
			out.append({"uid": "r|" + str(r.id), "jenis": "rahasia", "tempat": str(r.tempat), "label": str(r.nama)})
	return out


## Tanda di atas kepala tokoh: {id: "!"|"?"}.
func tanda(p: Dictionary, peta: String) -> Dictionary:
	var out := {}
	for m in daftar(p, peta, "sampingan", "tersedia"):
		out[str(m.beri)] = "!"
	for m in daftar(p, peta, "", "aktif"):
		var l := langkah(p, str(m.id))
		if str(l.get("j", "")) == "bicara":
			out[str(l.ke)] = "!" if str(m.jenis) == "utama" else "?"
	return out


# --- Kejadian ----------------------------------------------------------------------------------------------------------

## Pemain bicara dengan tokoh: {misi, langkah} bila memajukan misi, {tawar: misi} bila ada tawaran, atau {} (obrolan biasa).
func bicara(p: Dictionary, peta: String, id: String) -> Dictionary:
	var aktif: Array = daftar(p, peta, "utama", "aktif")
	aktif.append_array(daftar(p, peta, "sampingan", "aktif"))
	var lk := lacak(p, peta)
	aktif.sort_custom(func(a, b): return str(a.id) == lk and str(b.id) != lk)
	for m in aktif:
		var l := langkah(p, str(m.id))
		if str(l.get("j", "")) == "bicara" and str(l.ke) == id:
			return {"misi": str(m.id), "langkah": l}
	for m in daftar(p, peta, "sampingan", "tersedia"):
		if str(m.beri) == id:
			return {"tawar": str(m.id)}
	return {}


func terima(p: Dictionary, id: String) -> void:
	if status(p, id) == "tersedia":
		_aktifkan(p, id)
		atur_lacak(p, id)


## Pemain tiba di sebuah tempat: id misi yang langkah "pergi"-nya terpenuhi.
func tiba(p: Dictionary, peta: String, id_tempat: String) -> Array:
	var out: Array = []
	for m in daftar(p, peta, "", "aktif"):
		var l := langkah(p, str(m.id))
		if str(l.get("j", "")) == "pergi" and str(l.di) == id_tempat:
			out.append(str(m.id))
	return out


## Barang misi diambil: {misi, habis: bool, sisa}.
func ambil(p: Dictionary, uid: String) -> Dictionary:
	var a := uid.split("|")
	if a.size() != 3 or a[0] != "m" or status(p, a[1]) != "aktif":
		return {}
	var l := langkah(p, a[1])
	if str(l.get("j", "")) != "ambil":
		return {}
	var sudah := ambil_sudah(p, a[1])
	if not sudah.has(int(a[2])):
		sudah.append(int(a[2]))
	p.cerita.misi[a[1]].ambil = sudah
	return {"misi": a[1], "habis": sudah.size() >= int(l.n), "sisa": int(l.n) - sudah.size()}


## Kartu foto didapat; mengembalikan id misi yang menunggu foto itu.
func foto(p: Dictionary, id_kartu: String) -> Array:
	if not p.album.has(id_kartu):
		p.album[id_kartu] = Time.get_date_string_from_system()
	var out: Array = []
	for m in daftar(p, str(kartu[id_kartu].peta), "", "aktif"):
		var l := langkah(p, str(m.id))
		if str(l.get("j", "")) == "foto" and str(l.kartu) == id_kartu:
			out.append(str(m.id))
	return out


## Langkah sekarang selesai. Mengembalikan {selesai: bool, misi, tamat_bab: bool, bab_baru: String}.
func maju(p: Dictionary, id: String) -> Dictionary:
	var out := {"misi": id, "selesai": false, "tamat_bab": false, "bab_baru": ""}
	if status(p, id) != "aktif":
		return out
	var r: Dictionary = p.cerita.misi[id]
	r.i = int(r.i) + 1
	r.ambil = []
	var m: Dictionary = misi[id]
	if int(r.i) < (m.langkah as Array).size():
		return out
	r.s = "selesai"
	r.i = (m.langkah as Array).size()
	out.selesai = true
	var peta := str(m.peta)
	if str(m.jenis) == "utama":
		if str(urut[peta][-1]) == id and not bab_tamat(p, peta):
			p.cerita.bab[peta]["tamat"] = true
			out.tamat_bab = true
			var i := PETA.find(peta)
			if i + 1 < PETA.size():
				out.bab_baru = PETA[i + 1]
		_lanjut_utama(p, peta)
	_pilih_lacak(p, peta)
	return out


# --- Keputusan hidup ----------------------------------------------------------------------------------------------------

func keputusan_bab(peta: String) -> Array:
	var n := PETA.find(peta) + 1
	return keputusan.values().filter(func(k): return int(k.bab) == n)


## Keputusan untuk langkah misi (urutan dalam bab); {} bila datanya tidak ada (langkah dilewati).
func keputusan_urut(peta: String, urutan: int) -> Dictionary:
	var a := keputusan_bab(peta)
	return a[urutan - 1] if urutan >= 1 and urutan <= a.size() else {}


## Dilema berikutnya di ponsel (di luar yang dipakai misi utama); {} bila habis.
func keputusan_bebas(p: Dictionary, peta: String) -> Dictionary:
	var a := keputusan_bab(peta)
	for i in range(2, a.size()):
		if not p.keputusan.has(str(a[i].id)):
			return a[i]
	return {}


# --- Obrolan biasa --------------------------------------------------------------------------------------------------------

const OBROLAN := {
	"raka": ["Aku punya teori: cilok rasanya lebih enak kalau dibeli orang lain.", "Kamu tahu? Kambing punya pupil kotak. Makanya cocok jadi stiker.", "Kalau hilang arah, buka Peta di ponsel. Aku sering hilang. Aku ahlinya."],
	"naya": ["Aku mencatat semua. Termasuk berapa kali Raka bilang 'sebentar'. Empat puluh satu.", "Coba lihat sekitar. Masih ada yang belum kamu foto untuk album.", "Kalau soal di Pos Belajar terasa berat, baca ringkasannya dulu. Tidak curang, kok."],
	"bima": ["Kamu lagi. Bagus. Aku butuh lawan duel yang serius.", "Aku tidak kangen Kakek. Aku cuma... mengecek arah angin ke rumahnya.", "Hitung dulu, baru yakin. Itu moto hidupku."],
}
const OBROLAN_WARGA := ["Pelan-pelan saja, Nak. Yang penting sampai.", "Kalian anak buku hijau itu, ya? Sudah terkenal, lho.", "Kalau capek, duduk dulu. Dunia tidak ke mana-mana.",
	"Hati-hati di jalan. Tengok kanan, kiri, lalu kanan lagi.", "Tadi temanmu lewat. Yang berisik itu.", "Sudah makan belum? Belajar tanpa makan itu seperti sepeda tanpa rantai."]


func obrolan(id: String, rng: RandomNumberGenerator) -> Array:
	var a: Array = OBROLAN.get(id, OBROLAN_WARGA)
	return [[id, a[rng.randi_range(0, a.size() - 1)]]]
