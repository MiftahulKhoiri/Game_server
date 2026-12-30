extends RefCounted
## Progres pemain: uang, kendaraan milik, warna, bensin, pengaturan. Lewat GameManager (offline-first + sinkron).

const Data := preload("res://games/juragan_cargo/scripts/data.gd")
const ID := "juragan_cargo"
const SKEMA := 1

var gm: Node = null
var uang := 0
var milik: Array = ["badak"]
var dipakai := "badak"
var warna: Dictionary = {}         # id kendaraan -> id warna
var bensin: Dictionary = {}        # id kendaraan -> liter
var antaran := 0
var jarak_km := 0.0
var selesai: Dictionary = {}       # id misi -> berapa kali
var modif: Dictionary = {}         # id kendaraan -> {corak, warna2, stiker, bendera, lampu_atap, punya: []}
var tingkat: Dictionary = {}       # id kendaraan -> {mesin, ban, bak} 0..3
var kondisi: Dictionary = {}       # id kendaraan -> persen
var hadiah := {"hari": "", "ke": 0}
var atur := {"grafis": -1, "mutu_auto": -1, "skala_auto": 1.0, "fps": false, "petunjuk": false, "terang_malam": 1.0, "suara": 0.8, "mesin": 0.8, "radio": true, "musik": 0.4, "radio_mode": "urut", "radio_lagu": "", "kontrol": "setir", "transmisi": "otomatis", "cuaca": "acak", "lalu_lintas": true, "penunjuk": true, "peka": 1.0, "tuas": false, "oleng": 0.5, "oleng_info": false, "hujan_info": false}


func _init(g: Node = null) -> void:
	gm = g
	uang = int(Data.json("misi").modal_awal)


func ke_kamus() -> Dictionary:
	return {"uang": uang, "milik": milik, "dipakai": dipakai, "warna": warna, "bensin": bensin, "antaran": antaran, "jarak_km": snappedf(jarak_km, 0.01), "selesai": selesai, "modif": modif, "tingkat": tingkat, "kondisi": kondisi, "hadiah": hadiah, "atur": atur}


func dari_kamus(d: Dictionary) -> void:
	uang = maxi(0, int(d.get("uang", uang)))
	milik = []
	for m in d.get("milik", ["badak"]):
		if not Data.kendaraan(str(m)).is_empty() and not str(m) in milik:
			milik.append(str(m))
	if not "badak" in milik:
		milik.push_front("badak")
	dipakai = str(d.get("dipakai", "badak"))
	if not dipakai in milik:
		dipakai = "badak"
	warna = d.get("warna", {})
	bensin = d.get("bensin", {})
	antaran = int(d.get("antaran", 0))
	jarak_km = float(d.get("jarak_km", 0.0))
	selesai = d.get("selesai", {})
	modif = d.get("modif", {})
	tingkat = d.get("tingkat", {})
	kondisi = d.get("kondisi", {})
	var h: Dictionary = d.get("hadiah", {})
	hadiah = {"hari": str(h.get("hari", "")), "ke": int(h.get("ke", 0))}
	var a: Dictionary = d.get("atur", {})
	for k in atur:
		if a.has(k) and (typeof(a[k]) == typeof(atur[k]) or (typeof(atur[k]) in [TYPE_FLOAT, TYPE_INT] and typeof(a[k]) in [TYPE_FLOAT, TYPE_INT])):
			atur[k] = a[k] if typeof(atur[k]) != TYPE_INT else int(a[k])


func simpan() -> bool:
	return gm.save_progress(ID, ke_kamus(), SKEMA) if gm != null else false


func muat() -> bool:
	if gm == null:
		return false
	var r: Dictionary = gm.load_progress(ID, SKEMA, {})
	if r.is_empty() or not r.has("data"):
		return false
	dari_kamus(r.data)
	return true


## HP baru: ambil dari server bila sudah masuk dan belum ada simpanan lokal.
func pulihkan() -> bool:
	if gm == null or not gm.has_method("restore_progress_from_server"):
		return false
	var d: Dictionary = await gm.restore_progress_from_server(ID, SKEMA)
	if d.is_empty():
		return false
	dari_kamus(d)
	return true


func tambah_uang(n: int) -> void:
	uang = maxi(0, uang + maxi(0, n))


## true hanya bila uang cukup; uang tidak pernah minus.
func bayar(n: int) -> bool:
	if n < 0 or uang < n:
		return false
	uang -= n
	return true


## "" bila berhasil. Membeli yang sudah dimiliki ditolak, jadi uang berkurang tepat sekali.
func beli(id: String) -> String:
	var k := Data.kendaraan(id)
	if k.is_empty():
		return "Kendaraan tidak dikenal"
	if id in milik:
		return "Sudah dimiliki"
	if not bayar(int(k.harga)):
		return "Uang kurang " + Data.rupiah(int(k.harga) - uang)
	milik.append(id)
	dipakai = id
	simpan()
	return ""


func bensin_di(id: String) -> float:
	return clampf(float(bensin.get(id, Data.kendaraan(id).tangki)), 0.0, float(Data.kendaraan(id).tangki))


func warna_di(id: String) -> String:
	return str(warna.get(id, Data.kendaraan(id).warna))


# --- Modifikasi, servis, hadiah -------------------------------------------------------------------------------

func gaya_di(id: String) -> Dictionary:
	var g := (modif.get(id, {}) as Dictionary).duplicate(true)
	var d := Data.kendaraan(id)
	if d.has("terpal") and not g.has("terpal"):      # terpal bawaan pabrik
		g["terpal"] = d.terpal
	return g


func punya(id: String, barang: String) -> bool:
	return barang in modif.get(id, {}).get("punya", []) or barang == "terpal_" + str(Data.kendaraan(id).get("terpal", "-"))


## Beli barang modifikasi untuk satu kendaraan. "" bila berhasil.
func beli_barang(id: String, barang: String, harga: int) -> String:
	if not id in milik:
		return "Kendaraan belum dimiliki"
	if punya(id, barang):
		return "Sudah dimiliki"
	if not bayar(harga):
		return "Uang kurang"
	if not modif.has(id):
		modif[id] = {}
	modif[id]["punya"] = modif[id].get("punya", []) + [barang]
	simpan()
	return ""


func pasang(id: String, isi: Dictionary) -> void:
	if not modif.has(id):
		modif[id] = {}
	modif[id].merge(isi, true)
	simpan()


func tingkat_di(id: String) -> Dictionary:
	return tingkat.get(id, {})


func naik_tingkat(id: String, bagian: String) -> String:
	var n: int = int(tingkat_di(id).get(bagian, 0))
	if not id in milik or n >= 3:
		return "Tidak bisa ditingkatkan"
	if not bayar(Data.harga_tingkat(Data.kendaraan(id), n)):
		return "Uang kurang"
	if not tingkat.has(id):
		tingkat[id] = {}
	tingkat[id][bagian] = n + 1
	simpan()
	return ""


func kondisi_di(id: String) -> float:
	return clampf(float(kondisi.get(id, 100.0)), 0.0, 100.0)


func aus(id: String, n: float) -> void:
	kondisi[id] = snappedf(maxf(0.0, kondisi_di(id) - n), 0.01)


func biaya_servis(id: String) -> int:
	return int(floorf(100.0 - kondisi_di(id))) * int(Data.json("modif").servis_per_persen[Data.kendaraan(id).kelas])


func servis(id: String) -> String:
	if not bayar(biaya_servis(id)):
		return "Uang kurang"
	kondisi[id] = 100.0
	simpan()
	return ""


## Hadiah sekali per tanggal; jam HP yang dimundurkan tidak memberi hadiah lagi.
func hadiah_ada(hari: String) -> bool:
	return hari > str(hadiah.hari)


func hadiah_ke(hari: String) -> int:
	return posmod(int(hadiah.ke), (Data.json("modif").hadiah as Array).size()) if hadiah_ada(hari) else int(hadiah.ke)


func ambil_hadiah(hari: String) -> int:
	if not hadiah_ada(hari):
		return 0
	var isi: Array = Data.json("modif").hadiah
	var n := int(isi[posmod(int(hadiah.ke), isi.size())])
	hadiah = {"hari": hari, "ke": posmod(int(hadiah.ke), isi.size()) + 1}
	tambah_uang(n)
	simpan()
	return n
