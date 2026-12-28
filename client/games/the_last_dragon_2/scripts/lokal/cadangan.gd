extends RefCounted
## Cadangan progres The Last Dragon di server, lewat GameManager.api (docs/TLD_OFFLINE.md).
## Memakai id game ini sendiri di /v1/games/{id}/progress, terpisah dari "the_last_dragon" (game pertama).
## Tidak memakai GameManager.save_progress: jalur itu satu berkas untuk semua akun dan menimpa server tanpa bertanya.

const ID := "the_last_dragon_2"
const FORMAT := 1
const BATAS := 60 * 1024  # server menolak badan permintaan di atas 64 KiB
const BATAS_BUKA := 8 * 1024 * 1024
const Simpanan := preload("res://games/the_last_dragon_2/scripts/lokal/simpanan.gd")


## Isi yang dikirim ke server, atau {} bila terlalu besar walau sudah dimampatkan.
static func bungkus(data: Dictionary, perangkat: String) -> Dictionary:
	var isi := {"player": data.get("player", {}), "battle": data.get("battle"), "waktu": data.get("waktu"), "main_pada": data.get("main_pada", 0), "nama": data.get("nama", "")}
	var out := {"format": FORMAT, "skema": Simpanan.SKEMA, "perangkat": perangkat, "rev": int(data.get("rev", 0)), "isi": isi}
	if _ukuran(out) <= BATAS:
		return out
	out.erase("isi")
	out["gz"] = Marshalls.raw_to_base64(Simpanan.teks(isi).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))
	return out if _ukuran(out) <= BATAS else {}


static func _ukuran(v: Dictionary) -> int:
	return JSON.stringify(v).to_utf8_buffer().size()


## {"player", "battle", "waktu", "nama"} atau {} bila bukan cadangan yang bisa dibaca versi ini.
static func buka(d: Variant) -> Dictionary:
	if not (d is Dictionary) or int(d.get("format", 0)) != FORMAT or int(d.get("skema", 0)) > Simpanan.SKEMA:
		return {}
	var isi: Variant = d.get("isi")
	if d.has("gz"):
		var raw := Marshalls.base64_to_raw(str(d.gz)).decompress_dynamic(BATAS_BUKA, FileAccess.COMPRESSION_GZIP)
		isi = Simpanan._json(raw.get_string_from_utf8())
	return isi if isi is Dictionary and isi.get("player") is Dictionary and isi.player.get("state") is Dictionary else {}
