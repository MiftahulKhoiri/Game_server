extends RefCounted
## Mesin lokal The Last Dragon: menjawab panggilan /v1/... permainan di dalam HP, dengan aturan, bentuk jawaban, kode
## status, dan pesan galat yang sama dengan server Go (docs/TLD_OFFLINE.md). Penangan = terjemahan internal/api
## (api.go, world.go, world_live.go, economy.go, wardrobe.go); transaksi = store.Update/mutate: semua perubahan
## berlaku bersama dan versi naik 1, atau tidak ada yang berubah.
##
## Pemakaian:
##   var m = preload("res://games/the_last_dragon_2/scripts/lokal/mesin.gd").new()
##   m.siapkan(player, battle, {"waktu": simpanan.waktu})   # player {} = pemain baru
##   var r: Dictionary = m.panggil("POST", "/v1/shop/buy", {"item": "roti", "qty": 1})  # {status, data}
##   simpan(m.ekspor())
## `data` memakai float untuk semua angka, persis hasil JSON.parse_string dari jawaban server, jadi layar yang
## menampilkan atau membagi angka tidak berubah. ekspor() memakai int.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Bentuk = preload("res://games/the_last_dragon_2/scripts/lokal/bentuk.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")
const Gerak = preload("res://games/the_last_dragon_2/scripts/lokal/gerak.gd")
const Kisah = preload("res://games/the_last_dragon_2/scripts/lokal/kisah.gd")
const Aturan = preload("res://games/the_last_dragon_2/scripts/lokal/aturan.gd")
const Tarung = preload("res://games/the_last_dragon_2/scripts/lokal/tarung.gd")
const Periksa = preload("res://games/the_last_dragon_2/scripts/lokal/periksa.gd")
const Acak = preload("res://games/the_last_dragon_2/scripts/lokal/acak.gd")

const INVALID := "store: data hasil perubahan tidak sah"
const GALAT_SERVER := "kesalahan internal server"
const HANYA_DARING := "Fitur ini hanya tersedia saat tersambung ke server"
## Jalur yang butuh server (akun, teman, dagang antarpemain): dijawab 501 dengan HANYA_DARING.
const DARING := ["/v1/trades", "/v1/friends", "/v1/players/recent", "/v1/sessions", "/v1/logout", "/v1/login",
	"/v1/players/me/password", "/v1/players/me/account"]

## Sumber acak: objek dengan intn(n) -> 0..n-1. Boleh diganti deret tetap (uji).
var acak: RefCounted = Acak.new()
## Jam HP: mengembalikan detik epoch (float, boleh pecahan). Boleh diganti (uji).
var jam: Callable = Time.get_unix_time_from_system
## Penghitung ms sejak perangkat menyala, tidak terpengaruh jam HP (hanya untuk mengenali jam yang diubah).
var detak: Callable = Time.get_ticks_msec
## true = tolak hadiah dunia yang berjarak < 120 ms (ErrTooFast), seperti server. Di HP jawaban datang seketika,
## jadi pukulan jujur bisa sedekat itu; bawaan: tidak dibatasi.
var ketat := false
## true setelah siapkan() berhasil.
var siap := false
## Naik setiap kali data berubah (tanda untuk menyimpan).
var perubahan := 0

var _p := {}                 ## {id, name, email, version, created_at, updated_at}
var _s := {}                 ## State lengkap
var _b: Variant = null       ## Battle lengkap atau null
# Waktu mesin = jam HP + geser, tidak pernah mundur (lihat _jam).
var _ms := 0                 ## waktu mesin terakhir (ms)
var _hp_ms := 0              ## jam HP terakhir (ms)
var _geser := 0
var _tik := -1

static var _rute := {}


## player: {id, name, email, state, version, created_at, updated_at} dari server / ekspor(); {} = pemain baru.
## battle: dari ekspor(), atau tampilan "battle" dari GET /v1/battle server (pindahan pertama), atau null.
## opsi: waktu (dari ekspor), ketat (bool). false bila data statis tidak terbaca.
func siapkan(player: Dictionary, battle: Variant, opsi := {}) -> bool:
	siap = false
	if not D.muat():
		return false
	_daftar_rute()
	ketat = opsi.get("ketat", false)
	_p = {"id": "", "name": "", "email": "", "version": 1, "created_at": "", "updated_at": ""}
	for k: String in _p:
		if player.get(k) != null:
			_p[k] = int(player[k]) if k == "version" else str(player[k])
	var st: Variant = player.get("state")
	_s = Bentuk.isi("State", st if st is Dictionary and not st.is_empty() else D.d.awal)
	_b = null
	var w: Dictionary = opsi.get("waktu", {}) if opsi.get("waktu") is Dictionary else {}
	_ms = maxi(int(w.get("ms", 0)), _cap_terakhir())
	_hp_ms = int(w.get("hp_ms", 0))
	_geser = maxi(0, int(w.get("geser", 0)))
	_tik = -1
	_jam()
	if battle is Dictionary and battle.has("enemy_next_ms"):
		var b := Tarung.dari_tampilan(battle, _s, _ms)
		_b = null if b.is_empty() else b
	elif battle is Dictionary and not battle.is_empty():
		_b = _rapikan_battle(Bentuk.isi("Battle", battle))
	if _p.created_at == "":
		_p.created_at = _cap(_ms)
	if _p.updated_at == "":
		_p.updated_at = _cap(_ms)
	siap = true
	return true


## Simpanan lengkap (salinan, bilangan bulat = int): {player, battle, waktu}.
func ekspor() -> Dictionary:
	return {"player": _pemain(_s, false), "battle": null if _b == null else Bentuk.keluar("Battle", _b, false),
		"waktu": {"ms": _ms, "hp_ms": _hp_ms, "geser": _geser}}


## Menjalankan satu permintaan. isi = badan JSON (Dictionary) atau null.
func panggil(metode: String, jalur: String, isi: Variant) -> Dictionary:
	var q := jalur.find("?")
	var path := jalur if q < 0 else jalur.substr(0, q)
	if not siap:
		return _galat(503, "mesin lokal belum disiapkan")
	var rute: Variant = _rute.get(metode + " " + path)
	if rute == null:
		for awal: String in DARING:
			if path == awal or path.begins_with(awal + "/"):
				if path != "/v1/friends/remove":
					return _galat(501, HANYA_DARING)
		return _galat(404, "jalur tidak dikenal: %s %s" % [metode, path])
	_jam()
	var badan := {}
	if rute[1] != "" and not (path == "/v1/battle/start" and isi == null):
		if isi == null:
			return _galat(400, "JSON tidak valid: badan permintaan kosong")
		var galat := []
		badan = Bentuk.urai(rute[1], isi, galat)
		if not galat.is_empty():
			return _galat(400, "JSON tidak valid: " + galat[0])
	elif rute[1] != "":
		badan = Bentuk.isi(rute[1], null)
	return call(rute[0], badan, "" if q < 0 else jalur.substr(q + 1), rute[2])


# --- waktu ---

## Menyegarkan waktu mesin. Bila jam HP dimundurkan, waktu mesin terus berjalan dari titik terakhir (geser),
## supaya latihan, peti, bunga, dan batas gerak tidak terkunci atau rusak. Jam yang dimajukan kembali saat permainan
## berjalan (dibedakan dari waktu yang sungguh berlalu lewat `detak`) menghabiskan geser dulu, jadi tidak dihitung dua kali.
func _jam() -> void:
	var hp := int(float(jam.call()) * 1000.0 + 0.5)
	var tik := int(detak.call())
	if hp < _hp_ms:
		_geser += _hp_ms - hp
	elif _geser > 0 and _tik >= 0:
		var lompat := (hp - _hp_ms) - (tik - _tik)
		if lompat > 2000:
			_geser = maxi(0, _geser - lompat)
	if hp + _geser < _ms:
		_geser = _ms - hp
	elif hp >= _ms:
		_geser = 0
	_ms = hp + _geser
	_hp_ms = hp
	_tik = tik
	Dasar.ms = _ms
	Dasar.unix = _ms / 1000


## Cap waktu terbaru di dalam simpanan (ms): waktu mesin tidak boleh lebih awal dari ini.
func _cap_terakhir() -> int:
	var t := maxi(maxi(_s.pose_ms, _s.last_world_ms), _baca_cap(_p.updated_at))
	t = maxi(t, _s.bank_day * K.realDaySeconds * 1000)
	for l: Dictionary in _s.ledger:
		t = maxi(t, l.at * 1000)
	for m: Dictionary in [_s.broken, _s.chests]:
		for k: String in m:
			t = maxi(t, m[k] * 1000)
	return t


## time.RFC3339Nano (UTC) dari ms epoch.
static func _cap(ms: int) -> String:
	var t := Time.get_datetime_string_from_unix_time(ms / 1000)
	var sisa := ms % 1000
	if sisa > 0:
		t += "." + ("%03d" % sisa).rstrip("0")
	return t + "Z"


## ms epoch dari cap RFC3339; 0 bila kosong/tak sah/tahun 1 (waktu nol Go).
static func _baca_cap(t: String) -> int:
	if t.length() < 20 or t.begins_with("0001-"):
		return 0
	var ms := int(Time.get_unix_time_from_datetime_string(t.substr(0, 19))) * 1000
	var i := 19
	if t[i] == ".":
		i += 1
		var pecah := ""
		while i < t.length() and t[i].is_valid_int():
			pecah += t[i]
			i += 1
		ms += int((pecah + "000").substr(0, 3))
	if i < t.length() and t[i] in ["+", "-"]:
		var zona := t.substr(i + 1).split(":")
		if zona.size() == 2:
			ms -= (int(zona[0]) * 60 + int(zona[1])) * 60000 * (1 if t[i] == "+" else -1)
	return ms


# --- transaksi & jawaban ---

static func _rapikan_battle(b: Dictionary) -> Dictionary:
	if b.soldier_hp != null and b.soldier_hp.is_empty():
		b.soldier_hp = null  # omitempty: daftar kosong tersimpan sebagai nil
	return b


## store.Update: fn(s, b: Array[1]) -> galat bekerja pada salinan; "" = disimpan dan versi naik.
func _ubah(fn: Callable) -> String:
	var s := _s.duplicate(true)
	var sesi := [null if _b == null else (_b as Dictionary).duplicate(true)]
	var err: String = fn.call(s, sesi)
	if err != "":
		return err
	err = Periksa.ekonomi(s)
	if err != "":
		return INVALID + ": " + err
	_s = s
	_b = null if sesi[0] == null else _rapikan_battle(sesi[0])
	_p.version += 1
	_p.updated_at = _cap(_ms)
	perubahan += 1
	return ""


func _pemain(s: Dictionary, apung: bool) -> Dictionary:
	var out := {"id": _p.id, "name": _p.name}
	if _p.email != "":
		out["email"] = _p.email
	out["state"] = Bentuk.keluar("State", s, apung)
	out["version"] = float(_p.version) if apung else _p.version
	out["created_at"] = _p.created_at
	out["updated_at"] = _p.updated_at
	return out


static func _jawab(status: int, data: Dictionary) -> Dictionary:
	return {"status": status, "data": data}


static func _galat(status: int, pesan: String) -> Dictionary:
	return {"status": status, "data": {"error": pesan}}


## Galat dasar dari pesan yang dibungkus ("%w (..)" / "%w: ..").
static func _dasar_galat(err: String) -> String:
	for k: String in [K.ErrCooldown, K.ErrBossNotReady, K.ErrUnknownLook, INVALID]:
		if err.begins_with(k):
			return k
	return err


## applyToState: fn(s) -> galat atas state pemain (ditolak saat bertarung), jawaban = Player.
func _terap(fn: Callable) -> Dictionary:
	if _b != null:
		return _galat(409, "tidak bisa dilakukan saat bertarung")
	var err := _ubah(func(s: Dictionary, _x: Array) -> String: return fn.call(s))
	if err == "":
		return _jawab(200, _pemain(_s, true))
	return _galat(404 if err == K.ErrUnknownItem or err == K.ErrCosmeticUnknown else 422, err)


# --- rute ---

## "METODE jalur" -> [nama fungsi, bentuk badan ("" = badan diabaikan), argumen tambahan]
static func _daftar_rute() -> void:
	if not _rute.is_empty():
		return
	var int_ := func(n: String) -> Array: return [n, Bentuk.INT, false, null, "", "int"]
	var str_ := func(n: String) -> Array: return [n, Bentuk.STR, false, null, "", "string"]
	var flo := func(n: String) -> Array: return [n, Bentuk.FLOAT, false, null, "", "float64"]
	var pose := [str_.call("map"), flo.call("fx"), flo.call("fz"), flo.call("yaw")]
	var benda := ["", Bentuk.STRUCT, false, null, "BreakTarget", "game.BreakTarget"]
	var teks := ["", Bentuk.STR, false, null, "", "string"]
	Bentuk.daftar("saveRequest", [int_.call("version"), ["state", Bentuk.STRUCT, false, null, "State", "game.State"]])
	Bentuk.daftar("startRequest", [["boss", Bentuk.BOOL, false, null, "", "bool"], str_.call("enemy"), int_.call("wounds")])
	Bentuk.daftar("actionRequest", [str_.call("action")])
	Bentuk.daftar("questRequest", [str_.call("quest")])
	Bentuk.daftar("itemRequest", [str_.call("item")])
	Bentuk.daftar("slotRequest", [str_.call("slot")])
	Bentuk.daftar("healAllyRequest", [str_.call("hero")])
	Bentuk.daftar("heroRequest", [str_.call("hero")])
	Bentuk.daftar("outfitRequest", [int_.call("outfit")])
	Bentuk.daftar("avatarRequest", [str_.call("avatar")])
	Bentuk.daftar("wargaRequest", [str_.call("warga")])
	Bentuk.daftar("craftRequest", [str_.call("recipe"), int_.call("qty")])
	Bentuk.daftar("talentRequest", [str_.call("talent")])
	Bentuk.daftar("achievementRequest", [str_.call("achievement")])
	Bentuk.daftar("storyRequest", [str_.call("npc")])
	Bentuk.daftar("deployRequest", [int_.call("count")])
	Bentuk.daftar("formationRequest", [str_.call("formation")])
	Bentuk.daftar("trainRequest", [str_.call("kind"), str_.call("target")])
	Bentuk.daftar("partyRequest", [["party", Bentuk.LIST, false, teks, "", "[]string"]])
	Bentuk.daftar("tradeRequest", [str_.call("shop"), str_.call("item"), int_.call("qty"), str_.call("request_id")])
	Bentuk.daftar("lookRequest", [["look", Bentuk.STRUCT, false, null, "Look", "game.Look"]])
	Bentuk.daftar("cosmeticRequest", [str_.call("item"), str_.call("request_id")])
	Bentuk.daftar("amountRequest", [int_.call("amount")])
	Bentuk.daftar("stackRequest", [str_.call("item"), int_.call("qty")])
	Bentuk.daftar("friendRequest", [str_.call("name")])
	Bentuk.daftar("secretRequest", [str_.call("id")])
	Bentuk.daftar("breakRequest", pose + [["objects", Bentuk.LIST, false, benda, "", "[]game.BreakTarget"]])
	Bentuk.daftar("chestRequest", pose + [str_.call("id")])
	_rute = {
		"GET /v1/players/me": ["_get_me", "", null],
		"PUT /v1/players/me/save": ["_simpan_posisi", "saveRequest", null],
		"GET /v1/battle": ["_get_battle", "", null],
		"POST /v1/battle/start": ["_mulai_tarung", "startRequest", null],
		"POST /v1/battle/action": ["_aksi_tarung", "actionRequest", null],
		"GET /v1/quests": ["_get_misi", "", null],
		"POST /v1/quests/accept": ["_misi", "questRequest", false],
		"POST /v1/quests/claim": ["_misi", "questRequest", true],
		"POST /v1/inventory/use": ["_satu", "itemRequest", [Aturan.use_item, "item"]],
		"POST /v1/inventory/equip": ["_satu", "itemRequest", [Aturan.equip, "item"]],
		"POST /v1/inventory/unequip": ["_satu", "slotRequest", [Aturan.unequip, "slot"]],
		"POST /v1/rest": ["_tanpa", "", Aturan.rest],
		"GET /v1/heroes": ["_get_pahlawan", "", null],
		"POST /v1/players/me/hero": ["_satu", "heroRequest", [Aturan.set_hero, "hero"]],
		"POST /v1/players/me/outfit": ["_satu", "outfitRequest", [Aturan.set_outfit, "outfit"]],
		"POST /v1/players/me/avatar": ["_satu", "avatarRequest", [Aturan.set_avatar, "avatar"]],
		"POST /v1/players/me/look": ["_satu", "lookRequest", [Aturan.set_look, "look"]],
		"GET /v1/wardrobe": ["_get_lemari", "", null],
		"POST /v1/wardrobe/buy": ["_beli_kosmetik", "cosmeticRequest", null],
		"POST /v1/warga/talk": ["_satu", "wargaRequest", [Aturan.talk_to, "warga"]],
		"POST /v1/house/buy": ["_tanpa", "", Aturan.buy_house],
		"GET /v1/progress": ["_get_kemajuan", "", null],
		"POST /v1/craft": ["_tempa", "craftRequest", null],
		"POST /v1/talent": ["_satu", "talentRequest", [Aturan.learn_talent, "talent"]],
		"POST /v1/achievements/claim": ["_satu", "achievementRequest", [Aturan.claim_achievement, "achievement"]],
		"POST /v1/allies/buy": ["_satu", "heroRequest", [Aturan.buy_ally, "hero"]],
		"POST /v1/allies/heal": ["_satu", "healAllyRequest", [Aturan.heal_ally_potion, "hero"]],
		"POST /v1/soldiers/buy": ["_tanpa", "", Aturan.buy_soldier],
		"POST /v1/soldiers/deploy": ["_satu", "deployRequest", [Aturan.set_active_soldiers, "count"]],
		"POST /v1/soldiers/formation": ["_satu", "formationRequest", [Aturan.set_formation, "formation"]],
		"GET /v1/time": ["_get_waktu", "", null],
		"POST /v1/train/start": ["_latihan", "trainRequest", true],
		"POST /v1/train/claim": ["_latihan", "trainRequest", false],
		"POST /v1/party": ["_satu", "partyRequest", [Aturan.set_party, "party"]],
		"GET /v1/world": ["_get_dunia", "", null],
		"POST /v1/world/break": ["_hadiah", "breakRequest", true],
		"POST /v1/world/chest": ["_hadiah", "chestRequest", false],
		"POST /v1/hutan/brief": ["_tanpa", "", Kisah.brief_hutan],
		"GET /v1/story": ["_get_cerita", "", null],
		"POST /v1/story/talk": ["_satu", "storyRequest", [Kisah.talk_story, "npc"]],
		"GET /v1/world/events": ["_get_kejadian", "", null],
		"POST /v1/world/secret": ["_satu", "secretRequest", [Kisah.find_secret, "id"]],
		"POST /v1/world/raid/claim": ["_tanpa", "", Kisah.claim_raid],
		"POST /v1/bank/deposit": ["_satu", "amountRequest", [Aturan.bank_deposit, "amount"]],
		"POST /v1/bank/withdraw": ["_satu", "amountRequest", [Aturan.bank_withdraw, "amount"]],
		"POST /v1/bank/interest": ["_tanpa", "", Aturan.bank_claim],
		"POST /v1/storage/put": ["_peti", "stackRequest", Aturan.storage_put],
		"POST /v1/storage/take": ["_peti", "stackRequest", Aturan.storage_take],
		"POST /v1/friends/remove": ["_hapus_teman", "friendRequest", null],
		"GET /v1/shop": ["_get_toko", "", null],
		"POST /v1/shop/buy": ["_dagang", "tradeRequest", Aturan.buy_at],
		"POST /v1/shop/barter": ["_dagang", "tradeRequest", Aturan.barter_at],
		"POST /v1/shop/sell": ["_dagang", "tradeRequest", Aturan.sell_at],
	}


## Semua jalur yang dijawab mesin ("METODE jalur").
static func daftar_jalur() -> Array:
	D.muat()
	_daftar_rute()
	return _rute.keys()


# --- penangan umum ---

func _satu(isi: Dictionary, _q: String, a: Array) -> Dictionary:
	var fn: Callable = a[0]
	return _terap(func(s: Dictionary) -> String: return fn.call(s, isi[a[1]]))


func _tanpa(_isi: Dictionary, _q: String, fn: Callable) -> Dictionary:
	return _terap(fn)


func _peti(isi: Dictionary, _q: String, fn: Callable) -> Dictionary:
	return _terap(func(s: Dictionary) -> String: return fn.call(s, isi.item, isi.qty))


func _latihan(isi: Dictionary, _q: String, mulai: bool) -> Dictionary:
	if mulai:
		return _terap(func(s: Dictionary) -> String: return Aturan.start_train(s, isi.kind, isi.target))
	return _terap(func(s: Dictionary) -> String: return Aturan.claim_train(s, isi.kind))


func _tempa(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _terap(func(s: Dictionary) -> String: return Aturan.craft(s, isi.recipe, 1 if isi.qty == 0 else isi.qty))


func _beli_kosmetik(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _terap(func(s: Dictionary) -> String:
		return Aturan.once(s, isi.request_id, func() -> String: return Aturan.buy_cosmetic(s, isi.item)))


func _hapus_teman(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _terap(func(s: Dictionary) -> String: return Aturan.remove_friend(s, isi.name.strip_edges()))


# --- pemain & katalog ---

func _get_me(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, _pemain(_s, true))


func _get_waktu(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, {"unix": float(Dasar.unix)})


func _get_pahlawan(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, Bentuk.apungkan({"heroes": D.d.pahlawan, "default": K.DefaultHero}))


func _get_kemajuan(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, Bentuk.apungkan({"recipes": D.d.resep, "talents": D.d.kemampuan, "achievements": D.d.pencapaian,
		"formations": D.d.formasi, "roles": D.d.peran}))


func _get_lemari(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	var sale := []
	for it: Dictionary in D.d.toko[K.ShopGear]:
		if it.buy_price > 0 and it.kind == K.KindEquipment:
			sale.append(it)
	return _jawab(200, Bentuk.apungkan({
		"cosmetics": D.d.kosmetik, "categories": D.d.kategori, "options": D.d.pilihan,
		"hair_colors": D.d.rambut, "skin_colors": D.d.kulit, "eye_colors": D.d.mata, "tiers": D.d.tingkat,
		"body_min": K.BodyMin, "body_max": K.BodyMax, "max_acc": K.MaxAccessories, "gear": sale, "gear_shop": K.ShopGear,
	}))


func _get_toko(_isi: Dictionary, q: String, _a: Variant) -> Dictionary:
	var shop := _tanya(q, "shop")
	if shop == "":
		shop = K.ShopPotion
	if shop == "semua":
		return _jawab(200, Bentuk.apungkan({"shop": shop, "items": D.d.barang}))
	if not Aturan.valid_shop(shop):
		return _galat(404, K.ErrUnknownShop)
	return _jawab(200, Bentuk.apungkan({"shop": shop, "items": D.d.toko[shop]}))


func _get_misi(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, Bentuk.apungkan({"quests": Kisah.quest_views(_s)}))


func _get_cerita(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jawab(200, Bentuk.apungkan({"story": Kisah.story_progress(_s), "steps": D.d.cerita}))


func _get_dunia(_isi: Dictionary, q: String, _a: Variant) -> Dictionary:
	var map_id := _tanya(q, "map")
	return _jawab(200, Bentuk.apungkan({"map": map_id, "items": Aturan.world_view(_s, map_id)}))


func _get_kejadian(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	var u := Dasar.unix
	var secrets := []
	for x: Dictionary in D.d.rahasia:
		secrets.append({"id": x.id, "name": x.name, "map": x.map, "x": x.x, "y": x.y, "hint": x.hint, "found": x.id in _s.secrets})
	var raid: Dictionary = _s.raid
	if raid.id != Dasar.night_of(u):
		raid = {"id": Dasar.night_of(u), "kills": 0, "claimed": false}
	return _jawab(200, Bentuk.apungkan({
		"unix": u, "hour": Dasar.world_hour(u), "day": u / K.DaySeconds,
		"night": Dasar.is_night(u), "raining": Dasar.raining(u),
		"events": Dasar.events(u), "zones": D.d.wilayah, "secrets": secrets,
		"raid": Bentuk.keluar("RaidProgress", raid, true), "raid_goal": K.RaidGoal, "raid_reward": K.RaidRewardG,
		"visited": null if _s.visited.is_empty() else _s.visited, "explore": D.d.jelajah,
	}))


static func _tanya(q: String, kunci: String) -> String:
	for p: String in q.split("&", false):
		var i := p.find("=")
		if (p if i < 0 else p.substr(0, i)).replace("+", " ").uri_decode() == kunci:
			return "" if i < 0 else p.substr(i + 1).replace("+", " ").uri_decode()
	return ""


# --- posisi & hadiah dunia ---

const GALAT_GERAK := [K.ErrMoveTooFar, K.ErrMapLocked, K.ErrMoveBlocked, K.ErrHouseLocked]
const GALAT_POSISI := "posisi di luar peta atau peta tidak dikenal"


## store.MovePlayer.
func _pindah(s: Dictionary, pose: Dictionary) -> String:
	if s.pose_ms == 0:
		var t := _baca_cap(_p.updated_at)
		if t != 0:
			s.pose_ms = mini(t, _ms)
	return Gerak.move_to(s, pose, _ms)


func _simpan_posisi(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	var st: Dictionary = isi.state
	var err := Periksa.state(st)
	if err != "":
		return _galat(422, err)
	var pose := Gerak.normalize_pose({"map": st.map, "x": st.x, "y": st.y, "fx": st.fx, "fz": st.fz, "yaw": st.yaw})
	if pose.is_empty():
		return _galat(422, GALAT_POSISI)
	if isi.version >= 0 and isi.version != _p.version:
		return _galat(409, "versi data tidak cocok; ambil data terbaru dulu")
	err = _ubah(func(s: Dictionary, _x: Array) -> String: return _pindah(s, pose))
	if err == "":
		return _jawab(200, _pemain(_s, true))
	return _galat(422, err) if err in GALAT_GERAK else _galat(500, GALAT_SERVER)


func _hadiah(isi: Dictionary, _q: String, hancur: bool) -> Dictionary:
	var pose := {}
	if absf(isi.fx) < 1e6 and absf(isi.fz) < 1e6 and is_finite(isi.yaw):
		pose = Gerak.normalize_pose({"map": isi.map, "x": floori(isi.fx), "y": floori(isi.fz), "fx": isi.fx, "fz": isi.fz, "yaw": isi.yaw})
	if pose.is_empty():
		return _galat(422, GALAT_POSISI)
	if _b != null:
		return _galat(409, "tidak bisa dilakukan saat bertarung")
	var loot := {"gold": 0, "items": [], "broken": 0}
	var err := _ubah(func(s: Dictionary, _x: Array) -> String:
		var e := _pindah(s, pose)
		if e != "":
			return e
		if hancur:
			return Aturan.break_objects(s, isi.objects, acak, loot, ketat)
		return Aturan.open_chest(s, isi.id, acak, loot, ketat))
	if err == "":
		return _jawab(200, {"player": _pemain(_s, true), "loot": {"gold": float(loot.gold),
			"items": null if loot.items.is_empty() else Bentuk.apungkan(loot.items), "broken": float(loot.broken)}})
	if err in GALAT_GERAK or err in [K.ErrBadObject, K.ErrTooFar, K.ErrTooFast, K.ErrUnknownChest, K.ErrChestEmpty]:
		return _galat(422, err)
	return _galat(500, GALAT_SERVER)


# --- pertarungan ---

func _jawab_tarung(status: int, r: Dictionary) -> Dictionary:
	var out := {"battle": null if _b == null else Bentuk.keluar("BattleView", Tarung.view(_b, _ms), true), "player": _pemain(_s, true)}
	if r.status != "":
		out["status"] = r.status
	if not r.log.is_empty():
		out["log"] = r.log
	if not r.events.is_empty():
		var list := []
		for ev: Dictionary in r.events:
			var o := {"who": ev.who, "kind": ev.kind}
			for k: String in ["dmg", "heal"]:
				if ev.get(k, 0) != 0:
					o[k] = float(ev[k])
			for k: String in ["hero", "skill", "tactic"]:
				if ev.get(k, "") != "":
					o[k] = ev[k]
			list.append(o)
		out["events"] = list
	if r.rewards != null:
		out["rewards"] = Bentuk.keluar("Rewards", r.rewards, true)
	return _jawab(status, out)


## Sync/Act bersama: fn(b, s) -> [hasil, galat].
func _jalankan_tarung(fn: Callable) -> Dictionary:
	if _b == null:
		return _galat(404, "tidak ada pertarungan")
	var hasil := [{}]
	var err := _ubah(func(s: Dictionary, sesi: Array) -> String:
		var r: Array = fn.call(sesi[0], s)
		if r[1] == "":
			hasil[0] = r[0]
			if r[0].status != K.StatusOngoing:
				sesi[0] = null
		return r[1])
	if err == "":
		return _jawab_tarung(200, hasil[0])
	if _dasar_galat(err) in [K.ErrBadAction, K.ErrNoPotion, K.ErrFullHP, K.ErrCooldown, K.ErrNoEnergy]:
		return _galat(422, err)
	return _galat(500, GALAT_SERVER)


func _get_battle(_isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jalankan_tarung(func(b: Dictionary, s: Dictionary) -> Array: return Tarung.sync(b, s, _ms, acak))


func _aksi_tarung(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	return _jalankan_tarung(func(b: Dictionary, s: Dictionary) -> Array: return Tarung.act(b, s, isi.action, _ms, acak))


func _mulai_tarung(isi: Dictionary, _q: String, _a: Variant) -> Dictionary:
	if _b != null:
		return _galat(409, "masih ada pertarungan yang berjalan; lanjutkan lewat GET /v1/battle")
	var err := _ubah(func(s: Dictionary, sesi: Array) -> String:
		var r := []
		if isi.boss:
			r = Tarung.start_boss(s, _ms)
		elif D.bos_ujian.has(isi.enemy):
			r = Tarung.start_hutan_boss(s, _ms)
			if r[1] == "" and r[0].enemy_id != isi.enemy:
				return K.ErrBossNotReady
		else:
			if s.map == K.MapHutanLebat and not Kisah.hutan_started(s):
				return K.ErrNotBriefed
			r = [Tarung.start_with(s, isi.enemy, acak, _ms), ""]
			Tarung.guard_wounds(r[0], isi.wounds, s.map)
		if r[1] == "":
			sesi[0] = r[0]
		return r[1])
	if err == "":
		return _jawab_tarung(201, {"status": K.StatusOngoing, "log": [], "events": [], "rewards": null})
	if _dasar_galat(err) in [K.ErrNoBoss, K.ErrBossNotReady, K.ErrNotBriefed, K.ErrStoryBoss, K.ErrStoryFreed]:
		return _galat(422, err)
	return _galat(500, GALAT_SERVER)


# --- misi & toko ---

func _misi(isi: Dictionary, _q: String, ambil: bool) -> Dictionary:
	if _b != null:
		return _galat(409, "tidak bisa mengurus misi saat bertarung")
	var err := _ubah(func(s: Dictionary, _x: Array) -> String:
		return Kisah.claim_quest(s, isi.quest) if ambil else Kisah.accept_quest(s, isi.quest))
	if err == "":
		var out := {"player": _pemain(_s, true), "quests": Bentuk.apungkan(Kisah.quest_views(_s))}
		if ambil:
			var def: Dictionary = D.misi[isi.quest]
			if def.reward_gold != 0:
				out["reward_gold"] = float(def.reward_gold)
			if Kisah.reward_text(def) != "":
				out["reward_text"] = Kisah.reward_text(def)
		return _jawab(200, out)
	if err == K.ErrUnknownQuest:
		return _galat(404, err)
	if err == K.ErrQuestTaken or err == K.ErrQuestClaimed:
		return _galat(409, err)
	if err in [K.ErrQuestNotReady, K.ErrTooManyQuests, K.ErrQuestLocked, K.ErrInventoryFull]:
		return _galat(422, err)
	return _galat(500, GALAT_SERVER)


func _dagang(isi: Dictionary, _q: String, fn: Callable) -> Dictionary:
	if _b != null:
		return _galat(409, "tidak bisa berdagang saat bertarung")
	var shop: String = K.ShopPotion if isi.shop == "" else isi.shop
	var err := _ubah(func(s: Dictionary, _x: Array) -> String:
		return Aturan.once(s, isi.request_id, func() -> String: return fn.call(s, shop, isi.item, isi.qty)))
	if err == "":
		return _jawab(200, _pemain(_s, true))
	return _galat(404 if err == K.ErrUnknownItem or err == K.ErrUnknownShop else 422, err)
