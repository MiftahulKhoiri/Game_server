extends RefCounted
## Dasar aturan: barang, emas, catatan transaksi, energi, statistik, kemampuan, pencapaian, keakraban, dan jam dunia.
## Terjemahan internal/game: player.go, economy.go (record, bank), item.go, energy.go, equipment.go, hero.go,
## combat_style.go, progress.go, warga.go, worldtime.go. `s` = State lengkap (bentuk.gd). Fungsi yang bisa gagal
## mengembalikan pesan galat ("" = berhasil), sama dengan error di Go.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")

## Jam permintaan yang sedang dijalankan (game.Now di Go), diisi mesin.gd sebelum aturan dipanggil.
static var unix := 0
static var ms := 0


# --- tas ---

static func add_item(s: Dictionary, id: String, qty: int) -> bool:
	for it: Dictionary in s.inventory:
		if it.id == id:
			it.qty = mini(K.MaxStack, it.qty + qty)
			return true
	if s.inventory.size() >= K.MaxInventory:
		return false
	s.inventory.append({"id": id, "qty": mini(K.MaxStack, qty)})
	return true


static func remove_item(s: Dictionary, id: String, qty: int) -> bool:
	var inv: Array = s.inventory
	for i: int in inv.size():
		var it: Dictionary = inv[i]
		if it.id != id:
			continue
		if it.qty < qty:
			return false
		it.qty -= qty
		if it.qty == 0:
			inv.remove_at(i)
		return true
	return false


static func qty_in(list: Array, id: String) -> int:
	for it: Dictionary in list:
		if it.id == id:
			return it.qty
	return 0


static func item_qty(s: Dictionary, id: String) -> int:
	return qty_in(s.inventory, id)


static func can_add_to(list: Array, slots: int, id: String, qty: int) -> bool:
	for it: Dictionary in list:
		if it.id == id:
			return it.qty + qty <= K.MaxStack
	return list.size() < slots and qty <= K.MaxStack


static func can_add(s: Dictionary, id: String, qty: int) -> bool:
	return can_add_to(s.inventory, K.MaxInventory, id, qty)


static func item_name(id: String) -> String:
	return D.barang[id].name if D.barang.has(id) else id


static func worn(s: Dictionary, id: String) -> bool:
	var e: Dictionary = s.equipment
	return id != "" and (e.weapon == id or e.armor == id or e.helmet == id or e.boots == id or e.offhand == id)


# --- emas ---

static func record(s: Dictionary, kind: String, note: String, gold: int) -> void:
	s.ledger.append({"at": unix, "kind": kind, "note": note, "gold": gold})
	if s.ledger.size() > K.LedgerKeep:
		s.ledger = s.ledger.slice(s.ledger.size() - K.LedgerKeep)


static func add_gold(s: Dictionary, n: int) -> bool:
	if n < 0 or s.gold > K.MaxGold - n:
		return false
	s.gold += n
	return true


static func gain_gold(s: Dictionary, n: int) -> void:
	if n > 0:
		s.gold = mini(K.MaxGold, s.gold + n)


# --- energi ---

static func energy(s: Dictionary) -> int:
	return K.MaxEnergy - s.energy_used


static func spend_energy(s: Dictionary, n: int) -> bool:
	if energy(s) < n:
		return false
	s.energy_used += n
	return true


static func gain_energy(s: Dictionary, n: int) -> void:
	s.energy_used = maxi(0, s.energy_used - n)


# --- statistik ---

static func attack_for_level(level: int) -> int:
	return 4 + 2 * level


static func xp_to_next(level: int) -> int:
	return 20 * level


static func rank(s: Dictionary, id: String) -> int:
	return s.talent.get(id, 0)


static func max_hp_now(s: Dictionary) -> int:
	return 30 + 8 * (s.level - 1) + rank(s, "vitalitas") * 10 + rank(s, "benteng") * 5


static func attack(s: Dictionary) -> int:
	var atk: int = attack_for_level(s.level) + _bonus(s.equipment.weapon, "attack") + rank(s, "tajam") * 2
	if s.power_left > 0:
		atk = atk * K.PowerPercent / 100
	return atk


static func defense(s: Dictionary) -> int:
	var e: Dictionary = s.equipment
	return 1 + s.level + _bonus(e.armor, "defense") + _bonus(e.helmet, "defense") + _bonus(e.boots, "defense") \
			+ _bonus(e.offhand, "defense") + rank(s, "kulit_tebal") * 2 + rank(s, "benteng")


static func _bonus(id: String, kolom: String) -> int:
	return D.barang[id][kolom] if D.barang.has(id) else 0


static func crit_percent(s: Dictionary) -> int:
	return K.CritChance + rank(s, "mata_elang") * 4


static func skill_cost(s: Dictionary, base: int) -> int:
	return maxi(5, base - rank(s, "hemat_tenaga") * 3)


# --- pahlawan & gaya senjata ---

## Pahlawan menurut id ("" = bawaan); kosong bila tidak dikenal.
static func hero_by_id(id: String) -> Dictionary:
	return D.pahlawan.get(K.DefaultHero if id == "" else id, {})


static func style_id(s: Dictionary) -> String:
	var st: String = hero_by_id(s.hero).get("style", "")
	return st if D.d.gaya.has(st) else K.StylePedang


static func style(s: Dictionary) -> Dictionary:
	var ws: Dictionary = D.d.gaya[style_id(s)].duplicate()
	var def: Variant = D.barang.get(s.equipment.weapon)
	if def != null:
		if def.speed_pct > 0:
			ws.attack_ms = ws.attack_ms * def.speed_pct / 100
		ws.crit_bonus += def.crit
	return ws


static func cooldown(s: Dictionary, action: String) -> int:
	return style(s).attack_ms if action == K.ActionAttack else D.d.isi_ulang[action]


static func style_allows(def: Dictionary, st: String) -> bool:
	match def.slot:
		K.SlotWeapon: return def.style == "" or def.style == st
		K.SlotOffhand: return st in D.d.gaya_perisai
	return true


# --- kemampuan & pencapaian ---

static func talent_points(s: Dictionary) -> int:
	var used := 0
	for id: String in s.talent:
		used += s.talent[id]
	return maxi(0, s.level - 1 - used)


static func check_achievements(s: Dictionary) -> Array:
	var claimed := 0
	for q: Dictionary in s.quests:
		if q.status == K.QuestClaimed:
			claimed += 1
	var friend := false
	for id: String in s.reputation:
		if s.reputation[id].p >= K.RepBestFriend:
			friend = true
	var learned := 0
	for id: String in s.talent:
		learned += s.talent[id]
	var cond := {
		"menang_10": s.wins >= 10, "menang_100": s.wins >= 100,
		"level_5": s.level >= 5, "level_10": s.level >= 10,
		"misi_1": claimed >= 1, "misi_5": claimed >= 5,
		"tempa_1": s.crafted >= 1, "rumah": s.house, "sahabat": friend, "kemampuan_1": learned >= 1,
		"penjelajah": s.visited.size() >= D.d.jelajah.size(), "pembela_desa": s.defended >= 1,
		"pencari_rahasia": s.secrets.size() >= D.d.rahasia.size(), "legenda": s.story >= K.StoryEnd,
	}
	var out := []
	for a: Dictionary in D.d.pencapaian:
		if cond.get(a.id, false) and not a.id in s.achievements:
			s.achievements.append(a.id)
			out.append(a.name)
	return out


# --- keakraban ---

static func add_rep(s: Dictionary, id: String, pts: int) -> void:
	if not D.warga.has(id):
		return
	var r: Dictionary = s.reputation.get(id, {"p": 0, "t": 0, "l": 0})
	r.p = mini(K.RepMax, r.p + pts)
	s.reputation[id] = r


static func shop_discount(s: Dictionary, shop: String) -> int:
	var disc := 0
	var k: String = D.d.penjaga_toko.get(shop, "")
	if k != "" and s.reputation.get(k, {"p": 0}).p >= K.RepBestFriend:
		disc = K.RepDiscountPercent
	if market_active(unix):
		disc += K.MarketPercent
	return disc


# --- peta ---

static func in_village(map_id: String) -> bool:
	return map_id in D.d.desa


static func valid_position(map_id: String, x: int, y: int) -> bool:
	var m: Variant = D.d.peta_ukuran.get(map_id)
	return m != null and x >= 0 and y >= 0 and x < m.Width and y < m.Height


static func can_enter(s: Dictionary, map_id: String) -> bool:
	return map_id != K.MapRumahPemain or s.house


static func outdoors(map_id: String) -> bool:
	return map_id in D.d.luar


static func visit(s: Dictionary, map_id: String) -> void:
	if not map_id in D.d.jelajah or map_id in s.visited:
		return
	s.visited.append(map_id)
	check_achievements(s)


## math.Hypot Go (ketelitian ganda; Vector2.length() hanya float32).
static func hypot(p: float, q: float) -> float:
	p = absf(p)
	q = absf(q)
	if p < q:
		var t := p
		p = q
		q = t
	if p == 0.0:
		return 0.0
	q = q / p
	return p * sqrt(1.0 + q * q)


# --- jam dunia ---

static func world_hour(u: int) -> float:
	return fmod(float(u % K.DaySeconds) / K.DaySeconds * 24, 24)


static func is_night(u: int) -> bool:
	var h := world_hour(u)
	return h >= K.NightFrom or h < K.NightTo


static func raining(u: int) -> bool:
	var block: int = u / K.WeatherBlockS
	return ((block * 7919 + 13) % 1000003 * 2654435761 & 0xFFFFFFFF) % 100 < K.RainPercent


static func night_of(u: int) -> int:
	return u / K.DaySeconds - (1 if world_hour(u) < K.NightTo else 0)


static func raid_active(u: int) -> bool:
	return is_night(u) and posmod(night_of(u), K.RaidEvery) == 1


static func market_active(u: int) -> bool:
	var h := world_hour(u)
	return posmod(u / K.DaySeconds, K.MarketEvery) == 2 and h >= K.MarketFrom and h < K.MarketTo


static func events(u: int) -> Array:
	var out := []
	for k: Array in [[K.EventRaid, "Serbuan Goblin", raid_active], [K.EventMarket, "Hari Pasar", market_active]]:
		var on: Callable = k[2]
		var active: bool = on.call(u)
		var ev := {"kind": k[0], "name": k[1], "active": active}
		var t := u + 10
		while t <= u + K.DaySeconds * 3:
			if on.call(t) != active:
				ev["ends_in" if active else "next_in"] = t - u
				break
			t += 10
		out.append(ev)
	return out


static func _near_raid(u: int) -> bool:
	return raid_active(u) or raid_active(u - K.TimeGraceS) or raid_active(u + K.TimeGraceS)


static func time_allows(e: Dictionary, u: int) -> bool:
	if e.Raid and not _near_raid(u):
		return false
	if e.Time == K.TimeNight:
		return is_night(u) or is_night(u - K.TimeGraceS) or is_night(u + K.TimeGraceS)
	if e.Time == K.TimeDay:
		return not is_night(u) or not is_night(u - K.TimeGraceS) or not is_night(u + K.TimeGraceS)
	return true
