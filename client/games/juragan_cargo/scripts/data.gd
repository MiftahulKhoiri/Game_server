extends RefCounted
## Data game (JSON) + aturan yang bisa diuji tanpa adegan: kendaraan, misi, bayaran, dialog, peta.

const D := "res://games/juragan_cargo/data/"

static var _c: Dictionary = {}


static func json(n: String) -> Dictionary:
	if not _c.has(n):
		_c[n] = JSON.parse_string(FileAccess.get_file_as_string(D + n + ".json"))
	return _c[n]


static func kendaraan(id: String) -> Dictionary:
	for k: Dictionary in json("kendaraan").kendaraan:
		if k.id == id:
			return k
	return {}


static func warna(id: String) -> Color:
	for w: Dictionary in json("kendaraan").warna:
		if w.id == id:
			return Color(w.hex)
	return Color("a80f0c")


static func misi(id: String) -> Dictionary:
	for m: Dictionary in json("misi").misi:
		if m.id == id:
			return m
	return {}


## Semua misi milik satu peta.
static func misi_peta(peta: String) -> Array:
	return json("misi").misi.filter(func(m: Dictionary) -> bool: return m.peta == peta)


static func muatan(id: String) -> Dictionary:
	return json("misi").muatan[id]


static func berat(m: Dictionary) -> float:
	return float(m.jumlah) * float(muatan(m.muatan).massa)


## "" bila kendaraan boleh mengambil misi; selain itu alasannya.
static func alasan_tidak_bisa(m: Dictionary, k: Dictionary) -> String:
	if not k.kelas in m.kelas:
		return "Khusus kelas " + ", ".join(m.kelas)
	if berat(m) > float(k.muatan_maks):
		return "Perlu kendaraan berkapasitas %d kg" % int(berat(m))
	return ""


## Bayaran akhir. utuh + rusak + hilang = jumlah. Barang rusak dibayar separuh.
static func bayaran(m: Dictionary, utuh: int, rusak: int, detik: float, basah: bool) -> Dictionary:
	var a := json("misi")
	var jml := int(m.jumlah)
	var bagian := (utuh + rusak * 0.5) / float(jml)
	var pokok := float(m.bayar) * bagian
	var telat: bool = detik > float(m.waktu)
	var kena_basah: bool = basah and bool(muatan(m.muatan).takut_hujan)
	var bonus := 0.0
	var potong := 0.0
	if telat:
		potong += pokok * float(a.potong_terlambat)
	if kena_basah:
		potong += pokok * float(a.potong_basah)
	if utuh == jml and not telat and not kena_basah:
		bonus = pokok * float(a.bonus_cepat)
	var st := "utuh"
	if utuh < jml:
		st = "kurang"
	elif telat:
		st = "terlambat"
	elif kena_basah:
		st = "basah"
	elif bonus > 0.0:
		st = "senang"
	var total := int(roundf((pokok + bonus - potong) / 500.0)) * 500
	return {"total": maxi(total, 0), "pokok": int(pokok), "bonus": int(bonus), "potong": int(potong), "keadaan": st, "hilang": jml - utuh}


static func isi_teks(t: String, v: Dictionary) -> String:
	for k in v:
		t = t.replace("{%s}" % k, str(v[k]))
	return t


static func rupiah(n: int) -> String:
	var s := str(absi(n))
	var o := ""
	while s.length() > 3:
		o = "." + s.right(3) + o
		s = s.left(-3)
	return ("-" if n < 0 else "") + "Rp" + s + o


## Data kendaraan setelah peningkatan (mesin, ban, bak) dan kondisi. Kondisi di bawah 60% mengurangi tenaga paling banyak 15%.
static func terpasang(d: Dictionary, tk: Dictionary, kondisi: float) -> Dictionary:
	var o := d.duplicate(true)
	var n := {}
	for q: Dictionary in json("modif").tingkat:
		n[q.id] = 1.0 + float(q.tambah) * clampi(int(tk.get(q.id, 0)), 0, 3)
	o.mesin.torsi = float(d.mesin.torsi) * n.mesin * lerpf(0.85, 1.0, clampf(kondisi / 60.0, 0.0, 1.0))
	o.cengkeram = float(d.cengkeram) * n.ban
	o.muatan_maks = int(float(d.muatan_maks) * n.bak)
	o.nilai.tenaga = minf(1.0, float(d.nilai.tenaga) * n.mesin)
	o.nilai.muatan = minf(1.0, float(d.nilai.muatan) * n.bak)
	return o


static func harga_tingkat(d: Dictionary, n: int) -> int:
	var m := json("modif")
	return int(float(m.harga_tingkat[clampi(n, 0, 2)]) * float(m.faktor_kelas[d.kelas]))


static func hari_ini() -> String:
	return Time.get_date_string_from_system()
