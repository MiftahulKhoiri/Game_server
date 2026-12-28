extends RefCounted
## Berkas progres The Last Dragon di HP (2.0.0): user://user_data/progress/the_last_dragon_2/
##   indeks.json                 daftar slot: satu per akun + satu "tamu", slot terakhir, pengenal HP ini
##   <slot>/save.json            data terbaru      <slot>/save.json.tmp  sedang ditulis
##   <slot>/save.json.bak        tulisan sebelumnya <slot>/save.json.lama salinan yang lebih tua (±10 menit)
##   arsip/<waktu>_<slot>_*.json progres yang tidak dipilih pemain (tidak pernah dihapus diam-diam)
## Satu berkas = dua baris: kepala JSON (skema, rev, sha256 isi) lalu isi JSON. Berkas yang terpotong atau rusak
## ketahuan dari sha256-nya, dan yang dipakai selalu salinan sah dengan rev tertinggi.

const DIR := "user://user_data/progress/the_last_dragon_2"
const INDEKS := DIR + "/indeks.json"
const ARSIP := DIR + "/arsip"
const SKEMA := 1
const UMUR_LAMA := 600  # detik
const MAKS_BYTE := 8 * 1024 * 1024


static func jalur(slot: String) -> String:
	return "%s/%s/save.json" % [DIR, slot]


static func teks(v: Variant) -> String:
	return JSON.stringify(v, "", true, true)


## Tulis progres slot. "" = berhasil, selain itu alasan (berkas lama tidak tersentuh).
static func tulis(slot: String, data: Dictionary) -> String:
	DirAccess.make_dir_recursive_absolute(DIR + "/" + slot)
	var target := jalur(slot)
	var why := _tulis_sah(target + ".tmp", data)
	if why != "":
		return why
	if FileAccess.file_exists(target):
		var bak := target + ".bak"
		var lama := target + ".lama"
		if FileAccess.file_exists(bak) and (not FileAccess.file_exists(lama)
				or Time.get_unix_time_from_system() - FileAccess.get_modified_time(lama) > UMUR_LAMA):
			DirAccess.rename_absolute(bak, lama)
		DirAccess.rename_absolute(target, bak)
	# Mati di antara dua ganti nama ini aman: .tmp dan .bak sama-sama sah dan dibaca muat().
	return "" if DirAccess.rename_absolute(target + ".tmp", target) == OK else "Berkas simpanan tidak bisa diganti"


static func _tulis_sah(path: String, data: Dictionary) -> String:
	var isi := teks(data)
	var kepala := {"game_id": "the_last_dragon_2", "skema": SKEMA, "rev": int(data.get("rev", 0)),
		"disimpan": int(Time.get_unix_time_from_system()), "sha": isi.sha256_text()}
	var semua := JSON.stringify(kepala) + "\n" + isi
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return "Penyimpanan HP tidak bisa ditulis (kode %d)" % FileAccess.get_open_error()
	f.store_string(semua)
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK or FileAccess.get_file_as_string(path) != semua:
		DirAccess.remove_absolute(path)
		return "Penyimpanan HP penuh atau gagal ditulis"
	return ""


## {"data", "skema", "rev", "disimpan"} bila sah, {} bila tidak ada / rusak.
static func baca(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > MAKS_BYTE:
		return {}
	var semua := f.get_as_text()
	f.close()
	var i := semua.find("\n")
	if i < 0:
		return {}
	var kepala: Variant = _json(semua.substr(0, i))
	var isi := semua.substr(i + 1)
	if not (kepala is Dictionary) or str(kepala.get("sha", "")) != isi.sha256_text():
		return {}
	var data: Variant = _json(isi)
	if not (data is Dictionary):
		return {}
	return {"data": data, "skema": int(kepala.get("skema", 0)), "rev": int(kepala.get("rev", 0)), "disimpan": int(kepala.get("disimpan", 0))}


## Muat slot dari salinan sah terbaru. Tambahan: "pulih" (bukan dari save.json), "rusak" (ada berkas, tidak satu pun sah),
## "lebih_baru" (ditulis versi game yang lebih baru: jangan ditimpa).
static func muat(slot: String) -> Dictionary:
	var best := {}
	var ada := false
	for akhiran: String in ["", ".tmp", ".bak", ".lama"]:
		var p := jalur(slot) + akhiran
		ada = ada or (FileAccess.file_exists(p) and akhiran != ".tmp")
		var r := baca(p)
		if not r.is_empty() and (best.is_empty() or int(r.rev) > int(best.rev)):
			best = r
			best["pulih"] = akhiran != ""
	if best.is_empty():
		return {"rusak": true} if ada else {}
	best["lebih_baru"] = int(best.skema) > SKEMA
	return best


static func ada(slot: String) -> bool:
	for akhiran: String in ["", ".tmp", ".bak", ".lama"]:
		if slot != "" and not baca(jalur(slot) + akhiran).is_empty():
			return true
	return false


## Simpan salinan progres ke arsip. "" = berhasil.
static func arsipkan(slot: String, data: Dictionary, alasan: String) -> String:
	DirAccess.make_dir_recursive_absolute(ARSIP)
	var isi := data.duplicate(true)
	isi["arsip_alasan"] = alasan
	isi["arsip_pada"] = int(Time.get_unix_time_from_system())
	var dasar := "%s/%d_%s_" % [ARSIP, int(isi.arsip_pada), slot]
	var n := 0
	while FileAccess.file_exists("%s%d.json" % [dasar, n]):
		n += 1
	return _tulis_sah("%s%d.json" % [dasar, n], isi)


## Berkas arsip milik slot ini, terbaru dulu: [{"path", "data"}].
static func daftar_arsip(slot: String) -> Array:
	var out: Array = []
	if not DirAccess.dir_exists_absolute(ARSIP):
		return out
	var nama := Array(DirAccess.get_files_at(ARSIP))
	nama.sort()
	nama.reverse()
	for n: String in nama:
		if n.contains("_%s_" % slot):
			var r := baca(ARSIP + "/" + n)
			if not r.is_empty() and int(r.skema) <= SKEMA:
				out.append({"path": ARSIP + "/" + n, "data": r.data})
	return out


## Pindahkan berkas rusak ke arsip supaya masih bisa diperiksa, lalu slot bersih.
static func singkirkan_rusak(slot: String) -> void:
	DirAccess.make_dir_recursive_absolute(ARSIP)
	for akhiran: String in ["", ".tmp", ".bak", ".lama"]:
		var p := jalur(slot) + akhiran
		if FileAccess.file_exists(p):
			DirAccess.rename_absolute(p, "%s/rusak_%d_%s%s" % [ARSIP, int(Time.get_unix_time_from_system()), slot, akhiran if akhiran != "" else ".json"])


# --- indeks ---

static func muat_indeks() -> Dictionary:
	for p: String in [INDEKS, INDEKS + ".bak"]:
		var v: Variant = _json(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null
		if v is Dictionary and v.get("slot") is Dictionary and str(v.get("perangkat", "")) != "":
			return v
	# Belum ada atau rusak: susun ulang dari identitas yang ikut tersimpan di tiap slot.
	var out := {"perangkat": "%08x%08x" % [randi(), randi()], "terakhir": "", "slot": {}}
	var baru := 0
	for d: String in (DirAccess.get_directories_at(DIR) if DirAccess.dir_exists_absolute(DIR) else PackedStringArray()):
		var r := muat(d)
		if r.has("data") and r.data.get("identitas") is Dictionary:
			out.slot[d] = r.data.identitas
			if int(r.disimpan) >= baru:
				baru = int(r.disimpan)
				out.terakhir = d
	return out


static func tulis_indeks(indeks: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var f := FileAccess.open(INDEKS + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(indeks))
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK:
		return
	if FileAccess.file_exists(INDEKS):
		DirAccess.rename_absolute(INDEKS, INDEKS + ".bak")
	DirAccess.rename_absolute(INDEKS + ".tmp", INDEKS)


static func _json(t: String) -> Variant:
	var j := JSON.new()  # JSON.parse_string menulis galat ke log untuk berkas terpotong
	return j.data if j.parse(t) == OK else null
