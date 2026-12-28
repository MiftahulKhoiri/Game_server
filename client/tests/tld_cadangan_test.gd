extends SceneTree
## Cadangan server The Last Dragon: simpanan sebesar mungkin harus muat 64 KiB dan pulih identik.
const Cadangan := preload("res://games/the_last_dragon_2/scripts/lokal/cadangan.gd")
const Simpanan := preload("res://games/the_last_dragon_2/scripts/lokal/simpanan.gd")
const Mesin := preload("res://games/the_last_dragon_2/scripts/lokal/mesin.gd")

var gagal := 0

func _cek(ok: bool, t: String) -> void:
	print(("  ok  " if ok else "  GAGAL  ") + t)
	if not ok:
		gagal += 1

func _daftar(n: int, f: Callable) -> Array:
	var l := []
	for i in n:
		l.append(f.call(i))
	return l

func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var m := Mesin.new()
	m.siapkan({}, null)
	var p: Dictionary = m.ekspor().player
	var st: Dictionary = p.state
	# Batas atas dari State.Validate (internal/game/player.go), id acak panjang: lebih buruk daripada permainan nyata.
	var acak := func(awal: String) -> String: return "%s_%08x%08x" % [awal, rng.randi(), rng.randi()]
	st.inventory = _daftar(200, func(_i: int) -> Dictionary: return {"id": acak.call("barang"), "qty": rng.randi_range(1, 999)})
	st.storage = _daftar(30, func(_i: int) -> Dictionary: return {"id": acak.call("barang"), "qty": rng.randi_range(1, 999)})
	st.quests = _daftar(100, func(_i: int) -> Dictionary: return {"id": acak.call("misi"), "status": "claimed", "progress": 12})
	st.ledger = _daftar(30, func(_i: int) -> Dictionary: return {"at": 1766000000 + rng.randi_range(0, 99999), "kind": "beli", "note": acak.call("catatan"), "gold": rng.randi()})
	st.wardrobe = _daftar(200, func(_i: int) -> String: return acak.call("baju"))
	st.receipts = _daftar(30, func(_i: int) -> String: return acak.call("r"))
	st.friends = _daftar(30, func(_i: int) -> String: return acak.call("teman"))
	var rusak := {}
	for i in 1512:
		rusak["kebun_kerajaan:%04d" % i] = 1766000000 + rng.randi_range(0, 999999)
	st.broken = rusak
	var data := {"rev": 99, "nama": "Uji", "player": p, "battle": {"enemy_id": "raja", "log": _daftar(40, func(_i: int) -> String: return acak.call("kejadian"))}, "waktu": {"a": 1.5}, "main_pada": 1766000000}
	var mentah := Simpanan.teks({"player": p, "battle": data.battle}).to_utf8_buffer().size()
	var b := Cadangan.bungkus(data, "abcd")
	_cek(not b.is_empty(), "simpanan terbesar bisa dibungkus")
	var badan := JSON.stringify({"schema_version": 1, "data": b, "updated_at": "2026-12-24T00:00:00"}).to_utf8_buffer().size()
	print("      mentah %d byte, dikirim %d byte (gzip %s), batas 65536" % [mentah, badan, b.has("gz")])
	_cek(badan < 65536, "badan permintaan di bawah batas server")
	var balik := Cadangan.buka(JSON.parse_string(JSON.stringify(b)))
	_cek(Simpanan.teks(JSON.parse_string(Simpanan.teks(balik.get("player")))) == Simpanan.teks(JSON.parse_string(Simpanan.teks(p))), "pemain pulih identik")
	_cek(Simpanan.teks(balik.get("battle")) == Simpanan.teks(JSON.parse_string(Simpanan.teks(data.battle))), "pertarungan pulih identik")
	var kecil := {"rev": 1, "nama": "a", "player": m.ekspor().player, "battle": null, "waktu": null, "main_pada": 1}
	(kecil.player.state as Dictionary).erase("broken")
	_cek(not Cadangan.buka(JSON.parse_string(JSON.stringify(Cadangan.bungkus(kecil, "x")))).is_empty(), "simpanan kecil terbaca")
	print("HASIL: " + ("LULUS" if gagal == 0 else "GAGAL"))
	quit(gagal)
