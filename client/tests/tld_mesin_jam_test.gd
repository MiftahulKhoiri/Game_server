extends SceneTree
## Uji mesin lokal di luar rekaman server: jam HP yang diubah, simpan/muat lewat JSON, pindahan pertarungan dari
## tampilan server, jalur daring, dan mode bawaan (tanpa batas jeda). Pakai: scripts/tld-lokal-test.sh

const Mesin = preload("res://games/the_last_dragon_2/scripts/lokal/mesin.gd")
const Bentuk = preload("res://games/the_last_dragon_2/scripts/lokal/bentuk.gd")
const MENIT := 60.0
const JAM := 3600.0
const HARI := 86400.0
const AWAL := 1_800_000_000.0

var _gagal := 0
var _hp := AWAL       ## jam HP (detik)
var _tik := 0.0       ## detak perangkat (detik)


func _init() -> void:
	_jam_mundur()
	_jam_maju_mundur()
	_simpan_muat()
	_pindahan()
	_lain()
	print("HASIL: ", "LULUS" if _gagal == 0 else "GAGAL (%d)" % _gagal)
	quit(0 if _gagal == 0 else 1)


func _cek(ok: bool, apa: String) -> void:
	print("  ok  " if ok else "  GAGAL  ", apa)
	if not ok:
		_gagal += 1


func _baru(player := {}, battle: Variant = null, waktu: Variant = null) -> RefCounted:
	var m := Mesin.new()
	m.jam = func() -> float: return _hp
	m.detak = func() -> int: return int(_tik * 1000)
	_cek(m.siapkan(player, battle, {} if waktu == null else {"waktu": waktu}), "siapkan")
	return m


func _maju(detik: float) -> void:
	_hp += detik
	_tik += detik


func _pemain(ubah: Dictionary) -> Dictionary:
	var m := Mesin.new()
	m.siapkan({}, null)
	var p: Dictionary = m.ekspor().player
	p.state.merge(ubah, true)
	p.updated_at = ""
	return p


func _unix(m: RefCounted) -> int:
	return int(m.panggil("GET", "/v1/time", null).data.unix)


func _geser_posisi(m: RefCounted, x: int) -> int:
	var p: Dictionary = m.panggil("GET", "/v1/players/me", null).data
	p.state.x = x
	p.state.fx = x + 0.5
	return m.panggil("PUT", "/v1/players/me/save", {"version": p.version, "state": p.state}).status


func _jam_mundur() -> void:
	print("== jam HP dimundurkan")
	_hp = AWAL
	var m := _baru(_pemain({"map": "aula_pelatihan", "x": 5, "y": 5, "fx": 5.5, "fz": 5.5, "gold": 9000, "soldiers": 2, "bank": 10000,
		"bank_day": int(AWAL / HARI), "inventory": [{"id": "kartu_keahlian", "qty": 3}]}))
	_cek(m.panggil("POST", "/v1/train/start", {"kind": "prajurit"}).status == 200, "latihan mulai (5 menit)")
	_maju(MENIT)
	var u := _unix(m)
	_hp -= 400 * HARI
	_cek(_unix(m) == u, "waktu mesin tidak mundur saat jam HP mundur 400 hari")
	_maju(2 * MENIT)
	_cek(_unix(m) == u + 120, "waktu mesin tetap berjalan")
	_cek(m.panggil("POST", "/v1/train/claim", {"kind": "prajurit"}).status == 422, "latihan belum selesai sesudah 3 menit")
	# tutup game, buka lagi (jam HP masih salah)
	var e: Dictionary = JSON.parse_string(JSON.stringify(m.ekspor()))
	_maju(3 * MENIT)
	_tik = 5.0
	m = _baru(e.player, e.battle, e.waktu)
	_cek(m.panggil("POST", "/v1/train/claim", {"kind": "prajurit"}).status == 200, "latihan selesai sesudah 6 menit nyata")
	_cek(_geser_posisi(m, 6) == 200, "pemain tidak terkunci di tempat")
	_maju(1.0)
	_cek(_geser_posisi(m, 3) == 200, "pemain tetap bisa berjalan")
	_cek(m.panggil("POST", "/v1/bank/interest", {}).status == 200, "bank tidak menolak (hari bunga tidak di masa depan)")
	_maju(HARI)
	m.panggil("POST", "/v1/bank/interest", {})
	_cek(int(m.ekspor().player.state.bank) == 10100, "bunga berjalan 1 hari: %d" % m.ekspor().player.state.bank)
	# waktu simpanan hilang: cap di dalam state dipakai
	e = m.ekspor()
	m = _baru(e.player, null)
	_cek(_unix(m) >= int(e.waktu.ms) / 1000 - 2, "tanpa catatan waktu pun mesin tidak mundur")


func _jam_maju_mundur() -> void:
	print("== jam HP dimundurkan lalu dibetulkan")
	_hp = AWAL
	var m := _baru()
	_maju(10)
	var u := _unix(m)
	for i: int in 5:
		_hp -= 100 * HARI
		_maju(1)
		m.panggil("GET", "/v1/time", null)
		_hp += 100 * HARI
		_maju(1)
		m.panggil("GET", "/v1/time", null)
	_cek(absi(_unix(m) - u - 10) <= 1, "bolak-balik 5x: selisih %d dtk (nyata 10)" % (_unix(m) - u))
	_cek(m.ekspor().waktu.geser == 0, "geser habis setelah jam benar lagi")
	_maju(5 * HARI)
	_cek(absi(_unix(m) - u - 10 - int(5 * HARI)) <= 1, "jam maju biasa diikuti")


func _simpan_muat() -> void:
	print("== simpan & muat")
	_hp = AWAL
	var m := _baru(_pemain({"level": 30, "max_hp": 262, "hp": 200, "gold": 5000, "allies": ["penyihir"], "party": ["penyihir"], "soldiers": 9,
		"map": "gua_batu", "x": 7, "y": 14, "fx": 7.5, "fz": 14.5}))
	m.panggil("POST", "/v1/battle/start", {"boss": true})
	for a: String in ["attack", "skill1", "defend"]:
		_maju(0.9)
		m.panggil("POST", "/v1/battle/action", {"action": a})
	var e: Dictionary = m.ekspor()
	var m2 := _baru(JSON.parse_string(JSON.stringify(e)).player, JSON.parse_string(JSON.stringify(e)).battle, JSON.parse_string(JSON.stringify(e)).waktu)
	_cek(var_to_str(m2.ekspor()) == var_to_str(e), "ekspor -> JSON -> siapkan -> ekspor sama persis (pertarungan: %s)" % (e.battle != null))
	_cek(e.battle != null and e.battle.has("soldier_hp"), "pertarungan bos dengan pasukan ikut tersimpan")
	e.player.state.gold = -5
	e.player.state.inventory.clear()
	_cek(m.ekspor().player.state.gold != -5 and not m.ekspor().player.state.inventory.is_empty(), "ekspor adalah salinan")
	var p: int = m.perubahan
	m.panggil("POST", "/v1/shop/buy", {"item": "ngawur", "qty": 1})
	_cek(m.perubahan == p, "permintaan gagal tidak menandai perubahan")


func _pindahan() -> void:
	print("== pertarungan dari tampilan server")
	_hp = AWAL
	var s := {"level": 40, "max_hp": 342, "hp": 300, "map": "gua_goblin", "x": 30, "y": 20, "fx": 30.5, "fz": 20.5, "soldiers": 5}
	var m := _baru(_pemain(s))
	m.panggil("POST", "/v1/battle/start", {})
	_maju(1.0)
	m.panggil("POST", "/v1/battle/action", {"action": "attack"})
	if m.ekspor().battle == null:  # menang seketika: mulai lagi tanpa menyerang
		m.panggil("POST", "/v1/battle/start", {})
	var v: Dictionary = m.panggil("GET", "/v1/players/me", null).data
	var tampil: Dictionary = m.panggil("GET", "/v1/battle", null).data.battle
	var asli: Dictionary = m.ekspor().battle
	var m2 := _baru(v, tampil, m.ekspor().waktu)
	var b: Dictionary = m2.ekspor().battle
	var beda := []
	for k: String in asli:
		if str(asli[k]) != str(b.get(k)):
			beda.append(k)
	_cek(b.enemy_hp == asli.enemy_hp and b.next_enemy_ms == asli.next_enemy_ms and b.get("atk_pct") == asli.get("atk_pct"), "pertarungan dilanjutkan (kolom berbeda: %s)" % str(beda))
	_maju(1.0)
	_cek(m2.panggil("POST", "/v1/battle/action", {"action": "defend"}).status == 200, "aksi berikutnya diterima")
	_cek(_baru(v, {"enemy_id": "zz", "enemy_next_ms": 5}).ekspor().battle == null, "musuh tak dikenal: pertarungan dilepas")


func _lain() -> void:
	print("== lain-lain")
	_hp = AWAL
	var m := _baru()
	_cek(m.panggil("GET", "/v1/trades", null).status == 501 and m.panggil("POST", "/v1/friends", {"name": "x"}).status == 501, "jalur daring: 501")
	_cek(Mesin.new().panggil("GET", "/v1/time", null).status == 503, "belum disiapkan: 503")
	var b := {"map": "desa_awal", "fx": 5.5, "fz": 5.5, "yaw": 0, "objects": [{"kind": "batu", "x": 5, "z": 5}]}
	m.panggil("POST", "/v1/world/break", b)
	b.objects[0].x = 6
	_cek(m.panggil("POST", "/v1/world/break", b).status == 200, "pukulan beruntun tanpa jeda jaringan tidak ditolak")
	_cek(m.panggil("POST", "/v1/shop/buy", {"item": "roti", "qty": 1.0}).data.error == "toko ini tidak menjual barang itu", "angka 1.0 diterima sebagai 1")
	var jumlah := {}
	var a: RefCounted = m.acak
	for i: int in 6000:
		var n: int = a.intn(6)
		jumlah[n] = jumlah.get(n, 0) + 1
	_cek(jumlah.size() == 6 and jumlah.values().min() > 800, "acak merata 0..5")
